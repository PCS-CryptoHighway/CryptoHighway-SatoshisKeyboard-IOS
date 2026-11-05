// sk_p10_karne_fikstur_uret — `sk_p10_karne_fikstur.json` üreticisi (iOS I-P10b · P09 Z7 emsali). Nöbet değildir.
// Server'ın KENDİ kodu: `ikiliEki.karne` (kalip.kayit.ts) · tahminler kalıbın akışıyla (`ikiliKalibi.ac` + `kararVer`,
// kaçan seri `denemeUygula`) gerçek Binance 1d vektöründen (tests/sk/train/vektorler/p10.json; seri `seridenOlc`).
// Koşum: `sk_p10_karne_fikstur_uret.sh` bu dosyayı Server `tests/sk/`e geçici kopyalar, DB'siz jest ile koşar ve siler.
import fs from 'fs';
import path from 'path';
import type { Mum } from '../../src/features/market/klines.service';
import type { DersSabitleri } from '../../src/features/sk-train/kalip.arayuz';
import { trainKalipKaydi } from '../../src/features/sk-train/kalip.kayit';
import { denemeUygula, ikiliKalibi, ikiliSabitleri, seridenOlc, tahminDegeri, type IkiliTurDurumu } from '../../src/features/sk-train/kalip/ikili';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const KOK = path.join(__dirname, '../..');
const DERS = JSON.parse(fs.readFileSync(path.join(KOK, 'src/content/sk/train/dersler/p10.json'), 'utf8'));
const V = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/p10.json'), 'utf8'));
const S: DersSabitleri = DERS.sabitler;
const SB = ikiliSabitleri(S);
const mumu = (r: number[]): Mum => ({ openTime: r[0]!, open: r[1]!, high: r[1]!, low: r[1]!, close: r[1]!, volume: 0, closeTime: r[2]! });
const seriOku = (c: string, p: number): Mum[] | null => (V.seriler[`${c}|${p}`] as number[][] | undefined)?.map(mumu) ?? null;
const PENCERELER: number[] = [...new Set<number>(V.olcumler.map((o: H) => o.pencereMs))].sort((x, y) => x - y);
const SAAT = 3_600_000;

type Adim = { a: string; b: string; adim: number; pencere?: number; eksik?: 'b' };
/**
 * Bir seferin tek turu, kalıbın kendi akışıyla: her kilit `seridenOlc` (gerçek seri; `eksik` verilirse B serisi
 * gelmemiş sayılır → `bekliyor`) + `ac`/`kararVer`. Kilit anı pencerenin gün sınırından saatler sonra (PENCERE_ESKI yok).
 */
function tur(id: string, adimlar: Adim[], pencere = PENCERELER[PENCERELER.length - 1]!, basSaat = 9, voidEt = false) {
  let d: IkiliTurDurumu | null = null;
  let durum: H = 'ACIK';
  adimlar.forEach((x, i) => {
    // `voidEt`: bekleyen tahmin bir sonraki kilitten ÖNCE tavanında VOID olur (BEKLEYEN_VAR kapısı — pilotta tek açık tahmin).
    if (voidEt && d && d.tahminler.some((y) => y.st === 'bekliyor')) d = tavanaDek({ durum, durumVerisi: d }).durumVerisi;
    const p = x.pencere ?? pencere;
    const simdiMs = p + (basSaat + i) * SAAT + 7 * 60_000 * (i + 1);
    const sonuc = seridenOlc(SB, seriOku(x.a, p), x.eksik ? null : seriOku(x.b, p), p);
    const karar = { id: `${id}-${i + 1}`, a: x.a, b: x.b, pencereMs: p, tahminAdim: x.adim, tahmin: tahminDegeri(SB, x.adim), baglam: { simdiMs, n: i + 1, sonuc } };
    if (!d) {
      d = ikiliKalibi.ac(S, karar, null).durumVerisi;
    } else {
      const g: H = { kalip: 'ikili', durum, sembol: 'BTCUSDT', aralik: '-', karar: {}, durumVerisi: d, acilisMumMs: null, sonIslenenMumMs: null, dolumlar: [], oyuncuKarari: true };
      const a = ikiliKalibi.kararVer!(S, g, karar, null, simdiMs);
      d = a.durumVerisi;
      durum = a.durum;
    }
  });
  return { durum, durumVerisi: d ?? { tahminler: [] } };
}

