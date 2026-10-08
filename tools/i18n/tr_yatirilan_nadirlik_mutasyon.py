#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_yatirilan_nadirlik_guard.py (birlesim-6 tur 16, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Sunucu kökü ortamdan gelir (`SK_SUNUCU_WORKTREE`);
M9 kökü paket.json'suz boş bir dizine çevirir.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations
import hashlib
import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
TR_LFK = LOC / "tr.lproj" / "SKLfk.strings"
TR_ARENA = LOC / "tr.lproj" / "SKArena.strings"
TR_MF = LOC / "tr.lproj" / "SKMergeFall.strings"
TR_LOC = LOC / "tr.lproj" / "Localizable.strings"
EN_ARENA = LOC / "en.lproj" / "SKArena.strings"
M4 = KOK / "CryptoHighway" / "SK" / "Bilesen" / "SKM4Metin.swift"
NOBET = Path(__file__).with_name("tr_yatirilan_nadirlik_guard.py")

MUTASYONLAR = [
    ("M1 LSA stake geri: Bakiyenden bankrol", "B1", TR_LFK,
     '"lsa.stake" = "Bakiyenden yatırılan";', '"lsa.stake" = "Bakiyenden bankrol";'),
    ("M2 LSA stake başka söz: Bakiyenden tutar", "B3", TR_LFK,
     '"lsa.stake" = "Bakiyenden yatırılan";', '"lsa.stake" = "Bakiyenden tutar";'),
    ("M3 bakiye hatası 'yatır'sız", "B3", TR_LFK,
     '"Seans için %@ yatırmak gerekir"', '"Seans için %@ gerekir"'),
    ("M4 Royale iadesi TR sermaye", "B1", TR_ARENA,
     "%@ yatırılan tutar ve batarya", "%@ sermaye ve batarya"),
    ("M5 EN Royale iadesi bankroll", "B2", EN_ARENA,
     '"Refunded: %@ stake and the battery gold"', '"Refunded: %@ bankroll and the battery gold"'),
    ("M6 SKM4Metin EN yedeği bankroll", "B2", M4,
     "no live price for 60 s · stake and battery returned", "no live price for 60 s · bankroll and battery returned"),
    ("M7 LFK nadirlik geri: Epik", "N1", TR_LFK,
     '"lfk.rarity.epic" = "Destansı";', '"lfk.rarity.epic" = "Epik";'),
    ("M8 Merge Fall nadirlik üçüncü söz: Olağan", "N1", TR_MF,
     '"mf.rarity.common" = "Sıradan";', '"mf.rarity.common" = "Olağan";'),
    ("M9 Packs nadirlik kayar: Efsane", "N1", TR_LOC,
     '"sk.paket.nadirlik.relic" = "Kalıntı";', '"sk.paket.nadirlik.relic" = "Efsane";'),
    ("M10 Omegatsu oran satırı geri: Yaygın", "N2", TR_LOC,
     '= "Sıradan — Gold, Scroll\'lar";', '= "Yaygın — Gold, Scroll\'lar";'),
    ("M11 öz sermaye ayrı rol (yeşil kalmalı)", None, TR_ARENA,
     "%@ yatırılan tutar ve batarya", "%@ yatırılan tutar (öz sermaye değil) ve batarya"),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos(ortam: dict | None = None) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                       env=ortam or os.environ.copy())
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            tamam = rc == 0
            print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            tamam = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1

    # M12: paket.json'suz kök → ÖLÇÜLEMEDİ (sessizce yeşil olmaz)
    with tempfile.TemporaryDirectory() as bos:
        ortam = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
        ortam["CHW_SERVER"] = bos
        rc, cikti = kos(ortam)
    tamam = rc != 0 and "N3 ÖLÇÜLEMEDİ" in cikti
    print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · M12 Server kökünde paket.json yok (N3)")
    kotu += 0 if tamam else 1

    toplam = len(MUTASYONLAR) + 1
    print(f"{toplam - kotu}/{toplam} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
