#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# KAYDIRMA / DOKUNMA ÖLÇÜMÜ — XCUITest + Time Profiler/Hangs (Blok 219, 2026-10-15)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/kaydirma-olc.sh <xctestrun> <çıkış-klasörü> <etiket>
#
# `Kaydirma219Olcum/testKaydirma{EN,TR}` (gerçek dokunuş ve sürükleme) her
# dil için ayrı koşar; test uygulamayı açınca `xctrace record --attach <pid>`
# (Time Profiler + Hangs) o sürece bağlanır (--all-processes simde bütün
# Mac'i kaydeder). Test bitince kayıt kendi PID'iyle (SIGINT) durdurulur;
# `kaydirma-trace-oku.py` izi testin `=== KAYDIRMA219 …` damgalarıyla
# adımlara böler.
#
# 🔴 Hitch (kare kaçırma) simülatörde ÖLÇÜLEMEZ: Hitches instrument'ı yalnız
#   cihazda. Buradan çıkan: hang (≥ 250 ms) sayısı + ana thread ms/s + en
#   uzun blok. Simülatör Mac'in sayısıdır; cihaz yarısı Reader'ın.
# 🔴 Yük kapısı: 1 dk load < 40 ve xcodebuild < 3 olmadan başlamaz.
# ═══════════════════════════════════════════════════════════════════════════
set -uo pipefail
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
XTR="${1:?xctestrun yolu}"; OUT="${2:?çıkış klasörü}"; ETIKET="${3:?etiket}"
SIM="${CHW_SIM:?CHW_SIM=<udid> gerekli}"
mkdir -p "$OUT/kare"
LOG="$OUT/$ETIKET.log"

# Blok 263 dersi: kapı yalnız başta değil HER DİL öncesi (EN koşusu load
# 181'de çöktü: XCUITest ilk sürüklemede düştü, 308 s). Üst sınır 90 dk;
# aşarsa "ÖLÇÜLEMEDİ (load X)" yazılır ve o dil atlanır.
yuk_kapisi() {
  local i; for i in $(seq 1 90); do
    L=$(sysctl -n vm.loadavg | awk '{print int($2)}'); X=$(pgrep -x xcodebuild | wc -l | tr -d ' ')
    [ "$L" -lt 40 ] && [ "$X" -lt 3 ] && return 0
    echo "yük kapısı: load=$L xcodebuild=$X — 60 s" ; sleep 60
  done
  return 1
}
yuk_kapisi || { echo "🔴 yük kapısı 90 dk açılmadı — ÖLÇÜLEMEDİ (load $L)"; exit 1; }

xcrun simctl boot "$SIM" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$SIM" -b >/dev/null 2>&1
echo "sim $SIM · başla $(date +%T) · $(uptime | sed 's/.*load/load/')" | tee "$LOG"

uygulama_pid() {
  xcrun simctl spawn "$SIM" launchctl list 2>/dev/null | awk '/UIKitApplication:com\.pcs\.cryptohighway\[/ && $1 ~ /^[0-9]+$/ {print $1; exit}'
}

for DIL in EN TR; do
  IZ="$OUT/$ETIKET-$DIL.trace"; rm -rf "$IZ"
  yuk_kapisi || { echo "🔴 $DIL: yük kapısı 90 dk açılmadı — ÖLÇÜLEMEDİ (load $L)" | tee -a "$LOG"; continue; }
  xcrun simctl terminate "$SIM" com.pcs.cryptohighway >/dev/null 2>&1
  TEST_RUNNER_SK_KARE_DIZIN="$OUT/kare" perl -e 'alarm 1400; exec @ARGV' \
    xcodebuild test-without-building -xctestrun "$XTR" -destination "id=$SIM" \
    -only-testing:CryptoHighwayUITests/Kaydirma219Olcum/testKaydirma$DIL > "$OUT/$ETIKET-$DIL-test.log" 2>&1 &
  TPID=$!
  # Uygulama açılır açılmaz (test 20 s kökü bekler) PID'ine bağlan.
  APID=""; for _ in $(seq 1 180); do APID=$(uygulama_pid); [ -n "$APID" ] && break; sleep 1; done
  if [ -z "$APID" ]; then
    echo "🔴 $DIL: uygulama PID'i yok — ÖLÇÜLEMEDİ" | tee -a "$LOG"; wait "$TPID"; continue
  fi
  xcrun xctrace record --template 'Time Profiler' --device "$SIM" --attach "$APID" \
    --time-limit 1200s --output "$IZ" >> "$LOG" 2>&1 &
  XPID=$!
  echo "── $DIL · uygulama pid $APID · xctrace pid $XPID · test pid $TPID · $(uptime | sed 's/.*load/load/')" | tee -a "$LOG"
  wait "$TPID"; echo "$DIL test çıkış $? · $(date +%T) · $(uptime | sed 's/.*load/load/')" | tee -a "$LOG"
  kill -INT "$XPID" 2>/dev/null
  for _ in $(seq 1 120); do kill -0 "$XPID" 2>/dev/null || break; sleep 1; done
  if kill -0 "$XPID" 2>/dev/null; then
    echo "🔴 $DIL xctrace SIGINT'e 120 s'de yanıt vermedi — KILL (kendi pid $XPID); iz eksik olabilir" | tee -a "$LOG"
    kill -KILL "$XPID" 2>/dev/null
  fi
  wait "$XPID"
  echo "$DIL xctrace çıkış $? · iz $( [ -d "$IZ" ] && echo var || echo 'YOK — ÖLÇÜLEMEDİ')" | tee -a "$LOG"
  grep '=== KAYDIRMA219' "$OUT/$ETIKET-$DIL-test.log" > "$OUT/$ETIKET-$DIL-damga.txt"
  grep -E 'Test Case .*(passed|failed)' "$OUT/$ETIKET-$DIL-test.log" | tee -a "$LOG"
done

for DIL in EN TR; do
  [ -d "$OUT/$ETIKET-$DIL.trace" ] && python3 "$(dirname "$0")/kaydirma-trace-oku.py" "$OUT/$ETIKET-$DIL.trace" "$OUT/$ETIKET-$DIL-damga.txt" | tee -a "$LOG"
done
