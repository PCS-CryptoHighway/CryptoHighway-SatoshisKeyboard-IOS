// sk_p03_vitrin_uret — #462 P03 vitrin fikstürü (YALNIZ DEBUG `-sk_p03_vitrin -sk_p03_hal <hal>`). Nöbet değildir.
//
// Sayı ve alan elle yazılmaz: Server'ın KENDİ yolu koşar —
//   · ders detayı  : `TurServisi.ders` › `kart` aynası (kalip.kayit `kart*` işlevleri; `DersDetayDtoSemasi.parse`)
//   · turlar       : `BellekTurMotoru` (Server'ın test ikizi motoru) + `cagriAc` · `cagriKarariIsle` · `mumlariIsle`,
//                    girdi `tests/sk/train/vektorler/p03.json` (gerçek Binance 15m + 1 sn mumları, uydurma mum yok)
//   · DTO          : `turDto` · `seferDto` (Server'ın DB satırı → DTO dönüşümü; BigInt · Decimal(36,6) · Date aynen)
//   · görünür durum: `cagriGorunurDurum` · izleme `p03Izleme` · karne/araKarne `KALIP_BAGLARI › cagri › karne`
// Koşum: `tsx <bu dosya> <Server kökü>` Server kökünde (sk_p03_vitrin_uret.py çağırır). Çıktı: fikstür JSON (stdout).
import path from 'path';
import fs from 'fs';

const [kok] = process.argv.slice(2);
// Server'ın logger'ı yakalanmamış hatayı yutuyor → sebep stderr'e kendimiz basarız.
process.on('uncaughtException', (e) => { process.stderr.write(String(e?.stack ?? e) + '\n'); process.exit(1); });
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type H = any;
const r = (p: string): H => require(path.join(kok!, p)); // eslint-disable-line @typescript-eslint/no-require-imports
const A = r('src/features/sk-train/kalip.arayuz.ts');
const C = r('src/features/sk-train/kalip/cagri.ts');
const K = r('src/features/sk-train/kalip.kayit.ts');
const S_ = r('src/features/sk-train/train.schema.ts');
const Y = r('src/features/sk-train/icerik.yukleyici.ts');
const { TAZE_MS } = r('src/features/sk-onboarding/strike.fiyat.ts');
const { Prisma } = require(path.join(kok!, 'node_modules/@prisma/client')); // eslint-disable-line @typescript-eslint/no-require-imports

const VEKTOR = 'tests/sk/train/vektorler/p03.json';
const V: H = JSON.parse(fs.readFileSync(path.join(kok!, VEKTOR), 'utf8'));
const S = C.P03_SABITLERI;
const c = C.cagriSabitleri(S);
const sen = (id: string): H => V.senaryolar.find((s: H) => s.id === id);
const mum = (x: H) => ({ openTime: x[0], open: +x[1], high: +x[2], low: +x[3], close: +x[4], volume: +x[5], closeTime: x[6] });
const cagriEki: H = K.KALIP_BAGLARI.find((b: H) => b[0].id === 'cagri')[1];

