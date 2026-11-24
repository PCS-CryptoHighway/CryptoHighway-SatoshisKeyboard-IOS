#!/bin/bash
# CryptoHighway — TestFlight'a TEK KOMUTLA arşivle + imzala + yükle.
#
# 🔐 İMZA OTOMASYONU (#497, Reader 2026-11-24 «imza atmak istemiyorum
#   otomasyona al bu isi»). Arşiv adımı artık KEYCHAIN'E HİÇ BAŞVURMAZ:
#   arşiv İMZASIZ derlenir (CODE_SIGNING_ALLOWED=NO) ve betik onu ad-hoc
#   imzalar (`codesign -s -`: özel anahtar yok, anahtarlık penceresi çıkamaz);
#   entitlements bu ad-hoc imzaya gömülür («arşiv imzası» kapısı ölçer).
#   Dağıtım imzasını
#   export adımı ASC API anahtarıyla (`-authenticationKey*`) atar; bu Mac'te
#   YEREL bir "Apple Distribution" kimliği varsa Xcode onu seçer (keychain) —
#   Kapı İ0 bunu 25 sn'lik sondayla ölçer, asılmak yerine durur. Tam
#   keychain'siz yol: yerel kimlik yok → Xcode bulutta imzalar (Apple:
#   Cloud-managed certificates). O tek seferlik adım Reader'ındır (İ0 notu).
#   Kuru koşu: `bash scripts/testflight.sh --kuru` — bütün kapılar + arşiv +
#   export (.ipa), YÜKLEME YOK, build numarası ARTMAZ, pbxproj geri alınır.
#   Aşağıdaki 08-12 notu TARİHÇEDİR (arşivin Apple Development imzası
#   11-14'te de konsol başka kullanıcıdayken asıldı — ORKESTRA.md Tuzaklar).
#
# ⚠ (TARİHÇE) BİR KEZLİK ELLE ADIM (2026-08-12'de ölçüldü):
#
#   `codesign`, **Apple Distribution** anahtarıyla çağrıldığında bu makinede
#   SÜRESİZ ASILIYOR. Ölçüm: tek bir framework'ü Distribution kimliğiyle
#   imzalamak 25+ saniye asılı kaldı; tam `-exportArchive` koşusu 1 SAAT
#   boyunca `Lottie.framework` codesign adımında bekledi ve hiç ilerlemedi.
#   Development kimliği aynı anda sorunsuz çalışıyor (cihaz build'i geçiyor).
#
#   SEBEP: Distribution özel anahtarının keychain ACL'i etkileşimli izin
#   istiyor ("codesign wants to use key ... Allow / Always Allow").
#   Otomatik koşuda o dialogu tıklayacak kimse yok → süresiz bekleme.
#
#   ÇÖZÜM (yalnız BİR KEZ, sonra hep otomatik çalışır) — ikisinden biri:
#     A) Bu script'i KENDİ terminalinden çalıştır; dialog çıkınca
#        **"Always Allow"** tıkla.
#     B) Keychain Access → login → "Apple Distribution: PCS YAZILIM…" →
#        özel anahtar → Get Info → Access Control →
#        "Allow all applications to access this item".
#
#   Parola gerektiren `security set-key-partition-list` yolu BİLEREK
#   kullanılmıyor: asistan parola girmez.
#
# KULLANIM:
#   bash scripts/testflight.sh            # build numarasını otomatik +1 yapar
#   CHW_BUILD=241 bash scripts/testflight.sh
#   CHW_UPLOAD=0 bash scripts/testflight.sh   # yalnız .ipa üret, yükleme yok
#   SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) bash scripts/testflight.sh
#       # 2.0 beta bu Mac'teki YEREL sunucuya bakar (Reader 2026-09-23; TESTFLIGHT.md)
#   ⚠ Adres verilmezse ya da üretimse KAPI 0/1 arşivi DURDURUR (koruma kuralı 4).

set -e
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
cd "$(dirname "$0")/.."
PBX=CryptoHighway.xcodeproj/project.pbxproj

# ── KURU KOŞU (#497) ─────────────────────────────────────────────────────────
#   `--kuru`: yükleme YOK (export hedefi), build numarası ARTMAZ, pbxproj ve
#   teslim-log'a dokunulmaz; çıkışta pbxproj koşu öncesi baytına döner.
#   Kapıların HEPSİ aynen koşar — kuru koşu kapı atlamaz.
KURU=0
for A in "$@"; do
  case "$A" in
    --kuru) KURU=1 ;;
    *) echo "🔴 bilinmeyen argüman: $A (yalnız --kuru)"; exit 1 ;;
  esac
done
if [ "$KURU" = 1 ]; then
  CHW_UPLOAD=0
  [ -z "$CHW_BUILD" ] || { echo "🔴 --kuru build numarası almaz (CHW_BUILD verildi) — numara harcanmaz"; exit 1; }
  PBX_YEDEK=$(mktemp -t chw-kuru-pbx)
  cp "$PBX" "$PBX_YEDEK"
  trap 'cmp -s "$PBX_YEDEK" "$PBX" || cp "$PBX_YEDEK" "$PBX"; rm -f "$PBX_YEDEK"' EXIT
  echo "== KURU KOŞU: yükleme yok · build numarası artmaz · pbxproj geri alınır =="
fi
WORK=${CHW_WORK:-$HOME/Library/Developer/Xcode/DerivedData/chw-tf}
[ "$KURU" = 1 ] && WORK=${CHW_WORK:-$HOME/Library/Developer/Xcode/DerivedData/chw-tf-kuru}
mkdir -p "$WORK"

# ── 🔴 KAPI P — PAKET PİNLERİ (X179, 2026-11-13) ────────────────────────────
# KUSUR NEYDİ: Package.resolved `.gitignore`'daydı; her ağaç ilk build'de o günün
#   en yeni uyumlu sürümlerini çözüyordu (TF 2015 worktree pinleriyle, TF 2016 ana
#   IOS/ pinleriyle çıktı — firebase 12.19.3 ↔ 12.19.2). Artık dosya İZLENİR:
#   arşiv yalnız commit'teki pinlerle derlenir. Kirli/izlenmeyen → dur; xcodebuild
#   `-disableAutomaticPackageResolution` ile koşar (pin dışına çıkamaz, çözemezse
#   build düşer) ve arşivden sonra dosya yine izlenen baytta olmalı.
RESOLVED=CryptoHighway.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved
pin_kapisi() {
  git ls-files --error-unmatch "$RESOLVED" >/dev/null 2>&1 || {
    echo "🔴 $RESOLVED git'te izlenmiyor — arşiv BAŞLATILMADI ($1)"; exit 1; }
  git diff --quiet HEAD -- "$RESOLVED" || {
    echo "🔴 Package.resolved kirli (commit'teki pinlerden farklı) — arşiv BAŞLATILMADI ($1)"
    echo "   Xcode yeniden çözdüyse: git checkout HEAD -- $RESOLVED · bilinçli yükseltme ayrı dilimdir"; exit 1; }
}
pin_kapisi "başlangıç"
PIN_ARGS=(-disableAutomaticPackageResolution)

