#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# API KAPISI — TestFlight derlemesi ÜRETİM sunucusuna bağlanmasın.
# (2026-09-22, M1-B düzeltme · orkestra denetimi #1)
# ═══════════════════════════════════════════════════════════════════════════
#
# ═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
# `APIConfig.baseURL` (APIClient.swift) Release'te `SKAPIBase` boşsa ÜRETİM
# adresine düşer, ve Release'in `SK_API_BASE`i BOŞTU. Yani `testflight.sh`
# bugün koşsaydı 2.0 beta canlı veritabanına bağlanırdı — plan §0.3 KORUMA
# KURALI (1) ve (4)'ün tam karşıtı: *"üretime yalnız M9'da"*. Arşivi durduran
# tek bir satır yoktu; kusur bugün tetiklenmedi, çünkü 2.0 treninde henüz
# hiçbir TestFlight atılmadı.
#
# ═══ KAPI NE DER ═══════════════════════════════════════════════════════════
#   · Etkin adres = ortamdaki `SK_API_BASE` (verildiyse; arşive de AYNEN
#     geçirilir) ya da Release yapılandırmasının `SK_API_BASE`i.
#   · Adres BOŞSA → KIRMIZI. Boş, `APIConfig`in üretime düşmesi demektir;
#     "adres yok" ile "üretim" AYNI ŞEKLE sahiptir.
#   · Adresin host'u ÜRETİM ise → KIRMIZI.
#   · `SK_YAYIN_HAZIRLIGI=1` iki kırmızıyı da düşürür — yalnız M9'un yayın
#     günü içindir ve kullanıldığında YÜKSEK SESLE basılır.
#
# ═══ ÜRETİMİN LİSTESİ NEREDEN GELİR ════════════════════════════════════════
# Elle yazılmış liste + `APIClient.swift`in Release yedeği KODDAN okunur.
# Biri yedeği yeni bir üretim adresine çevirirse kapı onu da üretim sayar;
# yedek okunamazsa kapı KIRMIZI yanar (ölçemediği şeye "geçti" demez).
#
# Kullanım:  source scripts/api-kapisi.sh ; api_kapisi "<etkin adres>"
# Sınav   :  bash scripts/api-kapisi-sinavi.sh
# ═══════════════════════════════════════════════════════════════════════════

API_KAPISI_KOK="${API_KAPISI_KOK:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

# Adresin küçük harfli host'u; şema yoksa boş döner.
api_kapisi_host() {
  local u="$1"
  case "$u" in http://*|https://*) ;; *) echo ""; return ;; esac
  u="${u#*://}"; u="${u%%/*}"; u="${u##*@}"; u="${u%%:*}"
  printf '%s' "$u" | tr '[:upper:]' '[:lower:]'
}

# Üretim host'ları: sabit üçlü + APIClient.swift'in Release yedeği.
api_kapisi_uretim_hostlari() {
  local f="$API_KAPISI_KOK/CryptoHighway/Service/Core/APIClient.swift"
  [ -f "$f" ] || return 1
  # `#else` dalındaki `return URL(string: "…")!` satırı — Release yedeği.
  local yedek
  yedek=$(awk '/#else/{e=1} /#endif/{e=0} e && /return URL\(string: "/{print; exit}' "$f" \
    | sed -E 's/.*URL\(string: "([^"]*)".*/\1/')
  [ -n "$yedek" ] || return 1
  printf '%s\n' api.cryptohighway.app cryptohighway.app www.cryptohighway.app \
    "$(api_kapisi_host "$yedek")" | sort -u
}

api_kapisi() {
  local adres="$1" host uretim
  uretim=$(api_kapisi_uretim_hostlari) || {
    echo "🔴 API KAPISI: APIClient.swift'in Release yedeği OKUNAMADI — üretimin adı bilinmiyor."
    echo "   Ölçemediğim şeye 'geçti' demem — arşiv BAŞLATILMADI"; return 1; }
  if [ -z "$adres" ]; then
    if [ "${SK_YAYIN_HAZIRLIGI:-0}" = 1 ]; then
      echo "   ⚠⚠ SK_YAYIN_HAZIRLIGI=1 — SK_API_BASE BOŞ ⇒ derleme ÜRETİME bağlanır (yayın günü, M9)."
      return 0
    fi
    echo "🔴 API KAPISI: SK_API_BASE BOŞ ⇒ Release derlemesi ÜRETİME düşer (APIConfig yedeği)."
    echo "   Koruma kuralı 4: TestFlight yerel/staging'e bakar, üretime yalnız M9'da."
    echo "   Yol: SK_API_BASE=\$(bash scripts/yerel-api-adresi.sh) bash scripts/testflight.sh (TESTFLIGHT.md)"
    echo "        (staging gelince onun adresi). Yayın günü: SK_YAYIN_HAZIRLIGI=1 — arşiv BAŞLATILMADI"
    return 1
  fi
  host=$(api_kapisi_host "$adres")
  if [ -z "$host" ]; then
    echo "🔴 API KAPISI: SK_API_BASE='$adres' http(s):// ile başlamıyor — adres değil. Arşiv BAŞLATILMADI"
    return 1
  fi
  # ANONİMLİK (orkestra 2026-09-23): Bonjour adı (`….local`) makinenin adını
  # taşır ve adres ikilinin Info.plist'ine GİRER. Yerel sunucu IP ile verilir.
  case "$host" in *.local)
    echo "🔴 API KAPISI: SK_API_BASE='$adres' bir Bonjour adı (.local) — makine adı ikiliye girer."
    echo "   IP kullan: SK_API_BASE=\$(bash scripts/yerel-api-adresi.sh) — arşiv BAŞLATILMADI"
    return 1 ;;
  esac
  # YEREL AĞ İZNİ: özel ağ adresine bağlanan derleme `NSLocalNetworkUsageDescription`
  # taşımazsa iOS izni SORMAZ ve bağlantı sessizce düşer (ölçüldü: anahtar
  # 2026-09-23'e kadar yoktu). Kaynak plist'te yoksa kırmızı.
  case "$host" in 10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*)
    /usr/libexec/PlistBuddy -c 'Print :NSLocalNetworkUsageDescription' \
      "$API_KAPISI_KOK/CryptoHighway/Info.plist" >/dev/null 2>&1 || {
      echo "🔴 API KAPISI: yerel ağ adresi ($host) ama Info.plist'te NSLocalNetworkUsageDescription YOK —"
      echo "   iOS yerel ağ iznini sormaz, bağlantı sessizce düşer. Arşiv BAŞLATILMADI"
      return 1; } ;;
  esac
  if printf '%s\n' "$uretim" | grep -qxF "$host"; then
    if [ "${SK_YAYIN_HAZIRLIGI:-0}" = 1 ]; then
      echo "   ⚠⚠ SK_YAYIN_HAZIRLIGI=1 — derleme ÜRETİME bağlanıyor: $adres (yayın günü, M9)."
      return 0
    fi
    echo "🔴 API KAPISI: SK_API_BASE='$adres' ÜRETİM ($host). Koruma kuralı 4 — arşiv BAŞLATILMADI"
    echo "   Yayın günü (M9) bilerek: SK_YAYIN_HAZIRLIGI=1"
    return 1
  fi
  echo "   🌐 API: $adres (üretim değil)"
  return 0
}
