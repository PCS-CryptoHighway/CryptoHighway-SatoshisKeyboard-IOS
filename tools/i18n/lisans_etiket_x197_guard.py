#!/usr/bin/env python3
"""X197 (Onay 279) — lisans sayfası köken etiketleri uygulamanın dilinde (iOS).

`tools/lisans/uret.py` etiketi kaynak baytıyla yazar (`TUR`), sayfa tek dilli kalır; sheet
(`OpenSourceLicensesSheet.swift › LisansSayfasi.etiketBetigi`) yüklemede uygulamanın dilindeki karşılığı yazar.

  E1 sayfadaki her etiket üretecin bildiği bir etiket (elle yazılmış etiket yok)
  E2 üretecin her etiketi ya teknik ad (SPM: KARAR 121 a·d, kalır) ya da sözlükte
     (`legal.openSourceLicenses.kind.*`) — yeni köken türü sessizce İngilizce kalmaz
  E3 sheet'in çevirdiği küme (`kokenEtiketleri`) = sözlük; sheet etiket betiğini `atDocumentEnd`
     ile ekler ve değerleri `AppLocale.t("legal.openSourceLicenses.kind.…")`ten alır
  E4 EN değer kaynak baytına eşit (EN sayfa bayt bayt aynı)
  E5 TR değer Onay 279 baytı; TR büyük harf (noktasız «BILDIRIM» / «TIPI» 0); betik `lang` yazar
  E6 DAVRANIŞ — sheet'in betik gövdesi node'da gerçek sayfanın etiketleri üzerinde koşar (sahte DOM;
     gövde ayrışmadan sorgu boş): TR → her `bundled` «GÖMÜLÜ» + lang="tr", SPM ve bilinmeyen tür
     aynen; EN → hiçbir etiket değişmez, lang yazılmaz; ekranda (lang'la büyütülmüş) BILDIRIM/TIPI 0;
     çevrilen etiket bölünmez (`white-space:nowrap`), öteki etiketin stiline dokunulmaz.
  E7 SWIFT SARMALAYICISI — `kokenEtiketleri` … `etiketBetigi` kaynaktan olduğu gibi çıkarılır, `xcrun swiftc`
     ile DERLENİR ve koşar: «tr-TR» → d="tr", sözlük JSON'u kaçışlı, gövde aynen, sonuç E6'nın sahte DOM'unda
     TR «GÖMÜLÜ»@tr; xcrun yoksa ⚪ (derlenmeyen sarmalayıcı kanıt değildir).
"""
from __future__ import annotations
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
SHEET = UYG / "NewComponents" / "Sheets" / "OpenSourceLicensesSheet.swift"
HTML = UYG / "Resources" / "Lisanslar" / "lisanslar.html"
URETEC = KOK / "tools" / "lisans" / "uret.py"
TEKNIK_AD = {"SPM"}
ONEK = "legal.openSourceLicenses.kind."
# Onay 279 (ONAY-279-ONERI-2026-11-13.md + orkestra bf459be8 11-13 17:5x); kayıt tools/i18n/x197_onayli.txt.
ONAY_279 = {"bundled": "GÖMÜLÜ"}
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)

NODE = r"""
const [govde, dil, sozluk, etiketler] = JSON.parse(require('fs').readFileSync(0, 'utf8'));
const ogeler = etiketler.map((x) => ({ textContent: x, attr: {}, style: {}, setAttribute(k, v) { this.attr[k] = v; } }));
let yuklendi = false; const bekleyen = [];
const document = { readyState: 'loading', querySelectorAll: (q) => (q === '.t' && yuklendi ? ogeler : []),
  addEventListener: (o, f) => { if (o === 'DOMContentLoaded') bekleyen.push(f); } };
new Function('document', `(function(){var d=${JSON.stringify(dil)},m=${JSON.stringify(sozluk)};${govde}})();`)(document);
yuklendi = true; bekleyen.forEach((f) => f());
process.stdout.write(JSON.stringify(ogeler.map((o) => [o.textContent, o.attr.lang || null,
  o.textContent.toLocaleUpperCase(o.attr.lang || 'en'), o.style.whiteSpace || null])));
"""


def tablo(p):
    return {a: d for a, d in SATIR.findall(p.read_text(encoding="utf-8"))}


def tr_buyuk(s):
    return s.replace("i", "İ").replace("ı", "I").upper()


def davranis(govde, dil, sozluk, etiketler):
    r = subprocess.run(["node", "-e", NODE], input=json.dumps([govde, dil, sozluk, etiketler]),
                       capture_output=True, text=True)
    if r.returncode != 0:
        return None, r.stderr.strip()[-300:]
    return json.loads(r.stdout), None


