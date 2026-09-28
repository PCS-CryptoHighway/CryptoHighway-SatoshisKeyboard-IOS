#!/usr/bin/env python3
"""AÇIK TEMA ZEMİNİ — MANDAL. Temaya KÖR zemin kökü, temaya BAĞLI rol okuyan
dosyada dosya başına TABANI AŞAMAZ; yalnız düşer.

═══ NİYE VAR (M1-E · E-0, mimari notu §7.1, harita §1–§2) ═════════════════
Simple/Focus'ta SK ekranı "beyaz üst şerit + koyu lacivert gövde" çiziliyor:
gövde kör zemin (`DoctrineAtmosphere`, `FocusChamberEnvironment`,
`StarfieldBackdrop`, `ThresholdBackdrop`, `colorTabBar`, `deepNavy`), üstündeki
`rdl*` yazı açık temada siyaha döner → 1,02–1,07:1. Bu nöbet o buluşmayı
statik sayar: bir dosya hem kör zemin kökü hem `rdl*` rolü taşıyorsa kök
satırları "çarpışma"dır. Taban `tools/numbers/kokler.tsv` (üretici
`kokler_uret.py`); E-1 kaldıraçları (K1–K4, `derinlik`) indirdikçe düşer.

Z1 · Hiçbir dosyada çarpışma > taban.
Z2 · Tabloda olmayan dosya çarpışma taşımaz.
Z3 · Tablo yoksa KIRMIZI.
Z4 · Kaynak ağacı boşsa/kaymışsa KIRMIZI (vakum; kilit tabloyu sıfıra yazamaz).
Düşüş varsa ve iki mandalda da artış yoksa taban kilitlenir.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kokler_uret as k  # noqa: E402

OLCU = "carpisma"


def main() -> int:
    m = k.mandal()
    if m["yok"]:
        print(f"🔴 Z3 · AÇIK TEMA ZEMİN TABANI YOK — {k.TABLO.name} bulunamadı; üret: python3 tools/numbers/kokler_uret.py")
        return 1
    if m["vakum"]:
        print(f"🔴 Z4 · VAKUM — {m['vakum']}")
        return 1
    artis = m["artis"][OLCU]
    if artis:
        for yol, a, b in artis[:12]:
            print(f"  🔴 {yol}: {a} → {b}")
        print(f"🔴 AÇIK TEMA ZEMİN MANDALI KIRILDI — {len(artis)} dosyada temaya kör zemin, bağlı `rdl*` "
              f"yazıyla buluştu (tabanı aştı). Zemin → `rdlZemin` / `derinlik`.")
        return 1
    degerler = [k.carpisma(s, y) for y, s in m["guncel"].items()]
    dus = m["dusus"][OLCU]
    kilit = k.kilitle_gerekirse(m)
    ek = f" · {len(dus)} dosyada düştü{', taban kilitlendi' if kilit else ''}" if dus else ""
    print(f"✅ AÇIK TEMA ZEMİN MANDALI TUTUYOR — {sum(degerler)} kök satırı / "
          f"{sum(1 for d in degerler if d)} dosya ≤ taban{ek}")
    return 0


sys.exit(main())
