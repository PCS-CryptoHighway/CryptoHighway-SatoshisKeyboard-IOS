/**
 * X404 · prototipin KENDİ `parseRealTx`i (salt okunur) — `x404_ajan_ondalik_guard.py` E yasası.
 * stdin: satır başına bir cümle · stdout: JSON `[{metin, miktar}]` (istek yoksa `miktar: null`).
 * Prototip kökü `tools/sk-cekirdek/referans-uret.mjs` ile aynı sırayla aranır; bulunamazsa 2 (ÖLÇÜLEMEDİ).
 */
import { register } from 'node:module';
import { existsSync, readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const BURASI = dirname(fileURLToPath(import.meta.url));
register('../sk-cekirdek/ts-cozucu.mjs', import.meta.url);
const IOS_KOK = resolve(BURASI, '../..');
const ADAYLAR = [
  resolve(IOS_KOK, '../SatoshisKeyboardApp'),
  resolve(IOS_KOK, '../CryptoHighwayApp'),
  join(homedir(), 'Desktop/sk-prototype'),
];
const KOK = ADAYLAR.find((k) => existsSync(join(k, 'src/sim/agent.ts')));
if (!KOK) {
  console.error('ÖLÇÜLEMEDİ: prototip agent.ts bulunamadı: ' + ADAYLAR.join(' · '));
  process.exit(2);
}
const agent = await import(pathToFileURL(join(KOK, 'src/sim/agent.ts')).href);
const cumleler = readFileSync(0, 'utf8').split('\n').filter((s) => s.length > 0);
console.log(JSON.stringify({
  kok: KOK,
  sonuc: cumleler.map((t) => ({ metin: t, miktar: agent.parseRealTx(t)?.amount ?? null })),
}));