def swift_betikleri(sh: str):
    """→ ((TR betiği, EN betiği), None) ya da (None, neden). Kaynak bayt değiştirilmeden derlenir."""
    if shutil.which("xcrun") is None:
        return None, "xcrun yok"
    a, b = sh.find("    static let kokenEtiketleri"), sh.find("    /// Yerel sayfa ve çapaları WebView'de kalır")
    if a < 0 or b < a:
        return None, "kaynakta kokenEtiketleri … etiketBetigi aralığı yok"
    kod = ("import Foundation\nenum P {\n" + sh[a:b] + "}\n"
           'print(P.etiketBetigi(dil: "tr-TR", sozluk: ["bundled": "GÖMÜLÜ", "x\\"/": "<\\u{2028}>"]))\n'
           'print(P.etiketBetigi(dil: "en", sozluk: ["bundled": "bundled"]))\n')
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-lisans-etiket-x197-") as d:
        kaynak, ikili = pathlib.Path(d) / "p.swift", pathlib.Path(d) / "p"
        kaynak.write_text(kod, encoding="utf-8")
        r = subprocess.run(["xcrun", "swiftc", str(kaynak), "-o", str(ikili)], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": dev}, timeout=600)
        if r.returncode != 0:
            return None, "DERLENMEDİ: " + (r.stderr or r.stdout)[-600:]
        k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
        satir = k.stdout.rstrip("\n").split("\n")  # U+2028 satır sayılmaz
        return ((satir[0], satir[1]), None) if k.returncode == 0 and len(satir) == 2 else (None, f"koşmadı: {k.stderr[-300:]}")


NODE_TAM = r"""
const [betik, etiketler] = JSON.parse(require('fs').readFileSync(0, 'utf8'));
const ogeler = etiketler.map((x) => ({ textContent: x, attr: {}, style: {}, setAttribute(k, v) { this.attr[k] = v; } }));
let yuklendi = false; const bekleyen = [];
const document = { readyState: 'loading', querySelectorAll: (q) => (q === '.t' && yuklendi ? ogeler : []),
  addEventListener: (o, f) => { if (o === 'DOMContentLoaded') bekleyen.push(f); } };
new Function('document', betik)(document);
yuklendi = true; bekleyen.forEach((f) => f());
process.stdout.write(JSON.stringify(ogeler.map((o) => [o.textContent, o.attr.lang || null, o.style.whiteSpace || null])));
"""


def main() -> int:
    bulgu: list[str] = []
    olculemedi: list[str] = []
    m = re.search(r"^TUR = \{([^}]*)\}", URETEC.read_text(encoding="utf-8"), re.M)
    uretec = set(re.findall(r'"\w+":\s*"([^"]+)"', m.group(1))) if m else set()
    if not uretec:
        bulgu.append("E1 uret.py TUR bulunamadı")
    html = HTML.read_text(encoding="utf-8")
    etiketler = re.findall(r'<span class="t">([^<]*)</span>', html)
    if not etiketler:
        bulgu.append("E1 sayfada köken etiketi yok")
    if set(etiketler) - uretec:
        bulgu.append(f"E1 sayfada üretecin bilmediği etiket: {sorted(set(etiketler) - uretec)}")

    en = {a[len(ONEK):]: d for a, d in tablo(EN).items() if a.startswith(ONEK)}
    tr = {a[len(ONEK):]: d for a, d in tablo(TR).items() if a.startswith(ONEK)}
    sozluk = set(en) & set(tr)
    if uretec - TEKNIK_AD - sozluk:
        bulgu.append(f"E2 sözlükte olmayan köken etiketi (TR ekranda İngilizce kalır): {sorted(uretec - TEKNIK_AD - sozluk)}")
    if set(en) != set(tr):
        bulgu.append(f"E2 EN/TR sözlük anahtarları ayrık: EN {sorted(en)} · TR {sorted(tr)}")
    if (set(en) | set(tr)) - uretec:
        bulgu.append(f"E2 sözlükte üretecin bilmediği etiket: {sorted((set(en) | set(tr)) - uretec)}")

    sh = SHEET.read_text(encoding="utf-8")
    k = re.search(r"static let kokenEtiketleri = \[([^\]]*)\]", sh)
    ekran = set(re.findall(r'"([^"]+)"', k.group(1))) if k else set()
    if ekran != sozluk:
        bulgu.append(f"E3 sheet'in çevirdiği etiketler {sorted(ekran)} ≠ sözlük {sorted(sozluk)}")
    if not re.search(r"WKUserScript\(source: Self\.etiketBetigi\(dil: dil, sozluk: etiketler\), injectionTime: \.atDocumentEnd", sh):
        bulgu.append("E3 sheet etiket betiğini atDocumentEnd'de eklemiyor")
    if not re.search(r'dil: AppLocale\.code, etiketler: LisansSayfasi\.kokenEtiketleri\.reduce\(into: \[:\]\) \{\s*'
                     r'\$0\[\$1\] = AppLocale\.t\("legal\.openSourceLicenses\.kind\.\\\(\$1\)"\)', sh):
        bulgu.append("E3 sheet etiket sözlüğünü uygulamanın dilinden (AppLocale) kurmuyor")

    for a, d in en.items():
        if d != a:
            bulgu.append(f"E4 EN {ONEK}{a} = «{d}» (kaynak bayt «{a}» olmalı)")
    for a, d in tr.items():
        if ONAY_279.get(a) != d:
            bulgu.append(f"E5 TR {ONEK}{a} = «{d}» (Onay 279: «{ONAY_279.get(a)}»)")
        if tr_buyuk(d) != d or re.search(r"BILDIRIM|TIPI", d):
            bulgu.append(f"E5 TR {ONEK}{a} = «{d}» TR büyük harf değil")

    g = re.search(r'static let etiketGovdesi = #"(.*)"#', sh)
    if not g:
        bulgu.append("E6 sheet'te etiketGovdesi yok")
    elif "setAttribute('lang',d)" not in g.group(1):
        bulgu.append("E5 betik çevrilen etikete lang yazmıyor (CSS büyütmesi dilin kuralıyla olmaz)")
    if g and etiketler:
        ornek = etiketler + ["yeni-tur"]
        sonuc_tr, hata = davranis(g.group(1), "tr", tr, ornek)
        sonuc_en, hata_en = davranis(g.group(1), "en", en, ornek)
        if hata or hata_en:
            bulgu.append(f"E6 betik node'da koşmadı: {hata or hata_en}")
        else:
            for (kaynak, (yazi, lang, gorunen, ws)) in zip(ornek, sonuc_tr):
                if kaynak in tr and tr[kaynak] != kaynak:
                    if (yazi, lang, ws) != (tr[kaynak], "tr", "nowrap"):
                        bulgu.append(f"E6 TR «{kaynak}» → «{yazi}» lang={lang} white-space={ws} (beklenen «{tr[kaynak]}» lang=tr nowrap)")
                        break
                elif (yazi, lang, ws) != (kaynak, None, None):
                    bulgu.append(f"E6 TR sözlükte olmayan «{kaynak}» değişti → «{yazi}» lang={lang}")
                    break
            if any(re.search(r"BILDIRIM|TIPI", x[2]) for x in sonuc_tr):
                bulgu.append("E6 TR ekranda noktasız BILDIRIM / TIPI")
            if [(x[0], x[1], x[3]) for x in sonuc_en] != [(x, None, None) for x in ornek]:
                bulgu.append("E6 EN sayfada etiket değişti ya da lang yazıldı (EN bayt bayt aynı değil)")

    if g and etiketler:
        betikler, neden = swift_betikleri(sh)
        if betikler is None:
            (olculemedi if neden == "xcrun yok" else bulgu).append(f"E7 Swift sarmalayıcısı: {neden}")
        else:
            tr_b, en_b = betikler
            if not tr_b.startswith('(function(){var d="tr",m={') or not tr_b.endswith(g.group(1) + "})();"):
                bulgu.append(f"E7 TR betiği biçimi: {tr_b[:120]}…")
            for b, beklenen in ((tr_b, [("GÖMÜLÜ", "tr", "nowrap") if x == "bundled" else (x, None, None) for x in etiketler]),
                                (en_b, [(x, None, None) for x in etiketler])):
                r = subprocess.run(["node", "-e", NODE_TAM], input=json.dumps([b, etiketler]), capture_output=True, text=True)
                if r.returncode != 0:
                    bulgu.append(f"E7 Swift'in ürettiği betik node'da koşmadı: {r.stderr.strip()[-300:]}")
                    break
                if [tuple(x) for x in json.loads(r.stdout)] != beklenen:
                    bulgu.append("E7 Swift'in ürettiği betik beklenen etiketleri vermedi")

    for b in bulgu:
        print(f"   {b}")
    if bulgu:
        print(f"🔴 lisans_etiket_x197: {len(bulgu)} ihlal")
        return 1
    if olculemedi:
        print(f"⚪ lisans_etiket_x197: E1–E6 🟢 · {'; '.join(olculemedi)}")
        return 2
    print(f"🟢 lisans_etiket_x197: etiket {len(etiketler)} ({', '.join(sorted(set(etiketler)))}) · çevrilen {len(sozluk)} · "
          f"teknik ad {len(TEKNIK_AD & uretec)} · TR {sum(1 for x in etiketler if x in tr)} satır «{', '.join(tr[x] for x in sorted(tr))}» lang=tr · EN aynen · Swift sarmalayıcısı derlendi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
