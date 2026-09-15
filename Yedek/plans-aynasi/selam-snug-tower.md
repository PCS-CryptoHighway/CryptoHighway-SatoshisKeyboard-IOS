# CryptoHighway — MONEY-IN GERÇEK DURUM ve KAPI PLANI (2026-09-04, v3)

> Oyuncu diliyle yazıldı. Her iddianın yanında "eminim / emin değilim" var. Süre tahmini yok (senin kuralın: pacing yapılmaz).
>
> ⚠ **Dosya adı uyarısı:** bu yol (`plans/selam-snug-tower.md`) karargâh hafızasında Temmuz'daki eski "Para-Kazanma Master Planı" adıyla kayıtlı. Bu belge ONUN devamı DEĞİL, bugünkü gerçek durumun fotoğrafı + kapı sırası. Karargâh oturumu isterse `fazlar/00-INDEKS.md`'ye kendisi işler — ben o indekse dokunmam.

---

## 0. TEK CÜMLE

**Para motoru kurulu; oyuncu yok.** Kazanmak için yeni sistem değil, sırayla dört kapı: **mağaza kapısı → lansman rafı → ilk skor tablosu → para-yakın kırıklar.** Reklam ve yeni fikirler para girdikten SONRA (senin demir kuralın: "launch'a kadar harcama yok — yalnız uyum + LFA + satın alma + gönderim").

---

## 1. SENİN İLK SORUNUN CEVABI — "bağımlılık numaraları" oyunda var mı?

İlk mesajımdaki her kaldıraç, oyunda ne durumda (kendi gözümle koddan/belgeden doğruladım):

| Kaldıraç | Oyunda | Not |
|---|---|---|
| Sezon bileti (battle pass) | ✅ VAR | Highway Pass: 50 gişe × 2 şerit; premium şerit $4.99, **P1X vermez** |
| Günlük ödül takvimi | ✅ VAR | Daily Return: 28 gün, hepsi önceden görünür (207 Gold + 5 scroll) |
| Streak / kayıp korkusu | ✅ VAR | Gün kaçırınca **DAY ONE**'a düşersin; 7 rozet; günlük P1X = streak × 1000 |
| Streak dondurma / telafi jetonu | ⛔ YASAK (senin hükmün) | "Pencere bir kez açılır — erteleme kolaylığı SATILAMAZ" |
| Görevler | ✅ VAR | DAILY OPS: 6 görev, GO tuşu + CLAIM |
| Turnuva / etkinlik | ✅ VAR | 3 etkinlik ACTIVE (3 Ağustos): trading cup, LFA turnuvası, çift-P1X hafta sonu |
| VIP statü | ✅ VAR | Ömürlük rütbe; ayrıcalık **yalnız kozmetik + aylık Gold**; güç satmak yapısal olarak imkânsız |
| İlk-alım paketi | ✅ VAR | First Step $0.99 (168 saat, hiç alışveriş yapmamışa) · Genesis Founder $4.99 (**bilerek pasif** — lansman kararı sende) |
| Abonelik merdiveni | ✅ VAR | $0.99 / $1.99 / $8.99 / $44.99 |
| Kişiye özel teklif rafı | ✅ VAR (dürüst hali) | Offers Rail; **üstü çizili fiyat söküldü**; aşırı harcayanı FRENLEYEN bayrak var |
| Kıtlık / FOMO | ✅ VAR (dürüst hali) | Gerçek pencereler: 168 s, 72 s, sezon bitişi, etkinlik saati |
| Cömert başlangıç → duvar | ✅ VAR | 3.000 P1X ile başlarsın; Onegetsu 1.000.000 P1X duvarı |
| Loot box / gacha | ⛔ YASAK | Tek şans mekaniği Forge: oran peşin yazılı + %100 garantili yol |
| Enerji / can duvarı | ⛔ YOK (bilerek) | Beceri oyununa uymaz |
| Pay-to-win | ⛔ YAPISAL İMKÂNSIZ | Skor çiğ dokunuş sayısı; item/abonelik/VIP çarpanı yok; "bu tahta satın alınamaz" |
| P1X satışı | ⛔ ÜÇ KATMANDA YASAK | Şema + çalışma zamanı kapısı + arayüz |
| Balina avı / özel yönetici | ⛔ KALICI YASAK | Tersine: aşırı-hız harcama bastırılır |
| A/B test + skor tablosu | ✅ VAR | analytics + experiment modülleri hazır |
| Sosyal baskı | ✅ VAR | Leaderboard + Orders (loncalar, haftalık Convergence; sohbet yok = ban-proof) |
| Hatırlatma bildirimi | ✅ VAR | Günlük ödül hatırlatıcısı + streak hatırlatıcısı |
| Ödüllü reklam | ❌ iOS'ta YOK | Yuva var, reklam ağı takılı değil (boş yuva); şalter kapalı. Android'de var ama Android hattı Nisan'dan beri ölü |
| Geri-dönüş (comeback) teklifi | ❓ emin değilim | Teklif motorunda var mı bakmadım |
| Arkadaş daveti | ❌ YOK | Para girdikten sonra düşünülür |
| Sosyal kanıt (yorum, sayı) | ❌ YOK | Gerçek oyuncu yok — lansmanla toplanır |

