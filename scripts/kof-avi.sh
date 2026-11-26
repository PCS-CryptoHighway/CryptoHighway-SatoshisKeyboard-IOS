#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# KOF AVI — "bir şey oldu, ne hissettim?" sorusunun MAKİNE İKİZİ (2026-09-18)
# ═══════════════════════════════════════════════════════════════════════════
#
#   bash scripts/kof-avi.sh <rota> <tapAdı>
#   bash scripts/kof-avi.sh store "Restore Purchases"
#   CHW_SIM=<udid> bash scripts/kof-avi.sh settings "Check for Updates"
#
# ═══ NİYE VAR — T28 ════════════════════════════════════════════════════════
# Reader: *"bendeki alet sende var."* Kofluğu (içi boşluğu) "ölçülemez, çünkü
# bir HİStir" diye yazmıştım. Yanlıştı: hissin gözlenebilir bir ikizi var.
#
#   Bir şeye bas. Ekran DEĞİŞMİYORSA → o an KOFTUR.
#
# Bu betik onu ölçer. Ölçtüğü şey "bug" değil: düğme çalışıyor olabilir,
# çökme yok, log temiz — ama oyuncunun tarafında HİÇBİR ŞEY OLMUYOR. Kırık
# bug oyuncuyu kızdırır ve oyuncu kalır; kof an oyuncuyu sessizce gönderir.
#
# ═══ NASIL ÖLÇER — ÜÇ KARE, İKİ KARŞILAŞTIRMA ══════════════════════════════
#   A1 = rota açılır, tap YOK            ┐ ikisi arası fark = TABAN GÜRÜLTÜ
#   A2 = rota açılır, tap YOK            ┘ (parçacık · nefes · sayaç · FPS)
#   B  = rota açılır, `-probeTap <ad>`   → A2 ile farkı = SİNYAL
#
#   HÜKÜM:  sinyal ≥ taban × KAT  ⇒ DOLU  (eylem gerçekten bir şey yaptı)
#           sinyal <  taban × KAT  ⇒ 🔴 KOF
#
# 🔴 TABAN ÖLÇÜLMEDEN HÜKÜM VERİLMEZ. `scripts/piksel-diff.py`nin kendi
#   dersi: aynı build'in iki ardışık karesi %1,71 fark verdi. Sabit eşikle
#   bakan bir kapı, canlı bir ekranda her eylemi "dolu" sayardı — araç koşar,
#   sayı üretir, sayı YANLIŞ SORUYA cevaptır ([[feedback_vakum_basari]]).
#   Taban, sinyalle AYNI YOLDAN ölçülür (aynı launch, aynı bekleme, aynı
#   durum çubuğu); yoksa gürültü sinyalden farklı koşulda ölçülmüş olur.
#
# ═══ ÜÇ HÂL — VE ÜÇÜNCÜSÜ SESSİZ GEÇİLMEZ ══════════════════════════════════
#   DOLU        (0) eylem etki üretti
#   KOF         (1) eylem TETİKLENDİ ama ekran kıpırdamadı
#   ÖLÇÜLEMEDİ  (2) tap BULUNAMADI · log okunamadı · kare alınamadı
#
# ⚠ (2) ASLA (1) diye raporlanmaz. "Dokunacak şeyi bulamadım" ile "dokundum,
#   hiçbir şey olmadı" aynı şekle sahip olsaydı, alet kendi körlüğünü bulgu
#   diye satardı. `[probe] tap … → OK` satırı GÖRÜLMEDEN kof hükmü YOK.
#
# ⚠ KOF HÜKMÜNÜN SINIRI (bilerek yazılı): bu alet EKRANI ölçer. Ses, titreşim
#   ve sunucuya giden istek bu ölçünün DIŞINDADIR — ekranı değişmeyen bir
#   eylem ses çıkarıyor olabilir. Bu yüzden çıktı "KOF" der, "bozuk" demez:
#   hüküm kare + kod okumayla birlikte kurulur ([[feedback_nobet_sadakati]]).
# ═══════════════════════════════════════════════════════════════════════════
set -euo pipefail

KOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE=com.pcs.cryptohighway
: "${DEVELOPER_DIR:=/Applications/Xcode.app/Contents/Developer}"
export DEVELOPER_DIR
KAT="${KOF_KAT:-3}"          # sinyal, tabanın kaç katı olmalı
BEKLE="${KOF_BEKLE:-16}"     # kare öncesi bekleme (soğuk açılış + sunucu)

