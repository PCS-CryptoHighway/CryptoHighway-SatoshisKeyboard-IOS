// sk_p17_sozlesme_zod — I-P17a-1 SÖZLEŞME PROBU (P17-PLAN §3 «Sözleşme» · «Uçlar»). Nöbet değildir; `sk_train_guard` T10 her
// koşuda Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür> <istekler>`). Sınanan: iOS P17
// fikstürü (çözüm probunun girdisi) Server S-P17-1 Zod şemalarından geçer — görünür durum, önizleme, tur karnesi, ders karnesi —
// ve iOS'un KURDUĞU karar gövdeleri (`SKTrainKabulRetIstek.karar`) `KabulRetKarariSemasi`ndan, önizleme sorguları
// (`SKTrainKabulRetIstek.onizlemeSorgusu` · `taslaksizSorgu`) `KabulRetOnizlemeSorgusuSemasi`ndan geçer (probun yazdığı dosya).
// Vakum: şemalar gerçekten reddediyor mu (okuma zorunlu, gövde/çizim strict, kilit ölçüsü istemciden gidemez, sorgu üçü birlikte,
// P04 `turns` P17'de yok, ziyaret ≥ 1, fitil ≤ 1, puan null, ders karnesi n ≥ 3, önizleme kalıbı kabul-ret, taslakta `ol` yok,
// ret listesi P04'ün dördü + ZIYARET_YOK). Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu, istekYolu] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const F: H = JSON.parse(fs.readFileSync(fiksturYolu!, 'utf8'));
const I: H = JSON.parse(fs.readFileSync(istekYolu!, 'utf8'));
let iddia = 0;
let dusen = 0;
function sina(sema: H, veri: H, ad: string) {
  iddia += 1;
  const r = sema?.safeParse(veri);
  if (!r?.success) {
    dusen += 1;
    console.log(`  ✕ ${ad}: ${r ? r.error.issues.slice(0, 2).map((x: H) => `${x.path.join('.')} ${x.message}`).join(' · ') : 'şema yok'}`);
  }
}
for (const o of F.gorunurDurum) sina(S.KabulRetGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.onizleme) sina(S.KabulRetOnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
for (const o of F.turKarnesi) sina(S.KabulRetTurKarnesiSemasi, o.yanit, `fikstür tur karnesi ${o.ad}`);
for (const o of F.dersKarnesi) sina(S.KabulRetKarnesiSemasi, o.yanit, `fikstür ders karnesi ${o.ad}`);
if (!Array.isArray(I.kararlar) || I.kararlar.length !== 3 || !Array.isArray(I.sorgular) || I.sorgular.length !== 3) {
  iddia += 1;
  dusen += 1;
  console.log(`  ✕ iOS üç karar gövdesi + üç sorgu yazmadı (${JSON.stringify(I)})`);
}
for (const g of I.kararlar ?? []) sina(S.KabulRetKarariSemasi, g, `iOS karar gövdesi ${JSON.stringify(g)}`);
for (const q of I.sorgular ?? []) sina(S.KabulRetOnizlemeSorgusuSemasi, q, `iOS önizleme sorgusu ${JSON.stringify(q)}`);

const g0 = F.gorunurDurum[0]?.yanit;
const b0 = g0?.bolgeler?.[0];
const o0 = F.onizleme.find((o: H) => o.yanit?.taslak)?.yanit;
const t0 = F.turKarnesi[0]?.yanit;
const d0 = F.dersKarnesi.find((o: H) => o.yanit?.dogru)?.yanit;
const k0 = I.kararlar?.[0] ?? { cizim: { a: 97150, b: 97420.5, dokunus: false }, okuma: 'RET' };
const gd = (b: H) => S.KabulRetGorunurDurumSemasi.safeParse({ ...g0, bolgeler: [b] }).success;
const retListe = JSON.stringify(S.KABUL_RET_RET_NEDENLERI ?? null);
// Vakum (her biri Server'ın REDDETMESİ gereken gövde; biri bile geçerse şema delik).
const ret: [string, boolean][] = [
  ['şemalar var', !S.KabulRetKarariSemasi || !S.KabulRetOnizlemeSorgusuSemasi || !S.KabulRetOlcuSemasi || !g0 || !b0 || !o0 || !t0 || !d0],
  ['okuma zorunlu', S.KabulRetKarariSemasi.safeParse({ cizim: k0.cizim }).success],
  ['okuma yalnız KABUL · RET', S.KabulRetKarariSemasi.safeParse({ ...k0, okuma: 'YENIDEN' }).success],
  ['kilit ölçüsü istemciden gidemez (.strict)', S.KabulRetKarariSemasi.safeParse({ ...k0, ol: b0?.ol }).success],
  ['çizim yalnız a · b · dokunus', S.KabulRetKarariSemasi.safeParse({ ...k0, cizim: { ...k0.cizim, side: 'S' } }).success],
  ['sorgu üçü birlikte', S.KabulRetOnizlemeSorgusuSemasi.safeParse({ a: '97150' }).success],
  ['sorgu dokunus yalnız 0 · 1', S.KabulRetOnizlemeSorgusuSemasi.safeParse({ a: '1', b: '2', dokunus: 'true' }).success],
  ['P04 turns P17 bölgesinde yok', gd({ ...b0, turns: 0 })],
  ['bölge okumasız olmaz', gd((({ okuma, ...r }) => r)(b0))],
  ['ziyaret ≥ 1', gd({ ...b0, ol: { ...b0.ol, ziyaret: 0 } })],
  ['fitil payı ≤ 1', S.KabulRetOlcuSemasi.safeParse({ ...b0.ol, fitil: 1.2 }).success],
  ['tur karnesi puan null', S.KabulRetTurKarnesiSemasi.safeParse({ ...t0, puan: 0 }).success],
  ['ders karnesi n ≥ 3', S.KabulRetKarnesiSemasi.safeParse({ ...d0, dogru: { ok: 1, n: 2 } }).success],
  ['önizleme kalıbı kabul-ret', S.KabulRetOnizlemeDtoSemasi.safeParse({ ...o0, kalip: 'bolge' }).success],
  ['taslakta kilit ölçüsü yok (D7 a)', S.KabulRetOnizlemeDtoSemasi.safeParse({ ...o0, taslak: { ...o0.taslak, ol: b0.ol } }).success],
  ['kilit nedeni P09 SPACE değil', S.KabulRetOnizlemeDtoSemasi.safeParse({ ...o0, neden: 'SPACE' }).success],
  ['ret listesi P04 dördü + ZIYARET_YOK', retListe !== JSON.stringify(['MAXZ', 'FIYATI_KAPSIYOR', 'FIYATA_YAKIN', 'TUR_DOLU', 'ZIYARET_YOK'])],
];
iddia += 1;
const delik = ret.filter(([, v]) => v).map(([a]) => a);
if (delik.length) {
  dusen += 1;
  console.log(`  ✕ VAKUM: Server şeması kabul etmemesi gerekeni kabul etti: ${delik.join(' · ')}`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
