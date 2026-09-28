# Reklam adaptörü — AdMob ödüllü reklam belgesi (M2 · I3-g, KODSUZ)

**Tarih:** 2026-09-28 · **Dilim:** M2 · I3-g (`M2-MIMARI-NOTU.md` §8.2, §8.4) · **Dal:** `sk-m2-reklam` · **Taban:** IOS `origin/sk` @ `d14debbc`; Server okuması `origin/sk` @ `13a91769`.
**Kapsam:** bu belge **kod yazmaz**. `Service/Ads/*` salt okundu (diff 0). Bir gün `GADRewardedAdLoader` yazılacağında hangi adımların, hangi sırayla, kimin tarafından atılacağını ve neyin ölçüleceğini sabitler.
**Gizli değer kuralı:** AdMob uygulama kimliği, ad unit kimlikleri ve test kimlikleri **bu belgede yazılmaz**; yalnız adları ve nerede duracakları yazılır (§4).

---

## 1. Bugün ne var (ölçüldü)

### 1.1 iOS (`CryptoHighway/Service/Ads/`, 518 satır)
| Parça | Yer | Ne yapar |
|---|---|---|
| `RewardedAdLoader` protokolü | `RewardedAdLoader.swift:30` | SDK'dan bağımsız sözleşme: `isReady(for:)` :32 · `preload(_:)` :35 · `present(_:customData:completion:)` :40. Sonuç `RewardedAdOutcome` = `rewarded · dismissed · unavailable · failed(String)` |
| `StubRewardedAdLoader` | `RewardedAdLoader.swift:50` | SDK yokken derlenen boş yükleyici; her zaman `.unavailable` |
| `RewardedAdManager` | `RewardedAdManager.swift` | `loader = Stub…` :17 (adaptör buraya takılır) · bayrak anahtarı `ADS_ENABLED` :29 · `refreshAvailability` :53 · `canPresent` :121 · `present` :127 · `customData = "<uid>:<placement>"` :132 · `.rewarded` dalı :147 (tören yok, yalnız `onReward` → bakiye tazelenir) |
| `RewardedPlacement` | `RewardedPlacement.swift:36-48` | 5 yerleşim; `rawValue` = SSV `custom_data` tel sözleşmesi (değişmez). `isShopRail` :56 yalnız `daily_wheel`, `reward_double` |
| `RewardedAdsRail` | `RewardedAdsRail.swift` | Mağaza rayı; ödül SSV'den geç gelirse "bekliyor" cümlesi (`ads.reward.pending.*` :128-129) |
| `AdRewardStatusService` | `Service/BackendService/AdRewardStatusService.swift` | `GET /caravan/ad-reward/status`; cevap yoksa kart çizilmez (fail-closed) |

