"""
`x475_uygulama_dili_guard` mutasyon sınavı (#475).

Kaynağı GEÇİCİ bir kopyaya alır (yalnız üç Signal dosyası + iki tablo; çalışma ağacına yazmaz), her mutasyonu
tek tek uygular ve nöbetin KIRMIZI döndüğünü ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantları
(yorum içi çıplak Text · sayı araya sokması · verbatim) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SIG = "CryptoHighway/Components/Signal"
LB = f"{SIG}/SignalLeaderboardSheet.swift"
PR = f"{SIG}/Probabilities.swift"
TP = f"{SIG}/TruePositionCard.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
SB = f"{SIG}/SignalStreakBar.swift"
RB = f"{SIG}/SignalReactionsBar.swift"
LF = f"{SIG}/LFAButton.swift"
# U6 bütün Signal klasörünü tarar: kopya da bütün klasörü alır (#515)
LS = "CryptoHighway/Model/LFAStore.swift"
SF = "CryptoHighway/Extensions&Enums/SymbolFormatting.swift"
SD = "CryptoHighway/SK/Cekirdek/SKSanalDolar.swift"
# U8 (#517) kombo: LFAStore + tek biçimleyicinin derlenen kaynakları + probe
KOMBO = (LS, SD, "CryptoHighway/SK/Cekirdek/SKSayi.swift", SF, "CryptoHighway/Utils/BuyukHarf.swift",
         "tools/i18n/x517_kombo_probe.swift", "CryptoHighway/NewComponents/Activity/InstantComboView.swift",
         "CryptoHighway/View/Main/Game/LFAGame.swift")
DOSYALAR = tuple(sorted(f"{SIG}/{p.name}" for p in (KOK / SIG).glob("*.swift"))) + (EN, TR) + KOMBO
KG = "formatToShortNumber(value, dil: AppLocale.paraDili)"
F = "SKSayi.sayi(Double({}), hane: 0, dil: AppLocale.paraDili)"

MUTASYONLAR = [
    ("M1 Rank çıplak Text'e döner", LB, 'Text(AppLocale.t("Rank"))', 'Text("Rank")'),
    ("M2 User çıplak", LB, 'Text(AppLocale.t("User"))', 'Text("User")'),
    ("M3 You çıplak", LB, 'Text(AppLocale.t("You"))', 'Text("You")'),
    ("M4 Macro Environment çıplak", PR, 'Text(AppLocale.t("Macro\\nEnvironment"))', 'Text("Macro\\nEnvironment")'),
    ("M5 Medium çıplak", PR, 'Text(AppLocale.t("Medium"))', 'Text("Medium")'),
    ("M6 MTPI çıplak", PR, 'Text(AppLocale.t("MTPI"))', 'Text("MTPI")'),
    ("M7 LTPI çıplak", PR, 'Text(AppLocale.t("LTPI"))', 'Text("LTPI")'),
    ("M8 #473 Execute çıplak", TP, 'Text(AppLocale.t("Execute"))', 'Text("Execute")'),
    ("M9 eksen 0 çıplak Text(\"0\")'a döner (U1 harfsiz · U5)", PR, 'Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))', 'Text("0")'),
    ("M14 komşu eksen etiketi çıplak literal (U1)", PR, 'Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))', 'Text("0,5")'),
    ("M15 eksen 0 biçimleyicisiz verbatim (U5)", PR, 'Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))', 'Text(verbatim: "0")'),
    ("M16 yeni harfli çıplak sabit eklenir (U1 genel)", LB, 'Text(AppLocale.t("User"))', 'Text("Player")'),
    ("M17 #515 executeCount LocalizedStringKey'e döner (U6 · U7)", TP,
     "Text(verbatim: " + F.format("executeCount") + ")", 'Text("\\(executeCount)")'),
    ("M18 #515 sıra numarası LocalizedStringKey'e döner (U6)", LB,
     "Text(verbatim: " + F.format("entry.rank") + ")", 'Text("\\(entry.rank)")'),
    ("M19 #515 skor biçimleyicisiz String'e döner (U7)", LB, F.format("entry.value"), '"\\(entry.value)"'),
    ("M20 #515 tepki sayısı LocalizedStringKey'e döner (U6)", RB,
     "Text(verbatim: " + F.format("count") + ")", 'Text("\\(count)")'),
    ("M21 #515 seri biçimleyicisiz (U7)", SB, F.format("s"), '"\\(s)"'),
    ("M22 #515 XP biçimleyicisiz (U7)", SB, "\\(" + F.format("progress.signalXp") + ") XP", "\\(progress.signalXp) XP"),
    ("M23 #515 üç dosya dışında araya sokmalı LocalizedStringKey (U6 klasör geneli)", LF,
     'Text(verbatim: "\\(lfaStore.displayCombo)x")', 'Text("\\(lfaStore.displayCombo)x")'),
    ("M24 #515 Lv. istisnası ikilenir (U6)", SB, 'Text("Lv.\\(progress.signalLevel)")',
     'Text("Lv.\\(progress.signalLevel)")\n            Text("Lv.\\(progress.signalLevel)")'),
    ("M25 #515 Lv. satırı erir, istisna bayat (U6)", SB, 'Text("Lv.\\(progress.signalLevel)")',
     'Text(verbatim: "Lv.\\(progress.signalLevel)")'),
    ("M26 #515 sayı yeri uygulama dili yerine sabit dil (U7)", TP, F.format("executeCount"),
     "SKSayi.sayi(Double(executeCount), hane: 0, dil: .en)"),
    ("M27 #517 kombo uygulama dili yerine sabit EN (U8)", LS, KG, "formatToShortNumber(value, dil: .en)"),
    ("M28 #517 kombo yerel kısaltıcıya döner (U8)", LS, KG,
     'value >= 1_000_000 ? "\\(value / 1_000_000).\\((value % 1_000_000) / 100_000)M" : "\\(value)"'),
    ("M29 #517 biçimleyici TR Mn harfini kaybeder (U8 vektör)", SD, '"\\u{00A0}Mn"', '"M"'),
    ("M30 #517 kısa biçim en yakına yuvarlar (U8 vektör · 12999 → 13K)", SF, "floor(shortVal * 10) / 10.0",
     "(shortVal * 10).rounded() / 10.0"),
    ("M31 #517 «.0» temizliği düşer (U8 vektör · 1K → 1.0K)", SF, 'if formatted.hasSuffix(".0") {',
     'if formatted.hasSuffix(".0") && false {'),
    ("M32 #517 TR ondalık ayracı «.» kalır (U8 vektör)", SF,
     'formatted.replacingOccurrences(of: ".", with: dil.ondalik) + suffix', 'formatted + suffix'),
    ("M33 #517 tuş kombo dizesi tek satır sözleşmesini kaybeder (U8 sığma)", LF,
     "                                .skTekSatir()\n", ""),
    ("M34 #517 anlık kombo tek satır sözleşmesi düşer (U8 sığma)", "CryptoHighway/NewComponents/Activity/InstantComboView.swift",
     "(taban 0,76); kesilmez/sarılmaz.\n                .skTekSatir()\n", "(taban 0,76); kesilmez/sarılmaz.\n"),
    ("M36 #517 tuş kombo tabanı 0,76 altına iner (U8 asgari ölçek)", LF,
     "                                .skTekSatir()\n", "                                .skTekSatir()\n                                .minimumScaleFactor(0.5)\n"),
    ("M37 #517 anlık kombo ek küçültme 0,6 (U8 asgari ölçek)", "CryptoHighway/NewComponents/Activity/InstantComboView.swift",
     "(taban 0,76); kesilmez/sarılmaz.\n                .skTekSatir()\n", "(taban 0,76); kesilmez/sarılmaz.\n                .skTekSatir()\n                .minimumScaleFactor(0.6)\n"),
    ("M38 #517 çift biçimleme geri gelir (U8 LFAGame)", "CryptoHighway/View/Main/Game/LFAGame.swift",
     "score: lfaStore.rawCombo", "score: lfaStore.displayCombo"),
    ("M35 #517 tuş kombo dizesi daire genişliğine bağlanmaz (U8 sığma)", LF,
     "                                .frame(maxWidth: normalize(56))\n", ""),
    ("M10 TR bayt sessizce değişir", TR, '"Rank" = "Sıralama";', '"Rank" = "Sıra";'),
    ("M11 MTPI TR'de çevrilir (U4)", TR, '"MTPI" = "MTPI";', '"MTPI" = "OTPI";'),
    ("M12 EN anahtar silinir", EN, '"You" = "You";\n', ''),
    ("M13 TR anahtar ikilenir", TR, '"Medium" = "Orta";', '"Medium" = "Orta";\n"Medium" = "Orta";'),
]
KONTROLLER = [
    ("K1 yalnız yorumda çıplak Text", LB, 'Text(AppLocale.t("Rank"))',
     '// Text("Rank")\n            Text(AppLocale.t("Rank"))'),
    ("K2 yalnız yorumda araya sokmalı Text (#515)", RB, "Text(verbatim: " + F.format("count") + ")",
     '// Text("\\(count)")\n                Text(verbatim: ' + F.format("count") + ')'),
    ("K4 verbatim araya sokması serbest (#515)", LB, "Text(verbatim: " + F.format("entry.rank") + ")",
     'Text(verbatim: "#\\(' + F.format("entry.rank") + ')")'),
    ("K5 #517 yorumda yerel kısaltıcı izi serbest (U8)", LS, KG, KG + '  // eski: floored(1_000_000, "M")'),
    ("K6 #517 tabanın üstünde ek ölçek serbest (U8)", "CryptoHighway/NewComponents/Activity/InstantComboView.swift",
     "(taban 0,76); kesilmez/sarılmaz.\n                .skTekSatir()\n", "(taban 0,76); kesilmez/sarılmaz.\n                .skTekSatir()\n                .minimumScaleFactor(0.9)\n"),
    ("K3 verbatim serbest", LB, 'Text(AppLocale.t("signal.leaderboard.title"))', 'Text(verbatim: "Leaderboard")'),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/i18n/x475_uygulama_dili_guard.py")],
                          env={**os.environ, "SK_X475_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for rel in DOSYALAR:
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        (gecici / "tools/i18n").mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / "tools/i18n/x475_uygulama_dili_guard.py", gecici / "tools/i18n")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        for ad, rel, eski, yeni in KONTROLLER:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI")
                continue
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (yanlış alarm)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + {len(KONTROLLER)} kontrol yeşil: "
              f"her mutasyon x475_uygulama_dili_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/i18n/x475_uygulama_dili_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
