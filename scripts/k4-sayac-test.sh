#!/bin/bash
# `scripts/k4-sayac.sh` sınavı (Blok 390) — sahte cihaz veri ağacıyla, simülatörsüz.
# Koşu: `bash scripts/k4-sayac-test.sh` → 0 yeşil · 1 kırmızı.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
. scripts/k4-sayac.sh

TMP=$(mktemp -d "${TMPDIR:-/tmp}/sk-k4-test.XXXXXX") || exit 1
trap 'rm -rf "$TMP"' EXIT
export SK_K4_SIM_VERI="$TMP/data"
SIM=deneme
APP="$SK_K4_SIM_VERI/Containers/Data/Application"
kir=0
bekle() { # ad · beklenen · gerçek
  if [ "$2" = "$3" ]; then echo "✅ $1"; else
    echo "🔴 $1"; echo "   beklenen: $(printf '%s' "$2" | tr '\n' '|')"; echo "   gerçek  : $(printf '%s' "$3" | tr '\n' '|')"; kir=1
  fi
}

# T1 ağaç yok → boş, hata yok
bekle "T1 ağaç yokken k4_tum boş" "" "$(k4_tum)"

# T2 eski koşunun satırları + yeni koşu aynı kapsayıcıya ekler
mkdir -p "$APP/AAAA/tmp" "$APP/BBBB/Library"
printf 'K4 sayac · dil en · eski 1\nK4 kimlik · dil en · eski 2\n' > "$APP/AAAA/tmp/sk-k4-sayac.txt"
echo "ilgisiz" > "$APP/BBBB/Library/sk-k4-sayac.txt"   # tmp/ altında değil → okunmaz
k4_once "$TMP/once.txt"
bekle "T2a anlık görüntü yalnız tmp/ altındaki sayaç" $'K4 sayac · dil en · eski 1\nK4 kimlik · dil en · eski 2' "$(cat "$TMP/once.txt")"
printf 'K4 sayac · dil en · yeni 1\nK4 kimlik · dil en · yeni 2\n' >> "$APP/AAAA/tmp/sk-k4-sayac.txt"
bekle "T2b fark yalnız yeni satırlar, sırasıyla" $'K4 sayac · dil en · yeni 1\nK4 kimlik · dil en · yeni 2' "$(k4_fark "$TMP/once.txt")"

# T3 kapsayıcı UUID'si değişir (Xcode 27.1): yeni satırlar başka kapsayıcıda
k4_once "$TMP/once.txt"
mkdir -p "$APP/CCCC/tmp"
printf 'K4 sayac · dil tr · yeni 3\n' > "$APP/CCCC/tmp/sk-k4-sayac.txt"
bekle "T3 kapsayıcı değişince de yeni satır bulunur" "K4 sayac · dil tr · yeni 3" "$(k4_fark "$TMP/once.txt")"

# T4 boş anlık görüntü (ilk koşu): bütün satırlar yeni
: > "$TMP/bos.txt"
bekle "T4 boş görüntüde bütün satırlar (AAAA 4 + CCCC 1)" "5" "$(k4_fark "$TMP/bos.txt" | wc -l | tr -d ' ')"

# T5 koşu hiç satır yazmadı → boş fark
k4_once "$TMP/once.txt"
bekle "T5 satır yazılmayan koşuda fark boş" "" "$(k4_fark "$TMP/once.txt")"

# T6 ölçüm betiği kütüphaneyi kullanır; get_app_container ve satır sayısı yolu kalmadı
OLC=scripts/kaydirma-olc.sh
bekle "T6a kaydirma-olc.sh k4-sayac.sh'i source eder" "1" "$(grep -c '^\. "$(dirname "$0")/k4-sayac.sh"$' "$OLC")"
bekle "T6b kodda get_app_container yok (yorum hariç)" "0" "$(grep -v '^\s*#' "$OLC" | grep -c 'get_app_container')"
bekle "T6c satır sayısı yolu (K4_ONCE) yok" "0" "$(grep -c 'K4_ONCE' "$OLC")"
bekle "T6d anahtarsız koşuda k4_al hiçbir şey yapmaz" "1" "$(grep -c '\[ -n "${TEST_RUNNER_SK_K4:-}" \] || return 0' "$OLC")"
bekle "T6e koşu öncesi görüntü dil başına alınır" "1" "$(grep -c '\[ -n "${TEST_RUNNER_SK_K4:-}" \] && k4_once "$OUT/.k4-once-$DIL.txt"' "$OLC")"

[ "$kir" -eq 0 ] && echo "✅ k4-sayac: 11/11" || echo "🔴 k4-sayac sınavı kırmızı"
exit "$kir"
