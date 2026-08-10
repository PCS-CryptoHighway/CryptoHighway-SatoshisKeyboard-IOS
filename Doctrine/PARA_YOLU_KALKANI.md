# PARA YOLU KALKANI

**Tarih:** 2026-08-07
**Kapsam:** abonelik · paket · founder · event pack · caravan item · Gold topup ·
sezon premium · VIP · reklam ödülü · teklif rayı · iade
**Durum:** tasarım belgesi. Hiçbir kod bu belgeyle değişmedi.

---

## 0. TEK CÜMLE

Bugünkü altı hatanın hepsi aynı kök sınıftan geldi — *iki taraf birbirinden
bağımsız kuruldu ve hiç karşılaştırılmadı* — ama **üçü kod hatası, üçü veri
hatasıydı.** Bu ayrım kalkanın tamamını belirler:

> **Kod hatasını tip ve test yakalar. Veri hatasını yalnızca GERÇEK VERİYE
> bakan bir kontrol yakalar.**
>
> H3 (FK türü), H5 (şema union'ı) ve ITEM yolundaki hâlâ açık ikizi kod
> hatasıdır — derleyici veya test yakalayabilirdi.
> H4 (`ULTIMATE_MASTER` üretimde yok), H6 (`pack.starter` ≠ `pack.starter099`)
> ve H1'in tetiklendiği koşul veri/ortam hatasıdır — **ne kadar test yazılırsa
> yazılsın hiçbiri bunları yakalayamazdı**, çünkü test kendi tohumladığı
> veritabanına bakar, üretime bakmaz.

Bugüne kadar kurulan her koruma (üç script) elle çalıştırılıyor. Bir kalkanın
kalkan olması için **kimsenin hatırlamak zorunda olmaması** gerekir.

### Bugünkü altı hata — bu belgede kullanılan kısaltmalar

| # | Hata | Sınıf |
|---|---|---|
| **H1** | İstemci satın alınan ürünü ekrandan aldı, Apple makbuzundan değil → bütünlük kontrolü reddetti, kuyruk kendini zehirledi | kod + ortam |
| **H2** | Apple sandbox 5000001 aralıklı hata; yeniden deneme yoktu | ortam |
| **H3** | `UserSubscription.storeProductId` UUID bekleyen FK; koda Apple ürün dizesi yazıldı → P2003, ödeme ALINDIKTAN sonra | kod |
| **H4** | `ULTIMATE_MASTER` üretimde hiç yaratılmamıştı; tier-4 grant istiyordu → "Item not found", ödeme sonrası | veri |
| **H5** | PACK, istek şemasındaki union'da yoktu (komut şemasında, serviste, istemcide vardı) | kod |
| **H6** | iOS `pack.starter` satıyor, backend `pack.starter099` tanımlıyordu | veri |

---

## 1. ÇITA TABLOSU

Kanıt sütunundaki her `DOSYA:SATIR` bu belge yazılırken kaynaktan okunarak
doğrulandı. Sektör sütunu, doğrulanmış bir kaynağı olmayan yerlerde "yaygın
uygulama" olarak işaretlendi — kesin dille yazılmadı.

| # | Sektör standardı | Bizde bugün | Fark | Kanıt |
|---|---|---|---|---|
| 1 | Grant edilecek ürünün kimliği **imzalı makbuzdan** okunur; ekrandaki seçim yalnız niyet beyanıdır | Abonelik, starter, founder bugün `transaction.productID`'ye çevrildi. **Event Pack hâlâ ekrandan alıyor**, üstelik doğru UUID aynı DTO'nun ilk alanında duruyor | Bir yüzey hâlâ H1'in tam koşulunda | `LiveEventDetailView.swift:321-323` gönderilen: `pack.appleProductId`; `EventsService.swift:57` DTO ilk alanı: `caravanItemId` |
| 2 | FK kolonuna yalnız **çözülmüş iç kimlik** yazılır; dış sağlayıcı dizesi ayrı kolonda durur | ITEM dalı `providerProductId`'yi doğru çözüyor ama yazma anında ham komutu spread ediyor; `caravanItemId` hâlâ Apple dizesi | **H3'ün birebir ikizi ITEM yolunda AÇIK.** PACK'te düzeltilmiş, TOPUP yapısal olarak güvenli — yalnız ITEM asimetrik | `purchase.service.ts:80-104` (fallback çözümü) vs `:261-266` (`commandForCreate` spread'i); `schema.prisma:443,454` FK: `caravanItem CaravanItem? @relation(fields:[caravanItemId], references:[id])` |
| 3 | Ödeme **başlatılmadan önce** ürünün teslim edilebilirliği doğrulanır | Hiçbir yerde ön kontrol yok. Grant `$transaction` içinde patlıyor; Apple parayı almış oluyor | Ödeme sonrası patlama, H4'ün tam mekanizması | `user.item.service.ts:590-592` `throw new HttpError(404, \`Item ${itemCode} not found\`)`; çağrı yeri `purchase.service.ts:318-380` tek `$transaction` içinde |
| 4 | Katalog **tek kaynaktan** türer; istemci ve sunucu aynı listeyi okur | İki taraf elle yazılıyor. `.storekit` 8 ürün taşıyor; `storeproduct.seed.json` aynı 8'i taşıyor; ama `starter099`, `founder`, `season1_premium_pass` hiçbirinde yok | H6'nın kök sebebi hâlâ yapısal olarak mevcut | `CryptoHighway.storekit` 8 `productID`; `storeproduct.seed.json` 8 `appleProductId`; `seed-offer-templates.ts:50` `com.cryptohighway.pack.starter099` — ikisinde de YOK |
| 5 | Grant içerikleri **yazma anında** doğrulanır — var olmayan bir içerik kataloğa girmez | `TIER_GRANTS` 23 kod istiyor; kanonik seed hattı 23 kod üretiyor ama **üçü farklı**: `ULTIMATE_MASTER`, `REFINEMENT_BOOST_SCROLL`, `REFINEMENT_COPY_SCROLL` hiçbir seed script'ine bağlı değil | **H4 kapanmadı.** Taze bir veritabanı bugünkü hatayı aynen üretir | `tier-grant.config.ts:83,194` `'ULTIMATE_MASTER'`; `src/seed/start.ts:368-396` `seedMasterItems()` yalnız APS/OMEGATSU/FIRE; `item.seed.json` 20 kod, `ULTIMATE_MASTER` yok; `src/seed/master-items.seed.ts:62` tek tanım yeri, **hiçbir npm script'inde referansı yok** (`package.json:44,51` yalnız `start.ts`) |
| 6 | Geçici sağlayıcı hatası yeniden denenir; **deterministik hata denenmez** | Ayrım yok. iOS başarısızlıkta `finish()` çağırmıyor → StoreKit sonsuza kadar aynı deterministik hatayı tekrar sürüyor | H2 için deneme yok; H3/H4/H5/H6 için sonsuz sessiz döngü | `IAPManager.swift:183` tek iz: `iapLog.error("...left unfinished for retry")` — sunucuya rapor yok |
| 7 | Test ortamı bütünlük kontrolünü **tetikleyebilmelidir** | Mock adapter beklenen `productId`'yi yankılıyor → kontrol prod dışında matematiksel olarak tetiklenemez | **"Hiçbiri testte yakalanmadı" cümlesinin yapısal cevabı** | `mock.adapter.ts:61` `const finalProductId = productId \|\| receiptToken \|\| 'mock_topup_10'`; `store-provider/index.ts:8,17-21` prod dışında her iki adapter de mock; kontrol `purchase.service.ts:184` |
| 8 | Hata metni kullanıcının dilinde; **paranın durumu açıkça söylenir** | `AppError.localizedMessage` sunucunun ham `message`'ını yerelleştirilmiş anahtarın ÖNÜNDE döndürüyor → 40+ satırlık EN/TR tablosu satın alma yolunda ölü | Türkçe cihazda "Pack not found or inactive" görülür. Ödeme sonrası hiçbir yolda para güvencesi cümlesi yok | `AppError.swift:82-87` (`dynamicMessage` önce, `NSLocalizedString(key)` sonra); sabit metinler: `CaravanViewModel.swift:124` (İngilizce), `CaravanTopupsViewModel.swift:136` (Türkçe), `PurchaseScreen.swift:403,729,1688,1774` (İngilizce) |
| 9 | İade tüm ürün tiplerini kapsar | `processRefund` yalnız TOPUP ve ITEM tanıyor; **PACK dalı yok** | Paket iadesinde para geri gider, mal kalır | `refund.service.ts:87` (TOPUP), `:200` (ITEM) — üçüncü dal yok |
| 10 | Apple'ın `CONSUMPTION_REQUEST`'i cevaplanır | Bildirim geliyor, `PRICE_INCREASE`/`TEST` ile aynı sepette loglanıp geçiliyor | H3/H4 gibi "para alındı, teslim edilmedi" vakalarında Apple sorduğunda cevap vermiyoruz | `subscription.service.ts:163-167` `case NotificationTypeV2.CONSUMPTION_REQUEST:` → `logger.info('[apple-webhook] notification received (no state change)')` |
| 11 | Consumable kurtarma için sunucu tarafı mutabakat kuyruğu bulunur | `Transaction.unfinished` doğru kurulmuş ama tek kurtarıcı o. Sunucuda mutabakat işi yok | Restore düğmesi consumable'ı yapısal olarak kurtaramaz (`currentEntitlements`'ta görünmezler) | `IAPManager.swift:126-130,141`; `src/jobs/` altındaki 10 işin hiçbiri satın alma mutabakatı değil |

