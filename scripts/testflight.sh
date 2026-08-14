#!/bin/bash
# CryptoHighway — TestFlight'a TEK KOMUTLA arşivle + imzala + yükle.
#
# ⚠ BİR KEZLİK ELLE ADIM (2026-08-12'de ölçüldü, otomatikleştirilemez):
#
#   `codesign`, **Apple Distribution** anahtarıyla çağrıldığında bu makinede
#   SÜRESİZ ASILIYOR. Ölçüm: tek bir framework'ü Distribution kimliğiyle
#   imzalamak 25+ saniye asılı kaldı; tam `-exportArchive` koşusu 1 SAAT
#   boyunca `Lottie.framework` codesign adımında bekledi ve hiç ilerlemedi.
#   Development kimliği aynı anda sorunsuz çalışıyor (cihaz build'i geçiyor).
#
#   SEBEP: Distribution özel anahtarının keychain ACL'i etkileşimli izin
#   istiyor ("codesign wants to use key ... Allow / Always Allow").
#   Otomatik koşuda o dialogu tıklayacak kimse yok → süresiz bekleme.
#
#   ÇÖZÜM (yalnız BİR KEZ, sonra hep otomatik çalışır) — ikisinden biri:
#     A) Bu script'i KENDİ terminalinden çalıştır; dialog çıkınca
#        **"Always Allow"** tıkla.
#     B) Keychain Access → login → "Apple Distribution: PCS YAZILIM…" →
#        özel anahtar → Get Info → Access Control →
#        "Allow all applications to access this item".
#
#   Parola gerektiren `security set-key-partition-list` yolu BİLEREK
#   kullanılmıyor: asistan parola girmez.
#
# KULLANIM:
#   bash scripts/testflight.sh            # build numarasını otomatik +1 yapar
#   CHW_BUILD=241 bash scripts/testflight.sh
#   CHW_UPLOAD=0 bash scripts/testflight.sh   # yalnız .ipa üret, yükleme yok

set -e
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
cd "$(dirname "$0")/.."
PBX=CryptoHighway.xcodeproj/project.pbxproj
WORK=${CHW_WORK:-$HOME/Library/Developer/Xcode/DerivedData/chw-tf}
mkdir -p "$WORK"

CUR=$(grep -m1 -o "CURRENT_PROJECT_VERSION = [0-9]*" "$PBX" | grep -o "[0-9]*")
BUILD=${CHW_BUILD:-$((CUR + 1))}
if [ "$BUILD" != "$CUR" ]; then
  echo "== build numarası $CUR → $BUILD =="
  /usr/bin/sed -i '' "s/CURRENT_PROJECT_VERSION = $CUR;/CURRENT_PROJECT_VERSION = $BUILD;/g" "$PBX"
fi

ARCHIVE="$WORK/CryptoHighway-$BUILD.xcarchive"
echo "== 1/3 arşiv (Release) =="
xcodebuild -scheme CryptoHighway -configuration Release -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" -allowProvisioningUpdates archive 2>&1 \
  | grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)" | grep -v AssetCatalog

[ -d "$ARCHIVE" ] || { echo "🔴 arşiv üretilmedi"; exit 1; }

DEST=upload
[ "$CHW_UPLOAD" = "0" ] && DEST=export
PLIST="$WORK/Export-$DEST.plist"
cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key><string>app-store-connect</string>
	<key>teamID</key><string>CB27R6K37R</string>
	<key>uploadSymbols</key><true/>
	<key>manageAppVersionAndBuildNumber</key><false/>
	<key>signingStyle</key><string>automatic</string>
	<key>destination</key><string>$DEST</string>
</dict>
</plist>
PL

echo "== 2/3 export ($DEST) =="
echo "   ⏳ Bu adım Distribution kimliğiyle imzalar. 60 sn içinde ilerlemezse"
echo "      keychain izin dialogu bekliyordur — başlıktaki tek-seferlik adımı yap."
# 🔴 2026-08-14 — İKİ DERS, İKİSİ DE BU GECE YAŞANDI:
#
# (1) BU KAPI YALAN SÖYLÜYORDU. Eski hâl `xcodebuild … | tail -6` idi —
#     pipeline'ın exit kodu tail'inkidir, xcodebuild'inki YUTULUR; 3/3 de
#     upload modunda KOŞULSUZ "✅ yüklendi" basıyordu. Export "Failed to
#     Use Accounts" ile düşmüşken build 240 için ✅ basıldı; ASC API'den
#     soruldu, 240 ORADA YOKTU. Kapı artık PIPESTATUS okur ve düşerse durur.
#     (device-deploy.sh'nin "UNavailable" dersiyle aynı sınıf: kontrol,
#      ölçtüğünü sandığı şeyi ölçmüyorsa sessizce "geçti" der.)
#
# (2) "Failed to Use Accounts" = Xcode'un ASC HESAP OTURUMU süresi dolmuş.
#     Kalıcı çözüm: oturuma değil API ANAHTARINA imzalatmak. Gitignore'lu
#     scripts/.asc-auth.env varsa (ASC_KEY_ID + ASC_ISSUER_ID + ASC_KEY_PATH)
#     xcodebuild'e -authenticationKey* bayrakları geçilir — parolasız,
#     oturumsuz, tekrarlanabilir. Dosya yoksa eski hesap-oturumu yolu denenir.
AUTH_ARGS=()
if [ -f "scripts/.asc-auth.env" ]; then
  # shellcheck disable=SC1091
  . scripts/.asc-auth.env
  if [ -n "$ASC_KEY_ID" ] && [ -n "$ASC_ISSUER_ID" ] && [ -f "$ASC_KEY_PATH" ]; then
    AUTH_ARGS=(-authenticationKeyPath "$ASC_KEY_PATH" \
               -authenticationKeyID "$ASC_KEY_ID" \
               -authenticationKeyIssuerID "$ASC_ISSUER_ID")
    echo "   🔑 ASC API anahtarıyla imzalanıyor ($ASC_KEY_ID) — hesap oturumu gerekmez."
  fi
fi
rm -rf "$WORK/out-$BUILD"
set +e
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$PLIST" \
  -exportPath "$WORK/out-$BUILD" -allowProvisioningUpdates "${AUTH_ARGS[@]}" 2>&1 | tail -8
EXPORT_RC=${PIPESTATUS[0]}
set -e

echo "== 3/3 sonuç =="
if [ "$EXPORT_RC" != "0" ]; then
  echo "🔴 EXPORT DÜŞTÜ (exit $EXPORT_RC) — build $BUILD YÜKLENMEDİ."
  echo "   'Failed to Use Accounts' görüyorsan: scripts/.asc-auth.env kur"
  echo "   (ASC_KEY_ID / ASC_ISSUER_ID / ASC_KEY_PATH) ya da Xcode'da hesaba gir."
  exit 1
fi
if [ "$DEST" = "export" ]; then
  IPA=$(find "$WORK/out-$BUILD" -name "*.ipa" | head -1)
  [ -n "$IPA" ] && echo "✅ .ipa hazır: $IPA" || { echo "🔴 .ipa üretilmedi"; exit 1; }
else
  echo "✅ build $BUILD App Store Connect'e yüklendi — TestFlight işlemesi birkaç dakika sürer."
  echo "   (Doğrulamak istersen: ASC API builds listesi — script yalanı bir kez yaşandı.)"
fi
