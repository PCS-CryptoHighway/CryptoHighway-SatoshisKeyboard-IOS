// sk_p12_karne_fikstur_uret — `sk_p12_karne_fikstur.json` üreticisi (iOS I-P12b · P11 emsali). Nöbet değildir.
// Server'ın KENDİ kodu: `tpSlEki.karne` (kalip.kayit.ts → `p12Karne` + `p12Cumleleri`) · turlar kalıbın motoruyla
// (`BellekTurMotoru` + `tpSlKalibi`; Server `sk-train-kalip-p12.test.ts` `oyna` ile aynı: canlı giriş → elle kipinde istek
// `req` anında ŞİMDİ KAPAT → kanıt → KAPANDI) gerçek BTCUSDT vektöründen (tests/sk/train/vektorler/p12.json; beş defter).
// Elle turların izlemesi motorun kendisiyle: `izlemeIsle` (kayıtlı kanıt → TP/SL) · çözülmeden bırakılırsa `sonra` null
// (izleniyor) · `izlemeVoidEt` (kanıt alınamadı → VOID, vektörün `sinirlar.izlemeVoid` vakası). Sentetik izleme yok.
// Açık turun görünür durumu `tpSlGorunurDurum` (P12 `girisMs` · `kapatIstegiMs`). Ders kartı `dersKarti` (S-P12-3 `aynaYeri`).
// Koşum: `sk_p12_karne_fikstur_uret.sh` bu dosyayı Server `tests/sk/`e geçici kopyalar, DB'siz jest ile koşar ve siler.
import fs from 'fs';
import path from 'path';
import type { Mum } from '../../src/features/market/klines.service';
import { TAZE_MS } from '../../src/features/sk-onboarding/strike.fiyat';
import { BellekTurMotoru, type BellekTur, type DersSabitleri } from '../../src/features/sk-train/kalip.arayuz';
import { trainKalipKaydi } from '../../src/features/sk-train/kalip.kayit';
import { trainIcerigiOku } from '../../src/features/sk-train/icerik.yukleyici';
import { dersKarti, kalipSuresi } from '../../src/features/sk-train/ilerleme.service';
import { aggTradeOrnegi, ornekMi, tpSlGorunurDurum, tpSlKalibi, type P12Karari, type TpSlDurumu } from '../../src/features/sk-train/kalip/tp-sl-tur';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const KOK = path.join(__dirname, '../..');
const DERS = JSON.parse(fs.readFileSync(path.join(KOK, 'src/content/sk/train/dersler/p12.json'), 'utf8'));
const V = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/p12.json'), 'utf8'));
const S: DersSabitleri = DERS.sabitler;
type Satir = [number, number, number, number, number, number, number];
const mum = (r: Satir): Mum => ({ openTime: r[0], open: r[1], high: r[2], low: r[3], close: r[4], volume: r[5], closeTime: r[6] });
const kanitCoz = (x: H[]): Mum => (x[0] === 'a' ? aggTradeOrnegi({ a: x[3], p: x[2], q: 0, T: x[1] }) : mum(x.slice(1) as Satir));
const sirala = (k: Mum[]) => k.sort((a, b) => a.openTime - b.openTime || (ornekMi(a) && ornekMi(b) ? a.sira - b.sira : 0));
const islem = (T: number, p: number, a: number) => aggTradeOrnegi({ a, p, q: 0, T });
const karari = (t: H): P12Karari => ({ ders: 'P12', tpAtr: 2, slAtr: 1, atr: t.atr.deger, atrMumMs: t.atr.sonMumMs, atrMumSayisi: t.atr.mumSayisi, atrAraligi: '15m' });

