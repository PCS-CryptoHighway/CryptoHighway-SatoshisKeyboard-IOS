#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# OTURUMLU SİM PROBE — kimlik arkasındaki yüzeyin karesi (2026-08-17)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/sim-probe.sh store           # karne/probe${CHW_LANG:+-$CHW_LANG}/store.png
#   bash scripts/sim-probe.sh packs gold      # birden çok rota
#   CHW_SIM=<udid> bash scripts/sim-probe.sh activity
#
#   bash scripts/sim-probe.sh --b0 store      # B0 (kuşanmasız) KAPISI
#   bash scripts/sim-probe.sh --b0-dondur store   # referans kareyi dondur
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
#
# ═══ B0 KAPISI (`--b0`, 2026-08-22 · envanter [PK-görsel-27]) ═══════════════
# SORU: "kuşanmamış (B0) hâl birebir nötr mü?" — 113 dosya doktrin hattını
# okuyor ve B0 hiç kimsenin ekranında doğmuyor (herkesin cihazında bir doktrin
# kuşanılı). Bu mod o hâli GÖRÜNÜR kılar:
#
#   1. Aynı rota İKİ KEZ çekilir: `-identityAmbienceLine ""` (B0) ve
#      `-identityAmbienceLine bushido` (kuşanılı).
#      → Foundation'ın NSArgumentDomain'i `-anahtar değer` çiftini
#        `UserDefaults.standard`ın EN ÜSTÜNE koyar; `@AppStorage` da oradan
#        okur. Uygulama kodunda DEĞİŞİKLİK GEREKMEZ. Argüman alanı UÇUCUDUR
#        (yalnız o koşum) — cihazdaki kalıcı kuşanma bozulmaz.
#   2. 🔴 ÖNCE VAKUM KAPISI: iki kare BİRBİRİNDEN FARKLI olmalı. Aynıysa
#      argüman hiç uygulanmamıştır ve "B0 referansa eşit" iddiası BOŞLUKTA
#      doğrulanmış olur — aracın başarısızlığı başarısıyla aynı şekle
#      sahiptir. Bu kapı önce koşar; düşerse rota RET.
#   3. SONRA B0 karesi DONDURULMUŞ referansla (`karne/b0-ref/<rota>.png`)
#      piksel-diff'lenir. Eşik: kanal Δ>2/255 olan piksel oranı > %0,1 → RET.
#      Ölçü betiğin AYNI KOŞUMDAKİ ikinci çıktısına karşı DEĞİL, dondurulmuş
#      kareye karşıdır — bir kapı kendi kurulumunu ölçmez.
#   4. REFERANS YOKSA GEÇMEZ. Eksik referans "fark yok" değildir; rota RET
#      verir ve `--b0-dondur <rota>` reçetesini basar (dondurmak İNSAN
#      kararıdır: o kare "nötr hâl budur" demektir).
#
# ⚠ REFERANSIN SINIRI (bilinerek bırakıldı): `karne/` .gitignore'da (satır 80)
#   — yani `karne/b0-ref/*.png` VERSİYONLANMAZ. Ölçüt şu an ÖLÇEN MAKİNEYE
#   aittir: taze bir klonda referans yoktur ve kapı "REFERANS YOK" deyip RET
#   verir (sessizce geçmez — yanlış tarafa düşmesi bilinçlidir). Referansın
#   incelenebilir/paylaşılabilir olması isteniyorsa `.gitignore` kararı
#   Reader'ındır; bu betik o kararı kendi başına almaz.
#
# KARARI BU BETİK VERMEZ: eşik ve piksel karşılaştırma
# `tools/numbers/b0_dusus_guard.py --kare-diff` içinde yaşar ve orada
# sentetik karelerle her nöbet turunda sınanır. Betik KAREYİ ÇEKER.
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
IOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE=com.pcs.cryptohighway
TOKEN_FILE="$IOS_DIR/.sim-token"
OUT_DIR="$IOS_DIR/karne/probe${CHW_LANG:+-$CHW_LANG}"
B0_DIR="$IOS_DIR/karne/probe${CHW_LANG:+-$CHW_LANG}/b0"
REF_DIR="$IOS_DIR/karne/b0-ref"
KAPI="$IOS_DIR/tools/numbers/b0_dusus_guard.py"
KUSANMA_ORNEGI=bushido