# ── 🔴 KAPI 0/1 — API ADRESİ: TestFlight ÜRETİME BAĞLANMAZ (2026-09-22) ──────
#
# KUSUR NEYDİ (orkestra denetimi M1-B #1): Release'in `SK_API_BASE`i BOŞTU ve
#   `APIConfig` boş adreste ÜRETİME düşer. Bu betik koşsaydı 2.0 beta canlı
#   veritabanına bağlanırdı — koruma kuralı (4) *"üretime yalnız M9'da"*.
#   Kapının kendisi ve gerekçesi `scripts/api-kapisi.sh`de; sınavı
#   `scripts/api-kapisi-sinavi.sh` (mutasyonla).
# 2026-09-23: kodda yedek YOK (boş = OFFLINE, `api_uretim_adresi_guard`) ve
#   kapı İZİN LİSTESİ: yalnız `http://<özel ağ IP'si>[:port]` geçer.
#
# NEDEN İLK KAPI: en ucuzu ve en ağırı. Kırmızıysa hiçbir yan etki yok —
#   nöbet koşmaz, build numarası yakılmaz, pbxproj kirlenmez.
#
# ETKİN ADRES: ortamda `SK_API_BASE` verildiyse O (arşive de aynen geçer);
#   verilmediyse Release yapılandırmasının KENDİ değeri (xcodebuild'e sorulur,
#   pbxproj'u elle ayrıştırmak xcconfig/override'ı kaçırırdı).
. scripts/api-kapisi.sh
# (0a) DOĞRU ŞEYİ Mİ ÖLÇÜYORUZ — Info.plist `SKAPIBase`i bu ayarı mı okuyor?
PLIST_API=$(plutil -extract SKAPIBase raw CryptoHighway/Info.plist 2>/dev/null || true)
[ "$PLIST_API" = '$(SK_API_BASE)' ] || {
  echo "🔴 Info.plist SKAPIBase='${PLIST_API:-<yok>}' — \$(SK_API_BASE) bekleniyordu."
  echo "   Kapı derlemenin TÜKETMEDİĞİ bir ayarı ölçerdi — arşiv BAŞLATILMADI"; exit 1; }
API_ARGS=()
if [ "${SK_API_BASE+x}" = x ]; then
  API_ETKIN="$SK_API_BASE"; API_KAYNAK="ortam"
  API_ARGS=(SK_API_BASE="$SK_API_BASE")
else
  # ⚠ ÖLÇÜLDÜ: `-showBuildSettings` DEĞERİ BOŞ olan ayarı HİÇ BASMAZ. Yani
  #   "SK_API_BASE satırı yok" hem "boş" hem "xcodebuild okuyamadı" olabilir.
  #   İkisini ayırmak için çıktının SAĞLAM olduğu ayrıca ölçülür (bundle
  #   kimliği satırı): sağlamsa satırsızlık = BOŞ; değilse = OKUNAMADI.
  API_AYARLAR=$(xcodebuild -project CryptoHighway.xcodeproj -scheme CryptoHighway -configuration Release \
    "${PIN_ARGS[@]}" -showBuildSettings 2>/dev/null || true)
  printf '%s\n' "$API_AYARLAR" | grep -qE '^ *PRODUCT_BUNDLE_IDENTIFIER = com\.pcs\.cryptohighway$' || {
    echo "🔴 Release yapılandırması OKUNAMADI (xcodebuild -showBuildSettings)."
    echo "   'Okuyamadım' ile 'boş' aynı şekle sahip olmasın — arşiv BAŞLATILMADI"; exit 1; }
  API_ETKIN=$(printf '%s\n' "$API_AYARLAR" | grep -m1 -E '^ *SK_API_BASE = ' | sed -E 's/^ *SK_API_BASE = //' || true)
  API_KAYNAK="Release yapılandırması"
fi
echo "== 0/1 API kapısı (kaynak: $API_KAYNAK) =="
api_kapisi "$API_ETKIN" || exit 1
# YEREL SUNUCU KEŞFİ (2026-09-28, sk-bonjour): TF derlemesi sunucuyu Bonjour
#   servis türüyle (`_skgame._tcp`, "SK Dev Server") arar; yukarıdaki gömülü IP
#   yalnız YEDEKTİR — Mac'in adresi değişse de build bağlanır. Release'in kendi
#   değeri NO (App Store derlemesi yerel ağı aramaz); TF'ye YES burada verilir
#   ve arşivin Info.plist'inde aşağıda doğrulanır. Sunucu tarafı:
#   `SK_BONJOUR_ENABLED=true HOST=0.0.0.0 npm run dev` (Server/DURUM).
KESIF_ARGS=(SK_BONJOUR_KESFI=YES)
echo "   📡 keşif: Bonjour _skgame._tcp açık (gömülü adres yedek)"
# ─────────────────────────────────────────────────────────────────────────────

# ── 🔴 KAPI 0/3 — ENTITLEMENTS + KİMLİK (2026-08-22 eklendi) ─────────────────
#
# KUSUR NEYDİ: bu betik arşive kadar TEK BİR entitlements doğrulaması
#   yapmıyordu. Ölçüm (o gün, bu dosyada):
#     grep -nE 'plutil|aps-environment|entitlement' scripts/testflight.sh → 0 isabet
#   Değer bugün DOĞRU (aps-environment=production) ama KORUMASIZDI.
#
# NASIL GÖRÜNÜYORDU: HİÇ. `aps-environment` yanlışlıkla `development`
#   olsaydı arşiv YEŞİL geçer, export geçer, App Store Connect kabul eder,
#   TestFlight dağıtır. Ölen tek şey PUSH BİLDİRİMİ olurdu — ve bu istemciye
#   HATA olarak düşmez, SESSİZDİR. Kusuru üreten commit ile fark edildiği an
#   arasında haftalar olabilir. Bu yüzden ağırlığı "sessiz kayıp".
#
# NEDEN BU ÇÖZÜM (ve neden BURADA duruyor):
#   Aynı sınıf ders bu betiğin 2/3 export adımında ZATEN yazılı:
#   "BU KAPI YALAN SÖYLÜYORDU" — bir kontrol, ölçtüğünü sandığı şeyi
#   ölçmüyorsa sessizce "geçti" der. Entitlements o dersin uygulanmadığı
#   boşluktu; kapatıldı.
#
# NEDEN ARŞİVDEN DE ÖNCE, BUMP'TAN DA ÖNCE: kapı build numarası artışının
#   ÖNÜNE kondu. Böylece KIRMIZI bir kapı hiçbir yan etki bırakmaz —
#   pbxproj kirlenmez, build numarası yakılmaz, `git diff` temiz kalır.
#   (Bump'tan sonra dursaydı her başarısız koşu bir build numarası yer.)
ENT=CryptoHighway/CryptoHighway.entitlements
[ -f "$ENT" ] || { echo "🔴 $ENT YOK — arşiv BAŞLATILMADI"; exit 1; }

# (0a) DOĞRU DOSYAYI MI ÖLÇÜYORUZ? — kapı kendi kurulumunu ölçmemeli.
#   Bu kapı yalnızca bir dosyayı okur; o dosyayı BUILD gerçekten tüketmiyorsa
#   kapı yeşil yanar ama hiçbir şeyi korumaz. Bu yüzden pbxproj'un
#   CODE_SIGN_ENTITLEMENTS'ının bu dosyayı işaret ettiği DOĞRULANIR.
#   HAM SAYI SINIFLANDIRILDI (2026-08-22): anahtar pbxproj'da 2 KEZ geçiyor
#   (Debug + Release) ama BENZERSİZ DEĞER 1 → küme karşılaştırılır, ham sayı değil.
#   VAKUM: grep hiç eşleşmezse boru hattı yine exit 0 verir (çıkış sort'undur)
#   ve ENT_REF boş kalır; boşluk aşağıda "eşit değil" diye KIRMIZI yanar.
ENT_REF=$(grep -o 'CODE_SIGN_ENTITLEMENTS = [^;]*;' "$PBX" | sed 's/.*= //; s/;$//' | sort -u)
[ "$ENT_REF" = "$ENT" ] || {
  echo "🔴 pbxproj CODE_SIGN_ENTITLEMENTS='${ENT_REF:-<hiç>}' ama kapı '$ENT' dosyasını ölçüyor."
  echo "   YANLIŞ DOSYAYI DOĞRULAMA RİSKİ (kapı korumadığı şeyi ölçer) — arşiv BAŞLATILMADI"; exit 1; }

# (0b) SERT KAPI — aps-environment.
#   plutil'in KENDİ başarısızlığı da KIRMIZIDIR: aksi hâlde "dosya yok" /
#   "anahtar yok" ile "değer doğru" aynı şekle sahip olur (vakum başarı).
APS=$(plutil -extract aps-environment raw "$ENT" 2>/dev/null) || {
  echo "🔴 aps-environment OKUNAMADI ($ENT) — arşiv BAŞLATILMADI"; exit 1; }
