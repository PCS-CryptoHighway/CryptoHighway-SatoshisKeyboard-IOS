#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# ACTIVITY KARNESİ — M1-B5 (2026-09-22)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/activity-kare.sh karne/b5
#   CHW_SIM=<udid> bash scripts/activity-kare.sh /tmp/x
#
# NE ÜRETİR: Reader'ın istediği üç karenin ikisini bu Mac üretir —
#   (1) `sk-activity`      SK kabuğunun İÇİNDE Activity, site renkleriyle
#   (2) `classic-activity` Classic kabuğunda Activity, bugünkü renkleriyle
# Üçüncüsü (App Store 1.3) bu Mac'te ÜRETİLEMEZ ve sebebi `IOS/DURUM.md`de
# yazılı: 1.3 ikilisi burada yok, kare kapıları (`-kabukProbe` · `-sk_yol`)
# 1.3'ün kaynağında YOK. Yerine ölçüm konuyor: Activity yüzeyinin 1.3 canlı
# hattına (`eski/inis/gorsel-1`) göre diff'i.
#
# ⚠ SK KARESİNDE RAY YOKTUR VE BU BİR EKSİK DEĞİL BİR KARARDIR: h.44
#   (§0.4, KAPANDI) — *"ray derinlik ekranlarında durmaz"*. Activity SK'de bir
#   dünya kökü değil, çekmeceden itilen bir CH ekranıdır; kendi başlığını
#   (`HeaderView`) taşır. M1-E'de yeniden bakılacak.
#
# ⚠ DURUM ÇUBUĞU SABİTLENİR (9:41) — gerekçe `tema-kare.sh` başlığında.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
# Kare kapısı kökü kurduktan 1,5 sn SONRA itiyor (`SKKokKabuk.yolGecikmesi`);
# bekleme onu KAPSAMALI, yoksa kare itişten önce alınır.
BEKLE=${CHW_BEKLE:-12}

[ $# -lt 1 ] && { echo "kullanım: bash scripts/activity-kare.sh <çıkış-klasörü>"; exit 1; }
OUT="$1"; mkdir -p "$OUT"

if [ -n "${CHW_SIM:-}" ]; then SIM="$CHW_SIM"; else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -z "$SIM" ] && { echo "🔴 booted simülatör YOK."; exit 1; }
fi
echo "== sim: $SIM =="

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
              -noAutoDailyReturn "$@")
  xcrun simctl launch "$SIM" "$B" "${ARGS[@]}" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$AD.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   $AD → $OUT/$AD.png"
}

# (1) SK kabuğu · site renkleri (Default tema — §0.3: lansmanda Default+Simple)
kare sk-activity      -sk_tema default -sk_kabuk sk -sk_dunya terminal -sk_yol activity
# (2) Classic kabuk · bugünkü renkler (Pro teması = bugünkü CH görünümü)
kare classic-activity -sk_tema pro     -sk_kabuk classic
# (3) SK kabuğu · Pro teması — "değişen yalnız renk" iddiasının kontrolü:
#     aynı kabuk, aynı ekran, bugünkü palet.
kare sk-activity-pro  -sk_tema pro     -sk_kabuk sk -sk_dunya terminal -sk_yol activity
# (4) SK kabuğu · Simple teması (§0.3: ikinci lansman teması)
kare sk-activity-simple -sk_tema simple -sk_kabuk sk -sk_dunya terminal -sk_yol activity

echo "✅ kareler: $OUT"
