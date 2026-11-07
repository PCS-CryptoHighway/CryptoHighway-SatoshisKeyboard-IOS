// sk_p15_sozlesme_zod — I-P15a-1 SÖZLEŞME PROBU (P15-PLAN §3 «Sözleşme» · «Uçlar»). Nöbet değildir; `sk_train_guard` T10 her
// koşuda Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür> <istekler>`). Sınanan: iOS P15
// fikstürü (çözüm probunun girdisi) Server S-P15-1m Zod şemalarından geçer — `SeferDto.p15Izleme` (`P15IzlemeSemasi`), görünür
// durum, sonuç, karne, önizleme — ve iOS'un KURDUĞU karar gövdeleri (`SKTrainSikismaIstek.karar`, probun yazdığı dosya)
// `SikismaKarariSemasi`ndan geçer. Vakum: şemalar gerçekten reddediyor mu (rozet istemciden gelmez, `turId` artık yok, sınıf
// sayılarla tutarlı, puan null, son emir ≤ 4). Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`; düşen her örnek `✕` satırı.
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
for (const o of F.izleme) sina(S.P15IzlemeSemasi, o.yanit, `fikstür p15Izleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.SikismaGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.sonuc) sina(S.SikismaSonucSemasi, o.yanit, `fikstür sonuç ${o.ad}`);
for (const o of F.karne) sina(S.SikismaKarnesiSemasi, o.yanit, `fikstür karne ${o.ad}`);
for (const o of F.onizleme) sina(S.SikismaOnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
// X20 · S-P15-K: ders kartı `akisKapsam` hâlleri (alansız eski Server dahil) DersKartiDtoSemasi'ndan geçer.
for (const o of F.kart ?? []) sina(S.DersKartiDtoSemasi, o.yanit, `fikstür kart ${o.ad}`);
if (!Array.isArray(I.kararlar) || I.kararlar.length !== 3) {
  iddia += 1;
  dusen += 1;
  console.log(`  ✕ iOS üç karar gövdesi yazmadı (${JSON.stringify(I.kararlar)})`);
}
for (const g of I.kararlar ?? []) sina(S.SikismaKarariSemasi, g, `iOS karar gövdesi ${JSON.stringify(g)}`);

const iz = F.izleme[0]?.yanit;
const roz = iz?.cagriRozeti;
const g1 = F.gorunurDurum[1]?.yanit;
const k0 = F.karne[0]?.yanit;
const s0 = F.sonuc[0]?.yanit;
const { cagriRozeti: _c, ...rozetsiz } = iz ?? {};
const { kirilimMumMs: km, ...rozetKimliksiz } = roz ?? {};
// Vakum (her biri Server'ın REDDETMESİ gereken gövde; biri bile geçerse şema delik).
const ret: [string, boolean][] = [
  ['şemalar var', !S.P15IzlemeSemasi || !S.SikismaKarariSemasi || !S.AkisRozetiSemasi || !iz || !roz || !g1 || !k0 || !s0],
  ['karar gövdesi rozet taşıyamaz', S.SikismaKarariSemasi.safeParse({ secim: 'GIT', akis: roz.akis }).success],
  ['karar gövdesi taker payı taşıyamaz', S.SikismaKarariSemasi.safeParse({ secim: 'GIT', takerPayi: 0.5 }).success],
  ['oyuncu YOK gönderemez', S.SikismaKarariSemasi.safeParse({ secim: 'YOK' }).success],
  ['cagriRozeti zorunlu (.strict)', S.P15IzlemeSemasi.safeParse(rozetsiz).success],
  ['cagriRozeti turId değil kirilimMumMs', S.P15IzlemeSemasi.safeParse({ ...iz, cagriRozeti: { ...rozetKimliksiz, turId: 't1' } }).success || km === undefined],
  ['akış sınıfı sayılarla tutarlı', S.AkisRozetiSemasi.safeParse({ ...roz.akis, sinif: 'off' }).success],
  ['okuma yoksa kismi true', S.AkisRozetiSemasi.safeParse({ sinif: 'part', 'sikisan$': null, 'karsi$': null, nSikisan: null, nKarsi: null, kismi: false }).success],
  ['son emir ≤ 4', S.P15IzlemeSemasi.safeParse({ ...iz, sonEmirler: [...iz.sonEmirler, ...iz.sonEmirler] }).success],
  ['karne puan null', S.SikismaKarnesiSemasi.safeParse({ ...k0, puan: 0 }).success],
  ['sonuçta P03 karşı olgusu yok', S.SikismaSonucSemasi.safeParse({ ...s0, karsiOlgu: null }).success],
  ['kart akisKapsam olcum zorunlu', !S.KartAkisKapsamSemasi || S.KartAkisKapsamSemasi.safeParse({}).success],
  ['kart akisKapsam .strict', S.KartAkisKapsamSemasi?.safeParse({ olcum: null, satir: '—' }).success],
  ['görünür durumda taker payı 0…1', S.SikismaGorunurDurumSemasi.safeParse({ ...g1, takerPayi: 1.5 }).success],
];
iddia += 1;
const delik = ret.filter(([, v]) => v).map(([a]) => a);
if (delik.length) {
  dusen += 1;
  console.log(`  ✕ VAKUM: Server şeması kabul etmemesi gerekeni kabul etti: ${delik.join(' · ')}`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
