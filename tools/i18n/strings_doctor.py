#!/usr/bin/env python3
"""
strings_doctor — CryptoHighway dil hattı denetçisi (plan Y-03).

Sıfır bağımlılık. Depo kökünden çalıştır:

    python3 tools/i18n/strings_doctor.py            # rapor
    python3 tools/i18n/strings_doctor.py --strict   # bloklayıcı sınıf varsa exit 1

NEDEN VAR
─────────
Dil hattının kırıkları GÖZLE bulunuyordu ve her tur yeniden bulunuyordu.
2026-08-12 SE karne turunda görülen kırık bunun canlı örneğiydi: anahtar iki
tabloda da vardı, Türkçesi doğruydu, ekranda İngilizce basılıyordu — çünkü
çağrı `NSLocalizedString` idi ve o CİHAZIN dilini okur, uygulamanınkini değil.
Böyle bir hatayı bir insanın her turda yeniden yakalaması beklenemez.

SINIFLAR
────────
  C1  MÜKERRER      bir tabloda aynı anahtar iki kez            [BLOKLAYICI]
  C2  ÇELİŞEN       aynı anahtar, aynı tabloda FARKLI değerle   [BLOKLAYICI]
  C3  ÖLÜ           tabloda var, kodda hiç çağrılmıyor
  C4  CÜMLE-ANAHTAR anahtarın kendisi bir cümle (nokta.yok)     [F3.2]
  C5  KÜME FARKI    bir tabloda olup diğerinde olmayan anahtar
  C6  KARIŞIK DİL   tek dizede TR diakritiği + İngilizce kelime [BLOKLAYICI]
  C7  YASAK ÇAĞRI   `NSLocalizedString` (F3.3 tuzağı)           [BLOKLAYICI]

C3 ve C5 bilgilendiricidir: tarihsel borç büyüktür, tek turda kapanmaz —
ama SAYISI HER BUILD'DE AZALMALIDIR. C4 de öyle: mevcut cümle-anahtarlar
tarihsel; yenisi eklenmemelidir.
"""

import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "CryptoHighway")
TABLES = {
    "en": os.path.join(SRC, "Localization", "en.lproj", "Localizable.strings"),
    "tr": os.path.join(SRC, "Localization", "tr.lproj", "Localizable.strings"),
}

LINE = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
TR_DIACRITICS = set("çğışöüÇĞİŞÖÜ")
# KARIŞIK DİL NASIL ANLAŞILIR (ilk sezgi YANLIŞTI, 2026-08-12)
# ────────────────────────────────────────────────────────────
# İlk deneme "diakritikli dizede sözlükte olmayan uzun kelime" arıyordu ve
# TÜRKÇE kelimeleri İngilizce sandı: "karakter", "harf", "kontrol" hepsi
# `[a-z]{3,}` kalıbına uyuyor. 171 yanlış alarm üretti.
#
# Gürültülü bir BLOKLAYICI kapı, kapı olmamaktan kötüdür: ilk turda
# görmezden gelinmeye başlanır ve gerçek bulgu da onunla birlikte gömülür.
#
# Doğru ayraç İngilizce İŞLEV KELİMELERİDİR: Türkçeyle çakışmazlar ve bir
# cümlede varlarsa o cümlede İngilizce vardır. Tespit için tek bir işlev
# kelimesi yeter; ama tek kelime tesadüf olabilir (marka adı, alıntı) →
# eşik İKİ.
EN_STOPWORDS = {
    "the", "and", "your", "you", "with", "for", "this", "that", "from",
    "will", "have", "has", "are", "was", "not", "can", "but", "all", "any",
    "when", "what", "here", "there", "they", "their", "them", "our", "its",
    "into", "than", "then", "once", "only", "each", "every", "before",
    "after", "again", "still", "does", "did", "been", "being", "would",
    "could", "should", "must", "may", "might", "shall", "please",
}
EN_WORD = re.compile(r"\b[a-z]{2,}\b")
# GERÇEK nokta-anahtar şekli. `"0.0009%."` de nokta içerir ama anahtar
# değil, bir CÜMLE-anahtardır (C4'ün işi). C3/C4 ayrımı bu kalıpla yapılır;
# yoksa "ölü anahtar" sayısı yanlış çıkar — ve rapordaki yanlış sayı,
# düzeltmeye çalıştığı hatanın aynı sınıfıdır.
DOT_KEY = re.compile(r"^[a-z][a-zA-Z0-9_]*(?:\.[a-zA-Z0-9_]+)+$")


