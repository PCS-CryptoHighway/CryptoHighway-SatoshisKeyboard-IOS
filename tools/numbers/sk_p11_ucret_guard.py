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
  P7  ETİKET    — ortak bileşenin VoiceOver adı çağırandan (P11 anahtarı, P10 K19 dersi); ÜCRET ÷ R ve eşik önizlemesiz «—».
  P8  TUŞ       — P01 tuş tablosu tek kurucudan (`tpSlTus`); P11 önizlemesiz `.bekleniyor` (START kapalı, uydurma yok).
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
    yasa: dict[str, list[str]] = {k: [] for k in ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "V")}
    if not KALIP.is_file() or not MODEL.is_file():
        print(f"⚠️ sk_p11_ucret ÖLÇÜLEMEDİ: dosya yok ({KALIP.name} / {MODEL.name})")
        return 2
    k, m = KALIP.read_text(encoding="utf-8"), MODEL.read_text(encoding="utf-8")
    kip = blok(k, "    private var kip: Kip? {", "\n    }\n")
    kart = blok(k, "    private func p11Karti(_ k: P11Kurulum) -> some View {", "\n    }\n")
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
    if "SKSegmentSecici(ogeler: k.araliklar.map { .init(deger: $0, ad: Self.p11MumAdi($0)) }" not in kart:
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
    for a in ('"sk.train.p11.ucretR"', '"sk.train.p11.esik"'):
        if f'SKKotasyonSatiri(etiket: AppLocale.t({a}' not in kart:
            yasa["P7"].append(f"{a} satırı yok")

    # P8 — tuş
    if "private var p11Tus: SKP01Sunum.Tus { tpSlTus(.bekleniyor) }" not in k or k.count("return SKP01Sunum.tus(") != 1:
        yasa["P8"].append("P11 tuşu tek kurucudan `.bekleniyor` değil")

    kirmizi = [f"{a}: {x}" for a in ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8") for x in yasa[a]]
    if kirmizi:
        print("🔴 sk_p11_ucret:\n  " + "\n  ".join(kirmizi))
        return 1
    print("✅ sk_p11_ucret: P1 kip P01→P11→P05 sabitlerden · P2 mum IVLER + katalog adı + kilit · P3 stop STOP_* · "
          "P4 gövde {iv, slAtr} tek kurucu · P5 bekleme/defter 0 (I-P11b) · P6 grafik aralığı · P7 etiket · P8 tuş")
    return 0


if __name__ == "__main__":
    sys.exit(main())
