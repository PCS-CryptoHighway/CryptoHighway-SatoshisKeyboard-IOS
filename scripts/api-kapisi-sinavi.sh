#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# API KAPISI SINAVI — `scripts/api-kapisi.sh` gerçekten durduruyor mu?
# (2026-09-22, M1-B düzeltme · denetim #1)
# ═══════════════════════════════════════════════════════════════════════════
# Kapı bir mutasyon sınavı olmadan "var" sayılmaz: her satır ya REDDEDER ya
# GEÇER beklentisiyle koşar. Son iki satır testflight.sh'in KENDİSİNİ koşar
# (uçtan uca) ve kırmızıda pbxproj'un KİRLENMEDİĞİNİ ölçer.
# Kullanım: bash scripts/api-kapisi-sinavi.sh   (çıkış: hata sayısı)
# ═══════════════════════════════════════════════════════════════════════════
set -u
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
KOK="$(cd "$(dirname "$0")/.." && pwd)"
HATA=0
sina() {  # $1 ad · $2 beklenen (GECER|REDDEDER) · $3 gerçek çıkış
  local g; [ "$3" -eq 0 ] && g=GECER || g=REDDEDER
  if [ "$g" = "$2" ]; then printf "   ✓ %-62s %s\n" "$1" "$g"
  else printf "   🔴 %-61s %s (beklenen %s)\n" "$1" "$g" "$2"; HATA=$((HATA+1)); fi
}
kos() { ( unset SK_YAYIN_HAZIRLIGI; export API_KAPISI_KOK="${3:-$KOK}"; [ -n "${2:-}" ] && export SK_YAYIN_HAZIRLIGI="$2"
          . "$KOK/scripts/api-kapisi.sh"; api_kapisi "$1" >/dev/null 2>&1 ); }

echo "── API KAPISI SINAVI"

# K0 · SÜRÜKLENME: kapı testflight.sh'de, bump'tan ve nöbetten ÖNCE mi?
TF="$KOK/scripts/testflight.sh"
K_API=$(grep -n '^api_kapisi "\$API_ETKIN" || exit 1' "$TF" | head -1 | cut -d: -f1)
K_BUMP=$(grep -n '^CUR=\$(grep' "$TF" | head -1 | cut -d: -f1)
K_NOB=$(grep -n '^bash "\$NOBETLER"' "$TF" | head -1 | cut -d: -f1)
K_ARS=$(grep -n 'ARSIV_API=\$(plutil' "$TF" | head -1 | cut -d: -f1)
if [ -n "$K_API" ] && [ -n "$K_BUMP" ] && [ -n "$K_NOB" ] && [ "$K_API" -lt "$K_NOB" ] && [ "$K_API" -lt "$K_BUMP" ] && [ -n "$K_ARS" ]; then
  echo "   ✓ K0 · kapı testflight.sh:$K_API (nöbet :$K_NOB, bump :$K_BUMP'ten önce) + arşiv doğrulaması :$K_ARS"
else
  echo "   🔴 K0 · kapı testflight.sh'de yok ya da yanlış sırada (api=$K_API nöbet=$K_NOB bump=$K_BUMP arşiv=$K_ARS)"; HATA=$((HATA+1))
fi

kos "";                                         sina "M1 · boş adres (APIConfig üretime düşer)" REDDEDER $?
kos "https://api.cryptohighway.app";            sina "M2 · üretim adresi" REDDEDER $?
kos "HTTPS://API.CryptoHighway.app:443/v1";     sina "M3 · üretim · büyük harf + port + yol" REDDEDER $?
kos "https://cryptohighway.app";                sina "M4 · site kökü" REDDEDER $?
kos "api.cryptohighway.app";                    sina "M5 · şemasız adres" REDDEDER $?
kos "http://192.168.1.20:3000";                 sina "M6 · yerel ağ (aynı Wi-Fi)" GECER $?
kos "http://localhost:3000";                    sina "M7 · localhost" GECER $?
kos "https://staging.example.net";              sina "M8 · staging" GECER $?
kos "https://api.cryptohighway.app" 1;          sina "M9 · üretim + SK_YAYIN_HAZIRLIGI=1 (M9 günü)" GECER $?
kos "" 1;                                       sina "M10 · boş + SK_YAYIN_HAZIRLIGI=1" GECER $?
kos "https://api.cryptohighway.app" 0;          sina "M11 · SK_YAYIN_HAZIRLIGI=0 kapıyı açmaz" REDDEDER $?
kos "http://makine-adi.local:3000";             sina "M14 · Bonjour adı (.local — makine adı ikiliye girer)" REDDEDER $?
kos "http://10.0.0.5:3000";                     sina "M15 · özel ağ IP'si + NSLocalNetworkUsageDescription var" GECER $?

