"""
MUTASYON SINAVI — tf_imza_otomasyon_guard.py (#497, 2026-11-24)

Her mutasyon `scripts/testflight.sh`i geçici olarak bozar, nöbeti koşar, geri yükler.
Beklenen: M1–M19 KIRMIZI · M20 (yalnız yorum) YEŞİL.
M0: betiğin #497 ÖNCESİ hâli (origin/sk 5f402be50) KIRMIZI olmalı — keychain'e bağlı
imzaya geri dönüş tam olarak budur.
⚠ Bu dosya nöbet DEĞİLDİR (kaynağı YAZAR; süite paralel giremez) — keşif
  deseni bilerek taşınmaz.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("tf_imza_otomasyon_guard.py")
TF = KOK / "scripts/testflight.sh"
ESKI_SHA = "5f402be50"

SIGN = "SIGN_ARGS=(CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM=CB27R6K37R)"
ARSIV = '  -archivePath "$ARCHIVE" "${SIGN_ARGS[@]}" "${PIN_ARGS[@]}"'
UYG_IMZA = '  codesign --force --sign - --timestamp=none --generate-entitlement-der --entitlements "$ENT" "$APP"'
SONDA = "  perl -e 'alarm 25; exec @ARGV' codesign -f -s \"$DIST_SHA\" \"$SONDA\" >/dev/null 2>&1"

MUTASYONLAR = [
    ("M1 arşiv SIGN_ARGS geçmiyor (eski Development imzası)", ARSIV,
     '  -archivePath "$ARCHIVE" "${PIN_ARGS[@]}"', 1),
    ("M2 arşiv imzalı derleniyor (Xcode kimlik seçer)", SIGN, SIGN.replace("CODE_SIGNING_ALLOWED=NO ", ""), 1),
    ("M3 kimlik Apple Development'a döndü", SIGN, SIGN.replace("CODE_SIGNING_ALLOWED=NO", 'CODE_SIGN_IDENTITY="Apple Development"'), 1),
    ("M4 arşive -allowProvisioningUpdates döndü", ARSIV,
     '  -archivePath "$ARCHIVE" -allowProvisioningUpdates "${SIGN_ARGS[@]}" "${PIN_ARGS[@]}"', 1),
    ("M5 ad-hoc yerine kimlikle imza", UYG_IMZA, UYG_IMZA.replace("--sign -", '--sign "Apple Distribution"'), 1),
    ("M6 uygulama entitlements'sız imzalanıyor", UYG_IMZA, UYG_IMZA.replace(' --entitlements "$ENT"', ""), 1),
    ("M7 arşiv ad-hoc imzalanmıyor", 'adhoc_imzala "$ARSIV_APP" ||', 'true ||', 1),
    ("M8 security unlock-keychain eklendi", 'ARSIV_IMZA=$(codesign',
     'security unlock-keychain login.keychain\nARSIV_IMZA=$(codesign', 1),
    ("M9 ad-hoc doğrulaması söküldü", "grep -q '^Signature=adhoc$'", "grep -q 'Signature='", 1),
    ("M10 arşiv entitlements kapısı söküldü", 'ent_kapisi "$ARSIV_APP" "$ENT_GOLD" "arşiv" || exit 1', 'true', 1),
    ("M11 .ipa Distribution yetkisi aranmıyor", "'^Authority=Apple Distribution: '", "'^Authority='", 1),
    ("M12 .ipa derin doğrulama söküldü", "codesign --verify --deep --strict", "true", 1),
    ("M13 export API anahtarı geçmiyor", '-allowProvisioningUpdates "${AUTH_ARGS[@]}"', "-allowProvisioningUpdates", 1),
    ("M14 kuru koşu yükleme yapabilir", "  CHW_UPLOAD=0\n", "", 1),
    ("M15 kuru koşu build numarası harcar", '[ "$KURU" = 1 ] && BUILD=$CUR\n', "", 1),
    ("M16 pbxproj geri yükleme söküldü", "  trap 'cmp -s", "  : 'cmp -s", 1),
    ("M17 İ0 sondası sınırsız (alarm söküldü)", SONDA, SONDA.replace("perl -e 'alarm 25; exec @ARGV' ", ""), 1),
    ("M18 İ0 sonda düşünce durmuyor", '(build numarası yanmadı)."; exit 1; }', '(build numarası yanmadı)."; }', 1),
    ("M18b kuru koşu export engelinde durmuyor", '  exit 3\nfi', '  true\nfi', 1),
    ("M19 ASC anahtarı tek kaynaktan okunmuyor", '"$HOME/.appstoreconnect/asc.env"', '"/yok/asc.env"', 1),
    ("M20 yalnız YORUMA kimlik yazıldı (yeşil kalmalı)", SIGN,
     SIGN + '\n# eskiden: CODE_SIGN_IDENTITY="Apple Development" · codesign -s "Apple Distribution"', 0),
]


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main_() -> int:
    if kos() != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız"); return 1
    hata = 0
    asil = TF.read_text(encoding="utf-8")
    eski = subprocess.run(["git", "show", f"{ESKI_SHA}:scripts/testflight.sh"], cwd=KOK,
                          capture_output=True, text=True, timeout=30)
    if eski.returncode != 0:
        print(f"   🔴 M0: {ESKI_SHA} okunamadı — ÖLÇÜLEMEDİ"); hata += 1
    else:
        try:
            TF.write_text(eski.stdout, encoding="utf-8"); rc = kos()
        finally:
            TF.write_text(asil, encoding="utf-8")
        ok = rc == 1
        print(f"   {'✓' if ok else '🔴'} M0 #497 öncesi betik (keychain imzası): {'KIRMIZI' if rc == 1 else rc}")
        hata += 0 if ok else 1
    for ad, eski_p, yeni, beklenen in MUTASYONLAR:
        if eski_p not in asil:
            print(f"   🔴 {ad}: çapa kaynakta yok (sürüklenme)"); hata += 1; continue
        try:
            TF.write_text(asil.replace(eski_p, yeni, 1), encoding="utf-8")
            rc = kos()
        finally:
            TF.write_text(asil, encoding="utf-8")
        ok = (rc == 1) if beklenen else (rc == 0)
        print(f"   {'✓' if ok else '🔴'} {ad}: {'KIRMIZI' if rc == 1 else ('YEŞİL' if rc == 0 else f'ÖLÇÜLEMEDİ ({rc})')}")
        hata += 0 if ok else 1
    print("── MUTASYON YEŞİL" if hata == 0 else f"── 🔴 {hata} mutasyon beklenen sonucu vermedi")
    return hata


if __name__ == "__main__":
    raise SystemExit(main_())
