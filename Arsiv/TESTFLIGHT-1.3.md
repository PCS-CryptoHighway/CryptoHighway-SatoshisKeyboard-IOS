# TESTFLIGHT — yayına çıkarma sırası

Bu dosya, TestFlight'a build göndermenin kafada değil **elde** durması için var.
Her adım gerçekten çalıştırılarak doğrulandı; doğrulanamayan yerler açıkça
işaretli.

---

## ÖN KOŞUL DENETİMİ (2026-08-05, arşiv alınarak doğrulandı)

| Kontrol | Durum |
|---|---|
| Release arşivi alınabiliyor | ✅ `build/CryptoHighway.xcarchive` üretildi |
| Team ID tutarlı | ✅ `CB27R6K37R` (proje seviyesindeki ikinci ID hedefi etkilemiyor) |
| Sürüm / build | ✅ `1.2 (228)` |
| Minimum iOS | ✅ `17.6` |
| `ITSAppUsesNonExemptEncryption` | ✅ `false` — her yüklemede şifreleme sorusu sorulmaz |
| `PrivacyInfo.xcprivacy` pakette | ✅ (tanı verisi + DeviceID beyanı dahil) |
| Uygulama ikonu | ✅ |
| Gereksiz izin metni yok | ✅ (tracking/kamera/fotoğraf kullanılmıyor) |
| **Apple Distribution sertifikası** | ❌ **YOK — TEK ENGEL** |

`security find-identity -v -p codesigning` çıktısında yalnız iki **Apple
Development** kimliği var, sıfır dağıtım kimliği. Arşiv bu yüzden geliştirme
sertifikasıyla imzalandı; TestFlight **dağıtım** imzası ister.

---

## 1. DAĞITIM SERTİFİKASI (yalnız bir kez — hesap sahibi yapar)

Xcode → Settings → Accounts → `CB27R6K37R` takımına **Account Holder** ya da
**Admin** rolüyle giriş yap → **Manage Certificates…** → sol alttaki **+** →
**Apple Distribution**.

Bu adım Apple kimliğiyle oturum açmayı gerektirir; komut satırından
yapılamaz. Sertifika oluştuğunda `security find-identity -v -p codesigning`
çıktısında `Apple Distribution: ...` görünür — kontrol budur.

---

## 2. ARŞİV

```bash
cd /Users/ustareader/Documents/CryptoHighwayIOS
rm -rf build/CryptoHighway.xcarchive
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild -project CryptoHighway.xcodeproj -scheme CryptoHighway \
  -configuration Release -destination 'generic/platform=iOS' \
  -archivePath build/CryptoHighway.xcarchive \
  -allowProvisioningUpdates archive
```

Doğrulama — **geliştirme değil dağıtım** imzası olmalı:

```bash
codesign -dvv build/CryptoHighway.xcarchive/Products/Applications/CryptoHighway.app 2>&1 | grep Authority
# beklenen: Authority=Apple Distribution: ...
```

> Derleme sırasında `AssetCatalogSimulatorAgent ... NSCocoaErrorDomain Code=256`
> satırları görünür. Bunlar **zararsızdır ve önceden vardır**: 18 SVG varlığının
> içine gömülü base64 PNG'lerden kaynaklanır, derlemeyi etkilemez.

---

## 3. YÜKLEME

**Yol A — Xcode Organizer (en az sürtünme).** Window → Organizer → arşivi seç →
**Distribute App** → App Store Connect → Upload. İmzayı ve profili Xcode halleder.

**Yol B — komut satırı.** App Store Connect API anahtarı gerekir
(App Store Connect → Users and Access → Integrations → App Store Connect API →
`.p8` indir, `~/.appstoreconnect/private_keys/` altına koy):

```bash
xcodebuild -exportArchive \
  -archivePath build/CryptoHighway.xcarchive \
  -exportPath build/export \
  -exportOptionsPlist ExportOptions.plist \
  -allowProvisioningUpdates

xcrun altool --upload-app -f build/export/CryptoHighway.ipa -t ios \
  --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>
```

`ExportOptions.plist` depoda hazır (`method: app-store-connect`,
`manageAppVersionAndBuildNumber: false` — build numarasını Apple'ın sessizce
değiştirmesini istemiyoruz, numara bizim disiplinimiz).

---

## 4. YÜKLEMEDEN SONRA

- Build işlenmesi ~5-15 dakika sürer, sonra TestFlight'ta görünür.
- **Backend'in deploy edilmiş olması gerekir** — TestFlight'taki uygulama
  `api.cryptohighway.app`'e konuşur. Deploy: `CryptoHighwayServer` deposunda
  `bash scripts/deploy-prod.sh`.
- Test kullanıcıları oyuna girmeden önce kayıt zincirini doğrula:
  `npm run verify:signup` (sunucuda) — 8 adımın tamamı geçmeli.

---

## BUILD NUMARASI DİSİPLİNİ

Her yükleme için `CURRENT_PROJECT_VERSION` **artmak zorunda** ve aynı sürüm
altında tekrar edemez. İki yerde birden değişir:

```bash
sed -i '' 's/CURRENT_PROJECT_VERSION = 228;/CURRENT_PROJECT_VERSION = 229;/g' \
  CryptoHighway.xcodeproj/project.pbxproj
```
