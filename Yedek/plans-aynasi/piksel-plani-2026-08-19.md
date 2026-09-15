`derinlik-ham.json`'un 228 kalemi hiçbir kaleme bağlanmadı. Bu bir kapsam kararı değil, **atlanmış bir eksen**.

| TALEP | Birebir | Neden düşmedi — ölçülmüş teşhis |
|---|---|---|
| **TALEP-08** (kapsam) | *"biyolojik olarak ne kadar tıkladıysam bunu algılaman gerekiyor / 4 parmakla tıklayabilmeliyim"* | **Talep ile yasak çarpışıyor.** `feedback_lfa_tapzone_gesture` (LFA Tap Zone Yasağı) yeni gesture/tap-frekans animasyonunu ASLA diyor — iki revert yaşandı. Talep kilitli; ne kalem doğar ne de sessizce gömülebilir. **Reader kararı gerektirir** (talep mi geri çekiliyor, yasak mı daraltılıyor). |
| **TALEP-09** (kapsam) | *"Rank 1 = 1280 days (subscription DIŞI gerçek streak hedefi). İç eşikler milestone-aligned: hafta / ay / çeyrek / yıl / 2 yıl."* | Streak merdiveninin **eşik tablosunu ölçen tek kalem yok.** doktrin sınıfı streak'in *kırılma bedelini* (PK-doktrin-12) ve *bildirim vaadini* (PK-doktrin-20) aldı; **1280 gün ve iç eşikler hiç sınanmadı.** Kod tarafı ÖLÇÜLMEDİ. |
| **TALEP-10** (kapsam) | *"3 coin istiyoruz"* | `project_live_price_scope` BTC/ETH/SOL'ü sabitledi (LANDED) — ama **hiçbir nöbet dördüncü coin'in eklenmesini engellemiyor.** PK-compliance-09 aynı yüzeye (`SearchAndFavoritesSheet`) SIMULATED gözüyle dokunuyor, kapsam gözüyle değil. Sessiz kapsam genişlemesi bugün mümkün. |
| **TALEP-20** (görsel) | *"telefonda açıp görsel hissi kontrol ettim ama hiç tatmin edemiyorsun… Ryu'dan MLBB'den örnek al dedim"* | 32 görsel kaleminin **hiçbiri** bu talebi gerekçe göstermiyor; gorsel sınıfı RDL/token/boş-durum eksenlerinde çalıştı. "Tatmin" ölçülebilir bir kapı değil — ama TALEP-18/24/74 ile birlikte **bir aile olarak** sıfır. |
| **TALEP-26** (görsel) | *"bazen birden çok/çift olması dahil, orijinal eskisi gibi olsun."* | Bağlamı kayıp: hangi öğenin "çift olması" olduğu talep metninden çıkmıyor. **Kaynak dosyaya (`talepler.json:kaynak`) dönüp bağlamın okunması gerekiyor** — o yapılmadan kalem doğurulamaz. |
| **TALEP-27** (görsel) | *"değişen bir şey göremiyorum"* | Bir **şikâyet**, bir talimat değil; karşılığı `TALEP-42` (görüntüleri sen ver) ile birlikte kare-kanıtı disiplinidir. Kalem doğurmaz ama **kapı tasarımını yönetir**: bu planda 14 kalem kare kanıtı istiyor. |
| **TALEP-34** (t2, kapsam) | *"(LFA(ItemTerminal(CryptoMarket))) authenticity is True Power. ATTAACK!"* | **Zincir formülü kilitli.** `GEREK-0398/0399` (içeriden varılmalı) ile `GEREK-0456/0861` (kapsama GÜÇ GRADYANI olmalı, KAPI değil) birbirini yapısal olarak kilitliyor; `GEREK-0469` (sekme eklenemez) üstüne biniyor. **Biri BAYAT damgalanmadan hiçbiri kalem doğuramaz.** Tekrarlanmış bir talep, çözümsüz kural çifti yüzünden sıfır. |
| **TALEP-07** (kapsam) | *"bu degil"* | Metin tek başına anlamsız; hangi çıktının reddedildiği `kaynak` alanından okunmadan sınıflandırılamaz. **ÖLÇÜLEMEDİ.** |
| **TALEP-68** (t2, dış-dünya) | *"CryptoHighway.app'i kim yaptıysa onu tespit et, o güzel yapmış, o geliştirsin tüm siteyi."* | **Kapsam dışı ama kayıtta**: web sitesi bu planın 131 yüzeyinin hiçbirinde yok. Tekrarlanmış ve paraya yakın bir talep, bu belgenin *sınırının dışında* kalıyor — bu bir eksiklik değil, **planın kapsam beyanıdır** ve yazıya geçmesi gerekir. |