// ─── Motor (Server testinin `kos`/`tamKos`u ile aynı adımlar) ────────────────
const SAAT = { t: 0 };
const olusturuldu = new Map<string, number>();
function motorKur() {
  return new A.BellekTurMotoru({ saat: () => SAAT.t, tazeMs: TAZE_MS, kaliplar: [C.cagriKalibi] });
}
function seferAc(m: H, t: number) {
  SAAT.t = t;
  return m.seferAc({ userId: 'vitrin', dersId: 'P03', icerikSurumu: 1, baslangicP1x: 0, hedefTur: C.cagriSeferHedefi(S), sabitler: S });
}
/** Adım: 'ac' (karar bekliyor) · 'karar' (seçildi, kırılım mumu açık) · sonraki n (kırılım mumu + n mum kapandı) · 'son'. */
function kos(m: H, seferId: string, sc: H, adim: 'ac' | 'karar' | number | 'son') {
  const e = sc.pilot.olay;
  const mumlar = sc.mumlar.map(mum);
  SAAT.t = e.t;
  const ozet = [...m.turlar.values()].filter((t: H) => t.seferId === seferId);
  const tur = C.cagriAc(m, { seferId, sabitler: S, kapanmisMumlar: mumlar.slice(0, c.n), yon: e.dir, canli: { sembol: sc.sembol, fiyat: e.px, zamanMs: e.t }, turlar: ozet });
  if (!tur) throw new Error(`${sc.id}: çağrı açılmadı`);
  olusturuldu.set(tur.id, e.t);
  let canli = { sembol: sc.sembol, fiyat: e.px, zamanMs: e.t };
  if (adim === 'ac') return { tur, simdi: e.t, canli, kapanmis: mumlar.slice(0, c.n) };
  if (sc.secim.kalip !== 'YOK') {
    const z = sc.secim.zamanMs;
    SAAT.t = z;
    canli = { sembol: sc.sembol, fiyat: sc.saniyeler[sc.saniyeler.length - 1][1], zamanMs: z };
    C.cagriKarariIsle(m, tur.id, { karar: { secim: sc.secim.kalip } }, canli);
  }
  if (adim === 'karar') return { tur, simdi: SAAT.t, canli, kapanmis: mumlar.slice(0, c.n) };
  const sonra = mumlar.slice(c.n);
  const kac = adim === 'son' ? sonra.length : 1 + adim; // kırılım mumu + n sonraki
  const islenen = sonra.slice(0, kac);
  const sonMum = islenen[islenen.length - 1];
  SAAT.t = sonMum.closeTime + 1;
  m.mumlariIsle(tur.id, islenen);
  // Canlı fiyat = son kapanmış mumun kapanışı (gerçek son işlem fiyatı), sonraki mumun ilk anında (aralığın taze olduğu ilk an,
  // `aralikTazeMi`); aralık = son N kapanmış mum.
  const sonIndeks = c.n + kac;
  return { tur, simdi: SAAT.t, canli: { sembol: sc.sembol, fiyat: sonMum.close, zamanMs: sonMum.closeTime + 1 }, kapanmis: mumlar.slice(sonIndeks - c.n, sonIndeks) };
}

