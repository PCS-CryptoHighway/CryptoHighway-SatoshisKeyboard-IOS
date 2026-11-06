// sk_p14_sozlesme_zod — I-P14a SÖZLEŞME PROBU (P14-PLAN §3; P11 `sk_p11_sozlesme_zod` emsali). Nöbet değildir;
// `sk_p14_gosterge_guard` G9 her koşuda Server'ın KENDİ tsx'iyle, Server kökünde çalıştırır. İki kip:
//   uret <kök> <çıktı>    — Server'ın GERÇEK `p14Onizlemesi`ni (S-P14-2a) koşar; gösterge dolu · gösterge yok · ETH
//                           OFFLINE cevapları `P14OnizlemeDtoSemasi`ndan geçirip iOS probuna fikstür yazar (elle fikstür yok).
//   sina <kök> <istekler> — iOS'un KURDUĞU istekler (`SKTrainP14Istek`, swiftc ile koşan `sk_p14_t9_probe` yazar): her
//                           önizleme sorgusu `P14OnizlemeSorgusuSemasi`, her tur gövdesi `TurAcGovdesiSemasi` +
//                           `P14KarariSemasi` (`.strict()`, `secim` zorunlu, `gunler` istemciden YOK) geçer; vakum retleri.
// Girdi mumları sentetik günlük kapanıştır (Server testinin `sk-train-kalip-p14` önizleme vakasıyla aynı biçim): bu ürün
// verisi değil, Server fonksiyonunun girdisidir. Çıktı son satırı: `ZOD <iddia> DUSEN <düşen>`.
import fs from 'fs';
import path from 'path';

const [kip, kok, dosya] = process.argv.slice(2);
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const S = require(path.join(kok!, 'src/features/sk-train/train.schema.ts'));
// eslint-disable-next-line @typescript-eslint/no-var-requires, @typescript-eslint/no-require-imports
const K = require(path.join(kok!, 'src/features/sk-train/kalip/zamana-yayma-p14.ts'));
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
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
function ret(kosul: boolean, ad: string) {
  iddia += 1;
  if (kosul) {
    dusen += 1;
    console.log(`  ✕ VAKUM: ${ad}`);
  }
}

const GUN = 864e5;
const s = (deger: string | number) => ({ deger, kaynakIzi: 'UCT88WB1' });
// P14-PLAN §3 «Ders sabitleri» (Server testi `sk-train-kalip-p14` ile aynı küme).
const SAB = {
  FEE: s(0.001), SEMBOLLER: s('BTCUSDT,ETHUSDT,SOLUSDT'), TUTARLAR: s('1000,5000,10000'), ADIMLAR: s('7,14,30,60'), ARALIKLAR: s('1m,1h,1d'),
  CFG_SYM: s('BTCUSDT'), CFG_AMOUNT: s(5000), CFG_N: s(30), CFG_IV: s('1d'), BERABERE: s(0.001),
  GOSTERGE_PENCERE: s('60,1000'), ALIM_BOLGESI: s(25), HIZ_EGRISI: s('0:10,10:5,25:1'), YETIS_KAT: s(2), MIN_DOLUM: s(1), BASLANGICLAR: s('gentle,catch'),
};

async function uret() {
  const simdi = 2_000 * GUN + 5_000;
  const mumlar = Array.from({ length: 100 }, (_, i) => ({ openTime: (1_900 + i) * GUN, closeTime: (1_901 + i) * GUN - 1, open: 1, high: 1, low: 1, close: 100 + (i % 11), volume: 0 }));
  const b = (m: H, sorgu: Record<string, unknown>) => ({
    sabitler: SAB, sorgu, simdiMs: simdi, kapanmisMumlar: async () => m,
    canli: async (x: string) => (x === 'ETHUSDT' ? null : { sembol: x, fiyat: x === 'BTCUSDT' ? 101 : 99.5, zamanMs: simdi - 500 }),
  });
  const vakalar: [string, H, Record<string, unknown>][] = [
    ['dolu-varsayilan', mumlar, {}],
    ['dolu-14-catch', mumlar, { adim: '14', baslangic: 'catch' }],
    ['dolu-sol-1h', mumlar, { sembol: 'SOLUSDT', tutar: '10000', adim: '7', aralik: '1h' }],
    ['gosterge-yok', null, {}],
    ['eth-offline', mumlar, { sembol: 'ETHUSDT' }],
  ];
  const onizleme = [];
  for (const [ad, m, q] of vakalar) {
    const yanit = await K.p14Onizlemesi(b(m, q));
    sina(S.P14OnizlemeDtoSemasi, yanit, `Server önizlemesi ${ad}`);
    onizleme.push({ ad, yanit: JSON.parse(JSON.stringify(yanit)) });
  }
  ret(onizleme[3]!.yanit.gosterge !== null, 'günler yokken gösterge null değil');
  ret(onizleme[4]!.yanit.canli.ETHUSDT !== null, 'ETH canlı fiyatı null değil');
  fs.writeFileSync(dosya!, JSON.stringify({ onizleme }));
}

