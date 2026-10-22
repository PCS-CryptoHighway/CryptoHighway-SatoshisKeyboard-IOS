#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_kombo_guard.py (sk-ios-kombo, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
PAKET = KOK / "ContentPacks" / "sifirlanmayan-defter" / "WhatRemains.tr.strings.pending"
BILGI = UYG / "SK" / "Bilgi" / "icerik-tr" / "lfa.icerik.tr.json"
KOC = UYG / "Components" / "Tutorial" / "CoachmarkEngine.swift"
LFA = UYG / "View" / "Main" / "Game" / "LFAPlayView.swift"
NOBET = Path(__file__).with_name("tr_kombo_guard.py")

MUTASYONLAR = [
    ("M1 el kitabı satırı geri: +1 combo", "K1", TR,
     '"lfa.tut.basics.tap.d" = "Saldırmak için dokun. +1 kombo.";',
     '"lfa.tut.basics.tap.d" = "Saldırmak için dokun. +1 combo.";'),
    ("M2 paket TR: ZİRVE COMBO", "K2", PAKET,
     '"whatRemains.counter.PEAK_COMBO" = "ZİRVE KOMBO";',
     '"whatRemains.counter.PEAK_COMBO" = "ZİRVE COMBO";'),
    ("M3 ⓘ TR aynasına combo", "K3", BILGI,
     '"lfa.combo": {', None),
    ("M4 Swift TR koç dizesi geri", "K4", KOC,
     "düşüş oranlarını yükselten şey kombodur.", "düşüş oranlarını yükselten şey combo'dur."),  # çapa Blok 339 (drop → düşüş)
    ("M5 unvan damgasından ◇ silindi", "K5", LFA,
     'return "◇  COMBO  ◇"', 'return "COMBO"'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        if yeni is None:  # ⓘ: ilk "nedir" değerinin başına combo ekle
            i = ham.index(eski)
            j = ham.index('"nedir": "', i) + len('"nedir": "')
            yeni_ham = ham[:j] + "combo " + ham[j:]
        else:
            yeni_ham = ham.replace(eski, yeni)
        try:
            yol.write_text(yeni_ham, encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        yakalandi = rc != 0 and f"   {yasa} " in cikti
        print(f"{'🔴 yakalandı' if yakalandi else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if yakalandi else 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon yakalandı")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
