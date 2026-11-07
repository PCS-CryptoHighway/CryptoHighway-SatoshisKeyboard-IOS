// sk_p12a_fikstur_uret — `sk_p12a_fikstur.json` üreticisi (iOS I-P12a · kare 2–3; P11a emsali). Nöbet değildir.
// Server'ın KENDİ kodu, gerçek BTCUSDT vektörleri (tests/sk/train/vektorler/p12.json turları · p01.json 15m ATR mumları):
//   · önizleme (`p12Onizleme`): dolu (canlı + ATR) · offline (canlı yok) · atrYok (mum yok) — Server testi «P12 · önizleme» ile aynı girdi.
//   · görünür durum (`tpSlGorunurDurum`): elle turu motorla aç (`BellekTurMotoru` + `tpSlKalibi`) → istek yok (canlı K/Z ile) ·
//     ŞİMDİ KAPAT isteği motorun `kararVer`iyle (`{islem:'kapat'}`, Server saati `kapatIstegiMs`) · canlı yok (OFFLINE).
//   · kapanan elle tur (`sonuc` + karnenin `sonTur`'u, `tpSlEki.karne`): izleme çözüldü · sürüyor · VOID (motorun `izlemeIsle` /
//     `izlemeVoidEt`). Sentetik sayı yok.
// Koşum: `sk_p12a_fikstur_uret.sh` bu dosyayı Server `tests/sk/`e geçici kopyalar, DB'siz jest ile koşar ve siler.
import fs from 'fs';
import path from 'path';
import type { Mum } from '../../src/features/market/klines.service';
import { TAZE_MS } from '../../src/features/sk-onboarding/strike.fiyat';
import { BellekTurMotoru, type DersSabitleri } from '../../src/features/sk-train/kalip.arayuz';
import { trainKalipKaydi } from '../../src/features/sk-train/kalip.kayit';
import { aggTradeOrnegi, ornekMi, p12Onizleme, tpSlGorunurDurum, tpSlKalibi, type P12Karari, type TpSlDurumu } from '../../src/features/sk-train/kalip/tp-sl-tur';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const KOK = path.join(__dirname, '../..');
const DERS = JSON.parse(fs.readFileSync(path.join(KOK, 'src/content/sk/train/dersler/p12.json'), 'utf8'));
const V = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/p12.json'), 'utf8'));
const P01V = JSON.parse(fs.readFileSync(path.join(KOK, 'tests/sk/train/vektorler/p01.json'), 'utf8'));
const S: DersSabitleri = DERS.sabitler;
type Satir = [number, number, number, number, number, number, number];
const mum = (r: Satir): Mum => ({ openTime: r[0], open: r[1], high: r[2], low: r[3], close: r[4], volume: r[5], closeTime: r[6] });
const kanitCoz = (x: H[]): Mum => (x[0] === 'a' ? aggTradeOrnegi({ a: x[3], p: x[2], q: 0, T: x[1] }) : mum(x.slice(1) as Satir));
const sirala = (k: Mum[]) => k.sort((a, b) => a.openTime - b.openTime || (ornekMi(a) && ornekMi(b) ? a.sira - b.sira : 0));
const islem = (T: number, p: number, a: number) => aggTradeOrnegi({ a, p, q: 0, T });
const karari = (t: H): P12Karari => ({ ders: 'P12', tpAtr: 2, slAtr: 1, atr: t.atr.deger, atrMumMs: t.atr.sonMumMs, atrMumSayisi: t.atr.mumSayisi, atrAraligi: '15m' });
const M15: Mum[] = (P01V.atrMumlari.mumlar as Satir[]).map(mum);

type Izleme = 'coz' | 'birak' | 'void';
/** Vektörün elle turunu motorla oyna (Server testi `oyna` ile aynı); istek anındaki durum verisi de döner (ara hâl 6). */
function oyna(t: H, izleme: Izleme) {
  const saat = { simdi: t.giris.zamanMs + 400 };
  const motor = new BellekTurMotoru({ saat: () => saat.simdi, tazeMs: TAZE_MS, kaliplar: [tpSlKalibi] });
  const sefer = motor.seferAc({ userId: 'u1', dersId: 'P12', icerikSurumu: 1, baslangicP1x: 0, hedefTur: 10, sabitler: S });
  const tur = motor.turAc({ seferId: sefer.id, kalip: 'tp-sl-tur', karar: karari(t), canli: { sembol: 'BTCUSDT', fiyat: t.giris.fiyat, zamanMs: t.giris.zamanMs }, idemKey: `i-${t.ad}`, oyuncuKarari: true });
  const acikVeri = structuredClone(motor.turlar.get(tur.id)!.durumVerisi) as TpSlDurumu;
  const d = t.cikis.dokunan;
  const kanit = sirala(t.kanit ? (t.kanit as H[][]).map(kanitCoz) : [islem(d.T, d.p, d.a)]);
  let istekVeri: TpSlDurumu | null = null;
  let istekCanli: H = null;
  const once = kanit.filter((m) => m.closeTime < t.req);
  if (once.length) {
    saat.simdi = once[once.length - 1]!.closeTime + 1;
    motor.mumlariIsle(tur.id, once);
  }
  saat.simdi = t.req;
  istekCanli = { sembol: 'BTCUSDT', fiyat: t.giris.fiyat, zamanMs: t.req - 300 };
  motor.kararVer(tur.id, { islem: 'kapat' }, istekCanli);
  istekVeri = structuredClone(motor.turlar.get(tur.id)!.durumVerisi) as TpSlDurumu;
  saat.simdi = kanit[kanit.length - 1]!.closeTime + 5_000;
  motor.mumlariIsle(tur.id, kanit);
  const b = motor.turlar.get(tur.id)!;
  if (izleme === 'coz') {
    const z = t.izleme;
    const iz = sirala(z.kanit && z.kanit.length ? (z.kanit as H[][]).map(kanitCoz) : [islem(z.dokunan.T, z.dokunan.p, z.dokunan.a)]);
    saat.simdi = iz[iz.length - 1]!.closeTime + 5_000;
    motor.izlemeIsle(tur.id, iz, null);
  } else if (izleme === 'void') motor.izlemeVoidEt(tur.id);
  const z = motor.izlemeler.get(tur.id)!;
  return { tur: b, acikVeri, istekVeri, istekCanli, izleme: { t1Ms: z.t1Ms, sonra: z.sonra, sonraMs: z.sonraMs, tp: z.tp, sl: z.sl } };
}

