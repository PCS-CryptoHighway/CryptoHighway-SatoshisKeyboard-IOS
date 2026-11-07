// sk_p16_sozlesme_zod — I-P16a-1 SÖZLEŞME PROBU (P16-PLAN §3 «Sözleşme» · «Uçlar»). Nöbet değildir; `sk_train_guard` T10 her
// koşuda Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır (`tsx <bu dosya> <kök> <fikstür> <istekler>`). Sınanan: iOS P16
// fikstürü (çözüm probunun girdisi) Server S-P16-1m Zod şemalarından geçer — `SeferDto.p16Izleme` (`P16IzlemeSemasi`), görünür
// durum, sonuç, karne, önizleme — ve iOS'un KURDUĞU karar gövdeleri (`SKTrainItkiIstek.karar`, probun yazdığı dosya)
// `ItkiKarariSemasi`ndan geçer. Vakum: şemalar gerçekten reddediyor mu (oyuncu YOK / KARARSIZ gönderemez, gövde yalnız `yol`,
// son itki ≤ 3, gövde yüzdesi ≤ 100, puan null, sonuçta P1X yok, iz 8 hane). Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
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
for (const o of F.izleme) sina(S.P16IzlemeSemasi, o.yanit, `fikstür p16Izleme ${o.ad}`);
for (const o of F.gorunurDurum) sina(S.ItkiGorunurDurumSemasi, o.yanit, `fikstür görünür durum ${o.ad}`);
for (const o of F.sonuc) sina(S.ItkiSonucSemasi, o.yanit, `fikstür sonuç ${o.ad}`);
for (const o of F.karne) sina(S.ItkiKarnesiSemasi, o.yanit, `fikstür karne ${o.ad}`);
for (const o of F.onizleme) sina(S.ItkiOnizlemeDtoSemasi, o.yanit, `fikstür önizleme ${o.ad}`);
if (!Array.isArray(I.kararlar) || I.kararlar.length !== 4) {
  iddia += 1;
  dusen += 1;
  console.log(`  ✕ iOS dört karar gövdesi yazmadı (${JSON.stringify(I.kararlar)})`);
}
for (const g of I.kararlar ?? []) sina(S.ItkiKarariSemasi, g, `iOS karar gövdesi ${JSON.stringify(g)}`);

const iz = F.izleme.find((o: H) => o.ad === 'dolu')?.yanit?.[0];
const g0 = F.gorunurDurum[0]?.yanit;
const k0 = F.karne[0]?.yanit;
const s0 = F.sonuc[0]?.yanit;
const o0 = F.onizleme[0]?.yanit;
// Vakum (her biri Server'ın REDDETMESİ gereken gövde; biri bile geçerse şema delik).
const ret: [string, boolean][] = [
  ['şemalar var', !S.P16IzlemeSemasi || !S.ItkiKarariSemasi || !S.ItkiOlcuSemasi || !iz || !g0 || !k0 || !s0 || !o0],
  ['oyuncu YOK gönderemez', S.ItkiKarariSemasi.safeParse({ yol: 'YOK' }).success],
  ['oyuncu KARARSIZ gönderemez', S.ItkiKarariSemasi.safeParse({ yol: 'KARARSIZ' }).success],
  ['karar gövdesi yalnız yol (.strict)', S.ItkiKarariSemasi.safeParse({ yol: 'DOGRUDAN', yon: 1 }).success],
  ['son itki ≤ 3', S.P16IzlemeSemasi.safeParse([{ ...iz, sonItkiler: [...iz.sonItkiler, iz.sonItkiler[0]] }]).success],
  ['aralık birimi pozitif', S.P16IzlemeSemasi.safeParse([{ ...iz, aralikBirim: 0 }]).success],
  ['gövde yüzdesi ≤ 100', S.ItkiOlcuSemasi.safeParse({ ...iz.buMum, govdeYuzdesi: 100.5 }).success],
  ['yön yalnız ±1', S.ItkiGorunurDurumSemasi.safeParse({ ...g0, yon: 0 }).success],
  ['karne puan null', S.ItkiKarnesiSemasi.safeParse({ ...k0, puan: 0 }).success],
  ['sonuçta P1X yok', S.ItkiSonucSemasi.safeParse({ ...s0, netP1x: 0 }).success],
  ['kaynak izi 8 hane', S.ItkiSonucSemasi.safeParse({ ...s0, kaynakIzi: 'abc' }).success],
  ['önizleme kalıbı itki', S.ItkiOnizlemeDtoSemasi.safeParse({ ...o0, kalip: 'sikisma' }).success],
];
iddia += 1;
const delik = ret.filter(([, v]) => v).map(([a]) => a);
if (delik.length) {
  dusen += 1;
  console.log(`  ✕ VAKUM: Server şeması kabul etmemesi gerekeni kabul etti: ${delik.join(' · ')}`);
}
console.log(`ZOD ${iddia} DUSEN ${dusen}`);
process.exit(dusen === 0 ? 0 : 1);