# ── mod seçimi ─────────────────────────────────────────────────────────────
# Varsayılan yol (tek kare) BİREBİR korunur: `--b0` verilmedikçe aşağıdaki
# hiçbir satır davranışı değiştirmez. Bu betiği kare aracı olarak çağıran
# başka ölçümler etkilenmez.
MOD=tek
case "${1:-}" in
  --b0)        MOD=ikili;  shift ;;
  --b0-dondur) MOD=dondur; shift ;;
esac

ROTALAR=("$@")

if [ ${#ROTALAR[@]} -eq 0 ]; then
  echo "kullanım: bash scripts/sim-probe.sh [--b0|--b0-dondur] <rota> [rota...]"
  exit 1
fi

if [ "$MOD" != "tek" ] && [ ! -f "$KAPI" ]; then
  echo "🔴 karar kapısı yok: $KAPI"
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

# ── 0/4 TAZELİK KAPISI — ortak parça (scripts/tazelik-kapisi.sh) ──────────
# Kare, DERLENMİŞ kodun kanıtıdır. Gerekçesi ortak dosyada.
# shellcheck source=scripts/tazelik-kapisi.sh
. "$IOS_DIR/scripts/tazelik-kapisi.sh"
tazelik_kapisi "$SIM" "$BUNDLE" "$IOS_DIR" || exit 1

# ── 1/4 token: yoksa ya da 50 dakikadan eskiyse yeniden bas ────────────────
# (Firebase custom token ömrü 1 saat — 50 dk eşiği ölçüm ortasında düşmesini
#  engeller. "Dosya var" ≠ "token geçerli"; süre de ÖLÇÜLÜR.)
#
# ── CHW_OTURUM=sim (2026-09-30, saatli onarımı) ─────────────────────────────
# Test hesabı MİSAFİR (anonim) ve `-fbCustomToken` kancası onu içeri almıyor
# (DURUM 2026-09-28 5. tur: custom-token oturumu anonim sayılmaz → e-posta
# kapısı). Oturum SİMÜLATÖRÜN KENDİSİNDE zaten varsa (ör. `SK-m1c` klonu —
# test hesabının anonim oturumu anahtarlıkta) token gerekmez: argüman
# verilmez, uygulama kendi oturumuyla açılır. Varsayılan yol DEĞİŞMEDİ.
# ⚠ Oturumun gerçekten açık olduğunu bu betik ÖLÇMEZ — kare gözle okunur
#   (giriş ekranı çıktıysa kanıt değildir; aşağıdaki son uyarı aynı).
# CHW_KABUK=classic|sk → mevcut `-sk_kabuk` ölçüm argümanı (kalıcı seçimi
# ezmez, bkz. `KabukModu.baslangic`). `-uiProbe` rotaları Classic kökünde
# (`MainTabView`) yaşar; SK kabuğunda seçili hesapta argümansız rota işlemez.
OTURUM_ARG=()
KABUK_ARG=()
[ -n "${CHW_KABUK:-}" ] && KABUK_ARG=(-sk_kabuk "$CHW_KABUK")
if [ "${CHW_OTURUM:-}" = "sim" ]; then
  echo "== 1/4 token: ATLANDI (CHW_OTURUM=sim — simülatörün mevcut oturumu) =="
else
# Sim hesabı burada ÇÖZÜLMEZ (#509): mint kendisi çözer — CHW_SIM_EMAIL →
# ~/sk-data/sim-hesap → açık hata (Server scripts/sim-hesap.sh). Tek kural,
# tek kaynak; dosya yoksa mint rc≠0 döner ve bu betik de durur.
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
  # ── TOKEN YOLU KOŞAN AĞAÇTAN (2026-10-24, Blok 441-I) ──────────────────
  # Mint token'ı KENDİ sabit yoluna yazar (`~/Documents/CryptoHighwayIOS`,
  # bu makinede ANA IOS'a symlink). Bu betik ise `$IOS_DIR/.sim-token`
  # okur. Ana IOS'tan koşunca iki yol çakışıyordu ve araç "çalışıyordu";
  # worktree'den koşunca mint ana IOS'a yazdı, burada `cat` düştü (iOS 433).
  # ⇒ Mint'in KENDİ beyan ettiği yol (`→ <yol>`) okunur ve token koşan
  #   ağaca taşınır. Yol okunamazsa sessizce eski dosyaya düşülmez: RET.
  #   Nöbet: tools/numbers/sim_probe_token_yolu_guard.py
  MINT_CIKTI=$(bash "$MINT")
  echo "$MINT_CIKTI"
  MINT_YOLU=$(printf '%s\n' "$MINT_CIKTI" | sed -n 's/^[[:space:]]*→ //p' | sed 's/  (.*$//' | tail -1)
  if [ -z "$MINT_YOLU" ] || [ ! -f "$MINT_YOLU" ]; then
    echo "🔴 mint token yolunu bildirmedi ya da dosya yok: '${MINT_YOLU}'"
    exit 1
  fi
  if [ ! "$MINT_YOLU" -ef "$TOKEN_FILE" ]; then
    cp -p "$MINT_YOLU" "$TOKEN_FILE"
    echo "   token koşan ağaca taşındı: $TOKEN_FILE"
  fi
fi
TOK=$(cat "$TOKEN_FILE")
if [ ${#TOK} -lt 200 ]; then
  echo "🔴 token kısa (${#TOK} bayt) — geçersiz."
  exit 1
fi
echo "   token uzunluğu ${#TOK} bayt (değer BASILMADI)"
OTURUM_ARG=(-fbCustomToken "$TOK")
fi

# ── 2/4 tohum koşusu: perdeleri "görüldü" işaretle, sonra kapat ────────────
# ── DURUM ÇUBUĞU SABİTLENİR (2026-09-10) ──────────────────────────────────
# B0 kapısı ilk koşusunda terminal 0,158 % · activity 0,309 % ile RET verdi;
# referans 60 sn önce dondurulmuştu ve iki karenin farkı SAAT RAKAMLARIYDI
# (23:22 → 23:23). Piksel-diff'in ölçtüğü şey oyunun değil saatin
# değişimiydi — ölçü kendi gürültüsünü ölçüyordu. Apple'ın kendi sabiti
# (9:41) + dolu pil + tam çubuk: her kare aynı durum çubuğuyla doğar.
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true
echo "== 2/4 perde tohumu =="
xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
sleep 1
# CHW_LANG=tr → uygulama o dilde açılır (ASC dil-başına kare seti için).
#
# 🔴 `-AppleLanguages` YANLIŞ KALDIRAÇ ve bunu bir kare çürüttü (2026-08-26):
# argüman iOS'un SİSTEM dilini etkiler, ama bu uygulama kendi dilini
# `UserDefaults` `app_language` anahtarından okuyor (`LanguageManager`).
# `CHW_LANG=tr` verilip çekilen ilk Forge karesi BAŞTAN SONA İNGİLİZCEYDİ
# ve "TR seti çektim" diye raporlanabilirdi — kare, iddiasının kanıtı
# olmayan bir kareydi ([[feedback_vakum_basari]]).
# ⇒ Dil, uygulamanın KENDİ anahtarına yazılır.
# 🔴 DİL KALDIRACI ÜÇ KEZ YANLIŞ SEÇİLDİ — ölçümle bulundu (2026-08-27):
#
#   1. `-AppleLanguages`  → iOS SİSTEM dili; uygulama kendi anahtarını okuyor.
#   2. `simctl spawn defaults write <bundle>` → SPAWN EDİLEN SÜRECİN tercih
#      alanına yazıyor, uygulamanın sandbox'ına DEĞİL. Ölçüm:
#          spawn defaults read → en      ← yazılan yer
#          container plist     → tr      ← OKUNAN yer
#   3. Container plist'e DOĞRUDAN yazmak → yazım tuttu (geri okundu) ama
#      uygulama yine TR açıldı: `cfprefsd` plist'i önbellekte tutuyor.
#
# ⚠ Ve araç bunca zaman "çalışıyor" sanıldı çünkü cihaz varsayılanı ZATEN
# tr'ydi — cevap her koşuda aynıydı ([[feedback_vakum_basari]]).
# ⚠ Bedeli ASC'de ödenirdi: "EN seti çektim" denip TR kareler yüklenirdi.
#
# ⇒ DOĞRU KALDIRAÇ: `-anahtar değer` LAUNCH ARGÜMANI. iOS bunu
#   `NSUserDefaults`un ARGÜMAN ALANINA koyar ve argüman alanı kalıcı alanı
#   YENER — cfprefsd önbelleği devre dışı kalır. `@AppStorage("app_language")`
#   ve `UserDefaults.standard.string(forKey:)` ikisi de onu görür.
if [ -n "${CHW_LANG:-}" ]; then
  DIL_ARG=(-app_language "$CHW_LANG")
  echo "== dil: $CHW_LANG (launch argümanı — NSUserDefaults argüman alanı) =="
else
  # ⚠ BOŞ DİZİ + `set -u` = macOS bash 3.2'de "unbound variable". Genişletme
  # `${A[@]+"${A[@]}"}` biçiminde yapılır. Bunu ilk yazımda kaçırdım ve
  # VARSAYILAN yolu (CHW_LANG verilmeyen, yani en çok kullanılan yol) kırdım
  # — dil yolunu düzeltirken dilsiz yolu bozmak.
  DIL_ARG=()
fi
xcrun simctl launch "$SIM" "$BUNDLE" ${OTURUM_ARG[@]+"${OTURUM_ARG[@]}"} ${KABUK_ARG[@]+"${KABUK_ARG[@]}"} -seedProbeDefaults -noPushPrompt -noAutoDailyReturn -noAchievementPop ${DIL_ARG[@]+"${DIL_ARG[@]}"} >/dev/null
sleep 6
xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
sleep 1

# ── kare çekici — TEK yerde ────────────────────────────────────────────────
# `terminate` ZORUNLU: çalışan uygulamaya `launch` launch-arg'ları YENİDEN
# UYGULAMAZ (ölçüldü — iki çağrı aynı PID'i döndürüyordu ve probe hiç
# koşmuyordu). Her kare kendi taze sürecinde açılır. B0 modu bu kuralın tam
# üstünde durur: iki kare AYNI süreçte alınsaydı ikinci argüman hiç
# uygulanmaz, iki kare özdeş çıkar ve kapı boşlukta yeşil verirdi.
kare_cek() {   # $1 rota · $2 çıktı png · $3.. ek launch argümanı
  local rota="$1" png="$2"
  shift 2
  xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
  sleep 1
  xcrun simctl launch "$SIM" "$BUNDLE" \
    ${OTURUM_ARG[@]+"${OTURUM_ARG[@]}"} ${KABUK_ARG[@]+"${KABUK_ARG[@]}"} -seedProbeDefaults -noPushPrompt -noAutoDailyReturn -noAchievementPop \
    ${DIL_ARG[@]+"${DIL_ARG[@]}"} -uiProbe "$rota" "$@" >/dev/null
  # ⚠ 10 sn YETMİYOR: taze kurulumdan sonraki İLK açılışta kare yükleme
  # perdesini yakaladı (2026-08-27, ölçüldü — "The Reader on The Keyboard"
  # ekranı çıktı). Perde karesi kanıt DEĞİL; süre soğuk açılışa göre seçilir.
  sleep 16
  # ESKİ KAREYİ SİL: dosyanın VARLIĞI çekimin BAŞARISI değildir. Silinmezse
  # başarısız bir çekim önceki turun karesini "taze" diye ölçtürür.
  rm -f "$png"
  xcrun simctl io "$SIM" screenshot "$png" >/dev/null 2>&1
  [ -f "$png" ] || return 1
  sips -Z 900 "$png" >/dev/null
  return 0
}

# ── 3/4 + 4/4 rota başına ölçüm koşusu + kare ─────────────────────────────
mkdir -p "$OUT_DIR"
CIKIS=0
for ROTA in "${ROTALAR[@]}"; do
  case "$MOD" in

  tek)
    echo "== 3/4 rota: $ROTA =="
    PNG="$OUT_DIR/$ROTA.png"
    if ! kare_cek "$ROTA" "$PNG"; then
      echo "   🔴 kare alınamadı"
      continue
    fi
    echo "== 4/4 $PNG ($(wc -c < "$PNG" | tr -d ' ') bayt) =="
    ;;

  dondur)
    mkdir -p "$REF_DIR"
    REF="$REF_DIR/$ROTA.png"
    # Referansın ÜSTÜNE yazmak, karşılaştırılan şeyi silmektir: sapmış bir
    # kare sessizce "yeni nötr" olurdu. Bilinçli tazeleme açık bayrak ister.
    if [ -f "$REF" ] && [ "${CHW_B0_UST:-0}" != "1" ]; then
      echo "🔴 referans ZATEN VAR: $REF"
      echo "   üstüne yazmak ölçütü değiştirmektir; bilerek istiyorsan:"
      echo "   CHW_B0_UST=1 bash scripts/sim-probe.sh --b0-dondur $ROTA"
      CIKIS=1
      continue
    fi
    echo "== B0 referansı donduruluyor: $ROTA =="
    if ! kare_cek "$ROTA" "$REF" -identityAmbienceLine ""; then
      echo "   🔴 kare alınamadı — referans YAZILMADI"
      CIKIS=1
      continue
    fi
    echo "   ✅ $REF ($(wc -c < "$REF" | tr -d ' ') bayt)"
    echo "   ⚠ BU KARE ARTIK 'NÖTR HÂL BUDUR' DEMEKTİR. Perde/auth/yükleme"
    echo "     ekranı gösteriyorsa ölçüt YANLIŞ dondurulmuş olur — GÖZLE BAK."
    ;;

  ikili)
    mkdir -p "$B0_DIR"
    B0_PNG="$B0_DIR/$ROTA.b0.png"
    B1_PNG="$B0_DIR/$ROTA.$KUSANMA_ORNEGI.png"
    REF="$REF_DIR/$ROTA.png"
    echo "== B0 KAPISI rota: $ROTA =="

    if ! kare_cek "$ROTA" "$B0_PNG" -identityAmbienceLine ""; then
      echo "   🔴 B0 karesi alınamadı"; CIKIS=1; continue
    fi
    if ! kare_cek "$ROTA" "$B1_PNG" -identityAmbienceLine "$KUSANMA_ORNEGI"; then
      echo "   🔴 kuşanma karesi alınamadı"; CIKIS=1; continue
    fi

    # 1) VAKUM KAPISI — önce bu koşar. İki kare ayrışmıyorsa argüman
    #    uygulanmamıştır ve 2. kapı boşlukta yeşil verirdi.
    echo "   [1/2] vakum: kuşanma karesi B0'dan ayrışıyor mu?"
    if ! python3 "$KAPI" --kare-diff "$B0_PNG" "$B1_PNG" --ters; then
      echo "        → rota RET. (Argüman alanı uygulanmıyorsa B0 ölçümü"
      echo "          KANIT DEĞİLDİR; referans karşılaştırması koşturulmaz.)"
      CIKIS=1
      continue
    fi

    # 2) DONDURULMUŞ REFERANS — ölçüt bu koşumun kendi çıktısı DEĞİL.
    echo "   [2/2] B0 karesi dondurulmuş referansla eşleşiyor mu?"
    if [ ! -f "$REF" ]; then
      echo "        🔴 REFERANS YOK: $REF"
      echo "        Eksik referans 'fark yok' DEĞİLDİR. Dondur:"
      echo "        bash scripts/sim-probe.sh --b0-dondur $ROTA"
      CIKIS=1
      continue
    fi
    if ! python3 "$KAPI" --kare-diff "$REF" "$B0_PNG"; then
      echo "        → rota RET: kuşanmamış hâl dondurulmuş nötr kareden sapmış."
      CIKIS=1
      continue
    fi
    echo "   ✅ $ROTA: B0 nötr (kareler $B0_DIR)"
    ;;

  esac
done

if [ "$MOD" = "tek" ]; then
  echo "== PROBE OK — kareler $OUT_DIR =="
  echo "   ⚠ KARE, YÜZEYİN KANITIDIR ANCAK O YÜZEYİ GÖSTERİYORSA. Perde ya da"
  echo "     auth ekranı çıktıysa kanıt DEĞİLDİR; öyle raporlanmaz."
else
  echo "== B0 KAPISI BİTTİ — çıkış $CIKIS =="
fi
exit $CIKIS
