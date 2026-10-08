#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SAYI BİÇİMİ MANDALI — K6 · I-K6-1 (2026-10-08, dal sk-k6-cekirdek).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Oyuncu sayısının tek biçimleyicisi `SKSayi` (SK/Cekirdek/SKSayi.swift). K6
envanteri aynı rol için beş hane tablosu, üç eksi glifi ve dilsiz
`en_US_POSIX` biçimleyiciler saydı (K6-TR-BICIM-MIMARI-NOTU §1.2). Çağrı
yerleri I-K6-2…9'da `SKSayi`ye geçer; bu nöbet o sırada YENİ kaçak doğmasını
engeller ve kalanı sayıyla tutar. İzin listesi bugünkü sayıyla başlar ve
YALNIZ AZALIR (`sk_sayi_bicim_izin.json`; toplamı `BASLANGIC`ı aşamaz).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  N3 · TEK BİÇİMLEYİCİ — `SK/**` Swift kodunda (yorumsuz; `SKSayi.swift`
       hariç) `en_US_POSIX` yerelli `NumberFormatter` ya da biçim dizesinde
       `%…f` taşıyan `String(format: "…")` dosya başına izin sayısını aşmaz;
       listede olmayan dosyada 0.
  N4 · ASCII EKSİ     — `SK/**` Swift kodunda (yorumsuz) U+2212 (`−` ya da
       `\\u{2212}`) dosya başına izin sayısını aşmaz (KARAR 52 d).
  N5 · TR DİZE        — `Localization/tr.lproj/*.strings` değerlerinde `%f`
       ailesi (`%%` kaçışı ayıklanır; `AppLocale.t` dizeye locale vermez,
       sayı `SKSayi` çıktısı olarak `%@` ile girer) ve en-US kaldıraç
       `\\d\\.\\d+x` (KARAR 62; TR `1,0x`) dosya başına izin sayısını aşmaz.
  M  · MANDAL         — izin toplamı `BASLANGIC`ı aşmaz (liste büyümez);
       ölçülen < izin ise ⓘ "mandal düşebilir" (yeşil; çağrı yeri dilimleri
       `tools/numbers`a dokunmaz, düşürme I-K6-son'un işidir).

VAKUM: taranan Swift < 150 ya da TR .strings < 20 ise ÖLÇÜLEMEDİ (2).
Çıkış: 0 yeşil · 1 ihlal · 2 ölçülemedi. Mutasyon: `sk_sayi_bicim_mutasyon.py`.
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools/ortak"))
from kaynak import strings_kayitlari  # noqa: E402  (çıpalı tek ayrıştırıcı: yorumlanmış kayıt sayılmaz)

UYG = KOK / "CryptoHighway"
SK = UYG / "SK"
TR = UYG / "Localization/tr.lproj"
IZIN = Path(__file__).with_name("sk_sayi_bicim_izin.json")
TEK = SK / "Cekirdek/SKSayi.swift"
# 2026-10-08 (a86abad7 + I-K6-1) ölçüldü: N3 46 · N4 5 · N5 2. Yalnız aşağı.
BASLANGIC = {"N3": 46, "N4": 4, "N5": 0}   # I-K6-7: N4 SKCoinMetin ASCII eksi · N5 1,0x + forge %@ → düştü
SWIFT_ALT, STRINGS_ALT = 150, 20

FORMAT = re.compile(r'String\(\s*format:\s*"((?:[^"\\]|\\.)*)"')
F_BELIRTEC = re.compile(r"%[-+ 0#]*\d*(?:\.(?:\d+|\\\([^)]*\)))?f")
STR_F = re.compile(r"%(\d+\$)?[-+ 0#]*\d*(\.\d+)?[fFeEgG]")
EN_KALDIRAC = re.compile(r"\d\.\d+x")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"(?<!:)//[^\n]*", "", t)


