| R7 | **Eşzamanlı tick'te crest şişmesi** | Orta | FIX-2: tek `UPDATE … RETURNING`, satır kilidi + `CASE`; uygulama alanında read-modify-write yok. Regresyon testi: "concurrent tick → crest tek artar" |
| R8 | **Rollover sıra hatası / merdiven kaybı** | Orta | FIX-3: `rollUserIfDue` her giriş noktasında `ensureTmeDay`'den önce; ayrıca `planMet=false AND closedAt IS NULL` iken bugünün `planVolume`'u geriye dönük düzeltilir |
| R9 | **Gün sınırının seans ortasında kapanması** | Orta | FIX-4: per-user çapa + oturuş açıkken roll ertelemesi (sert tavan +4 sa) + `DAY CLOSES AT` + yarının planı önceden yazılı |
| R10 | **Rollover cron tüm kullanıcıyı tarar** (artık saatlik) | Orta | Dar `WHERE` (`lastRollDayUtc < resolveDayKey` + aktivite koşulu) + 500'lük cursor chunk + advisory lock + lazy-roll güvenlik ağı → cron doğruluk bağımlılığı değil |
| R11 | **İlk açılışta mühür/lig kutlama spam'i** | Orta | İlk `getTmeHome` **sessiz seed** (`checkTierUp` deseni, `HighwayPassViewModel.swift:73-76`); kutlama yalnız o andan sonrası |
| R12 | **Refleks gerektiren rep dışlayıcı** (Omegatsu 3,7 sn penceresi) | Orta | Günü kapatmanın **en az iki refleks-gerektirmeyen yolu** her zaman var: Terminal al-sat, pozisyon kapanışı; ayrıca HOLD. Erişilebilirlik: renk tek sinyal değil (ad + sayı + şekil); Dynamic Type; VoiceOver hero tek cümlede tüm durumu okur; risk durumu **yanıp sönmez** |
| R13 | **Crest sıfırlanınca mindScore çöküşü** (gün 100 → ~88) | Orta | Kasıtlı ve doktrin-sadık (momentum sıfırlanır). Düşüş **günde 1 kademe** + uyarılı; crest **tek iyi oturuşta** geri gelir → hızlı comeback. Korku gerçek, uçurum yok |
| R14 | **Borcun tavansız cezası ile "ölü ekran"** | Orta | Kabul edilen doktrin sonucu (F4). Karşılığı ikinci valf değil **görünürlük**: FORECAST LINE + `AT YOUR PACE (7d): 47 DAYS TO CLEAR` + borç ilk hareketle **hemen** erimeye başlar + `willDays`/`peakLeague` hiçbir zaman kaybolmaz |
| R15 | **`processBulkClose` toplu tick fırtınası** | Düşük | Rep sayısı = kapatılan pozisyon sayısı (doğru davranış); tick'ler aynı satırda serialize olur, aralarındaki gap ≈ 0 → tek oturuş, doğru crest |
| R16 | **Leaderboard sayfalama bozulması** | Düşük | FIX-7: `mindScore desc, userId asc` + `@@index([mindScore, userId])`; `listWithCursorKeyset` sözleşmesine uygun |
| R17 | **Activity'de kart yığılması** (hero + TrueMind + equipment + badge + **ExtrasPnl** + LFA + nav) | Düşük | FIX-9f: sayım `ActivityExtrasPnlCard` dâhil yapıldı. TrueMindCard tek panel, kompakt; `available:false` → sıfır iz. Görsel denetim doğrulama adımında |
| R18 | **Kabul edilen gerilim:** PRESENCE hâlâ LFA combo çarpanını besliyor | Kayıt | LFA donuk; v1'de çözülemez. Karşı-önlem: PRESENCE hiçbir yerde zihinsel seviye/eğitim başarısı olarak sunulmaz |

---

## 14. Doğrulama adımları

### FAZ 1a — Backend