### Çıtayı TUTTUĞUMUZ yerler — kalkan bunları bozmamalı

Bunlar doğrulandı ve **korunacak**:

- **Grant atomik.** `_processPurchaseTransaction` Purchase kaydını ve grant'ı
  tek `prisma.$transaction` içinde yapıyor (`purchase.service.ts:318-380`;
  grant çağrıları `:334`, `:338`, `:361`, `:372`). Grant patlarsa Purchase satırı
  da geri alınır → "kayıtlı ama teslim edilmemiş" hayalet kayıt oluşamaz.
- **Bütünlük kontrolü doğru kurulmuş** (`purchase.service.ts:184-195`) ve
  ucuz makbuzla pahalı tier istemeyi engelliyor. Gevşetilmeyecek.
- **İdempotency gerçek.** `@@unique([provider, transactionId])` + P2002 → 409 →
  kazananı döndürme yolu var (`purchase.service.ts:277-297`).
- **409 ayrıştırması doğru** (`IAPManager.swift:168-181`): yalnız "another
  account" unfinished bırakılıyor.
- **`GrantRoute`** recovery isteğini direct istekle birebir aynı yapıyor
  (`IAPManager.swift:197-213`).
- **`audit-storefront-integrity.ts` zaten var** ve iki zararı doğru ayırıyor
  (ÖLÜ BUTON / YANLIŞ SATIŞ), varsayılanı kuru çalıştırma, ihlalde `exit(1)`.
  Kalkanın çekirdeği bu dosya — sıfırdan yazılmayacak, **genişletilecek ve
  bağlanacak**.

---

## 2. KALKAN TASARIMI

**Tek ölçüt:** *bugünkü altı hatadan hangisi bu maddeyle ÖNCEDEN yakalanırdı?*
Cevabı olmayan madde bu listede yok.

| Madde | Katman | Yakaladığı |
|---|---|---|
| A1 — Açık `create` yükü, spread yasağı | derleme | **H3** + ITEM'deki açık ikizi |
| A2 — Union tek kaynaktan türer | derleme | **H5** |
| A3 — `ItemCode` seed kataloğundan türeyen tip | derleme | **H4** |
| A4 — Swift'te kimlik tipi sarmalayıcısı | derleme | **H1** (event pack kolu) |
| B1 — Mock adapter uyuşmazlık modu | test | **H1** |
| B2 — HTTP rotasından geçen gövde testi | test | **H5** |
| B3 — Katalog eşleşme testi | test | **H6** |
| B4 — Grant içeriği çözülebilirlik testi | test | **H4** |
| B5 — ITEM fallback yolu testi | test | ITEM'deki H3 ikizi |
| B6 — Aralıklı hata adapter'ı | test | **H2** |
| C1 — Açılışta vitrin eşleşme invariantı | boot | **H6**, **H4** (üretim verisinde) |
| C2 — Açılışta grant teslim edilebilirlik invariantı | boot | **H4** |
| D1 — Ödeme ÖNCESİ teslim edilebilirlik kapısı | çalışma zamanı | **H4**, **H6** |
| D2 — İstemci kimlik doğrulaması + evrensel `rememberRoute` | çalışma zamanı | **H1** |
| D3 — Sınıflandırılmış yeniden deneme | çalışma zamanı | **H2** |
| D4 — `PurchaseIncident` kaydı | çalışma zamanı | **H2**; 1/3/4/5/6'yı sessizden görünüre çevirir |

---

## 3. KATMANLAR

### (a) DERLEME / TİP ZAMANI

Amaç: **kod hatasının derlenmesini engellemek.** Bu katman veri hatasını
yakalayamaz — H4/H6'yı buraya yıkmaya çalışmak yanlış olur (A3 istisnası
aşağıda açıklandı).

---

#### A1 — Purchase `create` yükü açıkça kurulur; ham komut asla spread edilmez

**Yakaladığı: H3 ve ITEM yolundaki hâlâ açık ikizi.**

**Nerede:** `src/features/purchase/purchase.service.ts:261-270`

Bugünkü hâl: `commandForCreate` ham komuttan spread ediliyor ve içinde
`caravanItemId` HÂLÂ Apple ürün dizesidir (fallback dalına düşen her istekte).
`packProductId` tam bu sebeple elle düşürülmüş (`:255-260` yorumu) — yani
düzeltme bir kez yapılmış ama **sınıf olarak değil, tek vaka olarak**.

**Konulacak:** spread yerine alan alan yazılan bir kurucu:

```ts
function buildPurchaseCreateData(
  cmd: PurchaseCommand,
  resolved: ResolvedPurchase,          // { caravanItemId?: string; topupId?: string; packId?: string }
  validation: ValidationResult,
): Prisma.PurchaseUncheckedCreateInput {
  return {
    userId: cmd.userId,
    provider: cmd.provider,
    receipt: cmd.receipt,
    type: cmd.type,
    caravanItemId: resolved.caravanItemId ?? null,   // ← ÇÖZÜLMÜŞ id, komuttan DEĞİL
    topupId:       resolved.topupId ?? null,
    packId:        resolved.packId ?? null,
    transactionId: validation.transactionId,
    originalTransactionId: validation.originalTransactionId ?? '',
  };
}
```

Kritik nokta: `resolved` yalnız üç dalın **çözüm** adımında doldurulur (ITEM
dalında `item.id`, fallback dalında `caravanItemByProductId.id`). Komuttan gelen
dize bu nesneye hiç girmez.

**Hata durumunda davranış: DERLENMEZ.**
`Prisma.PurchaseUncheckedCreateInput` dönüş tipi bildirildiği an, Purchase
modelinde olmayan bir alan (`packProductId` gibi) tip hatası verir; eksik bırakılan
FK ise `null` yazmaya zorlar. Bugünkü `as PurchaseCommand & { packProductId?: string }`
cast'i tipi susturuyordu — kalkan tam olarak o cast'i kaldırmaktır.

**Neden durdurma:** bu bir kod hatası, üretimde hiçbir belirsizliği yok. Derleme
zamanında durdurmanın maliyeti sıfır; çalışma zamanında maliyeti P2003 + alınmış
para.

---

