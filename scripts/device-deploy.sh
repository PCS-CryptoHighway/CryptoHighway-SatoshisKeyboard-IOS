#!/bin/bash
# CryptoHighway — iPhone Air'e TEK KOMUTLA build + kur + zorla yeniden başlat.
#
# NEDEN BU YOL (2026-08-12'de ölçüldü):
#   `xcodebuild -destination "id=<udid>"` bu makinede takılı bir hazırlık
#   durumuna düşüyor:
#     "UstaReader may need to be unlocked to recover from previously
#      reported preparation errors"
#   ve `devicectl` cihazı "available (paired)" gösterse bile destination
#   çözümleyicisi zaman aşımına uğruyor. Çözüm: o çözümleyiciyi ATLA —
#   `generic/platform=iOS` ile derle, `devicectl` ile kur. Kablosuz çalışır.
#
# FİZİKSEL ÖN KOŞUL (atlanamaz, otomatikleştirilemez):
#   Telefon UYANIK + KİLİDİ AÇIK + Mac ile aynı ağda.
#   `installd` kilitli cihazda kurulumu reddeder. Teşhis tablosu:
#     IXRemoteErrorDomain error 6  "Connection interrupted"  → EKRAN KİLİTLİ
#     Network.NWError error 60     "Operation timed out"     → CİHAZ AĞDAN DÜŞTÜ
#     CoreDeviceError 3002                                   → kurulum yarıda kesildi
#
# KULLANIM:
#   bash scripts/device-deploy.sh              # Debug (uiProbe/HUD çalışır)
#   bash scripts/device-deploy.sh --release    # Release (fps/hitch ölçümü için)
#
# ÖLÇÜM NOTU: plan §F0-C'nin cihaz tabanı YALNIZ Release'te alınır
# (simülatör davranış kanıtlar; fps/hitch yalnız cihazda).

set -e
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
DEVICE=${CHW_DEVICE:-A94F063D-2320-510B-99EB-8BA6FC6898E2}
BUNDLE=com.pcs.cryptohighway
CONFIG=Debug
[ "$1" = "--release" ] && CONFIG=Release
DD=${CHW_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/chw-device}

# ── 🔴 KAPI 0/4 — DİL BÜTÜNLÜĞÜ · İKİZ (2026-08-22 eklendi) ──────────────────
#
# KUSUR NEYDİ: strings_doctor bir NÖBET'ti ama bir KAPI değildi — hiçbir
#   commit/build/teslim adımı onu koşmuyordu (ölçüm ve tam gerekçe ikizinde:
#   scripts/testflight.sh SEMBOL `KAPI 0/3 — DİL BÜTÜNLÜĞÜ`).
#
# NEDEN İKİZİ DE: bu depoda tek yerde kapatılan kusur İKİZİNDE yaşıyor —
#   VerifyEmail ↔ ForgotPasswordVerify bir turda İKİ kusur verdi. Cihaza kurulan
#   build de bir TESLİMDİR; dil kırığı önce burada görünmeli, TestFlight'ta değil.
#
# NEDEN CİHAZ KONTROLÜNDEN ÖNCE: dil bütünlüğü bir DEPO özelliğidir, donanım
#   istemez. (a) Telefonu uyandırmadan önce kırmızı yanar — ucuz geri bildirim;
#   (b) kapının KENDİSİ telefonsuz sınanabilir. Yalnız cihaz takılıyken
#   koşabilen bir kapıyı kimse doğrulayamaz, doğrulanmayan kapı zamanla söker.
#
# NEDEN BORU YOK: `… | tail` pipeline'ın exit kodunu tail'inkine çevirir ve kapı
#   sessizce yeşil yanar — bu betiğin 3/4 adımı o dersi zaten taşıyor
#   ("BAŞARIYI VARSAYMA, ÖLÇ": kurulum düşse bile "CİHAZ DEPLOY OK" basılıyordu).
ROOT=$(cd "$(dirname "$0")/.." && pwd)   # betik başka dizinden de çağrılabilir
DOCTOR="$ROOT/tools/i18n/strings_doctor.py"
# VAKUM (1) — araç yoksa kapı ATLANMAZ; eksik yorumlayıcı (exit 127) de KIRMIZI.
[ -f "$DOCTOR" ] || { echo "🔴 $DOCTOR YOK — dil kapısı KOŞULAMADI; build BAŞLATILMADI"; exit 1; }
# VAKUM (2) — doctor'ın KENDİ boşluğu: SEMBOL `def parse` içinde
#   `if not os.path.exists(path): return out` → var olmayan tablo BOŞ SÖZLÜK
#   sayılır ve SİLİNMİŞ dil TEMİZ dil gibi görünür. Tablolar burada çivilenir.
for T in "$ROOT/CryptoHighway/Localization/en.lproj/Localizable.strings" \
         "$ROOT/CryptoHighway/Localization/tr.lproj/Localizable.strings"; do
  [ -s "$T" ] || { echo "🔴 $T yok ya da BOŞ — doctor bunu 'temiz' sayar; build BAŞLATILMADI"; exit 1; }
