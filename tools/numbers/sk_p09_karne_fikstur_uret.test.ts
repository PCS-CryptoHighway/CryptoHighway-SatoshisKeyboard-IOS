// sk_p09_karne_fikstur_uret — `sk_p09_karne_fikstur.json` üreticisi (iOS I-P09b · denetim Z7). Nöbet değildir.
// Server'ın KENDİ kodu: `rejimEki.karne` (kalip.kayit.ts) · okumalar kalıbın akışıyla (`rejimKalibi.ac` + `ilerlet`)
// gerçek BTCUSDT 15m vektöründen (tests/sk/train/vektorler/p09.json). Koşum: `sk_p09_karne_fikstur_uret.sh` bu dosyayı
// Server `tests/sk/`e geçici kopyalar, `npm run -s test:file` ile koşar ve siler (Server ağacına kalıcı yazmaz).
import fs from 'fs';
import path from 'path';
import type { Mum } from '../../src/features/market/klines.service';
import type { CanliFiyat, DersSabitleri, TurGorunumu } from '../../src/features/sk-train/kalip.arayuz';
import { trainKalipKaydi } from '../../src/features/sk-train/kalip.kayit';
import { beklenenKutuSonMumMs, rejimKalibi, rejimKismiVoid, rejimSabitleri, type Okuma, type RejimKarariIc, type RejimTurDurumu } from '../../src/features/sk-train/kalip/rejim';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const KOK = path.join(__dirname, '../..');
const DERS = JSON.parse(fs.readFileSync(path.join(KOK, 'src/content/sk/train/dersler/p09.json'), 'utf8'));
const V = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/p09.json'), 'utf8'));
const S: DersSabitleri = DERS.sabitler;
const SB = rejimSabitleri(S);
const mum = (r: (number | string)[]): Mum => ({ openTime: +r[0]!, open: +r[1]!, high: +r[2]!, low: +r[3]!, close: +r[4]!, volume: r.length > 6 ? +r[5]! : 0, closeTime: +r[r.length - 1]! });
const MUMLAR: Mum[] = V.mumlar15m.map(mum);
const OK = (id: string) => V.okumalar.find((z: H) => z.id === id);
const oncesi = (lockT: number) => MUMLAR.filter((m) => m.closeTime < lockT).slice(-(SB.NK + 1));
const pencere = (z: { winStart: number; winEnd: number }) => MUMLAR.filter((m) => m.openTime >= z.winStart && m.openTime < z.winEnd);
const canli = (zamanMs: number): CanliFiyat => ({ sembol: 'BTCUSDT', fiyat: 80000, zamanMs });
function gor(d: RejimTurDurumu, son: number | null): TurGorunumu<RejimKarariIc, RejimTurDurumu> {
  return { kalip: 'rejim', durum: 'ACIK', sembol: 'BTCUSDT', aralik: '15m', karar: {} as RejimKarariIc, durumVerisi: d, acilisMumMs: null, sonIslenenMumMs: son, dolumlar: [], oyuncuKarari: true };
}
/** Kalıbın kendi akışı: kilit (`ac`) + penceresindeki kapanmış mumlar tek tek (`ilerlet`); `kac` mumda durursa okuma sürer. */
function kosu(id: string, rejim: 'TREND' | 'YATAY', n: number, kac = Infinity): Okuma {
  const lockT = OK(id).kilitMs;
  const k = rejimKalibi.dogrula(S, { id, rejim, kutuSonMumMs: beklenenKutuSonMumMs(SB, lockT), baglam: { mumlar: oncesi(lockT), n: 1 } });
  let d = rejimKalibi.ac(S, k, canli(lockT)).durumVerisi;
  let son: number | null = null;
  for (const m of pencere(d.okumalar[0]!).slice(0, kac)) { d = rejimKalibi.ilerlet(S, gor(d, son), [m]).durumVerisi; son = m.openTime; }
  return { ...d.okumalar[0]!, n };
}
/** KARAR 140: penceresindeki 6. mumun kaydı yok → kalıbın kendi `rejimKismiVoid`i. */
function bosalt(z: Okuma): Okuma { const c = { ...z }; rejimKismiVoid(SB, [c], c.winStart + 5 * SB.IVMS, 'KAYIT'); return c; }
const ozet = (okumalar: Okuma[], durum: H) => ({ durum, oyuncuKarari: true, netP1x: null, sonuc: null, durumVerisi: { okumalar } });

it('P09 karne fikstürü', () => {
  const ek = trainKalipKaydi().find((k) => k.id === 'rejim')!;
  const karne = (durum: H, turlar: H[], dersTurlari: H[]) => ek.karne!(S, { dersId: 'P09', durum, baslangicP1x: 0, turlar, dersTurlari });
  const seri = [kosu('k1', 'YATAY', 1), kosu('k3', 'TREND', 2), kosu('k2', 'TREND', 3)];
  const seriT = ozet(seri, 'KAPANDI');
  const voidT = ozet([kosu('k4', 'TREND', 1), kosu('k5', 'YATAY', 2), bosalt(kosu('k6', 'YATAY', 3, 5))], 'VOID');
  const acik = ozet([kosu('k10', 'YATAY', 1), kosu('k8', 'TREND', 2), kosu('k11', 'TREND', 3, 6)], 'ACIK');
  const tek = ozet([kosu('k12', 'TREND', 1, 3)], 'ACIK');
  const out = {
    sunucu: `Server ${process.env.SK_P09_SUNUCU ?? '?'} · rejimEki.karne (kalip.kayit.ts) · vektör tests/sk/train/vektorler/p09.json (gerçek BTCUSDT 15m)`,
    durumlar: [
      { ad: 'bos', karne: karne('ACIK', [], []) },
      { ad: 'tek-sure', karne: karne('ACIK', [tek], [tek]) },
      { ad: 'seri', karne: karne('BITTI', [seriT], [seriT]) },
      { ad: 'void', karne: karne('BITTI', [voidT], [voidT]) },
      { ad: 'ikinci-acik', karne: karne('ACIK', [acik], [seriT, acik]) },
      { ad: 'ucuncu-void', karne: karne('BITTI', [voidT], [seriT, acik, voidT]) },
    ],
  };
  fs.writeFileSync(process.env.SK_P09_CIKTI!, JSON.stringify(out, null, 1));
});
