#!/usr/bin/env python3
"""X151 — açık kaynak lisansları sayfası (iOS) nöbeti.

  A1 LİSTE — `python3 tools/lisans/uret.py --dogrula`: SPM paket referansı/ürün bağları, Package.resolved
     pinleri, sabit metinler ve üreteç kayıttaki izden saparsa ya da HTML baytı kayıtta değilse 🔴
     (liste bayat: yeni bağımlılık lisanssız gemiye binmesin). X179: pinler ağacın İZLENEN Package.resolved'ı
     (başka ağaca geri düşüş yok); dosya izlenmiyor / `.gitignore` yutuyor / çalışma kopyası izlenenden
     sapmış (Xcode yeniden çözdü) ise 🔴 ve mesaj «geri al», üretece itmez; izlenen pin kayıttan farklıysa
     «sürüm yükseltme dilimi: üreteç + TF notu».
  A2 METİN — `settings.row.openSourceLicenses` · `legal.openSourceLicenses.intro` EN + TR tabloda
     beklenen (Onay 278 mühürlü) değerde; onaylı satır `x151_onaysiz_tr.txt`e geri dönmez.
  A3 GİRİŞ — Classic Ayarlar legal kartında Terms'ten sonra satır; SK çekmecesi LOOK · SETTINGS'te
     TERMS'ten sonra LICENSES → `.openSourceLicenses`; SKYol → router → `OpenSourceLicensesSheet`.
  A4 SAYFA — sheet başlık + giriş anahtarlarını basar, paketteki `lisanslar.html`i yükler; dış istek
     yok (HTML'de betik/bağlantılı kaynak 0), http(s) sistem tarayıcısına.
  A5 AKIŞ (X177, RN/web `bloklar` ikizi) — üretecin kuralı fikstürle: düz paragraf ve madde (`2.` · `(a)` ·
     `ii)` · `-` · `1.1`) asılı girintiyle akar; tablo / karışık girinti / çizgi satırı aynen, ortak girintisi
     sökülmüş; CRLF akar; boş satırsız GPL paragrafları ayrılır; sözcük kaybı üretimi durdurur. Gönderilen
     sayfada akan blokta satır sonu 0, Apache §1–§9 madde + (a)–(d) iç içe, asılı girinti ve «aynen kırılmaz»
     CSS'i yerinde.
"""
from __future__ import annotations
import pathlib
import re
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
DEFTER = KOK / "tools" / "i18n" / "x151_onaysiz_tr.txt"
SHEET = UYG / "NewComponents" / "Sheets" / "OpenSourceLicensesSheet.swift"
AYAR = UYG / "View" / "Main" / "Settings" / "Settings.swift"
CEKMECE = UYG / "SK" / "Kabuk" / "SKCekmeceIcerigi.swift"
YOL = UYG / "SK" / "Kabuk" / "SKYol.swift"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
HTML = UYG / "Resources" / "Lisanslar" / "lisanslar.html"

BEKLENEN = {
    "settings.row.openSourceLicenses": ("Open Source Licenses", "Açık Kaynak Lisansları"),
    "legal.openSourceLicenses.intro": (
        "This app includes open-source software. Each component's license and copyright notice are listed below.",
        "Bu uygulama açık kaynak yazılım içerir. Her bileşenin lisansı ve telif hakkı bildirimi aşağıda yer alır.",
    ),
}
# Onay 278 (DENETIM-TR-ONAY-278.md, başka göz): başlık ONAY · giriş DÜZELT birebir → ikisi de onaylı, defter boş.
# Değerler BEKLENEN'de çivili (mühür); kayıt x151_onayli.txt.
ONAYSIZ: set = set()
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