#### A2 — `PurchaseType` union'ı tek kaynaktan türer

**Yakaladığı: H5.**

**Nerede:** `src/features/purchase/purchase.schema.ts` (istek şeması) ·
komut şeması · `src/features/purchase/purchase.service.ts:74,108` (servis dalları)

Bugün union üç ayrı yerde ELLE tekrar ediliyor. Bugün PACK kapandı, ama dördüncü
bir tip eklendiğinde H5 birebir tekrar mümkün.

**Konulacak:** istek şeması komut şemasından türetilir (ör. `z.discriminatedUnion`
girdileri tek bir `PURCHASE_REQUEST_SHAPES` haritasından okunur) **ve** Prisma
`PurchaseType` enum'unun tam kapsandığı derleme zamanında kanıtlanır:

```ts
// Prisma enum'undaki her değer için bir şema OLMAK ZORUNDA — eksikse tip hatası.
const REQUEST_SHAPES: Record<PurchaseType, z.ZodTypeAny> = {
  [PurchaseType.ITEM]:  itemRequestSchema,
  [PurchaseType.TOPUP]: topupRequestSchema,
  [PurchaseType.PACK]:  packRequestSchema,
};
```

`Record<PurchaseType, …>` bunu tek başına sağlar: enum'a dördüncü değer
eklendiği an eksik anahtar derleme hatasıdır.

**Hata durumunda davranış: DERLENMEZ.**
**Neden:** H5'te ürün üç yerde vardı, bir yerde yoktu. `Record` tam olarak
"her yerde ol" kuralının derleyiciye söylenmiş hâlidir.

---

#### A3 — `ItemCode` seed kataloğundan türeyen bir tip olur

**Yakaladığı: H4 — ve bunu derleme zamanında yakalar.**

**Nerede:** `src/features/subscription/grant/tier-grant.config.ts:55-84,192-208`

