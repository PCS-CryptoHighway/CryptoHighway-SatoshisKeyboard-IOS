#!/usr/bin/env python3
"""
TR BÜYÜK AD — İngilizce kalan adın TR yereliyle büyütülmesi (sk-dil-2, 2026-09-30)

═══ BULGU ════════════════════════════════════════════════════════════════
`sk-dil-tarama` karesi (`IOS-dil/karne/dil/activity-sonra-tr.png`): TR dilde
Activity başlığı "ACTİVİTY", üst şerit "ONLİNE". Kök: büyük harf ROLE
bağlıdır (`rdlYazi(.bolum|.satir|…)`, `appBuyukHarf()`, `buyukHarf(.dil)`)
ve uygulama yereliyle yapılır — Türkçe metin için doğru ("BİLDİRİMLER"),
ama TR'de İngilizce KALAN kelime için yanlış: `i → İ`. İki kaynak:
  · koddaki ham literal (`router.pageTitle = "Activity"`,
    `metricCol(label: "online")`) — çevrilmemiş VE yanlış büyütülmüş;
  · TR tablosunda İngilizce adı küçük harfle taşıyan değer
    (`page.highwayPass` = "Highway Pass" → "HİGHWAY PASS").

═══ YASA ═════════════════════════════════════════════════════════════════
Büyük harf rolü altında TR'de İngilizce kelime küçük `i` taşımaz. Ya TR
karşılığı yazılır (sözcükse) ya da ad ise tabloda/kodda BÜYÜK harfle
saklanır ("ACTIVITY", "HIGHWAY PASS", "İlk STRIKE") — büyük `I` her
yerelde `I` kalır.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  K1 TABLO DEĞERİ — büyük harf bağlamında çözülen anahtarın TR değerinde,
     EN değerinde de AYNEN geçen, küçük `i` taşıyan ASCII kelime.
  K2 HAM LİTERAL — büyük harf bağlamındaki ham (anahtar olmayan) literalde
     küçük `i` taşıyan kelime. Üç yol: `Text(…)` zinciri · sayfa başlığı
     (`.pageTitle(…)` / `router.pageTitle = …` → `PageTitleView.appBuyukHarf`)
     · parametreyle taşınan etiket (`func f(label:)` içinde `Text(label)` +
     büyük harf rolü → çağrı yerindeki `label: "…"`).
  V  VAKUM — büyük harf bağlamı ≥ 500 · çözülen anahtar ≥ 400 · sayfa
     başlığı kaynağı ≥ 40 · parametre yolu ≥ 80 · kapsayıcı ≥ 4 · bileşen
     biçimi ≥ 12 (dedektör körleşirse düşer).

  K3 KAPSAYICI (sk-dil-3) — rol bir `{…}` bloğuna bağlıysa
     (`HStack { … }.rdlYazi(.satir)`, `.overlay {…}` atlanarak) `.textCase`
     ORTAMDIR: bloğun içindeki her literal/anahtar yargılanır.
  K4 ORTAK BİLEŞEN (sk-dil-3) — parametre yolu bileşenin parametreyi çizdiği
     her biçimi tanır: `Text(p)` · `Text(verbatim: p)` ·
     `Text(LocalizedStringKey(p))` · `Text(AppLocale.t(p))`; rol bir ifadeyle
     gelebilir (`.rdlYazi(buyuk ? .kartBasligi : .rozet)`,
     `.appBuyukHarf(.uppercase)`). Çağrı yerinde YALNIZ o parametrenin değeri
     okunur (satırın kalanı başka parametredir).
     Ölçüm (taban `4e6228de` üstünde): eski nöbet 0, genişletilmiş nöbet 3 —
     `SettingsSectionTitle(title: "Visuals" | "Account & Security" |
     "Legal & Policies")`; üçü de nokta-anahtara bağlandı.

═══ KÖR NOKTA — YAZILI ═══════════════════════════════════════════════════
  · Kapsayıcı tespiti satır tabanlıdır: alıcı `}` ile bitmeli; tek satırda
    `VStack { Text(a) }.rdlYazi(.satir)` biçimi de tutulur, ama rolü bir
    değişkende saklayıp (`let stil = …; x.rdlYazi(stil)`) uygulayan yer
    görülmez (ölçüldü 10-01: 0 yer).
  · Dinamik anahtar (`kok + ".title"`) çözülmez (ölçüldü 09-30: KeyNetwork ·
    RecordHall `.title` değerlerinin hepsi Türkçe büyük harf).
  · Sunucudan gelen metin (model üyesi) — `strings_doctor` C14'ün alanı.

MUTASYON: `tr_buyuk_ad_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway/Localization"
KAYNAK = KOK / "CryptoHighway"

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
BUYUK = re.compile(r"\.rdlYazi\(\.(?:bolum|satir|eylem|etiket|rozet|dugme|tus|istem)\)"
                   r"|\.appBuyukHarf\(\s*\)|buyukHarf\(\.dil\)"
                   # sk-dil-3 — ROL BİR İFADEYLE GELİR: `.rdlYazi(buyuk ? .kartBasligi : .rozet)`
                   # dallardan biri kasalıysa bağlamdır; `.appBuyukHarf(.uppercase)` açık argümanla.
                   r"|\.rdlYazi\([^)\n]*\?[^)\n]*\.(?:bolum|satir|eylem|etiket|rozet|dugme|tus|istem)\b"
                   r"|\.appBuyukHarf\([^)\n]*\.uppercase")
# Parametre yolu: büyük harf rolü altındaki `Text(p)` · `Text(verbatim: p)` ·
# `Text(LocalizedStringKey(p))` · `Text(AppLocale.t(p))` — ortak bileşenin
# kendi parametresini çizdiği her biçim (sk-dil-3: `SettingsSectionTitle`
# `Text(LocalizedStringKey(title)).appBuyukHarf()` ilk biçimle görünmüyordu).
# `RDLCarpanliMetin(p)` (K6 · I-K6-7) metni uygulama yereliyle KENDİSİ büyütür
# (`buyukHarf(.dil)`): aynı TR i → İ sorusu, aynı yol.
TEXT_PARAM = re.compile(r"\b(?:Text|RDLCarpanliMetin)\(\s*(?:verbatim:\s*)?(?:LocalizedStringKey\(\s*|AppLocale\.t\(\s*)?"
                        r"([a-z][A-Za-z0-9_]*)\s*\)")
LITERAL = re.compile(r'"((?:[^"\\]|\\.)*)"')
NOKTA = re.compile(r"[a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+")
KELIME = re.compile(r"[A-Za-z]+")
GERI = 16   # büyük harf modifier'ından geriye bakılan satır
# sk-dil-3 ölçümü (2026-10-01): 7 kapsayıcı bağlam (bağımsız sayımla aynı) ·
# 160 parametre yolu · 27 bileşen biçimi (LSK/AppLocale/verbatim). Eşik ≈ yarısı.
KAPSAYICI_ESIK = 4
PARAMETRE_ESIK = 80
BILESEN_BICIMI_ESIK = 12

# TR'de de sözcük olan ASCII kelimeler: TR yereliyle büyütülmesi DOĞRUDUR.
ISTISNA_KELIME = {
    "Terminal": "TR sözcüğü (terminal) — `page.terminal` TR'de TERMİNAL doğru Türkçe",
}


def tablolar():
    en, tr = {}, {}
    for dil, hedef in (("en", en), ("tr", tr)):
        for p in sorted((LOC / f"{dil}.lproj").glob("*.strings")):
            for m in SATIR.finditer(p.read_text(encoding="utf-8")):
                hedef[m.group(1)] = m.group(2)
    return en, tr


def enterpolasyonsuz(s: str) -> str:
    out, i = [], 0
    while i < len(s):
        if s.startswith("\\(", i):
            i, derin = i + 2, 1
            while i < len(s) and derin:
                derin += {"(": 1, ")": -1}.get(s[i], 0)
                i += 1
            out.append(" ")
            continue
        out.append(s[i])
        i += 1
    return "".join(out).replace("\\n", " ")


def i_kelimeleri(metin: str, en_deger=None) -> list:
    ws = [w for w in KELIME.findall(enterpolasyonsuz(metin)) if "i" in w and w not in ISTISNA_KELIME]
    if en_deger is not None:
        ev = set(KELIME.findall(enterpolasyonsuz(en_deger)))
        ws = [w for w in ws if w in ev]
    return ws


def literaller(kod: str):
    for m in LITERAL.finditer(kod):
        once = kod[:m.start()]
        if re.search(r"value:\s*$", once):
            continue          # `t(key, value: "EN yedek")` — ekrana TR değeri gider
        if re.search(r"(systemName|named|forKey|Image)\s*:?\s*\(?\s*$", once):
            continue
        yield m.group(1)


def arguman_degeri(kalan: str) -> str:
    """`par: <değer>, öteki: …)` → `<değer>` (dize ve iç parantez dengeli)."""
    derin, tirnak, j = 0, False, 0
    while j < len(kalan):
        ch = kalan[j]
        if tirnak:
            if ch == "\\":
                j += 2
                continue
            if ch == '"':
                tirnak = False
        elif ch == '"':
            tirnak = True
        elif ch in "([{":
            derin += 1
        elif ch in ")]}":
            if derin == 0:
                return kalan[:j]
            derin -= 1
        elif ch == "," and derin == 0:
            return kalan[:j]
        j += 1
    return kalan


def kapsayici_blok(satirlar, i, sutun):
    """Büyük harf niteleyicisi bir `{…}` bloğuna mı bağlı? → (ilk, son) | None.

    Niteleyici zincirini geriye yürür (`.` ile başlayan satırlar; içinde
    blok açan niteleyici — `.overlay { … }` — bütünüyle atlanır), alıcının
    son satırına varır. Alıcı `}` ile bitiyorsa parantez dengesiyle bloğun
    açılışı bulunur. Dize içi parantez sayılmaz.
    """
    def kod(j):
        return re.sub(r'"(?:[^"\\]|\\.)*"', '""', satirlar[j].split("//")[0])

    def acilis(son):
        derin = 0
        for j in range(son, max(-1, son - 400), -1):
            t = kod(j) if j != son else kod(j)
            for ch in reversed(t):
                if ch == "}":
                    derin += 1
                elif ch == "{":
                    derin -= 1
                    if derin == 0:
                        return j
        return None

    on = kod(i)[:sutun].rstrip()
    if on.lstrip() and not on.lstrip().startswith("."):
        alici, j = on, i
    else:
        j = i - 1
        while j >= 0:
            t = kod(j).strip()
            if not t:
                j -= 1
                continue
            if t.startswith("."):
                j -= 1
                continue
            if t.startswith("}"):
                a = acilis(j)
                if a is not None and kod(a).strip().startswith("."):
                    j = a - 1          # niteleyici bloğu (`.overlay {`) — alıcı yukarıda
                    continue
            break
        if j < 0:
            return None
        alici = kod(j).rstrip()
    if not alici.endswith("}"):
        return None
    a = acilis(j)
    return (a, j) if a is not None and a < j else None


def main() -> int:
    en, tr = tablolar()
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    kirmizi: dict = {}
    baglam = cozulen = sayfa = kapsayici = 0
    parametreler = []   # (fonksiyon/yapı adı, parametre)

    def yargila(lit, yer, yol):
        nonlocal cozulen
        if NOKTA.fullmatch(lit):
            if lit in tr:
                cozulen += 1
                w = i_kelimeleri(tr[lit], en.get(lit, ""))
                if w:
                    kirmizi[(yer, lit)] = f"K1 · {yer} [{yol}] {lit} = \"{tr[lit]}\"  ← {' '.join(w)}"
            return
        if lit.endswith(".") or lit.startswith("."):
            return            # dinamik anahtar öneki/soneki (`kok + ".title"`)
        w = i_kelimeleri(lit)
        if w:
            kirmizi[(yer, lit)] = f"K2 · {yer} [{yol}] \"{lit[:60]}\"  ← {' '.join(w)}"

    bilesen_bicimi = set()   # Text(LSK(p)) · Text(AppLocale.t(p)) · Text(verbatim: p)

    def parametre_kaydet(satirlar, j, kod):
        for m in TEXT_PARAM.finditer(kod):
            for k in range(j, -1, -1):
                fm = re.search(r"\bfunc\s+([A-Za-z0-9_]+)\s*\(|\bstruct\s+([A-Za-z0-9_]+)", satirlar[k])
                if fm:
                    parametreler.append((fm.group(1) or fm.group(2), m.group(1)))
                    if re.search(r"LocalizedStringKey\(|AppLocale\.t\(|verbatim:", m.group(0)):
                        bilesen_bicimi.add((fm.group(1) or fm.group(2), m.group(1)))
                    break

    for p in dosyalar:
        rel = p.relative_to(KOK)
        satirlar = p.read_text(encoding="utf-8").split("\n")
        for i, s in enumerate(satirlar):
            if s.lstrip().startswith("//") or not BUYUK.search(s):
                continue
            baglam += 1
            # ── KAPSAYICI (sk-dil-3) — kural bir `{…}` bloğuna bağlıysa
            #    (`HStack { Text(a); Text(b) }.rdlYazi(.satir)`) `.textCase`
            #    ORTAMDIR: bloğun İÇİNDEKİ her Text büyür. Eski tarama en yakın
            #    `Text(`te duruyor, kardeşleri görmüyordu.
            blok = kapsayici_blok(satirlar, i, BUYUK.search(s).start())
            if blok:
                kapsayici += 1
                for j in range(blok[0], blok[1] + 1):
                    kod = satirlar[j].split("//")[0]
                    for lit in literaller(kod):
                        yargila(lit, f"{rel}:{j + 1}", "kapsayıcı")
                    parametre_kaydet(satirlar, j, kod)
                continue
            for j in range(i, max(-1, i - GERI), -1):
                kod = satirlar[j].split("//")[0]
                for lit in literaller(kod):
                    yargila(lit, f"{rel}:{j + 1}", "rol")
                parametre_kaydet(satirlar, j, kod)
                if re.search(r"\bText\(|\bRDLCarpanliMetin\(|Label\(|Button\(", kod):
                    break

    # Parametre yolu yalnız çağrısı bir literal/anahtar TAŞIYANLAR için anlamlı.
    parametre_yolu = 0
    for p in dosyalar:
        rel = p.relative_to(KOK)
        for i, s in enumerate(p.read_text(encoding="utf-8").split("\n")):
            if s.lstrip().startswith("//"):
                continue
            kod = s.split("//")[0]
            m = re.search(r"pageTitle(?:\s*=\s*|\()(.*)", kod)
            if m and "func " not in kod:
                sayfa += 1
                for lit in literaller(m.group(1)):
                    yargila(lit, f"{rel}:{i + 1}", "sayfa başlığı")
            for ad, par in set(parametreler):
                if re.search(r"\b" + ad + r"\(", kod):
                    pm = re.search(r"\b" + par + r":\s*(.*)", kod)
                    if pm:
                        parametre_yolu += 1
                        # Yalnız O parametrenin değeri (ilk üst-düzey `,`/`)`a kadar):
                        # satırın kalanı (`a11y: "…"`) başka parametredir — ölçüldü
                        # sk-dil-3, `zoneButton(sub:)` satırındaki a11y anahtarı sızıyordu.
                        for lit in literaller(arguman_degeri(pm.group(1))):
                            yargila(lit, f"{rel}:{i + 1}", f"{ad}({par}:)")

    vakum = []
    if baglam < 500:
        vakum.append(f"büyük harf bağlamı {baglam} (≥ 500)")
    if cozulen < 400:
        vakum.append(f"çözülen anahtar {cozulen} (≥ 400)")
    if sayfa < 40:
        vakum.append(f"sayfa başlığı kaynağı {sayfa} (≥ 40)")
    if parametre_yolu < PARAMETRE_ESIK:
        vakum.append(f"parametre yolu {parametre_yolu} (≥ {PARAMETRE_ESIK})")
    if len(bilesen_bicimi) < BILESEN_BICIMI_ESIK:
        vakum.append(f"bileşen biçimi {len(bilesen_bicimi)} (≥ {BILESEN_BICIMI_ESIK}) — "
                     "`Text(LocalizedStringKey(p))` yolu körleşti")
    if kapsayici < KAPSAYICI_ESIK:
        vakum.append(f"kapsayıcı bağlam {kapsayici} (≥ {KAPSAYICI_ESIK})")
    if vakum:
        print("🔴 VAKUM: " + " · ".join(vakum) + " — dedektör kör")
        return 1

    if kirmizi:
        for s in sorted(kirmizi.values()):
            print(f"  · {s}")
        print(f"🔴 TR BÜYÜK AD — {len(kirmizi)} bulgu: TR'de İngilizce kelime TR yereliyle "
              f"büyütülüyor (i → İ). TR karşılığını yaz ya da adı BÜYÜK harfle sakla.")
        return 1
    print(f"✅ TR BÜYÜK AD TEMİZ — {baglam} büyük harf bağlamı · {cozulen} çözülen anahtar · "
          f"{sayfa} sayfa başlığı · {parametre_yolu} parametre yolu · {kapsayici} kapsayıcı · "
          f"{len(bilesen_bicimi)} bileşen biçimi · "
          f"{len(ISTISNA_KELIME)} gerekçeli istisna kelime")
    return 0


sys.exit(main())
