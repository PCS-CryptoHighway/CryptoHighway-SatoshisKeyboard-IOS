# TESTFLIGHT — 2.0 treni (CryptoHighway - Satoshi's Keyboard)

> 1.3'ün yordamı (`1.2 (228)`, üretime deploy talimatıyla) **arşivde**:
> `Arsiv/TESTFLIGHT-1.3.md`. Tarihçedir; 2.0 için **izlenmez**.
> (2026-09-22, orkestra denetimi M1-B #2.)

## Kural — koruma kuralı (plan §0.3)

- **Aynı kanal:** aynı uygulama kaydı, aynı bundle ID (`com.pcs.cryptohighway`),
  sürüm **2.0**, build numaraları **2001'den** başlar. Halk 1.3'te kalır;
  test cihazında 2.0 beta 1.3'ün yerine geçer, App Store'dan geri kurulur.
- **Üretime bağlanmaz.** 2.0 betası yerel sunucuya (aynı Wi-Fi, Mac açık) ya
  da staging'e bakar. Üretim sunucusu ve veritabanı **M9'a kadar yazılmaz**;
  eski `CryptoHighwayServer` deposuna deploy **yok**.

## Karar (Reader, 2026-09-23)

2.0 TestFlight derlemesi **bu Mac'teki yerel sunucuya** bakar. Üretime değil.
Telefon ve Mac **aynı Wi-Fi'da**, Mac **açık** ve sunucu **koşuyor** olmalı.

## 1 · Yerel sunucuyu aç (yüklemeden ÖNCE, Mac'te)

```bash
cd ~/Desktop/CryptoHighway-SatoshisKeyboard/Server && HOST=0.0.0.0 npm run dev
```

- ⚠ `HOST=0.0.0.0` **şart**: sunucunun varsayılanı `127.0.0.1`
  (`src/server.ts:23`) — o hâlde yalnız Mac'in kendisi bağlanır, telefon
  bağlanamaz. `dotenv` komut satırındaki değeri ezmez.
- Postgres `:5433` ve Redis `:6380` bu Mac'te koşuyor olmalı (2026-09-23'te
  ikisi de koşuyordu; sunucu `:3000` koşmuyordu).
- `0.0.0.0` sunucuyu aynı ağdaki herkese açar — ev Wi-Fi'ında test için;
  ortak ağda açılmaz.

## 2 · Derle ve yükle

```bash
SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2001 bash scripts/testflight.sh
```

- `scripts/yerel-api-adresi.sh` Mac'in o anki LAN **IP**'sini okur
  (`http://<IP>:3000`). Bonjour adı (`….local`) **kullanılmaz**: makine adı
  ikilinin `Info.plist`ine girer (anonimlik) — kapı `.local` görürse durur.
- ⚠ IP ağa göre değişir. Başka Wi-Fi'da ya da IP yenilenince beta eski adrese
  bakar ⇒ yeniden derlenir. Kalıcı çözüm staging (plan §0.3 (4)).
- `SK_API_BASE` verilmezse Release'in kendi ayarı okunur (boş). Boş adres
  artık **OFFLINE** derlemedir (`APIConfig.adres == nil`, kodda üretim adresi
  YOK — `api_uretim_adresi_guard`); sunucusuz beta atılmaz ⇒ **KAPI 0/1
  arşivi durdurur**. Kapı **izin listesi**dir (2026-09-23): yalnız
  `http://<özel ağ IP'si>[:port]` (10/8 · 172.16/12 · 192.168/16) geçer;
  localhost, ad, üretim ve biçim dışı her yazım durur. Kapı:
  `scripts/api-kapisi.sh`, sınavı: `bash scripts/api-kapisi-sinavi.sh`
  (51 satır, mutasyonlu).
- Arşivden sonra ikilinin `SKAPIBase`i kapının onayladığı adresle
  karşılaştırılır; ayrışırsa export yapılmaz.
- `CHW_BUILD` verilmezse betik numarayı +1 yapar. İlk 2.0 yüklemesi 2001'dir.
- Yalnız `.ipa`: `CHW_UPLOAD=0`.
- **Xcode Organizer'dan elle arşiv bu kapılardan geçmez** — 2.0 yalnız betikle.
  Organizer arşivi artık üretime bağlanamaz (kodda adres yok); `SK_API_BASE`
  boş kaldığı için **OFFLINE** açılır — işe yaramaz ama zararsızdır.

## Ağ izinleri (ölçüldü, 2026-09-23)

- **ATS:** `NSAllowsLocalNetworking = true`. Release derlemesi
  `http://<LAN IP>:3000`e düz HTTP ile **bağlandı** (dinleyici `/app-info/IOS`
  · `/app-disclaimer` isteklerini aldı, ATS hatası 0). Kontrol: aynı derleme
  `http://example.com`a **engellendi** (CFNetwork `-1022`) — yani ATS açık ve
  IP istisnası gerçekten işliyor. (Simülatör, iOS 27.0.)
- **Yerel ağ izni:** `NSLocalNetworkUsageDescription` **yoktu** (ölçüldü) —
  eklendi. Olmasaydı iOS izni sormaz, bağlantı sessizce düşerdi. Kapı özel ağ
  IP'sinde bu anahtarı arar. ⚠ **Ölçülemedi:** simülatör yerel ağ iznini
  uygulamaz; ilk açılışta telefonda "yerel ağ" sorusu çıkmalı → **İzin Ver**.

## Betiğin kapıları (sırası)

| kapı | ne durdurur |
|---|---|
| 0/1 API | adres boş ya da üretim (koruma kuralı 4) |
| 0/3 kimlik | entitlements / bundle ID altın değerden sapmış |
| 0/3 dil | `strings_doctor --strict` kırmızı |
| 0/4 nöbet | nöbet filosunda kırmızı (tek adlı muafiyet `build_borcu_guard`) |
| 3/3 export | Apple'ın hata kodu sınıflandırılır, tanı uydurulmaz |

Distribution anahtarının tek seferlik keychain izni ve ASC API anahtarı
(`scripts/.asc-auth.env`) betiğin başlığında yazılı.

## Yüklemeden sonra

- Telefon aynı Wi-Fi'da; Mac açık, sunucu koşuyor (adım 1).
- Üretime deploy **yok** (M9). Eski `CryptoHighwayServer` deposuna dokunulmaz.
- Dışarıda test ve başka testçiler için staging gerekir (plan §0.3 (4)).

## Yayın günü (M9)

`SK_YAYIN_HAZIRLIGI=1` kapı 0/1'i bilerek açar ve yüksek sesle basar. Bu
bayrak yalnız M9'da, Reader'ın yayın kararıyla kullanılır.
