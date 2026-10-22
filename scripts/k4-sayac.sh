# shellcheck shell=bash
# K4 sayaç satırlarını simülatörün veri ağacından okur (Blok 390; `scripts/kaydirma-olc.sh` source eder).
#
# Neden: Xcode 27.1'de `test-without-building` bitince sim kapanabiliyor; o zaman
# `simctl get_app_container` 405 verir ("Unable to lookup in current state: Shutdown")
# ve betik "K4 sayaç dosyası yok — ÖLÇÜLEMEDİ" yazıyordu, oysa satırlar diskte duruyordu.
# Uygulamanın veri kapsayıcısının UUID'si de koşular arasında değişebiliyor (iOS 371
# karnesi › "Araç kusuru"). Bu yüzden:
#   · dosya `find <cihaz>/data/Containers/Data/Application -path '*/tmp/sk-k4-sayac.txt'`
#     ile bulunur (bütün kapsayıcılar; sim açık ya da kapalı);
#   · koşuya ait satırlar satır SAYISIYLA değil, koşu öncesi anlık görüntüyle FARKLA
#     ayrılır (kapsayıcı değişse de yeni satırlar bulunur).
# Satırlar ms değerleri taşır; koşu öncesiyle bayt bayt aynı bir satır yeni sayılmaz.
#
# Test: `bash scripts/k4-sayac-test.sh` (sahte veri ağacı, sim gerekmez).

# Cihaz veri kökü. `SK_K4_SIM_VERI` yalnız test içindir.
k4_veri_koku() { echo "${SK_K4_SIM_VERI:-$HOME/Library/Developer/CoreSimulator/Devices/$SIM/data}"; }

# Bütün kapsayıcılardaki sayaç satırları (yol sırasıyla; ağaç yoksa boş).
k4_tum() {
  local k; k="$(k4_veri_koku)/Containers/Data/Application"
  [ -d "$k" ] || return 0
  find "$k" -path '*/tmp/sk-k4-sayac.txt' -type f -print0 2>/dev/null | sort -z | xargs -0 cat 2>/dev/null
  return 0
}

# Koşu öncesi anlık görüntü → $1.
k4_once() { k4_tum > "$1"; }

# $1 anlık görüntüsünde olmayan satırlar (okuma sırası korunur).
# `FILENAME == ARGV[1]`: boş anlık görüntüde de doğru (NR==FNR kalıbı boş ilk dosyada şaşar).
k4_fark() {
  k4_tum | awk 'FILENAME == ARGV[1] { once[$0] = 1; next } !($0 in once)' "$1" -
}