Bu, kalkanın en yüksek getirili tek maddesi ve neden şu: `ULTIMATE_MASTER`
gerçekten TANIMLIYDI (`src/seed/master-items.seed.ts:62`) — sorun tanım eksikliği
değil, **o dosyanın hiçbir seed hattına bağlı olmamasıydı** (`package.json:44,51`
yalnız `src/seed/start.ts`'i çalıştırır). Yani "hangi kodlar gerçekten üretilir"
sorusunun cevabı bugün kodun hiçbir yerinde yazılı değil.

**Konulacak:** seed hattının ÜRETTİĞİ kodlardan türeyen tek bir tip.

```ts
// src/seed/catalog.ts — seed hattının TEK gerçeği
export const SEEDED_ITEM_CODES = [
  ...ITEM_SEED_JSON_CODES,     // item.seed.json'dan türetilir
  ...MASTER_SEED_CODES,        // seedMasterItems()'ın AYNI dizisi
] as const;
export type ItemCode = (typeof SEEDED_ITEM_CODES)[number];
```

Sonra `GrantItemLine.itemCode: ItemCode`. Bugünkü kod bu tiple **derlenmez**:
`tier-grant.config.ts:83` ve `:194`'teki `'ULTIMATE_MASTER'` tip hatası verir,
çünkü seed hattı onu üretmiyor. Düzeltme iki yönlü olabilir — ya kodu seed
hattına ekle, ya grant'tan çıkar — ama **sessizce ikisinin arasında kalamaz.**

Aynı tip `ALL_MASTER_CODES`, `ALL_FUNCTION_EQUIPMENT_CODES`,
`ALL_BASE_EQUIPMENT_CODES` ve `badge.blueprint.ts:37` için de geçerlidir.

**Hata durumunda davranış: DERLENMEZ.**
**Neden:** grant içeriği bir sabittir, çalışma zamanında değişmez. Sabit bir
listenin doğruluğunu çalışma zamanına ertelemek, ödeme sonrası patlamayı seçmek
demektir — H4 tam olarak buydu.

**Sınırı açıkça yazıyorum:** A3 "kodun seed hattında var olduğunu" kanıtlar,
"üretim veritabanında var olduğunu" KANITLAMAZ. Üretimde seed hiç koşmamış ya da
eksik koşmuş olabilir. O boşluk C2'nin işidir. A3 + C2 birlikte H4'ü kapatır;
tek başına hiçbiri kapatmaz.

---

#### A4 — Swift tarafında kimlik tipi sarmalayıcısı

**Yakaladığı: H1'in event pack kolu.**

**Nerede:** `CryptoHighway/Service/BackendService/PurchaseService.swift:29-52`

Bugün `purchaseItemAsync(caravanItemId: String, …)` çağrılıyor ve
`LiveEventDetailView.swift:322` oraya `pack.appleProductId` geçiyor. İki değer de
`String` olduğu için derleyici tek kelime etmiyor. Doğru UUID aynı DTO'nun ilk
alanında duruyor (`EventsService.swift:58`).

**Konulacak:** iki ayrı `RawRepresentable` sarmalayıcı:

```swift
struct BackendItemID: RawRepresentable, Hashable { let rawValue: String }
struct AppleProductID: RawRepresentable, Hashable { let rawValue: String }
```

`purchaseItemAsync(caravanItemId: BackendItemID, …)` ve
`purchasePackAsync(packProductId: AppleProductID, …)`. DTO alanları da tiplenir.
`LiveEventDetailView.swift:322` derlenmez.

**Hata durumunda davranış: DERLENMEZ.**
**Neden:** H1'in tüm sınıfı "iki farklı anlamdaki dize birbirinin yerine geçti"
demektir. Anlamı tipe taşımak, o karışıklığı yapısal olarak imkânsız kılar.
Bugün üç yüzey elle `transaction.productID`'ye çevrildi ama dördüncüsü taramanın
dışında kaldı — **elle tarama bir kalkan değildir.**

---

### (b) TEST ZAMANI

Amaç: kod hatasını CI'da yakalamak **ve** bugün test edilemeyen yolları test
edilebilir kılmak. Bu katmanın en önemli maddesi B1 — çünkü onsuz bütünlük
kontrolü prod dışında hiç çalıştırılamaz.

---

#### B1 — Mock adapter'a uyuşmazlık modu

**Yakaladığı: H1.**

**Nerede:** `src/features/store-provider/mock.adapter.ts:61`

```ts
const finalProductId = productId || receiptToken || 'mock_topup_10';
```

Mock, sunucunun BEKLEDİĞİ `productId`'yi aynen geri veriyor. Bu yüzden
`purchase.service.ts:184`'teki `validationResult.productId !== providerProductId`
kontrolü test ortamında **matematiksel olarak asla tetiklenemez** — ve H1 tam
olarak o kontrolün tetiklenmesiydi.

**Konulacak:** deterministik receipt öneki deseninin (`tx:`, `:68`) aynısı:

```ts
// receipt "mismatch:<gerçekProductId>" ile gelirse, iddia edilenden FARKLI
// productId döner — bütünlük kontrolünün 400'ü ve kuyrukta kalma senaryosu
// ancak böyle sürülebilir. Diğer tüm receipt'lerde davranış AYNEN korunur.
const forced = receiptToken.startsWith('mismatch:')
  ? receiptToken.slice('mismatch:'.length)
  : null;
const finalProductId = forced ?? (productId || receiptToken || 'mock_topup_10');
```

**Hata durumunda davranış: TEST DURDURUR (kırmızı).**
**Neden:** bu kontrolü zayıflatmadan test edilebilir kılmanın tek yolu budur.
Değişmez kural bütünlük kontrollerinin gevşetilmemesini söylüyor — bu madde
kontrolü gevşetmez, **kontrolün ateşlenebildiğini kanıtlar.** Mevcut `tx:`
öneki deseniyle birebir aynı yaklaşım, dolayısıyla sıfır regresyon riski.

---

#### B2 — Dört gövde de HTTP ROTASINDAN geçirilir

**Yakaladığı: H5.**

**Nerede:** `tests/purchase/` (bugün 20 test: `purchase.test.ts` 9,
`subscription-purchase.test.ts` 6, `pack-purchase.test.ts` 5)

H5 tam olarak şuydu: PACK komut şemasında vardı, serviste vardı, istemcide vardı
— yalnız **istek şemasındaki union'da yoktu.** Servis fasadını test eden bir test
bunu asla göremez; yalnız rotaya HTTP isteği atan bir test görür.

**Konulacak:** dört gövdenin de gerçek route üzerinden (supertest) sürüldüğü bir
paket. Her gövde istemcideki gerçek gövdeyle aynı olmalı:

| Yol | Gövde | İstemci kaynağı |
|---|---|---|
| ITEM | `{type, provider, receipt, caravanItemId}` | `CaravanService.swift:21-26` |
| TOPUP | `{type, provider, receipt, topupId}` | `CaravanTopupsService.swift:18-23` |
| PACK | `{type, provider, receipt, packProductId}` | `PurchaseService.swift:29-52` |
| SUB | `{provider, receipt, storeProductId}` | `PurchaseService.swift` |

Ek olarak A2 ile bağlanır: `Object.keys(REQUEST_SHAPES)` üzerinde dönen bir test,
her `PurchaseType` için en az bir rota testi olduğunu doğrular.

**Hata durumunda davranış: TEST DURDURUR.**
**Neden:** H5 "fasadı test ettik, kapıyı test etmedik" hatasıydı — kodun kendi
yorumu bunu zaten yazmış (`purchase.service.ts:257-258`: *"faz1 testi yalnız
fasadı test ediyordu"*). Aynı ders ikinci kez öğrenilmez.

---

#### B3 — Katalog eşleşme testi

**Yakaladığı: H6.**

**Nerede:** yeni test + `CryptoHighway.storekit` / `CryptoHighwaySynced.storekit`
/ `PurchaseScreen.swift:53` (`allPurchaseProductIDs`) / `storeproduct.seed.json`

H6 iOS'un `pack.starter`, backend'in `pack.starter099` demesiydi. İki taraf da
kendi içinde tutarlıydı — kimse yan yana koymadı.

**Konulacak:** iki yönlü küme karşılaştırması yapan bir test.

- **Yön 1 (satılabilir mi?):** iOS'un satmaya çalıştığı her ürün kimliği
  `storeproduct.seed.json` VEYA `PackDefinition` seed'inde bulunmalı.
  Bugün ihlal: **yok** (`.storekit` 8 ürün = `storeproduct.seed.json` 8 ürün).
- **Yön 2 (sürülebilir mi?):** backend'in aktif olarak sattığı her ürün kimliği
  iki `.storekit` dosyasında da bulunmalı.
  Bugün ihlal: **üç tane** — `com.cryptohighway.pack.founder`
  (`scripts/seed-founder-pack.ts:15`), `com.cryptohighway.pack.season1_premium_pass`
  (`scripts/bind-season-premium.sh:16`), `com.cryptohighway.pack.starter099`
  (`scripts/seed-offer-templates.ts:50`).

Bu üç ürün yerel katalogda olmadığı için **simülatörde uçtan uca hiç
sürülemiyor** — "yalnız gerçek kullanıcı para ödeyince görüldü" örüntüsünün
doğrudan sebebi bu.

**Hata durumunda davranış: Yön 1 DURDURUR, Yön 2 UYARIR (ilk sürümde).**
**Neden:** Yön 1 ihlali = kullanıcı ödemesi kırılır, tartışmasız durdurulur.
Yön 2 ihlali bugün üç yerde mevcut; testi kırmızıya doğurmak testi devre dışı
bıraktırır. Bilinen üç ihlal açık bir izin listesine yazılır (`KNOWN_UNTESTABLE`),
liste **yalnız küçülebilir** — dördüncü bir ürün eklenirse test durdurur. İzin
listesi boşaldığında Yön 2 de durdurmaya çevrilir.

---

#### B4 — Grant içeriği çözülebilirlik testi

**Yakaladığı: H4.**

**Nerede:** yeni test, tohumlanmış test veritabanına karşı

`TIER_GRANTS` + aktif `PackDefinition.itemsJson` + aktif `SeasonRewardTier.itemsJson`
içindeki her `itemCode`, `npm run seed` sonrası `Item` tablosunda bulunmalı.

Doğru desenin iki örneği zaten var ve şablon olarak kullanılacak:
`scripts/seed-daily-rewards.ts:17-19` (takvimdeki her kodu arar, yoksa DURUR) ve
`scripts/seed-starter-pack-499.ts:66-79` (paket içeriği için aynısı).

**Hata durumunda davranış: TEST DURDURUR.**
**Neden:** A3 kodu yakalar, B4 seed hattının gerçekten ürettiğini yakalar. A3
"listede yazıyor" der; B4 "seed koştuğunda tabloda oluyor" der. H4 ikincisinin
eksikliğiydi.

---

#### B5 — ITEM fallback yolu testi

**Yakaladığı: ITEM yolundaki hâlâ açık H3 ikizi.**

**Nerede:** `tests/purchase/purchase.test.ts` (bugün `:67`, `:126` yalnız UUID
yolunu sürüyor)

**Konulacak:** `caravanItemId` olarak **Apple ürün dizesi** gönderen bir test.
Bu istek bugün Apple doğrulamasını GEÇER, sonra `prisma.purchase.create` P2003 ile
patlar. Test bugün kırmızı doğar — A1 landing ettiğinde yeşile döner.

Aynı testin ikinci iddiası: yazılan `Purchase.caravanItemId` gerçek `CaravanItem.id`
olmalı (Apple dizesi değil).

**Hata durumunda davranış: TEST DURDURUR.**
**Neden:** bu yolun iki gerçek çağıranı var — `LiveEventDetailView.swift:322` ve
`IAPManager.swift:247-254`'teki bilinmeyen-route dalı. Yani teorik bir yol değil.

---

#### B6 — Aralıklı hata adapter'ı

**Yakaladığı: H2.**

**Nerede:** `mock.adapter.ts` + yeni test

**Konulacak:** `receiptToken` öneki ile "ilk N denemede geçici hata, sonra
başarı" davranışı (`flaky:3:` gibi). Test, D3'ün yeniden deneme politikasının
gerçekten dördüncü denemede başarıya ulaştığını kanıtlar; deterministik hatanın
(`mismatch:`) ise **yeniden denenmediğini** kanıtlar.

**Hata durumunda davranış: TEST DURDURUR.**
**Neden:** "dört deneme 10/10" ölçümü bir kez elle yapıldı. Yeniden deneme
politikası kodda olmayan bir şeydi; kodlandığı an, regresyona karşı kilitlenmeli.
Bir yeniden deneme politikasının **yanlış tarafa** kayması (deterministik hatayı
denemesi) H3/H4'teki sonsuz döngüyü hızlandırır — bu yüzden negatif iddia
pozitif iddia kadar önemli.

---

### (c) AÇILIŞ (BOOT) INVARIANTI

Amaç: **veri hatasını, üretim verisine bakarak, ilk kullanıcıdan önce yakalamak.**
Test katmanının yapısal olarak göremediği tek şey bu — ve bugünkü altının üçü
buradaydı.

**Nerede:** `src/server.ts:21` `bootstrap()`, `initRedis()` sonrası,
`server.listen()` (`:71`) öncesi.

**Çekirdek:** `scripts/audit-storefront-integrity.ts` zaten doğru soruyu soruyor
ve doğru ayrımı yapıyor. Sıfırdan yazılmayacak: mantığı
`src/features/purchase/storefront-guard.ts` altına, **saf ve yazma yapmayan** bir
fonksiyon olarak taşınacak. Script o fonksiyonu çağıran ince bir kabuk olarak
kalacak (`--apply` yalnız script'te durur, boot'ta ASLA).

---

#### C1 — Vitrin eşleşme invariantı

**Yakaladığı: H6 ve H4 — bu kez üretim verisinde.**

Mevcut denetim üç yüzeyi kapsıyor ve **kapsamı doğru**:
`caravanItem` (abonelik ürününe bağlı tek-seferlik satış = YANLIŞ SATIŞ),
`packDefinition` (ürünü yok / içerik item'ı yok), `subscriptionPlan`.

**Eklenecek üç yüzey** (bugün taramanın DIŞINDA):

1. **`OfferTemplate.payloadJson.appleProductId`** — `starter_099` kartı
   satılamayan bir ürüne işaret ediyor (`seed-offer-templates.ts:50`;
   `.storekit`'te ve `storeproduct.seed.json`'da yok). Kart fiyat yerine "VIEW"
   gösterip kullanıcıyı o ürünü satmayan Packs sekmesine atıyor
   (`CaravanSection.swift:271-311`). Denetim bugün yalnız
   `PackDefinition ↔ StoreProduct` hizasına bakıyor — **kalkan katalogun bir
   yarısını koruyor, teklif rayını korumuyor.**
2. **`SeasonDefinition.premiumPackKey`** — bağlı `PackDefinition`'ın
   `StoreProduct` karşılığı **ve** onu satan bir iOS yüzeyi olmalı. Bugün ürün
   tanımlı ama satan ekran yok: `allPurchaseProductIDs` (`PurchaseScreen.swift:53`)
   içinde yok, `PacksContent` yalnız founder + starter render ediyor
   (`:1638-1641`), "Unlock Premium Pass" düğmesi
   (`HighwayPassView.swift:160`) kullanıcıyı o ürünü satmayan sekmeye gönderiyor.
   **H6'nın ters yönü.**
3. **`TopUp`** — bugün hiç kapsanmıyor.

**Hata durumunda davranış: DURDURMAZ, YAZMAZ — UYARIR + İHLAL KÜMESİNİ BELLEĞE
KOYAR + `/health`'i `degraded` işaretler.**

**Neden bu davranış — üç ayrı gerekçe:**

- **Neden sunucuyu durdurmaz:** yanlış yapılandırılmış tek bir paket yüzünden
  API'yi kaldırmak tüm oyunu düşürür. Bir ölü butonun maliyeti bir kullanıcının
  hayal kırıklığı; kapalı bir API'nin maliyeti herkesin oyunu. Zarar orantısız.
- **Neden veritabanına yazmaz:** boot'ta otomatik `active:false` yazmak, canlı
  veri yazımıdır — ve değişmez kurallar bunu **kullanıcının kararı** olarak
  tanımlıyor. Script'in `--apply`'ı elde kalır; boot yalnız okur.
- **Neden sadece uyarı yetmez:** log tek başına hiç kimse bakmadığı için kalkan
  değildir. Bu yüzden invariantın çıktısı bir **bellekteki ihlal kümesidir** ve
  o küme D1 tarafından ödeme öncesi kapı olarak kullanılır. Boot tespit eder,
  çalışma zamanı engeller. Bu ikili, "durdurmadan koruma" sağlar.

Ek olarak: aynı fonksiyon CI'da tohumlanmış veritabanına karşı da koşar (B3/B4
ile aynı koşuda), dolayısıyla ihlal geliştirici makinesinde de görülür.

---

#### C2 — Grant teslim edilebilirlik invariantı

**Yakaladığı: H4 — üretim veritabanında.**

A3 kodun tutarlı olduğunu kanıtlar; C2 **bu veritabanının** grant'ı gerçekten
teslim edebileceğini kanıtlar.

Kontrol: `TIER_GRANTS` (`tier-grant.config.ts:57-83,192-208`), aktif
`PackDefinition.itemsJson`, aktif `SeasonRewardTier.itemsJson` içindeki her
`itemCode` için `Item` satırı var mı? Yoksa: o tier / o paket "teslim edilemez"
işaretlenir.

Bugünkü sonucu şimdiden biliyoruz: `ULTIMATE_MASTER` grant'ta var
(`:83`, `:194`), kanonik seed hattında yok. Bu invariant açık olsaydı H4 **ilk
açılışta** görülürdü — ilk ödemede değil.

**Hata durumunda davranış: DURDURMAZ — UYARIR + ilgili tier'ı/paketi ihlal
kümesine koyar (D1 onu satıştan çeker).**

**Neden:** aynı orantı gerekçesi. Ama burada ikinci bir sebep var: eksik bir
`itemCode` yüzünden `addUserItemByCode` 404 fırlatınca
(`user.item.service.ts:590-592`) TÜM grant `$transaction`'ı geri sarılıyor
(`purchase.service.ts:318-380`) — Apple para almıştır, kullanıcı hiçbir şey
almaz, Purchase satırı bile yazılmaz. Yani teslim edilemez bir tier'ı satışta
bırakmanın maliyeti "eksik teslimat" değil, **"tam ödeme, sıfır teslimat"**.
Satıştan çekmek her koşulda daha az zarardır.

---

### (d) ÇALIŞMA ZAMANI GÖZLEMİ

Amaç: boot'un tespit ettiğini **paraya dokunmadan önce** uygulamak; ve
kaçanları **ilk vakada** görünür kılmak.

---

#### D1 — Ödeme ÖNCESİ teslim edilebilirlik kapısı

**Yakaladığı: H4 ve H6 — ikisini de "ödeme sonrası patlama"dan "hiç teklif
edilmedi"ye çevirir.**

**Nerede:** katalog/vitrin uçları (paket listesi, teklif rayı, event pack listesi,
caravan listesi) + `purchase.service.ts` girişindeki çözüm adımı.

İki noktada uygulanır:

1. **Listeleme:** C1/C2'nin ihlal kümesindeki hiçbir yüzey istemciye
   döndürülmez. Düğme hiç görünmez.
2. **Satın alma girişi:** yine de bir istek gelirse (önbellekli ekran, eski
   istemci), `storeProviderService.validatePurchase` **çağrılmadan önce** 409/410
   ile reddedilir.

İkinci nokta neden kritik: bugünkü sırada doğrulama önce, teslim edilebilirlik
kontrolü hiç yapılmıyor. Sıra tersine çevrildiğinde H4 senaryosu "Apple parayı
aldı, sonra 404" değil, "Apple hiç çağrılmadı, kullanıcı ürünü hiç görmedi"
olur.

**Ek fayda — Guideline 2.1 riski:** `PurchaseScreen.swift:403` ve `:1688`
"Product not available. Please try again later." diyor; ürün App Store
Connect'te yoksa "birazdan" asla gelmez. Denetçi bu ekrana dokunursa gördüğü şey
tam olarak bir 2.1 reddi metnidir. Kodun kendi yorumu bunu zaten yazmış
(`FounderOfferViewModel.swift:150-159`). D1 düğmeyi hiç göstermeyerek bu ekranı
ulaşılamaz kılar.

**Hata durumunda davranış: SATIŞI SUSTURUR (ürünü gizler), oyunu durdurmaz.**
**Neden:** `audit-storefront-integrity.ts`'in kendi doktrini bu ve doğru:
*"ikisinde de varsayılan davranış gizlemektir. Görünürlük tek komutla geri gelir;
yanlış tahsil edilmiş para geri gelmez."* Kaybedilen bir satış, geri alınması
gereken bir ödemeden ucuzdur.

---

#### D2 — İstemci kimlik doğrulaması + evrensel `rememberRoute`

**Yakaladığı: H1.**

**Nerede:** `LiveEventDetailView.swift:311-348` · `CaravanViewModel.swift:117-145` ·
`CaravanTopupsViewModel.swift:129-155`

Üç ayrı düzeltme, tek kural: **satın alınan şeyin kimliği makbuzdan doğrulanır.**

1. **Event Pack (en acil):** `pack.appleProductId` yerine `pack.caravanItemId`
   gönderilir (doğru değer aynı DTO'nun ilk alanında,
   `EventsService.swift:58`). Bu tek değişiklik hem H1 hem H3 kolunu kapatır.
2. **Caravan / Topup:** bu iki yol backend UUID gönderiyor ve FK türü DOĞRU. Ama
   sunucu `providerProductId`'yi o UUID'den, yani **ekrandaki seçimden** türetip
   Apple'ın imzalı `productId`'siyle karşılaştırıyor
   (`purchase.service.ts:107,133` → `:184`). `product.purchase()` kuyruktaki
   başka bir bitirilmemiş işlemi döndürürse iki taraf ayrışır → 400 → işlem
   kuyrukta kalır → sonraki deneme de zehirlenir. Burada `transaction.productID`'ye
   geçmek YETMEZ (sunucu UUID bekliyor); istemci POST'tan önce
   **`transaction.productID == item.appleProductId`** iddiasını doğrulamalı,
   tutmuyorsa o işlemi kendi ürünü sanmamalı.
3. **`rememberRoute` her satın alma başlangıcında çağrılır.** Bugün yalnız iki
   yerde var (`CaravanViewModel.swift:133`, `CaravanTopupsViewModel.swift:145`).
   Event pack çağırmıyor → kurtarma yolu `IAPManager.swift:247-254`'teki
   bilinmeyen-route dalına düşer ve **aynı hatalı isteği** tekrar gönderir:
   kalıcı zehirli kuyruk.

**Hata durumunda davranış: DURDUR (POST atma) + kullanıcıya dürüst mesaj +
işlemi `finish` ETME.**
**Neden `finish` etme:** işlem gerçekten ödenmişse ve bizim tarafta bir hata
varsa, kuyrukta kalması kullanıcının tek kurtarma yoludur — `IAPManager.swift:182-184`
bunu bugün doğru yapıyor, korunacak.
**Neden dürüst mesaj:** bugün event pack'in `catch` bloğu SADECE hata sesi
çalıyor (`LiveEventDetailView.swift:346-348`): mesaj yok, `finish` yok. Kullanıcı
ödemeyi yapar, bir uyarı sesi duyar, ekranda hiçbir şey değişmez.

---

#### D3 — Sınıflandırılmış yeniden deneme

**Yakaladığı: H2.**

**Nerede:** `src/features/store-provider/apple.adapter.ts` (doğrulama çağrısı)

İki sınıf ayrılır:

- **GEÇİCİ** (Apple 5000001 ve ağ hataları): kısa üstel bekleme ile en az dört
  deneme. Kullanıcı ölçümü: tek deneme 6/10, dört deneme 10/10 *(kullanıcı
  ölçümü; kodda karşılığı yok — doğrulanamadı)*.
- **DETERMİNİSTİK** (imza geçersiz, ürün uyuşmazlığı, bilinmeyen ürün):
  **denenmez**, anında hata.

**Hata durumunda davranış: geçici → sessizce yeniden dene; deterministik →
anında durdur ve D4'e kaydet.**
**Neden ayrım şart:** deterministik hatayı yeniden denemek H3/H4'teki sonsuz
döngünün ta kendisidir. Yeniden deneme, ayrım olmadan bir kalkan değil bir
hızlandırıcıdır.

---

#### D4 — `PurchaseIncident` kaydı

**Yakaladığı: H2'yi doğrudan (aralıklı bir hata ancak sayılarak görülür);
H1/H3/H4/H5/H6'yı "hiç görünmez"den "ilk vakada görünür"e çevirir.**

Bu maddenin dürüst çerçevesi: **önlemez, gösterir.** Ama listede olmasının sebebi
şu — bugünkü altının ortak dersi "her biri ancak gerçek bir kullanıcı para
ödediğinde görüldü" idi. Bugün bir kullanıcı ödeyip ürün alamadığında tek iz,
o cihazın `os_log`'undaki bir satırdır (`IAPManager.swift:183`). Sunucuya rapor
yok, kullanıcıya bildirim yok, telafi kuyruğu yok.

**Konulacak:** doğrulama BAŞARILI ama grant BAŞARISIZ olduğunda, grant
`$transaction`'ının DIŞINDA yazılan bir kayıt: `userId`, `provider`,
`transactionId`, `originalTransactionId`, doğrulanmış `productId`, hata kodu,
zaman. Grant mantığı ve atomikliği değişmez — kayıt ayrı bir yazımdır.

Buna bağlı iki şey:

- **`purchase_fail` sebep taşır.** Bugün dört çağrı noktasının dördü de çıplak
  (`PurchaseScreen.swift:406,478,1691,1734`) — oysa `track(_:props:)` props
  kabul ediyor (`AnalyticsManager.swift:123`, olay başına 8 props). Ve ödeme
  ÖNCESİ hata (`:406`, `:1691` — para alınmadı, kayıp satış) ile ödeme SONRASI
  hata (`:478`, `:1734` — para alındı, borçluyuz) aynı isimle gidiyor: panoda
  ayırt edilemiyor. İkisi ayrı olay adı alır.
- **Kapsam kapatılır.** `purchase_fail` bugün YALNIZ `PurchaseScreen`'den
  atılıyor. Hiç olay göndermeyen yollar: `CaravanViewModel.swift:177,189`,
  `CaravanTopupsViewModel.swift:193,204`, `FounderOfferViewModel.swift:246`,
  `LiveEventDetailView.swift:346`.

**Doğru ev `AnalyticsManager`'dır** — `FunnelTelemetry` değil (bilinçli olarak
token'sız ve `userId` taşımıyor, `FunnelTelemetry.swift:47-49`; "hangi kullanıcı
parasını kaybetti" sorusunu zaten cevaplayamaz) ve `AuthTelemetry` de değil
(`report()` meta sözlüğüne `"event": "auth_fail"` sabitini yazıyor,
`AuthTelemetry.swift:165`). Bugün sunucuya ulaşan tek satın alma sinyali
`FounderOfferViewModel.swift:165-169`'un `iap.product_missing`'idir ve
`.createUser` adımı altında, yani **"kullanıcı kaydı hatası" olarak yanlış
dosyalanmış** durumda; auth huni oranlarını da kirletiyor.

**Hata durumunda davranış: KAYDET ve DEVAM ET — kullanıcı akışını asla bloke etme.**
**Neden:** ölçüm hiçbir zaman satın almanın önüne geçmemeli. Kayıt yazımı
başarısız olursa yutulur ve loglanır.

**Üçüncü taraf SDK YOK.** Bu tamamen mevcut `AnalyticsManager` + kendi
backend'imizle yapılır. Gizlilik politikamızdaki *"no third-party analytics,
advertising, or tracking SDKs"* taahhüdü aynen korunur.

---

## 4. ÖNCELİK

Sıralama ölçütü tek: **bugün açık olan bir para deliği mi kapatıyor, yoksa
gelecekteki bir tekrarı mı önlüyor?** Açık delik her zaman önce gelir.

### P0 — Bugün AÇIK, bir sonraki satın almada para kaybettirebilir

| Sıra | İş | Gerekçe |
|---|---|---|
| 1 | **A1** (açık `create` yükü) + **B5** (fallback testi) | ITEM yolu istemcinin gönderdiği dizeyi FK kolonuna ham yazıyor — **H3'ün birebir ikizi, hâlâ açık.** İki gerçek çağıranı var. Tek fonksiyonluk değişiklik, test'le kilitlenir. |
| 2 | **D2/1** (Event Pack kimlik düzeltmesi + hata mesajı + `rememberRoute`) | Tek satırlık kimlik hatası **H1 ve H3'ü birlikte** üretiyor ve kurtarma yolu olmadığı için **kalıcı zehirli kuyruk** bırakıyor. Bugünkü en kötü tek yüzey. |

Bu ikisi birlikte, bugünkü altı hatanın **iki sınıfının hâlâ açık olan
örneklerini** kapatır. Başka hiçbir şey bunların önüne geçmez.

### P1 — Yapısal kalkanın çekirdeği

| Sıra | İş | Gerekçe |
|---|---|---|
| 3 | **C1 + C2** (boot invariantları) + **D1** (ödeme öncesi kapı) | Tek başına en yüksek getiri: **H4 ve H6'nın tüm sınıfını** kapatır ve bunu üretim verisine bakarak yapar — hiçbir test bunu yapamaz. Çekirdek zaten yazılı (`audit-storefront-integrity.ts`); iş, onu saf bir fonksiyona taşıyıp boot'a bağlamak ve üç yüzey eklemek. |
| 4 | **A3** (`ItemCode` tipi) + **B4** (grant çözülebilirlik testi) | A3 tek başına bugünkü `tier-grant.config.ts`'i **derlenemez** hâle getirir — H4'ün kod tarafı. C2 ile birlikte H4 tamamen kapanır. |

C1/C2/D1'in A3/B4'ten önce gelmesinin sebebi: boot invariantı **üretimde bugün
var olan** bir riski hemen görünür kılar; A3 ise gelecekteki bir yanlış yazımı
önler. Şu an bilinmeyeni azaltmak, gelecekteki bir hatayı önlemekten aciltir.

### P2 — Testi mümkün kılmak

| Sıra | İş | Gerekçe |
|---|---|---|
| 5 | **B1** (mock uyuşmazlık modu) | Bütünlük kontrolü bugün prod dışında **hiç ateşlenemiyor**. Bu madde land etmeden H1 sınıfı için yazılan hiçbir test gerçek değildir. |
| 6 | **B2** (rota testleri) + **A2** (tek kaynak union) | H5'in tekrarını imkânsız kılar. Bugün union kapalı olduğu için acil değil, ama dördüncü tip eklenirken şart. |
| 7 | **B3** (katalog eşleşme) | H6'nın tekrarını yakalar; ayrıca founder/sezon/starter099'un simülatörde sürülemez olduğunu görünür kılar. |

### P3 — Görünürlük

| Sıra | İş | Gerekçe |
|---|---|---|
| 8 | **D3** (sınıflandırılmış yeniden deneme) + **B6** | H2'yi kapatır. P0/P1 sonrası, çünkü H2 tek başına para kaybettirmiyor — geciktiriyor. |
| 9 | **D4** (`PurchaseIncident` + `purchase_fail` props + kapsam) | Bundan sonraki yedinci hatanın **ilk vakada** görülmesini sağlar. |

### P4 — Aynı turda yapılması doğru olan, ama kalkan olmayan işler

Bunlar "önceden yakalar" ölçütünü geçmediği için kalkan listesinde değil.
Ayrı bir bölümde (§6) duruyorlar.

---

## 5. YAPILMAYACAKLAR

| Yapılmayacak | Neden |
|---|---|
| **Üçüncü taraf SDK eklemek** (analitik, hata izleme, reklam, oturum kaydı) | Gizlilik politikamızda *"no third-party analytics, advertising, or tracking SDKs"* YAZILI. D4'ün ihtiyacı olan her şey mevcut `AnalyticsManager` + kendi backend'imizle karşılanır. Bir kalkan uğruna yazılı bir taahhüdü bozmak, kalkanın kendisinden büyük bir risktir. |
| **Bütünlük kontrolünü gevşetmek** (`purchase.service.ts:184`) | Bu kontrol ucuz bir gerçek makbuzla pahalı bir tier istemeyi engelliyor. H1 onun yanlış tetiklenmesiydi, yanlış olması değil. **Kalkan kontrolü zayıflatarak değil, hatayı ondan önce yakalayarak kurulur** — D1 ve D2 tam olarak budur. B1 kontrolü test edilebilir kılar, gevşetmez. |
| **`validationResult.productId` boşken kontrolü atlamayı genişletmek** | Bugünkü atlama dar ve gerekçeli ("adapter sağlayamadıysa"). Genişletilirse kontrol fiilen kaybolur. |
| **LFA mekaniklerine dokunmak** | Kombo, drop, tier, leaderboard, quantum, pasif mekanikleri DONUK. Bu belgedeki hiçbir madde LFA'ya temas etmiyor; grant içerikleri LFA item'ları verse de **verilme mekanizmasına** dokunuluyor, oyun mekaniğine değil. |
| **Boot invariantının sunucuyu düşürmesi** | Yanlış yapılandırılmış tek bir paket yüzünden API'yi kaldırmak tüm oyunu düşürür. Zarar orantısız. Doğru davranış: satışı sustur, oyunu yaşat. |
| **Boot'ta veritabanına yazmak** (otomatik `active:false`) | Canlı veri yazımı **kullanıcının kararıdır.** Script'in `--apply`'ı elde kalır; boot yalnız okur. |
| **Script'lerin varsayılanını `--apply` yapmak** | Kuru çalıştırma varsayılanı korunur. Mevcut `audit-storefront-integrity.ts` bunu doğru yapıyor (`APPLY = process.argv.includes('--apply')`). |
| **B3 Yön 2'yi ilk sürümde kırmızı doğurmak** | Bugün üç bilinen ihlal var. Kırmızı doğan bir test devre dışı bırakılır ve bir daha açılmaz. İzin listesi + "yalnız küçülür" kuralı, testin yaşamasını sağlar. |
| **iOS'ta yeni jest/analitik altyapısı kurmak** | `AnalyticsManager` zaten props destekliyor ve kapı zaten var. Yeni altyapı değil, mevcut olanı doğru çağırmak gerekiyor. |

---

## 6. KALKAN DEĞİL — AMA AYNI TURDA YAPILMASI DOĞRU

Bu maddeler "bugünkü altıdan hangisini önceden yakalardı?" ölçütünü **geçmiyor**.
Kalkan listesine alınmadılar. Ama hepsi bugünkü altının **kullanıcı üzerindeki
etkisini** doğrudan belirledi, o yüzden kayda geçiriliyorlar.

1. **`AppError.localizedMessage` ters sıralı** (`AppError.swift:82-87`).
   Sunucunun ham `message`'ı yerelleştirilmiş anahtarın önünde dönüyor;
   `ErrorMapper.swift:58-178`'deki 40+ girişlik EN/TR tablosu satın alma yolunda
   ölü. Bugün Türkçe cihazdaki bir kullanıcı "Pack not found or inactive"
   (`purchase.service.ts:121`), "Caravan item not found" (`:98`), "Purchase
   validation failed" (`:168,190`) görürdü. **Çeviriler doğru ve tam**
   (`en.lproj:318-327` / `tr.lproj:317-326`) — sorun çevirinin hiç okunmaması.
2. **EN+TR lock-step satın alma hata yüzeylerinde kırık.** Sabit metinler iki
   farklı dilde gömülü: yalnız Türkçe → `CaravanTopupsViewModel.swift:136`;
   yalnız İngilizce → `CaravanViewModel.swift:124,190`,
   `PurchaseScreen.swift:403,729,1688,1774`. Yani İngilizce cihazdaki kullanıcı
   Gold alırken Türkçe, Türkçe cihazdaki kullanıcı item alırken İngilizce hata
   görüyor. **Doğru şablon zaten var:** `FounderOfferViewModel.swift:163-172`
   `NSLocalizedString("offer.fault.productUnavailable")` kullanıyor, karşılıkları
   `en.lproj:293` / `tr.lproj:293`'te lock-step mevcut.
3. **Ödeme sonrası para güvencesi cümlesi yok.** "Ücret alınmadı" diyen tek metin
   (`en.lproj:293` / `tr.lproj:293`) **ödeme öncesi** yolda gösteriliyor — doğru
   yerde ama tek. H3 ve H4 tam olarak ödeme SONRASI patladı ve orada söylenecek
   söz "ücret alınmadı" değil, **"ödemen alındı, teslimat sırada, kaybolmaz"**
   olmalı — çünkü sistem gerçekten öyle çalışıyor (`IAPManager.swift:126-130`
   her açılışta yeniden teslim ediyor).
4. **`.pending` ile `.userCancelled` ayrılmıyor.** İkisi de `nil` dönüyor
   (`IAPManager.swift:83-89`), çağıranlar ikisini de "iptal" sayıp sessizce
   çıkıyor (`PurchaseScreen.swift:411-414`, `:1684-1687`). Ask-to-Buy bekleyen
   bir çocuk hesabına "onay bekleniyor" denmiyor, hiçbir şey denmiyor.
5. **PACK iadesi yok** (`refund.service.ts:87,200` — yalnız TOPUP ve ITEM) ve
   **Apple iadesi refund servisine hiç ulaşmıyor**: Apple'ın REFUND/REVOKE
   bildirimi yalnız aboneliği CANCELED yapıyor
   (`subscription.service.ts:137-142`); tek otomatik yol Google RTDN webhook'u
   (`refund.route.ts:115`). Yani Apple üzerinden her iade tek yönlü: para geri
   gider, mal kalır.
6. **`CONSUMPTION_REQUEST` cevapsız** (`subscription.service.ts:163-167`).
   Apple'ın "teslim edemedin mi, söyle" kanalı; loglanıp geçiliyor.
7. **Restore sessiz ve tek ekranda.** `AppStore.sync()` hatası yutuluyor
   (`IAPManager.swift:136-139`); düğme hiçbir geri bildirim vermiyor
   (`PurchaseScreen.swift:695-702`); tüm iOS'ta tek çağrı yeri `:696`. Yapısal
   sınır: consumable'lar `currentEntitlements`'ta görünmez, dolayısıyla Restore
   H3/H4/H5/H6 sınıfını **asla** kurtaramaz.
8. **Ölü kod: `createOrUpdateSubscription`** (`subscription.service.ts:333-336`)
   `storeProductId: string` parametresini doğrudan `userSubscription.create`'e
   yazıyor — bugün P2003'e sebep olan alanın ta kendisi
   (`schema.prisma`'da `StoreProduct(id)`'ye FK). Bugün çağıranı yok. H3'ün
   uyuyan kopyası; A1 turunda birlikte temizlenmeli.
9. **Ölü kod: `grantStarterPack`** (`subscription-grant.service.ts:96-105`)
   hiçbir yerden çağrılmıyor ama `STARTER_PACK_GRANT` (`tier-grant.config.ts:218-225`)
   `gold: 100` diyor; bugün yaratılan `starter_499` PackDefinition `gold: 0`
   diyor. Aynı ürünün iki farklı "gerçeği" yan yana. **H6'nın sınıfı, uyuyan
   hâlde.**
10. **Erken kullanıcı hediyesi + satın alınan abonelik = iki ACTIVE satır.**
    Hediye Basic `originalTransactionId: NULL` yaratılıyor
    (`early-user-reward.service.ts:178-190`); sonraki gerçek satın alma
    `originalTransactionId` ile arayıp bulamıyor, ikinci satır yaratıyor.
    Ekranda doğru (en yeni kazanır) ama roller birikiyor. Para kaybı üretmiyor.

---

## 7. AÇIK RİSKLER

Bu belgedeki her `DOSYA:SATIR` kaynaktan okundu. Aşağıdakiler **okunamadı** ve
kesin dille yazılmadı.

| Konu | Durum |
|---|---|
| **`ULTIMATE_MASTER` üretimde bugün var mı?** | **DOĞRULANAMADI.** Kod seviyesinde kesin olan tek şey: kanonik seed hattı (`npm run seed` → `src/seed/start.ts`) onu üretmiyor. Taze bir veritabanı H4'ü aynen tekrar eder. Üretimde bugün elle yaratılmış olabilir — repo'dan görülemez. |
| **`REFINEMENT_BOOST_SCROLL` / `REFINEMENT_COPY_SCROLL` üretimde** | **Dolaylı kanıt var, kesin değil.** Her kayıt tier-1 first-grant çalıştırıyor (`early-user-reward.service.ts:216-224`); bu kodlar olmasaydı signup patlardı. Yani üretimde büyük olasılıkla varlar — ama seed hattında YOKLAR, dolayısıyla taze veritabanı yine kırılır. |
| **`starter_099` şablonu/paketi üretimde aktif mi?** | **DOĞRULANAMADI.** Şablonlar `active:false` doğuyor (`seed-offer-templates.ts:88`) ve ray `OFFERS_ENABLED` arkasında. `FounderOfferViewModel.swift:157-158` yorumu *"üretimde bugün gerçekten bu risk var"* diyor — bu bir kod yorumu, canlı doğrulama değil. |
| **Sezon premium için `StoreProduct` satırı üretimde var mı?** | **DOĞRULANAMADI.** `bind-season-premium.sh:15-18` yalnız `PackDefinition` yazıyor. Eğer `StoreProduct` satırı yoksa, `suppress-unbuyable-packs.ts --apply` çalıştırıldığında sezon premium'u da susturur. **C1 land etmeden `--apply` çalıştırılmamalı.** |
| **Event pack'lerin `appleProductId` öneki ne?** | **DOĞRULANAMADI.** `scripts/seed-events.ts` içinde `appleProductId` geçmiyor; event pack'lerin nasıl yaratıldığı repo'dan görülemedi. Bu önek, kurtarma yolunun `IAPManager.swift:239` (`pack.` öneki → `purchasePackAsync`) dalına mı yoksa `:247-254` bilinmeyen-route dalına mı düşeceğini belirler. **Her iki durumda da D2/1 düzeltmesi gerekli** — yalnız kurtarma yolunun tam davranışı belirsiz. |
| **Apple sandbox 5000001 ölçümü (6/10 → 10/10)** | **Kullanıcı ölçümü; kodda karşılığı yok.** D3'ün deneme sayısı bu ölçüme dayanıyor. Kod tarafında bugün hiç yeniden deneme yok — bu doğrulandı. |
| **FAZ-2 reklam flag'inin üretimdeki durumu** | **DOĞRULANAMADI.** SSV yolunda ödülün hedefi oturumdan değil `custom_data`'dan geliyor (`caravan.ad-reward.service.ts:52-62`) — bu AdMob SSV kontratının kendisi, tasarım gereği. Bilinen mint vektörleri kapalı (bilinmeyen placement generic'e düşmüyor `:176-180`, cap + idempotency + abone-suppress var). Ancak `ALLOW_INSECURE_ADMOB_SSV=1` iken imza doğrulaması tamamen atlanıyor (`caravan.ad-reward.controller.ts:26-33`) — **bu env değişkeninin üretimdeki değeri doğrulanamadı.** |
| **Bu belgede önerilen hiçbir kod yazılmadı** | Tasarım belgesidir. A1'in `ResolvedPurchase` şekli, A2'nin `REQUEST_SHAPES` yerleşimi ve C1'in saf fonksiyona taşınması uygulama sırasında değişebilir; **ölçüt sabittir: hangi hatayı önceden yakalıyor.** |
| **Prod'a deploy ve canlı veri yazımı** | Bu belgenin kapsamı dışında. Kod land edilir, script'ler kuru-çalıştırma varsayılanıyla yazılır; **flip kullanıcının kararıdır.** |

---

## 8. ÖZET — KALKANIN TEK CÜMLESİ

> Bugünkü altı hata, iki tarafın hiç karşılaştırılmamasından doğdu.
> Kalkan yeni bir kontrol değil, **karşılaştırmanın kendisini otomatikleştirmektir**:
> kodu derleyici karşılaştırır (A), yolları test karşılaştırır (B),
> **üretim verisini açılış karşılaştırır (C)**, ve karşılaştırma tutmazsa
> çalışma zamanı **parayı almadan önce durur (D)**.