done
echo "== 0/4 dil kapısı (strings_doctor --strict) =="
python3 "$DOCTOR" --strict || {
  echo "🔴 DİL KAPISI KIRMIZI (yukarıdaki bloklayıcı sınıf / kırılmış cırcır) — build/kurulum BAŞLATILMADI"
  echo "   Kapı olmasaydı build GEÇER, telefona kurulur ve kusur yalnız ekranda görünürdü."; exit 1; }
# ─────────────────────────────────────────────────────────────────────────────

echo "== 1/4 cihaz erişilebilir mi =="
# ─────────────────────────────────────────────────────────────────────────────
# YALANCI-KAPI DERSİ, ÜÇÜNCÜ TUR (2026-08-17) — VE BU KEZ TERS YÖNDE.
#
# 1. tur (yalancı POZİTİF): `grep -o "available[^ ]*"` "unavailable" kelimesinin
#    İÇİNDEKİ "available"ı yakalıyordu → cihaz erişilemezken kapı geçiyor, hata
#    sonra CoreDevice 1011 olarak patlıyordu.
# 2. tur: düzeltme bir revert'le silindi (arşiv notu İŞ-1B/2), 1. tur geri geldi.
# 3. tur (yalancı NEGATİF — bugün): düzeltme `\b(un)?available\b` idi, yani
#    sözlüğü İKİ KELİMEYE çivilemişti. `devicectl` cihazı **`connected`** diye
#    bildiriyor; regex HİÇBİR ŞEY bulamayınca STATE boş kalıyor ve kapı
#    "görünmüyor" deyip GERÇEKTEN BAĞLI CİHAZI REDDEDİYORDU.
#    Ölçüldü (2026-08-17): satır `… A94F063D-… connected iPhone Air`,
#    regex çıktısı BOŞ. Bu yüzden bir turun tamamı "telefon erişilemez" diye
#    raporlandı — oysa telefon oradaydı.
#
# 🔴 DERS: durum SÖZLÜĞÜ Apple'ın elinde ve GENİŞLİYOR. Beyaz listeye çivilenen
# kapı, sözlük her genişlediğinde işi TAMAMEN durdurur. Doğru asimetri:
#
#   · BİLİNEN-KÖTÜ (`unavailable`) → HIZLI RED, sebebini söyle.
#   · BİLİNEN-İYİ (`available` · `connected`) → geç.
#   · TANIMADIĞIM KELİME → UYAR ve DEVAM ET. Hükmü kuruluma bırak: install
#     komutu kullanılamayan cihazda ZATEN gürültülü patlar (aşağıda 3/4 adımı
#     onu yakalıyor ve logluyor). Bilinmeyen kelimede durmak, ölçemediğim bir
#     şey için tüm işi bloklamaktır.
# ─────────────────────────────────────────────────────────────────────────────
# ─────────────────────────────────────────────────────────────────────────────
# 🔴 METİN TABLOSU YALNIZ BİR ADI BASIYOR (2026-09-15 · hüküm 21.245)
#    Eski hâl `$DEVICE`i `devicectl list devices`ın METİN tablosunda arıyordu.
#    O tablo `identifier`ı DEĞİL `udid`i basar ve bu cihazın ikisi FARKLI:
#        identifier A94F063D-2320-510B-99EB-8BA6FC6898E2   ← betiğin tuttuğu
#        udid       00008150-00180C8C34F8401C              ← tablonun bastığı
#    ⇒ Telefon BAĞLIYKEN "Cihaz LİSTEDE YOK" dedi ve deploy hiç koşmadı.
#    Tespit artık ALANDAN okunur; `identifier` VEYA `udid` eşleşmesi kabul
#    edilir ve durum `tunnelState`ten gelir (awk ile kolon saymak, tablonun
#    düzenine bağımlı İKİNCİ BİR SÖZLÜKTÜR).
# ─────────────────────────────────────────────────────────────────────────────
DEV_JSON="$(mktemp -t chw-dev)"
xcrun devicectl list devices --json-output "$DEV_JSON" >/dev/null 2>&1
STATE=$(DEV_JSON="$DEV_JSON" DEVICE="$DEVICE" python3 -c '
import json, os, sys
try:
    d = json.load(open(os.environ["DEV_JSON"]))
except Exception:
    sys.exit(0)
hedef = os.environ["DEVICE"]
for c in d.get("result", {}).get("devices", []):
    h = c.get("hardwareProperties", {})
    if hedef in (c.get("identifier"), h.get("udid")):
        print(c.get("connectionProperties", {}).get("tunnelState", "bilinmiyor"))
        break
')
rm -f "$DEV_JSON"
if [ -z "$STATE" ]; then
  echo "🔴 Cihaz LİSTEDE YOK (identifier/udid: $DEVICE)."
  echo "   Telefonu uyandır, kilidini aç ya da Mac ile aynı ağda olduğunu doğrula."
  echo "   ⚠ Kurulum KABLOSUZ çalışır; kablo şart değildir."
  exit 1
fi
case "$STATE" in
  unavailable)
    echo "🔴 Cihaz erişilebilir DEĞİL (state: unavailable)."
    echo "   Telefonu uyandır, kilidini aç, kabloyu tak ya da Mac ile aynı ağda olduğunu doğrula."
    exit 1
    ;;
  available|connected)
    echo "   $STATE"
    ;;
  *)
    echo "   ⚠ TANIMADIĞIM DURUM: '${STATE:-boş}' — bilinen-kötü değil, DEVAM EDİLİYOR."
    echo "     Hüküm kuruluma bırakıldı (3/4 adımı patlarsa sebebini loglar)."
    echo "     Sözlük genişlediyse bu satır case'e eklenmeli."
    ;;
