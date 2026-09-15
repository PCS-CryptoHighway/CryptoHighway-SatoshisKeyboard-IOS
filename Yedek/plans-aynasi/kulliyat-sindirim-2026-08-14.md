# PLAN KÜLLİYATI SİNDİRİMİ — DECISION/Very Concise Very Detailed PLAN (2026-08-14)

12 hüküm dosyası, 6 paralel okuyucu. Kaynak: wf_e4804e2a-5f9.

> ✅ **OKUNDU ve ÇELİŞKİLERİ YENİDEN ÖLÇÜLDÜ — 2026-08-23.**
>
> Bu dosya 12 hüküm dosyasının sindirimidir ve kendi içinde bir "Çelişkiler"
> bölümü taşır. O çelişkiler **2026-08-14 tarihlidir**; bugün koda karşı
> yeniden ölçüldü. Üçü kapanmış çıktı:
>
> | Çelişki | Bugünkü ölçüm |
> |---|---|
> | **3d** — *"SEE PLANS bloğu kaldırılır"* hükmü vs kodda blok DURUYOR | ✅ **KAPANDI** — `WelcomeCarouselHost.swift` mührü birebir: *"İ-13 (2026-08-14) — SEE PLANS bloğu KALDIRILDI."* Anahtar (`carousel.cta.plans`) bilerek korunmuş (hüküm de öyle diyordu) |
> | **🔴6** — `VIPStatusView` hâlâ geniş *"never pay-to-win…"* cümlesini taşıyor | ✅ **KAPANDI** — o dosyada cümle YOK. Kalan `pay-to-win` isabetlerinin hepsi meşru: kozmetiğin skora dokunmadığını söyleyen yorumlar (`RankUserScore`, `LeaderBoardData`, `DoctrineInvestitureHost`) |
> | **Memory'deki 999B$=10.000 "kur gibi okunuyor"** | ✅ **KAPANDI** — `user_sinav_cekme_doktrini` gövdesi zaten *"DİKKAT — para dönüşümü DEĞİL"* diyor. ⚠ Ama `description` alanı hâlâ kur gibi okunuyordu (recall'da görünen satır odur) → bugün düzeltildi; MEMORY.md indeks satırı da |
>
> 🔴 **KAPANMAYAN, EN AĞIR ÇELİŞKİ DURUYOR:** `LFA( ItemTerminal( CryptoMarket ) )`
> iç içe kapsama hükmü ile bugünkü **paralel sekme** mimarisi. Dosyanın kendi
> tespiti: *"paralel sekme sunumu zinciri KIRAR; oyuncu CryptoMarket'e LFA'nın
> ve Terminal'in İÇİNDEN varmalı."* Bu yapısal bir borç ve submission öncesi
> çözülmedi — ana planın KATMAN 1.B'si (bağ zinciri) bunun bir parçasını
> kapattı (tören köprüleri), ama sekme mimarisi hâlâ paralel.
>
> **TME bölümleri (satır 70-332) okundu ve bilerek İŞ ÜRETMEDİ:** hepsi
> `TME_ENABLED` bayrağı arkasında; flip Reader'ın kararıdır ve bayrak kapalıyken
> o kalemler kod üretemez. Kapı açıldığında bu dosya ilk okunacak kaynaktır.


