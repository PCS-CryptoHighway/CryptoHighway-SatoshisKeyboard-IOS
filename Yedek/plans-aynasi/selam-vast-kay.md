# TAMAMLAMA PLANI — dört hattın hesabı · bitirme sırası · UI/UX katmanı

## Context — iki soru, tek plan

1. *"Adam gibi tamamla, ne üretecektin içerik olarak da ne yarım kaldı? 4 hat
   açmıştın."*
2. *"UIX tarafında neler yapacaksın, görseller animasyonlar efektler duruş
   nizam anatomi?"*

İkisi aynı işin iki yüzü: F21 içerik hattı ne üretti, ne yarım kaldı, ve o
içeriğin EKRANA nasıl gireceği. Bu dosya ikisini birden taşır; hiçbir kalem
bir öncekinden düşmedi.

Dört hat koştu. Son ikisi **aylık harcama sınırına** çarptı (yenileme: yarın
05:00 İstanbul). Sınır yalnız ajan koşularını durdurdu; **solo iş (bash,
python, nöbet, commit, push) serbest.** Plan ikisini ayırır.

Hesabı çıkarırken **iki anayasa ihlali** ve UI/UX'i çıkarırken **iki kural
boşluğu** bulundu; dördü de bu planın içinde.

---

## 🔴 0 · ÖNCE BU — iki anayasa ihlali, ikisi de SOLO kapanır

