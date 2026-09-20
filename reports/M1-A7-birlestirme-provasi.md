# M1-A7 · Birleştirme provası — çakışma raporu

**Tarih:** 2026-09-20 · **Taban:** `sk` @ `8912dc6e` (`inis/gorsel-1` f839d1f1'den)
**Yöntem:** `git merge-tree --write-tree` — çalışma ağacına dokunulmadan, gerçek
birleştirme algoritmasıyla. Hiçbir dal birleştirilmedi; bu bir **prova**dır.
**Hüküm Reader'ındır.** Aşağıdaki "öneri" satırları karar değildir.

---

## 1 · `feat/gorsel-deneyim` (IOS)

| | |
|---|---|
| Son commit | 2026-08-31 (20 gün önce) |
| `sk`de olmayan commit | **72** |
| Dokunduğu dosya | 41 · +4.537 / −42 |
| Çakışma | **18 dosya** |

**Çakışmaların ayrımı**
- **8'i mekanik** (defter ve taban dosyaları): `CEVAPLAR.md`, `CLAUDE.md`,
  `DURUM.md`, `HUKUM-DEFTERI.md`, `THE_NEW_READER.md`, `tools/i18n/c8_baseline.txt`,
  `tools/numbers/rdl_token_baseline.txt`. Defterler bizde zaten `Arsiv/`e taşındı;
  taban dosyaları nöbet sayaçlarıdır, birleşince yeniden ölçülür.
- **10'u gerçek**: `CryptoHighway.xcodeproj/project.pbxproj` + 9 Swift dosyası
  (`MainTabView`, `NewTerminalView`, `TerminalValueCard`, `CaravanSection`,
  `LivingGlassLayer`, `ReaderPresence`, `TrueMindCard`, `FocusChamberEnvironment`,
  `LFAPlayView`, `DojoHomeView`).

**Ne getiriyor:** "ONE LANGUAGE" token'laştırma dalgaları — ad-hoc renk/ölçü
sayısını düşürüp `rdl_token_baseline`ı aşağı çekiyor (mandal 156 → 142).

**Öneri (plandaki hükümle aynı): ALINIR.** Gerekçe: M1-B1 zaten "149 ham hex
temizlenir, `rdl_token_guard` yeşil" diyor; bu dal o işin bir bölümünü yapmış.
İki kayıt: (a) `MainTabView` ve `NewTerminalView` M1-B2/M1-D'de **yeniden
yazılacak** — çakışmayı orada çözmek boşa emek olur, bu yüzden birleştirme
**M1-B1'den önce** yapılmalı; (b) 20 günlük dal, tabanımız 25 commit ilerledi.

---

## 2 · `feat/ev-ekrani` (IOS)

| | |
|---|---|
| Son commit | 2026-09-08 |
| `sk`de olmayan commit | **18** |
| Dokunduğu dosya | 29 · +2.566 / −139 |
| Çakışma | **12 dosya** |

**Çakışmaların ayrımı**
- **6'sı mekanik** (aynı defterler + `c8_baseline.txt`).
- **6'sı gerçek**: `project.pbxproj`, `en/tr Localizable.strings`,
  `InstantComboView.swift`, `MainFlowRouter.swift`, `MainTabView.swift`.

**Ne getiriyor:** "matruşka" ev ekranı anatomisi — şerit/oda düzeni, parmak
testi harness'i, `matruska_kapilari_guard`.

**Öneri (plandaki hükümle aynı): ALINMAZ.** Gerekçe: dokunduğu üç yer
(`MainTabView`, `MainFlowRouter`, ev ekranı düzeni) 2.0'da **tamamen
değişiyor** — beş dünya, native TabView, pil + ray satırı, çekmece (M1-B2).
1.3'ün ev ekranı anatomisini 2.0'ın kabuğuna taşımak, ertesi gün silinecek bir
birleştirmenin çakışmalarını çözmek demek. **Ama kaybolmuyor:** dal repoda
duruyor; `matruska_kapilari_guard` ve parmak testi harness'i M1-B2'de tek tek
alınabilir (dosya bazında cherry-pick), kabuk kodu alınmadan.

---

## 3 · `asc-gonderim-kapisi` (SERVER — IOS'ta değil)

Plan bu dalı IOS'ta arıyordu; **ölçüldü: IOS'ta yok, Server'da var.**

| | |
|---|---|
| `sk`de olmayan commit | **7** (2026-09-19 → 09-20) |
| Dosya | 8 · +489 / −9 |
| Çakışma | **1** (`DURUM.md` — bizde `Arsiv/`e taşındı, mekanik) |

```
9e31cb87 docs(baslat)  BASLAT.md
7deca064 docs(durum)   imleç 2026-09-20
17a9ea34 feat(olcum)   Apple ile Giriş arızası: gerçek cihazda 45 günde apple.1000 ×57
e283ef98 docs(cevaplar) 21.303 — 1.3 Apple incelemesinde (build 397)
465ade8b feat(asc)     sürüm gönderim aracı + giriş sürüm dökümü
d6fdbc2f docs(cevaplar) 21.302 canlıda kanıtlandı
3ce43e92 docs(cevaplar) 21.302 canlıda + TestFlight 397 VALID
```

**Öneri:**
- **ALINIR** — `17a9ea34` (Apple ile Giriş arızası ölçümü: 2.0'ın kimlik akışı
  aynı yoldan geçiyor, ölçüm bizde de geçerli) ve `465ade8b` (sürüm gönderim
  aracı: 2.0'ı da aynı araçla göndereceğiz).
  ⚠️ İkisi `tools/prod-yaz/*` altında **üretimi okuyan** betikler getiriyor.
  Dosyayı almak çalıştırmak değildir; koruma kuralı gereği üretime bakan hiçbir
  betik Reader demeden koşulmaz.
- **ALINMAZ** — beş `docs(...)` commit'i (`BASLAT.md`, `CEVAPLAR.md`, `DURUM.md`).
  Bunlar eski ajanın 1.3 defteridir; 2.0'ın defteri `Arsiv/` + yeni `DURUM.md`
  düzeniyle kuruldu (M1-A6). Silinmiyorlar: `eski/asc-gonderim-kapisi` dalında
  ve Server `Arsiv/DURUM-1.3.md`de duruyorlar.

---

## 4 · Drift nöbeti — bir sonraki kilometre taşı için

- IOS tabanı `inis/gorsel-1`, planın yazdığı `b3c16454`ten **25 commit ileride**
  (HEAD f839d1f1). TestFlight 392–397'nin ödeme/mağaza/ölçüm düzeltmeleri
  **zaten içimizde**; planın "bizim taban bunları içermez" notu düştü.
- Planın istediği cherry-pick `c0a88402` de **gereksiz**: içeriği tabanda
  `7e586fd2` olarak var (`tek_atis_devam_guard` yeşil).
- Her kilometre taşı başında tekrar ölçülecek:
  `git fetch eski && git log sk..eski/inis/gorsel-1`
