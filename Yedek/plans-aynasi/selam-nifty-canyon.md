# ÖNCE ALETİ DOĞRULA — sonra anatomiyi kur

## Context — niye bu plan (dürüst gerekçe)

Bugün anatominin parçaları kuruldu (EV tuvale göre · `HalkaBar` · `MarketKapisi` · halka geçişleri · 7 test) ama **hiçbiri basılmıyor** ve sebebi bulunamadı.

**Asıl kusur bulunamayan bug değil: ölçüm aleti hiç doğrulanmadan kullanıldı.**
Kanıtlar, aletin güvenilmez olduğunu gösteriyor:
- Yakın iki koşuda aynı koda bir kez `TAP=1 EV=1`, sonra `TAP=0`.
- Bir koşuda sayaç, **hiç basılmadan önce** `TAP=1` okudu — fizik olarak imkânsız; ya bayat ekran görüntüsü okundu ya önceki koşunun uygulaması ayaktaydı.
- Odanın tuşu çalışırken aynı ekranda eklenen tuş çalışmadı; başka koşuda tersi.

Aynı girdiye farklı cevap veren alet bozuktur. **Bugün "buldum" denen üç bulgunun (kartın `.fixedSize`'ı · erişilebilirlik kapsayıcısı · `safeAreaInset`) hiçbiri artık güvenilir sayılamaz** — üçü de tek değişkenli deneydi ama alet güvenilmezse o deneyler de geçersizdir. Depo şu an bu ölçümlere dayanan değişiklikler taşıyor.

**Ve elde bozulmayan bir alet varken kullanılmadı: ustanın parmağı.** Telefon bağlıydı, usta "test edeceğim" dedi, kurulmadı. Gerekçe "çalışmayanı verme" idi; dürüst gerekçe "bir kez daha yanılmaktan kaçınmak"tı. O, kendini korumaktı.

**Hedef:** önce güvenilir bir ölçüm zemini, sonra tuvalin (`~/Documents/CryptoHighwayRaporlari/anatomi-tuvali/`) icrası.

**Depo:** `~/Documents/CryptoHighwayIOS-anatomi` · dal `feat/ev-ekrani` · `CH Anatomi` (`com.pcs.cryptohighway.anatomi`) — canlı oyunun tam kopyası, kırılacak bir şey yok.

---

## AŞAMA 0 — USTANIN PARMAĞI (en güvenilir alet, ilk sırada)

Mevcut hâli telefona kur ve **hiçbir iddiada bulunmadan** üç ölçüm iste:
1. EV'deki `ODAYA GİR` → oda açılıyor mu?
2. Alttaki madalyon → VİTRİN'e çeviriyor mu?
3. Madalyonu basılı tut → kilit oluyor mu?

Bu üçünün cevabı, günün bütün çelişkili ölçümlerini tek hamlede keser:
- **Çalışıyorsa** → kusur uygulamada değil, TEST ALETİNDE. Bugünün "katilleri" hayaletti; alet düzeltilir, geri alınacaklar geri alınır, tuvale devam edilir.
- **Çalışmıyorsa** → kusur gerçek ve aletten bağımsız; Aşama 2'ye geçilir.

## AŞAMA 1 — ALETİ DOĞRULA (tekrarlanabilirlik kapısı)

Bir test aleti, aynı koda **üst üste üç kez aynı** cevabı vermeden kullanılmaz.

- Aynı testi, tek satır değiştirmeden **3 kez** koş. Üçü aynı değilse alet bozuktur.
- Koşular arası kirliliği kes: her koşuda uygulamayı sonlandır, simülatörü sıfırla (`simctl shutdown` + `erase`), türetilmiş veriyi temizle.
- Testler bekleme yerine **durum değişimi** üstünden ölçsün (bir öğenin varlığı değil, ölçülen bir sayacın artışı).
- Bu kapı geçilmeden hiçbir mimari karar test çıktısına dayandırılmaz.

## AŞAMA 2 — GÜVENİLMEZ BULGULARI YENİDEN YARGILA

Alet doğrulandıktan sonra, bugün yapılan üç değişiklik **tek tek** yeniden ölçülür:

| Değişiklik | Bugünkü gerekçe | Yapılacak |
|---|---|---|
| Kartın `.fixedSize`'ı kaldırıldı | "tüm ekranın dokunuşunu kesiyor" | geri koy, ölç; gerçekse gerekçeyi tazele, değilse geri al |
| Kök kimliği 1×1 işarete taşındı (`ekranKimligi`) | "kapsayıcı dokunuşu kesiyor" | aynı şekilde ölç |
| Şeritler `safeAreaInset` → `overlay` → kardeş | "inset dokunuşu kesiyor" | aynı şekilde ölç; alt kenar boşluğu (uyarı metni/CTA çakışması) doğru çözümle kapansın |

**Gerçek çıkan korunur, hayalet çıkan GERİ ALINIR.** Yanlış gerekçeyle duran kod, ileride okuyanı yanıltır.

## AŞAMA 3 — TUVALİ KURMAYA DEVAM (asıl iş)

Zemin güvenilir olunca sıra tuvalde. Kurulmuş parçalar yerinde; kalanlar:

- **ODA** (`LFAOdasi.dc.html`): segmentler MINI/CLASSIC/LASER · 3 halka amblemi + combo · SCORE/PEAK APS/STREAK satırı · ULTIMATE/TAP/OMEGATSU üçlüsü · EV tuşu zincirde söner
- **TERMİNAL** (`Terminal.dc.html`): CARAVAN/SIGNAL/ITEM (CRYPTO çıkar) · Genesis rayı · PREMIUM/GOLD/P1X
- **MARKET** (`CryptoMarket.dc.html`): pair başlığı · SIMULATED filigranı (mühürlü) · A/R paneli (mühürlü) · `PRO ▸` derinliği
- **KART → ODA büyümesi** (`KartGecisi.dc.html`): combo SIFIRLANMAZ, yükleme yok
- **VİTRİN + ÇEKMECE** (`Activity.dc.html` · `Cekmece.dc.html`)
- **Kısayol kuralı** (SPEC §3): derine inen her kısayol ara katmanları da yığar

Her aşama: derleme yeşil · 131/131 nöbet · doğrulanmış aletle test · **telefona kurulur ve ustaya sorulur.**

---

## DEĞİŞEN ÇALIŞMA KURALI (bu turun dersi)

1. **Aleti doğrulamadan ölçme.** Tekrarlanabilirlik kapısı geçilmeden hiçbir çıktı kanıt sayılmaz.
2. **"Buldum" demek yasak.** Yalnız "testler yeşil" ya da "usta doğruladı" denir.
3. **Telefona kurmayı kendini korumak için erteleme.** Ustanın parmağı en güvenilir alettir; çalışmıyorsa da erken öğrenilir.
4. **Çelişen iki ölçüm görülünce DUR.** Üçüncüyü çalıştırma; önce aleti onar.

## Değişmezler (SPEC §6)

Mühürlü kararlar düzeltilmez (verbatim EN başlıklar · A/R glifleri · NOT YET/DAY ONE · SIMULATED filigranı) · para etiği gevşetilmez · FACT sayılar kısaltılmaz · ZERO LAW · üç duyu · EV dashboard'laşmaz · MARKET yalnız Terminal'den.
