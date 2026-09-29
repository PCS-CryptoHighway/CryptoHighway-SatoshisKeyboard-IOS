#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""HALF-UP KISALTMA YASAĞI — iOS AYNASI (SAYI POLİTİKASI §7b.5, 2026-09-29).

═══ YASA ════════════════════════════════════════════════════════════════════
*"hiçbir yuvarlama oyuncunun LEHİNE olamaz."* Kanonik kısaltma geçidi
`formatToShortNumber` (`Extensions&Enums/SymbolFormatting.swift`) `floor`
uygular; yerel `String(format: "%.1fM", …)` kopyası HALF-UP'tır
(1_999_999 → "2.0M", kanonik "1.9M") ve yasaktır.

═══ NİYE BU DEPODA DA ══════════════════════════════════════════════════════
Yasanın nöbeti yalnız Server deposundaydı (`tests/faz3/half-up-rounding-
ban.test.ts`, iOS'u çapraz tarar). iOS pre-push'u onu koşmaz; bu yüzden
`SKSanalDolar.kisa` (bf5da720, 2026-09-27) üç HALF-UP satırıyla `sk`ye girdi
ve iki gün sonra Server süitinde kırmızı yandı. Ayna, kusuru doğduğu depoda
durdurur. Desen ve yorum sökme kuralı Server nöbetiyle BİREBİR aynıdır.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  Kod satırlarında (yorumlar sökülür) `%\\.\\d+f\\s*[KMBT]\\b` → 0.
  Y2  `SKSanalDolar.kisa` kanonik geçidi çağırır (`formatToShortNumber(`) ve
      gövdesinde `String(format:` yoktur.
  Y3  VAKUM: ≥ 400 Swift dosyası taranır; desen sentetik ihlali yakalar,
      meşru `%.2f` / `%.1f%%` biçimlerini vurmaz; yorum sökücü açıklama
      satırını ihlal saymaz ama kod satırını yutmaz.

Çıkış: 0 yeşil · 1 ihlal · 2 ölçülemedi (ölçülemedi ≠ temiz).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
SANAL_DOLAR = KAYNAK / "SK/Cekirdek/SKSanalDolar.swift"
HALF_UP = re.compile(r"%\.\d+f\s*[KMBT]\b")
VAKUM_TABANI = 400


def kodu_ayikla(src: str) -> list[str]:
    """Server nöbetinin `koduAyikla`sıyla aynı kural: blok yorumlar söker,
    `//` ancak öncesinde çift sayıda `"` varsa yorumdur."""
    bloksuz = re.sub(r"/\*[\s\S]*?\*/", "", src)
    out = []
    for satir in bloksuz.split("\n"):
        i = satir.find("//")
        if i >= 0 and satir[:i].count('"') % 2 == 0:
            satir = satir[:i]
        out.append(satir)
    return out


def oz_sinav() -> list[str]:
    hatalar = []
    for yakala in ('return String(format: "%.1fM", v / 1_000_000)',
                   'govde = String(format: "%.0fK", a / 1_000)',
                   'String(format: "$%.1fB", x)'):
        if not HALF_UP.search(yakala):
            hatalar.append(f"desen kör: {yakala}")
    for mesru in ('String(format: "%.2f", price)', 'String(format: "%.1f%%", rate)'):
        if HALF_UP.search(mesru):
            hatalar.append(f"desen meşru biçimi vuruyor: {mesru}")
    ornek = ('        // Yerel `String(format: "%.1fK")` HALF-UP yuvarlar.\n'
             '    /* eski hâl: String(format: "%.1fM", v) */')
    if any(HALF_UP.search(s) for s in kodu_ayikla(ornek)):
        hatalar.append("yorum sökücü açıklama satırını ihlal sayıyor")
    if not any(HALF_UP.search(s) for s in kodu_ayikla('let s = String(format: "%.1fM", v)  // kısa')):
        hatalar.append("yorum sökücü kod satırını yutuyor")
    return hatalar


def main() -> int:
    if not KAYNAK.is_dir() or not SANAL_DOLAR.is_file():
        print(f"⚠ ÖLÇÜLEMEDİ: kaynak yok ({KAYNAK} / {SANAL_DOLAR.name})")
        return 2
    oz = oz_sinav()
    if oz:
        print("⚠ ÖLÇÜLEMEDİ (Y3 öz-sınav):")
        for h in oz:
            print("  ·", h)
        return 2
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if len(dosyalar) < VAKUM_TABANI:
        print(f"⚠ ÖLÇÜLEMEDİ (Y3 vakum): {len(dosyalar)} Swift dosyası < {VAKUM_TABANI}")
        return 2

    ihlaller = []
    for f in dosyalar:
        for n, satir in enumerate(kodu_ayikla(f.read_text(encoding="utf-8", errors="ignore")), 1):
            if HALF_UP.search(satir):
                ihlaller.append(f"{f.relative_to(KAYNAK)}:{n}  {satir.strip()}")

    kod = "\n".join(kodu_ayikla(SANAL_DOLAR.read_text(encoding="utf-8")))
    m = re.search(r"static func kisa\([^)]*\)[^{]*\{(.*?)\n    \}", kod, re.S)
    if not m:
        ihlaller.append("Y2: SKSanalDolar.kisa bulunamadı")
    else:
        govde = m.group(1)
        if "formatToShortNumber(" not in govde:
            ihlaller.append("Y2: SKSanalDolar.kisa kanonik geçidi (formatToShortNumber) çağırmıyor")
        if "String(format:" in govde:
            ihlaller.append("Y2: SKSanalDolar.kisa gövdesinde yerel String(format:) var")

    if ihlaller:
        print(f"🔴 HALF-UP KISALTMA ({len(dosyalar)} dosya tarandı):")
        for i in ihlaller:
            print("  ·", i)
        print("  çözüm: formatToShortNumber(...) — floor(shortVal*10)/10 (§7b.5)")
        return 1
    print(f"✅ HALF-UP KISALTMA YOK: {len(dosyalar)} Swift dosyası · kisa → formatToShortNumber")
    return 0


sys.exit(main())
