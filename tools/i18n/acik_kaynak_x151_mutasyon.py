#!/usr/bin/env python3
"""X151 + X177 açık kaynak lisansları (iOS) — mutasyon koşusu. Elle koşulur; NÖBET DEĞİL (koşucu kuyruğu yok).

Her mutasyon tek çapayı değiştirir; `acik_kaynak_x151_guard` (+ gerektiğinde komşu nöbet) KIRMIZI vermeli.
Dosya her durumda geri yazılır; sonda mutasyon dosyalarında `git status` temiz olmalı. Çıktı: n/n öldü.
X179 (pin dosyası izlenir): M17–M21 git dizinine de dokunur (`git add` / `git rm --cached`) ve sonra
dosyanın asıl baytını dizine geri ekler. `beklenen` verilmişse çıktıda o söz OLMALI, `yasak` OLMAMALI.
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
RES = "CryptoHighway.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
GI = ".gitignore"
KF = '"version" : "8.12.0"'
GERI_AL = "git checkout -- " + RES


def git(*a):
    subprocess.run(["git", "-C", KOK, *a], capture_output=True, text=True, check=True)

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
    # X179 — pin dosyası izlenir; yerel sapma üretece itmez, bilinçli yükseltme itmeli.
    ("M17 .gitignore pin dosyasını yeniden yutar", GI, "# Swift Package Manager\n.build/\n", "# Swift Package Manager\n.build/\nPackage.resolved\n", [G],
     {"beklenen": "check-ignore"}),
    ("M18 Xcode yerelde yeniden çözer (sapma, dizine girmedi)", RES, KF, '"version" : "8.15.0"', [G],
     {"beklenen": GERI_AL, "yasak": "sürüm yükseltme dilimi"}),
    ("M19 bilinçli yükseltme, üreteç koşulmadı (dizinde)", RES, KF, '"version" : "8.15.0"', [G],
     {"hazirla": lambda: git("add", "--", RES), "beklenen": "sürüm yükseltme dilimi", "yasak": GERI_AL}),
    ("M20 pin dosyası izlenmekten çıkar", RES, KF, KF, [G],
     {"hazirla": lambda: git("rm", "-q", "--cached", "--", RES), "beklenen": "izlenmiyor"}),
    ("M21 pin dosyası silinir", RES, None, None, [G], {"beklenen": "yok"}),
    # X177 akış (A5): üreteç değişince A1 izden her zaman kızarır; `beklenen` A5'in kendi iletisini ister.
    ("M22 madde işareti tanınmaz", URETEC, 'm = MADDE.match(y.lstrip())\n        son = gruplar', 'm = None\n        son = gruplar', [G], {"beklenen": "A5 fikstür 4"}),
    ("M23 CRLF normalleşmez", URETEC, 're.sub(r"\\r\\n?", "\\n", t)', 't', [G], {"beklenen": "A5 fikstür 6"}),
    ("M24 sözcük sınavı kör", URETEC, "    if a != b:\n", "    if False:\n", [G], {"beklenen": "A5 sözcük sınavı kayıp sözcüğü geçirdi"}),
    ("M25 tablo kuralı kapalı", URETEC, "    if tablo_mu(s):\n", "    if False:\n", [G], {"beklenen": "A5 fikstür 8"}),
    ("M26 çizgi satırı paragrafı ayırmaz", URETEC, "if CIZGI.match(y) and not MADDE.match(y.lstrip()):", "if False:", [G], {"beklenen": "A5 fikstür 7"}),
    ("M27 boş satırsız GPL paragrafı ayrılmaz", URETEC, 'and CUMLE_SONU.search(s[k - 1]) and len(son["satirlar"]) > 1', "and False", [G], {"beklenen": "A5 fikstür 9"}),
    ("M28 iç içe madde üst maddeye yapışır", URETEC, "(k == 0 or BOLUM_SONU.search(s[k - 1]) or ", "(k == 0 or ", [G], {"beklenen": "A5 fikstür 10"}),
    ("M29 göreli girinti tabanı düşer", URETEC, '        b["g"] -= taban\n', "        pass\n", [G], {"beklenen": "A5 fikstür 1"}),
    ("M30 karışık girintili blok akar", URETEC, "if len(devam) != 1 or ", "if ", [G], {"beklenen": "A5 fikstür 2"}),
    ("M31 aynen bloğun ortak girintisi sökülmez", URETEC, '"\\n".join(y[g:] for y in s)', '"\\n".join(s)', [G], {"beklenen": "A5 fikstür 2"}),
    ("M32 sayfada akan blok satır sonlu (elle/eski akış)", HTML, '<p class="d">TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION</p>', '<p class="d">TERMS AND CONDITIONS FOR USE, REPRODUCTION,\nAND DISTRIBUTION</p>', [G], {"beklenen": "A5 sayfada 1 akan blokta"}),
    ("M33 sayfa aynen bloğu yeniden kırar (CSS)", HTML, ".l pre{margin:0 0 8px;white-space:pre;word-break:normal;overflow-x:auto;font-family:ui-monospace,Menlo,monospace}", ".l pre{margin:0 0 8px}", [G], {"beklenen": "A5 sayfa CSS'i eksik"}),
    ("M34 Apache §2 madde olmaktan çıkar", HTML, '<div class="m"><span class="i">2.</span><span>Grant of Copyright', '<div class="m"><span class="i">2</span><span>Grant of Copyright', [G], {"beklenen": "A5 Apache §2 asılı girintili madde değil"}),
]


def calistir():
    oldu = 0
    for ad, dosya, eski, yeni, denetciler, *ek in M:
        ek = ek[0] if ek else {}
        yol = os.path.join(KOK, dosya)
        with open(yol, encoding="utf-8") as f:
            asil = f.read()
        if eski is not None and asil.count(eski) != 1:
            print(f"ÇAPA YOK  {ad} ({dosya}: {asil.count(eski)} isabet)")
            continue
        cikti = ""
        try:
            if eski is None:
                os.remove(yol)
            else:
                with open(yol, "w", encoding="utf-8") as f:
                    f.write(asil.replace(eski, yeni))
            if "hazirla" in ek:
                ek["hazirla"]()
            sonuc = [subprocess.run(d, cwd=KOK, capture_output=True, text=True) for d in denetciler]
            kodlar = [r.returncode for r in sonuc]
            cikti = "".join(r.stdout for r in sonuc)
        finally:
            with open(yol, "w", encoding="utf-8") as f:
                f.write(asil)
            if dosya == RES:
                git("add", "--", RES)
        soz = ("beklenen" not in ek or ek["beklenen"] in cikti) and ("yasak" not in ek or ek["yasak"] not in cikti)
        if any(k == 1 for k in kodlar) and soz:
            oldu += 1
            print(f"ÖLDÜ     {ad}")
        else:
            print(f"YAŞADI   {ad} · {kodlar} · söz {'✓' if soz else '✗'}")
    print(f"\n{oldu}/{len(M)} öldü")
    return 0 if oldu == len(M) else 1


if __name__ == "__main__":
    raise SystemExit(calistir())