# M12/M13 · üretimin adı KODDAN okunuyor mu? Sahte kökte yedeği değiştir.
S="$(mktemp -d -t chw-api)"; trap 'rm -rf "$S"' EXIT
mkdir -p "$S/CryptoHighway/Service/Core"
sed 's#https://api.cryptohighway.app#https://yeni-uretim.example.org#' \
  "$KOK/CryptoHighway/Service/Core/APIClient.swift" > "$S/CryptoHighway/Service/Core/APIClient.swift"
kos "https://yeni-uretim.example.org" "" "$S";  sina "M12 · yedek yeni üretime çevrilirse o da üretim" REDDEDER $?
cp "$KOK/CryptoHighway/Info.plist" "$S/CryptoHighway/Info.plist"
/usr/libexec/PlistBuddy -c 'Delete :NSLocalNetworkUsageDescription' "$S/CryptoHighway/Info.plist" >/dev/null
sed -i '' 's#https://yeni-uretim.example.org#https://api.cryptohighway.app#' "$S/CryptoHighway/Service/Core/APIClient.swift"
kos "http://192.168.1.20:3000" "" "$S";          sina "M16 · özel ağ IP'si ama NSLocalNetworkUsageDescription YOK" REDDEDER $?
rm "$S/CryptoHighway/Service/Core/APIClient.swift"
kos "http://localhost:3000" "" "$S";            sina "M13 · yedek okunamazsa (ölçemedim ≠ geçti)" REDDEDER $?

# U1/U2 · UÇTAN UCA: testflight.sh'in kendisi. Kırmızıda pbxproj değişmemeli.
PBX="$KOK/CryptoHighway.xcodeproj/project.pbxproj"
ONCE=$(shasum "$PBX" | cut -d' ' -f1)
OUT=$( cd "$KOK" && env -u SK_API_BASE -u SK_YAYIN_HAZIRLIGI CHW_UPLOAD=0 bash scripts/testflight.sh 2>&1 ); RC=$?
echo "$OUT" | grep -q 'API KAPISI' || RC=0   # kırmızı ama başka sebeple → sınav düşsün
sina "U1 · testflight.sh · Release'in kendi ayarı (bugün boş)" REDDEDER $RC
OUT=$( cd "$KOK" && env -u SK_YAYIN_HAZIRLIGI SK_API_BASE=https://api.cryptohighway.app CHW_UPLOAD=0 bash scripts/testflight.sh 2>&1 ); RC=$?
echo "$OUT" | grep -q 'API KAPISI' || RC=0
sina "U2 · testflight.sh · SK_API_BASE=üretim" REDDEDER $RC
SONRA=$(shasum "$PBX" | cut -d' ' -f1)
if [ "$ONCE" = "$SONRA" ]; then echo "   ✓ U3 · kırmızı kapı yan etki bırakmadı (pbxproj aynı, build numarası yakılmadı)"
else echo "   🔴 U3 · pbxproj DEĞİŞTİ — kırmızı kapı yan etki bıraktı"; HATA=$((HATA+1)); fi

[ "$HATA" -eq 0 ] && echo "── API KAPISI SINAVI YEŞİL (21/21)" || echo "── 🔴 API KAPISI SINAVI: $HATA hata"
exit "$HATA"
