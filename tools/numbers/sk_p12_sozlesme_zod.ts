// sk_p12_sozlesme_zod — I-P12a-1 SÖZLEŞME PROBU (P12-PLAN §3 «Uçlar»). Nöbet değildir; `sk_train_guard` T10 her koşuda
// Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür>`). Sınanan: iOS P12 fikstürü (çözüm
// probunun girdisi) Server S-P12-1 Zod şemalarından geçer — `/ilerleme` (`IlerlemeDtoSemasi`, üst düzey `kayipAynasi`) ve
// tp-sl görünür durum (`TpSlGorunurDurumSemasi`, `kapatIstegiMs`). Vakum: şemalar gerçekten reddediyor mu.
// Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`; düşen her örnek `✕` satırı.
import fs from 'fs';
import path from 'path';

const [kok, fiksturYolu] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const F: H = JSON.parse(fs.readFileSync(fiksturYolu!, 'utf8'));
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
for (const o of F.ilerleme) sina(S.IlerlemeDtoSemasi, o.yanit, `fikstür ilerleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.TpSlGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
const dolu = F.ilerleme.find((o: H) => o.yanit.kayipAynasi)?.yanit;
const g0 = F.gorunurDurum[0]?.yanit;
const { kayipAynasi: _k, ...aynasiz } = dolu ?? {};
const { kapatIstegiMs: _g, ...istegsiz } = g0 ?? {};
// Vakum: alan zorunlu (`.strict()`), fazla alan (`puan`, K3) ve ham izleme durumu (KARAR 149) yok, ms tamsayı.
const ret = [
  !S.KayipAynasiDtoSemasi,
  !dolu || !g0,
  S.IlerlemeDtoSemasi.safeParse(aynasiz).success,
  S.IlerlemeDtoSemasi.safeParse({ ...dolu, kayipAynasi: { ...dolu.kayipAynasi, puan: 1 } }).success,
  S.IlerlemeDtoSemasi.safeParse({ ...dolu, kayipAynasi: { ...dolu.kayipAynasi, izleme: 'IZLENIYOR' } }).success,
  S.TpSlGorunurDurumSemasi.safeParse(istegsiz).success,
  S.TpSlGorunurDurumSemasi.safeParse({ ...g0, kapatIstegiMs: 1.5 }).success,
];
iddia += 1;
if (ret.some(Boolean)) {
  dusen += 1;
  console.log(`  ✕ VAKUM: Server şeması eksik/fazla alanı kabul etti ya da KayipAynasiDtoSemasi yok (${ret.map(Number).join('')})`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
