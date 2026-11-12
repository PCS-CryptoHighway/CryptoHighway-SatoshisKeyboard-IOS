// sk_p18_sozlesme_zod — I-P18a-1 SÖZLEŞME PROBU (P18-PLAN §3 «Sözleşme» · «Uçlar» · «Hüküm gizliliği»). Nöbet değildir;
// `sk_train_guard` T10 her koşuda Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür> <istekler>`).
// Sınanan: iOS P18 fikstürü (çözüm probunun girdisi) Server S-P18-1m Zod şemalarından geçer — kart `akis` satırı,
// `SeferDto.p18Izleme` (`P18IzlemeSemasi`), görünür durum, karne, önizleme — ve iOS'un KURDUĞU karar gövdeleri
// (`SKTrainAkisIstek.kart` / `.sec`, probun yazdığı dosya) `AkisKarariSemasi`ndan geçer. Vakum: şemalar gerçekten reddediyor mu
// (istemci W yollayamaz, sembol biçimi, okuma listesi, etkin kartta hüküm yok, dX ≤ 1, kesik yalnız true, puan null, şerit ≤ 61,
// hüküm ≤ 5, kart sembol sayısı ≥ 1, kart alanı opsiyonel). Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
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
const kartAkis = S.DersKartiDtoSemasi?.shape?.akis;
for (const o of F.kart) sina(kartAkis, o.yanit, `fikstür kart akis ${o.ad}`);
for (const o of F.izleme) sina(S.P18IzlemeSemasi, o.yanit, `fikstür p18Izleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.AkisGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.karne) sina(S.AkisKarnesiSemasi, o.yanit, `fikstür karne ${o.ad}`);
for (const o of F.onizleme) sina(S.AkisOnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
if (!Array.isArray(I.kararlar) || I.kararlar.length !== 5) {
  iddia += 1;
  dusen += 1;
  console.log(`  ✕ iOS beş karar gövdesi yazmadı (1 kart + 4 seç) (${JSON.stringify(I.kararlar)})`);
}
for (const g of I.kararlar ?? []) sina(S.AkisKarariSemasi, g, `iOS karar gövdesi ${JSON.stringify(g)}`);

const iz = F.izleme.find((o: H) => o.ad === 'dolu')?.yanit?.[0];
const g = F.gorunurDurum.find((o: H) => o.ad === 'cagri')?.yanit;
const k0 = F.karne[0]?.yanit;
const o0 = F.onizleme[0]?.yanit;
const kart0 = F.kart[0]?.yanit;
// Vakum (her biri Server'ın REDDETMESİ gereken gövde; biri bile geçerse şema delik).
const ret: [string, boolean][] = [
  ['şemalar var', !kartAkis || !S.P18IzlemeSemasi || !S.AkisKarariSemasi || !S.AkisHukmuSemasi || !iz || !g || !k0 || !o0 || !kart0],
  ['istemci W yollayamaz', S.AkisKarariSemasi.safeParse({ islem: 'kart', sym: 'BTCUSDT', W: 1762470000000 }).success],
  ['sembol büyük harf', S.AkisKarariSemasi.safeParse({ islem: 'kart', sym: 'btcusdt' }).success],
  ['okuma listesi kapısı', S.AkisKarariSemasi.safeParse({ islem: 'sec', okuma: 'X' }).success],
  ['bilinmeyen eylem', S.AkisKarariSemasi.safeParse({ islem: 'kapat' }).success],
  ['X132 PAY zorunlu', S.AkisOnizlemeDtoSemasi.safeParse({ kalip: 'akis', piyasa: o0.piyasa }).success],
  ['X132 PAY 0–1', S.AkisOnizlemeDtoSemasi.safeParse({ ...o0, piyasaPayi: { ...o0.piyasaPayi, D: 50 } }).success],
  ['seç gövdesi yalnız okuma (.strict)', S.AkisKarariSemasi.safeParse({ islem: 'sec', okuma: 'H', sym: 'BTCUSDT' }).success],
  ['etkin kartta hüküm yok', S.AkisEtkinKartSemasi.safeParse({ ...g.etkinKart, okuma: 'H' }).success],
  ['etkin kart terminal olamaz', S.AkisEtkinKartSemasi.safeParse({ ...g.etkinKart, durum: 'KILITLI' }).success],
  ['dX ≤ 1', S.AkisHukmuSemasi.safeParse({ ...iz.hukumler[0], dX: 1.5 }).success],
  ['kesik yalnız true', S.AkisKesikSemasi.safeParse({ ...iz.hukumler[1], kesik: false }).success],
  ['karne puan null', S.AkisKarnesiSemasi.safeParse({ ...k0, puan: 0 }).success],
  ['hüküm ≤ 5', S.P18IzlemeSemasi.safeParse([{ ...iz, hukumler: Array(6).fill(iz.hukumler[0]) }]).success],
  ['şerit ≤ 61', S.P18IzlemeSemasi.safeParse([{ ...iz, serit: Array(62).fill(iz.serit[0]) }]).success],
  ['önizleme kalıbı akis', S.AkisOnizlemeDtoSemasi.safeParse({ ...o0, kalip: 'itki' }).success],
  ['kart sembol sayısı ≥ 1', kartAkis.safeParse({ ...kart0, sembolSayisi: 0 }).success],
];
// Kart alanı OPSİYONEL (eski build toleransı): alan yokken de geçer.
iddia += 1;
if (!kartAkis?.safeParse(undefined).success) {
  dusen += 1;
  console.log('  ✕ kart `akis` alanı opsiyonel değil (undefined reddedildi)');
}
iddia += 1;
const delik = ret.filter(([, v]) => v).map(([a]) => a);
if (delik.length) {
  dusen += 1;
  console.log(`  ✕ VAKUM: Server şeması kabul etmemesi gerekeni kabul etti: ${delik.join(' · ')}`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
