#!/bin/bash
# CİHAZA KURULUM — paket SEÇİMİ ARTIK ÖLÇÜLÜYOR.
#
# 2026-09-11 dersi: eski kurulum satırı `find ... -name CryptoHighway.app | head -n 1`
# diyordu. `build/DeviceDD/Build/Products/` altında İKİ dizin var ve find, 9 AĞUSTOS'tan
# kalma `Release-iphoneos` paketini (CFBundleVersion 236, metal kütüphanesi YOK) önce
# döndürüyordu. Günün HER "365'i kurdum" cümlesi bu yüzden yanlıştı; oyuncu bir aylık
# uygulamayı oynadı ve telemetri 236 dedi. Kimse fark etmedi çünkü hiçbir adım paketi
# SORMUYORDU — kurulum kaydı elle yazılıyor, nöbet de o kaydı okuyordu.
#
# Bu betik üç şeyi kurulumdan ÖNCE ve SONRA ölçer:
#   ① paketin CFBundleVersion'ı projenin CURRENT_PROJECT_VERSION'ıyla aynı mı
#   ② metal kütüphanesi pakette var mı (görsel zemin o pakette mi)
#   ③ kurulumdan SONRA cihaz hangi sürümü söylüyor
# Üçünden biri tutmazsa kurulum YAPILMAZ ya da başarısız ilan edilir.
set -u
cd "$(dirname "$0")/../.." || exit 1
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
DEV="${CHW_DEVICE:-A94F063D-2320-510B-99EB-8BA6FC6898E2}"
APP="build/DeviceDD/Build/Products/Debug-iphoneos/CryptoHighway.app"
BEKLENEN=$(grep -m1 "CURRENT_PROJECT_VERSION = " CryptoHighway.xcodeproj/project.pbxproj | tr -dc '0-9')

[ -d "$APP" ] || { echo "🔴 paket yok: $APP"; exit 1; }
V=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$APP/Info.plist" 2>/dev/null)
echo "paket: $APP"
echo "  CFBundleVersion=$V · projenin beklediği=$BEKLENEN"
if [ "$V" != "$BEKLENEN" ]; then
  echo "🔴 SÜRÜM UYUŞMUYOR — kurmuyorum. Önce derle, sonra kur."
  exit 1
fi
if [ ! -f "$APP/default.metallib" ]; then
  echo "🔴 metal kütüphanesi YOK — görsel zemin bu pakette değil. Kurmuyorum."
  exit 1
fi
echo "  metallib VAR"

xcrun devicectl device install app --device "$DEV" "$APP" 2>&1 | grep -E "installationURL|error" | head -n 2
xcrun devicectl device process launch --terminate-existing --device "$DEV" \
  --environment-variables '{"CHW_FPS":"1"}' com.pcs.cryptohighway 2>&1 | tail -n 1

echo "== KURULUMDAN SONRA cihaz ne diyor =="
SONRA=$(xcrun devicectl device info apps --device "$DEV" 2>/dev/null \
  | awk '$2=="com.pcs.cryptohighway"{print $NF}')
echo "  cihazdaki CFBundleVersion=$SONRA"
if [ "$SONRA" = "$BEKLENEN" ]; then
  printf '%s %s baslatildi %s\n' "$BEKLENEN" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    "$(git rev-parse --short HEAD)" >> tools/numbers/cihaz-kurulum.txt
  echo "✅ DOĞRULANDI — kayıt yazıldı (kaydı ölçüm yazar, el değil)."
else
  echo "🔴 KURULUM TUTMADI — cihaz $SONRA diyor, beklenen $BEKLENEN. Kayıt YAZILMADI."
  exit 1
fi