it('P12 I-P12a fikstürü', () => {
  const ek = trainKalipKaydi().find((k) => k.id === 'tp-sl-tur')!;
  // Önizleme: Server testi «P12 · önizleme» girdisi (15m mumlar + son kapanıştan 2 sn sonra taze canlı fiyat).
  const simdi = M15[M15.length - 1]!.closeTime + 2_000;
  const canli = { sembol: 'BTCUSDT', fiyat: M15[M15.length - 1]!.close, zamanMs: simdi - 100 };
  const onizleme = [
    { ad: 'dolu', yanit: p12Onizleme(S, M15, canli, simdi) },
    { ad: 'offline', yanit: p12Onizleme(S, M15, null, simdi) },
    { ad: 'atrYok', yanit: p12Onizleme(S, null, canli, simdi) },
  ];
  // Kapanış izlemesi çözülen elle tur (sonra TP ya da SL) — vektörün ilk HAND turu.
  const elle = V.turlar.find((t: H) => t.req !== null && t.cikis.res === 'HAND' && t.izleme?.dokunan);
  const kapanan = (izleme: Izleme) => {
    const o = oyna(elle, izleme);
    const turlar = [{ durum: o.tur.durum, oyuncuKarari: true, netP1x: o.tur.netP1x, sonuc: o.tur.sonuc, sira: 1 }];
    const karne = ek.karne!(S, { dersId: 'P12', durum: 'ACIK', baslangicP1x: 0, turlar, dersTurlari: turlar, izlemeler: [{ ...o.izleme, turSira: 1 }] } as H);
    return { o, tur: { durum: o.tur.durum, netP1x: o.tur.netP1x, ucretP1x: (o.tur.sonuc as H).ucretP1x, sonuc: o.tur.sonuc, dolumlar: o.tur.dolumlar }, sonTur: (karne as H).sonTur };
  };
  const coz = kapanan('coz');
  const birak = kapanan('birak');
  const bos = kapanan('void');
  const k = karari(elle);
  const gorunurDurum = [
    { ad: 'acik', yanit: tpSlGorunurDurum(S, coz.o.acikVeri, k, coz.o.istekCanli, true) },
    { ad: 'kapatIstegi', yanit: tpSlGorunurDurum(S, coz.o.istekVeri!, k, coz.o.istekCanli, true) },
    { ad: 'offline', yanit: tpSlGorunurDurum(S, coz.o.acikVeri, k, null, true) },
  ];
  const out = {
    sunucu: `Server ${process.env.SK_P12A_SUNUCU ?? '?'} · p12Onizleme · tpSlGorunurDurum · BellekTurMotoru+tpSlKalibi · tpSlEki.karne · vektörler p12.json (${elle.ad}) + p01.json atrMumlari`,
    onizleme,
    gorunurDurum,
    // Turun açılış dolumu (bilet SIZE + ücret satırı): motorun kendi giriş dolumu.
    girisDolumu: coz.o.tur.dolumlar[0] ?? null,
    kapanan: [
      { ad: 'sonraCozuldu', tur: coz.tur, sonTur: coz.sonTur },
      { ad: 'izleniyor', tur: birak.tur, sonTur: birak.sonTur },
      { ad: 'sonraVoid', tur: bos.tur, sonTur: bos.sonTur },
    ],
  };
  // Akışın kendisi sınanır (yanlış fikstür yazılmaz).
  expect(onizleme.map((x) => [x.yanit.canli !== null, x.yanit.atr !== null, x.yanit.plan !== null])).toEqual([[true, true, true], [false, true, false], [true, false, false]]);
  expect(gorunurDurum.map((x) => [x.yanit.ders, x.yanit.kapatIstegiMs, x.yanit.canli !== null])).toEqual([['P12', null, true], ['P12', elle.req, true], ['P12', null, false]]);
  expect(out.kapanan.map((x) => [(x.tur.sonuc as H).res, x.sonTur?.res, x.sonTur?.sonra ?? null])).toEqual([
    ['HAND', 'HAND', coz.sonTur.sonra], ['HAND', 'HAND', null], ['HAND', 'HAND', 'VOID'],
  ]);
  expect(['TP', 'SL']).toContain(coz.sonTur.sonra);
  fs.writeFileSync(process.env.SK_P12A_CIKTI!, JSON.stringify(out, null, 1) + '\n');
});