def parse(path):
    """→ {key: [(satır_no, değer), …]} — mükerrerler korunur."""
    out = defaultdict(list)
    if not os.path.exists(path):
        return out
    with open(path, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            m = LINE.match(line)
            if m:
                out[m.group(1)].append((i, m.group(2)))
    return out


def swift_sources():
    for dirpath, dirnames, filenames in os.walk(SRC):
        dirnames[:] = [d for d in dirnames if d not in {".build", "Pods", "DerivedData"}]
        for fn in filenames:
            if fn.endswith(".swift"):
                yield os.path.join(dirpath, fn)


def main():
    strict = "--strict" in sys.argv
    tables = {lang: parse(p) for lang, p in TABLES.items()}
    findings = defaultdict(list)

    # ── C1 / C2 ────────────────────────────────────────────────────────
    for lang, tbl in tables.items():
        for key, entries in tbl.items():
            if len(entries) > 1:
                values = {v for _, v in entries}
                cls = "C2" if len(values) > 1 else "C1"
                lines = ", ".join(str(n) for n, _ in entries)
                findings[cls].append(f"{lang}: \"{key}\" — satır {lines}")

    # ── C5 küme farkı ──────────────────────────────────────────────────
    en_keys, tr_keys = set(tables["en"]), set(tables["tr"])
    for key in sorted(en_keys - tr_keys):
        findings["C5"].append(f'TR EKSİK: "{key}"')
    for key in sorted(tr_keys - en_keys):
        findings["C5"].append(f'EN EKSİK: "{key}"')

    # ── C4 cümle-anahtar ───────────────────────────────────────────────
    for key in sorted(en_keys | tr_keys):
        if not DOT_KEY.match(key):
            findings["C4"].append(f'"{key}"')

    # ── C6 karışık dil (yalnız TR tablosu) ─────────────────────────────
    for key, entries in tables["tr"].items():
        for lineno, value in entries:
            if not any(ch in TR_DIACRITICS for ch in value):
                continue
            hits = sorted({w for w in EN_WORD.findall(value.lower()) if w in EN_STOPWORDS})
            if len(hits) >= 2:
                findings["C6"].append(f'tr:{lineno} "{key[:48]}" → {hits[:6]}')

    # ── C3 ölü anahtar + C7 yasak çağrı ───────────────────────────────
    used = set()
    for path in swift_sources():
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            for i, line in enumerate(f, 1):
                if "NSLocalizedString(" in line and "AppLocale.swift" not in rel:
                    findings["C7"].append(f"{rel}:{i}")
                for m in re.finditer(r'"([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+)"', line):
                    used.add(m.group(1))
    for key in sorted(en_keys | tr_keys):
        if DOT_KEY.match(key) and key not in used:
            findings["C3"].append(f'"{key}"')

    BLOCKING = {"C1", "C2", "C6", "C7"}
    LABEL = {
        "C1": "MÜKERRER", "C2": "ÇELİŞEN", "C3": "ÖLÜ",
        "C4": "CÜMLE-ANAHTAR", "C5": "KÜME FARKI", "C6": "KARIŞIK DİL",
        "C7": "YASAK ÇAĞRI (NSLocalizedString)",
    }

    failed = False
    print(f"strings_doctor — EN {len(en_keys)} anahtar · TR {len(tr_keys)} anahtar\n")
    for cls in ("C1", "C2", "C7", "C6", "C4", "C5", "C3"):
        items = findings[cls]
        mark = "🔴" if (cls in BLOCKING and items) else ("·" if not items else "⚠")
        blocking = " [BLOKLAYICI]" if cls in BLOCKING else ""
        print(f"{mark} {cls} {LABEL[cls]}{blocking}: {len(items)}")
        for it in items[:15]:
            print(f"      {it}")
        if len(items) > 15:
            print(f"      … +{len(items) - 15} daha")
        if cls in BLOCKING and items:
            failed = True

    if strict and failed:
        print("\n🔴 Bloklayıcı sınıf var — build durur.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