[ "$APS" = production ] || {
  echo "🔴 aps-environment=${APS:-<boş>} (production bekleniyordu) — arşiv BAŞLATILMADI"
  echo "   Bu sessiz bir kusurdur: yanlış değerle arşiv/TestFlight GEÇER, yalnız push bildirimi ÖLÜR."; exit 1; }

# (0c) KAPSAM KAPISI — kısmi kapsam, TAM kapsam gibi görünmesin.
#   ⚠ ÖLÇÜLMÜŞ İKİ TUZAK (2026-08-22, bu makinede birebir denendi):
#     T1) `plutil -extract` NOKTAYI key-path AYIRICISI sayar. Yani
#         `plutil -extract com.apple.developer.applesignin raw …` anahtar
#         VAR OLMASINA RAĞMEN exit 1 verir. Kaçış (`com\.apple\.…`) gerekir.
#     T2) Kaçışla bile, `raw` bir DİZİ için değeri değil ELEMAN SAYISINI
#         basar (ölçüm: çıktı `1`, "Default" değil). Yani `raw`, diziler için
#         altın değer üretemez.
#   Bu yüzden kapsam/değer karşılaştırması JSON üzerinden yapılır: nokta-güvenli
#   ve değer-tam. (Naif bir `-extract` kapısı SÜREKLİ kırmızı yanıp her arşivi
#   bloke ederdi — kapının kendisi kusur olurdu.)
#
#   ALTIN DEĞERLER ÖLÇÜLEREK yazıldı, uydurulmadı — `plutil -p` çıktısı:
#     aps-environment                 => "production"   (string)
#     com.apple.developer.applesignin => ["Default"]    (array, 1 eleman)
#   Anahtar sayısı 2; aşağıdaki iddia da 2. Yeni bir entitlement eklenirse
#   küme farkı "kapsanmayan N anahtar" diye KIRMIZI yanar ve buraya
#   eklenmeden arşiv koşmaz — sessiz sapma imkânsız.
ENT_GOLD='{"aps-environment":"production","com.apple.developer.applesignin":["Default"]}'
PY=/usr/bin/python3
# VAKUM: yorumlayıcı yoksa kapı ATLANMAZ, KIRMIZI yanar. "Koşamadım" = "geçti" DEĞİLDİR.
[ -x "$PY" ] || { echo "🔴 $PY yok — entitlements kapsam kapısı KOŞULAMADI; sessiz geçiş YOK"; exit 1; }
ENT_JSON=$(plutil -convert json -o - "$ENT" 2>/dev/null) || {
  echo "🔴 $ENT JSON'a çevrilemedi (bozuk plist?) — arşiv BAŞLATILMADI"; exit 1; }
[ -n "$ENT_JSON" ] || { echo "🔴 $ENT JSON çıktısı BOŞ — arşiv BAŞLATILMADI"; exit 1; }
printf '%s' "$ENT_JSON" | "$PY" -c '
import json,sys
g=json.loads(sys.argv[1])
try:
    c=json.loads(sys.stdin.read())
except Exception as e:
    print("   entitlements JSON cozulemedi: %s" % e); sys.exit(1)
if not isinstance(c,dict) or not c:
    print("   entitlements BOS ya da sozluk degil - vakum: bos kume tam kapsam gibi gorunmesin"); sys.exit(1)
extra=sorted(set(c)-set(g)); missing=sorted(set(g)-set(c))
diff=sorted(k for k in set(g)&set(c) if c[k]!=g[k])
if extra:   print("   kapsanmayan %d anahtar: %s  (ALTIN DEGERE eklenmeden arsiv YOK)" % (len(extra), ", ".join(extra)))
if missing: print("   kaybolan %d anahtar: %s" % (len(missing), ", ".join(missing)))
for k in diff: print("   %s = %s  (beklenen: %s)" % (k, json.dumps(c[k]), json.dumps(g[k])))
if extra or missing or diff: sys.exit(1)
print("   entitlements: %d/%d anahtar altin degerde (%s)" % (len(c), len(g), ", ".join(sorted(c))))
' "$ENT_GOLD" || {
  echo "🔴 entitlements ALTIN DEĞER kapısı KIRMIZI — arşiv BAŞLATILMADI"; exit 1; }

# (0d) BUNDLE IDENTIFIER — ikizi atlama.
#   HAM SAYI SINIFLANDIRILDI (2026-08-22): `PRODUCT_BUNDLE_IDENTIFIER`
#   pbxproj'da 2 KEZ geçiyor (Debug + Release), BENZERSİZ DEĞER 1:
#   com.pcs.cryptohighway. Kapı ham 2'yi değil BENZERSİZ DEĞER KÜMESİNİ
#   doğrular — ileride ikinci bir identifier sızarsa küme 2 olur ve kırmızı yanar.
#   2026-09-11 (omurga inişi): UI test hedefi kendi kimliğini taşır
#   (com.pcs.cryptohighway.uitests) — bu bir UYGULAMA kimliği DEĞİL, arşive
#   girmez; kapı yalnız uygulama kimliklerini sayar (test son ekleri dışlanır).
BID=$(grep -o 'PRODUCT_BUNDLE_IDENTIFIER = [^;]*;' "$PBX" | sed 's/.*= //; s/;$//' | grep -v -E '\.(uitests|tests)$' | sort -u)
BID_N=$(printf '%s\n' "$BID" | grep -c . || true)
[ "$BID_N" = 1 ] || {
  echo "🔴 PRODUCT_BUNDLE_IDENTIFIER benzersiz değer sayısı=$BID_N (1 bekleniyordu): ${BID//$'\n'/ , } — arşiv BAŞLATILMADI"; exit 1; }
[ "$BID" = com.pcs.cryptohighway ] || {
  echo "🔴 bundle id=$BID (com.pcs.cryptohighway bekleniyordu) — arşiv BAŞLATILMADI"; exit 1; }
echo "   🔐 kimlik: bundle=$BID · aps-environment=$APS"
# ─────────────────────────────────────────────────────────────────────────────