type Izleme = 'coz' | 'birak' | 'void';
/** Vektör turunu motorla oyna (Server testi `oyna` ile aynı) + elle turda izlemeyi motorla sür. */
function oyna(t: H, izleme: Izleme) {
  const saat = { simdi: t.giris.zamanMs + 400 };
  const motor = new BellekTurMotoru({ saat: () => saat.simdi, tazeMs: TAZE_MS, kaliplar: [tpSlKalibi] });
  const sefer = motor.seferAc({ userId: 'u1', dersId: 'P12', icerikSurumu: 1, baslangicP1x: 0, hedefTur: 10, sabitler: S });
  const tur = motor.turAc({ seferId: sefer.id, kalip: 'tp-sl-tur', karar: karari(t), canli: { sembol: 'BTCUSDT', fiyat: t.giris.fiyat, zamanMs: t.giris.zamanMs }, idemKey: `i-${t.ad}`, oyuncuKarari: true });
  const d = t.cikis.dokunan;
  const kanit = sirala(t.kanit ? (t.kanit as H[][]).map(kanitCoz) : [islem(d.T, d.p, d.a)]);
  if (t.req !== null) {
    const once = kanit.filter((m) => m.closeTime < t.req);
    if (once.length) {
      saat.simdi = once[once.length - 1]!.closeTime + 1;
      motor.mumlariIsle(tur.id, once);
    }
    saat.simdi = t.req;
    if (motor.turlar.get(tur.id)!.durum === 'ACIK') motor.kararVer(tur.id, { islem: 'kapat' }, { sembol: 'BTCUSDT', fiyat: t.giris.fiyat, zamanMs: t.req - 300 });
  }
  saat.simdi = kanit[kanit.length - 1]!.closeTime + 5_000;
  if (motor.turlar.get(tur.id)!.durum === 'ACIK') motor.mumlariIsle(tur.id, kanit);
  const b: BellekTur = motor.turlar.get(tur.id)!;
  if (b.sonuc && (b.sonuc as H).res === 'HAND') {
    if (izleme === 'coz') {
      const z = t.izleme;
      const iz = sirala(z.kanit && z.kanit.length ? (z.kanit as H[][]).map(kanitCoz) : [islem(z.dokunan.T, z.dokunan.p, z.dokunan.a)]);
      saat.simdi = iz[iz.length - 1]!.closeTime + 5_000;
      motor.izlemeIsle(tur.id, iz, null);
    } else if (izleme === 'void') motor.izlemeVoidEt(tur.id);
  }
  const z = motor.izlemeler.get(tur.id);
  return { tur: b, izleme: z ? { t1Ms: z.t1Ms, sonra: z.sonra, sonraMs: z.sonraMs, tp: z.tp, sl: z.sl } : null };
}