// ─── Bellek satırı → Server DB satırı biçimi → `turDto` / `seferDto` ─────────
const big = (n: number | null) => (n === null ? null : BigInt(n));
const tarih = (n: number | null) => (n === null ? null : new Date(n));
const ondalik = (x: number) => new Prisma.Decimal(x).toDecimalPlaces(6); // DB sütunu Decimal(36, 6)
function turSatiri(t: H) {
  return {
    id: t.id, seferId: t.seferId, userId: t.userId, sira: t.sira, kalip: t.kalip, durum: t.durum, sembol: t.sembol, aralik: t.aralik,
    acilisMumMs: big(t.acilisMumMs), kapanisMumMs: big(t.kapanisMumMs), kararJson: t.karar, sonucJson: t.sonuc,
    netP1x: big(t.netP1x), ucretP1x: BigInt(t.ucretP1x), oyuncuKarari: t.oyuncuKarari, kararAni: tarih(t.kararAniMs),
    kapatan: t.kapatan, sinyalId: t.sinyalId, olusturuldu: new Date(olusturuldu.get(t.id)!), kapandi: tarih(t.kapandiMs),
    dolumlar: t.dolumlar.map((d: H) => ({ zaman: new Date(d.zamanMs), fiyat: ondalik(d.fiyat), adet: ondalik(d.adet), yon: d.yon, ucretP1x: BigInt(d.ucretP1x), kaynak: d.kaynak })),
    _durumVerisi: t.durumVerisi,
  };
}
function karneGirdisi(turlar: H[], durum: string) {
  // tur.service `karneKur` › `ozet` ile aynı alanlar.
  const ozet = turlar.map((t) => ({ durum: t.durum, oyuncuKarari: t.oyuncuKarari, netP1x: t.netP1x, ucretP1x: t.ucretP1x, sonuc: t.sonuc, kararAniMs: t.kararAniMs }));
  return { dersId: 'P03', durum, baslangicP1x: 0, turlar: ozet, dersTurlari: ozet };
}
function sefer(m: H, s: H, acildiMs: number, k: { simdi: number; canli: H; kapanmis: H[] } | null) {
  const turlar = [...m.turlar.values()].filter((t: H) => t.seferId === s.id);
  const bitenMs = s.durum === 'ACIK' ? null : Math.max(...turlar.map((t: H) => t.kapandiMs ?? 0));
  const karneJson = s.durum === 'ACIK' ? null : cagriEki.karne(S, karneGirdisi(turlar, s.durum));
  const araKarne = s.durum === 'ACIK' ? cagriEki.karne(S, karneGirdisi(turlar, 'ACIK')) : null;
  const p03Izleme = k === null ? null : C.p03Izleme({ ...S, SYMS: { ...S.SYMS, deger: k.canli.sembol } }, {
    araliklar: { [k.canli.sembol]: C.cagriAraligi(S, k.kapanmis) },
    canli: { [k.canli.sembol]: k.canli },
    turlar: turlar.map((t: H) => ({ sembol: t.sembol, durum: t.durum, durumVerisi: t.durumVerisi, kirilimMumMs: t.karar.kirilimMumMs })),
    simdiMs: k.simdi, tazeMs: TAZE_MS,
  });
  if (k !== null && p03Izleme === null) throw new Error('p03Izleme null (taze değil)');
  const satir = {
    id: s.id, userId: s.userId, dersId: s.dersId, durum: s.durum, baslangicP1x: BigInt(s.baslangicP1x), bakiyeP1x: BigInt(s.bakiyeP1x),
    hedefTur: s.hedefTur, bitenTur: s.bitenTur, acildi: new Date(acildiMs), bitti: tarih(bitenMs), karneJson,
    turlar: turlar.map(turSatiri),
  };
  return S_.seferDto(satir, null, undefined, (t: H) => K.cagriGorunurDurum(S, t._durumVerisi), araKarne, { p05Olcer: null, p03Izleme });
}

// ─── Hâller ─────────────────────────────────────────────────────────────────
const seferler: Record<string, H> = {};
function tekCagri(hal: string, id: string, adim: 'ac' | 'karar' | number | 'son') {
  const sc = sen(id);
  const m = motorKur();
  const acildi = sc.mumlar[c.n][0]; // sefer kırılım mumunun açılışında açık (motor saati)
  const s = seferAc(m, acildi);
  const k = kos(m, s.id, sc, adim);
  seferler[hal] = sefer(m, s, acildi, k);
}
tekCagri('cagri', 'v01-gir-yukari-tuttu', 'ac');                 // seçim öncesi · karar bekliyor
tekCagri('bekle', 'v02-bekle-asagi-dogrulandi', 'karar');        // BEKLE seçildi · şart henüz belli değil
tekCagri('girildi', 'v01-gir-yukari-tuttu', 2);                  // HEMEN GİR · kırılım mumu + 2 mum · çıkış 5. mumda
tekCagri('cikti', 'v01-gir-yukari-tuttu', 'son');                // 5. mum kapandı · KAPANDI (sefer açık, 1/5)
{
  // Tur sonu: Server testinin `T` sırası, ilk beş seçimli çağrı → sefer BITTI (pilot `pilotIlk5` counted 5).
  const m = motorKur();
  const ilk = sen(V.tur.sira[0]);
  const acildi = ilk.mumlar[c.n][0];
  const s = seferAc(m, acildi);
  for (const id of V.tur.sira.slice(0, 5)) kos(m, s.id, sen(id), 'son');
  if (s.durum !== 'BITTI') throw new Error(`karne: sefer ${s.durum}`);
  seferler.karne = sefer(m, s, acildi, null);
}

