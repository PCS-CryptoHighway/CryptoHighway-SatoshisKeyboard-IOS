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
SATIR=0
sina() {  # $1 ad · $2 beklenen (GECER|REDDEDER) · $3 gerçek çıkış
  local g; [ "$3" -eq 0 ] && g=GECER || g=REDDEDER
  SATIR=$((SATIR+1))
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
  SATIR=$((SATIR+1)); echo "   ✓ K0 · kapı testflight.sh:$K_API (nöbet :$K_NOB, bump :$K_BUMP'ten önce) + arşiv doğrulaması :$K_ARS"
else
  echo "   🔴 K0 · kapı testflight.sh'de yok ya da yanlış sırada (api=$K_API nöbet=$K_NOB bump=$K_BUMP arşiv=$K_ARS)"; HATA=$((HATA+1))
fi

# ── REDDEDER · biçim ve boşluk
kos "";                                         sina "M1 · boş adres (= OFFLINE derleme)" REDDEDER $?
kos "api.cryptohighway.app";                    sina "M2 · şemasız adres" REDDEDER $?
kos "  http://192.168.1.20:3000";               sina "M3 · baştaki boşluk" REDDEDER $?
# ── REDDEDER · üretim ve kara listenin delikleri (orkestra 2026-09-23)
kos "https://api.cryptohighway.app";            sina "M4 · üretim adresi" REDDEDER $?
kos "https://api.cryptohighway.app.";           sina "M5 · sondaki nokta (api.cryptohighway.app.)" REDDEDER $?
kos "https://api.cryptohighway.app./";          sina "M6 · sondaki nokta + eğik çizgi" REDDEDER $?
kos "HTTPS://API.CRYPTOHIGHWAY.APP";            sina "M7 · büyük harf" REDDEDER $?
kos "HTTPS://API.CryptoHighway.app:443/v1";     sina "M8 · karışık harf + port + yol" REDDEDER $?
kos "https://api.cryptohighway.app?x=1";        sina "M9 · ?x=1 eki" REDDEDER $?
kos "https://api.cryptohighway.app#x";          sina "M10 · #x eki" REDDEDER $?
kos "http://56.228.79.197";                     sina "M11 · ham üretim IP'si" REDDEDER $?
kos "http://56.228.79.197:3000";                sina "M12 · ham üretim IP'si + port" REDDEDER $?
kos "https://staging.cryptohighway.app";        sina "M13 · başka *.cryptohighway.app alt alanı" REDDEDER $?
kos "https://cryptohighway.app";                sina "M14 · site kökü" REDDEDER $?
kos "http://localhost:3000";                    sina "M15 · localhost (telefonda = OFFLINE)" REDDEDER $?
kos "http://127.0.0.1:3000";                    sina "M16 · loopback IP" REDDEDER $?
kos "http://makine-adi.local:3000";             sina "M17 · Bonjour adı (.local — makine adı ikiliye girer)" REDDEDER $?
kos "https://staging.example.net";              sina "M18 · tanımsız staging (listede değil)" REDDEDER $?
# ── REDDEDER · özel ağ IP'sine sızdırma denemeleri
kos "http://192.168.1.20:3000?x=1";             sina "M19 · özel IP + ?x=1" REDDEDER $?
kos "http://192.168.1.20:3000#x";               sina "M20 · özel IP + #x" REDDEDER $?
kos "http://192.168.1.20@api.cryptohighway.app"; sina "M21 · özel IP kullanıcı adı, host üretim (@)" REDDEDER $?
kos "http://192.168.1.20.nip.io:3000";          sina "M22 · özel IP'ye benzeyen AD" REDDEDER $?
kos "http://192.168.1.20.:3000";                sina "M23 · özel IP + sondaki nokta" REDDEDER $?
kos "HTTP://192.168.1.20:3000";                 sina "M24 · özel IP + büyük harf şema" REDDEDER $?
kos "https://192.168.1.20:3000";                sina "M25 · özel IP ama https (yerel sunucu http)" REDDEDER $?
kos "http://192.168.1.20:3000/v1";              sina "M26 · özel IP + yol" REDDEDER $?
kos "http://010.0.0.5:3000";                    sina "M27 · baştaki sıfır (sekizlik okunabilir)" REDDEDER $?
kos "http://167772165:3000";                    sina "M28 · tek sayı IP (10.0.0.5'in ondalığı)" REDDEDER $?
kos "http://192.168.1.256:3000";                sina "M29 · sekizli > 255" REDDEDER $?
kos "http://192.168.1.20:70000";                sina "M30 · port > 65535" REDDEDER $?
kos "http://192.168.1.20:03000";                sina "M31 · port baştaki sıfır" REDDEDER $?
kos "http://172.15.0.1:3000";                   sina "M32 · 172.15 (172.16/12'nin altı)" REDDEDER $?
kos "http://172.32.0.1:3000";                   sina "M33 · 172.32 (172.16/12'nin üstü)" REDDEDER $?
kos "http://192.169.1.1:3000";                  sina "M34 · 192.169 (192.168/16 dışı)" REDDEDER $?
kos "http://11.0.0.1:3000";                     sina "M35 · 11/8 (genel)" REDDEDER $?
# ── GEÇER · izin listesi
kos "http://192.168.1.20:3000";                 sina "G1 · 192.168/16 + port" GECER $?
kos "http://10.0.0.5:3000";                     sina "G2 · 10/8 + port" GECER $?
kos "http://172.16.0.1:3000";                   sina "G3 · 172.16/12 alt sınır" GECER $?
kos "http://172.31.255.254:3000";               sina "G4 · 172.16/12 üst sınır" GECER $?
kos "http://192.168.1.20";                      sina "G5 · portsuz" GECER $?
kos "http://192.168.1.20:3000/";                sina "G6 · sondaki eğik çizgi" GECER $?
# ── SK_YAYIN_HAZIRLIGI (yalnız M9 yayın günü)
kos "https://api.cryptohighway.app" 1;          sina "Y1 · üretim + SK_YAYIN_HAZIRLIGI=1 (M9 günü)" GECER $?
kos "" 1;                                       sina "Y2 · boş + SK_YAYIN_HAZIRLIGI=1 (OFFLINE yayın YOK)" REDDEDER $?
kos "https://api.cryptohighway.app?x=1" 1;      sina "Y3 · SK_YAYIN_HAZIRLIGI=1 biçim dışını geçirmez" REDDEDER $?
kos "https://api.cryptohighway.app" 0;          sina "Y4 · SK_YAYIN_HAZIRLIGI=0 kapıyı açmaz" REDDEDER $?

# P1 · yerel ağ izni: özel ağ IP'si ama NSLocalNetworkUsageDescription YOK.
S="$(mktemp -d -t chw-api)"; trap 'rm -rf "$S"' EXIT
mkdir -p "$S/CryptoHighway"
cp "$KOK/CryptoHighway/Info.plist" "$S/CryptoHighway/Info.plist"
/usr/libexec/PlistBuddy -c 'Delete :NSLocalNetworkUsageDescription' "$S/CryptoHighway/Info.plist" >/dev/null
kos "http://192.168.1.20:3000" "" "$S";          sina "P1 · özel ağ IP'si ama NSLocalNetworkUsageDescription YOK" REDDEDER $?

# P2 · betiğin yerel adres üreticisi kapıdan geçen biçimi mi basıyor?
if YA=$(bash "$KOK/scripts/yerel-api-adresi.sh" 2>/dev/null); then
  kos "$YA";                                    sina "P2 · yerel-api-adresi.sh çıktısı ($YA)" GECER $?
else
  echo "   ⓘ P2 · yerel-api-adresi.sh LAN IP bulamadı — ölçülemedi (sayılmadı)"
fi

# U1/U2 · UÇTAN UCA: testflight.sh'in kendisi. Kırmızıda pbxproj değişmemeli.
PBX="$KOK/CryptoHighway.xcodeproj/project.pbxproj"
ONCE=$(shasum "$PBX" | cut -d' ' -f1)
OUT=$( cd "$KOK" && env -u SK_API_BASE -u SK_YAYIN_HAZIRLIGI CHW_UPLOAD=0 bash scripts/testflight.sh 2>&1 ); RC=$?
echo "$OUT" | grep -q 'API KAPISI' || RC=0   # kırmızı ama başka sebeple → sınav düşsün
sina "U1 · testflight.sh · Release'in kendi ayarı (boş = OFFLINE)" REDDEDER $RC
OUT=$( cd "$KOK" && env -u SK_YAYIN_HAZIRLIGI SK_API_BASE=https://api.cryptohighway.app CHW_UPLOAD=0 bash scripts/testflight.sh 2>&1 ); RC=$?
echo "$OUT" | grep -q 'API KAPISI' || RC=0
sina "U2 · testflight.sh · SK_API_BASE=üretim" REDDEDER $RC
SONRA=$(shasum "$PBX" | cut -d' ' -f1)
SATIR=$((SATIR+1))
if [ "$ONCE" = "$SONRA" ]; then echo "   ✓ U3 · kırmızı kapı yan etki bırakmadı (pbxproj aynı, build numarası yakılmadı)"
else echo "   🔴 U3 · pbxproj DEĞİŞTİ — kırmızı kapı yan etki bıraktı"; HATA=$((HATA+1)); fi

[ "$HATA" -eq 0 ] && echo "── API KAPISI SINAVI YEŞİL ($SATIR/$SATIR)" || echo "── 🔴 API KAPISI SINAVI: $HATA hata"
exit "$HATA"