# ── 🔴 KAPI 0/3 — DİL BÜTÜNLÜĞÜ (2026-08-22 eklendi) ─────────────────────────
#
# KUSUR NEYDİ: tools/i18n/strings_doctor.py bir NÖBET'ti ama bir KAPI DEĞİLDİ.
#   O gün üç tetik yolu da ölçüldü, üçü de boştu:
#     ls -a .github                          → dizin YOK
#     ls .git/hooks | grep -v '\.sample$'    → boş (yalnız .sample'lar)
#     grep -c shellScript …/project.pbxproj  → 0 (Xcode Run Script fazı yok)
#   ve teslim betikleri de sessizdi: `grep -n strings_doctor scripts/*.sh` → 0.
#   Aleti koşan TEK yol bir insanın elle `bash tools/nobetler.sh` yazmasıydı.
#   Yazılmadığı gün kapı YOKTU — ve bir kapı, hatırlanmaya bağlıysa kapı değildir.
#
# NASIL GÖRÜNÜYORDU: HİÇ. Kusurun şekli "hata" değil SESSİZLİK'tir. Mükerrer
#   anahtar (C1), aynı anahtarın çelişen değeri (C2), `NSLocalizedString` (C7 —
#   CİHAZIN dilini okur, uygulamanınkini değil) ya da karışık dil (C6) arşivi
#   durdurmuyordu: build yeşil geçer, export geçer, TestFlight dağıtır; kusur
#   yalnız OYUNCUNUN ekranında görünür. Ağırlığı bu yüzden "sessiz kayıp".
#
# NEDEN AYRICA BURADA (nöbet kapısı 0/4 zaten `strings_doctor`ı koşuyorken):
#   ⚠ BU YORUM 2026-08-22'de DÜZELTİLDİ. Önceki hâli *"diskte 22 nöbet var,
#   hepsini teslime bağlamak ilgisiz bir kırmızının TestFlight'ı durdurması
#   demektir; kapı bilerek DAR"* diyordu. O gerekçe ÖLÇÜMLE çürüdü: aynı gün
#   `bash tools/nobetler.sh` → **51 nöbet, 0 kırmızı, 23 sn**. Yani korkulan
#   gürültü YOKTU; "dar tut" kararı ölçüme değil tahmine dayanıyordu ve
#   Apple'a binary gönderen tek ritüeli 50 nöbete KAPALI bırakıyordu.
#   Aşağıya 0/4 NÖBET kapısı eklendi (bkz. o blok).
#
#   Bu dar kapı yine de SÖKÜLMEDİ, çünkü koştuğu şey aynı olsa da ÖLÇTÜĞÜ şey
#   farklı: 0/4 doctor'ın HÜKMÜNÜ okur, bu blok doctor'ın KÖRLÜĞÜNÜ kapatır —
#   aşağıdaki VAKUM (2) çivisi (silinmiş tablo = boş sözlük = "temiz") nöbet
#   koşucusunda YOKTUR. İki tablo silinseydi 0/4 YEŞİL yanardı, bu blok
#   KIRMIZI. Yani yedeklilik değil, kapsam farkı.
#
# NEDEN BORU YOK: `… | tail` yazılsaydı pipeline'ın exit kodu tail'in olurdu,
#   doctor'ınki YUTULURDU ve kapı sessizce yeşil yanardı. Bu betik o dersi
#   2/3 adımında zaten taşıyor ("BU KAPI YALAN SÖYLÜYORDU" — build 240 ✅ diye
#   basıldı, ASC'de yoktu). Çıktı doğrudan basılır; hüküm exit kodundan okunur.
#
# NEDEN BUMP'TAN DA ÖNCE: entitlements kapısıyla aynı gerekçe — KIRMIZI bir kapı
#   yan etki BIRAKMAMALI. Buradan sonra CURRENT_PROJECT_VERSION artıyor; kapı
#   sonraya konsaydı her dil hatası bir build numarası yakar ve `git diff`i
#   kirletirdi.
DOCTOR=tools/i18n/strings_doctor.py
# VAKUM (1) — araç yoksa kapı ATLANMAZ. "Koşamadım" ile "geçti" aynı şekle
#   sahip olmamalı; eksik yorumlayıcı da (exit 127) bu yüzden KIRMIZI'dır.
[ -f "$DOCTOR" ] || { echo "🔴 $DOCTOR YOK — dil kapısı KOŞULAMADI; arşiv BAŞLATILMADI"; exit 1; }
# VAKUM (2) — doctor'ın KENDİ boşluğu: SEMBOL `def parse` içinde
#   `if not os.path.exists(path): return out`. Yani var olmayan tablo BOŞ SÖZLÜK
#   sayılır: iki tablo da silinse doctor "0 bulgu" deyip exit 0 verirdi —
#   SİLİNMİŞ dil, TEMİZ dil gibi görünürdü. Tablolar bu yüzden kapının
#   kendisinde çivileniyor, doctor'a güvenilmiyor.
for T in CryptoHighway/Localization/en.lproj/Localizable.strings \
         CryptoHighway/Localization/tr.lproj/Localizable.strings; do
  [ -s "$T" ] || { echo "🔴 $T yok ya da BOŞ — doctor bunu 'temiz' sayar; arşiv BAŞLATILMADI"; exit 1; }
done
echo "== 0/3 dil kapısı (strings_doctor --strict) =="
python3 "$DOCTOR" --strict || {
  echo "🔴 DİL KAPISI KIRMIZI (yukarıdaki bloklayıcı sınıf / kırılmış cırcır) — arşiv BAŞLATILMADI"
  echo "   Bu sessiz bir kusurdur: kapı olmasaydı arşiv de export da TestFlight de GEÇERDİ."; exit 1; }
# ─────────────────────────────────────────────────────────────────────────────

# ── 🔴 KAPI 0/4 — NÖBETLER (2026-08-22 eklendi) ──────────────────────────────
#
# KUSUR NEYDİ: Apple'a binary gönderen TEK ritüel diskteki nöbetlerin
#   HİÇBİRİNİ koşmuyordu. O gün bu dosyada ölçüldü:
#     grep -nE 'nobetler|catalog_parity' scripts/testflight.sh → 0 ÇAĞRI
#   ve bu betikteki üç `exit 1`in tamamı arşivden SONRAKİ varlık kontrolüydü
#   (`[ -d "$ARCHIVE" ]`, `.ipa üretilmedi`). Tetikleyecek başka yol da yoktu:
#   `.github` dizini YOK · `.git/hooks` altında `.sample` dışı dosya YOK.
#   Yani sürüm kapısı BOŞTU; nöbetleri koşan tek şey bir insanın hatırlamasıydı.
#
# NASIL GÖRÜNÜYORDU: HİÇ — kusurun şekli "hata" değil SESSİZLİK. 51 nöbetin
#   herhangi biri kırmızıya dönse (bayat fiyat, mühür envanteri, IAP taşıyıcı
#   sözleşmesi, ölü teklif kartı…) arşiv YEŞİL geçer, export geçer, ASC kabul
#   eder, TestFlight dağıtır. Kusur yalnız OYUNCUNUN ekranında görünür.
#   Ağırlığı bu yüzden "sessiz kayıp".
#
# NEDEN "DAR TUT" DEĞİL (önceki karar ÖLÇÜMLE çürütüldü): 0/3 bloğunda
#   *"ilgisiz bir nöbetin kırmızısı TestFlight'ı durdurur, kapı ilk gürültüde
#   SÖKÜLÜR"* yazıyordu. Aynı gün ölçüldü: 51/51 YEŞİL, 23 saniye. Korkulan
#   gürültü yoktu. Ve "ilgisiz nöbet" diye bir şey de yok: kırmızı bir nöbet,
#   sürümün TAŞIDIĞI bir kusuru gösterir — teslimi durdurması kapının ARIZASI
#   değil GÖREVİDİR.
#
# NEDEN BUMP'TAN DA ÖNCE: 0/2 ve 0/3 ile aynı gerekçe — KIRMIZI bir kapı yan
#   etki BIRAKMAMALI. Buradan sonra CURRENT_PROJECT_VERSION artıyor; kapı
#   sonraya konsaydı her kırmızı bir build numarası yakar ve `git diff`i
#   kirletirdi. Arşivden önce olması ZATEN sağlanıyor (arşiv çok daha aşağıda).
#
# NEDEN `| tail` / `| head` YOK: bu betiğin 2/3 adımı o dersi kanla taşıyor
#   ("BU KAPI YALAN SÖYLÜYORDU" — pipeline'ın exit kodu süzgecin olur,
#   xcodebuild'inki YUTULUR; build 240 ✅ basıldı, ASC'de yoktu). Çıktı dosyaya
#   yazılır, `cat` ile basılır, hüküm DOĞRUDAN exit kodundan okunur.
NOBETLER=tools/nobetler.sh
# VAKUM (1) — koşucu yoksa kapı ATLANMAZ. "Koşamadım" ile "geçti" aynı şekle
#   sahip olamaz; eksik dosya (exit 127) da KIRMIZI'dır.
[ -f "$NOBETLER" ] || { echo "🔴 $NOBETLER YOK — nöbet kapısı KOŞULAMADI; arşiv BAŞLATILMADI"; exit 1; }

