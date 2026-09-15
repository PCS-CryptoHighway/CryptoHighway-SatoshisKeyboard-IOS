# YAMA 1 TESLİM RAPORU — "İlk Vay" (CH Görsel Test Sunucusu)

**Tarih:** 2026-08-29 · **Stüdyo:** Claude (The New Reader) · **Yönetmen:** Sen
**Sunucu:** `Documents/CryptoHighwayIOS-gorsel` · branch `feat/gorsel-deneyim` · GitHub'ta ✅

---

## Oyuncu diliyle: bu yamada ne indi?

### 1. PULSE — sayıların fiziği ⚡
Terminal'de miktar yazdığın büyük sayı artık **canlı**:
- Sayı BÜYÜRKEN: yazı ısınır (amber → köz rengi), etrafına ışıma yayılır, sayının göğsünden **yukarı kıvılcım fışkırır**, parmağına şiddet-ölçekli mikro titreşim gelir.
- Sayı KÜÇÜLÜRKEN: buz mavisine soğur, kıvılcımlar **aşağı dökülür** (kırık buz gibi). Kırmızı YOK — kırmızı bu oyunda kaybın dilidir, ona dokunmadık.
- Değişim ne kadar büyükse his o kadar sert (1'lik değişimle 1M'lik aynı vurmaz).

### 2. LIVING GLASS — nefes alan ekran 🌊
Terminal'in arkaplanı artık statik değil: **cam arkasında süzülen ışık** gibi yaşayan bir doku (gerçek GPU shader'ı — Balatro'nun kimlik olmuş arkaplanı gibi). Dakikada ~15 kez, sakin bir nefes ritmiyle salınıyor. Doktrin kuşananların özel dünyalarına DOKUNULMADI — bu, kuşanmamış %92'nin odasını canlandırıyor.

### 3. UYANIŞ — açılış töreni 🖤
Uygulama açılışında (her açılışta BİR kez): ekran kapkara → **iki kalp atışı** titreşimi → taban mantra **harf harf yanarak** yazılır (dub bas vuruşuyla) → perde kalkar, oyun ışıldar. Dokunursan atlar — tören dayatılmaz.

### 4. 120 fps — akıcılık
Sürpriz keşif: 120Hz altyapısını bakım ekibi 24 Ağustos'ta zaten kurmuş (senin "her şey 120 fps olsun" teşhisinle — dosyada "Reader'ın teşhisi doğruydu" yazıyor). Yeni animasyonların hepsi o sistemin kapısından geçiyor: ProMotion'lı iPhone'da 120'ye çıkar.

---

## Kanıtlar (bu klasörde)

| Dosya | Ne gösteriyor |
|---|---|
| `YAMA1-acilis-kaydi.mov` | Test oyunu simülatörde açılıyor (video) |
| `YAMA1-ekran-1/2.png` | Açılış ekranı — uygulama sağlam |
| GitHub `feat/gorsel-deneyim` | 3 commit: motor + PULSE + LIVING GLASS/UYANIŞ |
| Derleme | **YEŞİL** (0 hata; Metal shader dahil) |
| Nöbetler | **131/131 GEÇTİ** (bakım ekibinin tüm bekçileri; RDL tasarım-dili uyumu sağlandı) |

**Kanıtın dürüst sınırı:** Simülatör taze kurulum olduğu için tanıtım+giriş ekranında durdum — hesabına giremem, Terminal'in içini (PULSE/cam/uyanış oyun içi hallerini) simülatörde kaydedemedim. Orası zaten SENİN sahnen: vay testi telefonda, yönetmen gözüyle.

---

## TELEFONA YÜKLEME — adım adım (2 dakika, KABLO GEREKMEZ)

Denedim: telefonun (UstaReader · iPhone Air) Mac'ten Wi-Fi üzerinden görünüyor ✅ — ama Apple'ın imza duvarı beni durdurdu: komut satırı "No Accounts" dedi (geliştirici hesabın komut satırına kapalı) ve yeni "CH Görsel" kimliğine imza profili üretemedim. Canlı oyunun kimliğiyle yüklemek telefondaki gerçek oyunu EZERDİ — onu yapmadım. Son dokunuş senin:

1. **Xcode'u aç** → `Dosya > Aç` → `Documents/CryptoHighwayIOS-gorsel/CryptoHighway.xcodeproj` (DİKKAT: sonu `-gorsel` olan klasör — test sunucusu).
2. Xcode menüsü → `Settings > Accounts` → Apple ID'n listede **yoksa** `+` ile ekle (App Store build'lerinde kullandığın hesap).
3. Üst ortadaki cihaz listesinden **UstaReader (iPhone Air)** seç — kablosuz görünür; kablo istemez.
4. **▶ (Play)** bas. İlk derleme birkaç dakika sürer; Xcode "CH Görsel" için imza profilini otomatik üretir.
5. Telefon "Güvenilmeyen geliştirici" derse: iPhone'da `Ayarlar > Genel > VPN ve Cihaz Yönetimi` → profile **Güven**, sonra ikona tekrar dokun.
6. Ana ekranda artık **İKİ ikon**: `CryptoHighway` (canlı oyun — aynen duruyor, hiç dokunulmadı) + **`CH Görsel`** (test sunucusu). Bağımsızlar; verileri ayrı.

## VAY TESTİ — yönetmen turu

1. `CH Görsel`i aç → **UYANIŞ** seni karşılamalı (karanlık, kalp atışı, yanan harfler). *(Grafik ayarlarında "Celebrations" kapalıysa görünmez — açık olsun.)*
2. Giriş yap → **Terminal**'e git → arkaplanın **nefes aldığını** izle (10 saniye sabit bak — statik mi, yaşıyor mu?).
3. Numpad'den hızlı sayı yaz/sil → sayının **ısınıp soğumasını**, **kıvılcımları**, parmağındaki tıkları hisset.
4. Sonra iki ikonu YAN YANA aç, aynı ekranları karşılaştır.
5. **Hükmünü ver** — cümlelerin aynen Hüküm Defteri'ne işlenecek: neresi "vay", neresi ölü, neresi fazla?

## Bilinen açıklar (dürüstlük)

- Uyanış, tanıtım/giriş ekranlarından SONRA Terminal'e ilk gelişte oynar; ilk kurulumda tanıtım modalıyla üst üste binebilir — telefonda nasıl durduğuna sen hükmedeceksin.
- PULSE şimdilik Terminal miktar kartında; CryptoMarket'in canlı uPNL sayıları Yama 1.5 adayı (backlog'da).
- Ses kütüphanenden (SOUNDS OF THE READER) henüz ses SEÇMEDİM — v1 mevcut oyun sesleriyle çalışıyor; hüküm turundan sonra kıvılcım/buz sesleri oradan seçilip eklenecek.

**Sonraki adım:** Senin hükmün → düzeltme turları → YAMA 2 (THE READER + RITUAL).
