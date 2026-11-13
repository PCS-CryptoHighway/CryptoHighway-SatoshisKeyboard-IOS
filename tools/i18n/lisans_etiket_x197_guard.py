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
     aynen; EN → hiçbir etiket değişmez, lang yazılmaz; ekranda (lang'la büyütülmüş) BILDIRIM/TIPI 0.
"""
from __future__ import annotations
import json
import pathlib
import re
import subprocess
import sys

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
const ogeler = etiketler.map((x) => ({ textContent: x, attr: {}, setAttribute(k, v) { this.attr[k] = v; } }));
let yuklendi = false; const bekleyen = [];
const document = { readyState: 'loading', querySelectorAll: (q) => (q === '.t' && yuklendi ? ogeler : []),
  addEventListener: (o, f) => { if (o === 'DOMContentLoaded') bekleyen.push(f); } };
new Function('document', `(function(){var d=${JSON.stringify(dil)},m=${JSON.stringify(sozluk)};${govde}})();`)(document);
yuklendi = true; bekleyen.forEach((f) => f());
process.stdout.write(JSON.stringify(ogeler.map((o) => [o.textContent, o.attr.lang || null,
  o.textContent.toLocaleUpperCase(o.attr.lang || 'en')])));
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


def main() -> int:
    bulgu: list[str] = []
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
            for (kaynak, (yazi, lang, gorunen)) in zip(ornek, sonuc_tr):
                if kaynak in tr and tr[kaynak] != kaynak:
                    if (yazi, lang) != (tr[kaynak], "tr"):
                        bulgu.append(f"E6 TR «{kaynak}» → «{yazi}» lang={lang} (beklenen «{tr[kaynak]}» lang=tr)")
                        break
                elif (yazi, lang) != (kaynak, None):
                    bulgu.append(f"E6 TR sözlükte olmayan «{kaynak}» değişti → «{yazi}» lang={lang}")
                    break
            if any(re.search(r"BILDIRIM|TIPI", x[2]) for x in sonuc_tr):
                bulgu.append("E6 TR ekranda noktasız BILDIRIM / TIPI")
            if [(x[0], x[1]) for x in sonuc_en] != [(x, None) for x in ornek]:
                bulgu.append("E6 EN sayfada etiket değişti ya da lang yazıldı (EN bayt bayt aynı değil)")

    for b in bulgu:
        print(f"   {b}")
    if bulgu:
        print(f"🔴 lisans_etiket_x197: {len(bulgu)} ihlal")
        return 1
    print(f"🟢 lisans_etiket_x197: etiket {len(etiketler)} ({', '.join(sorted(set(etiketler)))}) · çevrilen {len(sozluk)} · "
          f"teknik ad {len(TEKNIK_AD & uretec)} · TR {sum(1 for x in etiketler if x in tr)} satır «{', '.join(tr[x] for x in sorted(tr))}» lang=tr · EN aynen")
    return 0


if __name__ == "__main__":
    sys.exit(main())