L_ = " that is long enough to have been wrapped"
AKIS_FIKSTUR = [
    (f"Para one line{L_}\nwraps here.", [{"t": "p", "g": 0, "i": 0, "x": f"Para one line{L_} wraps here."}]),
    (f"   same indent{L_}\n   flows too", [{"t": "p", "g": 0, "i": 0, "x": f"same indent{L_} flows too"}]),
    (f"  mixed indent first line{L_}\n      indent\n    stays", [{"t": "v", "x": f"mixed indent first line{L_}\n    indent\n  stays"}]),
    ("- item one\n- item two", [{"t": "m", "g": 0, "m": "-", "x": "item one"}, {"t": "m", "g": 0, "m": "-", "x": "item two"}]),
    ("   2. Grant of Copyright License. Subject to the terms and conditions of\n      this License, each Contributor hereby grants to You a perpetual,\n      worldwide license.",
     [{"t": "m", "g": 0, "m": "2.", "x": "Grant of Copyright License. Subject to the terms and conditions of this License, each Contributor hereby grants to You a perpetual, worldwide license."}]),
    ("   4. Redistribution. You may reproduce and distribute copies, provided\n      that You meet the following conditions:\n\n      (a) You must give any other recipients a copy of this License; and\n\n      (b) You must cause any modified files to carry prominent notices\n          stating that You changed the files; and",
     [{"t": "m", "g": 0, "m": "4.", "x": "Redistribution. You may reproduce and distribute copies, provided that You meet the following conditions:"},
      {"t": "m", "g": 3, "m": "(a)", "x": "You must give any other recipients a copy of this License; and"},
      {"t": "m", "g": 3, "m": "(b)", "x": "You must cause any modified files to carry prominent notices stating that You changed the files; and"}]),
    (f"CRLF line one{L_}\r\nflows on Windows.\r\n\r\nNext para.", [{"t": "p", "g": 0, "i": 0, "x": f"CRLF line one{L_} flows on Windows."}, {"t": "p", "g": 0, "i": 0, "x": "Next para."}]),
    ("Above the rule a long line that keeps going on\n----------------------------------------\nLicense for third_party/x:",
     [{"t": "p", "g": 0, "i": 0, "x": "Above the rule a long line that keeps going on"}, {"t": "v", "c": True, "x": "----------------------------------------"}, {"t": "p", "g": 0, "i": 0, "x": "License for third_party/x:"}]),
    ("Component name for the table   Version   License   Notes\nfoo                             1.0       MIT       none",
     [{"t": "v", "x": "Component name for the table   Version   License   Notes\nfoo                             1.0       MIT       none"}]),
    (f"  First paragraph of a GPL copy starts indented{L_}\nand wraps to column zero here.\n  Second paragraph starts indented again{L_}\nwith no blank line before it.",
     [{"t": "p", "g": 0, "i": 2, "x": f"First paragraph of a GPL copy starts indented{L_} and wraps to column zero here."},
      {"t": "p", "g": 0, "i": 2, "x": f"Second paragraph starts indented again{L_} with no blank line before it."}]),
    ("    b) in the case of each subsequent Contributor:\n        i) changes to the Program, and\n        ii) additions to the Program;",
     [{"t": "m", "g": 0, "m": "b)", "x": "in the case of each subsequent Contributor:"}, {"t": "m", "g": 4, "m": "i)", "x": "changes to the Program, and"}, {"t": "m", "g": 4, "m": "ii)", "x": "additions to the Program;"}]),
    ("1.1\t\"Applicable Patent Rights\" mean:  (a) in the case where Apple is the grantor\nof rights, (i) claims of patents that are now or hereafter acquired.",
     [{"t": "m", "g": 0, "m": "1.1", "x": "\"Applicable Patent Rights\" mean:  (a) in the case where Apple is the grantor of rights, (i) claims of patents that are now or hereafter acquired."}]),
]


def akis_bulgulari() -> list[str]:
    sys.path.insert(0, str(KOK / "tools" / "lisans"))
    import uret  # noqa: E402 — üretecin kendi kuralı sınanır
    out = []
    for k, (girdi, beklenen) in enumerate(AKIS_FIKSTUR):
        try:
            b = uret.sozcuk_denetimi(girdi, uret.bloklar(girdi))
        except ValueError as e:
            out.append(f"A5 fikstür {k}: {e}")
            continue
        if b != beklenen:
            out.append(f"A5 fikstür {k}: {b} ≠ {beklenen}")
    b = uret.bloklar("one two\nthree four")
    b[0]["x"] = re.sub(r"\sthree", "", b[0]["x"])
    try:
        uret.sozcuk_denetimi("one two\nthree four", b)
        out.append("A5 sözcük sınavı kayıp sözcüğü geçirdi")
    except ValueError as e:
        if not str(e).startswith("akış sözcük kaybetti (4 → 3) ilk sapma #2"):
            out.append(f"A5 sözcük sınavı iletisi: {e}")
    if HTML.exists():
        h = HTML.read_text(encoding="utf-8")
        akan = re.findall(r'<(?:p class="d"|div class="m")[^>]*>([\s\S]*?)</(?:p|div)>', h)
        if len(akan) < 300:
            out.append(f"A5 sayfada akan blok {len(akan)} (< 300) — akış uygulanmamış")
        if any("\n" in x for x in akan):
            out.append(f"A5 sayfada {sum(1 for x in akan if chr(10) in x)} akan blokta sabit satır sonu")
        ap = h[h.find('<section id="lisans-Apache-2.0">'):]
        for n in range(1, 10):
            if not re.search(rf'<div class="m"><span class="i">{n}\.</span><span>[A-Z]', ap):
                out.append(f"A5 Apache §{n} asılı girintili madde değil")
        if not re.search(r'<div class="m" style="margin-left:1\.5em"><span class="i">\(a\)</span>', ap):
            out.append("A5 Apache (a) iç içe madde değil")
        for css in (".m{display:flex}.m .i{flex:none;min-width:2em;padding-right:.4em}",
                    ".l pre{margin:0 0 8px;white-space:pre;word-break:normal;overflow-x:auto;font-family:ui-monospace,Menlo,monospace}",
                    ".l pre.c{white-space:pre;overflow:hidden}"):
            if css not in h:
                out.append(f"A5 sayfa CSS'i eksik: {css}")
    return out