# VAKUM (2) — BAĞIMSIZ İKİNCİ SAYIM. Kapı, koşucunun kendi hakkındaki
#   raporuna GÜVENMEZ: nöbet sayısını diskten KENDİ sayar. Nöbet tanımı
#   mekaniktir ve koşucununkiyle aynıdır (`sys.exit(main())` deseni taşıyan
#   her `tools/**/*.py`) — bu bir İKİZ SÖZLÜK değil, ÇAPRAZ ÖLÇÜMDÜR: iki
#   sayım AYRIŞIRSA kapı kırmızı yanar. Koşucunun keşfi bir gün sessizce
#   daralırsa (tam bunun bir emsali var: `tools/numbers/` dışındaki iki nöbet
#   aylarca hiç görülmemişti) koşucu YİNE exit 0 verir — bu satır vermez.
#   `|| true`: grep hiç eşleşmezse boru exit 1 verir ve `set -e` betiği
#   öldürürdü; boşluk aşağıda AÇIKÇA kırmızıya çevrilsin diye yutuluyor.
# 🔴 DESEN KOŞUCUYLA BİREBİR AYNI OLMAK ZORUNDA (2026-09-11 ölçümü).
#   Koşucu `^[^#]*sys\.exit(main())` arar — YORUMDAKİ anma nöbet saymaz.
#   Buradaki sayım çıpasızdı ve deseni yorumda anan 9 mutasyon koşucusunu
#   da nöbet sanıyordu (285 ≠ 294). Sonuç: kapı doğru kodu "atlanmış nöbet"
#   ilan edip HER arşivi durduruyordu. İki sayı ancak AYNI SORUYU
#   sorduğunda birbirini denetler; farklı soru soran iki sayı çapraz ölçüm
#   değil kalıcı yanlış alarmdır. Bağımsızlık korunur: disk yine KENDİ
#   taranır, koşucunun raporuna güvenilmez.
# 🔴 ALTINCI ISIRIK (2026-09-17 · hüküm 21.285): bu sayım ham `grep`ti ve
#   koşucunun İKİ inceltmesini taşımıyordu — `#` yorumları (2026-09-11) ve
#   DOCSTRING'ler (2026-09-12). Koşucu 332, bu satır 344 saydı; arşiv
#   "atlanan 12 nöbet" diye DURDU. Fark GERÇEK DEĞİLDİ: o 12 dosya deseni
#   yalnız künyesinde anan `*_mutasyon.py`lerdi (ölçüm: 344 - 12 = 332).
#   Bağımsızlık KORUNUR (disk yine KENDİ taranır, koşucunun raporuna
#   güvenilmez) ama SORU AYNI: süzgeç tek kaynaktan okunur.
KOD_SUZ_AWK=tools/ortak/kod-suz.awk
[ -f "$KOD_SUZ_AWK" ] || { echo "🔴 $KOD_SUZ_AWK YOK — nöbet sayımı koşulamaz; arşiv BAŞLATILMADI"; exit 1; }
DISK_NOBET=$(find tools -name '*.py' -not -path '*/__pycache__/*' -not -path '*/.*/*' -print0 2>/dev/null \
  | xargs -0 -I{} sh -c 'awk -f "$0" "$1" | grep -q "^[^#]*sys\.exit(main())" && echo "$1"' "$KOD_SUZ_AWK" {} \
  | grep -c . || true)
[ "${DISK_NOBET:-0}" -gt 0 ] || {
  echo "🔴 VAKUM: diskte HİÇ nöbet bulunamadı (tools/**/*.py) — yol yanlış ya da dosyalar silinmiş."
  echo "   'Sıfır kırmızı' burada iyi haber DEĞİLDİR — arşiv BAŞLATILMADI"; exit 1; }

echo "== 0/4 nöbet kapısı ($DISK_NOBET nöbet, tools/nobetler.sh) =="
NOB_LOG="$WORK/nobetler.log"
set +e
bash "$NOBETLER" > "$NOB_LOG" 2>&1
NOB_RC=$?
set -e
cat "$NOB_LOG"
# ── 🔴 TEK MUAFİYET: `build_borcu_guard` — VE SEBEBİ BİR KİLİTTİR ───────────
#
# O nöbet "kod indi ama TestFlight build'i atılmadı" der. Yani oyuncu koduna
# dokunan HER commit'ten SONRA kırmızıdır — ve borcu kapatan tek iş TAM DA
# BU BETİKTİR (sonunda `chore(build): TestFlight <N>` commit'ini o düşürür).
# Kapı burada da bağlayıcı olsaydı BORÇ KAPISI KENDİ ÇARESİNİ ENGELLERDİ:
# commit → kapı kırmızı → arşiv yok → borç sürer → sonsuza kadar.
# Ölçüldü (2026-09-07): iOS `ba0618d5` commit'inden hemen sonra bu betik
# tam olarak böyle kilitlendi.
#
# ⚠ BU BİR AF DEĞİL, TEK ADLI BİR MUAFİYETTİR ([[feedback_muhur_kapsami_tiptir]]):
#   · yalnız `build_borcu_guard` adı muaftır — başka kırmızı varsa arşiv DURUR
#   · muafiyet UYGULANDIYSA BASILIR; sessizce geçmez
#   · nöbet pre-push kancasında ve elle koşuda BAĞLAYICI kalır
#   · muafiyet BİRDEN FAZLA nöbeti kapsarsa bu bir kusurdur → arşiv DURUR
MUAF_NOBET=build_borcu_guard
if [ "$NOB_RC" != 0 ]; then
  KIRMIZI_SATIR=$(grep -m1 -E '^🔴 [0-9]+ nöbetten' "$NOB_LOG" || true)
  KIRMIZI_ADLAR=$(printf '%s' "$KIRMIZI_SATIR" | sed -E 's/.*KIRMIZI: //')
  if [ "$KIRMIZI_ADLAR" = "$MUAF_NOBET" ]; then
    echo "   ⚖ MUAFİYET: tek kırmızı \`$MUAF_NOBET\` — bu betiğin KENDİSİ o borcu"
    echo "      kapatıyor (sonunda \`chore(build): TestFlight <N>\` commit'i düşer)."
    echo "      Kapı pre-push'ta ve elle koşuda BAĞLAYICI kalır; muafiyet bu betiğe özgüdür."
  else
    echo "🔴 NÖBET KAPISI KIRMIZI (çıkış $NOB_RC) — arşiv BAŞLATILMADI"
    echo "   Kırmızılar: ${KIRMIZI_ADLAR:-<okunamadı>}"
    echo "   Bu sessiz bir kusurdur: kapı olmasaydı arşiv de export da TestFlight de GEÇERDİ."
    exit 1
  fi
fi

# ── 🔴 SAYILABİLİR HÜKÜM. exit 0 tek başına yetmez: "hepsi geçti" ile
#   "hiç bulunamadı / liste küçüldü" AYNI ŞEKLE sahip olabilir. Koşucudan
#   SAYI istenir ve o sayı yukarıdaki bağımsız disk sayımıyla EŞLEŞMELİDİR.
#   Çapa ASCII: özet satırı satır başında başlar (`^[^ ]`), nöbet satırları
#   iki boşlukla girintilidir — böylece bir nöbetin kendi metni özet sanılmaz.
NOB_OZET=$(grep -m1 -E '^[^ ].*(KIRMIZI YOK|nöbetten .* KIRMIZI)' "$NOB_LOG" || true)
KOSAN_NOBET=$(printf '%s' "$NOB_OZET" | grep -oE '[0-9]+' | head -1 || true)
[ -n "$KOSAN_NOBET" ] || {
  echo "🔴 VAKUM: koşucu 0 ile döndü ama SAYILABİLİR hüküm basmadı ('N NÖBET, KIRMIZI YOK' yok)."
  echo "   Sessiz bir exit 0 kapı değildir — arşiv BAŞLATILMADI"; exit 1; }
[ "$KOSAN_NOBET" = "$DISK_NOBET" ] || {
  echo "🔴 VAKUM: diskte $DISK_NOBET nöbet var ama koşucu $KOSAN_NOBET tanesini koştu."
  echo "   Koşucu YEŞİL yandı; atlanan $((DISK_NOBET - KOSAN_NOBET)) nöbet hiç ölçülmedi — arşiv BAŞLATILMADI"; exit 1; }
echo "   🛡 nöbet: $KOSAN_NOBET koştu · diskte $DISK_NOBET keşfedildi (iki bağımsız sayım EŞİT)"
# ─────────────────────────────────────────────────────────────────────────────

