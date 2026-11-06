#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — P11 «Fees inside R» kare 2 (I-P11a · P11-PLAN-2026-11-06 §3) — iskelet yasaları

P11, `tp-sl-tur` kalıbının üçüncü dersidir; kip SABİTLERDEN tanınır (`SKKalipTpSlTur`). Bu nöbet I-P11a ile büyür;
bugünkü yasalar önizleme (S-P11-2) bağlanmadan da geçerli olanlardır.

  P1  KİP       — `.p11` yalnız `STOP_MIN/MAX/ADIM` + `TP_KAT` + `IVLER`den; P01 dalı (`TP_SL_*`) önce, P05 dalı (`FLAG_MS`)
                  sonra, ikisi App Store build'iyle (94131ba0) bayt bayt aynı; varsayılan mum `IV` listede değilse listenin ilki.
  P2  MUM       — seçici yalnız `IVLER`den (`k.araliklar.map`; seçenek listesi koda gömülü değil), adlar katalogdan
                  (`train:p11.mum.<iv>`), tanınmayan aralık «—»; açık turda ve meşgulken kilitli.
  P3  STOP      — stop satırı ızgarası `STOP_*`ten (`k.stop`; 0,5/3/0,25 gömülü değil), etiket P11 anahtarı, açık turda kilitli.
  P4  GÖVDE     — tur kararı TEK kurucudan (`SKTrainP11Istek.turKarari`), `tpAtr` YOK; önizleme sorgusu aynı kurucudan.
  P5  SINIR     — P11 kartında bekleme satırı ve tur defteri YOK (I-P11b `SKP11Karnesi`, orkestra kararı): kartın
                  gövdesinde `SKKarakterSatiri` · `p01KarakterSatiri` · `SKDefter` · `SKP11Karnesi` · `SKKarne` 0.
  P6  GRAFİK    — aralık: süren turun `iv`'si → seçili mum → `IV`; P01/P05 dersin `IV` sabitine aynen düşer.
  P7  ETİKET    — ortak bileşenin VoiceOver adı çağırandan (P11 anahtarı, P10 K19 dersi); ÜCRET ÷ R · eşik · TP/SL net
                  satırları P11 anahtarlarıyla, önizlemesiz «—».
  P8  TUŞ       — P01 tuş tablosu tek kurucudan (`tpSlTus(p11OnizlemeHali)`): canlı yok → OFFLINE (ara hâl 3) · ATR/plan yok
                  → `.bekleniyor` «LOADING» (`p11.yukleniyor`, ara hâl 1–2); hata tablosu P01 ile tek (`onizlemeHataHali`).
  P9  VERİ      — sayılar yalnız önizleme/`gorunurDurum` alanlarından (KARAR 61, T1): P11 bloklarında `*` `/` yok, tek
                  istisna oran → yüzde birim çevirisi `oranMetni` (bps); çubuk genişliği sunucunun `ucretOrani`.
  P10 Y1        — P11 bileti ve satırları BREAK-EVEN MOVE çizmez (`SKTrainPlanSatirlari` · `basaBas` 0; orkestra Y1).
  P11 KOPUŞ     — ara hâl 5 (d2 Koşul 2): `canli` nil iken sinyal istemcinin beslemesi (`SKTerminalBeslemeOkuyucu`): canlı →
                  `p11.kayitOkunuyor`, değil → OFFLINE + `p11.turBekler`; aynı yardımcı P01 ve P11'de (P05 dalı ayrı).
  P12 RİTİM     — önizleme `p11Onizleme(iv:slAtr:)` seçimle, görev kimliği mum + stop (değişince bir istek), yalnız
                  ekranda + önde; açık turda turun kararıyla (bilet donar).
  P13 VOID      — ara hâl 6: son biten tur VOID → `p11.turVoid` (turun sırası).
  P14 375 PT    — kart 2–3'ün 375 pt ölçümü (`SKP11GenislikOlcumu` › `SKP11aGenislikParcalari`) GERÇEK `static` bileşenleri
                  (mum satırı · önizleme satırları · aynı ücret · bilet) çizer; fikstür `SKP11aGenislikFiksturu` üretecin
                  (`sk_p11a_375_fikstur_uret.py`: t9 gerçek ölçüm + Server karne + Server vektörü) çıktısıyla bayt bayt aynı.
  V   VAKUM     — dosya / blok yoksa ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
