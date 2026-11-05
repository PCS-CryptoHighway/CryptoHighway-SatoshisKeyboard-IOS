// sk_p10_sozlesme_zod — I-P10a-1 SÖZLEŞME PROBU (P10-PLAN §3 ders 4 · P09 grafik 400 dersi). Nöbet değildir;
// `sk_train_guard` T10 her koşuda Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür>
// <istekler>`). Sınanan iki yön:
//   (1) iOS fikstürü (çözüm probunun girdisi) Server S-P10 Zod şemalarından geçer — önizleme, görünür durum, kart `tahmin`.
//   (2) iOS'un KURDUĞU istekler (`SKTrainIkiliIstek`, swiftc ile koşan `sk_p10_t9_probe` yazar): her önizleme sorgusu
//       `IkiliOnizlemeSorgusuSemasi`ndan, her kilit gövdesi `TurAcGovdesiSemasi` + `IkiliKararGovdesiSemasi`ndan geçer.
//       Sembol yalnız coin kodu (Server `USDT` ekini reddeder).
// Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`; düşen her örnek `✕` satırı.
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
  const r = sema.safeParse(veri);
  if (!r.success) {
    dusen += 1;
    console.log(`  ✕ ${ad}: ${r.error.issues.slice(0, 2).map((x: H) => `${x.path.join('.')} ${x.message}`).join(' · ')}`);
  }
}
for (const o of F.onizleme) sina(S.IkiliOnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.IkiliGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.kart) sina(S.DersKartiDtoSemasi.shape.tahmin, o.tahmin, `fikstür kart ${o.ad}`);
for (const q of I.sorgular) sina(S.IkiliOnizlemeSorgusuSemasi, q, `iOS önizleme sorgusu ${JSON.stringify(q)}`);
for (const g of I.govdeler) {
  sina(S.TurAcGovdesiSemasi, g, `iOS tur gövdesi ${g.karar?.a}/${g.karar?.b} ${g.karar?.tahminAdim}`);
  sina(S.IkiliKararGovdesiSemasi, g.karar, `iOS kilit kararı ${g.karar?.a}/${g.karar?.b} ${g.karar?.tahminAdim}`);
}
// Vakum: şema gerçekten reddediyor mu (parite adı ve ondalık adım KIRMIZI olmalı).
const ret = [
  S.IkiliOnizlemeSorgusuSemasi.safeParse({ a: 'BTCUSDT', b: 'ETH' }).success,
  S.IkiliKararGovdesiSemasi.safeParse({ a: 'BTC', b: 'ETH', pencereMs: 1, tahminAdim: 0.5 }).success,
];
iddia += 1;
if (ret.some(Boolean)) {
  dusen += 1;
  console.log('  ✕ VAKUM: Server şeması parite adını ya da ondalık adımı kabul etti');
}
if (I.sorgular.length < 10 || I.govdeler.length < 50) {
  dusen += 1;
  console.log(`  ✕ VAKUM: iOS istek sayısı ${I.sorgular.length} sorgu · ${I.govdeler.length} gövde (< 10 · < 50)`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