def tablo(p):
    return {a: d for a, d in SATIR.findall(p.read_text(encoding="utf-8"))}


def main() -> int:
    bulgu: list[str] = []
    r = subprocess.run([sys.executable, str(KOK / "tools/lisans/uret.py"), "--dogrula"], capture_output=True, text=True)
    print(r.stdout.rstrip())
    if r.returncode == 1:
        bulgu.append("A1 lisans listesi bayat ya da eksik (yukarı bak)")
    olculemedi = r.returncode == 2

    en, tr = tablo(EN), tablo(TR)
    for a, (e, t) in BEKLENEN.items():
        if en.get(a) != e:
            bulgu.append(f"A2 EN {a} «{en.get(a)}» ≠ beklenen")
        if tr.get(a) != t:
            bulgu.append(f"A2 TR {a} «{tr.get(a)}» ≠ beklenen")
    defter = {s.split("#", 1)[0].strip() for s in DEFTER.read_text(encoding="utf-8").splitlines()} - {""}
    if defter != ONAYSIZ:
        bulgu.append(f"A2 onaysız defter kümesi farklı: {sorted(defter ^ ONAYSIZ)}")

    ayar = AYAR.read_text(encoding="utf-8")
    if not re.search(r'AppLocale\.t\("purchase\.legal\.terms"\)\) \{\s*router\.pushTermsOfUse\(\)\s*\}\s*SettingsDivider\(\)\s*'
                     r'SettingsSectionRow\(title: AppLocale\.t\("settings\.row\.openSourceLicenses"\)\) \{\s*router\.pushOpenSourceLicenses\(\)', ayar):
        bulgu.append("A3 Classic Ayarlar legal kartında Terms'ten sonra lisans satırı yok")
    if not re.search(r'\.init\(ad: "TERMS",\s*hedef: \.yol\(\.termsOfUse\)\),\s*\.init\(ad: "LICENSES",\s*hedef: \.yol\(\.openSourceLicenses\)\),',
                     CEKMECE.read_text(encoding="utf-8")):
        bulgu.append("A3 SK çekmecesinde TERMS'ten sonra LICENSES satırı yok")
    yol = YOL.read_text(encoding="utf-8")
    if "case openSourceLicenses" not in yol or "case .openSourceLicenses:   router.pushOpenSourceLicenses()" not in yol:
        bulgu.append("A3 SKYol.openSourceLicenses ya da yönlendirmesi yok")
    rt = ROUTER.read_text(encoding="utf-8")
    if "activePath.append(.openSourceLicenses)" not in rt or "case .openSourceLicenses: OpenSourceLicensesSheet()" not in rt:
        bulgu.append("A3 MainFlowRouter lisans ekranını açmıyor")

    sh = SHEET.read_text(encoding="utf-8")
    for a in BEKLENEN:
        if f'AppLocale.t("{a}")' not in sh:
            bulgu.append(f"A4 sheet {a} basmıyor")
    if 'Bundle.main.url(forResource: "lisanslar", withExtension: "html")' not in sh or "loadFileURL" not in sh:
        bulgu.append("A4 sheet paketteki lisanslar.html'i yüklemiyor")
    karar = re.search(r'if url\.isFileURL, let sayfa, url\.path == sayfa\.path \{ return \.allow \}\s*'
                      r'if let s = url\.scheme\?\.lowercased\(\), s == "http" \|\| s == "https" \{ ac\(url\) \}\s*'
                      r'return \.cancel\s*\}', sh)
    if 'UIApplication.shared.open' not in sh or not karar or sh.count("return .allow") != 1:
        bulgu.append("A4 dış bağlantı kararı bozuk (yalnız paketteki sayfa .allow; http(s) → sistem tarayıcısı; başka her şey .cancel)")
    if HTML.exists() and re.search(r"<script|<link|<img|<iframe|src=", HTML.read_text(encoding="utf-8"), re.I):
        bulgu.append("A4 lisanslar.html dış kaynak/betik taşıyor")

    bulgu += akis_bulgulari()

    for b in bulgu:
        print(f"   {b}")
    if bulgu:
        print(f"🔴 acik_kaynak_x151: {len(bulgu)} ihlal")
        return 1
    if olculemedi:
        print("⚪ acik_kaynak_x151: metin + giriş + sayfa 🟢 · pin sürümleri ölçülemedi")
        return 2
    print("🟢 acik_kaynak_x151: liste güncel · EN/TR + onaysız defter · Classic + SK girişi · sayfa yerel · akış (X177)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
