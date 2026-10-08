#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# AÇILIŞ TAKILMASI ÖLÇÜMÜ — simülatörde ÖNCE/SONRA farkı (sk-acilis-perf, 2026-10-03)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/acilis-olc.sh <app.app> <çıkış-klasörü> <etiket> [koşu=3] [saniye=45]
#
# Her koşu: uygulamayı kapat → `xctrace record` (Time Profiler + Hangs,
# microhang ≥ 250 ms) uygulamayı KENDİSİ başlatır (argümansız açılış =
# oyuncunun yolu: splash → Fun › Terminal) → `<çıkış>/<etiket>-<n>.trace`.
# Sonunda `acilis-trace-oku.py` hepsini okur.
#
# 🔴 Simülatör sayısı Mac'in sayısıdır, cihaz kapısı değildir (bkz.
#   `scripts/kabuk-perf.sh` başlığı). Buradan yalnız aynı sim'de aynı
#   yolda ÖNCE ↔ SONRA farkı okunur. Cihaz yarısı Reader'ın (Ö0).
# 🔴 Dış sınır: `xctrace record --time-limit` süre dolunca asılı kalabiliyor
#   (itemterm dersi, 3 sa 24 dk). Her koşu `perl alarm` ile süre+60 s'de kesilir.
# 🔴 Instruments koşarken başka build koşulmaz (yük ms/s'yi değiştirir);
#   `uptime` her koşunun başında dosyaya yazılır.
# ═══════════════════════════════════════════════════════════════════════════
set -uo pipefail
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
APP="${1:?app.app yolu}"; OUT="${2:?çıkış klasörü}"; ETIKET="${3:?etiket}"
KOSU="${4:-3}"; SURE="${5:-45}"
SIM="${CHW_SIM:?CHW_SIM=<udid> gerekli}"
mkdir -p "$OUT"

xcrun simctl boot "$SIM" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$SIM" -b >/dev/null 2>&1
xcrun simctl install "$SIM" "$APP" || { echo "🔴 kurulum düştü"; exit 1; }
SURUM=$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' "$APP/Info.plist" 2>/dev/null || echo "?")
echo "sim $SIM · app $(basename "$APP") build $SURUM · $KOSU koşu × $SURE s" | tee "$OUT/$ETIKET.log"

for i in $(seq 1 "$KOSU"); do
  IZ="$OUT/$ETIKET-$i.trace"
  rm -rf "$IZ"
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1
  sleep 3
  echo "── koşu $i · $(uptime | sed 's/.*load/load/')" | tee -a "$OUT/$ETIKET.log"
  perl -e 'alarm shift; exec @ARGV' $((SURE + 60)) \
    xcrun xctrace record --template 'Time Profiler' --device "$SIM" \
      --time-limit "${SURE}s" --output "$IZ" --launch -- "$B" \
      >> "$OUT/$ETIKET.log" 2>&1
  KOD=$?
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1
  if [ ! -d "$IZ" ]; then
    echo "🔴 koşu $i: iz yok (xctrace çıkış $KOD) — ÖLÇÜLEMEDİ" | tee -a "$OUT/$ETIKET.log"
  fi
done

python3 "$(dirname "$0")/acilis-trace-oku.py" "$OUT"/"$ETIKET"-*.trace | tee -a "$OUT/$ETIKET.log"
