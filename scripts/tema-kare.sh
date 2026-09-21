#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# TEMA KARESİ — oturum GEREKTİRMEYEN kare çekici (M1-B1, 2026-09-21)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/tema-kare.sh karne/tema/pro start signIn
#   CHW_TEMA=default bash scripts/tema-kare.sh karne/tema/default start
#   CHW_SIM=<udid> CHW_TEMA=simple bash scripts/tema-kare.sh /tmp/x start
#
# NE İŞE YARAR: `scripts/sim-probe.sh` kimlik ARKASINDAKİ yüzeylerin
# karesini çeker ve bunun için Firebase custom token ister
# (`Server/scripts/mint-sim-token.sh` → `secrets/firebase-admin-key.json`).
# 2.0 inşaatında o dosyayı OKUMAK bu oturumun kendi izin kapısıyla yasaktır
# (`.claude/settings.json`in `secrets/` yasağı). Yani token'lı yol bu hatta
# kapalı.
#
# ⚠ Anayasa GEREK numarası bilerek YAZILMADI: `anayasa_kapi_kaydi_guard` bir
#   dosyada GEREK id'si görünce o dosyayı O KURALIN KAPISI sayar. İlk yazımda
#   numara vardı ve nöbet bu betiği bir izin kapısı sandı (2026-09-21, ölçüldü).
#   Bir kaynak göstermek, kapı olmak değildir.
#
# Bu betik AUTH ZİNCİRİNİN 13 rotasını kullanır (`-authProbe`, DEBUG-only,
# `AppCoordinator:startAuthFlow`): oturum GEREKMEZ, çünkü o ekranlar zaten
# oturum AÇILMADAN önce görünür. Token katmanının Pro ↔ Default ↔ Simple
# karşılaştırması bu rotalarla ölçüldü.
#
# ⚠ SINIR (bilerek yazılı): bu rotalar oyunun İÇİNE bakmaz. Activity,
#   Terminal, Pro gibi yüzeylerin karesi hâlâ oturum ister; onların karnesi
#   M1-B5'te, Reader'ın vereceği yolla alınır. "Kimlik arkası ölçülemedi"
#   demek, "değişmedi" demekten farklıdır.
#
# ── ÜÇ KALDIRAÇ ────────────────────────────────────────────────────────────
#  1. `-seedProbeDefaults`  ilk-açılış perdelerini (disclaimer + carousel +
#                           coachmark) "görüldü" işaretler. İKİ AŞAMALI:
#                           tohum koşusu + terminate, sonra ölçüm koşusu —
#                           tek aşamada perde yine çıkar (o dosyanın notu).
#  2. `-authProbe <rota>`   auth zincirinin ekranını açar.
#  3. `-sk_tema <ad>`       temayı UYGULAR. `UserDefaults`un ARGÜMAN ALANI
#                           kalıcı alanı yener; uygulama kodunda dal yok.
#                           Uygulandığı DEBUG izinden okunur: `[tema] …`.
#
# ── DURUM ÇUBUĞU SABİTLENİR ────────────────────────────────────────────────
# Saat rakamı değişince piksel-diff kendi gürültüsünü ölçer (bu deponun
# kayıtlı dersi: B0 kapısı ilk koşusunda 23:22→23:23 yüzünden RET vermişti).
# Apple'ın kendi sabiti 9:41 + dolu pil + tam çubuk.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
B=com.pcs.cryptohighway
BEKLE=${CHW_BEKLE:-13}      # ekranın oturması için (geçiş + ilk çizim)

if [ $# -lt 2 ]; then
  echo "kullanım: bash scripts/tema-kare.sh <çıkış-klasörü> <rota> [rota...]"
  echo "  rota: start signIn createAccount createUsername forgotPassword"
  echo "        guestEntry createName createPassword avatarSelection"
  echo "        verifyEmail forgotPasswordVerify resetPassword resetPasswordSuccess"
  exit 1
fi

OUT="$1"; shift
mkdir -p "$OUT"

if [ -n "${CHW_SIM:-}" ]; then
  SIM="$CHW_SIM"
else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -z "$SIM" ] && { echo "🔴 booted simülatör YOK. Bir tane aç ya da CHW_SIM=<udid> ver."; exit 1; }
fi
echo "== sim: $SIM · tema: ${CHW_TEMA:-<varsayılan>} =="

xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true

# 1/2 perde tohumu (iki aşamalı)
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
xcrun simctl launch "$SIM" "$B" -seedProbeDefaults -noPushPrompt >/dev/null 2>&1
python3 -c "import time;time.sleep(4)"
xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true

# 2/2 rota başına tek koşu
for R in "$@"; do
  ARGS=(-seedProbeDefaults -noPushPrompt -noAchievementPop -authProbe "$R")
  [ -n "${CHW_TEMA:-}" ] && ARGS+=(-sk_tema "${CHW_TEMA}")
  xcrun simctl launch "$SIM" "$B" "${ARGS[@]}" >/dev/null 2>&1
  python3 -c "import time;time.sleep($BEKLE)"
  xcrun simctl io "$SIM" screenshot --type=png "$OUT/$R.png" >/dev/null 2>&1
  xcrun simctl terminate "$SIM" "$B" >/dev/null 2>&1 || true
  echo "   $R → $OUT/$R.png"
done
