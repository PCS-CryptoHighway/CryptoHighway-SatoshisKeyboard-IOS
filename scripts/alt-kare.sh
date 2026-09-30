#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# ALT KARE — EKRANIN DİBİNİ ÇEKER (2026-09-12)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/alt-kare.sh dayledger            → karne/probe/dayledger-alt.png
#   bash scripts/alt-kare.sh wallet daily caravan → üç ekranın dibi
#   CHW_SIM=<udid> bash scripts/alt-kare.sh store
#
# ═══ NİYE VAR — BİR GÜNDE DÖRT KEZ AYNI KUSUR ══════════════════════════════
# `sim-probe.sh` ekranın ÜSTÜNÜ çeker. Ama bugünün en sık kusuru ekranın
# DİBİNDEYDİ ve üst kare onu HİÇ göstermiyor:
#
#   · GÜN DEFTERİ  — kapanış paragrafı yüzen sekme şeridinin arkasında
#   · KAYIT SALONU — aynı
#   · CÜZDAN       — eşya kartı ("16.861 Items") şeridin arkasında
#   · GÜNLÜK GÖREV — 🔴 GÜNÜN ANA DÜĞMESİ ("Take Today's Position") şeridin
#                    arkasında; yani BİRİNCİL EYLEM görünmüyordu
#
# Dördü de elle yazılmış AYRI bir pay taşıyordu (32 · 40 · 70 · 70) ve dördü
# de yetmiyordu. Ölçü artık tek yerde: `AltSeritAcikligi.pay`.
#
# ⚠ ÜST KARE KANIT DEĞİLDİR — YARIM KANITTIR. Bir okuma yüzeyi "indi"
#   sayılmadan önce hem üstü hem DİBİ görülür. Bu betik o ikinci yarıyı
#   ucuzlatır; ucuz olmayan ölçüm yapılmayan ölçümdür.
#
# ═══ NASIL ÇALIŞIR ═════════════════════════════════════════════════════════
# `-probeScroll -1` ile kaydırıcı DİBE alınır (ProbeGestures, DEBUG-only),
# 18 sn beklenir (soğuk açılış + sunucu verisi), kare `<rota>-alt.png` olur.
#
# 🔴 TEMBEL LİSTEDE DİP KARESİ BOŞLUĞA DÜŞEBİLİR — ölçüldü (2026-09-12,
#   `inventory`): `-probeScroll -1` `LazyVGrid`in TAHMİNİ içerik boyunu
#   kullanır ve gerçek içeriğin ÖTESİNE geçebilir. Çıkan kare kapkara olur ve
#   "envanter boş" gibi görünür — oysa üst kare 29 Primal Ancient satırı
#   gösteriyordu. ⇒ Dip karesi BOŞ çıktıysa ÖNCE üst kareyi çek; aracın
#   başarısızlığı bir BULGU gibi görünmemelidir.
#
# ⚠ `[probe] scroll … → SCROLLVIEW YOK` satırı TEK BAŞINA KANIT DEĞİLDİR:
#   *"şu anda kaydırılabilir bir alan yok"* demektir. İçerik ekrandan kısaysa
#   scroll view VARDIR ama kaydırılmaz (ölçüldü: kervan = kodda gerçekten
#   yoktu · cüzdan = kodda vardı, kusur alt paydı). Hükmü kod + kare birlikte
#   verir.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

KOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE=com.pcs.cryptohighway
: "${DEVELOPER_DIR:=/Applications/Xcode.app/Contents/Developer}"
export DEVELOPER_DIR

if [ "$#" -eq 0 ]; then
  echo "kullanım: bash scripts/alt-kare.sh <rota> [rota…]"; exit 2
fi

if [ -n "${CHW_SIM:-}" ]; then
  SIM="$CHW_SIM"
else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -n "$SIM" ] || { echo "🔴 booted simülatör YOK. CHW_SIM=<udid> ver."; exit 1; }
fi

# TAZELİK KAPISI — bu betik de DERLEMEZ; kare eski ikiliyi gösterebilirdi.
# shellcheck source=scripts/tazelik-kapisi.sh
. "$KOK/scripts/tazelik-kapisi.sh"
tazelik_kapisi "$SIM" "$BUNDLE" "$KOK" || exit 1

# CHW_OTURUM=sim · CHW_KABUK=<mod> — `sim-probe.sh` ile aynı iki seçenek
# (gerekçe orada): simülatörün mevcut oturumu, token yok; varsayılan yol aynı.
OTURUM_ARG=()
KABUK_ARG=()
[ -n "${CHW_KABUK:-}" ] && KABUK_ARG=(-sk_kabuk "$CHW_KABUK")
if [ "${CHW_OTURUM:-}" != "sim" ]; then
[ -f "$KOK/.sim-token" ] || { echo "🔴 .sim-token yok — önce scripts/sim-probe.sh koş."; exit 1; }
TOK="$(cat "$KOK/.sim-token")"   # ⚠ DEĞER BASILMAZ
OTURUM_ARG=(-fbCustomToken "$TOK")
fi

for ROTA in "$@"; do
  PNG="$KOK/karne/probe/${ROTA}-alt.png"
  xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
  sleep 1
  xcrun simctl launch "$SIM" "$BUNDLE" \
    ${OTURUM_ARG[@]+"${OTURUM_ARG[@]}"} ${KABUK_ARG[@]+"${KABUK_ARG[@]}"} -seedProbeDefaults -noPushPrompt -noAutoDailyReturn \
    -noAchievementPop -uiProbe "$ROTA" -probeScroll -1 -probeDelay 10 >/dev/null
  sleep 18
  # ESKİ KAREYİ SİL: dosyanın VARLIĞI çekimin BAŞARISI değildir.
  rm -f "$PNG"
  xcrun simctl io "$SIM" screenshot "$PNG" >/dev/null 2>&1
  [ -f "$PNG" ] || { echo "🔴 $ROTA — kare alınamadı"; exit 1; }
  sips -Z 900 "$PNG" >/dev/null
  echo "== $PNG ($(stat -f%z "$PNG") bayt) =="
done

echo "== ALT KARE OK — kareler $KOK/karne/probe =="
echo "   ⚠ Kare kanıttır ANCAK o yüzeyin DİBİNİ gösteriyorsa. Kaydırma"
echo "     uygulanmadıysa kare üst ekrandır ve 'dip temiz' bir YALAN olur."
