#!/bin/bash
# CryptoHighway — iPhone Air'e TEK KOMUTLA build + kur + zorla yeniden başlat.
#
# NEDEN BU YOL (2026-08-12'de ölçüldü):
#   `xcodebuild -destination "id=<udid>"` bu makinede takılı bir hazırlık
#   durumuna düşüyor:
#     "UstaReader may need to be unlocked to recover from previously
#      reported preparation errors"
#   ve `devicectl` cihazı "available (paired)" gösterse bile destination
#   çözümleyicisi zaman aşımına uğruyor. Çözüm: o çözümleyiciyi ATLA —
#   `generic/platform=iOS` ile derle, `devicectl` ile kur. Kablosuz çalışır.
#
# FİZİKSEL ÖN KOŞUL (atlanamaz, otomatikleştirilemez):
#   Telefon UYANIK + KİLİDİ AÇIK + Mac ile aynı ağda.
#   `installd` kilitli cihazda kurulumu reddeder. Teşhis tablosu:
#     IXRemoteErrorDomain error 6  "Connection interrupted"  → EKRAN KİLİTLİ
#     Network.NWError error 60     "Operation timed out"     → CİHAZ AĞDAN DÜŞTÜ
#     CoreDeviceError 3002                                   → kurulum yarıda kesildi
#
# KULLANIM:
#   bash scripts/device-deploy.sh              # Debug (uiProbe/HUD çalışır)
#   bash scripts/device-deploy.sh --release    # Release (fps/hitch ölçümü için)
#
# ÖLÇÜM NOTU: plan §F0-C'nin cihaz tabanı YALNIZ Release'te alınır
# (simülatör davranış kanıtlar; fps/hitch yalnız cihazda).

set -e
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
DEVICE=${CHW_DEVICE:-A94F063D-2320-510B-99EB-8BA6FC6898E2}
BUNDLE=com.pcs.cryptohighway
CONFIG=Debug
[ "$1" = "--release" ] && CONFIG=Release
DD=${CHW_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/chw-device}

echo "== 1/4 cihaz erişilebilir mi =="
# 🔴 2026-08-14 — BU KONTROL YALAN SÖYLÜYORDU.
# Eski hâli `grep -o "available[^ ]*"` idi ve "UNavailable" kelimesinin
# İÇİNDEKİ "available"ı yakalıyordu. Yani telefon erişilemez durumdayken
# kontrol GEÇİYOR, kurulum adımında anlaşılmaz bir CoreDevice 1011 hatası
# alıyorduk. Kapının işi erken durdurmaktı; tam tersini yapıyordu.
# (Aynı sınıf hata bu script'te bir kez daha yaşandı: başarısızlıkta
#  "DEPLOY OK" basıyordu. Kontrol, ölçtüğünü sanmadığı şeyi ölçmemeli.)
DEV_LINE=$(xcrun devicectl list devices 2>/dev/null | grep "$DEVICE" | head -1)
if [ -z "$DEV_LINE" ]; then
  echo "🔴 Cihaz HİÇ görünmüyor (eşleşme yok)."
  echo "   Telefonu uyandır, kilidini aç, Mac ile aynı ağda olduğunu doğrula."
  exit 1
fi
# Durum sütunu: "available (paired)" | "unavailable" | "connected" ...
if echo "$DEV_LINE" | grep -qE "(^|[[:space:]])unavailable([[:space:]]|$)"; then
  echo "🔴 Cihaz görünüyor ama ERİŞİLEMEZ (unavailable)."
  echo "   $DEV_LINE"
  echo "   → Telefonu UYANDIR + KİLİDİNİ AÇ, aynı Wi-Fi'da olduğunu doğrula."
  echo "     (Kilitli ekran IXRemoteErrorDomain 6, ağdan düşme NWError 60,"
  echo "      eşleşme kaybı CoreDeviceError 1011 üretir.)"
  exit 1
fi
echo "   erişilebilir"

echo "== 2/4 build ($CONFIG) =="
xcodebuild -scheme CryptoHighway -configuration "$CONFIG" \
  -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
  -allowProvisioningUpdates build 2>&1 \
  | grep -E "error:|BUILD (SUCCEEDED|FAILED)" | grep -v AssetCatalog

APP="$DD/Build/Products/$CONFIG-iphoneos/CryptoHighway.app"
if [ ! -d "$APP" ]; then
  echo "🔴 .app üretilmedi: $APP"
  exit 1
fi

echo "== 3/4 kurulum =="
# BAŞARIYI VARSAYMA, ÖLÇ (2026-08-12): ilk sürüm kurulum DÜŞSE BİLE
# "CİHAZ DEPLOY OK" basıyordu — çünkü hatalar `| tail` boruşunun içinde
# kalıyor ve `set -e` onları görmüyor. Yalan söyleyen bir kapı, kapı değildir.
INSTALL_LOG=$(mktemp)
if xcrun devicectl device install app --device "$DEVICE" "$APP" > "$INSTALL_LOG" 2>&1; then
  tail -3 "$INSTALL_LOG"
else
  echo "🔴 KURULUM DÜŞTÜ:"
  grep -E "ERROR|error [0-9]+" "$INSTALL_LOG" | head -4
  case "$(cat "$INSTALL_LOG")" in
    *"IXRemoteErrorDomain error 6"*|*"disconnected immediately"*)
      echo "   → TEŞHİS: telefonun EKRANI KİLİTLİ. Kilidi aç ve ekranı açık tut." ;;
    *"NWError error 60"*)
      echo "   → TEŞHİS: cihaz AĞDAN DÜŞTÜ (uyku/Wi-Fi). Uyandır, aynı ağı doğrula." ;;
    *) echo "   → Ham hata yukarıda." ;;
  esac
  rm -f "$INSTALL_LOG"
  exit 1
fi
rm -f "$INSTALL_LOG"

echo "== 4/4 ZORLA YENİDEN BAŞLAT =="
# Eski süreci öldürmeden launch etmek BAYAT binary çalıştırabiliyor —
# memory reçetesinin ("build/kur/ZORLA-YENİDEN-BAŞLAT") sebebi budur.
xcrun devicectl device process terminate --device "$DEVICE" --bundle-id "$BUNDLE" 2>/dev/null || true
sleep 1
if xcrun devicectl device process launch --device "$DEVICE" --terminate-existing "$BUNDLE" > /dev/null 2>&1; then
  echo "== CİHAZ DEPLOY OK — build $CONFIG telefonda çalışıyor =="
else
  echo "⚠ Kurulum BAŞARILI ama başlatma düştü — uygulamayı telefondan aç."
  exit 1
fi