GIT_KOK = Path(__file__).resolve().parents[2]
ESKI_BUILD = "94131ba0"   # App Store tabanı: P01/P05 dalları bundan bayt bayt
KALIP = KOK / "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
MODEL = KOK / "CryptoHighway/SK/Train/SKTrainModelleri.swift"


def blok(m: str, bas: str, son: str) -> str:
    i = m.find(bas)
    if i < 0:
        return ""
    j = m.find(son, i + len(bas))
    return m[i:j if j > 0 else len(m)]


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "P9", "P10", "P11", "P12", "P13", "P14", "V")}
    if not KALIP.is_file() or not MODEL.is_file():
        print(f"⚠️ sk_p11_ucret ÖLÇÜLEMEDİ: dosya yok ({KALIP.name} / {MODEL.name})")
        return 2
    k, m = KALIP.read_text(encoding="utf-8"), MODEL.read_text(encoding="utf-8")
    kip = blok(k, "    private var kip: Kip? {", "\n    }\n")
    kart = blok(k, "    private func p11Karti(_ k: P11Kurulum) -> some View {", "\n    }\n")
    # Mum satırı kartın parçası (375 ölçümü için `static`, I-P11a): kart yasaları ikisini birlikte okur.
    mum = blok(k, "    static func p11MumSatiri(_ araliklar: [String], secili: String, acik: Bool, sec: @escaping (String) -> Void) -> some View {", "\n    }\n")
    if "Self.p11MumSatiri(k.araliklar, secili: p11Secim?.iv ?? k.varsayilanIv, acik: !kilitli)" not in kart:
        mum = ""
    kart = kart + mum if kart else kart
    ac = blok(k, "    private func p11Ac(_ k: P11Kurulum) async {", "\n    }\n")
    istek = blok(m, "enum SKTrainP11Istek {", "\n}\n")
    for ad, b in (("kip", kip), ("p11Karti", kart), ("p11Ac", ac), ("SKTrainP11Istek", istek)):
        if not b:
            yasa["V"].append(f"blok yok: {ad}")
    if yasa["V"]:
        print("⚠️ sk_p11_ucret ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V"]))
        return 2

    # P1 — kip sırası ve kaynakları
    i01, i11, i05 = kip.find('s["TP_SL_MIN"]'), kip.find('s["STOP_MIN"]'), kip.find('s["FLAG_MS"]')
    if not (0 <= i01 < i11 < i05):
        yasa["P1"].append(f"kip sırası P01 → P11 → P05 değil (TP_SL_MIN {i01} · STOP_MIN {i11} · FLAG_MS {i05})")
    for a in ('s["STOP_MAX"]', 's["STOP_ADIM"]', 's["STOP_VARSAYILAN"]', 's["TP_KAT"]', 's["IVLER"]', 's["IV"]'):
        if a not in kip:
            yasa["P1"].append(f"P11 kipi `{a}` okumuyor")
    eski = subprocess.run(["git", "-C", str(GIT_KOK), "show", f"{ESKI_BUILD}:CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"],
                          capture_output=True, text=True)
    ekip = blok(eski.stdout, "    private var kip: Kip? {", "\n    }\n") if eski.returncode == 0 else ""
    p01 = blok(ekip, '        if let enAz = s["TP_SL_MIN"]', "\n        }\n")
    p05 = '        if s["FLAG_MS"]?.deger.sayi != nil { return .p05 }'
    if not p01 or p05 not in ekip:
        print(f"⚠️ sk_p11_ucret ÖLÇÜLEMEDİ: eski build {ESKI_BUILD} kip dalları okunamadı")
        return 2
    if p01 + "\n        }\n" not in kip or p05 not in kip:
        yasa["P1"].append(f"P01/P05 kip dalları App Store build'inden ({ESKI_BUILD}) bayt bayt farklı")
    if "a.contains(x)" not in kip or "a.first" not in kip:
        yasa["P1"].append("varsayılan mum `IV` listede değilse listenin ilkine düşmüyor")

    # P2 — mum seçici
    if "SKSegmentSecici(ogeler: araliklar.map { .init(deger: $0, ad: Self.p11MumAdi($0)) }" not in kart:
        yasa["P2"].append("mum seçici `IVLER` listesinden (`k.araliklar`) + katalog adından değil")
    if "acik: !kilitli" not in kart or "let kilitli = t != nil || mesgul" not in kart:
        yasa["P2"].append("mum seçici açık turda / meşgulken kilitli değil")
    adi = blok(k, "    static func p11MumAdi(_ iv: String) -> String {", "\n    }\n")
    if 'default: return "—"' not in adi or '"sk.train.p11.mum.1m"' not in adi or '"sk.train.p11.mum.15m"' not in adi:
        yasa["P2"].append("mum adı katalogdan değil ya da tanınmayan aralık «—» değil")
    if '"1m"' in kart or '"15m"' in kart:
        yasa["P2"].append("P11 kartında gömülü mum aralığı")

    # P3 — stop satırı
    if 'katSatiri(etiket: AppLocale.t("sk.train.p11.stopMesafesi"' not in kart or "izgara: k.stop" not in kart \
            or "kilitli: kilitli" not in kart:
        yasa["P3"].append("stop satırı `STOP_*` ızgarasından / P11 etiketiyle / kilitli değil")
    for g in ("0.5", "0.25", "3.0"):
        if g in kart:
            yasa["P3"].append(f"P11 kartında gömülü ızgara değeri `{g}`")

    # P4 — gövde
    if "SKTrainP11Istek.turKarari(" not in ac or "tpAtr" in ac or "tpAtr" in istek.split("static func turKarari")[-1]:
        yasa["P4"].append("P11 tur kararı tek kurucudan değil ya da `tpAtr` taşıyor")
    if '["iv": .metin(iv), "slAtr": .sayi(slAtr)]' not in istek or '[("iv", iv), ("slAtr", String(slAtr))]' not in istek:
        yasa["P4"].append("`SKTrainP11Istek` gövde/sorgu şekli `{iv, slAtr}` değil")

    # P5 — sınır (I-P11b)
    for yasak in ("SKKarakterSatiri", "p01KarakterSatiri", "SKDefter", "SKP11Karnesi", "SKKarne"):
        if yasak in kart:
            yasa["P5"].append(f"P11 kartı `{yasak}` çiziyor (bekleme satırı/defter I-P11b'nin)")

    # P6 — grafik
    gr = blok(k, "    private var grafikAraligi: String? {", "\n    }\n")
    if "guard case .p11(let k)? = kip else { return SKTrainGrafikSunum.aralik(baglam.ders.sabitler) }" not in gr \
            or "?.iv" not in gr or "p11Iv ?? k.varsayilanIv" not in gr or "aralik: grafikAraligi" not in k:
        yasa["P6"].append("grafik aralığı tur `iv` → seçili mum → `IV` sırasında değil / P01-P05 `IV`'ye düşmüyor")

    # P7 — etiketler
    if '.accessibilityLabel(Text(verbatim: AppLocale.t("sk.train.p11.mum"' not in kart:
        yasa["P7"].append("mum seçicinin VoiceOver adı P11 anahtarından değil")
    satir = blok(k, "    static func p11OnizlemeSatirlari(_ o: SKTrainP11OnizlemeDTO?, ham: SKTrainP11OnizlemeDTO?, hata: SKTrainHatasi?) -> some View {", "\n    }\n\n")
    ucr = blok(k, "    static func p11UcretR(_ oran: Double?) -> some View {", "\n    }\n")
    bilet = blok(k, "    static func p11Bileti(_ t: SKTrainTurDTO) -> some View {", "\n    }\n\n")
    tablo = blok(k, "    static func p11AyniUcret(_ satirlar: [SKTrainP11OnizlemeDTO.AyniUcret]?) -> some View {", "\n    }\n\n")
    kopus = blok(k, "    static func tpSlCanliSonuc(_ g: SKTrainTpSlGorunurDurumu, sembol: String) -> some View {", "\n    }\n\n")
    dongu = blok(k, "    private func p11OnizlemeDongusu() async {", "\n    }\n\n")
    hal = blok(k, "    private var p11OnizlemeHali: SKP01Sunum.Onizleme {", "\n    }\n")
    void = blok(k, "    private var p11VoidSatiri: some View {", "\n    }\n")
    for ad, b in (("p11OnizlemeSatirlari", satir), ("p11UcretR", ucr), ("p11Bileti", bilet), ("p11AyniUcret", tablo),
                  ("tpSlCanliSonuc", kopus), ("p11OnizlemeDongusu", dongu), ("p11OnizlemeHali", hal), ("p11VoidSatiri", void)):
        if not b:
            print(f"⚠️ sk_p11_ucret ÖLÇÜLEMEDİ: blok yok {ad}")
            return 2
    if 'SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.ucretR"' not in ucr or "SKOlcekCubugu(oran: oran" not in ucr:
        yasa["P7"].append("ÜCRET ÷ R satırı + çubuk yok")
    for a in ('"sk.train.p11.esik"', '"sk.train.p11.tpGelirse"', '"sk.train.p11.slGelirse"'):
        if f'SKKotasyonSatiri(etiket: AppLocale.t({a}' not in satir:
            yasa["P7"].append(f"{a} satırı yok")
    if satir.count('?? "—"') < 3 or "p11UcretR(p?.ucretOrani)" not in satir:
        yasa["P7"].append("önizlemesiz satırlar «—» değil / ÜCRET ÷ R önizlemenin `plan.ucretOrani`ndan değil")
    for a in ('"sk.train.p11.odulTp"', '"sk.train.p11.riskSl"', '"sk.train.p11.karAl"', '"sk.train.p11.zararDurdur"',
              '"sk.train.p11.girisLong"', '"sk.train.p11.buyukluk"', '"sk.train.p11.mumStop"', '"sk.train.p11.kilitli"'):
        if a not in bilet:
            yasa["P7"].append(f"bilette {a} yok")
    if "p11UcretR(g?.ucretOrani)" not in bilet:
        yasa["P7"].append("bilet ÜCRET ÷ R'si `gorunurDurum.ucretOrani`ndan değil")

    # P8 — tuş
    if "private var p11Tus: SKP01Sunum.Tus { tpSlTus(p11OnizlemeHali) }" not in k or k.count("return SKP01Sunum.tus(") != 1:
        yasa["P8"].append("P11 tuşu tek kurucudan önizleme hâliyle değil")
    if "o.canli == nil ? .fiyatYok" not in hal or "o.atr == nil || o.plan == nil ? .bekleniyor : .canli" not in hal \
            or "return onizlemeHataHali" not in hal or k.count("case nil: return .bekleniyor") != 1:
        yasa["P8"].append("ara hâl 2/3 tuş eşlemesi (canlı yok → OFFLINE · ATR yok → LOADING) ya da tek hata tablosu yok")
    if 'bekleniyorMetni: AppLocale.t("sk.train.p11.yukleniyor"' not in kart:
        yasa["P8"].append("START «LOADING» `p11.yukleniyor`dan değil")

    # P9 — veri / hesap yok
    import re as _re
    for ad, b in (("satırlar", satir), ("bilet", bilet), ("tablo", tablo), ("çubuk", ucr)):
        if _re.search(r"[\w\)\]]\s[*/]\s", b):
            yasa["P9"].append(f"P11 {ad} bloğunda aritmetik")
    om = blok(k, "    private static func oranMetni(_ o: Double) -> String {", "\n    }\n")
    if "SKSayi.bps(o * 10_000" not in om:
        yasa["P9"].append("oran → yüzde çevirisi `oranMetni` (bps) değil")
    if "SKSanalDolar.metin(e.d, dil: dil)" not in satir:
        yasa["P9"].append("eşik (stop mesafesi $) para biçimiyle değil (fiyat biçimi TR'de `$76,080` basar; pilot «$80,57»)")
    for a in ("Self.oranMetni(a.ucretOrani)", "SKSayi.yuzdeIsaretsiz(a.stopYuzde", "Self.pnl(a.hedefNetP1x, dil)"):
        if a not in tablo:
            yasa["P9"].append(f"«aynı ücret» tablosu `{a}` okumuyor")

    # P10 — Y1
    for ad, b in (("satırlar", satir), ("bilet", bilet), ("kart", kart), ("tablo", tablo)):
        if "SKTrainPlanSatirlari" in b or "basaBas" in b:
            yasa["P10"].append(f"P11 {ad} BREAK-EVEN MOVE çiziyor (Y1)")

    # P11 — kopuş (ara hâl 5) · P01 eşi
    if "SKTerminalBeslemeOkuyucu(sembol:" not in kopus or "if d == .canli {" not in kopus \
            or kopus.find('"sk.train.p11.kayitOkunuyor"') > kopus.find('"sk.train.p11.turBekler"') or '"sk.train.p11.kayitOkunuyor"' not in kopus:
        yasa["P11"].append("ara hâl 5: besleme canlı → kayıttan okunuyor / değil → OFFLINE + tur bekler ayrımı yok")
    if "tpSlCanliSonuc(g, sembol: t.sembol)" not in bilet or k.count("tpSlCanliSonuc(g, sembol: t.sembol)") != 2 \
            or 'if g.ders == "P05" {' not in k:
        yasa["P11"].append("ara hâl 5 yardımcısı P01 ve P11'de ortak değil (P05 dalı ayrı)")

    # P12 — ritim
    if "SKTrainServisi.ortak.p11Onizleme(seferId: baglam.sefer.id, iv: s.iv, slAtr: s.slAtr)" not in dongu:
        yasa["P12"].append("önizleme seçimin mum + stop'uyla istenmiyor")
    if "P11OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: p11OnizlemeEtkin, iv: p11Secim?.iv, slAtr: p11Secim?.slAtr)" not in k:
        yasa["P12"].append("önizleme görevi mum/stop değişince yeniden kurulmuyor")
    etk = blok(k, "    private var p11OnizlemeEtkin: Bool {", "\n    }\n")
    if "gorunur && onde" not in etk or "baglam.sefer.durum == .acik" not in etk:
        yasa["P12"].append("önizleme ekran dışında / arka planda da soruyor")
    sec = blok(k, "    private var p11Secim: (iv: String, slAtr: Double)? {", "\n    }\n")
    if 'if let t = surenTur, let sl = t.karar["slAtr"]?.sayi {' not in sec or "?.iv ??" not in sec:
        yasa["P12"].append("açık turda seçim turun kararından değil (bilet donmaz)")

    # P13 — VOID
    if '"sk.train.p11.turVoid"' not in void or "son.durum == .void" not in void or "son.sira" not in void:
        yasa["P13"].append("ara hâl 6 VOID satırı yok / turun sırasını yazmıyor")

    # P14 — 375 pt ölçümü gerçek bileşenle + üretilmiş fikstürle
    fik = KOK / "CryptoHighway/SK/Train/SKP11aGenislikFiksturu.swift"
    par = KOK / "CryptoHighway/SK/Train/SKP11aGenislikParcalari.swift"
    olc = KOK / "CryptoHighway/SK/Train/SKP11GenislikOlcumu.swift"
    try:
        import importlib.util
        spec = importlib.util.spec_from_file_location("p11a_375_uretec", GIT_KOK / "tools/numbers/sk_p11a_375_fikstur_uret.py")
        uretec = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(uretec)
        beklenen = uretec.swift()
    except Exception as e:  # noqa: BLE001 — Server vektörü / kaynak yoksa ölçülemedi
        print(f"⚠️ sk_p11_ucret ÖLÇÜLEMEDİ: 375 fikstür üreteci koşmadı ({e})")
        return 2
    if not fik.is_file() or fik.read_text(encoding="utf-8") != beklenen:
        yasa["P14"].append("SKP11aGenislikFiksturu üretecin çıktısıyla aynı değil (elle düzenleme / bayat kaynak)")
    pk = par.read_text(encoding="utf-8") if par.is_file() else ""
    for c in ("K.p11MumSatiri(", "K.p11OnizlemeSatirlari(", "K.p11AyniUcret(", "K.p11Bileti("):
        if c not in pk:
            yasa["P14"].append(f"375 parçaları gerçek bileşeni çizmiyor: `{c}` yok")
    if "SKP11aGenislikParcalari.parcalar()" not in (olc.read_text(encoding="utf-8") if olc.is_file() else ""):
        yasa["P14"].append("SKP11GenislikOlcumu kart 2–3 parçalarını ölçmüyor")

    kirmizi = [f"{a}: {x}" for a in ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "P9", "P10", "P11", "P12", "P13", "P14") for x in yasa[a]]
    if kirmizi:
        print("🔴 sk_p11_ucret:\n  " + "\n  ".join(kirmizi))
        return 1
    print("✅ sk_p11_ucret: P1 kip P01→P11→P05 sabitlerden · P2 mum IVLER + katalog adı + kilit · P3 stop STOP_* · "
          "P4 gövde {iv, slAtr} tek kurucu · P5 bekleme/defter 0 (I-P11b) · P6 grafik aralığı · P7 etiket · P8 tuş ara hâl 1–3 · "
          "P9 hesap 0 · P10 BREAK-EVEN 0 · P11 kopuş P01+P11 · P12 ritim · P13 VOID · P14 375 pt gerçek bileşen + fikstür")
    return 0


if __name__ == "__main__":
    sys.exit(main())
