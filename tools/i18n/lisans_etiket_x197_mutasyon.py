#!/usr/bin/env python3
"""X197 (Onay 279) lisans sayfası köken etiketleri (iOS) — mutasyon koşusu. Elle koşulur; NÖBET DEĞİL (koşucu kuyruğu yok).

Her mutasyon tek çapayı değiştirir; `lisans_etiket_x197_guard` KIRMIZI vermeli. Dosya her durumda geri
yazılır; sonda mutasyon dosyalarında `git status` temiz olmalı. Çıktı: n/n öldü.
"""
import os
import subprocess
import sys

KOK = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True).stdout.strip()
G = [sys.executable, "tools/i18n/lisans_etiket_x197_guard.py"]
HTML = "CryptoHighway/Resources/Lisanslar/lisanslar.html"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
SH = "CryptoHighway/NewComponents/Sheets/OpenSourceLicensesSheet.swift"
URETEC = "tools/lisans/uret.py"

M = [
    ("M1 TR bundled onaylı bayttan sapar", TR, '"legal.openSourceLicenses.kind.bundled" = "GÖMÜLÜ";', '"legal.openSourceLicenses.kind.bundled" = "GOMULU";'),
    ("M2 TR noktasız I (en büyütmesi)", TR, '"legal.openSourceLicenses.kind.bundled" = "GÖMÜLÜ";', '"legal.openSourceLicenses.kind.bundled" = "GÖMÜLÜ BILDIRIM";'),
    ("M3 EN etiket kaynak bayttan sapar", EN, '"legal.openSourceLicenses.kind.bundled" = "bundled";', '"legal.openSourceLicenses.kind.bundled" = "BUNDLED";'),
    ("M4 TR sözlük anahtarı düşer", TR, '"legal.openSourceLicenses.kind.bundled" = "GÖMÜLÜ";\n', ""),
    ("M5 yeni köken türü sözlüksüz gelir", URETEC, 'TUR = {"gomulu": "bundled", "spm": "SPM"}', 'TUR = {"gomulu": "bundled", "spm": "SPM", "sabit": "pinned"}'),
    ("M6 sayfaya elle etiket yazılır", HTML, '<span class="t">bundled</span>', None),
    ("M7 sheet bundled'ı çevirmez", SH, 'static let kokenEtiketleri = ["bundled"]', 'static let kokenEtiketleri = [String]()'),
    ("M8 betik lang yazmaz", SH, "e[i].setAttribute('lang',d);", ""),
    ("M9 betik kaynağa eşit değere de dokunur (EN değişir)", SH, "&&m[k]!==k)", ")"),
    ("M10 betik sözlükte olmayan etiketi bozar", SH, "if(Object.prototype.hasOwnProperty.call(m,k)&&", "if("),
    ("M11 betik gövdeyi beklemez", SH, "if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',f);else f();", "f();"),
    ("M12 etiket betiği eklenmez", SH, "        ayar.userContentController.addUserScript(\n            WKUserScript(source: Self.etiketBetigi(dil: dil, sozluk: etiketler), injectionTime: .atDocumentEnd, forMainFrameOnly: true))\n", ""),
    ("M13 betik belge başında koşar (gövde yok, DOMContentLoaded'a kalır ama yer değişir)", SH, "injectionTime: .atDocumentEnd", "injectionTime: .atDocumentStart"),
    ("M14 sözlük dilden değil sabit EN'den", SH, '$0[$1] = AppLocale.t("legal.openSourceLicenses.kind.\\($1)")', '$0[$1] = $1'),
    ("M17 çevrilen etiket bölünebilir (nowrap düşer)", SH, "e[i].style.whiteSpace='nowrap';", ""),
    ("M15 Swift sarmalayıcısı dil kodunu bölmez (tr-TR)", SH, 'let kod = String(dil.split(separator: "-").first ?? "en")', "let kod = dil"),
    ("M16 Swift sarmalayıcısı sözlüğü kaçışsız yazar", SH, 'return "(function(){var d=\\(json(kod)),m=\\(json(sozluk));" + etiketGovdesi + "})();"', 'return "(function(){var d=\\(json(kod)),m={\\(sozluk.map { "\\"\\($0.key)\\":\\"\\($0.value)\\"" }.joined(separator: ","))};" + etiketGovdesi + "})();"'),
]


def calistir():
    oldu = 0
    for ad, dosya, eski, yeni in M:
        yol = os.path.join(KOK, dosya)
        with open(yol, encoding="utf-8") as f:
            asil = f.read()
        if yeni is None:  # ilk isabeti değiştir (etiket sayfada çok kez geçer)
            if eski not in asil:
                print(f"ÇAPA YOK  {ad}")
                continue
            degisik = asil.replace(eski, '<span class="t">embedded</span>', 1)
        else:
            if asil.count(eski) != 1:
                print(f"ÇAPA YOK  {ad} ({dosya}: {asil.count(eski)} isabet)")
                continue
            degisik = asil.replace(eski, yeni)
        try:
            with open(yol, "w", encoding="utf-8") as f:
                f.write(degisik)
            k = subprocess.run(G, cwd=KOK, capture_output=True, text=True).returncode
        finally:
            with open(yol, "w", encoding="utf-8") as f:
                f.write(asil)
        if k == 1:
            oldu += 1
            print(f"ÖLDÜ     {ad}")
        else:
            print(f"YAŞADI   {ad} · çıkış {k}")
    print(f"\n{oldu}/{len(M)} öldü")
    durum = subprocess.run(["git", "status", "--short", "--", *{m[1] for m in M}], cwd=KOK, capture_output=True, text=True).stdout
    print("git status (mutasyon dosyaları):", "temiz" if not durum.strip() else "\n" + durum)
    return 0 if oldu == len(M) else 1


if __name__ == "__main__":
    raise SystemExit(calistir())
