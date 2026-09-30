"""
MUTASYON SINAVI — sunucu_kesfi_guard.py (2026-09-28, sk-bonjour)

Her mutasyon kaynağı geçici olarak bozar, nöbeti koşar, geri yükler.
Beklenen: M1–M15 KIRMIZI · M16 (yalnız yorum) YEŞİL.
⚠ Bu dosya nöbet DEĞİLDİR (kaynağı YAZAR; süite paralel giremez) — keşif
  deseni bilerek taşınmaz.
"""
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sunucu_kesfi_guard.py")
CORE = KOK / "CryptoHighway/Service/Core"
API = CORE / "APIClient.swift"
KESIF = CORE / "SKSunucuKesfi.swift"
KURAL = CORE / "SKSunucuKesfiKurali.swift"
DELEGE = KOK / "CryptoHighway/AppDelegate.swift"
KOOR = KOK / "CryptoHighway/Coordinators/AppCoordinator.swift"
RT = KOK / "CryptoHighway/Service/RealTime/RealTimeService.swift"
PLIST = KOK / "CryptoHighway/Info.plist"
PBX = KOK / "CryptoHighway.xcodeproj/project.pbxproj"
TF = KOK / "scripts/testflight.sh"

IZ = '        // API adresi yok (OFFLINE derleme): soket kurulmaz, durum OFFLINE kalır.\n'
ETKIN = "SKSunucuKesfiKurali.etkin(kesif: SKSunucuKesfi.shared.bulunan, gomulu: gomuluAdres)"

MUTASYONLAR = [
    ("M1 gömülü IP Swift'e yazıldı", RT, IZ,
     IZ + '        _ = URL(string: "http://192.168.1.104:3000")\n', 1),
    ("M2 ikinci SKAPIBase okuyucu", RT, IZ,
     IZ + '        _ = Bundle.main.object(forInfoDictionaryKey: "SKAPIBase")\n', 1),
    ("M3 .local makine adı Swift'te", RT, IZ,
     IZ + '        _ = URL(string: "http://studio-mac.local:3000")\n', 1),
    ("M4 NSBonjourServices silindi", PLIST,
     "\t<key>NSBonjourServices</key>\n\t<array>\n\t\t<string>_skgame._tcp</string>\n\t</array>\n", "", 1),
    ("M5 plist türü sunucudan ayrıştı", PLIST, "<string>_skgame._tcp</string>", "<string>_skgamex._tcp</string>", 1),
    ("M6 NSLocalNetworkUsageDescription boş", PLIST,
     "<string>CryptoHighway connects to a test server on your local network during beta testing.</string>",
     "<string></string>", 1),
    ("M7 Release keşfi açık (App Store yerel ağı arar)", PBX, "SK_BONJOUR_KESFI = NO;", "SK_BONJOUR_KESFI = YES;", 1),
    ("M8 APIConfig keşfi okumuyor", API, ETKIN, "gomuluAdres", 1),
    ("M9 AppDelegate keşfi başlatmıyor", DELEGE, "SKSunucuKesfi.shared.baslat()", "_ = SKSunucuKesfi.shared", 1),
    ("M10 ilk ağ çağrısı kapının dışında", KOOR,
     "        SKSunucuKesfi.shared.bekle {\n            SessionManager.shared.start()",
     "        SessionManager.shared.start()\n        SKSunucuKesfi.shared.bekle {", 1),
    ("M11 IPv4 zorlaması söküldü", KESIF, "ip.version = .v4", "ip.version = .any", 1),
    ("M12 süzgeç her IP'yi kabul ediyor", KURAL,
     "guard b.count == 4 else { return false }", "guard b.count == 4 else { return false }\n        return true", 1),
    ("M13 keşif sırası ters (gömülü önce)", KURAL, "kesif ?? gomulu", "gomulu ?? kesif", 1),
    ("M14 testflight keşfi vermiyor", TF, "KESIF_ARGS=(SK_BONJOUR_KESFI=YES)", "KESIF_ARGS=()", 1),
    ("M15 servis adı makine adına döndü", KURAL,
     'static let servisAdi = "SK Dev Server"', 'static let servisAdi = "studio-mac.local"', 1),
    ("M16 yalnız YORUMA .local ve IP (yeşil kalmalı)", RT, IZ,
     IZ + '        // eskiden http://studio-mac.local:3000 ya da 192.168.1.104 idi\n', 0),
]


def kos() -> int:
    env = dict(os.environ)
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, env=env).returncode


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
        ok = (rc == 1) if beklenen else (rc == 0)
        print(f"   {'✓' if ok else '🔴'} {ad}: {'KIRMIZI' if rc == 1 else ('YEŞİL' if rc == 0 else f'ÖLÇÜLEMEDİ ({rc})')}")
        hata += 0 if ok else 1
    print("── MUTASYON YEŞİL" if hata == 0 else f"── 🔴 {hata} mutasyon beklenen sonucu vermedi")
    return hata


if __name__ == "__main__":
    raise SystemExit(main_())
