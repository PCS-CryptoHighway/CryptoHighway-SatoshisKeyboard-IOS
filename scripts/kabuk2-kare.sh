#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# KABUK 2 KARESİ — I4-K2 yüzeyleri × dil (2026-10-02)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/kabuk2-kare.sh karne/kabuk2
#   CHW_DILLER="en tr" CHW_TEMA=default CHW_SIM=<udid> bash scripts/kabuk2-kare.sh <klasör>
#
# `scripts/m3-kok-kare.sh`in kardeşi: aynı `-kabukProbe` yolu (oturumsuz kök,
# sahte veri yok). Dünya içinde açılan çipler `-sk_yol` ile GERÇEK seçimle
# (`SKKokKabuk.yolArgumaniyla` → `SKRayKoku.cip` + `cipSec`), itilenler
# `SKYol.yurut` ile; çekmece `-sk_cekmece` kapısıyla açık doğar. Dil uygulamanın
# KENDİ anahtarıyla (`-app_language`, `sim-probe.sh` dersi: `-AppleLanguages`
# yanlış kaldıraç). Çıktı: `<klasör>/<ad>-<dil>.png`. Envanter/Boards/Alerts
# iskeletini dolduran dilimler (I3-c · M3-Boards · SK·AI) "sonra" karesini
# aynı betikle çeker.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
BEKLE=${CHW_BEKLE:-9}
DILLER=${CHW_DILLER:-en tr}
TEMA=${CHW_TEMA:-default}

[ $# -lt 1 ] && { echo "kullanım: CHW_SIM=<udid> bash scripts/kabuk2-kare.sh <çıkış-klasörü>"; exit 1; }
OUT="$1"; mkdir -p "$OUT"
[ -z "${CHW_SIM:-}" ] && { echo "🔴 CHW_SIM verilmedi (paylaşılan simülatörde yanlış cihaza çekmemek için zorunlu)."; exit 1; }
SIM="$CHW_SIM"

xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true

kare() {  # kare <ad> <dil> <ek argümanlar...>
  local AD="$1" DIL="$2"; shift 2
  local ARGS=(-kabukProbe -seedProbeDefaults -noPushPrompt -noAchievementPop
              -noAutoDailyReturn -sk_tema "$TEMA" -sk_kabuk sk -app_language "$DIL" "$@")
  xcrun simctl launch "$SIM" "$B" "${ARGS[@]}" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$AD-$DIL.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   $AD-$DIL → $OUT/$AD-$DIL.png"
}

for L in $DILLER; do
  kare cekmece       "$L" -sk_dunya terminal -sk_pil terminal:fun -sk_cekmece
  kare keyboard      "$L" -sk_dunya keyboard -sk_pil keyboard:workshop
  kare signal        "$L" -sk_dunya signal   -sk_pil signal:signals
  kare signalBoard   "$L" -sk_dunya signal   -sk_pil signal:signals -sk_yol skSinyalTahtasi
  kare alerts        "$L" -sk_dunya signal   -sk_pil signal:signals -sk_yol skUyarilar
  kare liveFlow      "$L" -sk_dunya signal   -sk_pil signal:ai      -sk_yol skAkis
  kare tokenReport   "$L" -sk_dunya signal   -sk_pil signal:ai      -sk_yol skJeton
  kare boards        "$L" -sk_dunya terminal -sk_pil terminal:fun   -sk_yol skBoards
  kare train         "$L" -sk_dunya train
  kare pro           "$L" -sk_dunya pro
done
echo "✅ kareler: $OUT"