**Yok:** GoogleMobileAds SDK (pbxproj'de paket yok) · `GADApplicationIdentifier` · `SKAdNetworkItems` · ATT/UMP akışı · `GADRewardedAdLoader`.

### 1.2 Server (`src/features/caravan/ad-reward/`)
| Parça | Yer | Ne yapar |
|---|---|---|
| `AD_PLACEMENTS` | `caravan.ad-reward.service.ts:40` | 5 yerleşim (tablo §6) |
| SSV imza doğrulaması | `verifySsvSignature` · anahtar listesi `ADMOB_KEYS_URL` :70 (Google'ın herkese açık doğrulama anahtarları, 1 saat önbellek) | ECDSA/SHA256, `signature` öncesi sorgu imzalanır |
| Callback ucu | `GET /caravan/ad-reward/callback` (public, `caravan.public.route.ts:10`) · `ssvCallbackHandler` controller :37 | İmza → `processAdReward` → **her durumda 200** (AdMob yeniden denemesin) |
| İmza atlama kaçışı | `shouldSkipSsvVerification` controller :26 | Yalnız `NODE_ENV != production` **ve** `ALLOW_INSECURE_ADMOB_SSV=true` iken; üretimde imkânsız |
| Bayrak kapısı | `adsEnabled` :203 | `ADS_ENABLED` kapalıysa durum ucu boş liste, callback ödül vermez (log `caravan.ad-reward.flag.disabled`) |
| Günlük hak + abone bastırma | `processPlacementAdReward` :292 · durum ucu :235-245 | Aynı kapılar iki yolda; idempotency `ad:<transaction_id>` |
| Durum ucu | `GET /caravan/ad-reward/status` (kimlikli) | `{code, rewardGold, dailyCap, usedToday, remainingToday, suppressed, available}` |

---

## 2. Bulunan engeller (kod yazılmadan önce kapanmalı)

| # | Engel | Kanıt | Kim kapatır |
|---|---|---|---|
| **E1** | **Gizlilik sözü reklam SDK'sını yasaklıyor.** Politika açıkça "üçüncü taraf reklam SDK'sı kullanmıyoruz" diyor ve bir nöbet bunu kilitliyor. AdMob eklemek = politika metni değişikliği | `AppStoreSubmission/privacy-policy.html:214, :233, :256` · `NewComponents/Sheets/PrivacyPolicySheet.swift:118` · Server `src/features/app/legal.route.ts` · nöbet `tools/numbers/uyum_bagimlilik_guard.py` Y1 (`YASAK` kalıbı `admob|mobileads`, `IZIN`/`IZIN_REPO` kümeleri) ve Y3 (manifest beyanı) | **Reader** (hukuki metin, EN+TR) → sonra kod dilimi aynı commit'te: politika + `PrivacyInfo` + ASC formu + nöbetin bilinçli açılması (nöbetin kendi kuralı: "yeni tip = politika EN+TR + ASC formu AYNI commit'te") |
| **E2** | **SSV `ad_unit`i denetlenmiyor.** İmza yalnız "Google imzaladı" der; başka bir AdMob hesabının ad unit'i de bu URL'ye imzalı callback gönderebilir ve `custom_data`ya istediği kullanıcı kimliğini yazar. Günlük hak zararı sınırlar ama sıfırlamaz | `processAdReward` :250 `ad_unit` alanını okumuyor (`SsvQuery` tipinde var, kullanılmıyor) | Server (S2 işi, öneri): izinli ad unit listesi ortam değişkeninden (ad önerisi `ADMOB_REWARDED_AD_UNITS`), listede yoksa ödül yok + uyarı logu; test vektörü |
| **E3** | **`sk_h2o_daily` sunucuda yok** ve bastırma/`available` mantığı yalnız `rewardGold`a bakıyor; H2O ödülü (`rewardH2o`) bu hesaba girmiyor. `SK_ADS_ENABLED` de durum ucunu süzmüyor | `caravan.ad-reward.service.ts:235` (`p.rewardGold > 0`) · M2 notu §3.5 | Server S2 (not §3.5: `rewardH2o` add-only alan, H2O item yoluyla, `SK_ADS_ENABLED` kapalı doğar) |
| **E4** | **iOS enum'unda `sk_h2o_daily` yok**; yeni yerleşim kendi `ads.*` anahtarını almalı, yoksa `reklam_dili_guard` Y6b kırmızı | `RewardedPlacement.swift:36-48` · `reklam_dili_guard.py:53-58` | Gelecek kod dilimi (bu belge değil) |
| **E5** | **AB/Birleşik Krallık rıza akışı.** Kişiselleştirilmemiş reklam da Google politikasında AB'de rıza mesajı (UMP) ister | Google AdMob politikası (kurulumda güncel metinle doğrulanır — **ölçülemedi**, bu oturumda ağdan okunmadı) | Reader: AdMob konsolunda GDPR mesajı; kod dilimi: UMP akışı |
| **E6** | **`app-ads.txt`.** AdMob, App Store kaydındaki geliştirici sitesinde `app-ads.txt` bekler; yoksa dolum düşer | AdMob gereksinimi (kurulumda doğrulanır) | Reader (site yayını) |
| **E7** | **SDK API adları sürüme göre değişti** (Swift'te `GAD` ön eki kalktı; SSV özel metin alanının adı değişti). Bu belgedeki adlar kavramsaldır | — | Kod dilimi: kurulan SDK sürümünün başlık dosyasından doğrular, belgeyi günceller |

---

## 3. Reader adımları (sırayla; hiçbiri bu oturumda yapılmadı)

| # | Adım | Nerede | Çıktı (değer yazılmaz, yalnız yeri) | Bağımlı |
|---|---|---|---|---|
| R1 | Gizlilik politikası EN+TR güncellemesi (E1) — reklam ağı, kişiselleştirilmemiş reklam, SSV'de giden kullanıcı kimliği | `privacy-policy.html`, uygulama içi sayfa, Server `legal.route.ts` | Onaylı metin | — |
| R2 | AdMob hesabı (yoksa) + uygulamayı App Store kaydına bağla | AdMob konsolu | **AdMob uygulama kimliği** → §4 G1 | — |
| R3 | Ödüllü (rewarded) ad unit oluştur. **Öneri: tek ad unit** (yerleşim zaten `custom_data`da taşınıyor; SSV URL ve izin listesi tek yerde) | AdMob › Ad units | **Ad unit kimliği** → §4 G2 | R2 |
| R4 | Ad unit'e SSV URL gir: `<üretim API kökü>/caravan/ad-reward/callback` → konsolun "Verify URL" düğmesi | AdMob › ad unit › Server-side verification | Doğrulama logu (§7 Ö1) | R3 + üretim sunucusunda E2 |
| R5 | AB/UK rıza mesajı (UMP) yayınla (E5) | AdMob › Privacy & messaging | Mesaj yayında | R2 |
| R6 | `app-ads.txt` geliştirici sitesine (E6) | App Store kaydındaki site | Dosya yayında | R2 |
| R7 | ASC › App Privacy formu: reklam verisi beyanı (kod dilimiyle aynı gün) | App Store Connect | Form güncel | R1 |
| R8 | Üretimde `ADS_ENABLED` ve `SK_ADS_ENABLED` açmak (canlı yazma) | Server bayrak tablosu | Bayrak açık | Ö1–Ö4 yeşil |

---

## 4. Gizli değerler — ad ve yer (değerler asla repoya girmez)

| # | Ad | Nerede durur | Nasıl okunur |
|---|---|---|---|
| G1 | AdMob uygulama kimliği → Info.plist anahtarı `GADApplicationIdentifier` | Repo dışı yerel yapı dosyası (öneri `Config/Reklam.local.xcconfig`, `.gitignore`'da), build ayarı adı `GAD_APPLICATION_IDENTIFIER` | Info.plist'te `$(GAD_APPLICATION_IDENTIFIER)` — emsal: `SKAPIBase` = `$(SK_API_BASE)` (`Info.plist:82-83`) |
| G2 | Ödüllü ad unit kimliği → Info.plist anahtarı `SKAdMobRewardedUnit` | Aynı yerel dosya, build ayarı `SK_ADMOB_REWARDED_UNIT` | Adaptör `Bundle.main` üzerinden okur; boşsa `isReady` hep `false` (OFFLINE gibi: reklam yok, kart yok) |
| G3 | Google'ın herkese açık test ad unit'i | Google'ın "test ads" belgesi | Debug yapıda G2 yerine; değeri bu belgeye yazılmaz |
| G4 | Server izin listesi (E2) | Server `.env` (Reader verir), ad önerisi `ADMOB_REWARDED_AD_UNITS` | `.env` içeriği okunmaz |

**Boş değer davranışı:** G1 boşken SDK başlatılmaz (Google SDK kimliksiz açılışta çöker) → adaptör takılmaz, `StubRewardedAdLoader` kalır. Yeni nöbet önerisi `reklam_kimlik_guard`: repo ağacında AdMob kimlik biçimi (uygulama ya da ad unit) 0.

---

## 5. Info.plist · SKAdNetwork · PrivacyInfo · ATT

- **`GADApplicationIdentifier`:** §4 G1 yoluyla.
- **`SKAdNetworkItems`:** Google'ın yayımladığı liste (Google'ın kendi kimliği + üçüncü taraf alıcılar). Liste kurulum günü Google belgesinden alınır, Info.plist'e dizi olarak girer; kaynak ve tarih yorumla yazılır.
- **ATT yok (bilinçli):** `NSUserTrackingUsageDescription` **eklenmez**, `requestTrackingAuthorization` **çağrılmaz**. Her istek kişiselleştirilmemiş: istek ek parametresi `npa = 1`. IDFA okunmaz. Sonuç: ATT izni sorulmaz; `NSPrivacyTracking` = `false` kalabilir.
- **`PrivacyInfo.xcprivacy`:** GoogleMobileAds kendi manifestini taşır (Xcode gizlilik raporunda birleşir). Uygulama manifestine SDK'nın topladığı tipler (ör. reklam verisi, ürün etkileşimi, kaba konum) kurulum günü SDK manifestinden **okunarak** eklenir — tahminle değil. `uyum_bagimlilik_guard` Y3'ün `BEYAN` kümesi aynı commit'te genişler.
- **Ölçülemedi:** SDK'nın güncel manifestindeki tip listesi (SDK kurulmadı).

---

## 6. Yerleşimler

| `rawValue` (tel sözleşmesi) | Swift adı | Ödül | Günlük hak | Abone bastırma | Rayda | Durum |
|---|---|---|---|---|---|---|
| `daily_wheel` | `dailyGold` | 200 Gold | 1 | hayır | evet | kurulu |
| `reward_double` | `extraGold` | 100 Gold | 5 | evet | evet | kurulu |
| `forge_boost` | `forgeBoost` | 0 | 3 | — | hayır | kurulmamış (tetikleyen yer yok) |
| `lfa_revive` | `lfaRevive` | 0 | 5 | — | hayır | kurulmamış |
| `energy_refill` | `energyRefill` | 0 | 3 | — | hayır | kurulmamış |
| **`sk_h2o_daily`** | (yeni, kod dilimi) | **2 H2O** (centi 200, item yolu) | **3** | M2 notu belirtmez → S2 kararı | evet (SK mağaza rayı) | **yok** — Server S2 (E3) + iOS kod dilimi (E4) |

Kaynak: Server `AD_PLACEMENTS` :40 · M2 notu §3.5. Arşivdeki `sk_gold_extra` önerisi M2 notuna girmedi → doğmaz.

---

## 7. Bayraklar — iki kapı + yükleyici

| `ADS_ENABLED` | `SK_ADS_ENABLED` | Yükleyici | CH yerleşimleri | `sk_h2o_daily` |
|---|---|---|---|---|
| kapalı | — | — | yok | yok |
| açık | kapalı | Stub | yok (`isReady` false) | yok |
| açık | kapalı | GAD | çizilir (sunucu `available`) | yok |
| açık | açık | GAD | çizilir | çizilir (sunucu `available`) |

Bugün: iki bayrak da **kapalı**, yükleyici **Stub** → hiçbir yüzey çizilmez (not §8 D8: yapılmamış şey görünmez). `SK_ADS_ENABLED` Server S2-a'da kapalı doğar; iOS o anahtarı ayrıca okumaz — sunucu durum ucunda `sk_h2o_daily`yi süzer (tek kural tek yerde, `RewardedAdManager` yorumunun ilkesi).

---

## 8. `GADRewardedAdLoader` adaptör taslağı (imza + akış; kod değil)

**Dosya:** `Service/Ads/GADRewardedAdLoader.swift` (yeni) · **Takılma:** uygulama açılışında, rıza (UMP) toplandıktan ve SDK başlatıldıktan sonra `RewardedAdManager.shared.loader = GADRewardedAdLoader(adUnit: <G2>)`; G1/G2 boşsa takılmaz.

**İmzalar (protokol aynen, yeni bir şey eklenmez):**
```
final class GADRewardedAdLoader: RewardedAdLoader
  init?(adUnit: String)                       // boş dize → nil (Stub kalır)
  func isReady(for placement: RewardedPlacement) -> Bool
  func preload(_ placement: RewardedPlacement)
  func present(_ placement: RewardedPlacement, customData: String,
               completion: @escaping (RewardedAdOutcome) -> Void)
```

**Akış:**
1. **Tek önbellek:** tek ad unit → tek yüklenmiş reklam. `isReady` = "yüklü reklam var ve süresi dolmadı". Yerleşim ayrımı reklamda değil `customData`da.
2. **`preload`:** yüklü reklam yoksa ve yükleme uçuşta değilse bir istek (`npa = 1`). Hata → sessiz, bir sonraki `refreshAvailability`de yeniden (üstel geri çekilme, tavanlı). Başarı → `RewardedAdManager.refreshAvailability()` (ana thread).
3. **`present`:** yüklü reklam yoksa hemen `.unavailable`. Varsa: SSV seçeneklerine **özel metin = `customData`** (`<uid>:<placement>`) göstermeden **önce** yazılır; en üstteki view controller'dan sunulur; önbellek boşaltılır.
4. **Sonuç eşlemesi:** ödül olayı geldi → bayrak; reklam kapandı → bayrak açıksa `.rewarded`, değilse `.dismissed`; sunum hatası → `.failed(<hata kodu, metin değil>)`. Completion tam **bir kez**.
5. **Ödül istemcide doğmaz:** `.rewarded` yalnız "izleme bitti" sinyali; bakiye SSV ile sunucuda artar. Rayın "bekliyor" cümlesi (`RewardedAdsRail.swift:128`) SSV gecikmesini karşılar.
6. **Arka plan / kesinti:** sunum sırasında uygulama arka plana giderse sonuç SDK'nın kapanış olayında verilir; ikinci completion yok.

**Kabul (gelecek kod dilimi için):** Debug SUCCEEDED · `uyum_bagimlilik_guard` bilinçli açılmış ve yeşil · `reklam_dili_guard` yeşil · yeni `reklam_kimlik_guard` yeşil · test reklamıyla simülatörde tam izleme → `.rewarded` · erken kapatma → `.dismissed` · G2 boş → Stub (kare: ray yok).

---

## 9. Ölçüm planı — SSV gidiş-dönüş

| # | Ne ölçülür | Nasıl | Kanıt | Durum |
|---|---|---|---|---|
| Ö1 | İmza yolu üretimde çalışıyor | R4 "Verify URL" → üretim logu. Bayrak kapalıyken ödül verilmez; imza geçerse log imza hatası **değil**, `custom_data` eksikliği ya da `flag.disabled` olur (`processAdReward` :250 sırası) | Log satırı + zaman | Ölçülemedi (hesap yok) |
| Ö2 | Yabancı ad unit reddi (E2) | Server testi: izin listesinde olmayan `ad_unit` → ödül yok | Test çıktısı | Server S2 işi |
| Ö3 | Uçtan uca, test reklamı | Debug + test ad unit (G3) + yerel/erişilebilir sunucu, `ADS_ENABLED` açık (yalnız yerel DB): izle → SSV → `economyMutation` `AD_SSV` satırı → `/caravan/ad-reward/status` `usedToday +1` → istemci bakiyesi | DB satırı + durum ucu cevabı + kare | Ölçülemedi. **Bilinmiyor:** test reklamlarının SSV callback'i gönderip göndermediği ve Google'ın yerel sunucuya erişimi (herkese açık HTTPS gerekir) |
| Ö4 | Günlük hak ve idempotency | Aynı `transaction_id` iki kez → tek satır; `dailyCap+1`'inci izleme → ödül yok, `available=false` | Mevcut testler (`tests/caravan/*`) + canlı bir tur | Testler var; canlı ölçülemedi |
| Ö5 | `sk_h2o_daily` H2O yolu | 3 izleme → H2O +6 (centi 600), 4. → yok | DB + `/sk/wallet` `h2oCenti` | S2 sonrası |
| Ö6 | Gecikme | Kapanış anı → bakiye değişimi arası süre (p50/p95) | Telemetri iki olay zaman farkı | TF'de |

---

## 10. Kaynaklar
- `M2-MIMARI-NOTU.md` §1.2 (reklam satırı), §1.4 G11, §3.5, §8.2 I3-g, §9 D8
- Plan arşivi Ek B "G. IAP, reklam, çerçeve" (`humming-yawning-moon-arsiv.md:269`)
- IOS `Service/Ads/*`, `Service/BackendService/AdRewardStatusService.swift`, `Info.plist`, `PrivacyInfo.xcprivacy`, `tools/numbers/{uyum_bagimlilik,reklam_dili}_guard.py`
- Server `src/features/caravan/ad-reward/*`, `caravan.public.route.ts`, `feature-flag.service.ts:75`, `.env.example:58`