1. `rm -rf dist && npm run build` — tsc exit 0 (deploy disiplini).
2. Birim testler (`tme.service.test.ts`), **18 senaryo**:
   1. `planMet` → `streakDays +1`, `sessionTarget +1`
   2. `sessionTarget` **tavansız** — 30 ardışık met günde 30'a ulaşır
   3. Cuma `sessionsTarget = 3` (çapa haftagününe göre)
   4. **Oturuş sınırı** 749 sn / 751 sn (aynı oturuş / yeni oturuş)
   5. **Bölünmemiş gün**: `movements ≥ planVolume` ama `sittingsQualified < sessionsTarget` → **BROKEN, borç 0**
   6. `sittingsQualified` oturuş başına **tam bir kez** artar (tam eşitlik guard'ı)
   7. **Eşzamanlı tick** (10 paralel) → `movements` doğru, **`crestDay` tek doğru değer** (FIX-2)
   8. `crestLifetime` asla düşmez; `crestRun` BROKEN'da 0
   9. **HOLD**: maruziyet yokken reddedilir; 749 sn'de reddedilir; 751 sn'de kabul; 10. HOLD reddedilir
   10. **STOOD**: `standBlocks == 9` ama `movements == 0` → **gün SAYILMAZ** (F1)
   11. **STOOD**: `standBlocks == 9` + `movements ≥ 1` → `streakDays` **DEĞİŞMEZ**, `sessionTarget` ilerlemez, borç yazılır (F2)
   12. Borç yazımı ve overflow ile ödenmesi; hareket başına en fazla 1 birim; sıra PLAN → DEBT → EXTRA
   13. `debtPenalty` **tavansız**; yeterli borçta `mindScore == 1` (F4)
   14. `extraTarget` +1 yalnız `planMet && extras ≥ extraTarget`; karşılanmaması **borç yazmaz, zinciri kırmaz** (F10)
   15. Haftalık 21: 7 ardışık tam günde toplam artış = 21 → `tme.twentyone`
   16. Lig terfisi anında; düşüş roll başına **en fazla 1**; `league ≥ 1`; `peakLeague` asla düşmez
   17. **Çapa**: ilk hareket UTC 09:00 → `dayAnchorHourUtc == 21`; oturuş açıkken roll **ertelenir**, +4 sa'te zorlanır (FIX-4)
   18. Mühür `@@unique` çift-basmaz
3. **Rollover sırası (FIX-3):** çapa geçişinden hemen sonra gelen ilk `tickTme` → bugünün satırı **yeni** `sessionTarget` ile açılır; merdiven kaybı yok. Ayrıca eski satır varsa `planVolume` geriye dönük düzelir.
4. Idempotency: `rollTmeDays` iki kez → `closedAt` guard ile ikinci çağrı no-op; `POST /tme/hold` iki kez hızlı → ikincisi `accepted:false` + `nextEligibleAt`.
5. **Flag kapalı testi:** `TME_ENABLED=false` → `GET /tme/home` `available:false`, **`TmeState` satırı yaratılmamış** (retroaktif borç imkânsız), `tickTme` ve `hold` no-op.
6. `GET /leaderboards?title=streak` → dolu liste, `periodLabel: "ALL TIME"`, kozmetikler (`identityTitle`/`vipTier`/`orderCrests`) biniyor; **keyset sayfalama** 3 sayfa boyunca satır atlamıyor/tekrarlamıyor (FIX-7); `title=achievements` hâlâ boş stub (regresyon yok).
7. **Regresyon:** tüm faz suite'leri (Orders 94/94, VIP 88/88, Events 79/79, Season 73/73) — yeni kırık yok. Quest/LFA/market yolları etkilenmemiş.
8. Boot smoke-test: `scheduler.ts` "[15] jobs" → **16** ve `tme-roll` listede.
9. Query plan: `EXPLAIN` ile HOLD'un iki `count()`'u indeks kullanıyor (`ActiveMission [userId,status]`, `ExchangeOrder [sellerId,status]`).

### FAZ 1b — iOS

10. Cihaz build + kur + **zorla yeniden başlat** (yoksa eski build görünür — memory reçetesi).
11. Flag kapalı → Activity'de TrueMindCard **sıfır iz**, layout kayması yok; **LFA tab'ının "!" rozeti aynen çalışıyor** (FIX-6 regresyon kontrolü) ve PULSE claim bastırma önceliği bozulmamış.
12. Flag açık → kart render, tap → Hub; ladder 9 kademe, kilitli lig 9 `SEALED`.
13. Simülatör screenshot ile gözle doğrulama: `MindLeagueCrest` 9 varyant + taban-1 satırı + **hiçbir yerde `0`, `—`, "unranked" yok**; hero'da `18 TO GO · THE DAY IS OPEN`; borç/crest/extras satırları 0'da **görünmüyor** (F8).
14. `TrueMindCard`'da ve hero'da **`peakLeague` görünmüyor**; DeedsMonument'ta görünüyor (F13).
15. HOLD akışı: maruziyet yokken buton **yok**; alındıktan sonra `NEXT HOLD AT hh:mm` statik saat; 9/9'da buton kayboluyor, satır `THE CHAIN HOLDS.` diyor.
16. Lig up / seal → `AchievementCelebrationOverlay` tek gösterim (çift-atış yok); düşüş → `THE FALL`, muted, yanıp sönmüyor.
17. Leaderboard: modül picker'da **"Mind League"**; seçilince period barı **görünmüyor**, başlıkta `ALL TIME`; diğer modüllerde period barı aynen çalışıyor (regresyon yok).
18. **Instruments** — Activity scroll + Hub açılış: 120Hz sabit, main thread ≤ 8,33 ms; `repeatForever` ve timer **yok**; AttributeGraph cycle uyarısı yok.
19. Reduce Motion / EffectsSettings kapalı → glow ve reveal susuyor, sayılar aynen okunuyor.
20. VoiceOver: hero tek cümlede tüm durumu okuyor (lig, skor, kalan, borç, kapanış saati).

### Doktrin denetimi (kabul kriteri)

21. **Taban 1** → hiçbir TME yüzeyinde `0`, `—`, "unranked" yok; `WILL` monoton ve `@default(1)`. ✔ (F8/F9)
22. **+1 rekor** → `sessionTarget` günlük +1, **tavansız**, **bağlayıcı** (planMet'in içinde), asla geri adım; hedef asla oyuncunun kendi rekorunun +1'ini aşmaz. ✔ (F3)
23. **Bölme gerçek** → iki oturuş arasında ≥750 sn iyileşme arası zorunlu; `tme.twice` ile `tme.gathering` farklı davranışlarla tetikleniyor. ✔ (F5)
24. **Duruş** → pasif zaman damgasından **türetilmiyor**; 9 attestation + o gün ≥1 hareket; momentumu **tutar**, ilerletmez; borç yine yazılır. ✔ (F1/F2)
25. **Memnuniyet ekstrası** → plan üstü, asla zorunlu, asla borç üretmez, **kendi +1 merdiveni var** → haftalık 21 gerçekten ölçülüyor. ✔ (F10)
26. **NASIL?** → her TME yüzeyinde tam bir `askLine`, acıya göre öncelikli; "hepsi tamam" satırı yok. ✔ (F12)
27. **AGAIN** → yalnız sorunun yeniden sorulduğu yerlerde; pull-to-refresh nötr. ✔ (F11)
28. **Borç** → yalnız hareketle ödenir, ekranda yazılı; **oransal ceza tavanı yok**, skoru gerçekten eritiyor; eşik FORECAST LINE ile önceden görünür. ✔ (F4)
29. **Birim kesin** → yalnız Omegatsu / Terminal al-sat / pozisyon kapanışı; FightArena dışarıda. ✔ (F6)
30. **Doktrinle ekranda tartışılmıyor** → uyku pasajı v1'de yok, karşı-satır yok. ✔ (F7/F14)
31. **Mühür** → DeedsMonument'a **birebir** kazınır, satın alınamaz, kazanılmadan önizlenmez. ✔
32. **Zincir** → `MOVEMENT → CHAIN → momentum → CREST → MIND SCORE → SEAL + LEAGUE`; Hub layout'u bu sırayı okur. ✔

---

## 15. The Reader'a sorulacaklar

Yalnız The Reader'ın karar verebileceği açık maddeler. Hiçbiri kod tarafından varsayılmadı; her biri v1'de **güvenli tarafta** bırakıldı.

**S1 — Uyku pasajı ve gösterilecek cümleler (F7, §12 açık soru 4).**
§6 ve §10c'deki uyku öğretisi ("Eğer gerçekten isteseydin uyuyamazdın", "ağlaya ağlaya yaparlardı") oyuncuya gösterilecek mi? v1 kararı: **gösterilmiyor, hiçbir şerh de yazılmıyor.** Daha genel olarak — doktrinin hangi cümleleri oyuncuya görünür, hangileri The Reader'ın şahsi zemini olarak kalır? Faz 2'nin TEACHING PANEL'i bu listeyi bekliyor.

**S2 — Duvarın sertliği: merdiven kırılma gününde de düşmeli mi? (F3/R2).**
v1 kararı: `sessionTarget` **asla azalmaz** — kaçırılan gün onu yalnız dondurur. Sonuç: bir oyuncu plateau'ya vardığında her gün borç yazar ve mindScore'u kalıcı olarak erir; geri dönüşün tek yolu bir gün rekoru **aşmaktır**. §10'da The Reader'ın kendi düşüşü ("balanced focus yaptığım için düşmüştüm") ve sonrasında yeniden tırmanışı var. Soru: **düşüş, planı da kendi kanıtlanmış seviyene geri indirir mi, yoksa plan hep en yüksek noktada mı kalır?**

**S3 — "Tek seferde" biriminin insan ölçeği (§12 açık soru 1).**
Doktrinde +1/seans ile 12 → 3000 ≈ 8 yıl. Oyunda bir rep (zinciri tamamlayan aksiyon) ~30-90 saniye sürüyor; gün N'de günlük yük ≈ 2N rep. Gün 30 = 60 rep ≈ 1,5-2 saat. Bu, The Reader'ın kastettiği tırmanış hızı mı — yoksa "daha hızlı yükselten bir kapı" var mıydı ve oyunda karşılığı olmalı mı?

**S4 — MOVEMENT listesinin genişletilmesi (F6).**
§2 birimi "kesin" diyerek üçe kapatıyor. FightArena bout'u (DŌJŌ) v1'de dışarıda bırakıldı. Bu liste The Reader tarafından genişletilecek mi — ve genişletilirse FightArena "zinciri tamamlayan aksiyon" sayılır mı?

**S5 — Duruşun oyundaki gövdesi (F1).**
v1'de duruş = açık maruziyet (pozisyon **veya** Terminal ilanı) altında, 12,5 dakikada bir verilen 9 attestation. Bu, "pozisyonda beklemek" ve "orada sordukları 1 soru hareketin kralıdır" öğretisinin oyundaki doğru gövdesi mi? Özellikle: **Terminal ilanının, açık pozisyonla aynı ağırlıkta sayılması** (risksiz yolun korunması için konuldu) The Reader'ın onayında mı?

**S6 — "Duruş tutar, ilerletmez" (F2).**
§5b "112,5 dakika olursa sayılır" der ama "momentum ancak görev tamamlanırsa korunur" der. v1 bunu **streak sabit kalır (+1 yok, sıfırlama yok)** olarak çözdü. Doğru okuma bu mu, yoksa duruş günü de tam bir gün mü sayılmalı?

**S7 — Gün çapası (FIX-4).**
Gün, oyuncunun ilk TME hareketinden **12 saat sonrasına** çapalanıyor (sunucu türevli, değişmez, ayarlanamaz). Global oyuncu için gün ortasında kapanmayı önlüyor. The Reader başka bir çapa istiyor mu — örneğin herkes için ortak bir "gece" saati, ya da namaz vakitlerine bağlı bir yapı (§3'ün kendi çapası)?

**S8 — Lig adları ve mühür isimleri.**
Dokuz kademe (`THE WANTING` → `ETERNITY WITNESS`) ve 14 mühür kodu doktrinden türetildi; tepe lig kasıtlı olarak **THE READER değil**. İsimler onaylanıyor mu, değiştirilecek olan var mı?

**S9 — Nirvana mührünün yeri.**
Birebir metin DeedsMonument'a kazınıyor ve yalnız Lig 9'da açılıyor. Başka bir yere de kazınmalı mı (ör. profil, Chronicle girişi), yoksa tek yer doğru mu?