**Sonuç:** Listedeki meşru her şey var; yasak olanlar senin kendi kararlarınla yok. Motor tamam. Eksik olan **oyuncu ve ölçüm.**

---

## 2. GERÇEK DURUM (bugün, kendi gözümle)

**Eminim:**
- Apple'da 13 ürünün 13'ü **IN_REVIEW** (bugün salt-okur mutabakat scripti: "her ürün üç tarafta da var, Apple satabilir durumda"). Oyun mağazada **değil**, kapıcı bekletiyor. Sürüm 1.2 / build 246 incelemeye 17 Ağustos'ta gitmişti.
- Motor üç katmanda kurulu: sunucuda `season / daily-return / quest / store-offer / events / vip / analytics / experiment` modülleri (Temmuz'dan beri, canlı yollarıyla); iOS'ta Highway Pass, VIP Hub, Live Events, Daily Return, Offers Rail, Quest ekranları; hepsi "yama düğmesi" (sunucudan aç/kapa şalteri) arkasında; bilinmeyen şalter = kapalı sayılır.
- Reklam: iOS tarafında reklam ağı **takılı değil** (`StubRewardedAdLoader` hep "yok" der), şalter `ADS_ENABLED` kapalı. Açılışı senin adımın (AdMob hesabı).
- Demir kuralların: **para girmeden harcama yok** · **paraya yakınlık sırası** (Tier 1 satın alma hattı → Tier 4 cila) · **"MONEY IN, kurallara uygun, profesyonel" = sormadan profesyonel olanı seç** · imleç `PLAN.md`'de yaşar.
- Görsel devrim hattı (test sunucusu `CryptoHighwayIOS-gorsel`): Yama 1 hâlâ açık; hüküm "canlıdaki daha iyi"; tek vay = Terminal rakamları. **Kakofoni yasası** (an başına ≤1-2 olay) ve "vay = olay, doku cilası vay üretmez" yasaları var. Benim önceki plandaki "tören/juice hattı" fikirleri bu yasalara AYKIRIYDI — çöpe.

**Emin değilim (ölçemedim):**
- **Canlı sunucudaki şalterlerin BUGÜNKÜ hali.** Buradan ulaşabildiğim veritabanı antrenman kopyası (`localhost / chw-test-tmp`, şalter tablosu boş). Son doğrulanmış ölçüm 3 Ağustos: Daily · Quests · Season · VIP · Offers · Events · Orders **AÇIK**; Ads · Reforge Trial · TME **KAPALI**. Karargâh oturumunun canlı okuma yetkisi var (`read-phase-flags` ile tek komut).
- **Raftaki paketlerin "satışta" etiketi (çift karanlık: şalter + içerik).** Antrenman kopyasında Highway Pass premium paketleri ve Genesis `active=false`; 3 Ağustos canlı ölçümünde sezon-1 premium ve First Step `active=true`. Bugünkü canlı: ölçülmeli.
- Apple incelemesinin bugünkü satırı (onay mı, soru mu, red mi).

---

## 3. PARA KAPILARI — SIRAYLA (paraya yakınlık sırasıyla)

### KAPI 1 — Mağaza kapısı: Apple onayı *(Tier 2: para engeli)*
- **Neden ilk:** Oyuncu yoksa hiçbir motor para basmaz. Bugün tek gerçek darboğaz bu.
- **Yapılacak:** Karargâhın gönderim hattı zaten var (`READER_RUNBOOK` + `asc-*` araçları, `asc-app-status` ile durum okunur). İnceleme cevabı gelince: soru → cevap; red → gerekçe düzelt → yeniden gönder (`asc-resubmit`).
- **Sende:** App Store Connect'te inceleme mesajlarını takip etmek; Apple sorarsa demo hesap/gerekçe (runbook'ta hazır).
- **Bilinen inceleme mayınları (dokunma):** TP/SL ekranı ekran görüntüsüne girmez (arka uçta ölü); "gerçek para/yatırım/trader olursun" dili yasak; her fiyat yüzeyinde SIMULATED damgası.
- **Tamam:** Uygulama mağazada, ürünler "Approved".

