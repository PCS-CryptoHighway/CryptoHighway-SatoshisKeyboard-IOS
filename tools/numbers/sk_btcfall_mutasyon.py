#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_btcfall_guard` (M4 · I5-e, 2026-10-01)
Her mutasyon KENDİ yasasını kırmalı; dokunulmamış ağaç ve geri alınmış ağaç yeşil.
⚠ Mutasyon YORUMA yazılmaz — nöbet yorumu ayıklar.
Koşum:  python3 tools/numbers/sk_btcfall_mutasyon.py
Karne:  reports/sk-btcfall/karne.txt
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_btcfall_guard.py"
KARNE = KOK / "reports/sk-btcfall/karne.txt"
G = KOK / "CryptoHighway/SK/BtcFall/SKBtcFallGorunumu.swift"
E = KOK / "CryptoHighway/SK/BtcFall/SKBtcFallEkrani.swift"
S = KOK / "CryptoHighway/SK/BtcFall/SKBtcFallSahnesi.swift"
K = KOK / "CryptoHighway/Assets.xcassets/BtcFall/BtcFallKutu.imageset/BtcFallKutu.png"

MUTASYONLAR = [
    ("M1 · B1 — 120 Hz isteği 60'a iner", "B1", G,
     "v.preferredFramesPerSecond = 120", "v.preferredFramesPerSecond = 60"),
    ("M2 · B2a — SKView'a duraklatma yazılmaz", "B2a", G,
     "        if v.isPaused != duraklat { v.isPaused = duraklat }\n", ""),
    ("M3 · B2b — çizim görünürlüğü sormaz", "B2b", E,
     "gorunur && onde && oyun.asama", "onde && oyun.asama"),
    ("M4 · B2c — çizim scenePhase'e bağlanır", "B2c", E,
     "gorunur && onde && oyun.asama", "gorunur && onde && sahneEvresi == .active && oyun.asama"),
    ("M5 · B3 — ses SKAudioNode'a geçer", "B3", S,
     "    private let kok = SKNode()\n", "    private let kok = SKNode()\n    private let ses = SKAudioNode(fileNamed: \"btcfall_drop.mp3\")\n"),
    ("M6 · B4 — sahnenin üstüne cam konur", "B4", E,
     "        .clipShape(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))\n",
     "        .background(.ultraThinMaterial)\n        .clipShape(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))\n"),
    ("M7 · B6 — sonsuz SKAction döngüsü döner", "B6", S,
     "        kamera.run(.sequence(dizi), withKey: Self.sarsAnahtari)",
     "        kamera.run(.repeatForever(.sequence(dizi)), withKey: Self.sarsAnahtari)"),
]


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def buyuk_png(eski: bytes) -> bytes:
    """IHDR genişlik/yüksekliğini 4096×4096 yapar (64 MB) — B5 kırmızı yakmalı."""
    import struct
    import zlib
    ihdr = eski[12:16] + struct.pack(">II", 4096, 4096) + eski[24:29]
    crc = struct.pack(">I", zlib.crc32(ihdr) & 0xFFFFFFFF)
    return eski[:12] + ihdr + crc + eski[33:]


def main() -> int:
    yedek = {p: p.read_text(encoding="utf-8") for p in (G, E, S)}
    kutu = K.read_bytes()
    satirlar: list[str] = []
    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)                     çıkış {m0}   {'✓ YESIL' if m0 == 0 else '🔴'}")
    if m0 != 0:
        satirlar.append("🔴 M0 kırmızı — sınav anlamsız, durduruldu.")
        print("\n".join(satirlar))
        return 1
    hata = 0
    try:
        for ad, yasa, yol, ara, yerine in MUTASYONLAR:
            for p, metin in yedek.items():
                p.write_text(metin, encoding="utf-8")
            metin = yedek[yol]
            if metin.count(ara) != 1:
                satirlar.append(f"{ad:<46} 🔴 ÇAPA TUTMADI ({metin.count(ara)} eşleşme)")
                hata = 1
                continue
            yol.write_text(metin.replace(ara, yerine, 1), encoding="utf-8")
            kirmizi = nobet_kos() != 0
            hata |= 0 if kirmizi else 1
            satirlar.append(f"{ad:<46} [{yasa}] beklenen KIRMIZI gerçek {'KIRMIZI ✓' if kirmizi else 'YESIL 🔴'}")
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")
        K.write_bytes(buyuk_png(kutu))
        kirmizi = nobet_kos() != 0
        hata |= 0 if kirmizi else 1
        satirlar.append(f"{'M8 · B5 — kutu dokusu 4096² olur':<46} [B5] beklenen KIRMIZI gerçek {'KIRMIZI ✓' if kirmizi else 'YESIL 🔴'}")
    finally:
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")
        K.write_bytes(kutu)
    geri = nobet_kos()
    satirlar.append(f"GERİ ALINDI                                çıkış {geri}   {'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ'}")
    hata |= 0 if geri == 0 else 1
    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    return hata


if __name__ == "__main__":
    raise SystemExit(main())
