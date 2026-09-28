#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# M3 KÖK KARESİ — on M3 yüzeyinin kökü × tema (I4-K, 2026-09-28)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/m3-kok-kare.sh karne/m3/kabuk
#   CHW_TEMALAR="default simple focus" CHW_SIM=<udid> bash scripts/m3-kok-kare.sh <klasör>
#
# `scripts/kabuk-kare.sh`in kardeşi: aynı `-kabukProbe` yolu (oturumsuz kök,
# sahte veri yok). Dokuz yüzey `-sk_yol <SKYol>` ile GERÇEK `SKYol.yurut`
# çağrısıyla itilir (çipin dokunuşta koşturduğu kod); LEGEND rayın kökü
# olduğu için `-sk_dunya keyboard -sk_pil keyboard:legend` ile açılır.
# Çıktı: `<klasör>/<yol>-<tema>.png`. I4-A/B/C/D aynı betikle kendi
# yüzeylerinin "sonra" karesini çeker.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
BEKLE=${CHW_BEKLE:-9}
TEMALAR=${CHW_TEMALAR:-default}

[ $# -lt 1 ] && { echo "kullanım: CHW_SIM=<udid> bash scripts/m3-kok-kare.sh <çıkış-klasörü>"; exit 1; }
OUT="$1"; mkdir -p "$OUT"
[ -z "${CHW_SIM:-}" ] && { echo "🔴 CHW_SIM verilmedi (paylaşılan simülatörde yanlış cihaza çekmemek için zorunlu)."; exit 1; }
SIM="$CHW_SIM"

xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
xcrun simctl launch "$SIM" "$B" -seedProbeDefaults -noPushPrompt >/dev/null 2>&1
python3 -c "import time;time.sleep(4)"
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true

kare() {  # kare <ad> <tema> <ek argümanlar...>
  local AD="$1" TEMA="$2"; shift 2
  local ARGS=(-kabukProbe -seedProbeDefaults -noPushPrompt -noAchievementPop
              -noAutoDailyReturn -sk_tema "$TEMA" -sk_kabuk sk "$@")
  xcrun simctl launch "$SIM" "$B" "${ARGS[@]}" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$AD-$TEMA.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   $AD-$TEMA → $OUT/$AD-$TEMA.png"
}

for T in $TEMALAR; do
  kare arcade          "$T" -sk_dunya terminal -sk_pil terminal:fun     -sk_yol arcade
  kare events          "$T" -sk_dunya terminal -sk_pil terminal:fun     -sk_yol events
  kare manipulation    "$T" -sk_dunya terminal -sk_pil terminal:fun     -sk_yol manipulation
  kare tokenLaunch     "$T" -sk_dunya terminal -sk_pil terminal:fun     -sk_yol tokenLaunch
  kare legend          "$T" -sk_dunya keyboard -sk_pil keyboard:legend
  kare council         "$T" -sk_dunya keyboard -sk_pil keyboard:legend  -sk_yol council
  kare vote            "$T" -sk_dunya keyboard -sk_pil keyboard:legend  -sk_yol vote
  kare hallOfChampions "$T" -sk_dunya keyboard -sk_pil keyboard:legend  -sk_yol hallOfChampions
  kare transparency    "$T" -sk_dunya pro                                -sk_yol transparency
  kare inviteGift      "$T" -sk_dunya pro                                -sk_yol inviteGift
done
echo "✅ kareler: $OUT"