### KAPI 2 — Lansman günü raf ayarı *(Tier 1: paranın tam üstü)*
- **Neden:** Şalter açık + içerik pasif = oyuncuda YOK. Lansman günü hangi rafın dolu olacağı **el kararı**.
- **Yapılacak (karargâh, canlı sunucuya salt-okur ölç → sonra sen karar ver):**
  1. `read-phase-flags` (canlı) → hangi şalter açık.
  2. İçerik etiketi: `SeasonDefinition` (aktif sezon + premium paket `active`), `PackDefinition` (First Step, Starter, Genesis), `LiveEvent` (3 etkinlik güncel mi), Offers (`starter_099`, `gold_best_rate`).
  3. Tek sayfalık **RAF TABLOSU** sana: satır satır "şalter / içerik / Apple durumu / öneri".
- **Benim önerim (profesyonel varsayılan; son söz sende):**
  - AÇIK: Daily · Quests · Season (+ sezon premium paketi satışta) · VIP · Offers (First Step) · Events · Orders.
  - **Genesis Founder ($4.99, ilk 10.000, 72 saat):** lansman hikâyesi için güçlü ve dürüst (gerçek sayaç). Önerim AÇIK — ama pasif tutulma gerekçesi 3 Ağustos'ta bilinçliydi; kararı sen ver.
  - KAPALI kalır: Ads (yuva boş) · Reforge Trial · TME (kablosuz) · v3-exchange (altı kusur mühürlü, karanlıkta kalmalı).
- **Tamam:** Raf tablosu onaylı, canlıda uygulanmış, bir oyuncu hesabıyla uçtan uca görülmüş (ekran kanıtı).

### KAPI 3 — Para-yakın kırıklar *(Tier 1)* — karargâh listesinde zaten var, sırasını bozmam
- **F20.8 aylık ÇİFT GRANT:** aboneye aylık ödülün iki kez ödenmesi riski → Gold enflasyonu + itibar. Lansmandan önce kapanmalı.
- **gold_tier2 uyumsuzluğu:** katalog "7.500 Gold" ↔ inceleme notu "5.000" — Apple'ın gördüğüyle oyunun verdiği tutmalı (inceleme kırmızı bayrağı + tüketici hukuku).
- **Ekonomi fasadı dışındaki 5 canlı çağrı** (külliyat K-16): para hareketi tek kapıdan geçmiyorsa sessiz para basma riski.
- **v3-exchange altı kusur:** karanlıkta; şalter açılmadan kapanmalı (zaten mühürlü, sözleşme testi var).
- **Tamam:** Karargâh karnesinde bu satırlar `İNMİŞ` (kanıt dosyasıyla).

### KAPI 4 — İlk skor tablosu: lansman sonrası 14 gün *(Tier 3)*
- **Neden:** Motor var ama **kaç kişi giriyor, kaçı ertesi gün dönüyor, kaçı ödüyor** bilinmiyor. Bilmeden ayar yapılmaz ("ölçmediysen bilmiyorsun").
- **Yapılacak:** Mevcut `analytics` modülü (`/analytics/kpi`) + Apple satış raporu ile beş sayı: günlük giren · ertesi gün dönen (D1) · 7. gün dönen (D7) · ödeyen oranı · oyuncu başı gelir. Karşılaştırma için sektör aralıkları: D1 %25 vasat / %35 iyi / %45 çok iyi; ödeyen %1 / %2-3 / %5.
- **Kural:** İlk 14 gün **yeni özellik YOK**, yalnız ayar (fiyat/ödül eğrisi sunucudan, A/B modülüyle). Bekçi sayılar: iade oranı (harcama pişmanlığı alarmı), Gold enflasyonu.
- **Tamam:** 5 sayı bir sayfada, senin elinde.

