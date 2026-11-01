#!/usr/bin/env python3
"""
HAM SAYI + İSİM — Swift kodunda katalogsuz «\\(n) sözcük» / «sözcük of \\(n)» (2026-11-01, DÜZELT-dar d1 · orkestra 938ef051)

🔴 KUSUR NEYDİ: c64566a9 FounderPeak «\\(c) CHAINS»i yerelleştirip «aynı türden başka yer yok» dedi; iniş denetimi
`DoctrineInvestitureHost.swift` yolculuk satırında «\\(streak) days of watch» · «a chain of \\(peak)» buldu — SK kök
rayında çizilen, `streak == 1` → «1 days», TR'de İngilizce. Bu kova `Text("…")` literali DEĞİL (String'e append) →
`strings_doctor` C8 görmez; `en_cogul` yalnız `.strings`i tarar. Kovanın nöbeti yoktu.

Yasa:
  S1 TARAMA — `CryptoHighway/**/*.swift` (Localization hariç, yorumlar `kaynak.yorumsuz` ile sökülü) içinde bir
             enterpolasyonun hemen ardından gelen İngilizce/Türkçe sözcük (`\\(x) WORD`) ya da önündeki «WORD of \\(x)»
             ya TABANDA (`sayi_isim_ham_taban.txt`, sınıf + gerekçe) ya da günlük satırındadır (print / log / gunluk …).
             Tabanda olmayan isabet 🔴 — katalog anahtarı + (sayı 1 olabiliyorsa) stringsdict ister.
  S2 BAYAT  — tabanda olup ağaçta isabeti kalmayan satır 🔴 (eriyen borç satırı silinir).
  S3 SINIF  — taban sınıfı izinli kümededir; gerekçe boş değildir.

Taban satırı: `dosya.swift|isabet|sınıf|gerekçe` (dosya = taban adı; isabet = eşleşen metin, satır no YOK → kaymaya dayanıklı).
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

TABAN = KOK / "tools/i18n/sayi_isim_ham_taban.txt"
SINIFLAR = {"birim", "kod", "onizleme", "sunucu", "classic-borc", "sensei", "tr-dalli", "debug"}
DESEN = re.compile(r"\\\([^()]*(?:\([^()]*\)[^()]*)*\)\s+([A-Za-zÇĞİÖŞÜçğıöşü]{2,})|\b([A-Za-z]{2,} of) \\\(")
GUNLUK = re.compile(r"\b(print|NSLog|os_log|debugPrint|gunluk|SKUyanisGunluk\.yaz|\w*[lL]og\.(info|notice|debug|error|warning|fault))\s*[(.]"
                    r"|message:\s*\"|\bnotlar\.append\(|\blog\(")


def isabetler() -> Counter:
    say: Counter = Counter()
    for p in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        if "Localization" in p.parts:
            continue
        satirlar = yorumsuz(p.read_text(encoding="utf-8", errors="ignore")).split("\n")
        for i, l in enumerate(satirlar):
            if '"' not in l:
                continue
            onceki = satirlar[i - 1] if i else ""
            if GUNLUK.search(l) or (GUNLUK.search(onceki) and l.lstrip().startswith(("+", '"'))):
                continue
            for m in DESEN.finditer(l):
                say[(p.name, m.group(0))] += 1
    return say


def main() -> int:
    kotu = 0
    taban: dict = {}
    for n, l in enumerate(TABAN.read_text(encoding="utf-8").splitlines(), 1):
        if not l.strip() or l.startswith("#"):
            continue
        parca = l.split("|")
        if len(parca) != 4 or parca[2] not in SINIFLAR or not parca[3].strip():
            print(f"🔴 S3 taban satırı {n} biçimsiz ya da sınıf/gerekçe eksik: {l}")
            kotu += 1
            continue
        taban[(parca[0], parca[1])] = parca[2]
    bulunan = isabetler()
    for (dosya, isabet), adet in sorted(bulunan.items()):
        if (dosya, isabet) not in taban:
            print(f"🔴 S1 {dosya}: «{isabet}» ×{adet} — katalogsuz sayı + sözcük (anahtar + stringsdict, ya da tabana sınıf + gerekçe)")
            kotu += 1
    for (dosya, isabet), sinif in sorted(taban.items()):
        if (dosya, isabet) not in bulunan:
            print(f"🔴 S2 BAYAT taban satırı: {dosya}|{isabet} ({sinif}) — ağaçta yok, satırı sil")
            kotu += 1
    if not bulunan:
        print("🔴 VAKUM: hiç isabet yok — tarayıcı kör (taban satırları da bayat sayılır)")
        kotu += 1
    if kotu:
        print(f"🔴 SAYI+İSİM HAM: {kotu} kusur")
        return 1
    print(f"✅ SAYI+İSİM HAM: {sum(bulunan.values())} isabet · {len(taban)} taban satırı · yeni ham kalıp yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
