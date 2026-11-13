#!/usr/bin/env python3
"""X151 açık kaynak lisansları (iOS) — mutasyon koşusu. Elle koşulur; NÖBET DEĞİL (koşucu kuyruğu yok).

Her mutasyon tek çapayı değiştirir; `acik_kaynak_x151_guard` (+ gerektiğinde komşu nöbet) KIRMIZI vermeli.
Dosya her durumda geri yazılır; sonda mutasyon dosyalarında `git status` temiz olmalı. Çıktı: n/n öldü.
"""
import os
import subprocess
import sys

KOK = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True).stdout.strip()
G = [sys.executable, "tools/i18n/acik_kaynak_x151_guard.py"]
KAYDIRMA = [sys.executable, "tools/numbers/kaydirma_baglami_guard.py"]
TEMA = [sys.executable, "tools/numbers/tema_gocu_guard.py"]
TIP = [sys.executable, "tools/numbers/dinamik_tip_guard.py"]

HTML = "CryptoHighway/Resources/Lisanslar/lisanslar.html"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
DEFTER = "tools/i18n/x151_onaysiz_tr.txt"
AYAR = "CryptoHighway/View/Main/Settings/Settings.swift"
CEK = "CryptoHighway/SK/Kabuk/SKCekmeceIcerigi.swift"
YOL = "CryptoHighway/SK/Kabuk/SKYol.swift"
RT = "CryptoHighway/Routing/MainFlowRouter.swift"
SH = "CryptoHighway/NewComponents/Sheets/OpenSourceLicensesSheet.swift"
SABIT = "tools/lisans/sabit/metin/lrucache.txt"
URETEC = "tools/lisans/uret.py"
KD = "tools/numbers/kaydirma_baglami_guard.py"

M = [
    ("M1 sayfa baytı elle değişir", HTML, '<span class="ad">Kingfisher</span>', '<span class="ad">Kingfisher2</span>', [G]),
    ("M2 sabit lisans metni değişir", SABIT, "MIT License", "MIT Licence", [G]),
    ("M3 üreteç değişir (liste bayat)", URETEC, 'TUR = {"gomulu": "bundled", "spm": "SPM"}', 'TUR = {"gomulu": "bundled", "spm": "spm"}', [G]),
    ("M4 onaylı TR giriş baytı sapar", TR, "telif hakkı bildirimi", "telif bildirimi", [G]),
    ("M5 EN giriş eski dil bilgisine döner", EN, "copyright notice are listed", "copyright notice is listed", [G]),
    ("M6 onaylı satır onaysız deftere döner", DEFTER, "# Onay 278 (DENETIM", "settings.row.openSourceLicenses  # geri\n# Onay 278 (DENETIM", [G]),
    ("M7 Classic Ayarlar satırı düşer", AYAR, '                    SettingsDivider()\n                    SettingsSectionRow(title: AppLocale.t("settings.row.openSourceLicenses")) {\n                        router.pushOpenSourceLicenses()\n                    }\n', "", [G]),
    ("M8 çekmece LICENSES satırı düşer", CEK, '            .init(ad: "LICENSES",      hedef: .yol(.openSourceLicenses)),\n', "", [G]),
    ("M9 SKYol yönlendirmesi düşer", YOL, "        case .openSourceLicenses:   router.pushOpenSourceLicenses()\n", "        case .openSourceLicenses:   break\n", [G]),
    ("M10 router sayfayı açmaz", RT, "            case .openSourceLicenses: OpenSourceLicensesSheet()\n", "            case .openSourceLicenses: TermsOfUseSheet()\n", [G]),
    ("M11 sheet yerel dosyayı yüklemez", SH, "web.loadFileURL(sayfa, allowingReadAccessTo: sayfa.deletingLastPathComponent())", "web.load(URLRequest(url: sayfa))", [G]),
    ("M12 dış bağlantı WebView'de açılır", SH, "if let s = url.scheme?.lowercased(), s == \"http\" || s == \"https\" { ac(url) }\n        return .cancel", "return .allow", [G]),
    ("M13 sayfaya dış betik girer", HTML, "</body></html>", "<script src=\"https://x.example/a.js\"></script></body></html>", [G]),
    ("M14 sheet temaya kör zemine döner", SH, "Color.rdlZemin.ignoresSafeArea()", "DoctrineAtmosphere()", [TEMA]),
    ("M15 sheet sabit puntoya döner", SH, ".font(.interOlcekli(normalize(24), relativeTo: .title, weight: .bold))", ".font(.inter(normalize(24), weight: .bold))", [TIP]),
    ("M16 sabit yüzey defter satırı düşer", KD, '    "OpenSourceLicensesSheet": ', '    "XOpenSourceLicensesSheet": ', [KAYDIRMA]),
]


def calistir():
    oldu = 0
    for ad, dosya, eski, yeni, denetciler in M:
        yol = os.path.join(KOK, dosya)
        with open(yol, encoding="utf-8") as f:
            asil = f.read()
        if asil.count(eski) != 1:
            print(f"ÇAPA YOK  {ad} ({dosya}: {asil.count(eski)} isabet)")
            continue
        try:
            with open(yol, "w", encoding="utf-8") as f:
                f.write(asil.replace(eski, yeni))
            kodlar = [subprocess.run(d, cwd=KOK, capture_output=True, text=True).returncode for d in denetciler]
        finally:
            with open(yol, "w", encoding="utf-8") as f:
                f.write(asil)
        if any(k == 1 for k in kodlar):
            oldu += 1
            print(f"ÖLDÜ     {ad}")
        else:
            print(f"YAŞADI   {ad} · {kodlar}")
    print(f"\n{oldu}/{len(M)} öldü")
    return 0 if oldu == len(M) else 1


if __name__ == "__main__":
    raise SystemExit(calistir())