# ── 🔐 KAPI İ0 — EXPORT İMZA YOLU: BULUT MU, KEYCHAIN Mİ? (#497) ────────────
# ÖLÇÜLDÜ (TF 2017, 2026-11-24 03:13): export, bu Mac'te YEREL bir
#   "Apple Distribution" kimliği varken onu seçiyor (IDEDistribution kaydı
#   `signingCertificateSHA1=4FE2…`, codesign `--sign 4FE2…`) → login keychain'e
#   gider; konsol başka kullanıcıdayken arşivdeki gibi ASILABİLİR.
#   Apple'ın belgeli kuralı (developer.apple.com › Cloud-managed certificates):
#   Xcode 13+ dağıtımı "yerel imza sertifikası BULUNMAZSA" bulutta imzalar.
#   Yani tam keychain'siz yol = yerel Distribution kimliği YOK + ASC API anahtarı.
# ÖLÇÜLDÜ (2026-11-24 03:30, konsol BİZDEYKEN): ad-hoc arşivin deneme
#   export'u yerel Distribution ile `codesign -f -s 4FE2…` adımında 3+ dk
#   CPU %0 asıldı. Yani yerel anahtar yolu konsol bizdeyken de güvenilmez.
# KAPI: yerel kimlik görünüyorsa 25 sn'lik SONDA (ORKESTRA.md Tuzaklar'daki
#   ucuz ön ölçüm): o kimlikle boş bir dosya imzalanır; 25 sn'de bitmezse
#   (rc 142) export da asılırdı → arşivden ÖNCE durulur, build numarası yanmaz.
#   Yerel kimlik yoksa sonda koşmaz, keychain'e HİÇ gidilmez; bulut imzası için
#   API anahtarı ŞARTTIR. `find-identity` yalnız kimlik LİSTESİNİ okur.
# ASC API anahtarının YERİ (değeri okunmaz/basılmaz; yalnız dosya adı):
#   1) scripts/.asc-auth.env (gitignore'lu, eski yol) 2) CHW_ASC_ENV
#   3) ~/.appstoreconnect/asc.env (M0/asc araçlarının da okuduğu tek kaynak).
#   ÖLÇÜLDÜ (TF 2017): (1) bu Mac'te YOK → export Xcode HESAP OTURUMUNA
#   düşüyordu (log'da 🔑 satırı 0). Oturum süresi dolunca "Failed to Use
#   Accounts" — otomasyon bir insanın Xcode'a girmesine bağlı kalırdı.
ASC_ENV_DOSYA=""
for F in scripts/.asc-auth.env "${CHW_ASC_ENV:-}" "$HOME/.appstoreconnect/asc.env"; do
  [ -n "$F" ] && [ -f "$F" ] && { ASC_ENV_DOSYA=$F; break; }
done
EXPORT_ENGEL=0
DIST_YEREL=$(security find-identity -v -p codesigning 2>/dev/null | grep -c '"Apple Distribution: ' || true)
KONSOL=$(stat -f '%Su' /dev/console 2>/dev/null || echo '?')
if [ "${DIST_YEREL:-0}" -gt 0 ]; then
  DIST_SHA=$(security find-identity -v -p codesigning 2>/dev/null | awk '/"Apple Distribution: /{print $2; exit}')
  SONDA="$WORK/imza-sondasi"; cp /usr/bin/true "$SONDA"
  set +e
  perl -e 'alarm 25; exec @ARGV' codesign -f -s "$DIST_SHA" "$SONDA" >/dev/null 2>&1
  SONDA_RC=$?
  set -e
  rm -f "$SONDA"
  if [ "$SONDA_RC" != 0 ]; then
    echo "🔴 İ0: export yerel Distribution anahtarıyla (keychain) imzalayacak ama 25 sn'lik sonda"
    echo "   bitmedi (rc $SONDA_RC · konsol: $KONSOL) — export imzası penceresiz ASILIR."
    echo "   Kalıcı çare (tek sefer, Reader): yerel 'Apple Distribution' kimliğini anahtarlıktan kaldır → bulut imzası."
    # Kuru koşu numara harcamaz: arşiv + İ1 yine ölçülür, export'tan önce rc 3 (ÖLÇÜLEMEDİ) ile durulur.
    [ "$KURU" = 1 ] || { echo "   Arşiv BAŞLATILMADI (build numarası yanmadı)."; exit 1; }
    EXPORT_ENGEL=1
  else
    echo "   🔐 İ0: export imzası YEREL Distribution kimliğiyle (keychain; sonda 25 sn içinde geçti · konsol: $KONSOL)"
  fi
  EXPORT_IMZA=yerel
else
  [ -n "$ASC_ENV_DOSYA" ] || {
    echo "🔴 İ0: yerel Distribution kimliği yok → bulut imzası ASC API anahtarı ister ama anahtar dosyası YOK — arşiv BAŞLATILMADI"; exit 1; }
  echo "   ☁️ İ0: export imzası BULUTTA (yerel Distribution kimliği yok · ASC API anahtarı) — keychain'siz"
  EXPORT_IMZA=bulut
fi

CUR=$(grep -m1 -o "CURRENT_PROJECT_VERSION = [0-9]*" "$PBX" | grep -o "[0-9]*")
BUILD=${CHW_BUILD:-$((CUR + 1))}
[ "$KURU" = 1 ] && BUILD=$CUR
if [ "$BUILD" != "$CUR" ]; then
  echo "== build numarası $CUR → $BUILD =="
  /usr/bin/sed -i '' "s/CURRENT_PROJECT_VERSION = $CUR;/CURRENT_PROJECT_VERSION = $BUILD;/g" "$PBX"
fi

ARCHIVE="$WORK/CryptoHighway-$BUILD.xcarchive"
rm -rf "$ARCHIVE"
# ── 🔐 ARŞİV İMZASI: AD-HOC, KEYCHAIN'SİZ (#497) ────────────────────────────
# KUSUR NEYDİ: arşiv Apple Development kimliğiyle (login keychain'deki özel
#   anahtar) imzalanıyordu. Konsol başka kullanıcıdayken securityd izin
#   penceresini gösteremiyor → codesign CPU %0 SÜRESİZ asılı (11-14 8 dk,
#   11-24 01:0x; «Always Allow» sonrası da). İmza bir insanın tıklamasına bağlıydı.
# ÇARE: arşiv İMZASIZ derlenir (CODE_SIGNING_ALLOWED=NO), sonra betik ad-hoc
#   imzalar (`codesign -s -`: özel anahtar YOK, keychain sorgusu YOK).
#   ÖLÇÜLDÜ (2026-11-24 03:22–03:24, bu makine, Xcode'un kendi ad-hoc yolu):
#     CODE_SIGN_IDENTITY=- + AD_HOC_CODE_SIGNING_ALLOWED=YES + Automatic →
#       «has entitlements that require signing with a development certificate»
#     aynı + Manual → «requires a provisioning profile»
#     aynı + CODE_SIGNING_REQUIRED=NO → ilkiyle aynı hata
#   Yani entitlements taşıyan bir iOS uygulamasını Xcode ad-hoc İMZALAMIYOR;
#   imzasız arşiv + elle ad-hoc imza tek keychain'siz yol. İç paketler önce
#   (Frameworks/*, PlugIns/*), uygulama en son `--entitlements $ENT` ile —
#   ENT, Kapı 0/3'ün altın değerde doğruladığı dosyanın KENDİSİ.
#   Arşivde profil gerekmez → -allowProvisioningUpdates arşivden KALKTI
#   (export'ta duruyor). Dağıtım imzasını 2/3 export atar.
SIGN_ARGS=(CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM=CB27R6K37R)
adhoc_imzala() { # $1 = .app — YALNIZ `-s -` (ad-hoc); kimlik/anahtar kullanılmaz
  local APP=$1 P
  while IFS= read -r -d '' P; do
    codesign --force --sign - --timestamp=none --generate-entitlement-der "$P" || return 1
  done < <(find "$APP/Frameworks" "$APP/PlugIns" -mindepth 1 -maxdepth 1 \( -name '*.framework' -o -name '*.dylib' -o -name '*.appex' \) -print0 2>/dev/null)
  codesign --force --sign - --timestamp=none --generate-entitlement-der --entitlements "$ENT" "$APP"
}
echo "== 1/3 arşiv (Release · ad-hoc imza, keychain'siz) =="
# Ham çıktı dosyada kalır; hüküm xcodebuild'in KENDİ çıkışından (boru yok).
ARSIV_LOG="$WORK/archive-$BUILD.log"
set +e
xcodebuild -scheme CryptoHighway -configuration Release -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" "${SIGN_ARGS[@]}" "${PIN_ARGS[@]}" "${API_ARGS[@]}" "${KESIF_ARGS[@]}" archive \
  > "$ARSIV_LOG" 2>&1
