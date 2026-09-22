"""
MUTASYON SINAVI — api_uretim_adresi_guard.py (2026-09-23, denetim #1 kalıntısı)

Her mutasyon kaynağı geçici olarak bozar, nöbeti koşar, geri yükler.
Beklenen: M1–M9 KIRMIZI · M10 (yalnız yorum) YEŞİL.
⚠ Bu dosya nöbet DEĞİLDİR (kaynağı YAZAR; süite paralel giremez) — keşif
  deseni bilerek taşınmaz.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("api_uretim_adresi_guard.py")
API = KOK / "CryptoHighway/Service/Core/APIClient.swift"
RT = KOK / "CryptoHighway/Service/RealTime/RealTimeService.swift"
PBX = KOK / "CryptoHighway.xcodeproj/project.pbxproj"
PLIST = KOK / "CryptoHighway/Info.plist"

NIL = "guard !ham.isEmpty, let u = URL(string: ham), u.host != nil else { return nil }"
IZ = '        // API adresi yok (OFFLINE derleme): soket kurulmaz, durum OFFLINE kalır.\n'
URE = "SK_API_BASE = \"\";"

MUTASYONLAR = [
    ("M1 üretim yedeği geri geldi", API, NIL,
     'guard !ham.isEmpty, let u = URL(string: ham), u.host != nil else { return URL(string: "https://api.cryptohighway.app") }', 1),
    ("M2 yedek BAŞKA bir adrese (kara liste deliği)", API, NIL,
     'guard !ham.isEmpty, let u = URL(string: ham), u.host != nil else { return URL(string: "https://yeni.example.org") }', 1),
    ("M3 adres hiç nil dönmüyor", API, NIL,
     'let u = URL(string: ham)!', 1),
    ("M4 büyük harf + sondaki nokta, başka dosyada", RT, IZ,
     IZ + '        _ = URL(string: "wss://API.CryptoHighway.app.")\n', 1),
    ("M5 ham üretim IP'si", RT, IZ,
     IZ + '        _ = URL(string: "http://56.228.79.197:3000")\n', 1),
    ("M6 başka *.cryptohighway.app alt alanı", RT, IZ,
     IZ + '        _ = URL(string: "https://staging.cryptohighway.app?x=1")\n', 1),
    ("M7 Release SK_API_BASE = üretim", PBX, URE,
     'SK_API_BASE = "https://api.cryptohighway.app";', 1),
    ("M8 Release SK_API_BASE = özel IP projeye yazıldı", PBX, URE,
     'SK_API_BASE = "http://192.168.1.20:3000";', 1),
    ("M9 Info.plist SKAPIBase sabit adres", PLIST, "<string>$(SK_API_BASE)</string>",
     "<string>https://api.cryptohighway.app</string>", 1),
    ("M10 yalnız YORUMA üretim adresi (yeşil kalmalı)", RT, IZ,
     IZ + '        // eskiden https://api.cryptohighway.app idi\n', 0),
]


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main_() -> int:
    if kos() != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız"); return 1
    hata = 0
    for ad, dosya, eski, yeni, beklenen in MUTASYONLAR:
        asil = dosya.read_text(encoding="utf-8")
        if eski not in asil:
            print(f"   🔴 {ad}: çapa kaynakta yok (sürüklenme)"); hata += 1; continue
        try:
            dosya.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            rc = kos()
        finally:
            dosya.write_text(asil, encoding="utf-8")
        ok = (rc != 0) == bool(beklenen)
        print(f"   {'✓' if ok else '🔴'} {ad}: {'KIRMIZI' if rc else 'YEŞİL'}")
        hata += 0 if ok else 1
    print("── MUTASYON YEŞİL" if hata == 0 else f"── 🔴 {hata} mutasyon beklenen sonucu vermedi")
    return hata


if __name__ == "__main__":
    raise SystemExit(main_())
