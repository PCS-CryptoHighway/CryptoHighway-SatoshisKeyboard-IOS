#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# KABUK PERF ÖRNEĞİ — simülatörde ÖNCE/SONRA farkı (M1-B2, 2026-09-21)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/kabuk-perf.sh <çıkış-klasörü> <saniye>
#
# 🔴 BU BİR KAPI DEĞİL, BİR FARK ÖLÇÜSÜDÜR — VE SINIRI YAZILI.
#   KAPI-1 (min fps ≥ 110 · hitch ≤ 5 ms/s) bir CİHAZ kapısıdır;
#   `karne/perf-taban-2026-08-22/OLCUM.md`nin kendi hükmü:
#   *"Debug/simülatör örnekleri hükümden DÜŞÜLDÜ"*. Simülatör GPU'su Mac'in
#   GPU'sudur, ısınmaz, güç kısmaz ve ProMotion taklidi yapar.
#   Buradan çıkan sayı YALNIZ aynı simülatörde aynı sahnede ÖNCE ve SONRA
#   arasındaki FARKI okumak içindir. Kapının cihaz yarısı Reader'ın.
#
# `CHW_FPS=1` HUD'u açar (`EffectsSettings:277`; tek yönlü, kapatmaz).
# Sahne DURGUN bırakılmaz — durgun ekran her zaman 120 yazar ve hiçbir şey
# kanıtlamaz (`OLCUM.md` reçetesi, adım 6). Dokunuş `simctl`de yok; bu betik
# sahneyi açar ve HUD'u okur, HAREKETİ çağıran verir.
# ═══════════════════════════════════════════════════════════════════════════
set -uo pipefail
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
OUT="${1:-karne/kabuk/perf}"; SURE="${2:-40}"
SIM="${CHW_SIM:-$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)}"
mkdir -p "$OUT"
[ -z "$SIM" ] && { echo "🔴 booted simülatör YOK."; exit 1; }

kos() {  # kos <ad> <kabuk>
  local AD="$1" KABUK="$2"
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1
  SIMCTL_CHILD_CHW_FPS=1 xcrun simctl launch "$SIM" "$B" \
    -kabukProbe -seedProbeDefaults -noPushPrompt -noAchievementPop \
    -noAutoDailyReturn -sk_kabuk "$KABUK" >/dev/null 2>&1
  python3 -c "import time;time.sleep($SURE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$AD.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1
  echo "   $AD ($SURE sn) → $OUT/$AD.png"
}

kos once-classic classic
kos sonra-sk     sk
echo "✅ perf kareleri: $OUT  (HUD kapsülü sağ üstte: <fps> FPS <ms> ms  H <hitch>  min <taban>)"