**Toplam okunuş:** oyuna dokunan 12 sıfır talebin **3'ü kural çelişkisiyle kilitli** (08 · 34 · ve kısmen 10), **3'ü ölçülmüş bir veriyi kullanmayan atlanmış eksen** (29 · 44 · 74), **3'ü bağlamı okunmamış** (07 · 26 · 27), **2'si ölçülmemiş kapsam** (09 · 20), **1'i kapsam dışı** (68).

---

## 5. SAHİPSİZ YÜZEYLER

**Ölçüm yöntemi:** 131 yüzeyin `ad`ı (rota için `push` önekli/öneksiz iki biçim) ve dosya adı, 3.691 tekil kuralın `kural + gerekce + kapsam + ihlalNasilGorunur + mevcutKapi + kaynaklar` metinlerinde arandı. **Sıfır isabet = hiçbir yasa bu yüzeyi adıyla anmıyor.**

### 5.1 Hiçbir yasa taşımayan 23 yüzey

| Yüzey | Sınıf | Bu planda | Not |
|---|---|---|---|
| `PriceSheet` | sheet | PK-compliance-31 · PK-ekonomi-08 | Emir verme + son-kullanma penceresi; TimeWindow kanonu burada ölçülmüyordu |
| `PriceInfoSheet` | sheet | PK-compliance-06 | 4 sabit EN dize + **birebir DEX-swap sözlüğü** |
| `TpSlSheet` | sheet | PK-compliance-10 | Take Profit/Stop Loss — birebir borsa jargonu, SIMULATED yok |
| `SearchAndFavoritesSheet` | sheet | PK-compliance-09 | Çıplak `$` ile canlı fiyat listesi |
| `AcceptOrRejectSheet` | sheet | PK-compliance-34 | Teklif kabul anı bir **para hareketi**; bayat teklifi ölçen kural yok |
| `StoreItemMarketBuyModal` | modal | PK-ekonomi-21 · PK-compliance-34 · PK-surec-14 | Hem sahipsiz **hem ölü** (0 dış referans) |
| `PurchaseAscensionHost` | host | PK-gorsel-16 · PK-compliance-33 | **Oyunun en pahalı anı**; bayrağı yazıyor, okumuyor |
| `PurchaseAscensionOverlay` | overlay | PK-compliance-33 | ↑ ile aynı tören |
| `OrderContributionToastHost` | host | PK-gorsel-15 | Tek kutlama gate'ini okumuyor |
| `DoctrineInvestitureHost` | host | PK-gorsel-29 (envanterden) | Doktrin kuşanma töreni — adıyla hiçbir yasa yok |
| `IdentityClaimCeremonyHost` | host | PK-gorsel-29 · PK-doktrin-24 (dolaylı) | |
| `IdentityRevealHost` | host | PK-gorsel-29 · PK-doktrin-19 (yüzey olarak) | |
| `DojoGateView#cover` | cover | PK-gorsel-25 | `cover` sınıfının tamamı yasasız |
| `CryptoMarketEquipSection#dialog` | dialog | PK-gorsel-06 · PK-gorsel-30 | Kuşanma kararı = TALEP-69'un tam konusu |
| `LFAItemEquipSection#dialog` | dialog | PK-gorsel-06 · PK-gorsel-30 | ↑ |
| `BarbellToggleCard#alert` | alert | PK-gorsel-05 · PK-doktrin-26 (battaniye) | Alert başlığı ham EN |
| `MarketAttackOverlay` | overlay | ⚠ yalnız PK-surec-15 (ölü dosya kalemi) | Kısmen ulaşılamaz |
| **`CoinSelectSheet`** | sheet | ❌ **kalem yok** | Fiyat listeleme yolu `SearchAndFavoritesSheet` ile aynı sınıfta, ölçülmedi |
| **`SelectPairSheet`** | sheet | ❌ **kalem yok** (yalnız liste) | |
| **`IntervalsSheet`** | sheet | ❌ **kalem yok** — *karar* | compliance "sahipsiz ama zararsız", gorsel "TALEP-17 gereği bilerek kapsam dışı" |
| **`SignalLeaderboardSheet`** | sheet | ❌ **kalem yok** | Sosyal küme; `GEREK-0742` "boş dünya problemi" adıyla anmıyor |
| **`Image_TextSheet`** | sheet | ❌ **kalem yok** | Yalnız `GEREK-2769`'un "82 sheet" battaniyesi dolaylı örtüyor |
| **`InfoCloseSheet`** | sheet | ❌ **kalem yok** | ↑ |

