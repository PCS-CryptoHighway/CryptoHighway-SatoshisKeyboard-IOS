#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — TİPOGRAFİ ALFABESİ (G7 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader (2026-09-13): *"baştan sonra kopuk bir deneyim veriyor."*

Renk ve kap ekseninden sonra üçüncü eksen: YAZI. Ölçüm (2026-09-14):

    2482 punto kullanımı · **41 AYRI DEĞER**
    yarım puntolar dahil: 6,5 · 7,5 · 8,5 · 9,5 · 10,5 · 11,5
    9 ağırlık · 20 tracking değeri · ölçeklenmemiş 101

    .inter 1367 (marka) · .system·mono 785 (teknik) ·
    .system düz 389 — bunun 381'i İKON boyutu, yalnız 8'i METİN

⚠ Bir tasarım dilinin punto ÖLÇEĞİ vardır: 41 harf bir ölçek değil bir
  TORTUDUR. Ama hangi 41'in 8'e ineceği GÖRSEL bir karardır ve 2482 sahaya
  kör dokunmak, doğrulanamayan tasarımları bozar. Bu nöbet o kararı VERMEZ —
  alfabenin BÜYÜMESİNİ engeller ve kuyruğu adıyla sayar.

═══ YASALAR ════════════════════════════════════════════════════════════════
  T1  YENİ PUNTO DOĞMAZ. Ayrı punto değeri sayısı `PUNTO_TABAN`ı aşamaz.
  T2  YENİ AĞIRLIK DOĞMAZ. Ayrı `weight:` sayısı `AGIRLIK_TABAN`ı aşamaz.
  T3  ÖLÇEKLENMEMİŞ PUNTO ARTMAZ. `normalize()`sız yazılmış punto sayısı
      `OLCEKSIZ_TABAN`ı aşamaz — sabit punto küçük ekranda oransız kalır.
  T4  MARKA SESİ KORUNUR. Düz `.system` ile yazılan METİN sayısı
      `DUZ_METIN_TABAN`ı aşamaz.
      ⚠ İKON boyutu (`Image(systemName:)` üstündeki `.font(.system(size:))`)
        bu sayıya GİRMEZ: o bir font değil bir ÖLÇÜDÜR. Ölçüldü: 389'un
        381'i ikon. Ayırmasaydım sayı 48 kat şişerdi.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Hiç punto bulunamazsa ölçüm YAPILMAMIŞTIR → kırmızı.
  V2  `.inter` reçetesi kaynakta yoksa "marka sesi" ölçüsü dayanaksızdır.
  V3  ÇIPA: `fikstur/TipografiFiksturu.swift.ornek` kanonda olmayan bir
      punto + düz-system METİN taşır. Görülmezse tarama kördür.

═══ 🔴 AYIRICI REGEX'İN KENDİSİ ÖLÇÜLDÜ (hüküm 21.173) ════════════════════
`.system(...)` çağrısını mono/düz diye ayırırken tembel bir `(.*?)` İLK
`)`de durur ve `design: .monospaced` HİÇ GÖRÜNMEZ — çünkü `size:`
argümanının içinde `normalize(12)` diye bir iç parantez vardır. İlk
ölçümümde mono 785 yerine **39** çıktı, yani sonuç TERSİNE döndü.
⇒ Bu dosyada argüman gövdesi PARANTEZ DENGESİ SAYILARAK alınır.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · `tracking` ve `lineSpacing` SAYILMAZ (20 ayrı tracking değeri ölçüldü,
    mandala bağlanmadı — ayrı bir tur ister).
  · Bir puntonun DOĞRU olduğunu söylemez; alfabenin kaç harfi olduğunu sayar.
  · Büyük-harf/cümle düzeni (case) ölçülmez.
