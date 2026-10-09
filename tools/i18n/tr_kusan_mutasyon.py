#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_kusan_guard.py (sk-kunye-kusan, 2026-10-08)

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
KUNYE = UYG / "Localization" / "tr.lproj" / "Kunye.strings"
LFK = UYG / "Localization" / "tr.lproj" / "SKLfk.strings"
PAKET = KOK / "ContentPacks" / "hat-ocagi-strings.tr.strings"
BILGI = UYG / "SK" / "Bilgi" / "icerik-tr" / "lfa.icerik.tr.json"
TERM = UYG / "SK" / "Bilgi" / "icerik-tr" / "terminal.icerik.tr.json"
KOC = UYG / "Components" / "Tutorial" / "CoachmarkEngine.swift"
NOBET = Path(__file__).with_name("tr_kusan_guard.py")

MUTASYONLAR = [
    ("M1 Künye satırı geri: Takılıyken", "T1", KUNYE,
     '"kunye.effect.ATACK_MASTER" = "Kuşanılıyken her vuruşa +%@ kombo.";',
     '"kunye.effect.ATACK_MASTER" = "Takılıyken her vuruşa +%@ kombo.";'),
    ("M2 LFK düğmesi büyük harf: TAKILI", "T1", LFK,
     '"lfk.equipped" = "KUŞANILI";', '"lfk.equipped" = "TAKILI";'),
    ("M3 paket TR: BİR PARÇA TAK", "T2", PAKET,
     "BİR PARÇA KUŞAN VE", "BİR PARÇA TAK VE"),
    ("M4 ⓘ TR aynasına takılı", "T3", BILGI,
     '"lfa.combo": {', None),
    ("M5 Swift TR koç dizesi geri", "T4", KOC,
     "bir klavye kuşanılı olmalı.", "bir klavye takılı olmalı."),
    ("M6 eski yükleme cümlesi geri (istisna yok)", "T3", TERM,
     "batarya yüklü değilse", "pil takılı değilse"),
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
        if yeni is None:  # ⓘ: ilk "nedir" değerinin başına takılı ekle
            i = ham.index(eski)
            j = ham.index('"nedir": "', i) + len('"nedir": "')
            yeni_ham = ham[:j] + "takılı " + ham[j:]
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
