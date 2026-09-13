#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# TAZELİK KAPISI — kare, DERLENMİŞ kodun kanıtıdır (2026-09-13)
# ═══════════════════════════════════════════════════════════════════════════
#
# 🔴 NİYE VAR: `sim-probe.sh` ve `alt-kare.sh` DERLEMEZ. Yalnız KURULU
#    uygulamayı açar. Yani kaynaktaki bir düzeltme derlenmemişse kare ESKİ
#    ikiliyi gösterir — ve o kare bir düzeltmenin "kanıtı" diye raporlanır.
#    Aracın BAŞARISIZLIĞI başarısıyla AYNI ŞEKLE sahipti: yine "4/4" yazıyor,
#    yine png doğuyor, yine byte sayısı basılıyor. [[feedback_vakum_basari]]
#
#    2026-09-13'te tam bu yaşandı: kahraman kartının seri sayısı düzeltildi,
#    kare yine eski "1 DAY"i gösterdi. Fark yalnız GÖZLE bakınca anlaşıldı —
#    yani kapı bir insana bağlıydı. [[feedback_nobet_sadakati]]
#
# KURAL: kurulu ikilinin tarihi en yeni `.swift` kaynağından ESKİYSE RET.
#        "Derledim sanıyorum" bir ölçüm değildir; dosya sistemi saati ölçümdür.
#
# KULLANIM:  tazelik_kapisi <SIM_UDID> <BUNDLE_ID> <IOS_KOK>
#
# ⚠ BU DOSYA `source` EDİLİR, tek başına koşmaz.

tazelik_kapisi() {
  local sim="$1" bundle="$2" kok="$3"
  local kurulu ikili_yas kaynak_yas fark

  kurulu=$(xcrun simctl get_app_container "$sim" "$bundle" app 2>/dev/null || true)
  if [ -z "$kurulu" ] || [ ! -d "$kurulu" ]; then
    echo "🔴 TAZELİK: '$bundle' bu simülatöre KURULU DEĞİL."
    echo "   Önce derle + kur, sonra kare çek."
    return 1
  fi

  ikili_yas=$(stat -f %m "$kurulu/$(basename "$kurulu" .app)" 2>/dev/null \
              || stat -f %m "$kurulu")
  kaynak_yas=$(find "$kok/CryptoHighway" -name '*.swift' -exec stat -f %m {} + \
               | sort -rn | head -1)

  if [ -n "$kaynak_yas" ] && [ "$kaynak_yas" -gt "$ikili_yas" ]; then
    fark=$(( (kaynak_yas - ikili_yas) / 60 ))
    echo "🔴 TAZELİK: kurulu ikili KAYNAKTAN ESKİ (${fark} dk)."
    echo "   Kare, yazdığın kodun değil ESKİ derlemenin kanıtı olurdu."
    echo "   Reçete:"
    echo "     xcodebuild -scheme CryptoHighway -configuration Debug \\"
    echo "       -sdk iphonesimulator -destination 'platform=iOS Simulator,id=$sim' \\"
    echo "       -derivedDataPath \"\$HOME/Library/Developer/Xcode/DerivedData/chw-sim\" build"
    echo "     xcrun simctl install $sim \\"
    echo "       \"\$HOME/Library/Developer/Xcode/DerivedData/chw-sim/Build/Products/Debug-iphonesimulator/CryptoHighway.app\""
    return 1
  fi

  echo "== tazelik: kurulu ikili kaynaktan YENİ =="
  return 0
}