// 375 pt kare fikstürü (I-P14a görsel kabul): Server'ın GERÇEK `p14Onizlemesi`, girdi Server'ın kendi gerçek günlük
// kapanış vektörü (`tests/sk/train/vektorler/p10.json`, BTC/ETH/SOL son 120 gün). Canlı fiyat yerine her sembolün SON
// kapanışı (ImageRenderer ağsız çizer; değer gerçek bir kapanıştır, uydurma değil). Varsayılan plan (CFG_*, ilk başlangıç).
async function kare() {
  const V: H = JSON.parse(fs.readFileSync(path.join(kok!, 'tests/sk/train/vektorler/p10.json'), 'utf8'));
  const seri = (kod: string) => {
    const anahtar = Object.keys(V.seriler).filter((k) => k.startsWith(kod + '|')).sort().pop()!;
    return (V.seriler[anahtar] as [number, number, number][]).map(([t, c, T]) => ({ openTime: t, closeTime: T, open: c, high: c, low: c, close: c, volume: 0 }));
  };
  const mum: Record<string, H> = { BTCUSDT: seri('BTC'), ETHUSDT: seri('ETH'), SOLUSDT: seri('SOL') };
  const simdi = Math.max(...Object.values(mum).map((m: H) => m[m.length - 1].closeTime)) + 1 + 6 * 36e5;
  const yanit = await K.p14Onizlemesi({
    sabitler: SAB, sorgu: {}, simdiMs: simdi, kapanmisMumlar: async (x: string) => mum[x] ?? null,
    canli: async (x: string) => (mum[x] ? { sembol: x, fiyat: mum[x][mum[x].length - 1].close, zamanMs: simdi - 500 } : null),
  });
  sina(S.P14OnizlemeDtoSemasi, yanit, 'Server kare önizlemesi');
  ret(yanit.gosterge === null, 'kare önizlemesinde gösterge yok');
  fs.writeFileSync(dosya!, JSON.stringify(yanit));
}

function denetle() {
  const I: H = JSON.parse(fs.readFileSync(dosya!, 'utf8'));
  for (const q of I.sorgular) sina(S.P14OnizlemeSorgusuSemasi, q, `iOS önizleme sorgusu ${JSON.stringify(q)}`);
  for (const g of I.govdeler) {
    sina(S.TurAcGovdesiSemasi, g, `iOS tur gövdesi ${JSON.stringify(g.karar)}`);
    sina(K.P14KarariSemasi, g.karar, `iOS P14 kararı ${JSON.stringify(g.karar)}`);
  }
  const tam = { sembol: 'BTCUSDT', tutar: 5000, adim: 30, aralik: '1d', baslangic: 'gentle', secim: 'flat' };
  ret(K.P14KarariSemasi.safeParse({ ...tam, secim: undefined }).success, 'P14KarariSemasi SEÇİMsiz gövdeyi kabul etti');
  ret(K.P14KarariSemasi.safeParse({ ...tam, gunler: [] }).success, 'P14KarariSemasi istemcinin gün listesini kabul etti');
  ret(K.P14KarariSemasi.safeParse({ ...tam, parca: 7 }).success, 'P14KarariSemasi P06 `parca`yı kabul etti');
  ret(S.P14OnizlemeSorgusuSemasi.safeParse({ parca: '7' }).success, 'P14 önizleme sorgusu P06 `parca`yı kabul etti');
  ret(I.sorgular.length < 20 || I.govdeler.length < 20, `iOS istek sayısı ${I.sorgular.length} sorgu · ${I.govdeler.length} gövde (< 20)`);
}

(async () => {
  if (kip === 'uret') await uret();
  else if (kip === 'sina') denetle();
  else if (kip === 'kare') await kare();
  else {
    console.log(`  ✕ bilinmeyen kip ${kip}`);
    dusen += 1;
  }
  console.log(`ZOD ${iddia} DUSEN ${dusen}`);
  process.exit(dusen === 0 ? 0 : 1);
})().catch((e) => {
  console.log(`  ✕ betik çöktü: ${String(e).slice(0, 200)}`);
  console.log(`ZOD ${iddia} DUSEN ${dusen + 1}`);
  process.exit(1);
});
