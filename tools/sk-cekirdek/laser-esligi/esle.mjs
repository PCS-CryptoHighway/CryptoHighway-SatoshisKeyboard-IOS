/**
 * LASER EŞLİK — Swift motorunun defterleri sunucunun `replayLaser`ında (M4 · I5-a)
 *
 *   node --no-warnings esle.mjs <sunucu-kökü> < kosular.json
 *
 * Girdi: `laser-esligi/main.swift`in JSON'u (defter + Swift önizlemesi).
 * Her koşu sunucunun SAF kural dosyasıyla (`src/features/sk-lfk/laser-replay.rules.ts`,
 * kaynak DEĞİŞMEDEN, `ts-cozucu.mjs` ile) yeniden oynanır ve alan alan
 * karşılaştırılır. Çıktı tek satır JSON özet; fark varsa çıkış 1.
 *
 * VAKUM: (a) her koşu `ok:true` olmalı (VOID = istemci sunucunun reddedeceği
 * defter yazdı), (b) DENETİM ÇIPASI: ilk vuruşlu koşunun bir vuruşu hedefin
 * sönme anına kaydırılır → sunucu `DEAD_TARGET` demeli; demezse karşılaştırma kör.
 */
import { register } from 'node:module'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const burasi = dirname(fileURLToPath(import.meta.url))
register(pathToFileURL(join(burasi, '..', 'ts-cozucu.mjs')).href)
const kok = process.argv[2]
const { replayLaser } = await import(pathToFileURL(join(kok, 'src/features/sk-lfk/laser-replay.rules.ts')).href)

const kosular = JSON.parse(readFileSync(0, 'utf8'))
const farklar = []
const esit = (a, b) => (typeof a === 'number' && typeof b === 'number' ? a === b || Math.abs(a - b) <= 1e-9 * Math.max(1, Math.abs(a)) : a === b)
const ALANLAR = ['points', 'hits', 'misses', 'wrong', 'maxCombo', 'spawned', 'avgReactionRatio', 'quality', 'grade', 'runGold', 'pouchGold', 'gold']
const DUSUS = ['kind', 'chance', 'gold', 'baseId', 'rarity', 'roll', 'affix', 'affixRoll']
const sayac = { kosu: 0, alan: 0, vurus: 0, yanlis: 0, guc: 0, dusus: 0, esyaDususu: 0, sinirBasisi: 0, ayniMs: 0, takilma: 0, gecTeslim: 0, S: 0, A: 0, B: 0, C: 0 }

for (const k of kosular) {
  const r = replayLaser({ seed: k.seed, runId: k.runId, ledger: k.ledger, loadout: k.loadout, forceFirstItem: k.forceFirstItem })
  sayac.kosu++
  if (!r.ok) { farklar.push(`${k.runId}: sunucu VOID ${r.reason} @${r.atMs} (${r.detail})`); continue }
  for (const a of ALANLAR) {
    sayac.alan++
    if (!esit(r[a], k.local[a])) farklar.push(`${k.runId}.${a}: Swift ${k.local[a]} ≠ sunucu ${r[a]}`)
  }
  if (r.drops.length !== k.local.drops.length) farklar.push(`${k.runId}.drops: uzunluk Swift ${k.local.drops.length} ≠ sunucu ${r.drops.length}`)
  r.drops.forEach((d, i) => {
    for (const a of DUSUS) {
      sayac.alan++
      const s = k.local.drops[i]?.[a] ?? undefined
      if (!esit(d[a], s)) farklar.push(`${k.runId}.drops[${i}].${a}: Swift ${s} ≠ sunucu ${d[a]}`)
    }
    if (d.kind === 'item') sayac.esyaDususu++
  })
  sayac.vurus += r.hits; sayac.yanlis += r.wrong; sayac.guc += (k.ledger.powers ?? []).length; sayac.dusus += r.drops.length
  sayac[r.grade]++
  for (const a of ['sinirBasisi', 'ayniMs', 'takilma', 'gecTeslim']) sayac[a] += k.ornek?.[a] ?? 0
}

// Denetim çıpası: karşılaştırma VOID'u görebiliyor mu.
let cipa = 'çıpa yok'
const aday = kosular.find((k) => k.ledger.hits.length > 0)
if (aday) {
  const h = aday.ledger.hits[0]
  // İlk vuruş 5 s sonraya kayar: en uzun ömür (Slow Glow ×2 + Focus Lens) bile o ana yetmez → sönmüş hedef.
  const bozuk = { ...aday.ledger, hits: [{ i: h.i, tMs: Math.min(44_000, h.tMs + 5_000) }, ...aday.ledger.hits.slice(1).filter((x) => x.tMs > h.tMs + 5_000)] }
  const r = replayLaser({ seed: aday.seed, runId: aday.runId, ledger: bozuk, loadout: aday.loadout, forceFirstItem: aday.forceFirstItem })
  cipa = !r.ok && r.reason === 'DEAD_TARGET' ? 'yeşil' : `KÖR (${JSON.stringify(r).slice(0, 80)})`
}

console.log(JSON.stringify({ farklar: farklar.slice(0, 30), farkSayisi: farklar.length, sayac, cipa }))
process.exit(farklar.length || cipa !== 'yeşil' ? 1 : 0)