### 0a · SIR KOPYALARI DİSKTE (rank 1) — ✅ SİLİNDİ, nöbeti bekliyor
Ajanlar izole test DB'si kurmak için `.env.test`'i /tmp'ye **birebir
kopyaladı** — içinde GERÇEK `FIREBASE_API_KEY` (41 karakter, `.gitignore:19`
ile kasten sürüm dışı, `.env.example`'da boş). **Yedi kopya**, beşi herkese
okunur (644); biri BENİMDİ (`~/.claude/jobs/…/.env.zar`).
Pratik risk düşük (Firebase Web anahtarı istemci sınıfı, /tmp yerel). Kırmızı
olmasının sebebi: madde *"Secret DEĞERİ hiçbir yere yazılmaz"* diyor ve bir
ajanın kapanış cümlesi *"hiçbir yere yazılmadı"* diye YANLIŞ sertifika verdi.

**Durum:** yedisi silindi, `find` sıfır kopya. `tools/numbers/sir_kopyasi_guard.py`
yazıldı — /tmp ve `~/.claude/jobs/*/tmp` altında `.env` şekilli dosyalarda
**anahtar ADI** arar (sözlük `.env.example`'daki boş anahtarlardan türer),
değer basmaz. **Kalan:** mutasyon kanıtı (sahte kopya bırak → kırmızı; sil →
yeşil) + `nobetler.sh`e otomatik giriş (`sys.exit(main())` deseni var).

### 0b · PAYLAŞILAN TEST DB — 40 kırmızının 29'unun VE 7 sır kopyasının KÖKÜ
`olu-buton-7` (7/7) ve `offer-rail-22` (22/22) ürün kusuru DEĞİLDİ: izole
DB'de 7/7 ve 22/22 yeşil, üç koşum. Tek sebep bütün ajanların
`chw-test-tmp`'yi paylaşıp birbirinin `beforeAll` tohumunu imha etmesi.
Ajanlar bunu **her biri kendi başına** /tmp'ye env kopyalayarak çözdü — sır
kopyaları oradan doğdu. 0a, 0b'nin belirtisidir.

**Yapılacak (solo):** `package.json`'a `test:izole` — `DATABASE_URL`'i
`chw-test-<pid>` ile yeniden yazıp `prisma migrate reset --force --skip-seed`
koşan, bitince DB'yi DÜŞÜREN tek betik. Env kopyası DİSKE YAZILMAZ: değişken
`env DATABASE_URL=… npx jest` ile süreç ortamına verilir. `migrate reset`
yıkıcı sayılıyor — betik yalnız `chw-test-` öneki taşıyan ada izin verir,
başka ada `exit 1` (prod'a giden yol yapısal olarak KAPALI).

---

## 1 · PUSH'U AÇ — solo, hemen

Build 346 Apple'da (**"Upload succeeded"**, `teslim-log/export-346-…txt`).
Telefonda 345 (`ce4923db` içeriyor). 235 nöbetten tek kırmızı
`build_borcu_guard`; bu commit onu kapatır.

```bash
cd ~/Documents/CryptoHighwayIOS
git add CryptoHighway.xcodeproj/project.pbxproj tools/numbers/cihaz-kurulum.txt \
        tools/numbers/teslim-log tools/numbers/sir_kopyasi_guard.py DURUM.md \
        reports/*/karne.txt reports/*/*.swift
# ⚠ reports/**/*.orijinal commit'e GİRMEZ (mutasyon artığı)
git commit -m "chore(build): TestFlight 346 — nakit rayı · İ1 çaprazı · F21 içeriği · i18n borcu"
git push origin HEAD                      # --no-verify ASLA
python3 tools/numbers/build_borcu_guard.py                         # → 0
git rev-list --count origin/feat/simulated-framing-compliance..HEAD  # → 0
```
`rev-list` şart — bu depoda bir push NO-OP + exit 0 döndü ve 22 commit
sessizce yerel kaldı.

---

## 2 · DÖRT HATTIN HESABI

### Hat 1 · İ1'in beş boşluğu + iki dürüstlük borcu — **TAMAM** ✅
7 hedef · 5 kapandı · 1 park (pasif birikim: sunucu yarısı kapalı, iOS
görünür yarısı açık) · 1 çürüdü (ödül perdesini oyuncu açsın — LFA donuk).
Çürütme **5/5 koştu ve beşinde de gerçek kusur buldu**; beşi de kapatıldı ve
push'ta (nöbette ölü kural · para yolunda çökme · birim yalanı · kendi
yasağını sızdıran nöbet · ölçülmeyen garanti icrası). Bu hattın borcu yok.

### Hat 2 · 40 kırmızı test + sıfır fazlar — **ürün tarafı tamam, anlatı borcu var**
| hedef | gerçek | kalan |
|---|---|---|
| store-buy-6 | **MÜHÜRLÜ** — testler 2026-08'de terk edilen senkron sözleşmeyi sınıyor (DOKUNULMAZLAR #9) | yok; dokunulmadı, doğru |
| store-bid-5 | ürün kusuru: rezerve P1X'ken liste "GOLD" diyordu — **kapandı** 5→0, 6→8 test | çürütücü: kapanışın KAPSAM iddiası fazla; `cancelAllOpenBidsForItem` ölü tabloyu okuyor → ayrı kalem |
| olu-buton-7 | ortam: paylaşık DB | **0b ile kapanır** |
| offer-rail-22 | ortam: paylaşık DB; ürün 22/22 yeşil | **0b ile kapanır** + anlatı düzeltmesi: yanlış dosyadan sayı ("görünürlük 0→44" SONRA-1.txt'de 0) · "22→7 benim payıma" atfı n=1 · 171/172 sayımı |
| F09 | LiveEvent satırı üreten çağrı yok; kod hazır | 9.2/9.3 **PARK-PROD** (prod'a satır yazımı) |
| F14 | 0/3 → 3/3, ama çürütücü haklı: en kolay yarı | cihazda his doğrulaması **READER-EL** |
| F23 | tek kalem park kaydıydı, hükmü yazıldı | Android/RN — YASAK-13 + T9 |

### Hat 3 · F21 içerik üretimi — **hasat ve kanal TAM, üretim yarım, kanıt SIFIR**
36 aday · kanal kapısı **36/36 koştu** · 6 aday KANALSIZ diye reddedildi
(`dogustan-derece` · `dolap-sahiplik-defteri` · `odul-rotasi` ·
`tek-hedef-ilani` · `gucten-ayrik-gorunum-eksenleri` · `omurluk-mertebe`).

**ÜRETİLDİ — 20 kalem, kod ağaçta, çürütme 0/60:**
```
URETILDI (11) envanter-haritasi · kanit-kozmetikleri · kunye-uc-blok ·
              kazanim-muhru · gorunum-slotu · kazanim-sicili · sefer-hatti ·
              kayit-salonu · hat-ocagi · av-defteri · koken-sicili
KISMEN (3)    kul-rafi · hazirlik-odasi · durus-yemini
PARK-OLCUM(6) set-merdiveni · vitrine-seyirci · toplama-hatti ·
              kavsak-haritasi · kullanim-yaldizi · sabit-tabela-tezgahi
```
⚠ Hattın kendi `ayakta: true` alanı **vakumdur** — `every([])` boş kümede
doğru döner. Yirmisinin HİÇBİRİ doğrulanmadı. "Kapandı" yazılmadı.
⚠ **20'nin 14'ünde iOS dosyası YOK** — sunucu içeriği + kâğıt UX (bkz. §3).

**ÜRETİLEMEDİ — 10 kalem, kanal kapısını geçmiş, üretim ajanı bütçede düştü:**
`durus-hafizasi` · `paralel-kulvar` · `beyan-edilen-ceza` ·
`sifirlanmayan-defter` · `deneme-ve-dusus-defteri` · `kavsak-sinavi` ·
`gun-defteri` · `kilit-anahtar-agi` · `kazanim-dolabi` · `koken-muhru`

**YAZILMADI:** `F21-URETIM-DEFTERI.md` (sentez ajanı düştü).

### Hat 4 · Defter denetimi + KISMEN hasadı — **denetim TAM, hasat yarım**
Denetim **8/8 koştu**: 465 hüküm açıldı, 74 kusurlu (BAYAT 60 ·
KANIT_TUTMUYOR 12 · FAZLA_IDDIA 2). En ağırı — GDPR/e-posta rıza borcu var
olmayan `indeks:11.15`e park edilmişti — gerçek adrese taşındı. **TAMAM.**
Hasat 6 küme:
| küme | durum | kalan |
|---|---|---|
| cuzdan-havuz | KISMEN, alt kusur kapalı | çürütücü kalan yarıyı adlandırdı |
| sezon-otobani | KISMEN | çürütme 0/3 koşmadı |
| envanter-sicil | BAYAT (zaten yapılmış) | hüküm yazılacak |
| siralama-tahtasi | KAPANDI (12 tahtanın 10'u OLMAYAN ödül vaat ediyordu) | çürütücü: nöbetin en kritik yarısı YAPISAL kör |
| dojo-kata-clash | üretim düştü | — |
| sosyal-tarikat | üretim düştü | — |
**YAZILMADI:** `DEFTER-DURUSTLUK-KARNESI.md` (karne ajanı düştü).

---

## 🔴 0b · DÜZELTME (2026-09-15) — BU PLANIN PERF BÖLÜMÜ BAYAT

Aşağıdaki §3/A ("KAPI-1: TABANI AL — Reader, 2 dakika") ve ona bağlı §4
sıralaması ARTIK GEÇERLİ DEĞİL. Ölçüldü:

| planın iddiası | bugünkü gerçek |
|---|---|
| "taban yok, dokuz okuma OLCULEMEDI" | **TABAN VAR** — 2026-09-10, build 360, 69 örnek |
| "bunu ben yapamam, HUD telefonda" | Reader'a görev verilmedi: sayılar HUD açıkken 30 sn'de bir düşen otomatik `perf_sample`'lar |
| "parkı açan şey tek bir Reader hareketi" | **HAYIR** — park, ölçüm YOKLUĞUNDAN değil ölçümün KENDİ KAPISINI GEÇEMEMESİNDEN sürüyor |

**Kapı iki yarısıyla KIRMIZI:**

    min fps  107   (kapı ≥ 110)   ✗
    hitch    14,5 ms/s (kapı ≤ 5) ✗

Reader'ın hissi "iyi" (medyan 111 fps); sayacın gördüğü, saniyede ~15 ms
sürekli küçük takılma. Apple'ın ölçeğinde 5 ms/s "iyi", 10+ "kritik". Göz
fark etmez, sayaç fark eder — ikisi de doğru, ikisi de yazılır.

**Ve tabanın işaret ettiği sıradaki iş de BİTMİŞ.** `OLCUM.md` şöyle
diyordu: *"sıra önce piksel değiştirmeyen performans işine (BLOK A ·
PK-teknik-02: MainTabView kökü dört ViewModel'i gözlüyor) gelir."* O kalem
2026-08-22'de kapandı — üç abonelik söküldü (`userVM` 17 · `notificationsVM`
3 · `coachmark` 3 @Published, hiçbiri property OKUMUYORDU) ve
`kok_gozlem_guard` kuralı çiviliyor. Bugün yeşil: kökte yalnız `router` ve
`disclaimerVM`, ikisi de gerçek property okuyor.

⇒ **DOĞRU DURUM:** taban var · kapı kırmızı · adlandırılmış sebep kapandı ·
**kalan sebep henüz ADLANDIRILMADI.** Sonraki adım bir tahmin değil bir
ÖLÇÜM ister ve aleti zaten kodda: HUD'un `hitchNerede` kanalı (takılmanın
olduğu ANDAKİ yüzey, en ağır 3 yüzey ms/adet). Sonraki gerçek oyun
oturumunun otomatik örnekleri adresi verecek. **Reader'a ölçüm görevi YOK**
— yalnız oynuyor, örnekler kendiliğinden düşüyor ([[feedback_reader_telefon_gorevi_yasak]]).

⚠ BUNUN SONUCU: §3/B'deki altı park efekti ve hiç açılmamış platform
standartlarının hareket getirenleri (`scrollTransition` · `visualEffect`)
AÇILMAZ — kapı kırmızıyken kare başına iş eklemek, ölçülmüş bir açığın
üstüne harcama yapmaktır. Maliyetsiz standartlar (`contentMargins` ·
`containerRelativeFrame` · `privacySensitive` · `textSelection`) bu kuralın
dışındadır ve ayrı ele alınır.

---

## 3 · UI/UX KATMANI — görsel · animasyon · efekt · duruş/nizam/anatomi

### Tek gerçek
F21'in **20 üretiminin 20'si aynı cümleyi kuruyor**: *"cihaz taban ölçümü
yok, yeni efekt eklenmez."* `karne/perf-taban-2026-08-22/OLCUM.md`: **dokuz
okuma, dokuzu OLCULEMEDI.** Kural doğru (*ölçülmeden maliyet eklenmez*) ama
sonucu şu: bugün oyunda **sıfır yeni efekt**, hepsi park.
Parkı açan şey **tek bir Reader hareketi**; ölçüm hattı 2026-08-24'ten beri
canlı (HUD açıkken 30 sn'de bir `perf_sample` → `npm run perf:taban`).
Denetim `PK-teknik-15`in bunu *"programatik yapılamaz"* diye YANLIŞ park
ettiğini buldu. Yapılabilir. Yapılmadı.

### Elimizdeki tasarım sistemi
**RDLMotion — altı token, iki kapı** (yeni sayı icat edilmez):
```
tapIn easeOut 0.08 · tapOut spring 0.22/0.7 · state easeInOut 0.14
reveal easeOut 0.22 · panel spring 0.34/0.86 · arrive easeOut 0.45
staggerDelay(i) = 0.035×i, tavan 6 → ≤210 ms (panelin 340 ms'i İÇİNDE biter)
honest(token, travel:) → Reduce Motion kapısı · akici(token){} → 120 Hz pump (pahalı, tek atış)
```
Doğrudan `withAnimation(.easeInOut(duration: N))` **yasak**; nöbet dosyada arıyor.

**Anatomi omurgası** (`anatomi-tuvali/SPEC.md`):
```
EV → ODA (kart büyüyerek) → TERMINAL (sağ üst ▸) → MARKET (TEK KAPI: alt bar) → PRO
yan: VİTRİN · ÇEKMECE (avatar) · BİLDİRİM (zil) · TME SAHNE · DŌJŌ KİLİDİ · STREAK HUB
tören: CHAIN COMPLETE · DROP ANI (akışta doğar, navigasyon değil)
```
**Dokunulmazlar:** tek tuş ESC kuralı · gizli jest bütçesi **1 ve DOLU** ·
reddedilen jestler yeniden denenmez · **üç duyu kuralı** (göz + kulak +
dokunuş aynı koşuldan) · ZERO LAW · FACT sayılar kısaltılmaz.

### F21 ne tasarladı, ne inşa etti
| | sayı |
|---|---|
| Tasarlandı (hareket + Reduce Motion + yaşam döngüsü + UX speci) | **20** |
| **İnşa edildi** (iOS dosyası var) | **6** |
| **Kâğıtta kaldı** (sunucu içeriği var, EKRAN YOK) | **14**: kul-rafi · envanter-haritasi · kanit-kozmetikleri · kunye-uc-blok · vitrine-seyirci · toplama-hatti · sefer-hatti · kayit-salonu · hat-ocagi · kavsak-haritasi · av-defteri · kullanim-yaldizi · durus-yemini · sabit-tabela-tezgahi |

**İnşa edilen altı — omurgada nereye düşüyor:**
| üretim | yüzey | halka | ses+dokunuş |
|---|---|---|---|
| set-merdiveni | `IdentityLadderRail` → `DojoHomeView` | DŌJŌ (yan) | var |
| gorunum-slotu | `IdentityAppearanceSlot` + `WornStateRail` | DŌJŌ / kimlik şeridi | var |
| kazanim-sicili | `Sicil/*` → `KazanimSiciliView` | PROFİL (çekmece) | var |
| hazirlik-odasi | `LFAGame/Anteroom/AnteroomGate` | **ODA'nın ÖNÜ** | var |
| koken-sicili | `Inventory/KokenKapisi` + `KokenMuhru` | ENVANTER | var |
| kazanim-muhru | `Inventory/KokenMuhru` | ENVANTER | **YOK** |

**İki kural boşluğu (UI/UX'i çıkarırken bulundu):**
- `hazirlik-odasi` ODA'nın önüne bir oda koydu. Doğuş tablosu *"ODA ← EV,
  kart büyüyerek"* diyor; araya giren oda **omurga değişikliğidir**, spec'e
  işlenmeden var olamaz. Hiçbir kapı yanmadı — **anatomi uyum nöbeti YOK.**
- `kazanim-muhru` kazanım mührünü sessiz ve dokunuşsuz basıyor — **üç duyu
  ihlali**, nöbeti yok.

### Beş katman
**A · KAPI-1: TABANI AL — Reader, 2 dakika.** Release 345/346 telefonda.
Ayarlar → Grafik & Performans → **FPS sayacı AÇ** → LFA'da bir zincir,
Terminal'de bir gezinti, Profil'de bir kaydırma. Sayı yazmak, ekran
görüntüsü, rapor YOK. Kapatınca söyle. Ben `npm run perf:taban` → dokuz satır
dolar (kapı: `min ≥ 110` VE `hitch ≤ 5 ms/s`). **Bunu ben yapamam — HUD
telefonda.**

**B · PARK'I AÇ — altı efekt, önce/sonra HUD kanıtıyla** (solo, A sonrası):
```
set-merdiveni    basamak dolunca 7pt işaretin tek oturuşu   akici(.reveal)
vitrine-seyirci  seyirci satırlarının kademeli varışı        reveal + stagger
toplama-hatti    basamak varışı                              honest(.reveal, travel:false)
kavsak-haritasi  haritanın kavşağa kayması                   akici
kullanim-yaldizi yaldız yazıtının belirişi                   honest(.reveal, travel:false)
sabit-tabela     kota sayacı 0/3 → 1/3 geçişi                state
```
Tek atış · `repeatForever` yok · `akici` ekran başına bir · önce/sonra HUD
aynı sahnede; `min` düşer ya da `H` > 5 ms ise geri parka.

**C · 14 KÂĞIT ÜRETİMİ EKRANA** (ajan, yarın 05:00+). Her biri için önce
duruş kararı: (1) hangi halka — doğuş tablosunda satır yoksa önce spec'e
yazılır · (2) hangi jest — var olanlardan, **yeni jest YOK** · (3) kaç
dokunuş — yan ≤ 1 · (4) üç duyu: ses (`SFXManager`, 43 `.caf`) + dokunuş
(`hapticFeedback()`/`LFAPressStyle`) aynı koşuldan · (5) kazanılan ≠ satın
alınan (`brandGold` yalnız kanıt-rozetine, sayılar ÖLÇÜLEN'den) · (6) boş
durum ZERO LAW · (7) efekt B kuralıyla.
`resumeFromRunId: wf_95213b5b-0c5` — Hasat/Kanal önbellekte, düşen 10
üretim + 60 çürütme + sentez koşar. ⚠ Önce 0b inmiş olmalı.

**D · ÜÇ DUYU DÜZELTMESİ** (solo, hemen): `kazanim-muhru` mühür varışına
`sfx_select` + `hapticFeedback()`, aynı koşuldan. Nöbet `uc_duyu_guard`:
kanıt yüzeyi `brandGold` çiziyorsa aynı blokta ses+haptik olmalı (mutasyon:
sesi sök → kırmızı).

**E · ANATOMİ UYUM NÖBETİ** (solo, hemen): `anatomi_omurga_guard.py` —
`yuzeyler.json`daki her `ekran|sheet|dialog` yüzeyi doğuş tablosundaki bir
satıra ya da yan-yüzey listesine `halka` ile bağlanır; bağlanmayan → kırmızı
(*"omurgada yeri yok"*). Ayrı yasa: ESC'nin konumunu değiştiren satır →
kırmızı. `hazirlik-odasi`nin halkası spec'e yazılır ya da kapı önden kalkar.

---

## 4 · BİTİRME SIRASI — kim, ne zaman

### Şimdi, solo (bütçe gerekmez)
1. **0a** `sir_kopyasi_guard` mutasyon kanıtı (yazıldı, sınanacak)
2. **0b** `test:izole` — env kopyası diske yazmayan izole DB betiği
3. **1** push açılır, `rev-list` ile ölçülür
4. **D** üç duyu düzeltmesi + `uc_duyu_guard`
5. **E** `anatomi_omurga_guard` + `hazirlik-odasi` halka kararı
6. **Hat 4 / siralama-tahtasi** — çürütücünün adlandırdığı yapısal körlük
7. **Hat 2 / offer-rail anlatısı** — üç yanlış cümle DURUM/defterden düzeltilir
8. **Dürüstlük karnesi** solo — 74 bulgu iş çıktısında; desen + en tehlikeli
   beş + kapsam sınırı. Ajan gerekmez.
9. Her kalem deftere; `defter_kur.py --yaz && defter_kapisi.py`

### Reader — tek hareket
**A** FPS sayacı aç, 1-2 dakika gez, söyle. B bunu bekliyor.

### A geldikten sonra, solo
**B** altı park efekti, önce/sonra HUD kanıtıyla.

### Yarın 05:00 sonrası, ajanla — `resumeFromRunId`
- **F21** `wf_95213b5b-0c5`: 10 üretim + 60 çürütme + sentez → **C**
  (~70 ajan). Çürütme koşmadan hiçbir kalem "KAPANDI" olmaz.
- **Denetim** `wf_30d73781-aad`: 2 üretim + 3 çürütme + karne.
⚠ Yeniden koşmadan ÖNCE 0b inmiş olmalı — yoksa aynı DB çakışması ve aynı
sır kopyaları yeniden doğar.

### Devralınan, ayrı kalemler
K2 PARK jetonu (`build_borcu_guard`a `chore(build): PARK-ARAC N — sebep`) ·
K3 arşiv öncesi kota okuması (`testflight.sh`) · zar mutasyon karnesi
(`mutasyon_zar.py`, 0b sonrası) · store-bid `cancelAllOpenBidsForItem` ölü
tablo · F09 PARK-PROD · F14 READER-EL · GDPR/e-posta rıza borcu
(`motor:eposta-riza-ve-gdpr-borcu`, önce ÖLÇÜM, karar READER-EL).

## Doğrulama
- 0a: `sir_kopyasi_guard` M0 yeşil, sahte kopya → kırmızı, sil → yeşil.
- 0b: `test:izole` koşar, `.env*` diske yazmaz (`find` sıfır), `chw-test-`
  dışı ada `exit 1`.
- 1: `build_borcu_guard` → 0 · `rev-list --count` → 0.
- A: `OLCUM.md` dokuz satırda `min` VE `H` dolu, `CIHAZ:` `OKUYAN:` yazılı.
- B: her efekt için `OLCUM.md`de önce/sonra çifti; `withAnimation(.easeInOut(duration` 0.
- C: her yeni yüzey `yuzeyler.json`da `halka` ile; `karar_yuku` · `altin_yasasi` ·
  `uc_duyu` · `anatomi_omurga` yeşil; çürütme 60/60 koşmuş.
- Hepsi: `bash tools/nobetler.sh` kırmızı 0 · `kapilar.sh` 17/17 · defter kapısı temiz.

## Kapsam DIŞI
`--no-verify` · mandal yükseltme · `main`'e push · Apple kotasını dolanma ·
F21 çıktılarını kanıtsız "KAPANDI" yazmak · prod'a satır yazımı · yeni jest ·
ESC'ye dokunmak · omurgaya spec'siz halka · ölçülmemiş efekt ·
`repeatForever` · LFA tap zone · satın alınana `brandGold`.
