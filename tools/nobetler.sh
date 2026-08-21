#!/usr/bin/env bash
#
# NÖBET KOŞUCUSU — "hepsini koştum" iddiasını SAYILABİLİR kılar.
# (2026-08-21, envanter [212] turunda doğdu)
#
# ═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
# Nöbetler tek tek elle çağrılıyordu ve rapor *"on iki nöbet 0"* diyordu.
# Ama "on ikisini de koştum" ile "on birini koştum, biri aklımdan çıktı"
# AYNI ŞEKLE sahipti — kimse farkı ölçemezdi ([[feedback-vakum-basari]]).
# Ve yeni bir nöbet yazıldığında listeye eklenmesi de bir hatırlama işiydi.
#
# Bu betik nöbetleri DİSKTEN keşfeder (elle liste YOK), hepsini koşar,
# sayar ve tek satırlık hüküm basar. Yeni nöbet dosyası eklendiği anda
# koşuma otomatik girer.
#
# Kullanım:  bash tools/nobetler.sh
# Çıkış   :  herhangi bir nöbet kırmızıysa 1.

set -uo pipefail
cd "$(dirname "$0")/.."

KIRMIZI=0
KOSAN=0
declare -a BASARISIZ=()

kos() {
  local ad="$1"; shift
  KOSAN=$((KOSAN + 1))
  local cikti
  cikti=$("$@" 2>&1)
  local kod=$?
  if [ $kod -eq 0 ]; then
    printf '  ✅ %-34s %s\n' "$ad" "$(echo "$cikti" | grep -m1 '✅' | sed 's/✅ *//' | cut -c1-46)"
  else
    KIRMIZI=$((KIRMIZI + 1))
    BASARISIZ+=("$ad")
    printf '  🔴 %-34s çıkış %s\n' "$ad" "$kod"
    echo "$cikti" | grep -E '✕|🔴' | head -4 | sed 's/^/        /'
  fi
}

echo "══ NÖBETLER ══"

# tools/numbers/ — diskten keşfedilir, elle liste YOK.
shopt -s nullglob
for g in tools/numbers/*.py; do
  kos "$(basename "$g" .py)" python3 "$g"
done

# Diğer kovalar (kendi dizinlerinde yaşayan nöbetler).
[ -f tools/storekit/rail_product_guard.py ] && kos "rail_product_guard" python3 tools/storekit/rail_product_guard.py
[ -f tools/i18n/strings_doctor.py ] && kos "strings_doctor --strict" python3 tools/i18n/strings_doctor.py --strict

# ── 🔴 VAKUM: hiç nöbet bulunamadıysa "hepsi yeşil" demek YALANDIR.
if [ "$KOSAN" -eq 0 ]; then
  echo
  echo "🔴 VAKUM: HİÇ nöbet bulunamadı — yol yanlış ya da dosyalar silinmiş."
  echo "   'Sıfır kırmızı' burada iyi haber DEĞİLDİR."
  exit 1
fi
if [ "$KOSAN" -lt 8 ]; then
  echo
  echo "🔴 VAKUM: yalnız $KOSAN nöbet koştu (beklenen 10+) — liste sessizce küçülmüş olabilir."
  exit 1
fi

echo
if [ "$KIRMIZI" -eq 0 ]; then
  echo "✅ $KOSAN NÖBET, KIRMIZI YOK"
  exit 0
fi
echo "🔴 $KOSAN nöbetten $KIRMIZI KIRMIZI: ${BASARISIZ[*]}"
exit 1
