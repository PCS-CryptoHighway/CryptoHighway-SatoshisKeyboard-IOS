#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
A11Y SABİT DİZE NÖBETİ — VoiceOver'ın okuduğu her söz dil kapısından geçer
(iOS Blok 132 · 2026-10-09, orkestra local_1ba99a12)

═══ NEDEN ═════════════════════════════════════════════════════════════════
Daily Challenge zincir sayacı TR ekranda "HEDEF ZİNCİR" yazarken VoiceOver
"3 of 12 chains" diyordu (`DailyChallengeView` `.accessibilityLabel(… ? "\\(…)
of \\(…) chains" : "No chains yet, target …")`). RN Blok 130 ölçtü; aynı rol
iOS'ta 5 yerde daha vardı (görev şeridi ×2 · relic sayacı · başarım rozeti).
Gören oyuncu Türkçe okur, duyan oyuncu İngilizce duyar: tek panel iki dil.
SwiftUI'da `.accessibilityLabel("…")` düz dizeyi `LocalizedStringKey` sayar;
tabloda öyle bir anahtar yoksa dize OLDUĞU GİBİ okunur — sessiz İngilizce.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  A1 SABİT DİZE — a11y modifier'ının (`.accessibilityLabel/Hint/Value/
     Action/CustomContent/InputLabels(` · UIKit `accessibilityLabel/Hint/
     Value =`) argümanındaki harf taşıyan her dize literali şu üç yoldan
     biridir, değilse 🔴:
       · dil kapısının ilk argümanı (`AppLocale.t/plural` · `<Ad>Metin.t/tf/cogul`
         · `LocalizedStringKey`) ya da modifier'ın / `Text(`in örtük
         `LocalizedStringKey`i → ANAHTAR; EN'de VE TR'de bulunur (A2);
       · `AppLocale.t(…, value: "…")` yedeği (anahtarı ayrıca A2'den geçer);
       · `ISTISNA`da dosya + dize ADIYLA ve gerekçesiyle (özel ad).
     `Text(verbatim: "…")` ve düz `"… of … chains"` A1'e takılır.
  A2 ANAHTAR VAR — A1'in anahtar saydığı her literal EN'de ve TR'de en az
     bir `.strings` tablosunda var (yoksa çalışma anında anahtarın kendisi
     okunur).
  A3 ONAYSIZ TR — `a11y_onaysiz_tr.txt` (KARAR 81'in iOS-yerli aynası: Server
     i18n evi yalnız `sk.*` taşır; `a11y.*` iOS'un evidir): her satır EN'de
     ve TR'de var, TR ≠ EN, yinelenmez. Yazan oturum satırı çıkarmaz.
  A4 İSTİSNA BAYAT — `ISTISNA` girdisinin dizesi dosyasında a11y
     modifier'ında artık yoksa 🔴.
  A5 VAKUM — ≥ 190 a11y modifier'ı, ≥ 60 literal, ≥ 45 anahtar ayrıştırıldı.
  A6 ARGÜMAN SAYISI — argümanlı biçim kapısı (`AppLocale.t/plural("k", …)` ·
     `<Ad>Metin.tf("k", …)`) şablonun istediğinden AZ argüman veremez: eksik
     `%n$@` `String(format:)`ta tanımsız bellek okur (çöküş ya da çöp ses).
     Bulgu: `HighWaterHall` `highwater.a11y.rung` 4 yer tutucu, 3 argüman.
  A7 ANLAM EKİ (Blok 143, DENETİM-TR-ONAY-2 §F A5) — `a11y.*` TR satırında
     "hedef" yalnız EN'de ya da anahtar adında "target"/"goal" varsa geçer (EN'de olmayan anlam
     eklenmez: `a11y.relics.owned` "3 relic elde, hedef 5" — 5 setin boyu).
     Ayrıca kesmeli sözcükle kurulan ekli kesir ("%2$d relic'in %1$d'i")
     TR'de yazılmaz: `TurkceSayiEki` kesri yalnız düz sözcükte tanır, kesmeli
     sözcükte belirtme eki basar ("5 relic'in 2'yi" — ölçüldü).

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: kök ya da tablo okunamazsa 2 döner.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
ONAYSIZ = Path(__file__).resolve().parent / "a11y_onaysiz_tr.txt"
# Blok 212 (DENETIM-TR-ONAY-4 §C A1): onaylanan satır defterden buraya, değeriyle.
# Onay 70 §L L3 (orkestra KARARI; KARAR 57 d · 116 c): «relic'ten» → «relic içinden» — onaylı değer yeniden açıldı,
# satır `a11y_onaysiz_tr.txt`e döndü. Onay 71 (DENETIM-TR-ONAY-71-RELIC-2026-10-16 §A): ONAY → yeni değerle geri kapandı.
ONAYLI = {"a11y.relics.owned": "%2$d relic içinden %1$d elde"}

# A1 — yalnız özel ad; gerekçe zorunlu (A4 bayatı yakalar).
ISTISNA = {
    ("SK/Klavye/SKKlavyeSanati.swift", "Satoshi's Keyboard"):
        "ürün adı (özel ad) — iki dilde aynı söylenir; KARAR 23 (b) bilerek İngilizce kalanlar",
}

MOD = re.compile(r"\.accessibility(?:Label|Hint|Value|Action|CustomContent|InputLabels)\s*\("
                 r"|\baccessibility(?:Label|Hint|Value)\s*=(?!=)")
KAPI = re.compile(r"(?:AppLocale\.(?:t|plural)|\b[A-Z]\w*Metin\.(?:tf?|cogul)|\bLocalizedStringKey)$")
ORTUK = re.compile(r"(?:\.accessibility(?:Label|Hint|Value|Action|CustomContent|InputLabels)|\bText)$")
ANAHTAR = re.compile(r"^[A-Za-z0-9_]+(?:\.[A-Za-z0-9_\-]+)+$")
# Kodla kurulan anahtarın parçası (`kok + ".title"` · `"a.\\(id).b"`): boşluksuz, noktalı.
PARCA = re.compile(r"^[A-Za-z0-9_\.\-]*\.[A-Za-z0-9_\.\-]*$")
# İki konumsal argümanlı kapı: ikincisi EN yedeğidir (`SKPiyasaMetin.t(_ anahtar, _ varsayilan)`).
YEDEKLI_IMZA = re.compile(r"static func t\(_ \w+: String, _ \w+: String\) -> String")
HARF = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşü]{2}")
BICIM = re.compile(r"%%|%(?:(\d+)\$)?[-+ 0#']*\d*(?:\.\d+)?(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfFeEgGcCsSp]")
CAGRI = re.compile(r"(?:AppLocale\.(?:t|plural)|\b[A-Z]\w*Metin\.(?:tf|cogul))\(\s*\"([A-Za-z0-9_.\-]+)\"")
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def tablolar(dil: str) -> dict[str, str]:
    d: dict[str, str] = {}
    for f in sorted((LOC / f"{dil}.lproj").glob("*.strings")):
        for k, v in STRINGS_SATIR.findall(f.read_text(encoding="utf-8")):
            d.setdefault(k, v)
        for k, v in cogul_metinleri(f).items():
            d.setdefault(k, v)
    return d


def dize_sonu(s: str, i: int) -> tuple[int, str, list[tuple[int, int]]]:
    """`s[i]` açılış tırnağı. (bitiş indeksi, interpolasyonsuz metin,
    interpolasyon aralıkları) döner. `\"\"\"` çok satırlı dize de okunur."""
    uc = '"""' if s.startswith('"""', i) else '"'
    j = i + len(uc)
    metin: list[str] = []
    araliklar: list[tuple[int, int]] = []
    while j < len(s):
        if s.startswith(uc, j):
            return j + len(uc), "".join(metin), araliklar
        c = s[j]
        if c == "\\" and j + 1 < len(s) and s[j + 1] == "(":
            k = j + 2
            derinlik = 1
            while k < len(s) and derinlik:
                if s[k] == '"':
                    k = dize_sonu(s, k)[0]
                    continue
                if s[k] == "(":
                    derinlik += 1
                elif s[k] == ")":
                    derinlik -= 1
                k += 1
            araliklar.append((j + 2, k - 1))
            j = k
            continue
        if c == "\\":
            metin.append(s[j:j + 2])
            j += 2
            continue
        if uc == '"' and c == "\n":
            break
        metin.append(c)
        j += 1
    raise ValueError(f"kapanmayan dize @{i}")


def arguman_sonu(s: str, i: int) -> int:
    """`s[i-1]` == '('; eşleşen ')' indeksini döner (dizeleri atlar)."""
    d = 1
    j = i
    while j < len(s):
        c = s[j]
        if c == '"':
            j = dize_sonu(s, j)[0]
            continue
        if c == "(":
            d += 1
        elif c == ")":
            d -= 1
            if d == 0:
                return j
        j += 1
    raise ValueError(f"kapanmayan parantez @{i}")


def baglam(kod: str) -> tuple[str, str, bool]:
    """Literalden önceki kod (aynı bölge). (en içteki açık çağrının adı,
    o argümanın etiketi, argüman ilk mi) döner."""
    d = 0
    virgul = -1
    for j in range(len(kod) - 1, -1, -1):
        c = kod[j]
        if c in ")]}":
            d += 1
        elif c in "([{":
            if d == 0:
                if c != "(":
                    return c, "", virgul < 0
                ad = re.search(r"([\w\.]+)\s*$", kod[:j])
                arg = kod[virgul + 1:] if virgul >= 0 else kod[j + 1:]
                e = re.match(r"\s*(\w+)\s*:(?!:)", arg)
                return (ad.group(1) if ad else ""), (e.group(1) if e else ""), virgul < 0
            d -= 1
        elif c == "," and d == 0 and virgul < 0:
            virgul = j
    return "", "", True


def literaller(s: str, bas: int, son: int, ust: str = ""):
    """[bas, son) kod bölgesindeki literaller: (indeks, metin, önceki kod, sonraki kod, interpolasyon var mı)."""
    j = bas
    while j < son:
        c = s[j]
        if c == '"':
            bit, metin, ara = dize_sonu(s, j)
            yield j, metin, ust + s[bas:j], s[bit:bit + 40], bool(ara)
            for a, b in ara:
                yield from literaller(s, a, b, "")
            j = bit
            continue
        if c == "/" and s.startswith("//", j):
            j = s.find("\n", j)
            if j < 0:
                return
            continue
        j += 1


def yedekli_kapilar() -> set[str]:
    """`static func t(_:_:)` (iki String) taşıyan `<Ad>Metin` adları — ölçülür, yazılmaz."""
    adlar: set[str] = set()
    for p in UYG.rglob("*.swift"):
        s = p.read_text(encoding="utf-8")
        for m in YEDEKLI_IMZA.finditer(s):
            e = list(re.finditer(r"\benum\s+(\w+Metin)\b", s[:m.start()]))
            if e:
                adlar.add(e[-1].group(1) + ".t")
    return adlar


YEDEKLI: set[str] = set()


def degerlendir(dosya: str, metin: str, onceki: str, sonra: str, ara: bool, en: dict, tr: dict) -> tuple[str, str]:
    """('anahtar'|'yedek'|'istisna'|'bos'|'ihlal'|'eksik', açıklama)."""
    duz = re.sub(r"\\.", "", metin)
    if not HARF.search(duz):
        return "bos", ""
    kirp = onceki.rstrip()
    if re.search(r"\bverbatim\s*:\s*$", kirp):
        return ("istisna", "") if (dosya, metin) in ISTISNA else ("ihlal", "Text(verbatim:)")
    ad, etiket, ilk = baglam(onceki)
    if ad.endswith("AppLocale.t") and etiket == "value":
        return "yedek", ""
    if ad in YEDEKLI and not ilk and not etiket:
        return "yedek", ""
    if (KAPI.search(ad) or ORTUK.search(ad)) and ilk and not etiket:
        parca = ara or re.search(r"\+\s*$", kirp) or re.match(r"\s*\+", sonra)
        if PARCA.match(metin) and parca:
            return "parca", ""
        if ANAHTAR.match(metin):
            if metin in en and metin in tr:
                return "anahtar", ""
            return "eksik", f"anahtar EN/TR tabloda yok: {metin}"
        if (dosya, metin) in ISTISNA:
            return "istisna", ""
        return "ihlal", f"örtük LocalizedStringKey, tabloda yok → olduğu gibi okunur ({ad or 'modifier'})"
    if (dosya, metin) in ISTISNA:
        return "istisna", ""
    return "ihlal", f"dil kapısı dışında ({ad or '?'}{':' + etiket if etiket else ''})"


def gereken_arguman(v: str) -> int:
    mx = sira = 0
    for m in BICIM.finditer(v):
        if m.group(0) == "%%":
            continue
        if m.group(1):
            mx = max(mx, int(m.group(1)))
        else:
            sira += 1
            mx = max(mx, sira)
    return mx


def arguman_sayisi(a: str) -> int:
    """Çağrı argümanlarının üst düzey sayısı (anahtar dahil), `value:` yedeği hariç."""
    d, n, j = 0, 1, 0
    while j < len(a):
        c = a[j]
        if c == '"':
            j = dize_sonu(a, j)[0]
            continue
        if c in "([{":
            d += 1
        elif c in ")]}":
            d -= 1
        elif c == "," and d == 0:
            n += 1
        j += 1
    if re.search(r",\s*value\s*:", a):
        n -= 1
    return n


def main() -> int:
    if not UYG.is_dir() or not (LOC / "en.lproj").is_dir():
        print("⚠ ÖLÇÜLEMEDİ: uygulama kökü ya da Localization yok")
        return 2
    en, tr = tablolar("en"), tablolar("tr")
    YEDEKLI.update(yedekli_kapilar())
    if len(en) < 1000 or len(tr) < 1000:
        print(f"⚠ ÖLÇÜLEMEDİ: tablolar okunamadı (EN {len(en)} · TR {len(tr)})")
        return 2

    ihlal: list[str] = []
    n_mod = n_lit = n_anahtar = 0
    gorulen_istisna: set[tuple[str, str]] = set()
    for p in sorted(UYG.rglob("*.swift")):
        s = p.read_text(encoding="utf-8")
        dosya = str(p.relative_to(UYG))
        for m in MOD.finditer(s):
            satir = s.count("\n", 0, m.start()) + 1
            if s[m.start():m.end()].endswith("("):
                bas = m.end()
                try:
                    son = arguman_sonu(s, bas)
                except ValueError as e:
                    ihlal.append(f"A5 {dosya}:{satir} ayrıştırılamadı ({e})")
                    continue
                on = s[m.start():bas - 1].strip()
            else:
                bas = m.end()
                son = s.find("\n", bas)
                on = ".accessibilityLabel"
            n_mod += 1
            for _i, metin, onceki, sonra, ara in literaller(s, bas, son, on + "("):
                n_lit += 1
                tur, neden = degerlendir(dosya, metin, onceki, sonra, ara, en, tr)
                if tur == "anahtar":
                    n_anahtar += 1
                elif tur == "istisna":
                    gorulen_istisna.add((dosya, metin))
                elif tur == "ihlal":
                    ihlal.append(f"A1 {dosya}:{satir} sabit dize \"{metin}\" — {neden}")
                elif tur == "eksik":
                    ihlal.append(f"A2 {dosya}:{satir} {neden}")

    # A6 — argümanlı kapı eksik argüman veremez (argümansız `t("k")` + dış
    # `String(format:)` deseni burada sayılmaz; S2/S7 onun yasasıdır).
    n_cagri = 0
    for p in sorted(UYG.rglob("*.swift")):
        s = p.read_text(encoding="utf-8")
        for m in CAGRI.finditer(s):
            k = m.group(1)
            if k not in en:
                continue
            bas = s.index("(", m.start()) + 1
            try:
                a = s[bas:arguman_sonu(s, bas)]
            except ValueError:
                continue
            verilen = arguman_sayisi(a) - 1
            if verilen == 0:
                continue
            n_cagri += 1
            if verilen < gereken_arguman(en[k]):
                ihlal.append(f"A6 {p.relative_to(UYG)}:{s.count(chr(10), 0, m.start()) + 1} `{k}` "
                             f"{gereken_arguman(en[k])} yer tutucu, {verilen} argüman")
    if n_cagri < 250:
        ihlal.append(f"A5 VAKUM: argümanlı kapı çağrısı {n_cagri} (≥250)")

    # A3 — onaysız TR defteri
    if not ONAYSIZ.is_file():
        ihlal.append(f"A3 defter yok: {ONAYSIZ.name}")
        onaysiz: list[str] = []
    else:
        onaysiz = [x.split("#", 1)[0].strip() for x in ONAYSIZ.read_text(encoding="utf-8").splitlines()]
        onaysiz = [x for x in onaysiz if x]
    for k in sorted({x for x in onaysiz if onaysiz.count(x) > 1}):
        ihlal.append(f"A3 defterde yinelenen satır: {k}")
    for k in onaysiz:
        if k not in en or k not in tr:
            ihlal.append(f"A3 defter satırı EN/TR'de yok: {k}")
        elif en[k] == tr[k]:
            ihlal.append(f"A3 defter satırı TR'si EN kopyası: {k}")
    # Blok 212: A1 ONAY (DENETIM-TR-ONAY-4 §C) → defterden çıktı; değer sabit (değişirse yeniden onaysız).
    for k, v in ONAYLI.items():
        if k in onaysiz:
            ihlal.append(f"A3 onaylı satır defterde kalmış: {k}")
        if tr.get(k) != v:
            ihlal.append(f"A3 onaylı TR değeri değişti: {k} «{tr.get(k)}» ≠ «{v}» (yeni metin onaysız deftere — KARAR 81)")

    # A7 — anlam eki + kesmeli ekli kesir
    for k in sorted(tr):
        if not k.startswith("a11y."):
            continue
        if re.search(r"\bhedef", tr[k], re.I) and not re.search(r"target|goal", en.get(k, "") + " " + k, re.I):
            ihlal.append(f"A7 `{k}` TR «{tr[k]}» EN'de olmayan 'hedef' taşıyor (EN «{en.get(k)}»)")
    for k in sorted(tr):
        if re.search(r"\w'(?:n?[iıuü]n) %(?:\d+\$)?d'", tr[k]):
            ihlal.append(f"A7 `{k}` TR «{tr[k]}» kesmeli sözcükle ekli kesir — motor belirtme eki basar")

    # A4 — bayat istisna
    for (dosya, metin), gerekce in ISTISNA.items():
        if (dosya, metin) not in gorulen_istisna:
            ihlal.append(f"A4 istisna bayat: {dosya} \"{metin}\" ({gerekce})")

    # A5 — vakum
    if n_mod < 190 or n_lit < 60 or n_anahtar < 45:
        ihlal.append(f"A5 VAKUM: modifier {n_mod} (≥190) · literal {n_lit} (≥60) · anahtar {n_anahtar} (≥45)")

    if ihlal:
        print(f"🔴 a11y sabit dize — {len(ihlal)} ihlal ({n_mod} modifier · {n_lit} literal · {n_anahtar} anahtar)")
        for x in ihlal:
            print("  " + x)
        return 1
    print(f"✅ a11y sabit dize — {n_mod} modifier · {n_lit} literal · {n_anahtar} anahtar · "
          f"sabit dize 0 · istisna {len(gorulen_istisna)} · onaysız TR {len(onaysiz)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