/** `TurServisi.ders` (tur.service.ts › `kart` + nasılÇalışır/sonuçCümleleri/sabitler) AYNEN; tur.service içe alınmaz (Firebase/Redis
 *  bağlantısı kurar). Özet: açık sefer (`oyuncuDurumu` 'devam', `yeniSeferAcilis` null — açık seferde Server'ın da yazdığı). */
const ders = (dil: 'en' | 'tr') => {
  const icerik = Y.trainIcerigi();
  const d = icerik.dersler.get('P03');
  const o = K.trainKalipKaydi().find((k: H) => k.id === d.kalip);
  const tanim = o.seferTanimi(d.sabitler, d.id);
  const ustalik = icerik.manifest.ustalik.dersler.includes(d.id);
  if (ustalik) throw new Error('P03 ustalık dersi: kilit hesabı gerekir');
  const yayma = K.kartYaymasi(o, d.sabitler);
  const turSuresi = o.kartTurSuresi?.(d.sabitler) ?? null;
  const bitis = o.kartBitis?.(d.sabitler) ?? null;
  const okuma = K.kartOkumasi(o, d.sabitler);
  const bolge = K.kartBolgesi(o, d.sabitler);
  const tahmin = K.kartTahmini(o, d.sabitler);
  const mumSecimi = K.kartMumSecimi(o, d.sabitler);
  const adim = K.kartAdimi(o, d.sabitler);
  const itki = K.kartItkisi(o, d.sabitler);
  const akis = K.kartAkisi(o, d.sabitler);
  return S_.DersDetayDtoSemasi.parse({
    id: d.id, baslik: d.metin[dil].baslik, vaat: d.metin[dil].vaat, kalip: d.kalip, tur: d.tur, yol: Y.oyuncuYolu(icerik, d.yol),
    sure: tanim.hedefTur === null || yayma !== null || turSuresi !== null || okuma !== null || bolge !== null || tahmin !== null || mumSecimi !== null || adim !== null || akis !== null ? null : { aralik: tanim.aralik, tur: tanim.hedefTur },
    yayma, turSuresi, bitis, okuma, bolge, tahmin, mumSecimi, adim, itki, akis,
    aynaYeri: K.kartAynaYeri(o, d.sabitler), akisKapsam: null,
    kaynakIzleri: [...new Set(Object.values(d.sabitler).map((x: H) => x.kaynakIzi))].sort(),
    oyuncuDurumu: 'devam', kosul: null, sunucuAcar: K.sunucuAcarMi(o, d.sabitler), yeniSeferAcilis: null,
    nasilCalisir: d.metin[dil].nasilCalisir, sonucCumleleri: d.metin[dil].sonucCumleleri, sabitler: d.sabitler,
  });
};

(async () => {
  const dersler = { en: ders('en'), tr: ders('tr') };
  process.stdout.write(JSON.stringify({
    _not: '#462 P03 vitrin (YALNIZ DEBUG `-sk_p03_vitrin -sk_p03_hal <cagri|bekle|girildi|cikti|karne>`): sk_p03_vitrin_uret.ts Server yolunu koşar (TurServisi.ders · BellekTurMotoru + cagriAc/cagriKarariIsle/mumlariIsle · turDto/seferDto · cagriGorunurDurum · p03Izleme · cagri karne). Mumlar Server vektöründen (gerçek Binance). İzleme yalnız vektörün sembolü (öteki iki coinin aynı anki mumu vektörde yok). `cagri` hâlinde vitrin son karar anını açılıştan 45 sn sonraya kaydırır.',
    _kaynak: { vektor: 'Server test vektörü vektorler/p03.json', senaryolar: { cagri: 'v01-gir-yukari-tuttu', bekle: 'v02-bekle-asagi-dogrulandi', girildi: 'v01-gir-yukari-tuttu', cikti: 'v01-gir-yukari-tuttu', karne: V.tur.sira.slice(0, 5) } },
    dersler,
    seferler,
  }, null, 1) + '\n');
  process.exit(0);
})().catch((e) => { process.stderr.write(String(e?.stack ?? e) + '\n'); process.exit(1); });