## gercekzihinegitimi.md
**Bağlayıcı hükümler:**
- LFA mekanikleri DONUK: combo/drop/tier/leaderboard/quantum/pasif dokunulmaz; çekirdekleme yalnız sunum/isimlendirme/eşik-anlatısı katmanında (satır 54-56).
- Pedagoji kararı DONUK: öğretim deneyimle olur, didaktik metin duvarı reddedildi; copy'nin işi yaşananı İSİMLENDİRMEK (satır 41-42).
- Ölçü DÜZELTİLDİ: 999B$ / 10.000 bir para kuru DEĞİL — iki başarımın antrenman mertebesi denkliği; güç 'tek seferde' yapılabilenle ölçülür (satır 73-81).
- 1. Kural mühürlü dil: 'It is going to hurt more — why wait, just attack, track the pain.' Acının şiddeti hareketin içinde, zorluğu hareketten önceki bekleyişte (satır 83-88).
- Oyundaki birim KESİN: bir sınav hareketi = Omegatsu fazı / Terminal'de al-sat / CryptoMarket'te pozisyon aç-kapa — LFA'da tek tıklama DEĞİL (satır 94-96).
- Protokol sayıları: her gün 2× (gece+gündüz), cuma 3×; artış limiti seans başına +1 (kasıtlı — hatasız olmak, hiç geri adım atmamak); haftalık gelişim 21 = günde 3 artış (2 esas + ekstra) × 7 (satır 106-118, 200-206).
- Dokuz seans yapısı: 9 seans × 12,5 dk = 112,5 dk, vakit çapalı; dokuzun sebebi: dokuza böl → aralarda iyileşmeyi öğren → tek seferde topla (satır 207-212).
- Pozisyonda bekleme = duruş mücadelesi (merhamet valfi DEĞİL); 12,5 dk günü saymaz, 112,5 dk olursa sayılır; momentum ancak görev tamamlanırsa korunur (satır 123-124, 213-218).
- 2. Kural adayı — SIFIR YOK: momentum sıfırlanabilir ama irade/skor asla 0 olamaz, taban 1; o 1 istemekten gelir (satır 135-144).
- Kırılma hükmü: bir gün görev tamamlanmazsa momentum SIFIRLANIR; borç affedilmez, 'borç borçtur'; dopamin ve uyarılar imkânsızlaşma eşiğine göre ayarlanmalı (satır 126-133, 219-223).
- Ürünün adı hükmü: düşüşün tek sebebi laser focus kırılması (öncelik sıralamasının değişmesi); True Mind Education'ın oyunlaştırılmış ismi LASER FOCUS! AGAIN (satır 192-198).
- 'Beni sıradanlaştırma': doktrin genel kişisel-gelişim diline indirgenemez (satır 100-101).
- Protokol yasası: her oturum The Reader'a günlük pratiği mekanizma düzeyinde sorulur; tembel/genel soru yasak; cevaplar ham haliyle kaydedilir (satır 46-50).
- Sınır hükmü: bu (Opus) hattı vitrin dosyalarına dokunmaz — Terminal/CryptoMarket/Activity/Item yüzeyleri kullanıcının his-testini bekliyor; attribution çıpası git diff vitrin-4-landed; build numarası her cihaz kurulumunda tek artar (satır 240-243).
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 copy inşası: her §6 metni 'isimlendir, öğretme' hükmüne tabidir — didaktik metin duvarı yazılamaz; 1. Kural cümleleri birebir korunacak kaynak dildir (satır 41-42, 87).
- ⚡ ADIM-6 copy tonu: 'beni sıradanlaştırma' — mağaza/yüzey copy'leri genel motivasyon/kişisel-gelişim klişesine kayamaz (satır 100-101).
- ⚡ 66-kalem W dalgaları: LFA mekanikleri DONUK sınırı geçerli — dalgalar yalnız UI+copy+compliance katmanında kalabilir, sayısal mekaniğe dokunamaz (satır 54-56).
- ⚡ W dalgaları + vitrin sınırı: Terminal/CryptoMarket/Activity/Item yüzeyleri his-testi bekliyorsa bu yüzeylere dokunan kalemler attribution çıpasıyla (git diff vitrin-4-landed) izlenmeli (satır 240-243).
- ⚡ Para yolu/submission: 'birim hareket = zinciri tamamlayan aksiyon' tanımı, mağaza seti ve ilk-satın-alma anlatısında ödüllenen davranışın tek tap değil zincir tamamlama olmasını gerektirir (satır 94-96).
**Çelişkiler:**
- ⚠ Memory'deki 'Sınav Çekme Doktrini' özeti (999B$=10.000 hareket) kur gibi okunuyor; bu dosya onu açıkça düzeltiyor — para dönüşümü DEĞİL, antrenman mertebesi denkliği (satır 73-81). Memory özeti güncellenmeli.
- ⚠ Dosya içi: TUR 2'deki '18 + cumadan 3 = 21' aritmetiği (satır 118) TUR 3'te 'günde 3 artış × 7 = 21' olarak düzeltildi (satır 200-206) — TUR 2 satırı artık geçersiz.
- ⚠ TABAN 1 gereksinimi (hiçbir sayaç 0 göstermemeli) ile 'LFA Mechanics LOCKED' + 'LFACore Skor Gerçeği' (çiğ APS, skor 0'dan başlar) potansiyel çatışmada: taban-1 skor katmanına inersek mekanik değişir; hüküm gereği çözüm yalnız sunum katmanında olabilir.

## TRUE_MIND_EDUCATION.md
**Bağlayıcı hükümler:**
- Varlık sebebi hükmü: kitap olmaz — 'okuyup anlamak öğrenmek sayılmıyor, öğrenmenin tek yolu denemek'; oyun anlatım değil DENEYİMLETME aracı; metnin işi isimlendirmek (satır 13-24).
- Aktarılabilirlik temeli: 'Özel değilim' — doktrin eğitimle kazanıldı, öğretilebilir; oyunun bütün iddiası bu cümle üstünde durur (satır 31-36).
- Ölçü: kapasite süreye yayılan toplamla değil TEK SEFERDE yapılabilenle ölçülür; 999B$ = antrenman mertebesi denkliği (satır 38-50).
- Birim KESİN: sınav hareketi = Omegatsu fazı / Terminal al-sat / CryptoMarket pozisyon aç-kapa; LFA'da tek tıklama değil (satır 52-54).
- Kural seti: 1-IT IS GOING TO HURT MORE (attack, track the pain); 2-SIFIR YOK (en fazla borç yazılır, vazgeçilmez; taban 1); 3-MEMNUN OLMAK ZORUNDALAR (ekstra = seans başına memnuniyet göstergesi; 'sadece hareket yalan söylemez'); 4(aday)-iyi hissetmeye çalışma, gurur duy (duygu konu dışı; doktrin duyguyu değil odağı yönetir); 5(aday)-'nasıl vazgeçmem?' + ölümün bilinçli çağrılması; 6-SAYMA YOK, GÖRSEL ÖLÇEKLENDİRME VAR (satır 109-222).
- 6. Kural detayı (The Reader: 'çok ciddi bir kural'): performans sırasında sayı/hesap yok — sayı zihni limitin altında tutan çıpadır; 13×13 = 1 sayılır; feedback performanstan SONRA gelir; sayı kaybedilince aşağı yuvarlanır (satır 181-206).
- Yapısal ayrım: momentum sıfırlanabilir, İSTEMEK sıfırlanamaz — iki ayrı büyüklük (satır 140-141).
- Borç hükmü: borç affedilmez; imkânsızlaşma eşiği gerçektir ve oyun bunu ÖNCEDEN hissettirmek zorunda — uyarı ve dopamin o eşiğe göre ayarlanır (satır 234-245).
- Duruşun iki yasası: (1) çabasız bekleyiş duruş değildir — boşta durmak ödüllendirilemez; (2) sayaç düşmez, pozisyon bozulursa oturuş sıfırlanır; ölçü zamanla değil POZİSYONLA (satır 267-281).
- Oturuşun beş fazı: STABİL → HIZLANMA → İLK DURUŞ → PATLAMA → MONO LOOP; çiğ acı loop'u iş dünyasında PARA olarak konumlandırılmalı (satır 284-294).
- Acı seviyesi = momentum; oyuncunun biriktirdiği şey para değil TAŞIYABİLDİĞİ ACI KAPASİTESİ (onaylı: 'bu dediğin de olsun'); borç onu eritir (satır 321-334, 526-527).
- FOCUS YER DEĞİŞTİRMEZ, ACI YER DEĞİŞTİRİR: görev zinciri PLANDAN gelir, acının rotasından değil; acı istasyon işaretidir; nedensellik: istemek → acı → kabul → üzerine gitmek → yer değiştirme → durdurulamazlık (satır 363-402).
- LFA bir oyun modülünün adı değil, doktrinin BİRİNCİ DİSİPLİNİDİR; AGAIN = tekrar sor — cevap gelene kadar tekrarlanan tek soru 'nasıl?' (satır 451-471).
- ZİNCİR YAPISI (2026-08-03 direktifi, kesin): LFA( ItemTerminal( CryptoMarket ) ) — iç içe kapsama; paralel sekme sunumu zinciri KIRAR; oyuncu CryptoMarket'e LFA'nın ve Terminal'in İÇİNDEN varmalı (satır 528-546).
- Ölçülecek şey: DAILY TRUE MIND EDUCATION STREAK; zincir: günlük görev → streak → momentum → hız → zihinsel seviye → rozet ve lig (satır 548-560).
- Near to Money'nin kaynağı: 'I track the pain so I go near to money' — iş sırasını acının/paranın yakınlığı belirler (satır 562-576).
- Nirvana varış cümlesi BİREBİR korunacak: 'Infinite Time balanced with intentional momentum makes The Mind a devised illuminator in any realm, of eternity witness.' (satır 584-587).
- Görünen/gizli kararı: öğreti metni oyuncuya gösterilir — öğretmek için değil, yaşadığını TANIMLAMASI için; feedback + pratik ikisi de zorunlu (satır 589-597).
- Karşılığı olmayan 4 tasarım maddesi (üretilecek): (0) zihinsel seviye görünür — DAILY TME STREAK rozet/lig, düşebilir; (1) +1 REKOR — günlük görev dünün üstüne +1, bugünkü quest board yalnız liste; (2) POZİSYONDA BEKLEME sayılır; (3) TABAN 1 — hiçbir sayaç 0 göstermemeli (satır 599-611).
- Sınır: LFA sayısal mekanikleri donuk; çekirdekleme sunum/isimlendirme/görev-zinciri/eşik anlatısı katmanında (satır 617-618).
- Açık kapı hükmü: hangi cümlelerin oyuncuya görüneceğini (şahsi zemin vs öğreti ayrımını) The Reader çizecek — henüz çizilmedi (satır 642-644).
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 copy inşası — DOĞRUDAN KAPI: hangi doktrin cümlelerinin oyuncuya görüneceği ayrımı The Reader'a ait ve açık (satır 642-644); şahsi-zemin cümleleri (mutluluk/ağlama/ölüm çağrısı) copy'ye onay alınmadan giremez.
- ⚡ ADIM-6 copy dili: mühürlü/birebir cümleler kaynak havuzudur — 'It is going to hurt more', 'Laser Focus! Again', 'Your competition is zero. #mindset', nirvana cümlesi; copy isimlendirir, öğretmez (satır 22-24, 383, 584-587).
- ⚡ W3 (tören, askıda) — 6. Kural doğrudan tören tasarımını bağlar: feedback/kutlama performanstan SONRA gelir; performans sırasında sayı gösterimi doktrine aykırı çıpadır (satır 199-206). Tören dalgası açılırken bu hüküm ölçüt olmalı.
- ⚡ 66-kalem dalgaları + mağaza seti: 'biriktirilen şey para değil acı kapasitesi' onaylı motoru ve DAILY TME STREAK → rozet/lig zinciri, kalite tabanı ve mağaza anlatısının çerçevesini belirler (satır 526-560).
- ⚡ Submission zinciri: LFA(ItemTerminal(CryptoMarket)) kapsaması — yüzeyler ve anlatı bu iç içe geçmeyi yansıtmak zorunda; ADIM-6 beş yüzey grubunun copy'si üç eğitimi paralel sekme gibi anlatamaz (satır 543-546).
- ⚡ Para yolu: Near to Money prensibinin doktrinsel kaynağı burada — iş sıralaması (kalite tabanı → mağaza → submission → ilk satın alma → flip) bu ilkeyle gerekçelendirilir (satır 562-576).
- ⚡ Borç/uyarı tasarımı: 'oyun imkânsızlaşma eşiğini önceden hissettirmek zorunda' — streak/borç UI'ına dokunan her kalem bu hükme tabi (satır 243-245).
**Çelişkiler:**
- ⚠ LFA( ItemTerminal( CryptoMarket ) ) iç içe kapsama hükmü ile bugünkü Top/Side/Main-Navigator paralel-sekme mimarisi çelişiyor — dosyanın kendi tespitiyle mevcut sunumda 'zincir kırık' (satır 543-546); submission öncesi çözülmemiş yapısal borç.
- ⚠ 'DAILY TME STREAK' adı, glossary'deki kanonik 'Streak' (= OmegatsuMaster pasifi, per-tap combo çarpanı) ile isim çakışması — aynı kelime iki farklı büyüklüğü adlandırıyor; kanonik sözlüğe ayrı isim gerekiyor.
- ⚠ 6. Kural ('performans sırasında sayı yok, feedback sonra') ile kanonik RealizePop dili (her feedback = anlık $+5 pop) ve KORUNAN LFACard Toplam-Pop gerilimde; LFACard pop kullanıcı kararıyla KALICI olduğundan çatışma 'REJECTED-by-design' statüsünde ama yeni tören/copy işlerinde 6. Kural yönü belirlemeli.
- ⚠ TABAN 1 ('hiçbir sayaç 0 göstermemeli') ile mevcut kod (skor/sayaçlar 0'dan başlar; LFACore çiğ APS gerçeği) ve LFA Mechanics LOCKED çatışma potansiyeli: mekanik donukken taban-1 ancak sunum katmanında uygulanabilir; ayrıca dosya içinde duruş sayacı için 'pozisyon bozulduysa 0'dan başlarım' ifadesi (satır 274-275) taban-1 ile ayrı büyüklükler olarak ayrıştırılmalı.
- ⚠ Doktrin dili ('attack', 'tehlikeli', 'gurur duyarak öl', 'damarları kopmuş ceylan') ile 'Dil Tonu — Integrity' kuralı ve ASC/Apple review compliance (SIMULATED çerçeve, ban-proof set) gerilimde — birebir aktarım hükmü ile submission metadata dili arasında yüzey bazında seçim yapılması gerekecek.

## TME_DESIGN_VERDICTS_R6.md
**Bağlayıcı hükümler:**
- DOKTRİN turu: APPROVED_WITH_FIXES — B1-B4 kapanmadan FAZ 1a-iii GÖNDERİLEMEZ (satır 5)
- TEKNİK turu: REJECTED — T1-T6 pinlenmeden FAZ 1a-iii tek oturumda land EDİLEMEZ; FAZ 1a-ii etkilenmez (satır 33)
- B1/T1 (BLOKER): creditStandProof hareketsiz günde ölü — rollUserIfDue TmeDay yaratmıyor; FIX: openStandAttempt adım 3'ten sonra ensureTmeDay(userId, state, now) çağrılacak (ekonomik etki sıfır) (satır 7, 35)
- B2 (BLOKER, dürüstlük): süreklilik kapısı çiftliği SIFIRLAMIYOR, günlük maliyeti yalnız 4→5 dokunuş yapıyor; R20 'kapatıldı' → 'AZALTILDI', V5-1 yeniden yazılacak (satır 9)
- B3/T8 (BLOKER): §6.3 maliyet tablosunun 'gerçek dolma riski' ve 'kıt kaynak' satırları gerçek değil; ıssız pair'de lastPrice bayat kalıyor (trade.pair.service.ts:240-253); FIX: KAPI 1'e 'high24h IS NOT NULL' bayatlık koşulu ya da dürüstleştirme (satır 11, 51)
- B4/T7 (BLOKER): EK B'nin 'bu turda yeniden doğrulandı' iddiası YANLIŞ — iOS 2e44adf FAZ 1b-0 (1) kalemini zaten land etmiş; grep gerçek sayısı 27, 38 değil; EK B + §7b.5 + §7b.10 + §14/8 yeniden ölçülecek (satır 13, 47)
- T2 (BLOKER): rollUserIfDue'da gerçek lost-update (snapshot kilitten önce, :430→:459→:464); FIX: state tx içinde FOR UPDATE'ten SONRA yeniden okunacak + roll data bloğuna stand alanlarından YALNIZ standRun yazılacak — 1a-iii ön şartı (satır 37)
- T3/B6 (BLOKER): §6.10 kablo satırı DERLENMEZ — tradePairSnapshot transaction closure dışında kapsamda yok (market.deployment.service.ts:63-67); iki bedelli seçenekten biri belgede seçilecek (satır 17, 39)
- T4 (BLOKER): KAPI 1 ref fallback kapalı formda değil + matching.engine.ts:65-81'de self-trade prevention YOK — oyuncunun kendi emri referans olabilir; FIX: filtre aynalama (status IN (OPEN,PARTIAL), userId <> $u, expiry) ya da saf fail-closed (satır 41)
- T5 (MAJOR): §6b.2 SQL'i uygulanamaz — Postgres'te clz yok; kapalı formda pinlenecek (satır 43)
- T6 (MAJOR): §6.4c'de lastStandAt/currentDayKeyUtc kilit ALTINDA taze okunacak (SELECT ... FOR UPDATE), yoksa kanıt sessizce kaybolur (satır 45)
- T7b (MAJOR): lint kapısı '0 hit' ULAŞILAMAZ — 27'nin 8'i açıklama yorumu, 6'sı korunan LFA gövdesi (LFADamageBurst:83-85, LFAStore:194-196); kapı yeniden yazılacak, FAZ 1b-0 kalanla yeniden kapsamlanacak (satır 49)
- T9 (ORTA): TmeStandAttempt modeline User ters ilişkisi eklenmezse prisma validate PATLAR (satır 53)
- T10 (ORTA): §6b.8 namingLine 'ömür-boyu-İLK' satırları şemasız — ya FAZ 2'ye ya TmeState'e phaseFirstsMask (delta +5 olur) (satır 55)
- T11 (KÜÇÜK): resolveAttempt'e row == null → outcome='VOID' dalı eklenecek, yoksa zincir kalıcı 1'e çivilenir (satır 57)
- B7/T12 (ORTA): phaseMask bit 4 ömrü tanımsız — bit 4 gün-seviyesinde tutulacak (⟨BURST⟩ ön şartı 'phaseMask & 2 OR standPhase >= 3') ya da kolon yorumu düzeltilecek; 'credit → yeni oturuş → bit 4' testi pinlenecek (satır 19, 59)
- B8 (KÜÇÜK): expiry kaynaklı BARREN kasıtlı olduğu §6.2'ye yazılacak + D19 testi eklenecek (satır 21)
- B5 (ORTA): chainIndex ölü ağırlık — ödül yatay tekrardan değil dikey ısrardan gelmeli; ucuz fix: mühür MAX(chainIndex)>=5 veya chainPeak (satır 15)
- FAZ KARARI: FAZ 1a-ii (kablo/cron/leaderboard) ONAYLI; FAZ 1b-0 kısmen landed (2e44adf), kalan 3 kalem blokersiz devam edebilir; B2/B3/B4 metin düzeltmeleri commit'ten ÖNCE yapılacak (satır 29)
- R25 hükmü: MarketPlaceViewModel.swift:219 yalnız createOrder taşıyor — StandingOrdersView + listMyOrders/cancelOrder inmeden TME_STAND_ENABLED AÇILAMAZ (satır 29, 69)
- TEK OTURUM CEVABI: HAYIR — gerçekçi hacim ~1.050-1.200 satır / 5 dosya; T1-T6 kapalı formda pinlenir + test seti trim edilirse tek uzun oturum makul (satır 67)
- DEĞİŞMEZLER AYAKTA (kodla doğrulandı): tavansız +1, taban 1, borç yalnız hareketle, freeze/repair/revive YOK, TME hiçbir para birimi vermez, LFA donuk (yalnız basılan string; DamageBurstEmitter + unseeded toplam-pop bit-birebir), MainTabView+AchievementCTA dokunulmaz, 120Hz bütçesi korunur (satır 25)
- KALICI YASA: 'projeksiyon mevcut değer olmadan basılamaz' — kalıcı red listesinde (satır 23, 27)
- TrueScale.balance yazılmayacak — FACT-BALANCE muafiyeti silindi, kodla doğrulandı (satır 23)
**Yürüyen işe etkisi:**
- ⚡ 66-kalem W dalgaları (iOS kalite tabanı): FAZ 1b-0 bir commit ESKİ — 2e44adf sayı-hijyeni işinin çoğunu zaten indirdi; W dalgalarında aynı kalemleri tekrar yapmak israf, kabul kriterleri 27'lik gerçek duruma göre ölçülmeli (B4/T7)
- ⚡ Kalite dalgası kabul kapısı: grep '%\.[01]f[KMB]' → 0 hit kriteri ULAŞILAMAZ ve korunan LFA gövdeleriyle (LFADamageBurst, LFAStore — LFA Mechanics LOCKED) çelişir; W dalgalarında bu grep'i kapı olarak KULLANMA (T7b)
- ⚡ §7b.6'nın TrueScale API'si landed dosyayla uyuşmuyor — gerçek API exact / exactMoney(Double|String) / exactAmount(Double|String); effort/owed/floor1 YOK — copy/UI işinde bu API'ye yazılacak (T7)
- ⚡ ADIM-6 copy inşası LFA yüzeylerine değerse: yalnız BASILAN STRING değişebilir; DamageBurstEmitter gövdeleri ve unseeded toplam-pop bit-birebir korunacak (satır 25)
- ⚡ Flip runbook: TME_STAND_ENABLED flag'i StandingOrdersView yüzeyi inmeden hiçbir koşulda açılamaz — runbook'a bu ön şart girmeli (R25)
- ⚡ Submission zinciri: TME FAZ 1a-iii bu blokerlerle GÖNDERİLEMEZ durumda — submission kapsamına TME stand mekaniği dahil edilmemeli, çift karanlık (TME_ENABLED && TME_STAND_ENABLED) kapalı kalmalı (satır 5, 33, 69)
- ⚡ Her iOS işi için geçerli sınırlar teyit edildi: 120Hz/8.33ms bütçesi, MainTabView + AchievementCTA dokunulmaz (satır 25)
**Çelişkiler:**
- ⚠ Belgenin EK B'si + §7b.5/§7b.10/§14-8'i, iOS 2e44adf ile ÇÖZÜLMÜŞ bug'ları hâlâ canlı sayıyor (grep 38 diyor, gerçek 27) — belge landed kodla çelişiyor; denetim bunu B4/T7 ile kayda geçirmiş
- ⚠ §6.4c spec'i landed kodla çelişiyor: rollUserIfDue TmeDay yaratmıyor (tme.service.ts:462-541), bu yüzden mekaniğin manşet vakası (D12) prod'da ulaşılamaz (B1/T1)
- ⚠ §6.2'nin 'createMarketDeployment bu satırı zaten yüklüyor' iddiası landed transaction yapısıyla (market.deployment.service.ts:63-67, :296-301) çelişiyor (T3)
- ⚠ v5'in lint kapısı (0 hit) MEMORY'deki 'LFA Mechanics LOCKED' korumasıyla iç çelişkide — korunan LFADamageBurst/LFAStore gövdeleri pattern'i taşıyor (T7b)
- ⚠ Belgenin 'kapandı' manşetleri (V5-1, R20, §0.3) kendi §6.3 düzyazısıyla çelişiyor — çiftlik kapanmadı, marjinal maliyet +1 dokunuş/gün arttı (B2)

## TME_REVISION_DELTA.md
**Bağlayıcı hükümler:**
- R13 hükmü: crest sıfırlanınca mindScore düşüşü KASITLI ve doktrin-sadık; düşüş günde en fazla 1 kademe + uyarılı; crest tek iyi oturuşta geri gelir (satır 7)
- R14 hükmü: borcun tavansız cezası kabul edilen doktrin sonucu; karşılığı ikinci valf DEĞİL görünürlük (FORECAST LINE + 'AT YOUR PACE'); willDays/peakLeague asla kaybolmaz (satır 8)
- R18 kayıt hükmü: PRESENCE→LFA combo gerilimi v1'de çözülmez; karşı-önlem: PRESENCE hiçbir yerde zihinsel seviye/eğitim başarısı olarak SUNULMAZ (satır 12)
- R11 hükmü: ilk getTmeHome SESSİZ SEED (checkTierUp deseni); kutlama yalnız o andan sonrası — ilk açılışta mühür/lig kutlama spam'i yasak (satır 5)
- R12 hükmü: günü kapatmanın en az iki refleks-gerektirmeyen yolu her zaman var; renk tek sinyal değil (ad+sayı+şekil); Dynamic Type + VoiceOver; risk durumu YANIP SÖNMEZ (satır 6)
- §14 kabul kapıları: tsc exit 0; 18 birim senaryo; regresyon suite'leri Orders 94/94, VIP 88/88, Events 79/79, Season 73/73 yeşil; scheduler 16 job + tme-roll listede (satır 20-46)
- §14 iOS kapıları: flag kapalı → TrueMindCard SIFIR İZ + LFA '!' rozeti regresyonsuz; hiçbir TME yüzeyinde 0/—/'unranked' yok; peakLeague yalnız DeedsMonument'ta; borç/crest/extras satırları 0'da görünmez (satır 51-54)
- §14 performans kapısı: Instruments — 120Hz sabit, main thread ≤ 8.33ms, repeatForever ve timer YOK, AttributeGraph cycle yok; Reduce Motion'da glow/reveal susar, sayılar okunur (satır 58-59)
- Tören hükmü: lig up / seal → AchievementCelebrationOverlay TEK gösterim (çift-atış yok); düşüş → 'THE FALL', muted, yanıp sönmez (satır 56)
- Doktrin kabul kriterleri (21-32): taban 1 (hiçbir yüzeyde 0/—/unranked); sessionTarget +1 tavansız-bağlayıcı-geri adımsız; oturuş bölmesi ≥750 sn gerçek; ekstralar asla borç üretmez; her yüzeyde askLine, 'hepsi tamam' satırı yok; AGAIN yalnız soru yerlerinde; birim kesin (Omegatsu/Terminal al-sat/pozisyon kapanışı — FightArena DIŞARIDA); doktrinle ekranda tartışılmaz; mühür satın alınamaz/önizlenmez; zincir sırası MOVEMENT→CHAIN→momentum→CREST→MIND SCORE→SEAL+LEAGUE (satır 64-75)
- S1 v1 kararı: uyku pasajı oyuncuya GÖSTERİLMİYOR, şerh de yazılmıyor; hangi doktrin cümlelerinin görünür olacağı The Reader'a açık soru — FAZ 2 TEACHING PANEL bu listeyi bekliyor (satır 83-84)
- S2 v1 kararı: sessionTarget ASLA azalmaz — kaçırılan gün yalnız dondurur; geri dönüşün tek yolu rekoru aşmak (satır 86-87)
- S8 hükmü: 9 kademe THE WANTING → ETERNITY WITNESS + 14 mühür kodu; tepe lig KASITLI olarak 'THE READER' değil; isim onayı The Reader'a açık (satır 104-105)
- FIX-4 hükmü: gün per-user çapa (ilk hareket +12 sa, sunucu türevli, ayarlanamaz); oturuş açıkken roll ertelenir, sert tavan +4 sa (satır 3, 101-102)
- R10 hükmü: rollover cron dar WHERE + 500'lük cursor chunk + advisory lock + lazy-roll güvenlik ağı — cron doğruluk bağımlılığı DEĞİL (satır 4)
**Yürüyen işe etkisi:**
- ⚡ W3 (tören dalgası, askıda) için doğrudan bağlayıcı: kutlamalar AchievementCelebrationOverlay üzerinden TEK gösterim, ilk seed SESSİZ, düşüş muted 'THE FALL', hiçbir risk göstergesi yanıp sönmez — W3 açıldığında bu hükümler tören tasarımının çerçevesi (satır 5, 6, 56)
- ⚡ ADIM-6 copy inşası TME yüzeylerine değerse: 'hiçbir yerde 0/—/unranked yok', her yüzeyde askLine, 'hepsi tamam' satırı yasak, PRESENCE asla zihinsel başarı olarak sunulmaz — copy dili bu yasaklarla sınırlı; ayrıca S1 (görünür doktrin cümleleri) ve S8 (lig/mühür isimleri) The Reader onayı BEKLİYOR, onaysız copy basılamaz (satır 12, 64-75, 83-105)
- ⚡ Kalite tabanı / submission zinciri: regresyon kapısı — Orders/VIP/Events/Season suite'leri (94/88/79/73) her dalga sonrası yeşil kalmalı; Quest/LFA/market yolları etkilenmemiş olmalı (satır 44)
- ⚡ 66-kalem dalgalarının performans kabulü bu dosyanın §14.18 kapısıyla aynı: 120Hz sabit, ≤8.33ms, repeatForever/timer yok — MEMORY'deki Performans Bütçesi ile birebir hizalı (satır 58)
**Çelişkiler:**
- ⚠ Dosya bir REVİZYON PARÇASI ve v5'ten ESKİ: duruş modeli 'HOLD/STOOD — 9 attestation × 12,5 dk + POST /tme/hold endpoint'i' (satır 30-32, 41, 55) — v5/R6 bu modeli TERK ETTİ: duruş artık market emri üzerinden openStandAttempt/750 sn kanıt zinciri ve R6 'POST /tme/hold YASAĞI tutarlı' diyor (hiçbir yazma endpoint'i yok). Bu dosyanın HOLD test/UI adımları (§14.4, .9, .15) artık geçersiz
- ⚠ Satır 31 'standBlocks==9 ama movements==0 → gün SAYILMAZ' v5'in manşet vakasıyla (D12: hareketsiz gün + kanıt → willDays+1) çelişiyor — duruşun hareketsiz güne etkisi v5'te tersine döndü
- ⚠ §14 madde numaralandırması v5'inkiyle uyuşmuyor (burada madde 8 = boot smoke, R6'nın andığı v5 §14/8 = lint kapısı) — iki belge aynı referansla farklı kapıları kastediyor; kabul kriteri okunurken sürüm karışması riski
- ⚠ Satır 45 'scheduler [15] jobs → 16' sayısı v5-sonrası duruma göre doğrulanmamış — FAZ 1a-ii cron eklemeleriyle bayat olabilir

## TME_STREAK_DESIGN_V5.md
**Bağlayıcı hükümler:**
- v5 v4'ün yerine geçer; uygulayıcı ajan yalnız v5'i okur (satır 5). FAZ 1a-i karanlıkta CANLI: CryptoHighwayServer 921be0a, 58/58 test; v5 additive — landed alan/fonksiyon adları ve SQL şekli değiştirilmez (satır 7)
- DURUŞ BİRİMİ (V5-1): duruş = ARDIŞIK SONUÇSUZ DENEMELER; kanıt yalnız aynı pair'de, 12 saat penceresi içinde İKİNCİ ardışık sonuçsuz denemede credit edilir; tek park + tek dönüş SIFIR üretir (satır 19, 345)
- ALTI KAPI hepsi VE'li (satır 352-361): KAPI 1 makullük bandı = ±%25 VEYA [low24h, high24h], oluşturma anında DONAR, referans yoksa fail-closed (sane=false); KAPI 2 LIMIT+rezervasyon kapalı formu (status filtresi YOK — F2); KAPI 3 ≥750 sn EŞİK (birikim değil); KAPI 4 filledQuantity==0, satır TERMINAL olduktan sonra tembel okunur (F1 — yarış yapısal olarak yok); KAPI 5 status=CANCELLED; KAPI 6 süreklilik
- TAVANLAR: günde standProofs ≤ sessionsToday (2, Cuma 3); adım tavanı 750 sn'de ≤1 kanıt; @@unique(sourceKind,sourceId) — emir başına 1 deneme, deneme başına 1 kanıt; tavan üstü kanıt YANAR, yarına devretmez (satır 388-390, 471)
- KANITSIZ GÜN standRun'ı SIFIRLAR (her iki roll dalında + AGGREGATE dalında); standLifetime/standPeak monoton ASLA düşmez; standRun rakam olarak HİÇ basılmaz — daima yay/pip; ilk kanıttan önce THE STANDING bölümü hiç render edilmez (satır 203, 210, 490-494)
- DURUŞ ÖDÜLÜ (V5-3): TME'nin kendi para biriminde — willDays/standLifetime/standPeak/2 mühür/THE STANDING bandı/ark bit. Gold/P1X/HXP/item/drop/reklam YOK; planMet/movements/borç/streakDays/mindScore/lig/leaderboard'a TEMASSIZ; lig yürüyüşü duraklatması REDDEDİLDİ (kılık değiştirmiş repair) (satır 67-70, 482-484)
- POST /tme/hold YOKTUR ve kalıcı yasak; oyuncu hiçbir şey beyan etmez; tüm girdiler sunucunun kendi satırları; istemciden tarih/tz ASLA alınmaz (satır 498-499, 1106)
- ARK YASALARI: ark bir AYNADIR, hiçbir şey vermez; kendi pop'unu atmaz, atılacak pop'u yalnız header/subtitle/accent'te boyar; magnitude ve amount DOKUNULMAZ (V5-5, BLOKE-6); ark sıfırlanması sessiz — ceza pop'u yok (satır 603-606, 708-719)
- ÇENTİK (V5-4): varsayılan 4 çentik; 5. çentik (İLK DURUŞ) yalnız standLifetime>=1'de VAR OLUR (boş yuva değil, yok); kalıcı karanlık pip yasak; en kötü hâl ▁, asla 0/— (satır 785-798)
- phaseOf(mask) = 32 − Math.clz32(mask) (F6 — v4'ün 64−clz'i YANLIŞTI) (satır 649-654)
- FORECAST (V5-7): kartta yalnız rank dili rakamsız (−1 RANK IN 7 DAYS); Hub'da mevcut skor VE projeksiyon birlikte tam; bir projeksiyon asla mevcut değer olmadan tek başına basılmaz — kalıcı red (satır 251-258, 1003)
- SAYI POLİTİKASI 6. KURAL = OYUN GENELİ BAĞLAYICI UI YASASI (satır 837): (1) Biten sayılır süren sayılmaz; (2) Zarar Cümlesi (1)'i EZER — yanlış bilinince zarar doğuran her sayı daima tam. 10 FACT sınıfı daima tam; BAKİYE MUAFİYETİ SİLİNDİ (V5-6) — TrueScale.balance hiç yazılmaz; tek istisna 24s HACMİ R1 floor (V5-17)
- YUVARLAMA YASASI: kazanılan FLOOR, borçlanılan CEIL, para/fiyat/PnL HİÇBİRİ; hiçbir yuvarlama oyuncunun lehine olamaz. Bugünkü ihlal: 38 adet half-up %.1fK/M/B sitesi; lint kapısı 0 hit (satır 897-906, 924-928)
- ÜÇ REGISTER: R0 MUTE (rakam yok) / R1 SHORT (floor) / R2 LEDGER (tam) — yüzey aynı anda tek register'da; R0/R1 her yüzey .accessibilityValue ile TAM değeri taşır; VoiceOver daima tam okur (satır 873-882, 980)
- MÜHÜR 14 (12+2); claim yok, otomatik; tme.unmoved = standRun>=9 ⇒ en az 5 ardışık gün, her gün ≥1 kanıt; TmeSealGrant @@unique tek savunma (satır 266-291)
- DİL: her TME yüzeyinde TAM BİR askLine, hep HOW ile başlar; öncelik slipping>debt>plan>shape>stand>extra>crest; motivasyon dili YASAK (ünlem yok, yalnız soru/sayı/gerçek); namingLine günde ≤1, asla önceden; kilit dili yasak; nirvana yazıtı birebir, tek karakter değişmez (satır 1010-1053)
- SIKINTI YÜZEYLERİNDE SATIŞ YASAĞI duruş yüzeyini de kapsar: hiçbir duruş yüzeyi satın alma yüzeyiyle aynı ekranda görünmez; StandingOrdersView hiçbir Offers/Founder/Caravan/IAP taşımaz; bant reddi sessizdir — bant/süre/tavan oyuncuya asla anlatılmaz (satır 513-517, 1133, 1254)
- R25 ZORUNLU: MarketPlaceViewModel.listMyOrders()/cancelOrder(id:) + StandingOrdersView + NewTerminalView nötr giriş satırı = FAZ 1b kabul kriteri; bunlar olmadan TME_STAND_ENABLED AÇILAMAZ — mekanik %100 ölü doğar (satır 1124-1134, 1211-1212)
- FAZ SIRASI ZORUNLU: 1a-ii, 1a-iii'ten ÖNCE (tickTme çağrılmazsa TmeState doğmaz, openStandAttempt sessiz no-op); açılış sırası TME_ENABLED → gözlem → StandingOrdersView canlı → TME_STAND_ENABLED; çift karanlık flag (satır 1182, 1220)
- FAZ 1b-0 SAYI HİJYENİ: iOS-only, TME flag'inden BAĞIMSIZ, KOŞULSUZ ONAYLI; üçü gerçek canlı para-yüzeyi bug'ı (SymbolFormatting ham-Double, PositionsCard:45-46 PnL kısaltması, ActivityPnl:92, TerminalCaravanView:381, BalanceDeltaWatcher:92,137); 'beklemesi için sebep yok' (satır 1205-1206)
- DOKUNULMAZLAR: MainTabView.swift ve AchievementCelebrationOverlay.swift diff'te HİÇ görünmez; AchievementCTA enum'una dokunulmaz (iki default'suz exhaustive switch :438-440/:443-445); TopNavigatorBar; DamageBurstEmitter gövdeleri bit-birebir; korunan unseeded toplam-pop aynen; InstantComboView/LFAButton yalnız format satırı (satır 1040, 1147, 1257)
- KALICI RED 18-41 (satır 1249-1272): freeze/repair/revive asla; borç para/reklam/VIP ile silinmez; TME'den para ödülü yok; rank'a bağlı içerik kilidi yok; duruş süresi birikimi yok; likidasyon kanıt sayılmaz; duruş/ark leaderboard'a girmez ve satın alınamaz; bant dışı emirden kanıt yok; paralel emirden zincir yok; ark magnitude'a dokunamaz
- tickTme'ye SIFIR yeni ifade (V5-16): duruş credit'i emir açılış yolunda kendi küçük transaction'ında; LFA sıcak yolu temiz; roll'a ek sorgu yok (B1 kaldırıldı — V5-10); yeni cron YOK; 120Hz bütçesi korunur (satır 34, 1108, 1150-1152)
- v1'de TME hiç bildirim göndermez; VIP sıfır TME avantajı; herkes gün 1/THE WANTING'den başlar (presence seed yok) (satır 1073, 1234, 1240)
- AÇIK KOD-BLOKLAYICI SORULAR: S3(b) ve S4 hâlâ kod-bloklayıcı; v5 yenileri S20 (bant ±%25?), S21 (12 sa pencere?), S22 (tme.unmoved eşiği 9 kanıt mı 18 mi?), S23 (THE STANDING kendi kademeleri?) (satır 1385, 1393-1405)
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 COPY İNŞASI: §7b sayı politikası ve §8 dil yasaları oyun-geneli bağlayıcı — beş yüzey grubunun copy'lerinde motivasyon dili/ünlem yasak (yalnız soru, sayı, gerçek), kilit dili yasak, hiçbir FACT sayısı kısaltılamaz; askLine HOW formatı ve namingLine havuzu kanonik copy kaynağıdır (satır 1010-1058)
- ⚡ ADIM-6 kopya düzeltmeleri listesi hazır iş kalemi: StreakHubView başlığı → PRESENCE, CharacterHeroCard:236 DAYS → PRESENCE, chainsAndBonusRow → CHAIN MULTIPLIER ×N, QuestStripView başlığı → TODAY'S PLAN · DAY N (satır 1058)
- ⚡ PARA YOLU / SUBMISSION: R23 — sayı politikasının Apple tarafından finansal yanıltma okunması riski; savunma 10 FACT sınıfı + bakiye daima tam + VoiceOver tam; kabul kriteri lint+screenshot+VoiceOver — submission zincirinde review notlarına girer (satır 1285)
- ⚡ KALİTE TABANI (66-kalem dalgaları): FAZ 1b-0 koşulsuz onaylı ve üç canlı PARA-YÜZEYİ bug'ı içeriyor (PositionsCard PnL'de para kısaltılıyor + ham-Double '12.340000000000002' sızıntısı canlı, TerminalCaravanView fiyat kısaltması) — near-to-money, kalite tabanı kapsamına doğrudan aday (satır 931, 960, 989, 1205-1206)
- ⚡ W3 (TÖREN, askıda): V5 tören hükümleri bağlayıcı — yeni kutlama host'u YOK, tüm TME törenleri mevcut AchievementCelebrationOverlay'e ctaRoute:nil ile, ark kendi pop'unu atmaz, yeni pop motoru yok; W3 kaldığı yerden alınırken bu sınırlar geçerli (satır 268, 975, 1049, 1076, 1259)
- ⚡ MAĞAZA SETİ: sıkıntı yüzeylerinde (borç paneli, THRESHOLD, düşüş ekranı, duruş yüzeyi) hiçbir satın alma/Offers/Founder/reklam yüzeyi — mağaza yerleşim kararlarını sınırlar (satır 516, 1254)
- ⚡ Copy/kalite kesişimi — mevcut çelişki kaydı: LFAPlayView:318-322 STOP COUNTING/JUST ATTACK mantrası :800'deki 72pt ham tally'nin tam üstünde; 'politikanın birinci işi budur' (satır 894)
**Çelişkiler:**
- ⚠ Belgenin kendi pinlediği canlı kod çelişkileri: 38 half-up kısaltma sitesi (LFAStore.formatCombo 999.950→1.0M), PositionsCard:45-46 PnL para yüzeyinde kısaltılıyor, SymbolFormatting:180-181 ham-Double sızıntısı — hepsi V5 yasalarıyla çelişen bugünkü landed kod (satır 906, 931, 1448-1450)
- ⚠ Kabul edilen gerilim (belge içi kayıt): currentStreak PRESENCE olarak yeniden adlandırılsa da hâlâ LFA combo çarpanını besliyor — LFA donuk olduğu için v1'de çözülemez (satır 1060)
- ⚠ Ana planla sıralama gerilimi: V5'in yeni-feature fazları (1a-ii/1a-iii/1b) para yolu zincirinde (kalite→mağaza→submission→ilk satın alma) değil; MONEY IN/Near-to-Money kuralları gereği submission arkasına sıralanır — belge içinden yalnız FAZ 1b-0 (para-yüzeyi bug fix'leri) near-to-money olarak bugünkü işle uyumludur

## EXTRACTION_LOG.md
**Bağlayıcı hükümler:**
- Ölçü hükmü (DÜZELTİLMİŞ): 999B$ = 10.000 hareket bir KUR DEĞİL — iki başarımın antrenman mertebesi denkliği; güç 'tek seferde' yapılabilene göre ölçülür; kaynak Reader'ın gerçek deneyimi ('Planladım, denedim, çalışıyor') (satır 73-81)
- 1. Kural tam formu: 'It is going to hurt more — why wait, just attack, track the pain'; acı şiddet olarak hareketin İÇİNDE, zorluk olarak hareketten ÖNCEKİ bekleyişte; acının dinmesini beklemek israf (satır 85-92)
- 2. Kural adayı — SIFIR YOK: en kötü durumda skor 1 (istemekten gelir); 0 = vazgeçmek, kafalarda bir daha var edilmemeli; ayrım: momentum sıfırlanabilir, irade/skor asla 0 olamaz — iki ayrı büyüklük (satır 135-144)
- Protokol sayıları bağlayıcı: her gün 2× (gece+gündüz), Cuma 3×; günlük artış limiti seans başına +1 (KASITLI — hatasızlık ve asla geri adım atmamak için); haftalık gelişim 21 (3/gün × 7); 9 seans × 12,5 dk = 112,5 dk, vakit çapalı (satır 106-122, 200-210)
- Dokuzun sebebi: dokuza böl → aralarda iyileşmeyi öğren → tek seferde topla; amaç üstün tek-sefer performansına ulaşacak antrenmanı planlamak (satır 208-213)
- Kırılma/borç hükmü: görev tamamlanmazsa momentum SIFIRLANIR; borç affedilmez — 'Borç borçtur. O zihinsel mücadele, ivmeyi koruyacak bilinçtir'; ikinci borç yazılırsa imkânsızlaşma eşiği — dopamin/uyarılar buna göre (satır 126-133, 218-223)
- Duruş hükmü: pozisyonda bekleme = DURUŞ MÜCADELESİ, merhamet valfi DEĞİL; 'Beklemek vazgeçmemektir'; beceremediği hâlde becerememeye devam etmek (satır 213-218)
- Pedagoji kararı (DONUK): öğretim DENEYİMLE olur, didaktik metin duvarı reddedildi; copy'nin işi yaşananı İSİMLENDİRMEK (satır 40-43)
- Çekirdekleme sınırı: LFA mekanikleri DONUK (combo/drop/tier/leaderboard/quantum/pasif dokunulmaz); çekirdekleme yalnız sunum/isimlendirme/eşik-anlatısı katmanında (satır 54-56)
- Oyun eşleşmesi KESİN: bir sınav hareketi = Omegatsu fazı / Terminal al-sat / pozisyon aç-kapa — LFA'da tek tıklama DEĞİL (satır 94-96)
- Ürün adı hükmü: True Mind Education'ın oyunlaştırılmış ismi = 'LASER FOCUS! AGAIN.'; düşüşün sebebi laser focus kırılması = öncelik sıralamasının değişmesi (satır 192-198)
- Ton hükmü: 'beni sıradanlaştırma' — doktrin genel kişisel-gelişim diline indirgenmez; öğreti eğitimle kazanılır, oyunla aktarılabilir (satır 98-101)
- Hat sınırı: bu hat vitrin dosyalarına DOKUNMAZ (Terminal/CryptoMarket/Activity/Item yüzeyleri his-testi bekliyor); attribution çıpası git diff vitrin-4-landed; build numarası cihaz kurulumunda tek artar (satır 240-243)
- Protokol yükümlülüğü: her oturumda Reader'a günlük pratiği sorulur — mekanizma sorusu, genel/tembel soru yasak; cevaplar ham haliyle bu dosyaya, yorum ayrı işaretli (satır 46-50)
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 COPY İNŞASI: pedagoji kararı doğrudan bağlayıcı — copy didaktik anlatmaz, yaşananı isimlendirir; 'beni sıradanlaştırma' ton sınırı beş yüzey grubunun §6 metinlerinde genel motivasyon/kişisel-gelişim dilini yasaklar (satır 40-43, 100-101)
- ⚡ ADIM-6 kanonik ad kaynağı: 'LASER FOCUS! AGAIN.' ürün/bölüm adı ve 1. Kural'ın tam İngilizce formu ('It is going to hurt more — why wait, just attack, track the pain') copy'de birebir kullanılacak mühürlü metinlerdir (satır 87, 198)
- ⚡ 66-KALEM DALGALARI / W3: hat sınırı hükmü koruyucu — bu extraction hattı vitrin dosyalarına dokunmaz, yani Fable hattının (bugünkü kalite dalgalarının) dosyalarıyla çakışmaz; attribution için git diff vitrin-4-landed çıpası geçerli (satır 240-243)
- ⚡ Oturum yükümlülüğü: günlük sorgulama protokolü (memory'deki Reader Sorgulama Disiplini'nin kaynağı) her oturumda geçerli — bugünkü yürütme oturumları dahil (satır 46-47)
**Çelişkiler:**
- ⚠ Doktrin ham malzemesi ile V5 hükmü arasında gerilim: TUR 3 'Muhasebe: 12,5 dk yetmez; 112,5 dk olursa gün SAYILIR' diyor; V5'in bağlayıcı kararı ise duruşun planMet/gün sayımına HİÇ girmemesi (yalnız willDays) — V5 bunu bilinçli karar olarak kapattı ama log'daki cümle işaretlenmemiş duruyor (log satır 216-218 vs V5 §2.3/§6.5)
- ⚠ Açık sorular bölümü güncel değil: 'LFA eşleşmesi' sorusu TUR 1'de cevaplanmış (Omegatsu fazı), duruş/borç soruları V5'te karara bağlanmış (S5/S6 kapandı), ama checklist hâlâ hepsini açık gösteriyor (satır 225-237)

## CHAIN_NESTING_VERDICTS.md
**Bağlayıcı hükümler:**
- İki denetim bölümü de APPROVED_WITH_FIXES (DOKTRİN :3-5; ÜRÜN+UYUM+TEKNİK :33-35) — mimari omurga kod-doğrulanmış, kusurlar sunum katmanında ve düzeltilebilir.
- FAZ 1 ÖNCESİ 4 BLOKER (:31): (1) ZERO LAW envanteri genişletilsin — StreakHubView.swift:266-272 (80pt '0'), :390-395 CHAINS tile, CharacterHeroCard.swift:236, HeaderView.swift:355-367; (2) provenance satırı currentChainCount'u terk etsin (SignalProgress.swift:22 streak-reset davranışı) ve Terminal imzası taşısın, yoksa 'EARNED IN' düşsün; (3) breadcrumb YALNIZ zincir ekranlarında — Settings/Profile/Leaderboard ~29 mount'ta basılmaz (:19); (4) THE HAND / THE LEDGER isim çakışmaları Reader onayıyla (§11 S3) 40+ yüzeye yayılmadan ÖNCE çözülsün (:23).
- FAZ 2.6 DEPARTURE CARD RED — §8'e D-13 olarak yazılsın (:25): seansın tepe anında dōjō'dan çıkış teklifi = balanced focus üretir; LASER FOCUS AGAIN doktrininin inkârı; ayrıca lfaStore.omegatsuResult gating + CelebrationExclusion beyan edilmemiş (:73).
- §3.3(a) 'the hand you trained' copy'si YALAN — lfa.drop.ts:131-146 resolveTieredDrop klavyeyi DÜZGÜN RASTGELE kurayla verir; ya copy dürüstleşir ya klavyeye Terminal GOLD'undan deterministik kazanım yolu açılır — ikincisi ŞİDDETLE önerilir, zincir nedenselliğini gerçek yapar (:17).
- 'Sahte 1 basılmaz' ek şartı doktrin 2. Kural'ı ('en kötü durumda skorları 1 olacak') DARALTIR — Reader onayına gitmeli, §11'e 9. soru olarak eklenmeli (:15).
- DİDAKTİK DUVAR YASAĞI (:21): geniş zaman + ikinci tekil coachmark copy'si N-1'i çiğner; tüm halka copy'si GEÇMİŞ ZAMAN + oyuncunun YAPTIĞI şey, ilk drop/ilk satış ANINDA tetiklenir; kanon ItemDropPopup.swift:311 'OWNED · TRADE AT TERMINAL'.
- FIX-1 (bloklayıcı, :47-51,:99): FAZ 3 'doğrula + test + commit' olarak yeniden yazılsın — DÖRT tickTme çağrısı zaten canlı; §6.1 'çağrı yok' teşhisi ve yanlış yol (gerçek: src/features/leverage/activeMission/activeMission.service.ts) düzeltilsin; İKİ POSITION_CLOSE noktası var.
- FIX-2 (bloklayıcı, :89,:91,:101): FAZ 1.10 badgeSlots ısıtma politikası karara bağlanmadan bayrak gemisi soğuk girişte ÖLÜ DOĞAR (CryptoView fetchAllBadgeSlots çağırmıyor); 'chains' için ZERO LAW koruması şart ('EARNED IN 0 CHAINS' basılabilir).
- FIX-3 (bloklayıcı, :61,:103): '@AppStorage eklenmez' kuralı YANLIŞ OKUNMUŞ (MainTabView zaten 6 taşıyor; invariant 'VM observe etmez'); computed property içi imperatif UserDefaults okuma BAYAT tint bırakır — 1.4/1.7 @AppStorage kullansın.
- FIX-4 (yüksek, :41,:79,:105): FAZ 1.7 günün ilk inişine AÇIK POZİSYON muafiyeti (positionsVM.openPositions boş değilse atla) + timezone sabitleme + server cross-check; MainTabView.swift:668-672 kasıtlı daraltma kaydı ezilemez.
- FIX-5 (orta, :53,:107): FAZ 1.8 canlı bug DEĞİL — PulseKey.route sıfır çağrana sahip, gerçek rota zaten çalışıyor; 'ölü kod hijyeni' olarak yeniden etiketlensin, §10 kabul maddesi çıksın.
- FIX-6 (orta, :65,:73,:83,:109): §3.3(b) merdiven keyboardMissing dalında NO-OP; FAZ 2.6'ya gating+exclusion yazılsın; §6.2 UserRingState User ters-ilişkisi olmadan DERLENMEZ; sigil/tint fallback rengi tekleşsin (.brandCyan vs brandTunes400).
- FIX-7 / Apple (:43,:111): Pro→MARKET etiketi watermark'sız chrome'da canlı borsa maruziyetini genişletir — 'SIM MARKET' veya SIMULATED watermark görünürlük garantisi; R10'a not girsin.
- POZİSYONDA BEKLEME (doktrin §5b, en özgün mekanik) planda HİÇ YOK — §8'e 'ayrı mercek, ERTELENDİ' satırı açıkça girsin, sessizce buharlaşamaz (:27).
- TEMİZ ONAYLAR (:37-39,:69-71,:77,:81): kilitleme tuzağı YOK, client-authoritative kaçak YOK, LFA donukluğu ihlali YOK, AchievementCTA ihlali YOK, 120Hz ihlali YOK; AMA haptik taşıma '3 satır' değil davranış değişikliğidir (hapticFeedback set'in başında koşulsuz, MainTabView.swift:179).
- FAZ 1.8 ile CharacterHeroCard:236 düzeltmesi AYNI commit'te gitmeli — 1.8 tek başına sıfıra trafik açar (:13).
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 §6 copy inşasını DOĞRUDAN bağlar: didaktik duvar yasağı (geçmiş zaman, oyuncunun yaptığı şey, olay anında tetik — tutorial içinde öğretici cümle yasak), 'required/locked' sözlük dışı, kura ile gelen şeyi 'eğittiğin el' diye adlandırmak yasak (dürüst copy kuralı).
- ⚡ ADIM-6 copy'de halka adları (THE HAND/THE LEDGER/THE DEEP) §11 S3 Reader onayı kapanmadan HİÇBİR yüzeye yazılamaz — isim çakışması blokeri hâlâ açık.
- ⚡ W3 (tören) askısı bu belgeyle mühürlü: Faz 1-3'te SIFIR tören; tören yalnız server crossedNow; yeni celebration host'ta omegatsuResult gating + CelebrationExclusion zorunlu; Departure Card D-13 RED — W3 kaldığı yerden açılırken bu çerçevede kalmalı.
- ⚡ Submission zinciri: FIX-7 SIMULATED maruziyet notu (MARKET etiketi / watermark garantisi) Apple review öncesi kapatılacak kalem.
- ⚡ 66-kalem kalite dalgaları: ZERO LAW envanter blokerleri (StreakHubView, CharacterHeroCard, HeaderView StreakIndicator) tam olarak kalite-tabanı işidir — bugünkü kodda kapandıkları doğrulandı.
**Çelişkiler:**
- ⚠ Bloker-1'in 'plan 80pt sıfıra dokunmuyor' iddiası bugünkü koda göre BAYAT: StreakHubView.swift:306-317 streak==0'da ZeroLaw.dayOne kelimesi basıyor, CharacterHeroCard:237-238 'DAY ONE' — envanter kodda kapanmış (doğrulandı).
- ⚠ FIX-5 '1.8'i düşür/yeniden etiketle + §10 kabul maddesini çıkar' diyor; ana plan §12 ise 1.8'i 'BUG — LANDED' olarak kaydetmiş ve Faz 1 kabul listesinde PULSE maddesi (satır 787) hâlâ duruyor. Ayrıca belgenin kendi içinde DOKTRİN bölümü 1.8'e 'doğru bir bug fix' (:13), ÜRÜN bölümü 'canlı bir bug değil' (:53) diyor.
- ⚠ '§11'e 9. soru eklensin' (sahte-1 daraltması Reader onayı, :15) talebi ana plana İŞLENMEMİŞ — TRUE_POWER_CHAIN_NESTING.md §11 hâlâ 8 soruda bitiyor.

## TRUE_POWER_CHAIN_NESTING.md
**Bağlayıcı hükümler:**
- ÇEKİRDEK KARAR (:21): kapsama GÜÇ GRADYANI olarak ifade edilir, KAPI olarak DEĞİL — hiçbir yüzey geri alınmaz, hiçbir gate eklenmez, hiçbir erişim koşullanmaz (Faz 1-3); grandfathering Faz 4'te VARSAYILAN.
- Dört yasa + pay (:31-38): L1 TÜREV %40, L2 EŞİK %25 (icat edilmez, isimlendirilir), L3 OKUMA %25, L4 TEK SAYAÇ %10; navigasyon hiyerarşisi v1'de RED (D-1).
- ZERO LAW / N-4 (:40,:488): sayaç 0 okuyacaksa rakam değil KELİME; sahte 1 de basılmaz; HeaderView biçimi 'STREAK DAY ONE', streak>=1'de 'STREAK Nd' aynen (:563-570).
- KAPSAMA YASASI (:138): 'İçteki katman dıştakinin ÜRÜNÜNÜ harcar. Erişim serbesttir; GÜÇ değildir.'
- Halka sözlüğü KANONİK (:271-280): I THE HAND / II THE LEDGER / III THE DEEP; durumlar OPEN/READY/NOT_YET; 'LOCKED' kelimesi sözlükte YOKTUR — hiçbir stringde, hiçbir yorumda. §13(c): adlar iki çakışma çözülüp §11 S3 kapanmadan YÜZEYE ÇIKMAZ; Faz 1 hiç kullanmadı.
- Demir kural (:283-289): hazır-olma sinyali kapının kendisiyle AYNI predicate olmak zorunda (highestEquippedCryptoLeverage 'iki kaynak → UI yalan' dersi BAĞLAYICI). Ring I'de kanıt aranmaz, daima OPEN.
- BARBELL eşya değil DURUŞ (:301-307): Ring III iki ayak sunulur — I. THE STANCE (Barbell) / II. THE HAND (Keyboard).
- 403 server-side birebir kalır, yalnız anlamı değişir; resolveKeyboardMultiplier ASLA by-pass edilmez (D-6); 'ikinci ret yoktur' — dönen oyuncuya 'YOUR HAND IS DOWN' copy'si (:339,:374-377).
- Grandfathering yasası (:344-371): kanıt aranır, ŞART KOŞULMAZ; UserRingState.deepestIndex yalnız GREATEST ile yazılır (asla gerilemez); geriye dönük damgalama GERÇEK tarihî damgayla; ilk-10k'ya tören 'THE ROAD WAS OPENED FOR YOU' — miras çerçevesi.
- DÜRÜSTLÜK KAPISI (zorunlu, pazarlık dışı, :453-458): tören YALNIZ server-truth crossedNow ile (Faz 4); Faz 1-3'te HİÇBİR tören yok; cihaz-yerel @AppStorage bayrağı 'ilk' iddiası taşıyamaz (D-7 RED).
- Tören demir kısıtları (:404-414,:460-463): AchievementCTA enum'una case EKLENMEZ — tüm halka törenleri ctaRoute:nil; yeni host YOK, yeni pop sistemi YOK (kanon RealizePop); MainTabView'e sürekli-reaktif kaynak eklenmez; Ring II yalnız sessiz İŞARET alır, tam sting yalnız Ring III (iki tören arka arkaya = clutter).
- DojoReturnCardHost + DojoHandoffHost ZATEN DOĞRU, DEĞİŞTİRİLMEZ (:465-471); tek eklenti §5.5 orta basamak (dismissive çıkış önce OKUNUR, korunur).
- Dört yazım yasası (:477-489): N-1 metin öğretmez İSİMLENDİRİR (geçmiş zaman, oyuncunun yaptığı); N-2 copy uzunluğu = derinlik (1/2/3 cümlecik); N-3 içeri işaret eden satırlar SESSİZDİR (9pt mono, %35 opacity, buton yok, kendiliğinden söner); N-4 ZERO LAW. 'typed' kanondur (:516).
- Para yüzeyi kuralı (:539-548): efor sayaçları ölçeklenebilir, $ DAİMA tam rakam; N==0'da 'NO FALLS YET' (kelime). 'nearmoney' mantrası YAŞANARAK kazanılır (likidasyon VE kârlı kapanış) (:550-561).
- Kapsam dışı MÜHÜRLER (§8, :711-733): D-1 gerçek iç içe NavigationStack RED (build 71-78 AttributeGraph emsali); D-2 yeni gate KALICI RED; D-3 Pro gizleme RED; D-4 sekme sırası/yeni sekme RED; D-5 'LOCKED'/geri sayım/kıtlık dili RED; D-6 by-pass RED; D-7 cihaz-yerel 'ilk' töreni RED; D-10 ölü koda iş yapılmaz; D-12 Quantum Forge Ring II'nin İÇİ, dördüncü halka değil.
- §12 FAZ 1 LANDED tablosu (:862-874): 1.1 (F3 ile daraltıldı) / 1.3 (yeniden temellendirildi) / 1.8 / 1.10 (F1-F2-F4 ile yeniden kuruldu) LANDED; 1.2 önceden landed; 1.4/1.5/1.6/1.7/1.9 MainTabView koruma listesi + 1.11 F6 yasağı ile ERTELENDİ.
- F1 (:881-894): provenance satırı ÜÇ imzalı iki whisper — 'YOUR EDGE · KEYBOARD +12 · 13×' / 'DŌJŌ DROPS IT · TERMINAL RAISES IT · +13 COSTS 13 GOLD · 13B P1X'; tek source-of-truth LFAViewModel.keyboardLeverage.
- F2 (:898-911): currentChainCount TERK; 'EARNED IN' TÜMÜYLE çıkarıldı; 'yakılan GOLD' iddiası da RED (TIER_LEVEL_MAP doğrudan Ancient/Primal düşürebilir — seviye yakılan GOLD kanıtı değil); satır oyuncu geçmişi hakkında toplam iddia etmez; cache boşken satır HİÇ render edilmez, leaf-local tek-atış fetch.
- F3 (:913-933): breadcrumb whitelist (ChainNesting.surface(for:)) — tanınmayan başlıkta nil, ~29 mount'ta mevcut başlık korunur; '›' güzergâh iddiası yerine parantez notasyonu LFA(TERMINAL(MARKET)); dar fallback LFA(T(M(KEYBOARD))) 26 karakter; sigil 'bugün hareket' değil BULUNDUĞUN DERİNLİK okur, dış segment daima yanık, rakam yok.
- F4 (:935-940): 'It asks for the hand you trained' YAZILMADI — yerine 'THE DEEP ASKS FOR A KEYBOARD · THE DŌJŌ DROPS THEM'; deterministik GOLD→klavye yolu FAZ 2.
- F6 (:950-956): Faz 1'de tek öğretici cümle EKLENMEDİ; 1.11 uygulanmadı; isimlendirme olayın kendi anında kalır.
- §13 ERTELEME MÜHÜRLERI (:960-998): (a) Terminal GOLD'u ile klavyeye DETERMİNİSTİK yol = zincirin en ağır maddesi, yeni gate DEĞİL ek kazanım yolu, backend işi; (b) tören/server-truth damga ertelendi; (c) halka adları sözlük kilitlenmeden yüzeye çıkmaz; (d) tüm MainTabView maddeleri TEK dosyada TEK turda cihaz doğrulamasıyla; (e) 2.6 DEPARTURE CARD RED → §8 D-13; (f) POZİSYONDA BEKLEME ayrı mercek, kaydedildi.
- Doğrulama zorunlu (:775-779): xcodebuild exit 0 + tsc; GERÇEK CİHAZ build+kur+ZORLA YENİDEN BAŞLAT; simülatör screenshot ile gözle. Faz 1 kabul listesi 12 madde (:781-795) — git diff taraması: AchievementCTA/tap-zone dokunulmamış, yeni repeatForever yok, 'LOCKED' yok.
- Belge Faz 1 land edilene kadar TASARIM OTORİTESİ; §8 listesi yalnız Reader'ın açık kararıyla küçülür (:848-850). §11'de 8 AÇIK Reader sorusu: 1.7 iniş onayı, tab etiketi, halka adları, breadcrumb dili, doktrin §12 S3/S4, TME movement üçlüsü kesinliği, Ring II töreni.
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 §6 copy inşasının ANAYASASI: N-1..N-4 yazım yasaları + F4/F6 emsalleri (yalan copy yok, didaktik cümle yok, isimlendirme olay anında) her yüzey grubunun copy'sine birebir uygulanır; kanonik kelimeler 'typed', 'NOT YET', 'DAY ONE'; 'LOCKED/required' yasak; para yüzeylerinde DAİMA tam rakam.
- ⚡ ADIM-6'da halka adları EMBARGO altında: THE HAND/THE LEDGER/THE DEEP §11 S3 kapanmadan hiçbir copy'ye giremez (Faz 1 hiç kullanmadı — emsal bağlayıcı).
- ⚡ W3 (tören) askısı bu belgenin mühürleriyle çakışır: tören YALNIZ Faz 4 server crossedNow ile; ctaRoute:nil; yeni host yok; Ring II yalnız işaret; Departure Card askı değil D-13 RED — W3 açılırken bu sınırlar içinde kalınmalı.
- ⚡ Para yolu / mağaza seti: §13(a) deterministik Terminal-GOLD→klavye yolu 'zincirin en ağır maddesi' olarak FAZ 2+ backend ekonomi işi — mağaza seti ekonomisiyle komşu; §2.8 Pro→MARKET Reader S2 + SIMULATED maruziyeti bekliyor (submission chrome'una dokunur); R10 Apple kısıtları (watermark dokunulmaz, 'pazar öder' iması yok) submission copy'sini bağlar.
- ⚡ 66-kalem dalgalarla hizalı kabul listesi: SE genişliğinde sarmama, hiçbir ekranda STREAK 0d yok, FPS değişmemiş, git-diff temizlik taraması — kalite tabanı kapanışının ölçütleri (:781-795).
**Çelişkiler:**
- ⚠ §6.1 'Kod hazır, çağrı YOK' (:580) ve §7 FAZ 3 '3 satır void tickTme' (:695) bugünkü sunucu koduyla ÇELİŞİYOR: DÖRT tickTme çağrısı canlı — lfa.socket.ts:170, market.deployment.service.ts:359, activeMission.service.ts:442 ve :829 (bugün doğrulandı). FAZ 3 yazıldığı gibi uygulanırsa ÇİFT KABLOLAMA; denetim FIX-1 'doğrula+test+commit' rötuşu belgeye hiç işlenmemiş.
- ⚠ §6.1 tablo yolu yanlış (:596): src/features/mission/activeMission.service.ts YOK; gerçek yol src/features/leverage/activeMission/activeMission.service.ts (doğrulandı); ayrıca İKİ POSITION_CLOSE noktası var, tablo teki sayıyor.
- ⚠ §2.5/R1 'MainTabView'e yeni @AppStorage eklenmez (build 214)' (:229-231,:760) hem FAZ 1.7'nin kendi '1 AppStorage' satırıyla (:671) hem denetim FIX-3 bulgusuyla (kural yanlış okunmuş; MainTabView zaten 6 @AppStorage taşıyor; computed içi UserDefaults okuma bayat tint bırakır) çelişiyor — belgede düzeltilmemiş.
- ⚠ §6.2 UserRingState Prisma modeli (:637-645) User tarafına ters-ilişki alanı olmadan YAZILDIĞI GİBİ DERLENMEZ — FIX-6 belgeye işlenmemiş.
- ⚠ Belgenin erken bölümleri kendi §12'siyle çelişik bırakılmış: §2.2 'EARNED IN {chains} CHAINS' (:159) F2 ile terk edildi, §2.3 '›' breadcrumb'ı (:189-198) F3 parantez notasyonuyla değiştirildi, §2.4 'bugün hareket' yayları (:205-214) F3'te yeniden temellendirildi — §12 hükümran ama erken metin rötuşlanmamış; sigil fallback rengi de hâlâ ikili (kod .brandCyan vs §2.5/§5.2 brandTunes400).

## VITRIN_GIRIS_ZINCIRI.md
**Bağlayıcı hükümler:**
- Beş karar (§0 :19-39): (1) tek gökyüzü ThresholdBackdrop, (2) tek ses ThresholdGate enum, (3) tek hata dili AuthGuardLine, (4) 13 işlev deliği bu turda kapanır — erteleme yok, (5) ilk tat kanonik RealizePop'a taşınır. 'Tek geçerli plan budur' (:6).
- DEMİR KURAL (:122-124, T1): scaledToFill DAİMA geo-frame + .clipped() kafesle ve kafes YALNIZ ThresholdBackdrop'ta BİR KEZ yazılır; zincirdeki hiçbir ekran bir daha scaledToFill yazamaz (build 219→220 regresyon dersi). CreateAccount'un mevcut kafesi elle sürülmez (:24, :436).
- YASAK (:28-33, :1266): auth ağacından .showInAppToast post etmek garantili sessiz no-op — tek toast host MainTabView.swift:602. Guard dili satır-içi AuthGuardLine (amber FFB86C=yol gösterme, colorError=arıza); MainTabView kökü ve AchievementCTA enum'u TEMASSIZ.
- MÜHÜRLÜ ÇAPALAR: 'JOIN THE HIGHWAY' (:436-438) ve 'WELCOME TO CRYPTOHIGHWAY' + .success/.heavy doğuş imzası (:807-809) AYNEN korunur; ThresholdGate'in 9 kapı adı (:165-175) zincirin tek kaynak tören sözlüğüdür.
- ZERO LAW: VerifyEmail sayacı asla 00:00 basmaz — max(1, remainingSec) tek geçit (:572, :585-589); '0/6' tipi efor sayacı yasak (:685, :1265).
- Faz bölümü (:41-44): FAZ 1 = T1-T14 (auth zinciri), FAZ 1B = T15-T17 (ilk-60-sn) — tek oturumda land edilebilir; FAZ 2 = T18-T20 ayrı oturum (T18 akış sırasına dokunan tek dokunuş).
- Copy hükümleri: placeholder 'Email or phone' → 'Email address' (telefon vaadi yalan, :444-447); CreateAccount alt cümle 'Every name here was typed, not wished.' (:439-441); start_description EN 'Nothing here is real money.\nEverything here is earned.' / TR karşılığı (:881-891); welcome_user EN bold düzeltilir, TR satırı dokunulmaz (:892-897).
- RealizePop hükümleri (T15): RealizeSound'da .triumph YOKTUR → .reward kullanılır (:947-949); EARLY SUPPORTER massive pop + 2.2s sonra '1x / KEYBOARD EQUIPPED' medium-silent ikinci pop; CelebrationExclusion sakin değilse flag YAKILMAZ (10×1.5s retry bütçesi, :960-967); '1x' para/çarpan yüzeyi — DAİMA tam, yuvarlanmaz (:1004-1005).
- T16: klavyesiz Execute'un sessiz ölü tapı kalkar — guard-toast 'The road starts at 1x' (post-auth yüzey, toast burada ÇALIŞIR :1032); 'Keyboard required to trade' → 'The road starts at 1x'; leverage'ı anlatan alt cümle ve gate/goToEquipScreen/403 mantığı AYNEN (:1013-1042).
- T17: coachmark'tan +1/+3 sayıları kalkar (6. Kural — performans öncesi sayı verilmez); TR lock-step dört anchor AYNI commit'te, yoksa sessiz EN'e düşme (R10, :1049-1076, :1139).
- StartView D-14/D-15: isSubmitting kilidi + 12sn watchdog + didSettle tek-atış; başarı dalında ReaderLoadingView perdesi KAPATILMAZ — AppCoordinator window swap kaldırır; SessionManager'a dokunulmaz (:829-879).
- Dokunulmazlar (§6 :1241-1260): SessionManager (phase/reload/signOut/checkBackendUser), AuthViewModel+AuthService TÜM imzalar, CreateAccount kafes+alert, MainTabView kök/overlay hiyerarşisi, GlobalLoadingOverlayHost deseni, LFA sayısal mekanikleri LOCKED, Onboarding+WelcomeCarousel, ForgotPassword zinciri (4 ekran) bu turda kapsam dışı.
- Doğrulama kapıları (§4 :1147-1171): startBG grep = tam 3 geçiş (hepsi kafesli); Color.colorTabBar zincir ekranlarında SIFIR; SessionManager+AuthViewModel diff'te görünmez; diff'te repeatForever 0; Xcode build exit 0 tek kanıt; her anchor land öncesi grep -c ile yeniden teyit edilir.
- Kayıt-kural (:305-308): CustomTextInput .id("singleStableTextField") sabittir; bölgeye İKİNCİ bir CustomTextInput eklenirse ÖNCE bu id kaldırılmalı.
- T12: 'Skip' → 'Later' + router.pushStart() (avatar fallback human_1); boş seçimde Choose Avatar basılmaz (:758-777).
- Gramer yasası (:1267-1268): her ekrana EN FAZLA tek cümle; metin öğretmez, yaşananı isimlendirir. Yeni pop/kutlama sistemi icat edilmez — RealizePop kutlama, AuthGuardLine guard dilidir; ikisi karışmaz (:1263-1264).
- §7: 7 soru The Reader'a AÇIK (coachmark sayıları, massive/strong ağırlığı, 'Later' kelimesi, start_description son sözü, D-2/T18'in fazı, ForgotPassword sırası) — bu dosyada bu sorulara bağlanmış karar YOK (LFA dosyasının aksine).
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 copy inşası: giriş zinciri yüzeylerine değen her §6 copy metni bu dosyanın hükümlerine tabi — ThresholdGate 9 kapı adı tek kaynak, mühürlü iki çapa değiştirilemez, ekran başına tek cümle + 'öğretmez, isimlendirir' grameri, start_description/welcome_user sabitlenmiş literaller.
- ⚡ Submission zinciri: start_description compliance satırı ('Nothing here is real money') + AuthOptions 3. panel 'Nothing is bought that isn't earned' SIMULATED çerçevesini kurar — Apple review yüzeyi; submission öncesi bu copy'ler plandaki halinde olmalı.
- ⚡ Para yolu / ilk satın alma: T16 'The road starts at 1x' klavyesiz Execute'u sessiz ölü taptan konuşan gate'e çevirir — trade hunisinin (keyboard-early-reward → CryptoMarket) ilk temas noktası; T15 early-supporter + KEYBOARD pop'ları ilk oturum monetizasyon algısını kurar.
- ⚡ 66-kalem kalite dalgaları: 13 delik (D-1…D-16) 'yalan söyleyen yüzey' sınıfı — Erteleme Yok kuralı gereği kalite tabanının parçası; FAZ 1/1B/2 etiketleri land sırasını bağlar, W işleri auth bölgesine girerse §4 grep kapıları ve dokunulmazlar listesi zorunlu.
- ⚡ Toast yasağı her yürüyen işi bağlar: hiçbir W/copy dokunuşu auth ağacına .showInAppToast ekleyemez (garantili no-op); guard ihtiyacı AuthGuardLine ile karşılanır.
- ⚡ T17 TR/EN lock-step kuralı: ADIM-6 kapsamında coachmark metni değişirse dört anchor aynı commit'te — aksi sessiz EN düşüşü (sözlük borcu C9'u geri açar).
**Çelişkiler:**
- ⚠ Anchor doğrulama tarihi 2026-08-03 (:6); sonrasında landed işler var — Kayıt Hunisi fix'i 2026-08-05 ('sessiz ekranlar' + büyük-harf e-posta) bazı D-deliklerini kapatmış olabilir; Misafir Giriş GUEST %100 CANLI 2026-08-09 (Anonymous provider) ise plandaki 9-ekran zincir haritasında HİÇ yok — AuthOptions/akış anchor'ları kaymış olabilir. Dosyanın kendi şartı (:1170-1171) gereği land öncesi grep teyidi zorunlu; teyitsiz uygulanamaz.
- ⚠ Bu dosyanın §7 soruları hâlâ AÇIK dururken kardeş dosya VITRIN_LFA_CERCEVE §9'un tamamı 2026-08-05'te karara bağlanmış — iki belge farklı karar olgunluğunda; T17 (coachmark copy) LFA tarafının 'havuz içi çift dil' kararıyla değil CoachmarkEngine'in ayrı TR sözlüğüyle çalışır, iki çift-dil deseni karıştırılmamalı.

## VITRIN_LFA_CERCEVE.md
**Bağlayıcı hükümler:**
- Ana hüküm (:31-34): LFA'nın sayısal mekaniği bir mikron değişmez; değişen üç şey yasa (0 gitti), ölçek (hero 6. Kural konuşur), oda (zemin/ışık/kadans/plaka/ray). Eşik anları öğretmeden isimlendirir. 26 dokunuş / 3 faz: V1-V17 Faz 1, V18-V24 Faz 2, V25-V26 Faz 3 (:36-45).
- Dokunulmazlar (§2): LFAStore ve LFADamageBurst gövdeleri; gesture stack (iki kez revert edildi) — yeni gesture ve tap-frekansına bağlı @State animasyonu ASLA; MainTabView köküne sürekli-reaktif kaynak eklenmez; AchievementCTA'ya case eklenmez; overlayPreferenceValue+Anchor deseni yasak (cihaz donması dersi); tier ilanı yalnız TierAnnouncerWatcher (çift-post yasağı); yeni gate açılmaz.
- KORUNAN mühürler (§2C): InstantComboView unseeded remount toplam-pop KALICI (spawn asla no-op yapılmaz); DamageBurstEmitter.window=0.28 coalesce KALICI (build 210 feel-test reddi); hiçbir denetim bunları 'bug' diye raporlayamaz — REJECTED-by-design.
- KARAR 2026-08-05 #1 (§9 s.1): TEK FORMATTER — ComboScale.swift AÇILMAZ, V2 tasarımı İPTAL; LFAStore.formatCombo AŞAĞI (floor) yuvarlar, LANDED (tam sayı bölmesiyle — floor(x*10)/10 yasayı sessizce delerdi); 'hiçbir yuvarlama oyuncunun lehine olamaz' (emsal: SymbolFormatting.formatToShortNumber). Kapsam YALNIZ gösterim; rawCombo/localCombo/eşikler DONUK.
- KARAR #2 (§9 s.2): V22 nötr dojo karşılaması ONAYLI + LANDED — kapı kazanılmadan da açık; nötr tepe genliği 0.55, accent brandCyan, sting ActionSound.mantra; unvan/motif/doktrin rengi/doktrin davulu nötrde YOK; ritüel metni EN+TR'ye alındı (yeni oyuncu görüyor), MantraVault.earnable bilerek çevrilmedi.
- KARAR #3 (§9 s.3): ZERO LAW ÖLÇÜMLERİ KAPSAMAZ — KALICI. Yasa: canlı ölçüm = rakam (apsReadout 0, PEAK APS), alınmamış rekor = kelime (LFAGame MR kutusu UNMEASURED). Kod değişmedi — zaten doğruydu.
- KARAR #4 (§9 s.4): V17 GEÇERSİZ — üç tier drop yüzdesi zincir sırasında HİÇ gösterilmez (erteleme değil KALDIRMA); kolonlar + tierCol/tierDivider/formatRate + LockedSnapshot'ın beş oran alanı silindi, LANDED. Banner'da kalan: DROP LOCKED + ×N combo (hüküm, analiz değil). Yüzdeler evi StreakHubView; PurchaseScreen statik drop-rate tablosu (Apple ifşa yüzeyi) bilinçle KAPSAM DIŞI ve korunur.
- KARAR #5 (§9 s.5): dört doktrin cümlesinin oyuncuya görünmesi ONAYLI ('the window closed.', 'IT WILL HURT MORE.', 'THAT WAS ONE.', 'it is open.'); yalnız IT WILL HURT MORE + RULE 1 kodda, diğer üçü henüz yok — V5/V6/V7/V8/V10'un önü açık. LFA koç copy'sinde EN+TR deseni HAVUZ İÇİ ÇİFT DİL (Localizable.strings DEĞİL); yeni satırlar bu desene uyar.
- KARAR #6 (§9 s.6): 'TAKE THE POSITION' REDDEDİLDİ (kazanılmamış hâl atfı, duruşu ucuzlatır); idle etiketi EN '◇ BEGIN THE WORK ◇' / TR '◇ ÇALIŞMAYA BAŞLA ◇' LANDED (NSLocalizedString("lfa.tier.idle") şart). AÇIK KALAN tek onay: InstantComboView.idleInviteCopy 4 satırı (tap to… talimatı, EN-only) — The Reader'ın tek cümlelik kararını bekliyor.
- V1 hükümleri: hero 0 → 'NOT YET' (ZeroLaw.notYet); Text(lfaStore.rawCombo) dosyada İKİ geçiş (:800 hero + :818 sheen mask) — ikisi birlikte değişir yoksa foil maskesi kayar; ZORUNLU sabit yükseklik normalize(80) (yoksa ilk tap'te layout zıplar, R1 kesin); kelimede contentTransition .opacity.
- P1X sınırı (§4): oyun içi para ASLA '$' ile yazılmaz — P1XSymbol.symbol ZORUNLU; TrueScale gereği PARA ÖLÇEKLENMEZ (1M sabit fiyat etiketi, ölçekleme değil); kısa-sayı ölçeklemesi yalnız EFOR sayacına, para yüzeylerine ASLA.
- 6. Kural bilançosu (§4): eşzamanlı sayısal yüzey 7-9 → 4 (hero ölçekli + APS + +N pop + ×N kilit); bu turda hiçbir sayı SİLİNMEDİ; kesin sayı Chain Complete count-up'ında — performans bitince. APS ısı semantiği (apsAccent cyan→amber→red) DEĞİŞMEZ (V13 kasıtlı ayrım); SCORE kapsülü wornAccent alır.
- REDLER (:1050-1052, V10, V24): OMEG pill'ine 1.9s geri sayım halkası EKLENMEZ (performans içine kronometre = 6. Kural ihlali); 'MISS' flash / kırmızı sarsıntı / ceza sesi RED; V24-B gerçek hizalama (GeometryReader/anchorPreference ölçümü) YASAK — yalnız düz CGFloat sabiti (amblem y: h*0.34, shōmen rolü).
- V9: kayıp anında bağırma kalkar — 'where?' .hard → 'again. how?' .soft; sert/kayıp register'ı THE HURT sözlüğüne aittir, kazanç tarafına sızamaz (PnLCelebrationOverlay.swift:481 emsali).
- V19 kısıtı: giriş kadansı MultiTouchTapView'u DIŞARIDA bırakır — tap zone 0. frame'den canlı, varış hiçbir tap'i yemez; onDisappear snap bloğuna üç kadans bayrağı ZORUNLU; üç animasyon da tek atış, repeatForever YOK.
- V25: pencere tükenişi SAYI olarak gösterilmez — siyah lazer çizgisi kendi uzunluğuyla kısalır (windowDrain, ayrı @State + ayrı scaleEffect); OnegetsuOverlay'in sayı-yok ilkesi korunur; 3.7s sabiti (OMEGATSU_PHASE_MS) değişmez.
- V16: '.core' subtitle 'Tap chains. Earn drops.' → 'The first discipline. Ask again.'; kapsam YALNIZ .core — diğer 5 mode bu turda değil.
- Doğrulama kapıları (§6): diff'te görünmemesi zorunlu — LFAStore.swift, LFADamageBurst.swift, MultiTouchTapView.swift, LFAMultiTouchSurface.swift (tüm dosya) + LFAPlayView tap zone :255-273 / recordTap :1344-1363 / ComboTier :1514-1528 + InstantComboView :112-148 + DropMultiplier formül aynası :272-294; sabitler 1.9/3.7/4.0/0.28/1_000_000/0.0001 değişmez; repeatForever artmaz (V23 sonrası kapalıda −2); TimelineView Faz 3'te −1; Canvas LFA'da 0; iPhone Air'de sürdürülen 120fps, main thread ≤8.33ms.
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 copy inşası: LFA copy'sinin bağlayıcı sözlüğü bu dosyada — onaylı dört doktrin cümlesi, 'havuz içi çift dil' deseni (Localizable değil), 'BEGIN THE WORK' landed idle etiketi, 'TAKE THE POSITION' yasaklı; InstantComboView.idleInviteCopy 4 satırı AÇIK onay beklediği için ADIM-6 bu yüzeye karar almadan copy yazamaz.
- ⚡ Mağaza seti + ADIM-6 store yüzeyleri: P1X $ yasağı ve 'para ölçeklenmez' (TrueScale) kuralı tüm fiyat/para copy'lerini bağlar; PurchaseScreen statik drop-rate tablosu Apple ifşa yüzeyi — mağaza seti işinde silinemez/taşınamaz.
- ⚡ 66-kalem W dalgaları — W3 (tören) askıda: V22 nötr karşılama LANDED (tekrar edilmez), V5/V7/V8/V10 tören-coach dokunuşları onaylı ama henüz kodda yok; W3 açılırsa bu spec'in gate şartları bağlayıcı — omegatsuResult==nil gating, çift-post yasağı, showCoachPrompt'un mevcut no-op+cooldown'una yaslanma, yeni celebration host YOK.
- ⚡ Kalite tabanı → submission: §6 mekanik-dokunulmazlık diff kapıları, sabit taraması ve 120Hz/8.33ms bütçesi her LFA land'inin doğrulama şartı — submission öncesi kalite tabanının denetim listesi buradan çıkar; KORUNAN toplam-pop denetimde 'bug' diye raporlanırsa cevap REJECTED-by-design.
**Çelişkiler:**
- ⚠ İç çelişki — güncellenmemiş kısımlar: §0 özeti '1'i yeni 20 satırlık saf yardımcı dosya' (:37) ve V1 kod bloğu 'ComboScale.short(comboValue)' (:145) iptal edilen ComboScale'e dayanıyor (KARAR #1 dosyayı açtırmadı); V1 bölümü tarihsel işaretlenmediği için bu haliyle uygulanamaz — heroText türetimi floor'lu formatCombo/rawCombo üstünden yeniden yazılmalı.
- ⚠ İç çelişki — §6 doğrulama maddeleri kararlarla eskidi: 'Model/LFAStore.swift tüm dosya 0 satır değişim' kapısı KARAR #1'in landed formatCombo değişikliğiyle çelişir (dokunulmazlık formatCombo için resmen gevşetildi); 'grep displayCombo → yalnız tanım' ve ComboScale grep hedefleri V2 iptaliyle geçersiz.
- ⚠ İç çelişki — sim testleri kararlarla güncellenmemiş: S1 '◇ TAKE THE POSITION ◇' bekliyor ve §4 tablosu satır 5 hâlâ 'TAKE THE POSITION (V4)' yazıyor — KARAR #6 bu string'i REDDETTİ (doğrusu BEGIN THE WORK); S10 iptal edilen V17 reveal akışını, S13 henüz land etmemiş V15 künyesini test ediyor.
- ⚠ Ana planla uyum notu: mekanik dokunulmazlık, tap-zone yasağı, korunan toplam-pop, canvas-stateless ve performans bütçesi MEMORY'deki demir kurallarla birebir uyumlu — gerçek çelişki yalnız dosyanın kendi içindeki bayat bölümlerde.

## skillicdunya20260810.md
**Bağlayıcı hükümler:**
- Tek cümlelik hüküm (:5, :639): 'Oyunun metinleri iyi, kanonu sağlam, zinciri kopuk ve parası ölçümsüz.' En pahalı SKU=Ödenmiş Şerit, en pahalı cümle=disclaimer abonelik maddesi, en pahalı düğüm=bildirim izni; ortak ölçüm anahtarı yok ve tek satırlık iş.
- Altı grubun altısı da ŞARTLI ONAY (:11); listelerde yalnız hasım denetimden GEÇEN kalemler var (:13-14).
- Lock-step yasası (:28): giriş zinciri metinleri çıplak literal — her değişiklik ÜÇ yeri birlikte taşır (Swift literal + en.lproj + tr.lproj); biri kalırsa TR cihaz İngilizceye düşer. Öncelik sınıfları P0 yalan/compliance → P3 cila (:29).
- A1/A2 (:33-34): Binance affiliation cümlesi EN cihazda hiç render edilmiyor (backend gövdesi eksik) — YENİ P0; disclaimer abonelik maddesi yeniden yazılır, 'cosmetic passive effects' YANLIŞ (tier-grant → comboMultiplier kanıtı).
- #2 (:36): StartView kanonu 'P1X is earned in play — never bought' — sekiz grant kaleminde p1x:'0' kanıtı.
- 3d (:40): SEE PLANS bloğu ilk oturumdan KALDIRILIR (anahtar kalır) — hedef ekran hüküm 1/4 ihlalli; §6 zincir kuralı 4.
- 4′ (:41): 'SEALED' yeni yalan olurdu — Text("EARN") satırı silinir, iddia edilmeyen şey çürütülemez (RET-5).
- 6′/6b′ (:43-44): Bildirim izni MainTabView:764'ten sökülür; ilk Omegatsu sonrası primer ile sorulur; schema.prisma default'u her yeni kullanıcıyı MARKETING'e açık yazıyor — 'bir kez' iddiası düştü.
- 8b′ (:47): 'BASIC — YOURS FOR LIFE' ikinci vuruş tamamen kaldırılır — katalog §2.4'te kapanacak SKU'ya yazılı borç.
- 13/14 (:54-55): İlk oturum coachmark 5→2 adım (Reader kararı, emniyet ağı LFATutorialView'da mevcut); Onboarding Panel 4 ilk oturumdan çıkar (taşıma, silme değil).
- 32′ (:76): PurchaseScreen ihlali 4 değil ALTI satır (580,612,629,646,664,698); 33 (:77): CaravanSection 'Sealed.' hükmü canlı.
- Navigatör hükümleri: A-3 pushLeaderBoard her iki bardan sökülür — iptal jesti onaya çevrilemez (:101); A-19 rozet varken LFA ilk tap pushActivity (:117); A-20 '/lfa' ölü rota → .streak (:118); A-11 'görülemeyen rozet bozuk bir vaattir' (:109); A-18 Store butonu nötr/çelik — kimlik rengi satın-alma CTA'sını süsleyemez (:116).
- A-23 parkur sürekliliği beyanı = grubun en büyük tek kaldıracı; 28 sabit yazılmaz, sayılar sunucudan (:126). A-26 'BACK TO THE MAT' — CTA'da rakip seçenek olmaz (SKILL.md §6 zincir kuralı 4) (:129).
- A-30 bildirim teslim saati: min(max(reset, ilk yerel 10:00-21:00), reset+20h) — UTC gece yarısı = TR 03:00 yasak; grubun en yüksek getirili maddesi (:138). A-41: iki satırla 32 sunucu şablonuna varış kazandırır (:149, :178).
- Ölçüm eşikleri KOD DEĞİŞİKLİĞİNDEN ÖNCE sabitlenir (:168-174, :524-537): ≥200 gösterim / ≥300 artış / ≥150 push açılışı; terminal jesti etkileşimin <%5'i ise SÖKÜLÜR, metin eklenmez.
- LFA grubu: G14 üç tuşa kalıcı alt-etiket, sayılar DONUK (1M P1X, BOSS 3.7s), '-1M' düşüm dili yazılmaz (:213); G19+G20 likidasyon dili + dōjō dönüşü = en yüksek getirili çift, DojoHandoff satın-alma truth-gate'i paylaşılmaz (:218-219); G37 tr.lproj 58 mükerrer anahtar temizlenir + CI'a uniq -d kapısı (:241).
- KORUNANLAR listesi (:244-252): ProActionPanel referans uygulama — genişletme YAPILMAZ; MantraVault/ComboTier/chainTitle bilerek çevrilmez ('öğreten ses oyuncunun dilinde, kazanılan ses tek dilde'); PnLCelebrationOverlay ve LFA tap zone dokunulmaz.
- Ekonomi grubu: [ÖNCE] E2 + #1 (biri hiçlik, biri yalan) her şeyden önce iner (:265); 7-D 'sabit rakam YASAK' — {P}/{C} token'ları zorunlu (:277); #39 tüm ham EN Text → anahtar; anahtarlaştırmadan düzeltme Hüküm 8'i düzeltirken ihlal eder (:312); bağımlılıklar: 37⇒E4, 35⇒E3, 7-D⇒8 (:315).
- Ayarlar grubu yapısal hükümler: S2 6→4 bölüm (:333); S4 dil değişimine confirmationDialog (:335); S7 hata OK'i ekranı kapatamaz — router.pop() silinir (:338); S9 silme butonu colorError (:340); S11 restorePurchases sonuç döndürür, dört ayrı alert (:342); S16 splash 8sn hard-cap — bugün kalıcı siyah ekran riski kanıtlı (:347); S18 UpgradeBadge scroll dışı kalır (Near to Money) (:349).
- 4.C yayın öncesi ZORUNLU üç test (:434-437): v3.mp4 çıkarılıp soğuk açılış (siyah kalırsa S16 BLOKER), pushMaintenance canlılık, iPhone SE 375pt TR taşma turu.
- Satılan içerikler: 🔴1-12 submission bloklayıcı AYNI TURDA iner (:457-468, :517); 🟡13/14 'MOST POPULAR'/'BEST VALUE' ribbon'ları kanıtsız — kaldırılır (:469-470); 🔴6 VIP cümlesi doğrulanabilir sınıra çekilir, Kova-1/3 inince eski cümle geri gelir (:462); 🔴7 arşiv-görünürlük ship koşulu — yoksa cümle Sezon 2 gün 1'de yalana döner (:463).
- Ⓤ53 gold_tier2 → 7.500 (1.503 Gold/$) veya basamak kaldırılır (:509); Ⓤ56 .storekit senkron premium 1.99 / pro 8.99 (:512); 🟡38 literal '$4,99' yasak — fiyat interpolasyonla (:494); 🟡34 para ödenen şeye 'claim' fiili kullanılamaz (:490).
- §8 uygulama sırası bağlayıcı (:606-628): 0. prod sorgusu (SSH 15dk) her şeyin önünde; M-0 install_id olmadan hiçbir tur oran üretmez; ŞİMDİ-A ödenmiş şerit ⏰; bağımlılık kilitleri ihlal edilirse kalem ölü kod iner (:630-631).
- Tek değişken kuralı (:633): B-28 coachmark, B-34 oda cümlesi, B-11 teslim saati, B-18 parkur sürekliliği — aynı sürümde ikisi birden değişmez.
- Bütün ARZU puanları [HİPOTEZ] — CIA oyuncu görüşmesi (5 oyuncu, 3 ödemiş/2 ödememiş) yapılmadan sonuç sayılmaz (:547, :572-574).
- SignIn bu turda DOKUNULMAZ — dönen kullanıcı yüzeyi, ilk-60-saniye numunesine ait değil (:588). Reader'a kalan kararlar: E-1 Ultimate, E-2 kanon, E-3 coachmark 5→2, E-4 mono eyebrow EN-only, E-6 disclaimer madde sırası (:590-601).
**Yürüyen işe etkisi:**
- ⚡ ADIM-6 copy inşasının doğrudan hammaddesi: altı grup listesi 'yalnız denetimden geçen' kalemleriyle beş yüzey grubunun §6 copy metinlerinin onaylı kaynağıdır; her kalem üç-yer lock-step kuralına (:28) ve ham-Text→anahtar hükmüne (#39) tabidir — ADIM-6 çıktısı bu kurallara uymadan inemez.
- ⚡ Submission zinciri kapıları: A1/A2 disclaimer (P0), 🔴1-12 para yüzeyi bloklayıcıları ve ŞİMDİ-G hukuk turu submission'dan önce inmek zorunda; 4.C'nin üç cihaz testi TestFlight build 240 → submission arasındaki zorunlu kapı.
- ⚡ ⏰ Süre daraldı: 'Ödenmiş Şerit / 9 gün' damgaları 2026-08-10 tarihli; bugün (2026-08-14) Sezon 1 bitimine 5 gün — ŞİMDİ-A (N-08→N-11 arşiv-claim kodu) para yolundaki en acil iş.
- ⚡ 66-kalem W dalgalarını kısıtlayan kurallar: tek-değişken kuralı (:633) aynı sürümde hangi kalemlerin birlikte inemeyeceğini; ölçüm eşiklerinin kod değişikliğinden ÖNCE yazılması kuralı W teslim protokolünü bağlar. W3 (tören, askıda) KORUNANLAR listesine (PnLCelebrationOverlay, tap zone, celebration DNA) çarpamaz.
- ⚡ M-0 (install_id → AnalyticsManager, XS) önkoşulu inmeden hiçbir W dalgasının başarı oranı okunamaz (:608, :631).
- ⚡ Grup-6 para yüzeyi kalemlerinin bir kısmı kodda ÇOKTAN İNDİ (aşağıda çelişkiler) — ADIM-6/W planlaması bu dosyayı güncel durum sanıp aynı işi ikinci kez listelememeli.
**Çelişkiler:**
- ⚠ 🔴1/🔴2/🔴5 BAYAT — kod kanıtı: '378/840/1260/Market Capacity' uydurma sayıları 2026-08-11'de söküldü (PurchaseScreen.swift:709 ve :2706 yorumları 'DÖRT UYDURMA SAYI SÖKÜLDÜ'); grindSkipLine artık hiçbir karta geçirilmiyor (tek eşleşme :1000 ölü default nil).
- ⚠ Ⓤ56 BAYAT: CryptoHighway.storekit bugün premium=1.99 (:217), pro=8.99 (:243) — senkron zaten yapılmış.
- ⚠ Ⓤ53 BAYAT: gold_tier2 = '7,500 Gold' .storekit'te canlı (:47-52) — K6 2026-08-12'de kapandı (katalog kapanış notuyla tutarlı).
- ⚠ #1 / katalog S2 kanon cümlesi UYGULANMIŞ: Onboarding.swift:326 bugün 'The gild on it is earned in play — never bought.' — bu kalem listeden düşmeli.
- ⚠ 3d ÇELİŞKİ: hüküm 'SEE PLANS bloğu kaldırılır' diyor; kodda blok duruyor ve üstelik lokalize edilerek pekiştirilmiş (WelcomeCarouselHost.swift:189 carousel.cta.plans) — hüküm ya reddedildi ya hiç uygulanmadı; karar kaydı gerekli.
- ⚠ 🔴6 AÇIK UÇ: VIPStatusView.swift:386 hâlâ eski geniş cümleyi taşıyor ('never pay-to-win… earned in play, never bought'); hüküm daraltma istiyordu. Cümle ancak Kova-1/#3 (TierGrantContent'ten equipment/masters tip-seviyesinde söküm) backend'de indiyse geçerli — backend bu repodan doğrulanamadı; submission öncesi teyit şart.
- ⚠ Aciliyet damgası eskidi: dosyadaki tüm '9 gün' referansları bugün 5 gün.

## satiskatalogu20260810.md
**Bağlayıcı hükümler:**
- Belgenin tek hükmü (:26): yeni ürün eklenmeden önce bugün satılanların fiyatı doğru olmalı; üç yalan (grind-atlatma vitrini, LFA skoru satan abonelik, yanlış onboarding cümlesi) kapanana kadar katalog BÜYÜMEZ.
- §-1: ürün kararlarını bugüne dek skill vermedi — skiller yalnız copy'yi üretti; tek türetilebilir sayı sezon şeridi (7.800/17.400); Consumable/NC tipleri sonradan denetlendi 11/11 doğru (:9-19).
- §0-D1: kanonik fiyat kaynağı ASC (Basic $0.99 · Premium $1.99 · Pro $8.99 · Ultimate $44.99); yerel .storekit dosyaları kirlilikti, submission öncesi düzeltilir (:32-38).
- §0-D2: NAME LADDER zaten CANLI (IDENTITY_CLAIM_ENABLED %100, 2026-08-09 23:30); kalan iş 'aç' değil ÖLÇ (:40-41).
- §0-D3 + kapanış notu: Gold merdiveni orta basamağı ölüydü → 2026-08-12'de KAPANDI: 5.000→7.500, canlı merdiven 1.010→1.503→2.503 Gold/$ monoton; ikinci kırık (vitrin/Apple onay sayfası 5.000 gösterimi) aynı gün kapandı; 'Popüler' ve '5x bonus' iddiaları kanıtsız diye düşürüldü (:43-58).
- Üç sınıf anayasası (:64-66): Abonelik=RİTİM · Pass=SEZON PARKURU · Pack/Gold=ACELE; hiçbir ürün diğerinin işini satmaz; BİR FİYAT BANDINDA BİR ÜRÜN. İki defter: DEFTER A=Item (Gold) · DEFTER B=Regalia (USD; drop havuzuna giremez, pazarda listelenemez, unvana sayılmaz, yaldızlanamaz, skora dokunamaz).
- K1 (:70-76): Highway Pass sözleşme onarımı — satın alınan şeritte kazanılmış tier'lar sezon sonrası SONSUZA DEK claim edilir; fiyat değişmez; bu ürünün copy'sinde 'pay-to-win yok' cümlesi YAZILAMAZ (scroll'lar dolaylı tempo); Sezon 2'de scroll'lar premium şeritten çıkar; katalogdaki EN ACİL kalem (Sezon 1 bitişi 19 Ağu).
- K2 (:78-84): İlk-ay intro $2.99 pay-up-front, hesap başına bir kez; $0.99/$1.99 bandına sığmaz — ritim kademesine ($4.99) ya da master-sızıntısı söküldükten sonra Pro'ya bağlanır.
- K3 (:86-91): PATRON'S MARK $7.99 non-consumable — çelik nişan, brandGold ASLA; sıfır Gold/item/P1X/perk/puan paywall'a birebir yazılır; 'Bu, oyunda hiçbir şey satın almaz. Oyunu satın alır.'
- K4 (:93-99): THE MOUNT $1.99, DEFTER B; YAZILI ÇÜRÜTME EŞİĞİ: attach ≥%8 → kozmetik hattı açılır · %3-8 → yalnız pass regalia'sı · <%3 → tez ÇÜRÜDÜ, katalog rafa; tek değişkenli tur — o turda başka mağaza yüzeyi değişmez.
- K5 (:101-109): Doktrin hatları Gold sink — USD SKU ASLA; hat başına 335.000 Gold; restock cron YOK (STOCK_QTY=3, üç satışta en büyük sink sessizce kapanıyor) → cron + dürüst boş durum + 'hiçbir stat vermez' etiketi; ANA KANON KARARI: Onboarding:326 cümlesi yaldıza taşınır — kod değişmez, yalan değişir.
- K6 (:111-116): Reaffirmation — ilk Order düzeltmesi ÜCRETSİZ (sistemin yanlış türetmesini düzeltmek paralı olamaz), sonrakiler 12.500 Gold; hafta ortası taraf değişimi yapısal olarak imkânsız.
- K7 (:118-123): Name Ladder — ilk isim ücretsiz ama KAZANILMIŞ (ilk Omegatsu ya da ilk manuel kapatılan pozisyon; likidasyon/TP/SL saymaz); 100→250→500→1.000 Gold tavan; USD SKU ASLA; gelir tahmininde SAYILMAZ.
- §2.1 (:129-142): Abonelik kuralı — 2. ay ya 1. ayla AYNI ya bir parkuru SIFIRLAR; 'azalan koli' churn'ün garantisi, yasak. Hedef 2 kademe (RİTİM $4.99 + DURUŞ, yalnız DEFTER B dağıtır); göçte grandfather, içerik azaltılmaz, göç canlı abone dağılımı bilinmeden planlanmaz; Gold satırı vitrin başlığı olamaz — kartta 'Bu, Gold almanın ucuz yolu değildir' yazar.
- §2.2 (:144-150): Ultimate $44.99 mevcut hâliyle RET — 10M Gold = 222.272 Gold/$ (en iyi paketin 89 katı, ayda 29,8 doktrin hattı); 10M Gold grant'ı SUBMISSION'A GİTMEZ; iki yol: (a) kaldır+grandfather (öneri), (b) güç-içermeyen destekçi kademesi.
- §2.3 (:152-154): Gold/$ her basamakta ARTMALI (monotonluk kuralı).
- §2.4 (:156-168): gold_tier_1 ve gold_tier3 KALIR (kanonik çapalar); starter_499 bant çakışması — teklenir; genesis_founder KALIR ama 'FOUNDER' adı yalnız ücretsiz ilk-10.000 hediyesinin, ücretli paket GENESIS; sub.basic göçte kapanır; abonelik kartlarının copy'si BUGÜN değişir ('Market Capacity' karşılıksız, 378/840 zahmetsizlik satışı, grindSkipLine İNER).
- §3 KOVA 1 (:178-192) submission öncesi SIFIR YENİ SKU, 11 kalem: sezon claim yanması, copy yalanları, P2W sökümü (equipment/masters TİP SEVİYESİNDE silinir, aboneler grandfather), Ultimate kararı, T0-3 + iki abonelik hatası, gold merdiveni, .storekit senkron, doktrin vitrini, kanon cümlesi, avatar yetkilendirme açığı (UGC istismar yüzeyi), ASC T0-1/T0-2 girişleri.
- KOVA 2 kilitleri (:194-207): storefront-guard kör noktası HER YENİ SKU'nun önkoşulu; season.service sessiz-yutma bug'ı (para alınır, hiçbir şey verilmez); intro teklifi ≥30 satın alma birikmeden 2. ay oranı okunmaz; SEZON 2 seed'inde scroll'lar premium şeritten çıkar, Gold kalır, FREE şerit dokunulmaz; dürüst tavan copy'si XP_CONFIG'ten türetilir, elle girilmez.
- KOVA 3 (:209-220): Seyirci yüzeyi (GET /:userId) sergi sınıfının çarpanı; PLINTH seyirci yüzeyi ölçülmeden açılmaz; SECOND ROBE v1 yalnız iki kanıtlanmış enum katmanı — yeni ses yatağı MONEY IN gereği v1 dışı; yıllık planlar ancak bir tam yenileme döngüsü gerçek veriyle tamamlandıktan sonra; ARCHIVE ancak 6 aylık parça kuyruğu yazılıysa (vaat=teslim).
- §4 kalıcı retler (:224-239): TEMPEST tam set $9.99 (nakit→Gold aklama rayı), 5. abonelik, tier atlama satışı ('it is going to hurt more' diyen oyun acının kısaltmasını satamaz), üretilmemiş sezonların peşin satışı, Item dağıtan abonelik, USD rename/doktrin (İÇ DÜNYA=GOLD, HESAP DÜNYASI=USD — kalıcı hüküm), gacha/kutu/yaldız-unvan-Primal satışı/harcama eskalasyonu korkulukları; store-offer.service.ts:76-80'in yüksek-harcamada teklif BASTIRMASI tersine çevrilmez.
- §5 Reader'a üç açık soru (:243-254): S1 Ultimate'ın geleceği + 4→2 göç zamanlaması (girdi: Adım 0 abone dağılımı); S2 kanon cümlesi (veto edilirse tek alternatif doktrinleri vendor'dan çekmek = en büyük Gold sink'i kapatmak); S3 sezon kadansı — 'Sezon 2 yok' ise pass hattı kapanır, katalog tek satın almalar + ritim aboneliğine iner.
**Yürüyen işe etkisi:**
- ⚡ Para yolunun 'mağaza seti → submission' adımının bağlayıcı listesi KOVA 1'dir; 'submission öncesi sıfır yeni SKU' hükmü W dalgaları dahil her işi kapsar.
- ⚡ ADIM-6 copy inşasına doğrudan bağlayıcı kurallar: K1 copy'sinde 'pay-to-win yok' yazılamaz; FOUNDER/GENESIS ad ayrımı; RİTİM kartında 'Bu, Gold almanın ucuz yolu değildir' zorunlu dürüstlük satırı; üç-sınıf anayasası her mağaza metninin çerçevesi.
- ⚡ ⏰ Sezon 1 bitişi 19 Ağustos — bugün 5 gün: Kova-1 #1 (sezon claim yanması / arşiv-claim dalı) inmeden ilk ödeyen müşterinin ödülü yanar; ilk-satın-alma adımının önündeki en acil kalem.
- ⚡ ASC 8/8 READY_TO_SUBMIT durumu Kova-1 #11'i (T0-1/T0-2 ASC girişleri) büyük olasılıkla kapattı; kalan submission blokerleri #3 (P2W tip-seviyesi söküm — backend), #4 (Ultimate kararı) ve #10 (avatar yetkilendirme açığı).
- ⚡ S1 ve S3 hâlâ AÇIK Reader kararı: Ultimate .storekit'te 44.99 ile duruyor; 'Ultimate 10M grant submission'a gitmez' hükmü gereği S1 kararı submission'dan önce verilmek zorunda. S3 (sezon kadansı) Highway Pass hattının ve W sonrası mağaza setinin şeklini belirler.
- ⚡ K6/D3 ve .storekit senkronu kapandığı için Kova-1 #6 ve #7 iş listesinden düşer — W dalga planlaması bu kalemleri tekrar saymamalı.
**Çelişkiler:**
- ⚠ Dosyanın Kova-1 tablosu kendi kapanış notuyla senkron değil: #6 (gold merdiveni) ve #7 (.storekit senkronu) 2026-08-12'de kapandı (kodda doğrulandı: gold_tier2=7,500, premium=1.99/pro=8.99) ama tabloda hâlâ açık iş gibi duruyor.
- ⚠ Kova-1 #2 (copy yalanları) kodda 2026-08-11'de indi: 'Market Capacity/378/840/1260' söküldü (PurchaseScreen.swift:709, :2706 yorumları), grindSkipLine ölü — tablo bayat.
- ⚠ Kova-1 #9 / §5-S2 fiilen cevaplanmış: Onboarding.swift:326 bugün önerilen 'gild' cümlesini taşıyor — açık soru S2 kapanmış görünüyor, dosya hâlâ 'prod'da yanlış' diyor.
- ⚠ 'Sezon 1 19 Ağustos'ta bitiyor (9 gün)' damgaları eskidi — bugün 5 gün.
- ⚠ §2.2/Kova-1 #4 ile mevcut durum gerilimi: Ultimate hâlâ .storekit'te (44.99, satır 269) ve karar kaydı yok; 'ASC 8/8 READY_TO_SUBMIT' seti Ultimate'ı içeriyorsa '10M grant submission'a gitmez' hükmüyle çelişir — submission öncesi teyit şart.
