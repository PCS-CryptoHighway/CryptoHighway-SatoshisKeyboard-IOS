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

## Tek komut

```bash
SK_API_BASE=http://<Mac'in yerel IP'si>:3000 CHW_BUILD=2001 bash scripts/testflight.sh
```

- `SK_API_BASE` **zorunlu.** Verilmezse Release'in kendi ayarı okunur (bugün
  boş) ve boş adres `APIConfig`te üretime düşer ⇒ **KAPI 0/1 arşivi durdurur**.
  Üretim adresi verilirse de durur. Kapı: `scripts/api-kapisi.sh`, sınavı:
  `bash scripts/api-kapisi-sinavi.sh` (mutasyonlu, 18 satır).
- Arşivden sonra ikilinin `Info.plist`'indeki `SKAPIBase` kapının onayladığı
  adresle karşılaştırılır; ayrışırsa export yapılmaz.
- `CHW_BUILD` verilmezse betik numarayı +1 yapar. İlk 2.0 yüklemesi 2001'dir.
- Yalnız `.ipa`: `CHW_UPLOAD=0`.
- **Xcode Organizer'dan elle arşiv bu kapılardan geçmez** — 2.0 yalnız betikle.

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

- Sunucu: **yerel** (`Server` deposu, yerel `.env`, Postgres + Redis) ya da
  staging. Üretime deploy **yok** (M9).
- Yerele bakan beta yalnız aynı Wi-Fi'da ve Mac açıkken çalışır; dışarıda test
  ve başka testçiler için staging gerekir (plan §0.3 koruma kuralı 4).

## Yayın günü (M9)

`SK_YAYIN_HAZIRLIGI=1` kapı 0/1'i bilerek açar ve yüksek sesle basar. Bu
bayrak yalnız M9'da, Reader'ın yayın kararıyla kullanılır.