it('P12 karne fikstürü', () => {
  const ek = trainKalipKaydi().find((k) => k.id === 'tp-sl-tur')!;
  const karne = (durum: H, tl: { turlar: H[]; izlemeler: H[] }) =>
    ek.karne!(S, { dersId: 'P12', durum, baslangicP1x: 0, turlar: tl.turlar, dersTurlari: tl.turlar, izlemeler: tl.izlemeler } as H);
  const VOIDTUR = (sira: number) => ({ durum: 'VOID', oyuncuKarari: true, netP1x: null, sonuc: { void: 'market-data-unavailable' }, sira });
  /** Defter turları sunucunun sıra kuralıyla (her tur, VOID dahil, bir sonraki `sira`); `izle(kaynak)` elle turun izleme kipi. */
  const defter = (d: number, adet: number, izle: (kaynak: string) => Izleme, voidSonra: number[] = []) => {
    const turlar: H[] = [];
    const izlemeler: H[] = [];
    let sira = 0;
    V.defterler[d].turlar.slice(0, adet).forEach((r: H, j: number) => {
      const t = V.turlar.find((x: H) => x.ad === r.kaynak);
      const o = oyna(t, izle(r.kaynak));
      turlar.push({ durum: o.tur.durum, oyuncuKarari: true, netP1x: o.tur.netP1x, sonuc: o.tur.sonuc, sira: ++sira });
      if (o.izleme) izlemeler.push({ ...o.izleme, turSira: sira });
      if (voidSonra.includes(j + 1)) turlar.push(VOIDTUR(++sira));
    });
    return { turlar, izlemeler };
  };
  const coz = () => 'coz' as Izleme;
  const birak = () => 'birak' as Izleme;
  // Vektörün izleme kopuşu vakası (`sinirlar.izlemeVoid`: kayıt yerine yalnız 1m mum → sıra bilinemez → VOID, KARAR 42 b).
  const voidKaynak = V.sinirlar.izlemeVoid.kaynakTur as string;
  // Açık tur: vektörün ilk turu — kalıbın `ac`ı + görünür durum (istek yok → `kapatIstegiMs` null).
  const t0 = V.turlar[0];
  const ac = tpSlKalibi.ac(S, karari(t0), { sembol: 'BTCUSDT', fiyat: t0.giris.fiyat, zamanMs: t0.giris.zamanMs });
  const acikGorunur = tpSlGorunurDurum(S, ac.durumVerisi as TpSlDurumu, karari(t0), null, true);
  // Ders kartı (S-P12-3 `aynaYeri`): Server'ın kendi kart üreticisi, iki dil, oyuncu durumu `acik` (kart satırları ölçümü).
  const p12 = trainIcerigiOku().dersler.get('P12')!;
  const kart = { en: dersKarti(p12, 'en', 'acik', null, kalipSuresi(p12)), tr: dersKarti(p12, 'tr', 'acik', null, kalipSuresi(p12)) };
  const out = {
    kart,
    sunucu: `Server ${process.env.SK_P12_SUNUCU ?? '?'} · tpSlEki.karne (kalip.kayit.ts → p12Karne + p12Cumleleri) · vektör tests/sk/train/vektorler/p12.json (gerçek BTCUSDT)`,
    acikGorunur,
    durumlar: [
      { ad: 'bos', durum: 'ACIK', karne: karne('ACIK', { turlar: [], izlemeler: [] }) },
      // 4 kapanan + 1 VOID (sira 5 harcandı) → açık tur defterde 5. satırda (n + 1).
      { ad: 'ara', durum: 'ACIK', karne: karne('ACIK', defter(0, 4, coz, [2])) },
      // 6 kapanan + 2 VOID → açık tur 7. satırda.
      { ad: 'void2', durum: 'ACIK', karne: karne('ACIK', defter(0, 6, coz, [1, 4])) },
      { ad: 'karisik', durum: 'BITTI', karne: karne('BITTI', defter(0, 10, coz)) },
      { ad: 'hepsiKazanc', durum: 'BITTI', karne: karne('BITTI', defter(1, 10, coz)) },
      { ad: 'hepsiKayip', durum: 'BITTI', karne: karne('BITTI', defter(2, 10, coz)) },
      { ad: 'elleYok', durum: 'BITTI', karne: karne('BITTI', defter(3, 10, coz)) },
      { ad: 'elleHepsi', durum: 'BITTI', karne: karne('BITTI', defter(4, 10, coz)) },
      // Biten sefer, izlemeler henüz çözülmedi (gerçek ara an: sefer BITTI, elle turların sonrası sürüyor).
      { ad: 'izleniyor', durum: 'BITTI', karne: karne('BITTI', defter(0, 10, birak)) },
      // Aynı defter; `voidKaynak` turunun izleme kanıtı alınamadı → VOID, öteki elle turlar sürüyor.
      // Yalnız `voidKaynak` turunun izlemesi sürüyor, ötekiler çözüldü → izleniyor 1 (çoğulun tekil dalı: «1 is still on watch.»).
      { ad: 'izleniyor1', durum: 'BITTI', karne: karne('BITTI', defter(0, 10, (k) => (k === voidKaynak ? 'birak' : 'coz'))) },
      { ad: 'izleniyorVoid', durum: 'BITTI', karne: karne('BITTI', defter(0, 10, (k) => (k === voidKaynak ? 'void' : 'birak'))) },
    ],
  };
  const k = Object.fromEntries(out.durumlar.map((x) => [x.ad, x.karne as H]));
  // Akışın kendisi sınanır (yanlış fikstür yazılmaz).
  expect([k.bos.n, k.ara.n, k.ara.void, k.void2.n, k.void2.void, k.karisik.n]).toEqual([0, 4, 1, 6, 2, 10]);
  expect([k.ara.cumle, k.karisik.cumle.length > 0, 'puan' in k.karisik, acikGorunur.kapatIstegiMs]).toEqual([null, true, false, null]);
  expect([k.hepsiKazanc.oran, k.hepsiKayip.oran, k.elleYok.h, k.izleniyor.izleniyor, k.izleniyorVoid.hwVoid + k.izleniyorVoid.hlVoid, k.izleniyor1.izleniyor]).toEqual([null, null, 0, k.izleniyor.h, 1, 1]);
  expect([k.izleniyor, k.izleniyor1].every((x: H) => x.cumle.some((c: H) => c.anahtar === 'train:p12.cumle.izleniyor'))).toBe(true);
  expect([kart.en?.aynaYeri, kart.tr?.aynaYeri]).toEqual(['ilerleme', 'ilerleme']);
  fs.writeFileSync(process.env.SK_P12_CIKTI!, JSON.stringify(out, null, 1));
});