if [ "$#" -lt 2 ]; then
  echo "kullanım: bash scripts/kof-avi.sh <rota> <tapAdı>"; exit 2
fi
ROTA="$1"; TAP="$2"; shift 2

# İKİ TETİKLEME YOLU:
#   <ad>          → `-probeTap <ad>`   (a11y kimliği/etiketi olan öğe)
#   sheet:<ad>    → `-probeSheet <ad>` (dokunuşun ARKASINDAKİ sayfa)
# Sheet yolu, `-probeTap`in SwiftUI'da tutmadığı durumlar için ProbeGestures'ta
# zaten var (lfaTutorial · streakTutorial) ve BİLİNEN-DOLU kontrolü olarak
# kullanılır: bir sayfa açılıyorsa ekran kesinlikle değişir. Alet önce kendi
# üzerinde sınanır — yeşil veren bir alet, doğru yeşil verdiğini kanıtlamalı.
MOD=tap
HEDEF="$TAP"
case "$TAP" in
  sheet:*)  MOD=sheet;  HEDEF="${TAP#sheet:}" ;;
  # action:  → ProbeActions kaydındaki eylemi ADIYLA çağırır (2026-09-18).
  #   a11y ağacına HİÇ bakmaz; `-probeTap`in SwiftUI'da tutmadığı yerde tek
  #   sağlam yol budur ve para yolundaki düğmeler buradan ölçülür.
  action:*) MOD=action; HEDEF="${TAP#action:}" ;;
esac

# ── sim ────────────────────────────────────────────────────────────────────
if [ -n "${CHW_SIM:-}" ]; then
  SIM="$CHW_SIM"
else
  SIM=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  [ -n "$SIM" ] || { echo "🔴 booted simülatör YOK. CHW_SIM=<udid> ver."; exit 2; }
fi
echo "== sim: $SIM · rota: $ROTA · tap: $TAP =="

# ── 0) TAZELİK KAPISI — kare DERLENMİŞ kodun kanıtıdır ─────────────────────
# shellcheck source=scripts/tazelik-kapisi.sh
. "$KOK/scripts/tazelik-kapisi.sh"
tazelik_kapisi "$SIM" "$BUNDLE" "$KOK" || exit 2

# ── 1) token (50 dk kuralı — sim-probe.sh ile aynı) ────────────────────────
TOKEN_FILE="$KOK/.sim-token"
# Sim hesabı burada ÇÖZÜLMEZ (#509): mint kendisi çözer — CHW_SIM_EMAIL →
# ~/sk-data/sim-hesap → açık hata (Server scripts/sim-hesap.sh). Tek kural,
# tek kaynak; dosya yoksa mint rc≠0 döner ve bu betik de durur.
MINT="$KOK/../CryptoH1/CryptoHighwayServer/scripts/mint-sim-token.sh"
TAZE=0
if [ -f "$TOKEN_FILE" ]; then
  YAS=$(( $(date +%s) - $(stat -f %m "$TOKEN_FILE") ))
  [ "$YAS" -lt 3000 ] && TAZE=1
fi
if [ "$TAZE" -eq 0 ]; then
  [ -f "$MINT" ] || { echo "🔴 mint script yok: $MINT"; exit 2; }
  bash "$MINT"
