#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# KABUK KARESİ — beş dünya × pil tarafı (M1-B2, 2026-09-21)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/kabuk-kare.sh karne/kabuk
#   CHW_SIM=<udid> CHW_TEMA=pro bash scripts/kabuk-kare.sh /tmp/x
#
# NE İŞE YARAR: `scripts/tema-kare.sh` yalnız AUTH zincirini çekebiliyor
# (o dosyanın kendi sınırı: *"bu rotalar oyunun İÇİNE bakmaz"*), çünkü kök
# kabuk oturumun ARKASINDA: `AppCoordinator.startMainFlow()` yalnız
# `SessionManager.phase == .signedIn` olunca koşuyor ve `sim-probe.sh`ın
# token yolu bu oturumda kapalı (`secrets/` izin yasağı).
#
# `-kabukProbe` (DEBUG-only, Reader onayı 2026-09-21 · h.51) kökü oturum
# BEKLEMEDEN kurar. Sahte oturum yok, ağa yazma yok, sahte veri yok:
# ViewModel'ler boş doğar, bakiye `-`, seri `DAY ONE` gösterir.
#
# ⚠ ÖLÇÜLEN ŞEY KABUKTUR. Gövdeler VERİSİZ; bu kareler "Pro ekranı doğru
#   çalışıyor" DEMEZ, "kabuk şöyle görünüyor" der. Gövdenin karnesi M1-B5'te.
#
# ⚠ DURUM ÇUBUĞU SABİTLENİR (9:41) — saat rakamı piksel-diff'in kendi
#   gürültüsünü üretir; emsal ve gerekçe `tema-kare.sh` başlığında.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
BEKLE=${CHW_BEKLE:-9}

[ $# -lt 1 ] && { echo "kullanım: bash scripts/kabuk-kare.sh <çıkış-klasörü>"; exit 1; }
OUT="$1"; mkdir -p "$OUT"

if [ -n "${CHW_SIM:-}" ]; then SIM="$CHW_SIM"; else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -z "$SIM" ] && { echo "🔴 booted simülatör YOK."; exit 1; }
fi
echo "== sim: $SIM · tema: ${CHW_TEMA:-pro} =="

xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true

# Perde tohumu (iki aşamalı — tek aşamada disclaimer yine çıkar)
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
xcrun simctl launch "$SIM" "$B" -seedProbeDefaults -noPushPrompt >/dev/null 2>&1
python3 -c "import time;time.sleep(4)"
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true

kare() {  # kare <ad> <ek argümanlar...>
  local AD="$1"; shift
  local ARGS=(-kabukProbe -seedProbeDefaults -noPushPrompt -noAchievementPop
              -noAutoDailyReturn -sk_tema "${CHW_TEMA:-pro}" "$@")
  xcrun simctl launch "$SIM" "$B" "${ARGS[@]}" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$AD.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   $AD → $OUT/$AD.png"
}

# Beş dünya × pil tarafı — on kare (Pro'nun rayı coin'e göre değişmez,
# ama pil GÖRÜNÜR: üç coin ayrı kare).
kare sk-terminal-fun      -sk_kabuk sk -sk_dunya terminal -sk_pil terminal:fun
kare sk-terminal-ranked   -sk_kabuk sk -sk_dunya terminal -sk_pil terminal:ranked
kare sk-train-lessons     -sk_kabuk sk -sk_dunya train    -sk_pil train:lessons
kare sk-train-dojo        -sk_kabuk sk -sk_dunya train    -sk_pil train:dojo
kare sk-keyboard-workshop -sk_kabuk sk -sk_dunya keyboard -sk_pil keyboard:workshop
kare sk-keyboard-legend   -sk_kabuk sk -sk_dunya keyboard -sk_pil keyboard:legend
kare sk-signal-signals    -sk_kabuk sk -sk_dunya signal   -sk_pil signal:signals
kare sk-signal-ai         -sk_kabuk sk -sk_dunya signal   -sk_pil signal:ai
kare sk-pro               -sk_kabuk sk -sk_dunya pro

# Classic — "değişmemiş" iddiasının GÖRSEL yarısı (diff yarısı `git diff`).
kare classic              -sk_kabuk classic

echo "✅ kareler: $OUT"
