#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_paket_blurb_guard.py (Blok 102, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Server ağacına YAZILMAZ.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK/Paket/SKPaketServisi.swift"
KART = UYG / "SK/Paket/SKPaketKarti.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("sk_paket_blurb_guard.py")

MUTASYONLAR = [
    ("M1 kart sunucunun EN blurb'ına döner", "B1", KART,
     "Text(verbatim: paket.aciklama)", "Text(verbatim: paket.blurb)"),
    ("M2 scroll anahtarı düşer", "B2", SERVIS,
     '        case "scroll": return AppLocale.t("sk.paket.blurb.scroll", value: blurb)\n', ""),
    ("M3 dinamik anahtar", "B2", SERVIS,
     '        case "cosmetic": return AppLocale.t("sk.paket.blurb.cosmetic", value: blurb)\n',
     '        case "cosmetic": return AppLocale.t("sk.paket.blurb.\\(id)", value: blurb)\n'),
    ("M4 bilinmeyen kimlik boş döner", "B2", SERVIS,
     "        default: return blurb\n", '        default: return ""\n'),
    ("M5 TR anahtar eksik", "B3", TR_LOC,
     '"sk.paket.blurb.cosmetic" = "Klavye görünümleri, animasyonlar, rozetler, çerçeveler ve profil resimleri.";\n', ""),
    ("M6 EN Server PACKS'ten sapar", "B3", EN_LOC,
     '"sk.paket.blurb.scroll" = "Quantum Reforge materials: Copy Scrolls and Boost Scrolls.";',
     '"sk.paket.blurb.scroll" = "Quantum Reforge materials: Copy and Boost Scrolls.";'),
    ("M7 yerel TR kopyası", "B4", SERVIS,
     '        case "scroll": return AppLocale.t("sk.paket.blurb.scroll", value: blurb)\n',
     '        case "scroll": return AppLocale.t("sk.paket.blurb.scroll", value: "Quantum Reforge malzemeleri: Copy Scroll ve Boost Scroll.")\n'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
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
        tamam = rc != 0 and f"🔴 {yasa} " in cikti
        print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