esac

echo "== 2/4 build ($CONFIG) =="
# ─────────────────────────────────────────────────────────────────────────────
# 🔴 BAYAT .app KURULDU (2026-09-15 · hüküm 21.258) — İKİ KUSUR ÜST ÜSTE
#
# ① BORU ÇIKIŞ KODUNU YUTUYORDU. Eski hâl `xcodebuild ... | grep ...` idi.
#    Bir boru hattının çıkış kodu SON komuttan gelir; build DÜŞSE de adım
#    geçti. Bu dosyanın 50. satırı "NEDEN BORU YOK" diye bu dersi YAZIYOR —
#    ama ders 3/4'e uygulanmış, 2/4'e uygulanmamıştı. (İkiz kural tek dosyada.)
#
# ② VARLIK TAZELİK DEĞİLDİR. Kapı yalnız ".app klasörü VAR mı?" diye
#    soruyordu. VARDI — ÖNCEKİ başarılı build'den kalmaydı. Betik o bayat
#    .app'i kurmaya çalıştı ve cihaz "imza doğrulanamadı" dedi.
#    ⇒ Ekrana düşen SON hata imza hatasıydı; ASIL sebep (derleme düştü) üç
#      satır yukarıda gömülüydü. Sona bakan teşhis YANLIŞ sınıfı bulurdu.
#
# ÇARE: çıkış kodu doğrudan okunur (boru yok, çıktı dosyaya) VE .app bu
#       build'in BAŞLANGICINDAN yeni olmalı.
# ─────────────────────────────────────────────────────────────────────────────
BUILD_LOG="$(mktemp -t chw-build)"
set +e
xcodebuild -scheme CryptoHighway -configuration "$CONFIG" \
  -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
  -allowProvisioningUpdates build > "$BUILD_LOG" 2>&1
BUILD_KOD=$?
set -e
grep -E "error:|BUILD (SUCCEEDED|FAILED)" "$BUILD_LOG" | grep -v AssetCatalog || true