def olc_swift() -> tuple[Counter, Counter, dict, int]:
    n3: Counter = Counter()
    n4: Counter = Counter()
    yer: dict = {}
    taranan = 0
    for p in sorted(SK.rglob("*.swift")):
        taranan += 1
        g = str(p.relative_to(UYG))
        t = yorumsuz(p.read_text(encoding="utf-8"))
        satirlar = t.splitlines()
        # N3 tek biçimleyicinin kendisini saymaz; N4 onu da sayar (ASCII eksi her yerde).
        for i, s in enumerate(satirlar if p != TEK else []):
            if "NumberFormatter()" in s and any("en_US_POSIX" in x for x in satirlar[i:i + 8]):
                n3[g] += 1
                yer.setdefault(("N3", g), []).append(i + 1)
        for m in FORMAT.finditer(t if p != TEK else ""):
            if F_BELIRTEC.search(m.group(1).replace("%%", "")):
                n3[g] += 1
                yer.setdefault(("N3", g), []).append(t.count("\n", 0, m.start()) + 1)
        for i, s in enumerate(satirlar):
            k = s.count("−") + s.count("\\u{2212}")
            if k:
                n4[g] += k
                yer.setdefault(("N4", g), []).append(i + 1)
    return n3, n4, yer, taranan


def olc_strings() -> tuple[Counter, dict, int]:
    n5: Counter = Counter()
    yer: dict = {}
    dosyalar = sorted(TR.glob("*.strings"))
    for p in dosyalar:
        g = str(p.relative_to(UYG))
        for anahtar, deger in strings_kayitlari(p.read_text(encoding="utf-8", errors="replace")).items():
            v = deger.replace("%%", "")
            if STR_F.search(v) or EN_KALDIRAC.search(v):
                n5[g] += 1
                yer.setdefault(("N5", g), []).append(anahtar)
    return n5, yer, len(dosyalar)


def main() -> int:
    if not SK.is_dir() or not TR.is_dir() or not IZIN.is_file() or not TEK.is_file():
        print("🔴 ÖLÇÜLEMEDİ: SK/, tr.lproj, SKSayi.swift ya da izin dosyası yok")
        return 2
    izin = json.loads(IZIN.read_text(encoding="utf-8"))
    n3, n4, yer, taranan = olc_swift()
    n5, yer5, sdosya = olc_strings()
    yer.update(yer5)
    if taranan < SWIFT_ALT or sdosya < STRINGS_ALT:
        print(f"🔴 ÖLÇÜLEMEDİ (vakum): {taranan} Swift < {SWIFT_ALT} ya da {sdosya} TR .strings < {STRINGS_ALT}")
        return 2
    kirmizi: list[str] = []
    bilgi: list[str] = []
    for yasa, olcum, ad in (("N3", n3, "en_US_POSIX/`%…f` biçimi `SKSayi` dışında"),
                            ("N4", n4, "U+2212 eksi"),
                            ("N5", n5, "TR dizede `%f`/en-US `N.Nx`")):
        izinli = {k: int(v) for k, v in izin.get(yasa, {}).items() if not k.startswith("_")}
        if sum(izinli.values()) > BASLANGIC[yasa]:
            kirmizi.append(f"M MANDAL {yasa}: izin toplamı {sum(izinli.values())} > başlangıç {BASLANGIC[yasa]} — liste büyüyemez")
        for dosya, n in sorted(olcum.items()):
            if n > izinli.get(dosya, 0):
                satir = ",".join(map(str, yer.get((yasa, dosya), [])[:6]))
                kirmizi.append(f"{yasa} {ad}: {dosya}:{satir} — {n} > izin {izinli.get(dosya, 0)} "
                               f"(`SKSayi` kullan)")
        for dosya, n in sorted(izinli.items()):
            if olcum.get(dosya, 0) < n:
                bilgi.append(f"{yasa} {dosya}: {olcum.get(dosya, 0)} < izin {n}")
    if kirmizi:
        print(f"🔴 SAYI BİÇİMİ MANDALI: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print("   ✕", k)
        return 1
    if bilgi:
        print(f"   ⓘ mandal düşebilir ({len(bilgi)}): " + " · ".join(bilgi[:6]))
    print(f"✅ SAYI BİÇİMİ MANDALI: N3 {sum(n3.values())}/{BASLANGIC['N3']} · N4 {sum(n4.values())}/{BASLANGIC['N4']} · "
          f"N5 {sum(n5.values())}/{BASLANGIC['N5']} (yalnız azalır) · {taranan} Swift · {sdosya} TR .strings")
    return 0


if __name__ == "__main__":
    sys.exit(main())
