// sk_p11_sozlesme_zod — I-P11a-1 SÖZLEŞME PROBU (P11-PLAN §3 ders 5). Nöbet değildir; `sk_train_guard` T10 her koşuda
// Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür> <istekler>`). Sınanan iki yön:
//   (1) iOS fikstürü (çözüm probunun girdisi) Server S-P11-1 Zod şemalarından geçer — önizleme, tp-sl görünür durum,
//       kart `mumSecimi`.
//   (2) iOS'un KURDUĞU istekler (`SKTrainP11Istek`, swiftc ile koşan `sk_p11_t9_probe` yazar): her önizleme sorgusu
//       `P11OnizlemeSorgusuSemasi`ndan (`tpAtr` yok), her tur gövdesi `TurAcGovdesiSemasi` + S-P11-2'nin oyuncu gövdesi
//       `P11OyuncuGovdesiSemasi`ndan (`kalip/tp-sl-tur.ts`, `.strict()`) geçer. Kalıp şeması yoksa (S-P11-2 öncesi kök) VAKUM.
// Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`; düşen her örnek `✕` satırı.
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu, istekYolu] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const K = require(path.join(kok!, 'src/features/sk-train/kalip/tp-sl-tur.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const F: H = JSON.parse(fs.readFileSync(fiksturYolu!, 'utf8'));
const I: H = JSON.parse(fs.readFileSync(istekYolu!, 'utf8'));
let iddia = 0;
let dusen = 0;
function sina(sema: H, veri: H, ad: string) {
  iddia += 1;
  const r = sema.safeParse(veri);
  if (!r.success) {
    dusen += 1;
    console.log(`  ✕ ${ad}: ${r.error.issues.slice(0, 2).map((x: H) => `${x.path.join('.')} ${x.message}`).join(' · ')}`);
  }
}
for (const o of F.onizleme) sina(S.P11OnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.TpSlGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.kart) sina(S.DersKartiDtoSemasi.shape.mumSecimi, o.mumSecimi, `fikstür kart ${o.ad}`);
for (const q of I.sorgular) sina(S.P11OnizlemeSorgusuSemasi, q, `iOS önizleme sorgusu ${JSON.stringify(q)}`);
for (const g of I.govdeler) {
  sina(S.TurAcGovdesiSemasi, g, `iOS tur gövdesi ${JSON.stringify(g.karar)}`);
  sina(K.P11OyuncuGovdesiSemasi, g.karar, `iOS P11 oyuncu gövdesi ${JSON.stringify(g.karar)}`);
}
// Vakum: şema gerçekten reddediyor mu (`tpAtr` ve liste dışı mum KIRMIZI olmalı).
const ret = [
  S.P11OnizlemeSorgusuSemasi.safeParse({ iv: '15m', slAtr: '1', tpAtr: '2' }).success,
  S.P11OnizlemeSorgusuSemasi.safeParse({ iv: '7m', slAtr: '1' }).success,
  S.P11OnizlemeDtoSemasi.safeParse({ ...F.onizleme[0].yanit, secenekler: { sl: [], tp: [] } }).success,
  !K.P11OyuncuGovdesiSemasi || K.P11OyuncuGovdesiSemasi.safeParse({ iv: '15m', slAtr: 1, tpAtr: 2 }).success,
];
iddia += 1;
if (ret.some(Boolean)) {
  dusen += 1;
  console.log('  ✕ VAKUM: Server şeması tpAtr / liste dışı mum / tp seçeneğini kabul etti ya da P11OyuncuGovdesiSemasi yok');
}
if (I.sorgular.length < 20 || I.govdeler.length < 20) {
  dusen += 1;
  console.log(`  ✕ VAKUM: iOS istek sayısı ${I.sorgular.length} sorgu · ${I.govdeler.length} gövde (< 20)`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
