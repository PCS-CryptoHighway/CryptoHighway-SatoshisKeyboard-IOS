#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# ÖRS KARESİ — M2 · I3-a Quantum Reforge klavye motoru (2026-09-28)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/ors-kare.sh karne/m2
#   CHW_SIM=<udid> CHW_TEMALAR="pro" bash scripts/ors-kare.sh /tmp/x
#
# NE ÇEKER (tema başına):  karne/m2/ors-{ch,sk,verify}-<tema>.png
#   · ch      → `-kabukProbe -sk_yol quantumForge`   CH örsü (kancasız: aynen)
#   · sk      → `-kabukProbe -sk_ors sk`             SK paneli (seçici · merdiven · FAIRNESS · log)
#   · verify  → `-kabukProbe -sk_ors verify`         FAIRNESS ikinci katmanı açık
# + Classic karşılaştırması: ors-ch-classic-<tema>.png (`-sk_kabuk classic`).
#
# Kabuk probe'u OTURUMSUZDUR (`AppCoordinator.kabukProbu`): SK servisi
# "Sign in to see your keyboards." / OFFLINE hâlini çizer — her şey gerçek
# kuralının dürüst boş hâli. Canlı klavye karesi, kimlikli oturum + S2-b
# sunucusu (3022) ister; o kare elle denemede alınır (DURUM'a yazılır).
#
# Durum çubuğu sabitlenir (9:41); iki aşamalı perde tohumu (tema-kare.sh notu).
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
BEKLE=${CHW_BEKLE:-12}
TEMALAR=${CHW_TEMALAR:-"pro simple focus"}

OUT="${1:-karne/m2}"
mkdir -p "$OUT"

if [ -n "${CHW_SIM:-}" ]; then
  SIM="$CHW_SIM"
else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -z "$SIM" ] && { echo "🔴 booted simülatör YOK. CHW_SIM=<udid> ver."; exit 1; }
fi
echo "== sim: $SIM · temalar: $TEMALAR · çıkış: $OUT =="

xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true

xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
xcrun simctl launch "$SIM" "$B" -seedProbeDefaults -noPushPrompt >/dev/null 2>&1
python3 -c "import time;time.sleep(4)"
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true

kare() { # <dosya> <argümanlar…>
  local dosya="$1"; shift
  xcrun simctl launch "$SIM" "$B" -seedProbeDefaults -noPushPrompt -noAchievementPop "$@" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$dosya" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   → $OUT/$dosya"
}

for T in $TEMALAR; do
  kare "ors-ch-$T.png"      -kabukProbe -sk_kabuk sk -sk_tema "$T" -sk_yol quantumForge
  kare "ors-sk-$T.png"      -kabukProbe -sk_kabuk sk -sk_tema "$T" -sk_ors sk
  kare "ors-verify-$T.png"  -kabukProbe -sk_kabuk sk -sk_tema "$T" -sk_ors verify
done
kare "ors-ch-classic-pro.png" -kabukProbe -sk_kabuk classic -sk_tema pro -uiProbe forge   # Classic kökü SKYol bilmez; CH rotası