### KAPI 5 — Para girdikten sonra *(revenue-gated; şimdi DEĞİL)*
- **Ödüllü reklam:** senin adımın AdMob hesabı + reklam ağını iOS'a takmak; sunucu doğrulaması (SSV) hazır; şalter `ADS_ENABLED`. İlk gelir kanıtından sonra.
- **Geri-dönüş teklifi (comeback), arkadaş daveti, sosyal kanıt toplama** — sırasıyla, ölçüm gösterirse.
- **Android kararı** (Kuşak 3): hat ölü; ya diriltilir ya kapatılır.
- **Görsel devrim (kanca):** kendi hattında, kendi yasalarıyla (Yama 1 vay olana kadar). Para bağı: bağ → geri dönüş → sezon bileti yenileme.

---

## 4. SENDEN GEREKENLER (yalnız senin verebileceklerin)
1. Apple inceleme mesajlarını takip / cevap (Kapı 1).
2. **Raf tablosu el kararı** — özellikle Genesis lansmanda açık mı (Kapı 2).
3. İleride: AdMob hesabı (Kapı 5).

Bunların dışında bir şey sormam; "MONEY IN, kurallara uygun, profesyonel" standardıyla cevaplanan her seçimi kendim veririm.

---

## 5. BU OTURUMDA BENİM HATALARIM (deftere; tekrar olmasın)
- 12 ajanlı keşif oyunun yarısını görmedi (46 modül/67 model dedi; gerçek 61+/143); ben doğrulamadan "sıfırdan kuralım" planı yazdım — **var olanı yeniden inşa** etmeye kalktım.
- Tasarım ajanları "koda erişemedim" yazdı; ben bunu tek cümleyle geçtim ve planı "gerçek koda bağlı" diye sundum (sahte kesinlik).
- Projenin anayasasını (STRATEGIC_BRIEF, Doctrine, HUKUM-DEFTERI, demir kurallar) okumadan plan yazdım; "tören/juice" önerilerim kakofoni yasasına, "streak kilidi" önerim "pencere bir kez açılır" hükmüne, süre tahminlerim "pacing yapılmaz" kuralına aykırıydı.
- İlk ajanın "App Store'da canlı v1.0" iddiasını sorgulamadım; oyun incelemede.
- Kodcu diliyle durum bildirdim (K1 ihlali).

---

## EK — Kanıt izleri (ustalar için, kısa)
- Apple katalog: `npm run kapi:asc` (2026-09-04): 13/13 IN_REVIEW; yerel `pack:*` etiketleri antrenman DB'sinden.
- Şalter okuma: `npx tsx scripts/read-phase-flags.ts` → burada "ÖLÇÜLEMEDİ: FeatureFlag tablosu BOŞ" (DB = `localhost/chw-test-tmp`, `NODE_ENV=development`).
- 3 Ağustos canlı ölçümü: `CryptoHighwayIOS/STRATEGIC_BRIEF.md` §10.1–10.3.
- Motor modülleri: `CryptoHighwayServer/src/features/{season,daily-return,quest,store-offer,offer-engine,events,vip,analytics,experiment}`; iOS: `View/Main/HighwayPassView.swift`, `View/Main/VIP/VIPStatusView.swift`, `View/Main/LiveEventCalendarView.swift`, `ViewModel/{DailyReturn,QuestHome,OffersRail,FounderOffer}ViewModel.swift`, `Service/Ads/*`, `Service/{RemoteConfig,Experiment,Analytics}Manager.swift`.
- Kırıklar: `CryptoHighwayRaporlari/2026-08-27/00-KULLIYAT-ANA-RAPOR.md` §5 (Kuşak 0-3), `~/.claude/plans/PLAN.md` ⟶ İLERLE + İLK DALGA (F20.8, F11.14, F20.1, F18).
- Demir kurallar: sunucu memory `feedback_money_in.md`, `feedback_near_to_money.md`, `feedback_ilerle_rule.md`, `feedback_surekli_calis.md`; görsel stüdyo `HUKUM-DEFTERI.md` YASAKLAR/DOKUNULMAZLAR.