fi
TOK=$(cat "$TOKEN_FILE")     # ⚠ DEĞER BASILMAZ
[ ${#TOK} -ge 200 ] || { echo "🔴 token kısa (${#TOK} bayt) — geçersiz."; exit 2; }
echo "   token uzunluğu ${#TOK} bayt (değer BASILMADI)"

# ── 2) durum çubuğu sabitlenir — saat rakamı gürültüdür ────────────────────
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1 || true

OUT="$KOK/karne/kof/${ROTA}-$(echo "$TAP" | tr ' /:' '___')"
mkdir -p "$OUT"

# ── kare çekici — her kare KENDİ TAZE SÜRECİNDE ────────────────────────────
# `terminate` zorunlu: çalışan uygulamaya `launch` argümanları YENİDEN
# uygulamaz (sim-probe.sh'te ölçülmüş). Bu betik için ölümcül olurdu: tap'siz
# ve tap'li kare aynı süreçte alınsaydı ikisi ÖZDEŞ çıkar ve HER eylem
# "kof" görünürdü — aracın en kötü yalanı.
kare_cek() {   # $1 png · $2.. ek launch argümanı
  local png="$1"; shift
  xcrun simctl terminate "$SIM" "$BUNDLE" 2>/dev/null || true
  sleep 1
  xcrun simctl launch "$SIM" "$BUNDLE" \
    -fbCustomToken "$TOK" -seedProbeDefaults -noPushPrompt -noAutoDailyReturn \
    -noAchievementPop -uiProbe "$ROTA" "$@" >/dev/null
  sleep "$BEKLE"
  rm -f "$png"                      # dosyanın VARLIĞI çekimin BAŞARISI değildir
  xcrun simctl io "$SIM" screenshot "$png" >/dev/null 2>&1
  [ -f "$png" ] || return 1
  sips -Z 900 "$png" >/dev/null
  return 0
}

oran_oku() {   # $1 önce · $2 sonra → stdout: sapma yüzdesi
  # 🔴 BU FONKSİYON İLK YAZIMDA BETİĞİ SESSİZCE ÖLDÜRDÜ (2026-09-18, rota `lfa`).
  #   `piksel-diff.py` bir KAPIdır: çıkış kodu 1 = *"fark gerçek"* HÜKMÜdür,
  #   bir hata değil. `set -euo pipefail` altında o kod boru hattını düşürür,
  #   komut ikamesi başarısız sayılır ve betik TEK SATIR BASMADAN exit 1 verir.
  #   ⚠ Ve kusur İLK KOŞUMDA GÖRÜNMEDİ: durağan `settings` ekranında fark %0
  #   olduğu için kapı 0 dönüyordu. Canlı bir ekranda ilk kez ısırdı.
  #   ⇒ Bir HÜKMÜ hata sanmak — tam da bu aletin avladığı sınıftan bir kusur:
  #     araç "çalıştı" görünüyordu çünkü sessizce hiçbir şey söylemiyordu.
  local cikti
  cikti=$(python3 "$KOK/scripts/piksel-diff.py" "$1" "$2" 2>/dev/null || true)
  echo "$cikti" | grep "sapan" | grep -oE '\(%[0-9.]+\)' | tr -d '(%)' || true
}

# ── 3) TABAN GÜRÜLTÜ — iki tap'siz kare ────────────────────────────────────
echo "== 1/3 taban gürültü (iki tap'siz kare) =="
kare_cek "$OUT/a1.png" || { echo "🔴 ÖLÇÜLEMEDİ: a1 karesi alınamadı"; exit 2; }
kare_cek "$OUT/a2.png" || { echo "🔴 ÖLÇÜLEMEDİ: a2 karesi alınamadı"; exit 2; }
TABAN=$(oran_oku "$OUT/a1.png" "$OUT/a2.png")
[ -n "$TABAN" ] || { echo "🔴 ÖLÇÜLEMEDİ: taban gürültü okunamadı"; exit 2; }
echo "   taban gürültü: %$TABAN"

# 🔴 TABAN SIFIR TUZAĞI — İLK KOŞUMDA YAKALANDI (2026-09-18, `settings`).
#   Durağan bir ekranda iki kare BİREBİR aynı çıkar ⇒ taban %0,0000. Hüküm
#   `sinyal >= taban × kat` olduğu için sınır da 0 olur ve `0 >= 0` DOĞRUdur:
#   yani HİÇ DEĞİŞMEYEN bir eylem bile "DOLU" raporlanırdı — aracın
#   verebileceği en kötü yalan, çünkü tam da aramaya çıktığı şeyi gizler.
#   ⇒ Taban altına bir TABAN konur: piksel-diff'in kendi varsayılan eşiği
#   (%0,1). Sinyal bunun altındaysa "ölçülebilir etki" denemez.
TABAN_ALT=0.1
if python3 -c "import sys; sys.exit(0 if float('$TABAN') < $TABAN_ALT else 1)"; then
  echo "   ⚠ taban %$TABAN < %$TABAN_ALT (durağan ekran) ⇒ taban %$TABAN_ALT'e yükseltildi"
  TABAN=$TABAN_ALT
fi

# ── 4) SİNYAL — aynı rota, bu kez tap'li ───────────────────────────────────
# ⚠ `${MOD^}` KULLANILMAZ: macOS'un bash'i 3.2 ve büyük-harf genişletmesi yok.
case "$MOD" in
  sheet)  BAYRAK=-probeSheet ;;
  action) BAYRAK=-probeAction ;;
  *)      BAYRAK=-probeTap ;;
