#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# OTURUMLU SİM PROBE — kimlik arkasındaki yüzeyin karesi (2026-08-17)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/sim-probe.sh store           # karne/probe/store.png
#   bash scripts/sim-probe.sh packs gold      # birden çok rota
#   CHW_SIM=<udid> bash scripts/sim-probe.sh activity
#
# NE İŞE YARAR: planın kanıt yasası *"rapor metin değil GÖRÜNTÜDÜR"* ama
# Purchase / Packs / Gold / Activity gibi yüzeyler KİMLİK ARKASINDA ve
# simülatörde oturum yoktu → tek görsel doğrulama yolu The Reader'ın telefonu
# oluyordu, yani yasa bir insana bağımlıydı. Bu script o bağımlılığı bitirir.
#
# ── ÜÇ PARÇA, ÜÇÜ DE GEREKLİ (biri eksikse kare PERDE gösterir) ────────────
#  1. OTURUM      → `-fbCustomToken` (mint: sunucu deposu mint-sim-token.sh)
#  2. PERDELER    → `-seedProbeDefaults` (disclaimer + carousel + coachmark)
#  3. ROTA        → `-uiProbe <ekran>`
#  4. SLOT         -> `-noAutoDailyReturn` (DEBUG) — Gunluk Donus sahnesi
#                    SUNUCU durumundan dogar (home.available + claimable),
#                    yerel bayrakla susturulamaz ve claim etmek CANLI VERIYE
#                    yazmak olurdu. Claim edilebilir bir gun varken slotu HER
#                    ZAMAN o sahne aliyordu -> probe TOREN yuzeylerine hic
#                    ulasamiyordu. 2026-08-17: D-3un "sonra" karesi tam bu
#                    yuzden KANIT DEGILDI. Yalniz OTOMATIK sunum bastirilir;
#                    kart/bildirim tap ve claim mantigi aynen calisir.
#
# 2026-08-17'de bu üçlünün eksik hâli ölçüldü: yalnız (1) verildi, oturum
# kuruldu ama kare DISCLAIMER + coachmark gösterdi. (2)'nin hiçbir yerde
# yazılı olmaması, F0-A'da elle yapılmış bir işin kaybolmuş olmasıydı.
#
# ── NEDEN İKİ AŞAMALI ──────────────────────────────────────────────────────
# Tohum uygulama AÇILIRKEN yazılıyor; ama perdelerin kararı AYNI açılışta
# okunmuş olabilir. Bu yüzden: bir kez tohumla + `terminate`, SONRA ölçüm
# koşusunu yap. Tek aşamalı deneme ilk çalıştırmada perde gösterir.
#
# ── GÜVENLİK ───────────────────────────────────────────────────────────────
# Token EKRANA BASILMAZ (yalnız uzunluğu doğrulanır). `.sim-token` git-dışı.
# Tohum yalnız "görüldü" bayrakları yazar — bakiye/sahiplik/izin ASLA.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
IOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE=com.pcs.cryptohighway
TOKEN_FILE="$IOS_DIR/.sim-token"
OUT_DIR="$IOS_DIR/karne/probe"
ROTALAR=("$@")

if [ ${#ROTALAR[@]} -eq 0 ]; then
  echo "kullanım: bash scripts/sim-probe.sh <rota> [rota...]"
  exit 1
fi

# ── booted sim: verilmişse onu kullan, yoksa TEK booted olanı bul ──────────
if [ -n "${CHW_SIM:-}" ]; then
  SIM="$CHW_SIM"
else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  if [ -z "$SIM" ]; then
    echo "🔴 booted simülatör YOK. Bir tane aç ya da CHW_SIM=<udid> ver."
    exit 1
  fi
fi
echo "== sim: $SIM =="

# ── 1/4 token: yoksa ya da 50 dakikadan eskiyse yeniden bas ────────────────
# (Firebase custom token ömrü 1 saat — 50 dk eşiği ölçüm ortasında düşmesini
#  engeller. "Dosya var" ≠ "token geçerli"; süre de ÖLÇÜLÜR.)
MINT="$IOS_DIR/../CryptoH1/CryptoHighwayServer/scripts/mint-sim-token.sh"
TAZE=0
if [ -f "$TOKEN_FILE" ]; then
  YAS=$(( $(date +%s) - $(stat -f %m "$TOKEN_FILE") ))
  [ "$YAS" -lt 3000 ] && TAZE=1
  echo "== 1/4 token: mevcut, yaş ${YAS}s ($([ $TAZE -eq 1 ] && echo TAZE || echo BAYAT)) =="
else
  echo "== 1/4 token: YOK =="
fi
if [ "$TAZE" -eq 0 ]; then
  if [ ! -f "$MINT" ]; then
    echo "🔴 mint script'i yok: $MINT"
    exit 1
  fi
  bash "$MINT"
fi
TOK=$(cat "$TOKEN_FILE")
if [ ${#TOK} -lt 200 ]; then
  echo "🔴 token kısa (${#TOK} bayt) — geçersiz."
  exit 1
fi
echo "   token uzunluğu ${#TOK} bayt (değer BASILMADI)"

# ── 2/4 tohum koşusu: perdeleri "görüldü" işaretle, sonra kapat ────────────
echo "== 2/4 perde tohumu =="
xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
sleep 1
xcrun simctl launch "$SIM" "$BUNDLE" -fbCustomToken "$TOK" -seedProbeDefaults -noPushPrompt -noAutoDailyReturn >/dev/null
sleep 6
xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
sleep 1

# ── 3/4 + 4/4 rota başına ölçüm koşusu + kare ─────────────────────────────
mkdir -p "$OUT_DIR"
for ROTA in "${ROTALAR[@]}"; do
  echo "== 3/4 rota: $ROTA =="
  # `terminate` ZORUNLU: çalışan uygulamaya `launch` launch-arg'ları YENİDEN
  # UYGULAMAZ (ölçüldü — iki çağrı aynı PID'i döndürüyordu ve probe hiç
  # koşmuyordu). Her rota kendi taze sürecinde açılır.
  xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
  sleep 1
  xcrun simctl launch "$SIM" "$BUNDLE" \
    -fbCustomToken "$TOK" -seedProbeDefaults -noPushPrompt -noAutoDailyReturn -uiProbe "$ROTA" >/dev/null
  sleep 10
  PNG="$OUT_DIR/$ROTA.png"
  xcrun simctl io "$SIM" screenshot "$PNG" >/dev/null 2>&1
  if [ ! -f "$PNG" ]; then
    echo "   🔴 kare alınamadı"
    continue
  fi
  sips -Z 900 "$PNG" >/dev/null
  echo "== 4/4 $PNG ($(wc -c < "$PNG" | tr -d ' ') bayt) =="
done

echo "== PROBE OK — kareler $OUT_DIR =="
echo "   ⚠ KARE, YÜZEYİN KANITIDIR ANCAK O YÜZEYİ GÖSTERİYORSA. Perde ya da"
echo "     auth ekranı çıktıysa kanıt DEĞİLDİR; öyle raporlanmaz."