ARSIV_RC=$?
set -e
grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)" "$ARSIV_LOG" | grep -v AssetCatalog || true
[ "$ARSIV_RC" = 0 ] || { echo "🔴 arşiv düştü (exit $ARSIV_RC) — ham çıktı: $ARSIV_LOG"; exit 1; }
[ -d "$ARCHIVE" ] || { echo "🔴 arşiv üretilmedi"; exit 1; }
ARSIV_APP=$(ls -d "$ARCHIVE"/Products/Applications/*.app 2>/dev/null | head -1)
[ -n "$ARSIV_APP" ] || { echo "🔴 arşivde .app yok — export YOK"; exit 1; }
adhoc_imzala "$ARSIV_APP" || { echo "🔴 ad-hoc imza düştü — export YOK"; exit 1; }

# KAPI İ1 — ARŞİV İMZASI GERÇEKTEN AD-HOC Mİ, ENTITLEMENTS GÖMÜLÜ MÜ?
#   Ayar verildi diye imzanın öyle olduğu varsayılmaz: ikilinin kendisi okunur.
#   (a) `Signature=adhoc` — bir kimlik (Authority=) varsa keychain'e gidilmiştir.
#   (b) gömülü entitlements ALTIN DEĞERİ taşır — ad-hoc yolu entitlements'ı
#       düşürseydi export push/Sign in with Apple'sız imzalardı (sessiz kayıp).
ARSIV_IMZA=$(codesign -dv "$ARSIV_APP" 2>&1 || true)
printf '%s\n' "$ARSIV_IMZA" | grep -q '^Signature=adhoc$' || {
  echo "🔴 arşiv imzası ad-hoc DEĞİL — keychain'e bağlı imza geri döndü (#497):"
  printf '%s\n' "$ARSIV_IMZA" | grep -E '^(Signature|Authority|TeamIdentifier)=' | sed 's/^/   /'
  exit 1; }
ent_kapisi() { # $1 = imzalı paket, $2 = altın JSON (alt küme), $3 = ad
  local J
  J=$(codesign -d --entitlements :- "$1" 2>/dev/null | plutil -convert json -o - - 2>/dev/null) || {
    echo "🔴 $3: imzadaki entitlements OKUNAMADI"; return 1; }
  printf '%s' "$J" | "$PY" -c '
import json,sys
g=json.loads(sys.argv[1]); c=json.loads(sys.stdin.read() or "{}")
bad=[k for k in g if c.get(k)!=g[k]]
for k in bad: print("   %s = %s  (beklenen: %s)" % (k, json.dumps(c.get(k)), json.dumps(g[k])))
sys.exit(1 if bad else 0)' "$2" || { echo "🔴 $3: imzadaki entitlements altın değerde DEĞİL"; return 1; }
}
ent_kapisi "$ARSIV_APP" "$ENT_GOLD" "arşiv" || exit 1
echo "   🔐 arşiv imzası: ad-hoc (keychain'siz) · entitlements gömülü ($(printf '%s' "$ENT_GOLD" | "$PY" -c 'import json,sys;print(", ".join(sorted(json.load(sys.stdin))))'))"
if [ "$EXPORT_ENGEL" = 1 ]; then
  echo "⚠ KURU: arşiv keychain'siz GEÇTİ; export ÖLÇÜLEMEDİ — yerel Distribution anahtarı penceresiz imzalamıyor (Kapı İ0)."
  exit 3
fi
pin_kapisi "arşivden sonra"
echo "   📌 pinler: arşiv commit'teki Package.resolved ile ($(git log -1 --format=%h -- "$RESOLVED"))"

# KAPI 0/1'in İKİNCİ YARISI — arşivin GERÇEKTEN taşıdığı adres. Kapı bir
#   AYARI ölçtü; oyuncunun telefonuna giden şey ikilinin Info.plist'idir.
#   İkisi ayrışırsa (override yutuldu, plist değişti) export'a gidilmez.
ARSIV_API=$(plutil -extract SKAPIBase raw "$ARCHIVE"/Products/Applications/*.app/Info.plist 2>/dev/null || true)
[ "$ARSIV_API" = "$API_ETKIN" ] || {
  echo "🔴 arşivin SKAPIBase='${ARSIV_API:-<yok>}' ama kapı '$API_ETKIN' onayladı — export YOK"; exit 1; }
echo "   🌐 arşiv doğrulandı: SKAPIBase=$ARSIV_API"
ARSIV_KESIF=$(plutil -extract SKBonjourKesfi raw "$ARCHIVE"/Products/Applications/*.app/Info.plist 2>/dev/null || true)
[ "$ARSIV_KESIF" = YES ] || {
  echo "🔴 arşivin SKBonjourKesfi='${ARSIV_KESIF:-<yok>}' (YES bekleniyordu) — build sunucuyu aramaz, export YOK"; exit 1; }
echo "   📡 arşiv doğrulandı: SKBonjourKesfi=YES"

DEST=upload
[ "$CHW_UPLOAD" = "0" ] && DEST=export
PLIST="$WORK/Export-$DEST.plist"
cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key><string>app-store-connect</string>
	<key>teamID</key><string>CB27R6K37R</string>
	<key>uploadSymbols</key><true/>
	<key>manageAppVersionAndBuildNumber</key><false/>
	<key>signingStyle</key><string>automatic</string>
	<key>destination</key><string>$DEST</string>
</dict>
</plist>
PL

echo "== 2/3 export ($DEST) =="
if [ "$EXPORT_IMZA" = yerel ]; then
  echo "   ⏳ Bu adım YEREL Distribution kimliğiyle imzalar (keychain). 60 sn içinde"
  echo "      ilerlemezse anahtarlık izni bekliyordur — kalıcı çare: Kapı İ0 notu."
else
  echo "   ☁️ Bu adım BULUTTA imzalar (ASC API anahtarı) — keychain'e gidilmez."
fi
# 🔴 2026-08-14 — İKİ DERS, İKİSİ DE BU GECE YAŞANDI:
#
# (1) BU KAPI YALAN SÖYLÜYORDU. Eski hâl `xcodebuild … | tail -6` idi —
#     pipeline'ın exit kodu tail'inkidir, xcodebuild'inki YUTULUR; 3/3 de
#     upload modunda KOŞULSUZ "✅ yüklendi" basıyordu. Export "Failed to
#     Use Accounts" ile düşmüşken build 240 için ✅ basıldı; ASC API'den
#     soruldu, 240 ORADA YOKTU. Kapı artık PIPESTATUS okur ve düşerse durur.
#     (device-deploy.sh'nin "UNavailable" dersiyle aynı sınıf: kontrol,
#      ölçtüğünü sandığı şeyi ölçmüyorsa sessizce "geçti" der.)
#
# (2) "Failed to Use Accounts" = Xcode'un ASC HESAP OTURUMU süresi dolmuş.
#     Kalıcı çözüm: oturuma değil API ANAHTARINA imzalatmak. Gitignore'lu
#     scripts/.asc-auth.env varsa (ASC_KEY_ID + ASC_ISSUER_ID + ASC_KEY_PATH)
#     xcodebuild'e -authenticationKey* bayrakları geçilir — parolasız,
#     oturumsuz, tekrarlanabilir. Dosya yoksa eski hesap-oturumu yolu denenir.
AUTH_ARGS=()
if [ -n "$ASC_ENV_DOSYA" ]; then
  # shellcheck disable=SC1090
  . "$ASC_ENV_DOSYA"
  if [ -n "$ASC_KEY_ID" ] && [ -n "$ASC_ISSUER_ID" ] && [ -f "$ASC_KEY_PATH" ]; then
    AUTH_ARGS=(-authenticationKeyPath "$ASC_KEY_PATH" \
               -authenticationKeyID "$ASC_KEY_ID" \
               -authenticationKeyIssuerID "$ASC_ISSUER_ID")
    echo "   🔑 ASC API anahtarıyla ($(basename "$ASC_ENV_DOSYA")) — hesap oturumu gerekmez."
  fi
fi
# Bulut imzası anahtarsız OLMAZ; anahtar yarım okunduysa sessizce oturuma düşülmez.
[ "$EXPORT_IMZA" = bulut ] && [ ${#AUTH_ARGS[@]} = 0 ] && {
  echo "🔴 bulut imzası için ASC API anahtarı eksik ($ASC_ENV_DOSYA: ASC_KEY_ID/ASC_ISSUER_ID/ASC_KEY_PATH) — export YOK"; exit 1; }
rm -rf "$WORK/out-$BUILD"
# 🔴 HAM ÇIKTI TARİHLİ DOSYADA KALIR (2026-09-08). Eskiden `| tail -8` tam
# çıktıyı ÇÖPE atıyordu ve düşüşün sebebi sonradan okunamıyordu; kapı
# düşünce kanıt imha ediliyordu ([[feedback_kapi_kanit_imha]]).
LOGDIR="$(dirname "$0")/../tools/numbers/teslim-log"
# Kuru koşu teslim defterine yazmaz (o defter GERÇEK teslimlerin; kota sayımı onu okur).
[ "$KURU" = 1 ] && LOGDIR="$WORK/teslim-log"
mkdir -p "$LOGDIR"
EXPORT_LOG="$LOGDIR/export-$BUILD-$(date -u +%Y%m%dT%H%M%SZ).txt"
set +e
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$PLIST" \
  -exportPath "$WORK/out-$BUILD" -allowProvisioningUpdates "${AUTH_ARGS[@]}" \
  > "$EXPORT_LOG" 2>&1
EXPORT_RC=$?
set -e
# Günlük repoya girer: ev dizini yolu (kullanıcı adı) `~` olur
# (2026-09-24 · export-2003 günlüğü `Exported … to: /Users/<ad>/…` taşıdı).
sed -i '' "s|$HOME|~|g" "$EXPORT_LOG"
tail -8 "$EXPORT_LOG"

echo "== 3/3 sonuç =="
if [ "$EXPORT_RC" != "0" ]; then
  echo "🔴 EXPORT DÜŞTÜ (exit $EXPORT_RC) — build $BUILD YÜKLENMEDİ."
  echo "   ham çıktı: $EXPORT_LOG"
  # 🔴 SEBEP TAHMİN EDİLMEZ, APPLE'IN KENDİ KODUNDAN SINIFLANDIRILIR.
  # Eskiden HER düşüşe tek bir tanı basılıyordu ("Failed to Use Accounts →
  # .asc-auth.env kur"). 2026-09-08'de düşüş kimlikle İLGİSİZDİ — kimlik
  # satırı aynı koşuda ÇALIŞTI — ve yanlış tanı beni ASC anahtarlarını
  # kovalamaya gönderdi. Her düşüş dalı KENDİ adıyla anılır
  # ([[feedback_nonfatal_sayilmali]]).
  if grep -q "90382\|Upload limit reached" "$EXPORT_LOG"; then
    echo "   ⛔ SEBEP: APPLE GÜNLÜK YÜKLEME KOTASI DOLDU (90382)."
    echo "      Bu bir arıza DEĞİL bir SINIR. Kimlik/imza sorunu YOK."
    echo "      ⇒ PARK-ARAC. Kota ~1 gün sonra resetlenir; telefona kurulum"
    echo "        etkilenmez (T21: telefon devam eder, TestFlight karardır)."
    # K3 · KOTA ÖLÇÜM KANCASI (2026-09-10): "arşivden ÖNCE kota oku" kapısı
    # yazılamıyor, çünkü Apple'ın günlük limiti bu depoda HİÇ ÖLÇÜLMEDİ
    # (teslim-log'da 90382 yok; tahminle kapı yazmak "dolu alan ≠ doğru
    # değer" tuzağıdır). Bu satır limiti İLK düşüşte ölçer: o günün başarılı
    # yükleme sayısı deftere iner, sonraki kuşak kapıyı SAYIYLA yazar.
    KOTA_DEFTER="$LOGDIR/../kota-olcumu.txt"
    BUGUN_UTC="$(date -u +%Y%m%d)"
    BUGUN_YUKLEME="$(ls "$LOGDIR" 2>/dev/null | grep -c "export-[0-9]*-${BUGUN_UTC}T" || true)"
    echo "$(date -u +%FT%TZ) 90382 build=$BUILD bugunku_basarili_yukleme=${BUGUN_YUKLEME:-0}" >> "$KOTA_DEFTER"
    echo "      ⓘ kota ölçüldü → $(basename "$KOTA_DEFTER"): bugün ${BUGUN_YUKLEME:-0} başarılı yükleme sonrası sınır."
  elif grep -qi "Failed to Use Accounts\|authentication\|Unable to authenticate" "$EXPORT_LOG"; then
    echo "   ⛔ SEBEP: KİMLİK. scripts/.asc-auth.env kur"
    echo "      (ASC_KEY_ID / ASC_ISSUER_ID / ASC_KEY_PATH) ya da Xcode'da hesaba gir."
  elif grep -qi "provisioning\|code sign\|signing certificate" "$EXPORT_LOG"; then
    echo "   ⛔ SEBEP: İMZA/PROFİL. Distribution sertifikası ya da profil eksik."
  else
    echo "   ⛔ SEBEP SINIFLANDIRILAMADI — uydurma tanı YOK."
    echo "      Ham dosyayı oku: $EXPORT_LOG"
  fi
  exit 1
fi
if [ "$DEST" = "export" ]; then
  IPA=$(find "$WORK/out-$BUILD" -name "*.ipa" | head -1)
  [ -n "$IPA" ] || { echo "🔴 .ipa üretilmedi"; exit 1; }
  # KAPI İ2 — .ipa'nın DAĞITIM imzası ve entitlements'ı (#497). Ad-hoc arşiv
  #   export'ta yeniden imzalanmalı; ad-hoc ya da Development imzasıyla çıkan
  #   bir .ipa App Store Connect'te düşer ya da push'suz yaşar.
  IPA_ACIK="$WORK/ipa-$BUILD"; rm -rf "$IPA_ACIK"; mkdir -p "$IPA_ACIK"
  ditto -x -k "$IPA" "$IPA_ACIK"
  IPA_APP=$(ls -d "$IPA_ACIK"/Payload/*.app | head -1)
  IPA_IMZA=$(codesign -dv --verbose=4 "$IPA_APP" 2>&1 || true)
  printf '%s\n' "$IPA_IMZA" | grep -q '^Authority=Apple Distribution: ' && \
  printf '%s\n' "$IPA_IMZA" | grep -q '^TeamIdentifier=CB27R6K37R$' || {
    echo "🔴 .ipa dağıtım imzası YOK:"; printf '%s\n' "$IPA_IMZA" | grep -E '^(Signature|Authority|TeamIdentifier)=' | sed 's/^/   /'; exit 1; }
  codesign --verify --deep --strict "$IPA_APP" || { echo "🔴 .ipa imzası doğrulanmadı (codesign --verify)"; exit 1; }
  IPA_GOLD=$(printf '%s' "$ENT_GOLD" | "$PY" -c 'import json,sys
g=json.load(sys.stdin); g.update({"application-identifier":"CB27R6K37R.com.pcs.cryptohighway","com.apple.developer.team-identifier":"CB27R6K37R","beta-reports-active":True,"get-task-allow":False}); print(json.dumps(g))')
  ent_kapisi "$IPA_APP" "$IPA_GOLD" ".ipa" || exit 1
  echo "   🔐 .ipa: $(printf '%s\n' "$IPA_IMZA" | grep -m1 '^Authority=' | sed 's/^Authority=//; s/ (.*//') · entitlements altın değerde"
  echo "✅ .ipa hazır: $IPA"
else
  echo "✅ build $BUILD App Store Connect'e yüklendi — TestFlight işlemesi birkaç dakika sürer."
  echo "   (Doğrulamak istersen: ASC API builds listesi — script yalanı bir kez yaşandı.)"
fi