if [ "$BUILD_KOD" -ne 0 ]; then
  echo "🔴 BUILD DÜŞTÜ (xcodebuild çıkış $BUILD_KOD) — kurulum DENENMEDİ."
  echo "   Tam günlük: $BUILD_LOG"
  echo "   ⚠ Eski .app diskte durabilir; onu kurmak bayat kodu telefona basmak olur."
  exit 1
fi

APP="$DD/Build/Products/$CONFIG-iphoneos/CryptoHighway.app"
if [ ! -d "$APP" ]; then
  echo "🔴 .app üretilmedi: $APP"
  exit 1
fi
# ─────────────────────────────────────────────────────────────────────────────
# 🔴 TAZELİK KAPISININ İLK HÂLİ YANLIŞ ALARM VERDİ (2026-09-15 · hüküm 21.260)
#
# İlk hâl "ikili BU build başladıktan SONRA mı yazıldı" diye soruyordu. Kayıt
# yapılıp yeniden kurulunca build GEÇTİ ama kapı "BAYAT" deyip kurmadı. ÖLÇÜLDÜ:
#   ikili 16:54:17 · önceki başarılı build 16:54:22'de bitti ·
#   MainTabView.swift 16:51:47 · bu build'in tam günlüğü: 0 derleme, 0 bağlama.
# ⇒ Derleyici "her şey güncel" dedi ve ikiliyi yeniden BAĞLAMADI — kayıt dosya
#   İÇERİĞİNİ değiştirmez. İkili güncel kaynağı ZATEN taşıyordu.
#
# Kapı iki ayrı durumu karıştırıyordu:
#   (a) build DÜŞTÜ, eski .app duruyor → bayat   (bunu artık çıkış kodu yakalıyor)
#   (b) build GEÇTİ, yapacak iş yoktu  → GÜNCEL  (ilk kapı bunu da reddediyordu)
#
# İlk kapının mutasyonu 2/2 geçmişti ama yalnız HAYAL ETTİĞİM durumu sınıyordu
# (bayat ↔ yeni derlenmiş). Gerçeğin ürettiği üçüncüyü — "geçti ama iş yoktu" —
# hiç sınamamıştı. Kapı doğduğu arızaya karşı değil, BAŞARI yollarına karşı da
# sınanır.
#
# DOĞRU SORU derleme aracının kendi sorusu: İKİLİDEN YENİ BİR GİRDİ VAR MI?
# Varsa ikili o değişikliği taşımıyor → bayat. Yoksa, ne zaman yazılmış olursa
# olsun, güncel kaynağın ürünüdür.
#
# ⚠ KAPSAM (bir SINIR, gizlenmez): yalnız Swift kaynağı → ana ikili. Metal,
#   görsel, metin ve plist AYRI ürün dosyalarına gider ve ana ikiliyi yeniden
#   bağlamaz; bu kapı onları ÖLÇMEZ. Build'in düşmesini zaten çıkış kodu yakalar.
# ─────────────────────────────────────────────────────────────────────────────
TAZELIK_KOK="$(cd "$(dirname "$0")/.." && pwd)"
BAYAT_GIRDI="$(find "$TAZELIK_KOK/CryptoHighway" -type f -name '*.swift' -newer "$APP/CryptoHighway" 2>/dev/null | head -1)"
if [ -n "$BAYAT_GIRDI" ]; then
  echo "🔴 .app BAYAT — ikiliden YENİ bir Swift girdisi var, ikili onu taşımıyor:"
  echo "   $BAYAT_GIRDI"
  echo "   Build 'başarılı' dedi ama bu değişikliği ikiliye yansıtmadı. Kurulum DENENMEDİ."
  exit 1
fi
echo "   ✓ .app güncel (ikiliden yeni Swift girdisi yok)"

echo "== 3/4 kurulum =="
# BAŞARIYI VARSAYMA, ÖLÇ (2026-08-12): ilk sürüm kurulum DÜŞSE BİLE
# "CİHAZ DEPLOY OK" basıyordu — çünkü hatalar `| tail` boruşunun içinde
# kalıyor ve `set -e` onları görmüyor. Yalan söyleyen bir kapı, kapı değildir.
INSTALL_LOG=$(mktemp)
if xcrun devicectl device install app --device "$DEVICE" "$APP" > "$INSTALL_LOG" 2>&1; then
  tail -3 "$INSTALL_LOG"