"""

from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
FONT_DOSYASI = KAYNAK / "Extensions&Enums/Font.swift"
CIPA = Path(__file__).resolve().parent / "fikstur/TipografiFiksturu.swift.ornek"

PUNTO_TABAN = 20        # ÖLÇÜLDÜ 2026-09-14, ÖLÇEK UYGULANDIKTAN SONRA
                        # (41 idi; 308 punto ölçeğe çekildi — 15→14 ×92,
                        #  18→16 ×52, 22→20 ×45, yarım puntolar tamamen)
AGIRLIK_TABAN = 9       # ÖLÇÜLDÜ
OLCEKSIZ_TABAN = 99     # ÖLÇÜLDÜ 2026-09-14, G7 düzeltmesinden SONRA
                        # (101 idi; SignInWithButton + TrueMindCard normalize'a çevrildi)
DUZ_METIN_TABAN = 5     # ÖLÇÜLDÜ: 8 idi, 3'ü düzeltildi → 5 meşru kaldı

PUNTO_DESEN = [
    (re.compile(r"\.inter\(\s*normalize\((\d+(?:\.\d+)?)\)"), True),
    (re.compile(r"\.inter\(\s*(\d+(?:\.\d+)?)\s*[,)]"), False),
    (re.compile(r"\.system\(size:\s*normalize\((\d+(?:\.\d+)?)\)"), True),
    (re.compile(r"\.system\(size:\s*(\d+(?:\.\d+)?)\s*[,)]"), False),
]
AGIRLIK_DESEN = re.compile(r"weight:\s*\.(\w+)")


def suz(t: str) -> str:
    """ÖNCE satır yorumu, SONRA blok — sıra ters olursa bir `//` içindeki
    `/*` sahte blok açar ve dosyayı yutar (2026-09-13 dersi)."""
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def arguman(t: str, bas: int) -> str:
    """`(`den sonraki gövdeyi PARANTEZ DENGESİ sayarak al (hüküm 21.173)."""
    d, j = 1, bas
    while j < len(t) and d > 0 and j - bas < 400:
        if t[j] == "(":
            d += 1
        elif t[j] == ")":
            d -= 1
        j += 1
    return t[bas:j]


def olc(kokler: list[Path]):
    punto: Counter = Counter()
    agirlik: Counter = Counter()
    olceksiz = 0
    duz_metin: list[str] = []
    for kk in kokler:
        dosyalar = sorted(kk.rglob("*.swift")) if kk.is_dir() else [kk]
        for p in dosyalar:
            try:
                t = suz(p.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            for desen, olcekli in PUNTO_DESEN:
                for g in desen.findall(t):
                    punto[float(g)] += 1
                    if not olcekli:
                        olceksiz += 1
            for g in AGIRLIK_DESEN.findall(t):
                agirlik[g] += 1
            for m in re.finditer(r"\.system\(", t):
                g = arguman(t, m.end())
                if "monospaced" in g or "rounded" in g:
                    continue
                onceki = t[max(0, m.start() - 300):m.start()]
                # İKON mu METİN mi: en yakın komşu hangisi?
                if onceki.rfind("Image(systemName:") > max(onceki.rfind("Text("),
                                                           onceki.rfind("TextField(")):
                    continue
                satir = t[:m.start()].count("\n") + 1
                duz_metin.append(f"{p.relative_to(KOK)}:{satir}")
    return punto, agirlik, olceksiz, duz_metin


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V2 ───────────────────────────────────────────────────────────────
    if not FONT_DOSYASI.exists() or "static func inter(" not in FONT_DOSYASI.read_text(encoding="utf-8"):
        print("🔴 VAKUM V2 — `.inter` reçetesi bulunamadı; 'marka sesi' ölçüsü dayanaksız.")
        return 1

    punto, agirlik, olceksiz, duz = olc([KAYNAK])

    # ── V1 ───────────────────────────────────────────────────────────────
    if not punto:
        print("🔴 VAKUM V1 — hiç punto bulunamadı; ÖLÇÜM YAPILMADI.")
        return 1

    # ── V3 ───────────────────────────────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa yok: {CIPA}")
        return 1
    c_punto, _, _, c_duz = olc([CIPA])
    if not c_punto or not c_duz:
        print(f"🔴 VAKUM V3 — ÇIPA GÖRÜLMEDİ (punto {len(c_punto)} · düz metin {len(c_duz)}). Tarama kör.")
        return 1

    kuyruk = {v: n for v, n in punto.items() if n < 5}
    print(f"ⓘ TİPOGRAFİ ALFABESİ: {sum(punto.values())} punto · "
          f"**{len(punto)} AYRI DEĞER** (taban {PUNTO_TABAN})")
    print(f"   ağırlık {len(agirlik)} ayrı (taban {AGIRLIK_TABAN}) · "
          f"ölçeklenmemiş {olceksiz} (taban {OLCEKSIZ_TABAN})")
    print(f"   düz `.system` METİN: {len(duz)} (taban {DUZ_METIN_TABAN}) — "
          f"İKON boyutu bu sayıya GİRMEZ")
    print(f"   çıpa görüldü: punto {sorted(c_punto)} · düz metin {len(c_duz)} ✓")
    print("   ⚠ Bu nöbet bir puntonun DOĞRU olduğunu söylemez; alfabenin kaç")
    print("     harfi olduğunu sayar. `tracking` (20 ayrı değer) ve büyük-harf")
    print("     düzeni ÖLÇÜLMEZ — ayrı tur ister.")
    if kuyruk:
        print(f"   ── kuyruk ({len(kuyruk)} punto, her biri <5 kullanım) ──")
        print("      " + " · ".join(f"{v:g}({n})" for v, n in sorted(kuyruk.items())))
    if rapor:
        print("\n   ── punto dağılımı ──")
        for v, n in punto.most_common():
            print(f"   {v:6.1f} → {n:4d}")
        print("\n   ── ağırlıklar ──")
        for v, n in agirlik.most_common():
            print(f"   {v:<14} → {n:4d}")
        if duz:
            print("\n   ── düz `.system` METİN (meşru olanlar dahil) ──")
            for d in duz:
                print(f"   · {d}")

    kirmizi = False
    for ad, deger, taban in (("T1 punto", len(punto), PUNTO_TABAN),
                             ("T2 ağırlık", len(agirlik), AGIRLIK_TABAN),
                             ("T3 ölçeklenmemiş", olceksiz, OLCEKSIZ_TABAN),
                             ("T4 düz metin", len(duz), DUZ_METIN_TABAN)):
        if deger > taban:
            print(f"🔴 {ad} MANDAL KIRILDI: {deger} > {taban}")
            kirmizi = True
        elif deger < taban:
            print(f"🟢 {ad} MANDAL SIKILABİLİR: {deger} < {taban}")
    return 1 if kirmizi else 0


sys.exit(main())
