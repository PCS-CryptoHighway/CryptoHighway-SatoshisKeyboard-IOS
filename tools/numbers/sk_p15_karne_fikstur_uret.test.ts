// sk_p15_karne_fikstur_uret — `sk_p15_karne_fikstur.json` üreticisi (iOS I-P15b · P11 emsali). Nöbet değildir.
// Server'ın KENDİ kodu: `sikismaEki.karne` (kalip.kayit.ts → `sikismaKarnesi` + `p15Cumleleri`) · turlar kalıbın kendi
// geçişleriyle (`sikismaKalibi.ac` → `kararVer` (seçim + iç karar rozeti) → `ilerlet`, Server `sk-train-kalip-p15.test.ts`
// `kapandi` ile aynı) gerçek Binance 15m kaydından (tests/sk/train/vektorler/atr.json). VOID kalıbın kendi puan
// penceresi deliğinden (beklenen mum yerine sonraki → `void: nodata`), giriş ücreti dolumun ücretidir (tur.service toplamı).
// Koşum: `sk_p15_karne_fikstur_uret.sh` bu dosyayı Server `tests/sk/`e geçici kopyalar, DB'siz jest ile koşar ve siler.
import fs from 'fs';
import path from 'path';
import type { Mum } from '../../src/features/market/klines.service';
import { dolumUcretiP1x, type CanliFiyat, type DersSabitleri, type TurGorunumu } from '../../src/features/sk-train/kalip.arayuz';
import { cagriAraligi } from '../../src/features/sk-train/kalip/cagri';
import { akisRozeti, sikismaKalibi, type SikismaAcilisi, type SikismaDurumu } from '../../src/features/sk-train/kalip/sikisma';
import { trainKalipKaydi } from '../../src/features/sk-train/kalip.kayit';
import type { AkisOkumasi } from '../../src/features/sk-train/zorunlu-akis.okuyucu';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const KOK = path.join(__dirname, '../..');
const DERS = JSON.parse(fs.readFileSync(path.join(KOK, 'src/content/sk/train/dersler/p15.json'), 'utf8'));
const S: DersSabitleri = DERS.sabitler;
const IV = 15 * 60_000;
const ATR = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/atr.json'), 'utf8')) as { mumlar: Array<[number, string, string, string, string, number]> };
const MUMLAR: Mum[] = ATR.mumlar.map(([openTime, o, h, l, c, closeTime]) => ({ openTime, open: Number(o), high: Number(h), low: Number(l), close: Number(c), volume: 1, closeTime }));
const FEE = Number((S as H).FEE.deger);

/** Kırılım `b` indeksli mumda (aralık önceki 20 kapanmış mum); farklı pencereler farklı TUTTU/GERİ DÖNDÜ verir. */
function pencere(b: number) {
  const aralik = cagriAraligi(S, MUMLAR.slice(b - 20, b))!;
  const kirilim = MUMLAR[b]!;
  const canli = (fiyat: number): CanliFiyat => ({ sembol: 'BTCUSDT', fiyat, zamanMs: kirilim.openTime + 5_000, kaynak: 'perp-son-islem:1' } as CanliFiyat);
  const acik = (yon: 1 | -1): TurGorunumu<SikismaAcilisi, SikismaDurumu> => {
    const k: SikismaAcilisi = { sembol: 'BTCUSDT', yon, kirilimMumMs: kirilim.openTime, aralikSonMumMs: MUMLAR[b - 1]!.openTime, ust: aralik.ust, alt: aralik.alt, seviye: yon > 0 ? aralik.ust : aralik.alt } as SikismaAcilisi;
    const a = sikismaKalibi.ac(S, sikismaKalibi.dogrula(S, k), canli(yon > 0 ? aralik.ust + 50 : aralik.alt - 50));
    return { kalip: 'sikisma', durum: a.durum, sembol: a.sembol, aralik: a.aralik, karar: k, durumVerisi: a.durumVerisi, acilisMumMs: kirilim.openTime, sonIslenenMumMs: null, dolumlar: a.dolumlar, oyuncuKarari: false } as H;
  };
  const sec = (t: H, secim: string) => {
    const c = secim === 'GEC' ? null : canli(t.karar.yon > 0 ? aralik.ust + 50 : aralik.alt - 50);
    const a = sikismaKalibi.kararVer!(S, t, { secim }, c, kirilim.openTime + 10_000);
    return { ...t, durum: a.durum, durumVerisi: a.durumVerisi, dolumlar: [...t.dolumlar, ...a.dolumlar] };
  };
  return { aralik, kirilim, acik, sec, sonraki: MUMLAR.slice(b, b + 6) };
}