else
  echo "🔴 KURULUM DÜŞTÜ:"
  grep -E "ERROR|error [0-9]+" "$INSTALL_LOG" | head -4
  case "$(cat "$INSTALL_LOG")" in
    *"IXRemoteErrorDomain error 6"*|*"disconnected immediately"*)
      echo "   → TEŞHİS: telefonun EKRANI KİLİTLİ. Kilidi aç ve ekranı açık tut." ;;
    *"NWError error 60"*)
      echo "   → TEŞHİS: cihaz AĞDAN DÜŞTÜ (uyku/Wi-Fi). Uyandır, aynı ağı doğrula." ;;
    # 🔴 2026-08-24 — 1/4 kapısı `available` dedi, 3/4 kurulumu 1011 ile düştü.
    # Kapı YALAN SÖYLEMEDİ: cihaz kontrol anında gerçekten erişilebilirdi;
    # aradaki ~3 dakikalık RELEASE BUILD'i sırasında bağlantı koptu. Yani bu
    # bir YARIŞ, bir kapı kusuru değil — ve kapıyı sıkılaştırmak onu kapatmaz
    # (kontrol ile install arasında her zaman bir aralık kalır). Kapanabilecek
    # tek şey TEŞHİSTİ: ham `error 1011` okuyan biri kapının yalan söylediğini
    # sanıp yanlış yeri onarır.
    *"CoreDeviceError error 1011"*|*"unable to locate a device matching"*)
      echo "   → TEŞHİS: cihaz BUILD SIRASINDA KAYBOLDU (1011)."
      echo "     Kapı geçerken erişilebilirdi; Release build'i ~3 dk sürüyor ve"
      echo "     o aralıkta telefon uyudu / kablo çıktı / ağ değişti."
      echo "     ⚠ Kapıyı suçlama: 1/4 ölçümü o AN doğruydu. Telefonu uyandır,"
      echo "     ekranı açık tut ve komutu TEKRARLA — build önbellekten gelir." ;;
    *) echo "   → Ham hata yukarıda." ;;
  esac
  # 🔴 DÜŞEN KURULUM DA DEFTERE YAZILIR (2026-09-09, ÜÇÜNCÜ ders).
  #
  # Bu betik "kurulum ile başlatma AYRI olgulardır" dersini bir kez zaten
  # öğrenmişti (aşağıdaki blok) — ama dersi yalnız BAŞARILI kuruluma
  # uyguladı. Düşen kurulum `exit 1` ile buradan çıkıyor ve deftere HİÇ İZ
  # BIRAKMIYORDU. Sonuç: "hiç denenmedi" ile "denendi, telefonun ekranı
  # kilitliydi" defterde AYNI şekle sahip. Bir ders bir YORUMDA kalırsa
  # ikinci kez kırılır ([[feedback_hatirlamak_mekanizma_degil]]).
  #
  # Satır: `<build> <ISO> kurulamadi-<sebep> <sha>` — sebep sınıflandırılmış
  # (kilitli · agdan-dustu · kayboldu · siniflandirilamadi). Kapı bu satırı
  # KURULUM SAYMAZ; yalnız operatöre NİYE olmadığını söyler.
  case "$(cat "$INSTALL_LOG")" in
    *"IXRemoteErrorDomain error 6"*|*"disconnected immediately"*) SEBEP=kilitli ;;
    *"NWError error 60"*) SEBEP=agdan-dustu ;;
    *"CoreDeviceError error 1011"*|*"unable to locate a device matching"*) SEBEP=kayboldu ;;
    *) SEBEP=siniflandirilamadi ;;
  esac
  BUILD_NO_H=$(grep -m1 'CURRENT_PROJECT_VERSION = ' \
    "$(dirname "$0")/../CryptoHighway.xcodeproj/project.pbxproj" | sed 's/[^0-9]//g')
  SHA_H=$(git -C "$(dirname "$0")/.." rev-parse --short=8 HEAD 2>/dev/null || echo "?")
  if [ -n "$BUILD_NO_H" ]; then
    echo "$BUILD_NO_H $(date -u +%Y-%m-%dT%H:%M:%SZ) kurulamadi-$SEBEP $SHA_H" \
      >> "$(dirname "$0")/../tools/numbers/cihaz-kurulum.txt"
    echo "   ↳ deftere YAZILDI: build $BUILD_NO_H kurulamadi-$SEBEP ($SHA_H)"
  fi
  rm -f "$INSTALL_LOG"
  exit 1
