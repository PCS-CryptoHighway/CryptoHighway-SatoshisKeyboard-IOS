#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# TAZELİK KAPISI SINAVI — device-deploy.sh'in "ikili bayat mı" sorusu (21.260)
# ═══════════════════════════════════════════════════════════════════════════
# İlk kapının sınavı 2/2 geçmişti ama yalnız HAYAL EDİLEN durumu sınıyordu.
# Bu sınav ÜÇ yolu da sınar — ve bizi gerçekten yakalayan durumu M3 olarak
# birebir yeniden kurar: ikili "bu build başından" ESKİ ama tüm girdilerden YENİ.
#
# Saatler `touch -t` ile konur (sleep yok, belirlenimci).
# Sınanan ifade device-deploy.sh'deki ifadeyle AYNI olmalı — K0 bunu denetler.
# ═══════════════════════════════════════════════════════════════════════════
set -u
KOK="$(cd "$(dirname "$0")/.." && pwd)"
D="$(mktemp -d -t chw-tazelik)"
trap 'rm -rf "$D"' EXIT
mkdir -p "$D/CryptoHighway/View" "$D/app"
HATA=0

yeni_kapi() {   # device-deploy.sh'deki ifadenin BİREBİR kopyası
  local app="$1" kok="$2"
  [ -z "$(find "$kok/CryptoHighway" -type f -name '*.swift' -newer "$app/CryptoHighway" 2>/dev/null | head -1)" ]
}
eski_kapi() {   # 21.258'in yanlış alarm veren hâli
  local app="$1" basi="$2"
  [ "$app/CryptoHighway" -nt "$basi" ]
}
sina() {  # $1 ad · $2 beklenen (GECER|REDDEDER) · $3 gerçek (0=geçti)
  local g; [ "$3" -eq 0 ] && g=GECER || g=REDDEDER
  if [ "$g" = "$2" ]; then printf "   ✓ %-58s %s\n" "$1" "$g"
  else printf "   🔴 %-57s %s (beklenen %s)\n" "$1" "$g" "$2"; HATA=$((HATA+1)); fi
}

echo "── TAZELİK KAPISI SINAVI"

# K0 · SÜRÜKLENME: sınanan ifade gerçekten betikte mi?
if grep -qF -e "-name '*.swift' -newer \"\$APP/CryptoHighway\"" "$KOK/scripts/device-deploy.sh"; then
  echo "   ✓ K0 · sınanan ifade device-deploy.sh'de birebir var"
else
  echo "   🔴 K0 · ifade betikte YOK — sınav gerçek kapıyı sınamıyor (sürüklenme)"; HATA=$((HATA+1))
fi

# M1 · değişen girdi ikiliden yeni → bayat
touch -t 202609151000 "$D/app/CryptoHighway"
touch -t 202609151200 "$D/CryptoHighway/View/A.swift"
yeni_kapi "$D/app" "$D"; sina "M1 · Swift girdisi ikiliden yeni" REDDEDER $?

# M2 · yeni derlenmiş: ikili tüm girdilerden yeni
touch -t 202609151000 "$D/CryptoHighway/View/A.swift"
touch -t 202609151200 "$D/app/CryptoHighway"
yeni_kapi "$D/app" "$D"; sina "M2 · ikili yeni derlenmiş" GECER $?

# M3 · BİZİ YAKALAYAN DURUM (16:51:47 kaynak · 16:54:17 ikili · 16:58 build başı)
touch -t 202609151651.47 "$D/CryptoHighway/View/A.swift"
touch -t 202609151654.17 "$D/app/CryptoHighway"
touch -t 202609151658.00 "$D/basi"
eski_kapi "$D/app" "$D/basi"; sina "M3a · güncel ama iş yok — ESKİ kapı (yanlış alarm)" REDDEDER $?
yeni_kapi "$D/app" "$D";       sina "M3b · güncel ama iş yok — YENİ kapı" GECER $?

# M4 · kapsam sınırı: Swift olmayan girdi ölçülmez (bilerek)
touch -t 202609151800 "$D/CryptoHighway/View/Metin.strings"
yeni_kapi "$D/app" "$D"; sina "M4 · .strings ikiliden yeni (kapsam dışı, belgeli)" GECER $?

# KONTROL · vakum: boş ağaç "güncel" diye geçmesin — M1'in kırmızısı bunu kanıtlar;
# ayrıca ağaçta en az bir Swift dosyası olduğunu doğrula.
n=$(find "$D/CryptoHighway" -name '*.swift' | wc -l | tr -d ' ')
[ "$n" -ge 1 ] && echo "   ✓ KONTROL · ağaçta $n Swift dosyası (boş ağaç yeşili değil)" \
               || { echo "   🔴 KONTROL · ağaç boş — sınav vakum"; HATA=$((HATA+1)); }

if [ "$HATA" -eq 0 ]; then
  echo "✅ 6/6 + K0 — bayat reddediliyor, güncel geçiyor, yanlış alarm kapandı"
  echo "HUKUM: TAZELIK-KAPISI-DOGRU"
  exit 0
fi
echo "🔴 $HATA sapma"
echo "HUKUM: TAZELIK-KAPISI-YANLIS"
exit 1