const okuma = (s: number, k: number, kismi = false, ms = 0): AkisOkumasi => ({ sikisan$: s, karsi$: k, nSikisan: s > 0 ? 2 : 0, nKarsi: k > 0 ? 1 : 0, kismi, kapsamBas: ms - IV, altSinir: true });
type Rozet = 'on' | 'off' | 'part';
const rozet = (r: Rozet, ms: number) => akisRozeti(r === 'on' ? okuma(5000, 1000, false, ms) : r === 'off' ? okuma(0, 0, false, ms) : null);
const ucret = (dolumlar: H[]) => dolumlar.reduce((a, d) => a + Number(d.ucretP1x ?? dolumUcretiP1x(d.fiyat, d.adet, FEE)), 0);

/** Seçimli kapanan çağrı (Server testi `kapandi`): seçim → iç karar rozeti → 5. kapanışa dek mumlar. */
function kapandi(b: number, yon: 1 | -1, secim: 'GIT' | 'TERS' | 'GEC', r: Rozet) {
  const p = pencere(b);
  const t = p.sec(p.acik(yon), secim);
  const dv = sikismaKalibi.kararVer!(S, t, { akis: rozet(r, p.kirilim.openTime), takerPayi: null }, null, p.kirilim.openTime + 11_000).durumVerisi;
  const a = sikismaKalibi.ilerlet(S, { ...t, durumVerisi: dv }, p.sonraki);
  return { durum: a.durum, ucretP1x: ucret([...t.dolumlar, ...a.dolumlar]), sonuc: a.sonuc as Record<string, unknown> };
}

/** Seçimsiz çağrı (Server testi): ilk kapanmış mumda YOK, süre sonunda iç karar, sayılmaz, ücret 0. */
function secimsiz(b: number, yon: 1 | -1, r: Rozet) {
  const p = pencere(b);
  const t = p.acik(yon);
  const ilk = sikismaKalibi.ilerlet(S, t, [p.kirilim]);
  const ic = sikismaKalibi.kararVer!(S, { ...t, durumVerisi: ilk.durumVerisi }, { akis: rozet(r, p.kirilim.openTime), takerPayi: null }, null, p.kirilim.openTime + IV);
  const son = sikismaKalibi.ilerlet(S, { ...t, durumVerisi: ic.durumVerisi }, p.sonraki.slice(1));
  return { durum: son.durum, ucretP1x: 0, sonuc: son.sonuc as Record<string, unknown> };
}

/** VOID: kalıbın puan penceresi deliği (beklenen mum yerine sonraki) → `void: nodata`; giriş ücreti ödendi, kalır. */
function bosluk(b: number) {
  const p = pencere(b);
  const t = p.sec(p.acik(1), 'GIT');
  const a = sikismaKalibi.ilerlet(S, t, [p.kirilim, p.sonraki[1]!, p.sonraki[3]!]);
  return { durum: a.durum, ucretP1x: ucret(t.dolumlar), sonuc: a.sonuc as Record<string, unknown> };
}

/**
 * Kopuş VOID'i: Server `tur.service` `voidEt(t.id, KOPUS_VOID_NEDENI, { canliTaze }, an)` — sikisma `kismiVoid` taşımaz →
 * `sonuc: { void: 'offline', canliTaze: false }`, dolum yok (karar penceresinde seçimsiz kopuş, ücret 0). Kalıp kancası DB
 * ister; şekli `sk_p15_karne_guard` R yasası `tur.service.ts`ten çapalar (`KOPUS_VOID_NEDENI = 'offline'` · `{ void: neden, ...ayrinti }`).
 */
const kopus = () => ({ durum: 'VOID', ucretP1x: 0, sonuc: { void: 'offline', canliTaze: false } as Record<string, unknown> });