fi
rm -f "$INSTALL_LOG"

echo "== 4/4 ZORLA YENİDEN BAŞLAT =="
# Eski süreci öldürmeden launch etmek BAYAT binary çalıştırabiliyor —
# memory reçetesinin ("build/kur/ZORLA-YENİDEN-BAŞLAT") sebebi budur.
xcrun devicectl device process terminate --device "$DEVICE" --bundle-id "$BUNDLE" 2>/dev/null || true
sleep 1
if xcrun devicectl device process launch --device "$DEVICE" --terminate-existing "$BUNDLE" > /dev/null 2>&1; then
  BASLATMA=baslatildi
  echo "== CİHAZ DEPLOY OK — build $CONFIG telefonda çalışıyor =="
else
  BASLATMA=baslatilamadi
  echo "⚠ Kurulum BAŞARILI ama BAŞLATMA düştü — uygulamayı telefondan aç."
  echo "   (sık sebep: profil güveni — Ayarlar › Genel › VPN ve Cihaz Yönetimi)"
fi

# ── TALEP-57 DEFTERİ (2026-09-07) ──────────────────────────────────────────
# Reader'ın sırası: "önce telefona attım bak bakim diyeceksin, ben de baktım
# deyince test flight'a da atacaksın." İz olmadan kural yoktur.
#
# 🔴 KURULUM İLE BAŞLATMA AYRI OLGULARDIR (2026-09-08 dersi). Eski hâlde
# defter YALNIZ başlatma başarılıysa yazılıyordu; başarılı bir KURULUM,
# BAŞKA bir adım düştüğü için deftere hiç girmiyordu ve kapı "hiç kurulmadı"
# diyordu. İki farklı düşüş dalı aynı kılığa girerse "bazen düşer" ile "hiç
# çalışmaz" ayırt edilemez ([[feedback_nonfatal_sayilmali]]).
# Satır artık ÜÇ alan: `<build> <ISO> <baslatildi|baslatilamadi>`.
#
# 🔴 DÖRDÜNCÜ ALAN — COMMIT (2026-09-08, ikinci ders). Defter yalnız build
# NUMARASINI tutuyordu ve `build_borcu_guard` "son kod telefonda" hükmünü
# `defterin en büyük numarası > son TestFlight numarası` karşılaştırmasından
# çıkarıyordu. O karşılaştırma numaraların SIRASINI bilir, o build'in hangi
# AĞAÇTAN doğduğunu bilmez: 336 saat 18:49'da kuruldu, 20:0x'te yeni bir
# oyuncu-kodu commit'i düştü ve kapı hâlâ "telefonda" diyordu. Kurulu olmak
# ile o kodun kurulu olması ayrı iki olgudur
# ([[feedback_canlida_kurulu_calisti_degil]]).
# ⇒ Satır artık kurulumun doğduğu HEAD'i de taşır:
#   `<build> <ISO> <baslatildi|baslatilamadi> <sha>`
# Eski üç alanlı satırlar geçerli kalır; kapı onları "commit'i bilinmiyor"
# sayar ve kanıt olarak KULLANMAZ.
BUILD_NO=$(grep -m1 'CURRENT_PROJECT_VERSION = ' \
  "$(dirname "$0")/../CryptoHighway.xcodeproj/project.pbxproj" \
  | sed 's/[^0-9]//g')
KURULAN_SHA=$(git -C "$(dirname "$0")/.." rev-parse --short=8 HEAD 2>/dev/null || echo "?")
DEFTER="$(dirname "$0")/../tools/numbers/cihaz-kurulum.txt"
if [ -n "$BUILD_NO" ]; then
  echo "$BUILD_NO $(date -u +%Y-%m-%dT%H:%M:%SZ) $BASLATMA $KURULAN_SHA" >> "$DEFTER"
  echo "   ↳ cihaz kurulum defterine yazıldı: build $BUILD_NO ($BASLATMA, $KURULAN_SHA)"
else
  echo "   ⚠ build numarası okunamadı — deftere YAZILMADI (kapı bunu görecek)"
fi

[ "$BASLATMA" = baslatildi ] || exit 1
