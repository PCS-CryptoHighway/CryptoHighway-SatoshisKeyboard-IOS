#!/bin/bash
# ─────────────────────────────────────────────
# Unity iOS Export Güncelleme Scripti
# Kullanım: ./update_unity.sh "/path/to/iOS-Export"
# ─────────────────────────────────────────────

set -e

EXPORT_PATH="$1"
PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
XCFW_DEST="$PROJECT_ROOT/CryptoHighway/UnityFramework.xcframework"
DATA_DEST="$PROJECT_ROOT/Unity-iOS-Export/Data"
BUILD_DIR="/tmp/unity-xcfw-build"

# ── 0. Argüman kontrolü ──────────────────────
if [ -z "$EXPORT_PATH" ]; then
    echo "Kullanım: ./update_unity.sh \"/path/to/iOS-Export klasörü\""
    exit 1
fi

if [ ! -d "$EXPORT_PATH" ]; then
    echo "Hata: '$EXPORT_PATH' klasörü bulunamadı."
    exit 1
fi

echo "▶ Export klasörü: $EXPORT_PATH"
echo "▶ Proje:          $PROJECT_ROOT"
echo ""

# ── 1. Karantina kaldır, izinleri düzelt ────
echo "[1/6] Karantina kaldırılıyor..."
xattr -rd com.apple.quarantine "$EXPORT_PATH" 2>/dev/null || true
chmod -R +x "$EXPORT_PATH/Il2CppOutputProject/" 2>/dev/null || true
chmod -R +x "$EXPORT_PATH/Libraries/" 2>/dev/null || true

# ── 2. Device için xcarchive ─────────────────
echo "[2/6] Device build alınıyor (birkaç dakika sürebilir)..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

xcodebuild archive \
    -project "$EXPORT_PATH/Unity-iPhone.xcodeproj" \
    -scheme UnityFramework \
    -configuration Release \
    -destination "generic/platform=iOS" \
    -archivePath "$BUILD_DIR/UnityFramework-iOS.xcarchive" \
    SKIP_INSTALL=NO \
    OTHER_LDFLAGS="-undefined dynamic_lookup" \
    -quiet

echo "  ✓ Device archive hazır"

# ── 3. Simulator stub oluştur ────────────────
echo "[3/6] Simulator stub oluşturuluyor..."
SIM_FW="$BUILD_DIR/SimulatorFramework/UnityFramework.framework"
DEVICE_FW="$BUILD_DIR/UnityFramework-iOS.xcarchive/Products/Library/Frameworks/UnityFramework.framework"

echo "// stub" > /tmp/unitystub.c
xcrun clang \
    -arch arm64 \
    -isysroot "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
    -target arm64-apple-ios17.6-simulator \
    -dynamiclib \
    -install_name "@rpath/UnityFramework.framework/UnityFramework" \
    -o /tmp/UnityFramework-stub \
    /tmp/unitystub.c

mkdir -p "$SIM_FW"
cp /tmp/UnityFramework-stub         "$SIM_FW/UnityFramework"
cp -R "$DEVICE_FW/Headers"          "$SIM_FW/Headers"
cp -R "$DEVICE_FW/Modules"          "$SIM_FW/Modules"
cp    "$DEVICE_FW/Info.plist"       "$SIM_FW/Info.plist"
cp    "$DEVICE_FW/PrivacyInfo.xcprivacy" "$SIM_FW/" 2>/dev/null || true
echo "  ✓ Simulator stub hazır"

# ── 3.5. Framework'leri imzala ─────────────────
echo "[3.5/6] Framework'ler imzalanıyor..."
SIGN_IDENTITY="Apple Distribution: PCS YAZILIM ORGANIZASYON LIMITED SIRKETI (CB27R6K37R)"
codesign --force --sign "$SIGN_IDENTITY" --timestamp "$DEVICE_FW"
codesign --force --sign - --timestamp=none "$SIM_FW"
echo "  ✓ Framework'ler imzalandı"

# ── 4. xcframework oluştur ───────────────────
echo "[4/6] xcframework oluşturuluyor..."
xcodebuild -create-xcframework \
    -framework "$DEVICE_FW" \
    -framework "$SIM_FW" \
    -output "$BUILD_DIR/UnityFramework.xcframework" \
    2>/dev/null
echo "  ✓ xcframework hazır"

# ── 5. Projeye kopyala ───────────────────────
echo "[5/6] Projeye kopyalanıyor..."

# xcframework
rm -rf "$XCFW_DEST"
cp -R "$BUILD_DIR/UnityFramework.xcframework" "$XCFW_DEST"

# Data klasörünü framework'e GÖMMEYİN — Apple'ın TestFlight binary processing'i
# sealed resources nedeniyle code page hash'lerini bozuyor.
# Data, Xcode projesinde ayrı bir folder reference olarak main bundle'a kopyalanıyor
# ve Unity'ye setDataBundleId("com.pcs.cryptohighway") ile gösteriliyor.

# Framework'leri imzala (Data olmadan — sealed resources temiz kalır)
SIGN_IDENTITY="Apple Distribution: PCS YAZILIM ORGANIZASYON LIMITED SIRKETI (CB27R6K37R)"
codesign --force --sign "$SIGN_IDENTITY" --timestamp "$XCFW_DEST/ios-arm64/UnityFramework.framework"
codesign --force --sign "$SIGN_IDENTITY" --timestamp "$XCFW_DEST/ios-arm64-simulator/UnityFramework.framework"
codesign --force --sign "$SIGN_IDENTITY" --timestamp "$XCFW_DEST"
echo "  ✓ xcframework + framework'ler imzalandı"

# Unity-iOS-Export/Data güncelle
rm -rf "$DATA_DEST"
cp -R "$EXPORT_PATH/Data" "$DATA_DEST"

echo "  ✓ Kopyalama tamamlandı"

# ── 5.5. dSYM'i projeye kopyala (TestFlight crash raporları için) ──
DSYM_SRC="$BUILD_DIR/UnityFramework-iOS.xcarchive/dSYMs/UnityFramework.framework.dSYM"
DSYM_DEST="$PROJECT_ROOT/CryptoHighway/UnityFramework.framework.dSYM"
if [ -d "$DSYM_SRC" ]; then
    rm -rf "$DSYM_DEST"
    cp -R "$DSYM_SRC" "$DSYM_DEST"
    echo "  ✓ dSYM kopyalandı"
else
    echo "  ⚠ dSYM bulunamadı: $DSYM_SRC"
fi

# ── 6. DerivedData temizle ───────────────────
echo "[6/6] DerivedData temizleniyor..."
rm -rf ~/Library/Developer/Xcode/DerivedData/CryptoHighway-*
echo "  ✓ DerivedData temizlendi"

echo ""
echo "✅ Tamamlandı! Xcode'da Cmd+Shift+K → Cmd+R yap."
