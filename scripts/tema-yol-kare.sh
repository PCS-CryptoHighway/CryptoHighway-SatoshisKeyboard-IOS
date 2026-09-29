#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# TEMA × YOL KARESİ — bir CH ekranının üç tema + Classic karesi (M1-E · E-1)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/tema-yol-kare.sh karne/m1e/e1/once fightArena streakHub
#   CHW_SIM=<udid> CHW_TEMALAR="pro simple" bash scripts/tema-yol-kare.sh /tmp/x market
#   CHW_EK="-sk_dunya pro" bash scripts/tema-yol-kare.sh karne/x activity   # dünya İÇİNDE (M1-E · E-2)
#
# CHW_EK: SK karelerine eklenen ham argümanlar (ör. `-sk_dunya pro -sk_pil
# train:lessons`). `-sk_yol` açık dünyanın rayında dünya içinde açılan bir
# çipse kare o yoldan (üst çubuk + ray yerinde, çip seçili); değilse itilir.
#
# NE İŞE YARAR: `kabuk-kare.sh` beş dünyanın KÖKÜNÜ çeker; M1-E tema kapısı
# ise 64 CH ekranının HER BİRİNİ üç temada (Pro · Simple · Focus) ve Classic
# kabuğunda ister (mimari notu §7.6 — Classic diff 0 ya da gerekçeli, G3).
# Bu betik `-sk_yol <SKYol>` argümanıyla (SKKokKabuk, DEBUG) ekranı SK
# kökünden İTER ve her tema için bir kare alır; Classic için aynı ekranı
# `-uiProbe <rota>` ile (MainTabView, DEBUG) açar — Classic rotası yoksa
# Classic kökünün karesi alınır ve dosya adına `-kok` eklenir: "ölçülemedi"
# ile "aynı" ayrışsın.
#
# ⚠ Kareler VERİSİZ kabuktur (`-kabukProbe`, sahte oturum yok, ağa yazma yok):
#   ölçülen şey zemin + rol renkleridir, ekranın işleyişi değil.
# ⚠ Durum çubuğu 9:41'e sabitlenir (piksel-diff gürültüsü; `tema-kare.sh`).
# ⚠ Tema adları `SKTema.rawValue` (pro · simple · focus · default …).
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
BEKLE=${CHW_BEKLE:-11}
TEMALAR=${CHW_TEMALAR:-"pro simple focus"}

[ $# -lt 2 ] && { echo "kullanım: bash scripts/tema-yol-kare.sh <çıkış-klasörü> <SKYol> [SKYol...]"; exit 1; }
OUT="$1"; shift; mkdir -p "$OUT"

if [ -n "${CHW_SIM:-}" ]; then SIM="$CHW_SIM"; else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -z "$SIM" ] && { echo "🔴 booted simülatör YOK."; exit 1; }
fi
echo "== sim: $SIM · temalar: $TEMALAR =="

xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true

# Perde tohumu (iki aşamalı — `tema-kare.sh` gerekçesi)
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
xcrun simctl launch "$SIM" "$B" -seedProbeDefaults -noPushPrompt >/dev/null 2>&1
python3 -c "import time;time.sleep(4)"
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true

# SKYol → Classic `-uiProbe` rotası (MainTabView'daki liste; yoksa boş).
classic_rota() {
  case "$1" in
    inventory)   echo inventory ;;
    settings)    echo settings ;;
    graphicsSettings) echo graphics ;;
    highwayPass) echo highwaypass ;;
    activity)    echo activity ;;
    orders)      echo orderhub ;;
    games)       echo gameshub ;;
    fightArena)  echo dojo ;;
    *)           echo "" ;;
  esac
}

kare() {  # kare <dosya-adı> <ek argümanlar...>
  local AD="$1"; shift
  xcrun simctl launch "$SIM" "$B" -kabukProbe -seedProbeDefaults -noPushPrompt \
    -noAchievementPop -noAutoDailyReturn "$@" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$AD.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   $AD"
}

for YOL in "$@"; do
  for T in $TEMALAR; do
    # shellcheck disable=SC2086
    kare "$YOL-$T" -sk_kabuk sk -sk_tema "$T" ${CHW_EK:-} -sk_yol "$YOL"
  done
  R=$(classic_rota "$YOL")
  if [ -n "$R" ]; then
    kare "$YOL-classic" -sk_kabuk classic -uiProbe "$R"
  else
    kare "$YOL-classic-kok" -sk_kabuk classic
  fi
done
echo "✅ kareler: $OUT"