/** Bekleyen tahmini kaçan seri tavanına dek dener (30 sn ritim, seri hep eksik) → kalıbın kendi `void`i. */
function tavanaDek(t: { durum: H; durumVerisi: IkiliTurDurumu }) {
  const i = t.durumVerisi.tahminler.findIndex((x) => x.st === 'bekliyor');
  let x = t.durumVerisi.tahminler[i]!;
  let simdi = x.sonDenemeMs;
  while (x.st === 'bekliyor') {
    simdi += SB.DENEME_MS;
    x = denemeUygula(SB, x, { olcum: null, eksik: 'b' }, simdi);
  }
  const tahminler = t.durumVerisi.tahminler.map((y, j) => (j === i ? x : y));
  return { durum: t.durum, durumVerisi: { tahminler } };
}

const ozet = (t: { durum: H; durumVerisi: unknown }) => ({ durum: t.durum, oyuncuKarari: true, netP1x: null, sonuc: null, durumVerisi: t.durumVerisi });

it('P10 karne fikstürü', () => {
  const ek = trainKalipKaydi().find((k) => k.id === 'ikili')!;
  const karne = (durum: H, turlar: H[], dersTurlari: H[]) => ek.karne!(S, { dersId: 'P10', durum, baslangicP1x: 0, turlar, dersTurlari });
  const P = PENCERELER;
  // Plan §3 canlı pencere A: 2 PAXG çifti GEVŞEK + 3 BİRLİKTE çifti > +0,5 → isabet 5 > tembel 3 → EVET.
  const kazanan = ozet(tur('k', [
    { a: 'BTC', b: 'ETH', adim: 16 }, { a: 'BTC', b: 'PAXG', adim: 0 }, { a: 'ETH', b: 'SOL', adim: 14 },
    { a: 'SOL', b: 'PAXG', adim: 2 }, { a: 'BTC', b: 'SOL', adim: 18 },
  ]));
  // Pencere B: hepsi BİRLİKTE sürgüsü (2'si PAXG) → isabet 3 = tembel 3 → HAYIR (eşitlik kazanmaz).
  const berabere = ozet(tur('e', [
    { a: 'BTC', b: 'ETH', adim: 16 }, { a: 'ETH', b: 'PAXG', adim: 16 }, { a: 'SOL', b: 'JUP', adim: 16 },
    { a: 'BTC', b: 'PAXG', adim: 16 }, { a: 'ETH', b: 'JUP', adim: 16 },
  ], P[P.length - 2]!));
  // TERS tahmini (sürgü < −0,5) — gerçek veride TERS ölçüm yok (plan: ölçüldü); tahmin bölgesi TERS, ölçüm BİRLİKTE → ISKA.
  const ters = ozet(tur('t', [
    { a: 'BTC', b: 'JUP', adim: -14 }, { a: 'SOL', b: 'ETH', adim: -20 }, { a: 'BTC', b: 'PAXG', adim: 6 },
    { a: 'ETH', b: 'SOL', adim: 20 }, { a: 'SOL', b: 'PAXG', adim: -4 },
  ], P[P.length - 3]!));
  // Sefer sürüyor: 2 ölçülen (bir isabet, bir ıska) + 1 bekliyor (B serisi gelmedi; deneme 1).
  const ara = ozet(tur('a', [{ a: 'ETH', b: 'SOL', adim: 12 }, { a: 'BTC', b: 'PAXG', adim: 12 }, { a: 'SOL', b: 'JUP', adim: 10, eksik: 'b' }]));
  // Kaçan seri tavanı: 3 ölçülen + 1 VOID (tur ACIK, VOID sayılmaz).
  const voidT = ozet(tavanaDek(tur('v', [
    { a: 'BTC', b: 'ETH', adim: 16 }, { a: 'ETH', b: 'PAXG', adim: 0 }, { a: 'SOL', b: 'PAXG', adim: 8 }, { a: 'BTC', b: 'JUP', adim: 12, eksik: 'b' },
  ])));
  // 14 gün yeni kilit yok → SURESI_DOLDU (2 ölçülen; sebep satırı `train:p10.sure.kapandi`).
  // Biten tur, hiç isabet yok: TERS sürgü BİRLİKTE çiftlerde + BİRLİKTE sürgü PAXG (GEVŞEK) çiftlerinde → 0 > 3 değil → HAYIR.
  const sifir = ozet(tur('z', [
    { a: 'BTC', b: 'ETH', adim: -14 }, { a: 'BTC', b: 'PAXG', adim: 16 }, { a: 'ETH', b: 'SOL', adim: -12 },
    { a: 'SOL', b: 'PAXG', adim: 14 }, { a: 'BTC', b: 'SOL', adim: -16 },
  ], P[P.length - 4]!));
  // Uzun defter: 3 ölçülen + 4 VOID (her biri sonraki kilitten önce tavanında) → 7 tahmin, defter en yeni 6'yı gösterir.
  const uzun = ozet(tur('u', [
    { a: 'BTC', b: 'ETH', adim: 16 }, { a: 'ETH', b: 'JUP', adim: 10, eksik: 'b' }, { a: 'SOL', b: 'PAXG', adim: 4 },
    { a: 'BTC', b: 'JUP', adim: 12, eksik: 'b' }, { a: 'SOL', b: 'JUP', adim: 12, eksik: 'b' }, { a: 'BTC', b: 'SOL', adim: 18 },
    { a: 'ETH', b: 'JUP', adim: 14, eksik: 'b' }, { a: 'BTC', b: 'ETH', adim: 2 },
  ], P[P.length - 1]!, 4, true));
  const sure = ozet(tur('s', [{ a: 'BTC', b: 'SOL', adim: 16 }, { a: 'ETH', b: 'PAXG', adim: 4 }], P[0]!));
  const out = {
    sunucu: `Server ${process.env.SK_P10_SUNUCU ?? '?'} · ikiliEki.karne (kalip.kayit.ts) · vektör tests/sk/train/vektorler/p10.json (gerçek Binance 1d)`,
    durumlar: [
      { ad: 'bos', karne: karne('ACIK', [], []) },
      { ad: 'ara', karne: karne('ACIK', [ara], [ara]) },
      { ad: 'void', karne: karne('ACIK', [voidT], [kazanan, voidT]) },
      { ad: 'kazanan', karne: karne('BITTI', [kazanan], [kazanan]) },
      { ad: 'berabere', karne: karne('BITTI', [berabere], [kazanan, berabere]) },
      { ad: 'ters', karne: karne('BITTI', [ters], [kazanan, berabere, ters]) },
      { ad: 'sure', karne: karne('SURESI_DOLDU', [sure], [sure]) },
      { ad: 'sifir', karne: karne('BITTI', [sifir], [sifir]) },
      { ad: 'uzun', karne: karne('ACIK', [uzun], [uzun]) },
    ],
  };
  // Akışın kendisi sınanır: üretilen durumlar beklenen turları taşıyor mu (yanlış fikstür yazılmaz).
  expect([kazanan.durum, berabere.durum, ters.durum, ara.durum, voidT.durum, sure.durum, sifir.durum, uzun.durum]).toEqual(['KAPANDI', 'KAPANDI', 'KAPANDI', 'ACIK', 'ACIK', 'ACIK', 'KAPANDI', 'ACIK']);
  fs.writeFileSync(process.env.SK_P10_CIKTI!, JSON.stringify(out, null, 1));
});