it('P15 karne fikstürü', () => {
  const ek = trainKalipKaydi().find((k) => k.id === 'sikisma')!;
  const karne = (durum: string, turlar: H[]) => ek.karne!(S, { dersId: 'P15', durum, turlar } as H);
  // Pencereler: atr.json'da 20 mumluk aralığın ardından gelen kırılım mumları (farklı sonuçlar için dağınık).
  const ara = [kapandi(20, 1, 'GIT', 'on'), kapandi(40, -1, 'TERS', 'off'), kapandi(60, 1, 'GEC', 'part'), secimsiz(50, -1, 'part'), bosluk(30)];
  const bitti = [kapandi(20, 1, 'GIT', 'on'), kapandi(20, -1, 'GIT', 'on'), kapandi(40, -1, 'TERS', 'off'), kapandi(60, 1, 'TERS', 'part'),
    kapandi(70, -1, 'GEC', 'on'), secimsiz(50, -1, 'off'), bosluk(30), kopus()];
  const kop = [kapandi(20, 1, 'GIT', 'on'), kopus()];
  // `SKKarne.p15VoidSebepleri` ile aynı okuma: seferin VOID turlarının `sonuc.void`u (sayı yok).
  const sebep = (t: H[]) => t.filter((x) => x.durum === 'VOID').map((x) => x.sonuc.void);
  const out = {
    sunucu: `Server ${process.env.SK_P15_SUNUCU ?? '?'} · sikismaEki.karne (kalip.kayit.ts → sikismaKarnesi + p15Cumleleri) · turlar sikismaKalibi ac/kararVer/ilerlet · mumlar tests/sk/train/vektorler/atr.json (gerçek Binance 15m)`,
    ucretOrani: FEE,
    // 534 defter KANON'unun P15 turları buradan alınır (Server'ın yazdığı `sonuc` aynen; `durum` · `netP1x` kalıbın).
    turOrnekleri: { ara, bitti },
    durumlar: [
      { ad: 'bos', durum: 'ACIK', karne: karne('ACIK', []), voidSebepleri: [] },
      // Sefer sürüyor: GİT on · TERS off · GEÇ part · seçimsiz (YOK) · VOID nodata — cümle yok.
      { ad: 'ara', durum: 'ACIK', karne: karne('ACIK', ara), voidSebepleri: sebep(ara) },
      // Sefer sürüyor, tek VOID kopuştan (offline): dipnot «bağlantı koptu», «borsa kaydı gelmedi» DEĞİL.
      { ad: 'kopus', durum: 'ACIK', karne: karne('ACIK', kop), voidSebepleri: sebep(kop) },
      // Bitti: 5 sayılan + seçimsiz + VOID → cümle sayılanlardan.
      { ad: 'bitti', durum: 'BITTI', karne: karne('BITTI', bitti), voidSebepleri: sebep(bitti) },
      // Bitti ama yalnız seçimsiz çağrılar: sayılan yok → cümle yok; NET «—».
      { ad: 'hepsiYok', durum: 'BITTI', karne: karne('BITTI', [secimsiz(50, -1, 'part'), secimsiz(40, 1, 'on')]), voidSebepleri: [] },
    ],
  };
  const k = Object.fromEntries(out.durumlar.map((x) => [x.ad, x.karne as H]));
  // Akışın kendisi sınanır (yanlış fikstür yazılmaz).
  expect([k.bos.kirilim, k.ara.kirilim, k.ara.void.n, k.bitti.kirilim, k.bitti.void.n, k.hepsiYok.kirilim, k.kopus.void.n, k.kopus.void.ucretP1x]).toEqual([0, 4, 1, 6, 2, 2, 1, 0]);
  expect(out.durumlar.map((x) => x.voidSebepleri)).toEqual([[], ['nodata'], ['offline'], ['nodata', 'offline'], []]);
  expect([k.ara.cumle, Array.isArray(k.bitti.cumle) && k.bitti.cumle.length > 0, k.hepsiYok.cumle, k.hepsiYok.secim.YOK.n]).toEqual([null, true, null, 2]);
  expect([k.ara.akis.on.n, k.ara.akis.off.n, k.ara.akis.part.n]).toEqual([1, 1, 2]);
  expect(k.bitti.tuttu > 0 && k.bitti.geriDondu > 0).toBe(true);
  expect(k.ara.void.ucretP1x > 0).toBe(true);
  fs.writeFileSync(process.env.SK_P15_CIKTI!, JSON.stringify(out, null, 1));
});
