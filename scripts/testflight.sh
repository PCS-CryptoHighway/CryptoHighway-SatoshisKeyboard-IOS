#!/bin/bash
# CryptoHighway — TestFlight'a TEK KOMUTLA arşivle + imzala + yükle.
#
# ⚠ BİR KEZLİK ELLE ADIM (2026-08-12'de ölçüldü, otomatikleştirilemez):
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

set -e
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
cd "$(dirname "$0")/.."
PBX=CryptoHighway.xcodeproj/project.pbxproj
WORK=${CHW_WORK:-$HOME/Library/Developer/Xcode/DerivedData/chw-tf}
mkdir -p "$WORK"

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
BID=$(grep -o 'PRODUCT_BUNDLE_IDENTIFIER = [^;]*;' "$PBX" | sed 's/.*= //; s/;$//' | sort -u)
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
# NEDEN BAĞLANAN ŞEY `nobetler.sh` DEĞİL: diskte 22 nöbet var. Hepsini teslime
#   bağlamak, ilgisiz bir nöbetin kırmızısının TestFlight'ı durdurması demektir;
#   böyle bir kapı ilk gürültüde SÖKÜLÜR ve geriye yine kapısızlık kalır.
#   Kapı bilerek DAR: yalnız dil hattı.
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

CUR=$(grep -m1 -o "CURRENT_PROJECT_VERSION = [0-9]*" "$PBX" | grep -o "[0-9]*")
BUILD=${CHW_BUILD:-$((CUR + 1))}
if [ "$BUILD" != "$CUR" ]; then
  echo "== build numarası $CUR → $BUILD =="
  /usr/bin/sed -i '' "s/CURRENT_PROJECT_VERSION = $CUR;/CURRENT_PROJECT_VERSION = $BUILD;/g" "$PBX"
fi

ARCHIVE="$WORK/CryptoHighway-$BUILD.xcarchive"
echo "== 1/3 arşiv (Release) =="
xcodebuild -scheme CryptoHighway -configuration Release -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" -allowProvisioningUpdates archive 2>&1 \
  | grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)" | grep -v AssetCatalog

[ -d "$ARCHIVE" ] || { echo "🔴 arşiv üretilmedi"; exit 1; }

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
echo "   ⏳ Bu adım Distribution kimliğiyle imzalar. 60 sn içinde ilerlemezse"
echo "      keychain izin dialogu bekliyordur — başlıktaki tek-seferlik adımı yap."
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
if [ -f "scripts/.asc-auth.env" ]; then
  # shellcheck disable=SC1091
  . scripts/.asc-auth.env
  if [ -n "$ASC_KEY_ID" ] && [ -n "$ASC_ISSUER_ID" ] && [ -f "$ASC_KEY_PATH" ]; then
    AUTH_ARGS=(-authenticationKeyPath "$ASC_KEY_PATH" \
               -authenticationKeyID "$ASC_KEY_ID" \
               -authenticationKeyIssuerID "$ASC_ISSUER_ID")
    echo "   🔑 ASC API anahtarıyla imzalanıyor ($ASC_KEY_ID) — hesap oturumu gerekmez."
  fi
fi
rm -rf "$WORK/out-$BUILD"
set +e
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$PLIST" \
  -exportPath "$WORK/out-$BUILD" -allowProvisioningUpdates "${AUTH_ARGS[@]}" 2>&1 | tail -8
EXPORT_RC=${PIPESTATUS[0]}
set -e

echo "== 3/3 sonuç =="
if [ "$EXPORT_RC" != "0" ]; then
  echo "🔴 EXPORT DÜŞTÜ (exit $EXPORT_RC) — build $BUILD YÜKLENMEDİ."
  echo "   'Failed to Use Accounts' görüyorsan: scripts/.asc-auth.env kur"
  echo "   (ASC_KEY_ID / ASC_ISSUER_ID / ASC_KEY_PATH) ya da Xcode'da hesaba gir."
  exit 1
fi
if [ "$DEST" = "export" ]; then
  IPA=$(find "$WORK/out-$BUILD" -name "*.ipa" | head -1)
  [ -n "$IPA" ] && echo "✅ .ipa hazır: $IPA" || { echo "🔴 .ipa üretilmedi"; exit 1; }
else
  echo "✅ build $BUILD App Store Connect'e yüklendi — TestFlight işlemesi birkaç dakika sürer."
  echo "   (Doğrulamak istersen: ASC API builds listesi — script yalanı bir kez yaşandı.)"
fi
