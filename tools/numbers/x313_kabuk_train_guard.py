#!/usr/bin/env python3
"""X313 KABUK + TRAIN NÖBETİ — TF 2017 gezdirme turu 2'nin kusurları (2026-11-15)

Kanıt: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR-TUR2.md` (G kodları, kareler `tur2/`).
Her yasa bir kusurun geri dönmesini yakalar; rol kuralı gereği aynı roldeki BÜTÜN yerleri tarar.

  U · Ücret satırı (G27, kare 88): Train'de ücret TUTARI etikette değil değer sütununda
      (X261 S18 `SKUcretSatiri`). x261 U yasası tek satırlık çağrıyı tarıyordu; iki satıra
      bölünmüş `SKKotasyonSatiri(etiket: …etiket.ucret…\\n … deger: "")` kaçıyordu. Bu yasa
      her `SKKotasyonSatiri(` çağrısını `deger:`e dek okur.
  R · Ray seçili çipi (G1, kareler 13 · 19 · 20c · 40 · 57 · 58 · 60 · 64): dünya kökünde ray
      AYNI görünümdür, çekmeceden seçilen çip `onAppear` koşmadan gelir. Seçili çip her
      değişimde en az kaydırmayla görünür (`onChange(of: etkinCip)` → `scrollTo(_, anchor: nil)`);
      x265 C7'nin `onAppear`ı itilen sayfa için yerinde kalır.
  V · Vakum: dosyalar okunur, sayılar asgarinin altına düşmez (bakamadım ≠ ihlal yok).

`SK_X313_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X313_KOK", str(KOK))) / "CryptoHighway"


def oku(rel: str) -> str:
    p = CH / rel
    return p.read_text(encoding="utf-8") if p.exists() else ""


def main() -> int:
    hata: list[str] = []
    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata.append(f"{harf} {ileti}")

    # ── U · Ücret satırı (G27) ────────────────────────────────────────────
    train = sorted((CH / "SK/Train").rglob("*.swift"))
    yasa("V", len(train) >= 60, f"Train dosyası {len(train)} < 60")
    bos, cagri, ucretli = [], 0, 0
    for p in train:
        t = p.read_text(encoding="utf-8")
        for m in re.finditer(r"SKKotasyonSatiri\(etiket:", t):
            cagri += 1
            i = t.find("deger:", m.end())
            if i < 0 or i - m.end() > 400:
                continue
            etiket, deger = t[m.end():i], t[i + 6:i + 16].lstrip()
            if "etiket.ucret" in etiket or "KB.ucret(" in etiket:
                ucretli += 1
                if deger.startswith('""') or deger.startswith("nil"):
                    bos.append(f"{p.relative_to(CH)}:{t.count(chr(10), 0, m.start()) + 1}")
            if "SKUcretSatiri.etiket(" in etiket:
                ucretli += 1
    yasa("V", cagri >= 150, f"Train'de SKKotasyonSatiri( {cagri} < 150")
    yasa("V", ucretli >= 14, f"ücret satırı {ucretli} < 14 (x261'in 12 yeri + G27 TP/SL planı ×2)")
    yasa("U", not bos, "ücret tutarı etikette, değer sütunu boş: " + ", ".join(bos))
    tpsl = oku("SK/Train/Kalip/SKKalipTpSlTur.swift")
    yasa("V", bool(tpsl), "SKKalipTpSlTur.swift okunamadı")
    yasa("U", "deger: SKUcretSatiri.deger(p.ucretSlP1x)" in tpsl and "deger: SKUcretSatiri.deger(p.ucretTpP1x)" in tpsl,
         "TP/SL kurulum formunun iki çıkış ücreti değer sütununda değil (G27)")

    # ── R · Ray seçili çipi (G1) ──────────────────────────────────────────
    ray = oku("SK/Kabuk/SKRaySatiri.swift")
    yasa("V", "struct SKRaySatiri: View" in ray, "SKRaySatiri okunamadı")
    yasa("R", re.search(r"\.onChange\(of: etkinCip\) \{ _, (\w+) in\s*if let \1 \{ ray\.scrollTo\(\1, anchor: nil\) \}\s*\}", ray) is not None,
         "ray çip değişiminde seçili çipe kaymıyor (çekmeceden seçilen çip kırpık kalır)")
    yasa("R", "ray.scrollTo(etkinCip, anchor: nil)" in ray, "ray ilk görünüşte seçili çipe kaymıyor (x265 C7)")
    yasa("R", ray.count("SKRaySatiri(") <= 1 and len(re.findall(r"SKRaySatiri\(dunya:", "".join(p.read_text(encoding="utf-8") for p in (CH / "SK/Kabuk").glob("*.swift")))) == 1,
         "ray tek yerden kurulmuyor (rol taraması: ikinci ray kaymayı taşımayabilir)")

    if hata:
        print("\n".join(hata))
        print(f"🔴 x313_kabuk_train: {len(hata)} ihlal")
        return 1
    print(f"✅ x313_kabuk_train: U ücret {ucretli} satır ({cagri} çağrı) · R ray çipi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