esac
echo "== 2/3 eylem karesi ($BAYRAK \"$HEDEF\") =="
# `-probeActionList` HER koşumda gönderilir: "bulunamadı" denirken kayıtta NE
# OLDUĞU log'a düşsün. Yokluğun sebebi (ad yanlış mı, kayıt hiç yok mu) ancak
# böyle ayrılır — yoksa iki ayrı kusur tek satıra sıkışır.
kare_cek "$OUT/b.png" "$BAYRAK" "$HEDEF" -probeActionList || { echo "🔴 ÖLÇÜLEMEDİ: b karesi alınamadı"; exit 2; }

# ── 5) VAKUM KAPISI — tap GERÇEKTEN tetiklendi mi ──────────────────────────
LOG=$(xcrun simctl spawn "$SIM" log show --style compact --last 120s \
        --predicate 'eventMessage CONTAINS "[probe]"' 2>/dev/null | tail -20 || true)
echo "$LOG" > "$OUT/probe.log"
if ! echo "$LOG" | grep -q "$MOD .* → OK"; then
  # ⚠ TEK TIRNAK ZORUNLU: ilk yazımda ters tırnak kullandım ve bash onu KOMUT
  #   diye çalıştırdı ("[probe]: command not found") — hata mesajının kendisi
  #   bozuldu. Aracın hata yolu da bir yoldur ve o da sınanır.
  echo '🔴 ÖLÇÜLEMEDİ — "[probe] … → OK" satırı YOK.'
  echo "   Görülen: $(echo "$LOG" | grep 'tap' | tail -1)"
  echo "   Bu bir KOF hükmü DEĞİLDİR: dokunulacak öğe bulunamadıysa ekranın"
  echo "   kıpırdamaması BEKLENEN şeydir."
  echo "   ÖNCE HEDEFİ SORGULA: aradığın ad gerçekten TETİKLENEBİLİR bir şey mi?"
  echo "   (2026-09-18'de tam bu tuzağa düştüm: tek a11y kimliği olan"
  echo "    'purchase.economy.contract' bir Text'tir — düğme değil. Sonucu"
  echo "    mekanizma hakkında kanıt sanmak YANLIŞ hüküm üretir.)"
  echo "   İKİNCİ İHTİMAL (depoda 2026-09-04 ölçümü): SwiftUI'da a11y düğümleri"
  echo "   yalnız bir a11y istemcisi bağlıyken kurulur; UITest hedefi de yok."
  echo "   ⇒ Sağlam yol: -probeSheet emsali DEBUG-only EYLEM KAYDI"
  echo "     (-probeAction <ad>) — eylemi a11y'den bağımsız tetikler."
  exit 2
fi
echo "   ✓ tap tetiklendi (log doğruladı)"

# ── 6) HÜKÜM ───────────────────────────────────────────────────────────────
echo "== 3/3 hüküm =="
set +e
python3 "$KOK/scripts/piksel-diff.py" "$OUT/a2.png" "$OUT/b.png" --taban "$TABAN" --kat "$KAT"
DIFF=$?
set -e

# ⚠ EXIT KODU BİLEREK TERS ÇEVRİLİYOR: piksel-diff "RET(1)" derken *fark
#   gerçek* demektir — bizim için bu İYİ haberdir (eylem doluydu).
{
  echo "KOF AVI KARNESİ — $(date '+%Y-%m-%d %H:%M')"
  echo "rota: $ROTA · tap: $TAP · taban: %$TABAN · kat: $KAT"
} > "$OUT/karne.txt"

case "$DIFF" in
  1) echo "✅ DOLU — eylem ekranda ölçülebilir bir etki üretti."
     echo "SONUÇ: DOLU" >> "$OUT/karne.txt"; exit 0 ;;
  0) echo "🔴 KOF — tap TETİKLENDİ ama ekran taban gürültüsü kadar bile değişmedi."
     echo "   (Ses/titreşim/ağ bu ölçünün dışındadır; hüküm kare + kod ile kurulur.)"
     echo "SONUÇ: KOF" >> "$OUT/karne.txt"; exit 1 ;;
  *) echo "🔴 ÖLÇÜLEMEDİ — piksel-diff karşılaştıramadı."
     echo "SONUÇ: ÖLÇÜLEMEDİ" >> "$OUT/karne.txt"; exit 2 ;;
esac
