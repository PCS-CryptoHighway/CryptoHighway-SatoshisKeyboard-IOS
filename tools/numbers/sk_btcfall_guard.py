#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
BTC FALL NÖBETİ — M4 · I5-e (2026-10-01). Notu §6'nın BTC Fall satırı ÖLÇÜLÜR.

═══ YASA ═══════════════════════════════════════════════════════════════════
  B1  `SKView` 120 Hz ister: `SKBtcFallGorunumu` `preferredFramesPerSecond = 120`.
  B2  Görünmezken çizim DURUR: sarmalayıcı `isPaused`ı DOĞRUDAN `SKView`a yazar
      (`v.isPaused = duraklat`) ve ekran `duraklat: !cizer` verir; `cizer`
      görünürlük (`gorunur`) + uygulama önde (`onde`) + koşu canlı ister.
      ⚠ `\\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep `.background`
        döner (ölçüldü) → `cizer`de `scenePhase` OLAMAZ (B2c).
  B3  Ses `SKAudioNode` DEĞİL (notu §6): `SK/BtcFall` içinde `SKAudioNode` 0.
  B4  Sahne üstünde CAM YOK: `SK/BtcFall` içinde malzeme/cam (`Material`,
      `glassEffect`, `.blur(`) 0.
  B5  Sahne dokularının çözülmüş (RGBA8) toplamı ≤ 12 MB: dokuz logo + kutu +
      üst çizgi (`Assets.xcassets/BtcFall`, PNG başlığından ölçülür).
  B6  Sonsuz SKAction döngüsü yok (`repeatForever` 0): sahnenin her hareketi
      kendi karesinden sürülür; `SKView` durunca hepsi durur.
  VAKUM: dosyalar bulunmazsa ya da doku sayısı 11 değilse ÖLÇÜLEMEDİ (çıkış 2).

Yorumlar sökülerek ölçülür (yorum kodu taklit eder).
Kullanım: python3 tools/numbers/sk_btcfall_guard.py   ·   Mutasyon: sk_btcfall_mutasyon.py
"""
from __future__ import annotations

import re
import struct
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway/SK/BtcFall"
GORUNUM = SK / "SKBtcFallGorunumu.swift"
EKRAN = SK / "SKBtcFallEkrani.swift"
VARLIK = KOK / "CryptoHighway/Assets.xcassets/BtcFall"
DOKULAR = [f"BtcFallT{i}" for i in range(1, 10)] + ["BtcFallKutu", "BtcFallKutuUstCizgi"]
BUTCE_MB = 12.0


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$|(?<=\s)//[^\n]*$", "", s, flags=re.M)


def png_boyu(p: Path) -> tuple[int, int]:
    b = p.read_bytes()[:24]
    if b[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"PNG değil: {p.name}")
    return struct.unpack(">II", b[16:24])


def main() -> int:
    if not (GORUNUM.is_file() and EKRAN.is_file() and SK.is_dir() and VARLIK.is_dir()):
        print("🔴 ÖLÇÜLEMEDİ: BTC Fall dosyaları bulunamadı (vakum)")
        return 2
    kod = {p.name: yorumsuz(p.read_text(encoding="utf-8")) for p in sorted(SK.glob("*.swift"))}
    hata: list[str] = []

    g = kod[GORUNUM.name]
    if not re.search(r"preferredFramesPerSecond\s*=\s*120\b", g):
        hata.append("B1 `SKView.preferredFramesPerSecond = 120` yok")
    # Yazım `updateUIView` gövdesinde olmalı: `makeUIView`deki ilk yazım yalnız
    # doğumdur; görünürlük DEĞİŞİNCE duraklatmayı taşıyan çağrı budur (mutasyon M2).
    m_g = re.search(r"func updateUIView\([^)]*\)\s*\{(.*?)\n    \}", g, flags=re.S)
    if not m_g or not re.search(r"\bv\.isPaused\s*=\s*duraklat\b", m_g.group(1)):
        hata.append("B2a `updateUIView` `SKView.isPaused`a `duraklat` yazmıyor")
    e = kod[EKRAN.name]
    if not re.search(r"SKBtcFallGorunumu\(\s*sahne:[^)]*duraklat:\s*!cizer", e, flags=re.S):
        hata.append("B2b ekran `duraklat: !cizer` vermiyor")
    m = re.search(r"private var cizer: Bool \{([^}]*)\}", e)
    if not m:
        hata.append("B2b `cizer` tanımı yok")
    else:
        govde = m.group(1)
        for sart in ("gorunur", "onde", ".canli"):
            if sart not in govde:
                hata.append(f"B2b `cizer` `{sart}` istemiyor")
        if "scenePhase" in govde or "sahneEvresi" in govde:
            hata.append("B2c `cizer` `scenePhase`e bağlı (bu uygulamada hep .background)")

    for ad, k in kod.items():
        if "SKAudioNode" in k:
            hata.append(f"B3 `SKAudioNode` — {ad}")
        if re.search(r"Material\b|glassEffect|\.blur\(", k):
            hata.append(f"B4 cam/malzeme — {ad}")
        if "repeatForever" in k:
            hata.append(f"B6 `repeatForever` — {ad}")

    bayt = 0
    bulunan = 0
    for d in DOKULAR:
        p = VARLIK / f"{d}.imageset" / f"{d}.png"
        if not p.is_file():
            continue
        w, h = png_boyu(p)
        bayt += w * h * 4
        bulunan += 1
    if bulunan != len(DOKULAR):
        print(f"🔴 ÖLÇÜLEMEDİ: {len(DOKULAR)} dokudan {bulunan} bulundu (vakum)")
        return 2
    mb = bayt / 1_048_576
    if mb > BUTCE_MB:
        hata.append(f"B5 doku bütçesi aşıldı: {mb:.2f} MB > {BUTCE_MB} MB")

    if hata:
        print(f"🔴 BTC FALL NÖBETİ — {len(hata)} ihlal")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ BTC FALL: 120 Hz · görünmezken duraklar · SKAudioNode 0 · cam 0 · "
          f"repeatForever 0 · doku {mb:.2f} MB ≤ {BUTCE_MB} MB ({bulunan} doku, {len(kod)} dosya)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
