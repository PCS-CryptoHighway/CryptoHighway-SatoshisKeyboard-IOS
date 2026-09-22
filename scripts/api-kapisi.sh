#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# API KAPISI — TestFlight derlemesi ÜRETİM sunucusuna bağlanmasın.
# (2026-09-22, M1-B düzeltme · orkestra denetimi #1; izin listesi 2026-09-23)
# ═══════════════════════════════════════════════════════════════════════════
#
# ═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
# (1) `APIConfig.baseURL` Release'te adres boşsa ÜRETİME düşüyordu. Kapı bunu
#     yalnız betikte tutuyordu; Xcode Organizer'dan alınan arşiv kapıdan
#     geçmez. Çare KODDA: yedek kaldırıldı, adres yoksa uygulama OFFLINE açılır
#     (`APIConfig.adres == nil`), üretim adresi kodda yok
#     (`tools/numbers/api_uretim_adresi_guard.py`).
# (2) Kapı KARA LİSTEYDİ (üretim host'ları): sondaki nokta
#     (`api.cryptohighway.app.`), `?x=1`/`#x` ekleri, ham üretim IP'si, başka
#     `*.cryptohighway.app` alt alanı ve `http://localhost:3000` (telefonda =
#     hiçbir yer) GEÇİYORDU. Kara liste bilinmeyeni geçirir.
#
# ═══ KAPI NE DER (İZİN LİSTESİ) ════════════════════════════════════════════
#   GEÇER yalnız şu biçim:  http://A.B.C.D[:PORT][/]
#     · A.B.C.D özel ağ IP'si: 10/8 · 172.16/12 · 192.168/16 (RFC 1918)
#     · sekizliler ondalık, baştaki sıfır YOK (`010` sekizlik okunabilir)
#     · port 1–65535; yol, sorgu (`?`), parça (`#`), kullanıcı (`@`) YOK
#     · şema küçük harf; Info.plist'te NSLocalNetworkUsageDescription VAR
#   Geri kalan HER ŞEY KIRMIZI: boş (= OFFLINE derleme), ad (localhost,
#   .local, her *.cryptohighway.app), genel IP (üretim 56.228.79.197 dahil),
#   loopback, biçim dışı her yazım. Staging tanımlanınca listeye O girer.
#   `SK_YAYIN_HAZIRLIGI=1` (yalnız M9 yayın günü) düz biçimli bir https
#   adresini de geçirir ve YÜKSEK SESLE basar; boş adresi ASLA geçirmez.
#
# Kullanım:  source scripts/api-kapisi.sh ; api_kapisi "<etkin adres>"
# Sınav   :  bash scripts/api-kapisi-sinavi.sh
# ═══════════════════════════════════════════════════════════════════════════

API_KAPISI_KOK="${API_KAPISI_KOK:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

# Ondalık 0–255, baştaki sıfırsız.
api_kapisi_sekizli() { [[ "$1" =~ ^(0|[1-9][0-9]{0,2})$ ]] && [ "$1" -le 255 ]; }

# `http://A.B.C.D[:PORT][/]` ve A.B.C.D RFC 1918 ise 0.
api_kapisi_ozel_ag() {
  local re='^http://([0-9]+)\.([0-9]+)\.([0-9]+)\.([0-9]+)(:([0-9]+))?/?$'
  [[ "$1" =~ $re ]] || return 1
  local a=${BASH_REMATCH[1]} b=${BASH_REMATCH[2]} c=${BASH_REMATCH[3]} d=${BASH_REMATCH[4]} p=${BASH_REMATCH[6]}
  for o in "$a" "$b" "$c" "$d"; do api_kapisi_sekizli "$o" || return 1; done
  if [ -n "$p" ]; then [[ "$p" =~ ^[1-9][0-9]{0,4}$ ]] && [ "$p" -le 65535 ] || return 1; fi
  [ "$a" -eq 10 ] && return 0
  [ "$a" -eq 172 ] && [ "$b" -ge 16 ] && [ "$b" -le 31 ] && return 0
  [ "$a" -eq 192 ] && [ "$b" -eq 168 ] && return 0
  return 1
}

# Teşhis için (karar DEĞİL): adres üretime benziyor mu?
api_kapisi_uretime_benzer() {
  local h
  h=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  case "$h" in *cryptohighway.app*|*56.228.79.197*) return 0 ;; esac
  return 1
}

api_kapisi() {
  local adres="$1"
  if [ -z "$adres" ]; then
    echo "🔴 API KAPISI: SK_API_BASE BOŞ ⇒ OFFLINE derleme (APIConfig.adres = nil) — sunucusuz TestFlight atılmaz."
    echo "   Yol: SK_API_BASE=\$(bash scripts/yerel-api-adresi.sh) bash scripts/testflight.sh (TESTFLIGHT.md)"
    echo "   — arşiv BAŞLATILMADI"
    return 1
  fi
  if [ "${SK_YAYIN_HAZIRLIGI:-0}" = 1 ]; then
    if [[ "$adres" =~ ^https://[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+(:[1-9][0-9]{0,4})?/?$ ]]; then
      echo "   ⚠⚠ SK_YAYIN_HAZIRLIGI=1 — izin listesi DIŞI adres bilerek geçti: $adres (yayın günü, M9)."
      return 0
    fi
    echo "🔴 API KAPISI: SK_YAYIN_HAZIRLIGI=1 ama '$adres' düz biçimli bir https adresi değil — arşiv BAŞLATILMADI"
    return 1
  fi
  if ! api_kapisi_ozel_ag "$adres"; then
    echo "🔴 API KAPISI: SK_API_BASE='$adres' İZİN LİSTESİNDE DEĞİL."
    api_kapisi_uretime_benzer "$adres" && echo "   (üretime benziyor — koruma kuralı 4: üretime yalnız M9'da)"
    echo "   Geçen tek biçim: http://<özel ağ IP'si>[:port] — 10/8 · 172.16/12 · 192.168/16."
    echo "   localhost/127.0.0.1 telefonda hiçbir yere bakmaz; ad (.local dahil) makine adını ikiliye yazar."
    echo "   Yol: SK_API_BASE=\$(bash scripts/yerel-api-adresi.sh) — arşiv BAŞLATILMADI"
    return 1
  fi
  # YEREL AĞ İZNİ: özel ağ adresine bağlanan derleme `NSLocalNetworkUsageDescription`
  # taşımazsa iOS izni SORMAZ ve bağlantı sessizce düşer.
  /usr/libexec/PlistBuddy -c 'Print :NSLocalNetworkUsageDescription' \
    "$API_KAPISI_KOK/CryptoHighway/Info.plist" >/dev/null 2>&1 || {
    echo "🔴 API KAPISI: yerel ağ adresi ($adres) ama Info.plist'te NSLocalNetworkUsageDescription YOK —"
    echo "   iOS yerel ağ iznini sormaz, bağlantı sessizce düşer. Arşiv BAŞLATILMADI"
    return 1; }
  echo "   🌐 API: $adres (özel ağ, izin listesinde)"
  return 0
}