**Bilanço:** 23 sahipsiz yüzeyin **17'si** bu planda en az bir kaleme bağlandı; **6'sı hâlâ ne yasaya ne kaleme bağlı** (`CoinSelectSheet` · `SelectPairSheet` · `IntervalsSheet` · `SignalLeaderboardSheet` · `Image_TextSheet` · `InfoCloseSheet`), 1'i (`MarketAttackOverlay`) yalnız bir ölü-dosya kalemi üzerinden anılıyor.

### 5.2 Tek iplikle bağlı 23 yüzey (1–3 isabet)

Bir tek kural silinirse sahipsize düşerler. En kritikleri:

- **`OAuthReauthSheet`** — 1 isabet (guvenlik). Hesap-ele-geçirmeye karşı oyundaki **tek reauth yüzeyi**; tek dokunan `GEREK-1370` ve o da `denetlenebilir:false` + yalnız hata metni hakkında. `deleteAuthUser` yolunda `requiresRecentLogin` (17014) dalı bu sheet'i açıyor — gerçek bir güvenlik kapısı, tek iplikle bağlı.
- **`LinkAccountSheet` (+ #alert)** — 1'er isabet (teknik). **Prod gerçeği bu yüzeyi kritik yapıyor: misafir→kalıcı dönüşüm 0/14.** B2 kanıt kapısı sunucuda sağlam (403 `EMAIL_PROOF_REQUIRED`) ama o 403'ün ekranda **çıkmaz mı köprü mü** olduğunu denetleyen yasa yok.
- **`PurchaseSuccessOverlay`** — 1 isabet (ekonomi). Ödeme sonrası tek onay yüzeyi.
- **`DeleteItemSheet`** — 1 isabet (gorsel). İlan iptali bir **rezervasyon iadesi** olayı; kilitli item/Gold'un geri döndüğünü söyleyen tek kural yok. İki canlı çağrı yeri var → ikiz kuralı da uygulanmalı.
- **`ApplySignalSheet`** — 1 isabet (compliance). Ham EN nesir taşıyor: *"Adjust allocations. Total must equal 100%."*
- **`AppVersionSheet` · `PassiveHarvestSheet` · `LeverageWarningSheet` · `FounderPeakCardHost` · `PushDeepLinkHost` · `ForgeAnimationOverlay` · `CryptoEquipmentView#dialog`** — 1'er isabet.
- **`SwitchAccountSheet` (+#dialog)** — 2'şer isabet; hesap silme ile hesap değiştirme **aynı ekranda buluşuyor**.
- **`FpsCounterOverlay`** — 2 isabet (yalnız teknik). **Ölçüm aletinin kendisi**: 9 gereğin kabul kriteri (hitch ≤5 ms/s) bu yüzeyden okunuyor.

### 5.3 Sınıf olarak sahipsiz iki yüzey kümesi

| Küme | Adet | Kanıt |
|---|---:|---|
| **`cover`** | 5 yüzey / 6 sunum | 324 görsel gereğin kural+kapsam metninde **"cover" 0 · "fullscreen" 0**. `GEREK-2496`'nın hareket bütçesi tablosu "sheet · overlay · card" diye **sayarak** tanımlanmış — cover o sayımda yok, yani en agresif sunum biçiminin bütçesi de belirsiz. → PK-gorsel-25 |
| **`dialog`** | 6 yüzey | "dialog" kelimesi 324 görsel gereğin **hiçbirinde** geçmiyor; yalnız `GEREK-2718`'in "ActionSheet" kelimesi dolaylı değiyor. Altısı da **kuşanma/söküm kararı** yüzeyi — TALEP-69'un tam konusu. → PK-gorsel-06 · PK-gorsel-30 |

### 5.4 Sınıf-içi sahipsizlik (yüzey ölçümünden ayrı)

Yüzey külliyatta anılıyor olabilir ama **onu sahiplenmesi gereken sınıf** anmıyor olabilir:

- **dil**: 131 yüzeyin **101'i** dil sınıfının hiçbir gereğinde geçmiyor → 47 rota (PK-dil-26) + 54 metin yüzeyi (PK-dil-25).
- **teknik**: 131'in **108'i** teknik gereklerde geçmiyor.
- **doktrin**: `pushLFACoreSettings` (PK-doktrin-32), hesap/güvenlik kümesinin 6 yüzeyi, `pushChooseLanguage` (EN+TR lock-step'in **en görünür yüzeyi**), üç ödül rotası (`pushAchievements`/`pushRewards`/`pushDailyChallenge` — kazanma anlatısının üç ekranı), beş veri ekranı (`pushUserStats`/`pushHistoryView`/`pushHistoryDetailView`/`pushPnlAnalysisView`/`pushWallet`).
- **compliance**: `pushMaintenance` — bakım anında SIMULATED çerçevesinin ya da abonelik durumunun ne olacağını söyleyen tek kural yok.
- **guvenlik**: `DisclaimerModal` (kabul kaydı nerede tutuluyor, kurcalanabilir mi?), `PrivacyPolicySheet`/`TermsOfUseSheet` (metin sunucudan geliyor; **bu iki uç bu depoda daha önce 500 üretti**), `UpdatePasswordView#alert` (şifre değişimi sunucuya **hiç uğramıyor** — diğer oturumları düşüren/token revoke eden kural yok).

### 5.5 Envanterin kendisi eksik

`yuzeyler.json` 131 yüzey sayıyor. `Components/MineRift/BodiesAndChips.swift` üç ayrı `ScrollView`+`ForEach` bloğu taşıyor ve **envanterde hiç yok**. Yüzey sayımı 572 `.swift` üzerinden yapıldı ama **çizim yüzeyi ≠ sunum yüzeyi**; envanterin tanımı sunum biçimine (rota/sheet/host/…) bağlı olduğu için içeriden çizen bileşenler dışarıda kaldı. → PK-surec-16'nın `an:` alanı bu boşluğu kapatmaz; **envanter tanımının kendisi genişletilmeli.**

---

## 6. Ü7 KAPI — şema doğrulaması

Ü7'nin şartı: **boş alan 0 · kapısız kalem 0 · gerekçesiz kalem 0.**

| Kontrol | Sonuç | Yöntem |
|---|---|---|
| **Kalem sayısı** | **256** | 8 sınıf çıktısı tek tek sayıldı: 30+34+32+32+32+32+32+32 |
| **`yüzey` alanı dolu** | **256/256** | Her kalemde `yüzey:` satırı var. 19 kalemde yüzey `backend/<bölge>` ya da `alet` — bunlar `yuzeyler.json`da olmayan ama **adıyla çapalanmış** bölgeler; boş sayılmaz |
| **`nerede` alanı dolu (SEMBOL çapası)** | **256/256** | Her kalem en az bir `dosya + SEMBOL` çifti taşıyor. **Satır numarasına çapalanan kalem 0** — `feedback_satir_referansi_curur` uygulandı |
| **`neden` alanı dolu** | **256/256** | Her kalem ≥1 GEREK kimliği taşıyor. 134 kalem ayrıca ≥1 TALEP taşıyor (194 atıf, 44 farklı talep) |
| **`kapı` alanı dolu** | **256/256** | Her kalemde `kapı:` satırı var |
| **Kapısı KARARA bağlı kalemler** | **9** (aşağıda) | Bunlar "kapısız" değil, **kapı-ertelemesi gerekçeli** |
| **"Bakılmalı" tipi kalem** | **0** | Her kapı NE'nin ölçüleceğini yazıyor (dosya · sembol · eşik · exit kodu) |
| **Mutasyon kanıtı yazılı** | **≥38 kalem** | "Mutasyon: X yap → kırılmalı" cümlesi açıkça yazılı olanlar; kalanlar kapı tarifinde örtük |
| **Vakum koruması yazılı** | **≥11 kalem** | PK-ekonomi-16 · PK-ekonomi-20 · PK-compliance-01 · PK-compliance-12 · PK-compliance-30 · PK-doktrin-27 · PK-doktrin-29 · PK-doktrin-32 · PK-dil-16 · PK-dil-22 · PK-dil-32 · PK-teknik-20 |

### 6.1 Kapısı karara bağlı 9 kalem (gerekçeli erteleme)

Bunların hiçbiri "bakılmalı" değildir: **kararın kendisi ve kararın girdisi** yazılıdır.

| Kalem | Kapı ne zaman yazılır | Kararın girdisi |
|---|---|---|
| PK-doktrin-03 | TME flip'ten sonra | Reader kararı (memory'nin "Reader'a sorulan üç konu" listesinde birinci) |
| PK-doktrin-08 · -16 · -17 · -28 · PK-gorsel-28 | ↑ ile aynı flip | Aynı karar; flip'ten önce kapı yazmak ölü kod üretir |
| PK-doktrin-11 | Reader tek soruluk kapı | "Onegetsu fazda atılabilsin mi? +10 mu 100 mü?" — üç kaynak çelişiyor |
| PK-doktrin-18 | Halka kurulacak mı kararı | Kurulmayacaksa dört gerek BAYAT + host'a mühür |
| PK-gorsel-19 | Reader kararı (3 vs 5 buton) | `GEREK-2500` ↔ TALEP-50 (t3) çelişkisi |
| PK-gorsel-23 | Yüzey doğduğunda | Kostüm vitrini yok; **"ölçemediğime kapı koymam"** |
| PK-teknik-13 | Karar sonrası | **Girdi ölçüm:** ASC'den okunan iOS 17.x kullanıcı payı — tahmin değil |
| PK-ekonomi-15 | Salt-okur ölçüm sonrası | 3 paket key için `active`+`priceUsd`+ASC durumu; sonra Reader |
| PK-dil-24 · -27 · -31 | `docs/dil-K-listesi.md` yazıldıktan sonra | Reader kararı: hangi ad EN kalır ([K]) hangisi çevrilir ([Ç]) |

### 6.2 Ü7'nin ek şartı — bu planın kendi nöbeti

Bu belge kendi kuralına tabidir. Aşağıdaki üç iddia bir sonraki turda **ölçülerek** doğrulanmalı, devralınmamalı:

1. **`kalem sayısı = band toplamı = durum toplamı = efor toplamı`** — bugün üçü de 256 (ölçüldü: 66+72+34+24+48+12 · 165+19+4+68 · 96+88+56+16).
2. **`sahipsiz yüzey listesi` her turda yeniden ölçülür** — `yuzeyler.json` × `anayasa.json` taraması bir betiğe çevrilmeli; bugün elle koşuldu, sonuç 23. Betiğe dönmeden bu sayı bir sonraki turda **devralınamaz**.
3. **`bayat gerek` sayısı yalnız artabilir, sessizce azalamaz** — bugün 64 kayıt / 94 GEREK kimliği. `kapi-dogrulama.json` yalnız 3 tanesini `KURAL-BAYAT` damgalamıştı; **fark 31×**. Bu farkın kendisi `anayasa.json`a geri yazılmalı, yoksa bir sonraki denetim aynı 94 kuralı yeniden "açık" sanacak.

---

## 7. ÖLÇÜLEMEDİ

Bu bölüm bir özür değil, **planın kendi sınırının kaydı**dır. Aşağıdaki hiçbir satır için sayı uydurulmadı.

**1 · Dokuzuncu sınıf hiç işlenmedi.** `gerek-ham.json` **9** sınıf taşıyor; sentez girdisinde **8** sınıf çıktısı var. Eksik olan: **`skill-hukmu` — 115 ham / 115 tekil gerek (%3,1)**. Bu sınıfın hiçbir kuralı kaleme çevrilmedi, kapı denetiminden de geçmemiş. `TALEP-40` · `TALEP-59` · `TALEP-63` · `TALEP-67`'nin (skill kararları) sıfır kalemde kalmasıyla aynı boşluk olması muhtemel — **ama bu bir hipotez, ölçülmedi.**

**2 · Referans derinlik ekseni (İ1) çapraza hiç girmedi.** `derinlik-olcumu.md` (228/228 görüntü okundu, 41 ajan, sıfır hata) ve `derinlik-ham.json` (228 kalem) diskte hazır; **sekiz sınıf çıktısının hiçbiri onlara atıf yapmıyor.** Sonuç: `TALEP-44` ve `TALEP-74` sıfır kalemde kaldı ve 17 yüzey tipine ayrılmış 228 ekranlık derinlik envanteri (dükkân 35 · savaş 19 · onay modalı 18 · sosyal 18 · kutlama 17 …) bu planda **hiçbir yere düşmedi**. Bu, planın en büyük tek boşluğudur.

**3 · Kapı-hükmü beş sınıf için hâlâ yok.** `kapi-dogrulama.json`un 468 kalemi yalnız ekonomi (203) + compliance (194) + guvenlik (71). **surec 760 · teknik 705 · doktrin 569 · dil 409 · gorsel 324 · skill-hukmu 115** sınıflarından SIFIR kalem denetlendi. Sınıf ajanları koda karşı ölçtü, ama **damga üretmedi** — yani `KAPISIZ/KISMEN/KAPI-VAR` hükmü 3.223 kural (%87,3) için hâlâ boş. → PK-surec-18.

**4 · Yüzey × sınıf matrisi tam değil.** 131 × 3.691 taramasını ben koştum (§5), ama:
   - **Ad eşleşmesiyle** çalışıyor. **0 isabet güvenilirdir** (yüzeyin adı hiçbir kuralda geçmiyor); **>0 isabet üst sınırdır** — ortak dosyada tanımlı yüzey, dosyanın isabetlerini miras alıyor (`StoreGuideModal` 47 isabet aldı çünkü dosyası `PurchaseScreen.swift`; `CoinSelectSheet` `ProView`den miras alıyor). Gerçek sahiplilik bu iki durumda **şişmiş** görünüyor.
   - `dil` sınıfının 54 sahipsiz yüzey listesi sentez girdisinde **kesildi** (21 sheet'in 10'u görünüyor). O listenin tamamı okunmadı; §5.4'teki dil satırı ajanın kendi sayımına dayanıyor (101/131), doğrulanmadı.

**5 · Kalem çakışması tam eşlenmedi.** 256 kalemin kaçının aynı işe indiği ölçülmedi. **Elle 14 küme** tespit edildi (§1.5); bir kalem birden çok kümede olabilir, kümeler dışında kalan çakışmalar **ÖLÇÜLEMEDİ**. Yani "256 kalem" bir **iş sayısı değil, bulgu sayısıdır**.

**6 · Efor damgaları ölçüm değil hükümdür.** XS/S/M/L sınıf ajanlarının yargısıdır; kod satırı, dosya sayısı ya da geçmiş commit süresine karşı doğrulanmadı. **Saat/gün tahmini yapılmadı** (`user_the_reader` · pacing yasağı).

**7 · Prod sayıları anlık, kapı değil.** 43 kullanıcı · 28 doğrulanmış · son 7 gün 9 misafir/1 e-posta/0 OAuth · misafir→kalıcı 0/14 · gerçek nakit **$0** — bunlar 2026-08-19/22 ölçümüdür ve kalemlerin **hiçbirinde kapı olarak** kullanılmıyor, yalnız gerekçede. Örneklem küçük; hiçbir orandan istatistiksel sonuç çıkarılmadı ve **çıkarılmamalı**.

**8 · `tekrar` sinyali ağırlıklandırmada kullanılamadı.** `anayasa.json`un 3.691 kuralının **3.649'u `tekrar: 1`** (40'ı 2, 2'si ≥3). Varyans yok → gereklerin ağırlığı tekrardan türetilemedi. TALEP tarafında tekrar anlamlı (TALEP-01 t10 · TALEP-19/30/58 t7) ve §4'te kullanıldı; **GEREK tarafında kullanılamadı.**

**9 · Üç TALEP'in bağlamı okunmadı.** `TALEP-07` ("bu degil"), `TALEP-26` ("bazen birden çok/çift olması dahil"), `TALEP-27` ("değişen bir şey göremiyorum") — metinleri tek başına sınıflandırılamaz. `talepler.json`daki `kaynak` alanına dönülüp bağlam okunmadı. **Sıfır kalemde kalmalarının sebebi kapsam değil, okunmamış bağlamdır.**

**10 · İki depo dışındaki yüzeyler kapsam dışı.** App Store ürün sayfası (PK-compliance-03/30 · PK-dil-07 dolaylı dokunuyor), `cryptohighway.app` web sitesi (`TALEP-68`, t2), ASC konsolu ve AdMob/UMP kurulumu bu planın 131 yüzeyinde **yok**. Bunlar Reader kovasıdır ve **bu belge onları saymıyor** — sayıyormuş gibi okunmamalı.

**11 · `PK-doktrin-09`/`PK-ekonomi-19` şema işinin migration maliyeti ölçülmedi.** `UserItem`e `acquisition` + `sourceLabel` eklemenin canlı veriyi nasıl etkileyeceği (mevcut satırların kökeni **bilinmiyor**, geriye dönük doldurulamaz) ölçülmedi. Migration yazılmadan önce **"mevcut satırlara ne yazılacak"** sorusunun cevabı yok.

**12 · `PK-teknik-20`'nin gerçek yükü ölçülmedi.** 174 `.shadow(` + 31 `.blur(` **sayıldı**, sınıflandırılmadı. Kalemin kendi ADIM-1'i budur. Bu ölçüm bitene kadar **"N tane offscreen pass sorunu var" denemez** — `feedback_ham_sayi_yaniltir`, bu turda üç kez doğrulandı (§1.4).