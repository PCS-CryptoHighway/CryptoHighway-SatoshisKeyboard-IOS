# PROOF SHELF — KAZANIM SİCİLİ · içerik paketi (2026-09-10 · tür: kozmetik-koleksiyon)

> **İlke:** Tamamlanan koleksiyon KALICI bir rafta durur ve raf BOŞKEN bile
> hedefi gösterir: altın spot ışıklı kaide + yazılı kural. Tören bir ANDIR;
> sicil o anın KANITIDIR — kazanım bir andan bir mülke ancak yazıldığında döner.
>
> **Kanal:** dört CANLI yazıcı, dördü bayraksız — LFA düşüşü (`EARNED_DROP`) ·
> sıralama dilimi (`EARNED_RANK`, üç cron) · etkinlik (`EARNED_EVENT`, ilk
> 10.000 kayıt) · yaldız (25 zincir, takılıyken). Rafın KENDİSİ ücretsiz ve
> daima görünür; rafa DÜŞEN SATIR kazanılır. **Satılmaz — ve bu bir tercih
> değil, kodun kapattığı kapı** (`kazanim.ts:kazanilmisMi` yalnız `EARNED_*`).
>
> **Para bağı (MONEY IN):** bu kalem GELİR ÜRETMEZ; harcamadır. Bağı dolaylı:
> kazanılanın kanıtı oyuncuyu tutar, tutulan oyuncu öder. Sahte kanıt ise
> churn'dür — o yüzden raf ücretsiz, satır satılmaz.

---

## 0 · NEREDEN BAŞLADIM — ölçüm, varsayım değil

Görev metni iOS'u BOŞ sayıyordu (*"`acquisition` ve `sourceLabel` için TÜM iOS
deposunda 0 isabet — üretilecek iş tam burası"*). Ölçüldü (23:31): **bayattı.**
Aynı gün 11:58'de `37205a26 feat(F21)` rafın tamamını indirmişti — HEAD'de
`acquisition`/`sourceLabel` için 59 isabet. Ölçüm eksiltmez, **başlangıç
noktasını değiştirir** (THE_NEW_READER §1).

| katman | dosya | bu tur ölçülen durum |
|---|---|---|
| kafes aynası | `Model/KazanimIzi.swift` | `rozetBasar = hasPrefix("EARNED_")` — sunucu `kazanilmisMi` ile birebir; `SicilHatti` 3 hat + canlı yazar yolu |
| raf | `View/Main/Profile/ProfileSubViews/KazanimSiciliView.swift` | üç kaide · boş kaide grameri · nötr özet · kayıt perdesi (rota `.kazanimSicili`, Profil satırı) |
| kaide | `Components/Sicil/SicilKaidesi.swift` | statik altın spot · kural daima yazılı · 44pt · VoiceOver düğme · tek atışlık varış |
| kayıt perdesi | `Components/Sicil/SicilDetaySheet.swift` | PROOF · RECORD · CHANNEL · WRITTEN · GILDED · kapı (haritadan) · animasyon SIFIR |
| tablo | `Localization/{en,tr}.lproj/Sicil.strings` + `SicilMetin.enYedek` | 28 anahtar, EN↔TR parite, yedek ayna |
| nöbet | `tools/numbers/kazanim_sicili_guard.py` (Y0–Y9) + `kazanim_sicili_mutasyon.py` | sabah M0 yeşil + M1–M6 kırmızı + 1 kontrol (`reports/kazanim-sicili-mutasyon-2026-09-10/karne.txt`) |
| telefon | `git merge-base 37205a26 ⊂ 4e11ce34` | build 362 içinde (Reader telefonda baktı) |

**Ve şu an (23:21–23:28) kardeş bir hat aynı dosyaları ikinci kez kesiyor**
(commit'siz, ` M`): hat adları `KokenKanali`nin aynası oldu (THE CHAIN /
THRESHOLD / OPENING → LFA DROP / LEADERBOARD / EVENT; "eşik" bu depoda L2
ekonomik kapı demek), kayıt perdesine RECORD satırı + haritadan kapı geldi,
nöbete Y7–Y9 eklendi. **Bu paket o dosyalara DOKUNMADI** — başka hattın
elindeki dosyaya satır koymak, o satırı sessizce kaybetmenin en kısa yoludur.

**Kardeş hattın ağacında bulunan CANLI kusur (onların dosyası, bildiriliyor):**
`KazanimIzi.swift:159` → `case .olay: return "sicil.empty.opening.title"` —
oysa üç tablo (`SicilMetin.enYedek` · en/tr `Sicil.strings`) anahtarı
`sicil.empty.event.title`e taşıdı. `SicilMetin.t` tabloda bulamayınca
anahtarın kendisini basar ⇒ **boş EVENT kaidesi ekranda ham anahtar gösterir**
(`sicil.empty.opening.title`). Build yeşil, kardeş nöbet yeşil (Y0–Y9'un hiçbiri
"başvurulan anahtar tabloda yaşıyor mu" diye sormuyor), `swiftc -parse` yeşil.
Tek satırlık düzeltme sahibinde; bu paketin nöbeti (Y4) canlı ağaçta bu yüzden
KIRMIZI ve **öyle kalmalı** — kusur kapanınca yeşile döner.

**Bu turda ne üretildi (hepsi YENİ dosya):** içerik paketi (bu belge) · tek
kaynak JSON · lore + mantra adayı (EN/TR, `.pending`) · pakete bakan nöbet
(Y0–Y10) · mutasyon koşucusu + karne. Görev metninin bir toplama hatası da
nöbetin ilk koşumunda yakalandı: taban toplamı **1,11079** (metin 1,11069
demişti; DURUM.md 2026-09-09 ara kalemi de 1,11079 yazıyor) ⇒ garanti combo
eşiği **890.261** (metnin "≥ 890.330"u yanlış toplamın yuvarlamasıydı; §4).

---

## 1 · KOPYALANMAYACAKLAR — ne almadık, niye

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` (görsellere bakılmadı; 228
kalemin analizi okundu).

<!-- IP-REFERANS-BASI -->
| # | referansta ne var | aldık | almadık, çünkü |
|---|---|---|---|
| ① | **IMG_3385** — lonca ödül vitrini, BOŞ DURUM: sol liste boş ("Guild has not obtained any Glory Prizes yet."), sağda altın spot ışıklı 3B kaide; "Glory Prize" adı | "**boş vitrin hedefi gösterir**" GRAMERİ: kaide boşken de çizilir, ışık statik, kural üstünde yazılı | raf LONCA rafı (Guild) ve dolduran şey lonca sıralaması — bizde lonca yok. Sosyal yapı alınmadı; raf **KİŞİSEL**. Ad alınmadı. |
| ② | sezon perdesinin "rütbe ifşası" dramaturjisi — perdeyi zamanlayıcı açar | hiçbir şey | perdeyi bizde **PARMAK** açar (İ1 sentezi ③: *"ödülü açan el daima SAAT; oyuncu kendi kazandığı anın seyircisi"*). Emniyet zamanlayıcısı sunucuda kalır: cron satırı yazar, kimse ödülünü kaçırmaz; perde içinde `asyncAfter` yasak (kardeş Y5 + M10). |
| ③ | **IMG_3227 · IMG_3238** — Milestones kartlarında bekleyen-ödül "!" rozeti + vitrin geri sayımı (04d 05h) | bekleyen-ödül rozeti ALINABİLİR (kazanılmış hak) — ama bu turda ÜRETİLMEDİ: okundu-durumu için ne sunucuda ne lokalde alan var → kanalsız içerik üretilmez, PARK (§9) | SÜRELİ BASKI: geri sayım / "son şans" dili iki dilde 0 (kardeş Y4 + bu nöbet Y6). Kıtlık ancak kural şeffafsa statüdür. |
| ④ | **IMG_3392–3399** — Milestones: 7 paralel puan/sıralama hattı tek ekranda (Wind Ranking · Thunder Ranking · Flame Ranking · Master Ranking · Infernal Ranking · Challenge Cleared · Supreme Fist) | hiçbir şey | hattı çoğaltmak derinlik değil **DAĞITIMDIR**; bizde TEK merdiven (`KAZANIM_SIRASI`), üç kaynak. Dördüncü kaide ancak dördüncü CANLI yazıcı doğunca. |
| ⑤ | özel isimler · roma rakamlı rütbe ikonografisi · harf-derece çerçeveleri · isimli karakter parçaları | hiçbir şey | glifler sistem SF sembolleri (`link` · `chart.bar.fill` · `figure.walk.arrival` · `circle.dashed`); adlar kendi evrenimizin (PROOF SHELF · LFA DROP · LEADERBOARD · EVENT · GILDED). Nöbet Y5 bu tablodaki özel isimleri tüm Swift + tablolar + bekleyen dizeler + bu belgenin bu bloğu DIŞINDA 0 isabetle tutar. |
<!-- IP-REFERANS-SONU -->

---

## 2 · İÇERİK — EN kanonik ([K] damgalar çevrilmez)

### 2.1 Adlar (CANLI)

| ne | EN | TR | nerede |
|---|---|---|---|
| sistem | **PROOF SHELF** | KAZANIM SİCİLİ | `sicil.title` — ekran başlığı · Profil satırı `sicil.row` «Proof Shelf / Kazanım Sicili» (X60-C4) |
| hat 1 — düşüş | **LFA DROP** | LFA DÜŞÜŞÜ | `sicil.line.drop` = `KokenKanali.ad` (tek ad, sahne + raf) |
| hat 2 — sıralama | **LEADERBOARD** | LİDERLİK TABLOSU | `sicil.line.rank` |
| hat 3 — etkinlik | **EVENT** | ETKİNLİK | `sicil.line.event` |
| yaldız çipi | **GILDED** | YALDIZLI | `sicil.gild.title` — yeni renk girmez, altın kalınlaşır |
| boş kaide | **NOTHING EARNED YET** · **THE DOOR IS BEHIND YOU** (event) | HENÜZ HİÇ KAZANILMADI · KAPI ARKANDA KALDI | `sicil.empty.title` · `sicil.empty.event.title` |
| kapılar | **OPEN LASER FOCUS AGAIN** · **SEE THE BOARD** | LASER FOCUS AGAIN'İ AÇ · TABLOYA BAK | `sicil.gate.lfa` · `sicil.gate.board` |

### 2.2 Mantra

| mantra [K] | durum | yer |
|---|---|---|
| **A MOMENT BECOMES PROPERTY ONLY WHEN IT IS WRITTEN.** | CANLI (`sicil.mantra`) | raf altı + kayıt perdesi; TR tablosunda da EN |
| **WORN THROUGH. NOT PAID FOR.** | ADAY (`sicil.mantra.gild`, `.pending`) | yaldız bloğunun altı; kanal YALDIZ; sahibi olan hat karar verir |

### 2.3 Lore (PENDING — `ContentPacks/kazanim-sicili/ProofShelf.{en,tr}.strings.pending`)

Ton: TME. Zorluk bir bedel değil bir **mülkiyet kanıtı**. Sakinleştirme yok,
aciliyet yok, düşüşün olasılık olduğu gizlenmiyor.

| anahtar | kanal | EN |
|---|---|---|
| `sicil.lore` | LFA_DROP | The shelf was not built to be looked at. It was built to be written on, and only one hand can write on it: the one that stayed. Every line here was paid for before it was recorded — a chain closed, a board held when the day closed, a door walked through once. What you buy goes to your inventory. What you earn comes here. |
| `sicil.lore.drop` | LFA_DROP | A closed chain buys a roll, not a piece. The longer the chain, the heavier the roll. When the piece finally falls, that was not luck being kind — that was the chain you kept. |
| `sicil.lore.rank` | EARNED_RANK | The board does not remember what you meant to do. It remembers where you stood when the day closed. The line is written the next morning, by the clock, and no hand can bring it sooner. |
| `sicil.lore.event` | EARNED_EVENT | Ten thousand seats, written once, at the door. There is no second door. If your line is here, you were early; if it is not, you were not — and the shelf will not pretend otherwise. |
| `sicil.lore.gild` | YALDIZ | Gilding is not given for owning a piece. It is given for wearing it through twenty-five closed chains. Take it off and the count stops. Nothing you can buy moves that number. |
| `sicil.lore.empty` | LFA_DROP | The pedestals are lit and the rules are written. That is the whole offer. No line here is for sale, no line runs on a clock, and no line is hidden from you. Go and earn one. |

TR paritesi `.tr.strings.pending`te; `[K]` satırı iki dosyada da EN (nöbet Y7).
**Niye `.pending`:** canlı tablo bu dakikalarda kardeş hattın elinde; sahibi
olan tur bloğu `Sicil.strings`e OLDUĞU GİBİ append eder ve `enYedek`e aynı
anahtarları ekler (kardeş Y6 aynayı eşitler). Montaj edilene kadar hiçbir ekran
okumaz — ölü dize değil, **bekleyen dize; sahibi belli.**

### 2.4 Canlı tablo — bu belge canlıyı ALINTILAR, canlı bu belgeyi değil (nöbet Y10 eşitler)

<!-- CANLI-TABLO-BASI -->
| anahtar | EN | TR |
|---|---|---|
| `sicil.title` | PROOF SHELF | KAZANIM SİCİLİ |
| `sicil.row` | Proof Shelf | Kazanım Sicili |
| `sicil.subtitle` | What you earned, from which channel, and the day it was written. | Neyi kazandın, hangi kanaldan, hangi gün yazıldı. |
| `sicil.mantra` | A MOMENT BECOMES PROPERTY ONLY WHEN IT IS WRITTEN. | A MOMENT BECOMES PROPERTY ONLY WHEN IT IS WRITTEN. |
| `sicil.line.drop` | LFA DROP | LFA DÜŞÜŞÜ |
| `sicil.line.rank` | LEADERBOARD | LİDERLİK TABLOSU |
| `sicil.line.event` | EVENT | ETKİNLİK |
| `sicil.rule.drop` | Completed chains drop it. The longer the chain, the sooner the fall. | Tamamlanan zincirler düşürür. Zincir uzadıkça düşüş erken gelir. |
| `sicil.rule.rank` | Cross the board's slice; the next day writes the line. | Tablonun dilimine gir; satırı ertesi gün yazar. |
| `sicil.rule.event` | Ten thousand seats. Written at the door, once. | On bin koltuk. Kapıda, bir kez yazılır. |
| `sicil.empty.title` | NOTHING EARNED YET | HENÜZ HİÇ KAZANILMADI |
| `sicil.empty.event.title` | THE DOOR IS BEHIND YOU | KAPI ARKANDA KALDI |
| `sicil.empty.shelfFree` | The shelf is free. The line on it is not. | Raf ücretsizdir. Üstündeki satır değil. |
| `sicil.gate.lfa` | OPEN LASER FOCUS AGAIN | LASER FOCUS AGAIN'İ AÇ |
| `sicil.gate.board` | SEE THE BOARD | TABLOYA BAK |
| `sicil.gild.title` | GILDED | YALDIZLI |
| `sicil.gild.count` | %d chains | %d zincir |
| `sicil.gild.rule` | Twenty-five chains, worn. The count moves only while it is on you. | Yirmi beş zincir, kuşanılıyken. Sayaç yalnız üzerindeyken ilerler. |
| `sicil.count.format` | %d earned | %d kazanım |
| `sicil.neutral.count` | %d held | %d elinde |
| `sicil.neutral.rule` | Held, not earned. | Elinde var; kazanılmadı. |
| `sicil.detail.proof` | PROOF | KANIT |
| `sicil.detail.record` | RECORD | KAYIT |
| `sicil.detail.channel` | CHANNEL | KANAL |
| `sicil.detail.written` | WRITTEN | YAZILDI |
| `sicil.detail.noLabel` | This line predates the record. | Bu satır sicilden eskidir. |
| `sicil.detail.closed` | Written at the door, once. There is no way back through it. | Kapıda, bir kez yazıldı. O kapıdan geri dönüş yok. |
| `sicil.detail.subtitle` | The record of one line. | Tek satırın sicili. |
| `sicil.detail.close` | CLOSE THE RECORD | SİCİLİ KAPAT |
<!-- CANLI-TABLO-SONU -->

### 2.5 Veri tablosu — kanal × iz × yazıcı × etiket (sunucu cümlesi OLDUĞU GİBİ)

| kanal | iz | CANLI YAZICI (sunucu) | ÇAĞIRAN | bayrak | oyuncunun gördüğü etiket (`sourceLabel`) |
|---|---|---|---|---|---|
| LFA DROP | `EARNED_DROP` | `src/features/lfa/lfa.drop.ts` → `kazanimIziniYukselt(prisma, dusen.id, 'EARNED_DROP', …)` | `lfa.socket.ts` → `await resolveDrop(userId, dropTier)` | 0 | `LFA düşüşü` · `LFA düşüşü · <tier>` |
| LEADERBOARD | `EARNED_RANK` | `src/workers/lfa-leaderboard-reward.worker.ts` → `'EARNED_RANK', \`Sıralama · ${tier.tierName}\`` | `run-worker.ts` → `startLFALeaderboardRewardWorker()`; cron `0 0 * * *` · `0 0 * * 1` · `0 0 1 * *` | 0 | `Sıralama · <tierName>` |
| EVENT | `EARNED_EVENT` | `src/features/reward/early-user-reward.service.ts` → `'EARNED', 'EARNED_EVENT', 'İlk 10.000 oyuncu'` | `reward.service.ts` → `await tryGrantEarlyUserReward(userId)` (her kayıt + misafir bağlanma) | 0 (tek kapı: `EARLY_USER_TOTAL_SLOTS = 10_000`) | `İlk 10.000 oyuncu` |
| GILDED | `gildedAt` | `src/features/user/item/identity-mastery.service.ts` → `masteryCount ≥ GILD_THRESHOLD (25)` → `gildedAt` | `lfa.socket.ts` → `void registerIdentityMasteryTick(userId)` | 0 | (etiket yok — çip: GILDED · `%d chains`) |
| — | `GRANT_SUB` | `subscription-grant.service.ts` → `'Abonelik'` | — | — | **rozet BASMAZ, rafa düşmez** |

Canlı etiket sözlüğü TAM OLARAK bu beş cümledir; istemci altıncısını
üretmez (kardeş Y3: `"Sezon 3 · Rütbe 12"` mutasyonu kırmızı).

---

## 3 · KANAL KANITI — dört yazıcı, çağıranına kadar

Sunucu deposu `kusak-0` (yorumsuz metin, satır numaraları 2026-09-10 23:3x):

- **LFA_DROP** `lfa.drop.ts:124` `'LFA düşüşü'` · `:169` `` `LFA düşüşü · ${dropTier}` `` · çağıran `lfa.socket.ts:7` import + `:241` — bayrak 0. Canlı üretim izi: `src/logs/application-2026-08-29.log` `lfa.drop.deliver.deferred`.
- **EARNED_RANK** worker `:125` `acquisition: 'EARNED_RANK'` · `:129-130` etiket · cron `:437/:443/:449` · çağıran `run-worker.ts:23` + `:85` — bayrak 0.
- **EARNED_EVENT** `early-user-reward.service.ts:43` `EARLY_USER_TOTAL_SLOTS = 10_000` · `:84` üç parça · `:261` yazım · çağıran `reward.service.ts:299` (`handleUserCreated`) + `:322` (`handleGuestLinked`) — bayrak 0.
- **YALDIZ** `identity-mastery.service.ts:19` `GILD_THRESHOLD = 25` · `:39` increment · `:44-45` `gildedAt` · çağıran `lfa.socket.ts:13` + `:342` — bayrak 0.
- **İstemciye gidiyor:** `user.item.service.ts:116-117` `acquisition` + `sourceLabel` → oyuncu ucu `user.item.route.ts GET /`.

Nöbet Y2 bunları VARLIKLA değil **ROLLE** arar (`recordActivity(` bir çağrı
olarak, `startLFALeaderboardRewardWorker();` bir montaj olarak — varlık sorgusu
kördür) ve yazıcı dosyada bayrak sayar.

---

## 4 · KAZANIM EĞRİSİ — ölçüldü, uydurulmadı (nöbet Y3 her koşuda yeniden ayrıştırır)

`lfa.waterfall.ts:calculateDrop` — her kademe `min(base × combo × 0,0001 + base, 100)`,
zar `Math.random() × 100`, kümülatif eşik, ilk geçen kazanır. Taban toplamı
0,00009 + 0,0009 + 0,0099 + 0,0999 + 1,00 = **%1,11079** (`lfa.config.ts`;
`// 100%` yorumu yanlış — 1,00 = %1; LFA DONUK, dosyaya dokunulmadı).
Vuruşların **%98,89**'u boş döner (DURUM.md 2026-09-09 ara kalemi bunu dört
yüzeye yazdırdı).

⚠ Görev metni toplamı **1,11069** diye vermişti — toplama hatası (0,11079 +
1,00 = 1,11079). Nöbet Y3 ilk koşumda yakaladı; aşağıdaki sayılar doğru
toplamdan yeniden hesaplandı, alıntılanmadı.

| combo | çarpan | P(düşüş)/Omegatsu | beklenen ilk düşüş |
|---|---|---|---|
| 0 | 1,0 | %1,11 | 90. Omegatsu |
| 9.000 | 1,9 | %2,11 | 47. |
| 100.000 | 11 | %12,2 | 8. |
| **≥ 890.261** | ≥ 90,03 | ≥ %100 | **GARANTİ** (tek Omegatsu): `ceil((100/1,11079 − 1)/0,0001) = 890.261`. Görev metnindeki "≥ 890.330" yanlış toplamın yuvarlamasıydı. Sözlükteki "Onegetsu 1M" bu eşiğin üstündedir. |

Raf günlüğü: **gün 0** üç satırla açılır (kalıcı kayıt ya da misafir
bağlanma anında; koltuklar dolana kadar) · **ilk LFA satırı** combo mertebesine
göre 8–90 Omegatsu · **ilk yaldız** kimlik parçası TAKILIYKEN 25. zincir (sayaç
yalnız takılıyken artar) · **ilk rütbe satırı** en erken gün 2, 00:00 UTC.
Koltuklar dolunca raf BOŞ doğar — boş kaide grameri süs değil, gerçek bir durum.

---

## 5 · HAREKET / EFEKT — ne var, ne yok, ne park

**VAR (canlı, yeni değil):** kaide satırlarının tek atışlık varışı —
`RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(i)))`:
`reveal` = easeOut 0,22 s; `staggerDelay` = 0,035 × min(i, 6) → tavan 210 ms;
panelin 340 ms'inin İÇİNDE biter (iki animasyon değil TEK jest). Oynayan şey
yalnız opaklık 0→1 + 6pt dikey kayma. Boş kaidenin altın spot ışığı **statik**
`RadialGradient` (brandGold 0,13 → clear): bir kez birleştirilir, kare başına iş
sıfır.

**YOK:** `repeatForever` · `TimelineView` · `Canvas` · çıplak `withAnimation(` ·
`asyncAfter` · blur · gölge yığını · `Timer` (kardeş Y5 + bu nöbet ölçer).

**Kare bütçesi — dürüst hâl:** bu ekran **kare-başına-iş SIFIR** sınıfındadır
(statik gradyan + tek atış). **ms rakamı İDDİA EDİLMİYOR:** cihaz izi (iPhone
Air · 120 Hz · 8,33 ms) yok ve taban KIRMIZI — `karne/perf-taban-2026-08-22/OLCUM.md`
build 360: min fps **107** (kapı ≥110 ✗) · hitch **14,5 ms/s** (kapı ≤5 ✗).
Kırmızı tabana yeni maliyet sınıfı EKLENMEDİ; "muhtemelen ucuz" yasak (nöbet Y8:
`ms_iddiasi` ancak `olcum_kaniti` diskteyse dolu olabilir).

**Reduce Motion:** kayma 0 (`azHareket`), opaklık `honest` kapısında 0,12 s
çapraz-geçiş. Kapalıyken görünen BOŞLUK DEĞİL: aynı raf, aynı sayaçlar, aynı
kurallar — hareketin içinde bilgi yok.

**Yaşam döngüsü:** `onAppear { varildi = true }`; süregiden animasyon yok →
durdurulacak şey yok; yeniden girişte varış tekrar oynamaz (RDL yasası 1:
kalıcılık ile süre ters).

**Kutlama:** YOK — tören düşüş anında kendi host'unda yaşandı (`ItemDropPopup` /
Omegatsu sonuç kartı); raf kanıttır, töreni tekrar çalmaz; izole ses gürültüdür.

**PARK-OLCUM (üçü de kare-başına-iş sınıfı; içerik ve UX parkta değil):**
① kaide nefesi (4,0 s `breathPeriod`) · ② GILDED çipinde tek atışlık altın
süpürme · ③ rafa yeni düşen satırın ilk açılışta ayrı varışı (önce okundu-durumu
kanalı, sonra efekt). İnme şartı: önce/sonra HUD kanıtı (`FPSCounterHUD`).

---

## 6 · UX — nereye düşer, kaç dokunuş, boş durum, erişilebilirlik

- **Yüzey:** Profil çekmecesi → **PROOF SHELF** satırı → `KazanimSiciliView`
  (itilen ekran, kaydırmalı). Profil'den **1** dokunuş, yan menüden **2**,
  kökten **3** (yan menü tuşu → Profil → raf); Activity kahraman kartından 2.
  Satıra dokun **+1** → kayıt perdesi (`.medium/.large`).
- **Boş durum (altın standart: glif + başlık + sebep + kapı):** `circle.dashed`
  · **NOTHING EARNED YET** (EVENT: **THE DOOR IS BEHIND YOU** — "yakında" yalan
  olurdu) · *The shelf is free. The line on it is not.* · kapı **OPEN LASER
  FOCUS AGAIN** / **SEE THE BOARD**. Kural satırı kaide boşken de yazılı; altın
  spot statik; geri sayım YOK.
- **Hedef alanı:** her satır, kapı ve perde düğmesi `minHeight: 44` — normalize
  EDİLMEZ (HIG mutlak eşiği).
- **VoiceOver:** her satır ve kapı `.isButton`; satır etiketi = ad, hat adı,
  kaynak etiketi, GILDED; kapı ipucu `KokenKanali.sesliIpucu` (`koken.gate.hint.*`,
  sözlükten). EVENT kapısı kapalı → düğme ÇİZİLMEZ, "kapı arkada kaldı" cümlesi.
- **Kazanılan ≠ satın alınan (token düzeyinde):** kanıt **`Color.brandGold`**
  (kaide ışığı · kanıt çipi · GILDED · perde `kanit: true` alanı); nötr
  **`Color.brandMuted`** (nötr özet "N held · Held, not earned." · perde
  `kanit: false`). İki dil aynı gövdede buluşmaz (kardeş Y2 iki gövdeyi
  karşılaştırır; bu nöbet Y1 paket düzeyinde altını yalnız `kazanilan`a verir).
- **Raf ücretsiz:** yüzeyde paywall/abonelik/mağaza kapısı deseni 0 (nöbet Y9).
  Boş rafı saklamak hedefi gizlemektir.

---

## 7 · ÜÇ MERCEK — çürütme (F21 kapanışında koşmayan üç mercek bu tur koştu)

| mercek | ölçüm | hüküm |
|---|---|---|
| **IP / özgünlük** | §1 sözlüğü (17 terim) tüm Swift (654 dosya, yorumsuz) + iki Sicil tablosu + iki bekleyen dosya + bu belgenin işaretli bölümü dışı → **0 isabet**; glifler SF; adlar genel İngilizce | AYAKTA — alınan şey gramer, isim değil |
| **para etiği & kanal** | dört yazıcı rolüyle + çağıranıyla + 0 bayrak (§3); `kazanilmisMi = startsWith('EARNED_')`; `PURCHASED_*`/`GRANT_SUB` rafa düşmez (`KazanimSicili.raf` → `guard iz.rozetBasar`); raf yüzeyinde satın alma/abonelik kapısı 0; geri sayım/son şans 0; P1X ile alınabilir parça 0 | AYAKTA — satılmaz, kod kapatıyor |
| **performans & RDL** | hareket yalnız `RDLMotion.reveal`+`staggerDelay`+`honest`; `repeatForever`/`TimelineView`/`Canvas`/`withAnimation(`/`asyncAfter` 0; statik gradyan; ms iddiası yok; taban KIRMIZI ile tutarlı; park 3/3 | AYAKTA — ölçülmeden maliyet eklenmedi |
| **iddia doğruluğu (bonus)** | görev metni: "iOS 0 isabet" → BAYAT (59); taban toplamı "1,11069" → toplama hatası, gerçek 1,11079; "≥ 890.330" → 890.261; kardeş ağaç: ölü anahtar `sicil.empty.opening.title` | üç bayat/yanlış iddia düzeltildi, bir canlı kusur bildirildi |

---

## 8 · NÖBET + MUTASYON

**Nöbet:** `tools/numbers/kazanim_sicili_icerik_guard.py` — on bir yasa
(Y0 fail-closed + dedektör sınavı · Y1 kanalsız içerik yok · Y2 kanal kanıtı
canlı (rol + çağıran + bayrak) · Y3 eğri aynası · Y4 anahtar yaşar · Y5 IP
sözlüğü sıfır · Y6 sahte aciliyet + sakinleştirme yok · Y7 dil paritesi + [K]
· Y8 ölçülmemiş maliyet yok · Y9 raf ücretsiz · Y10 paket aynası).
Kardeş nöbetin ikizi değil; onun bakmadığı yere bakar (paketin iddiaları +
anahtar yaşarlığı + IP + paywall + md aynası).

**Mutasyon:** `tools/numbers/kazanim_sicili_icerik_mutasyon.py` — 11 mutasyon
+ 2 kontrol; yedek `reports/kazanim-sicili-icerik-mutasyon-2026-09-10/yedek/`.
Y4/Y9 mutasyonları **gölge yüzeyde** (canlı Swift'e dokunulmaz; kusurlu satır
yalnız kopyada düzeltilir, fark `golge-diff.txt`te; canlı M0 sonucu ayrıca
`m0-canli.txt`te — biri ötekini gizlemez).

**Karne (koşum sonucu aşağıda):**

<!-- KARNE-BASI -->
Koşum 2026-09-10 23:5x · `reports/kazanim-sicili-icerik-mutasyon-2026-09-10/`
(`m0-canli.txt` · `m0-golge.txt` · `golge-diff.txt` · `karne.txt` · `yedek/`).

| taban | sonuç |
|---|---|
| M0 CANLI ağaç | 🔴 KIRMIZI — tek ihlal Y4: `KazanimIzi.swift → "sicil.empty.opening.title"` EN/TR/enYedek'te YOK (kardeş hattın canlı kusuru; §0) |
| M0 GÖLGE yüzey | ✅ YEŞİL — yüzeyin 6 Swift dosyası kopyalandı, yalnız kopyada `opening → event` (fark `golge-diff.txt`); canlı dosyaya yazılmadı |

| mutasyon | yasa | beklenen | sonuç | derlendi | tek-yasa |
|---|---|---|---|---|---|
| M1 lore satırı kanalını kaybetti | Y1 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M2 kanal rolü sunucuda yok (`EARNED_SEASON`) | Y2 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M3 yaldız eşiği pakette 30 oldu | Y3 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M4 garanti combo görev metninin sayısına (890.330) döndü | Y3 | KIRMIZI | KIRMIZI (hesap 890.261) | ✓ | ✓ |
| M5 referans adı (§1 ①) EN lore'a sızdı | Y5 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M6 "SON ŞANS — süre doluyor" TR'ye girdi | Y6 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M7 TR bekleyen bir anahtarını kaybetti | Y7 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M8 `ms_iddiasi: 0.4` kanıtsız yazıldı | Y8 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| M9 raf `isPremium` kapısı arkasına kondu (gölge Swift) | Y9 | KIRMIZI | KIRMIZI | `swiftc -parse` ✓ | ✓ |
| M10 yüzey ölü anahtara başvurdu `sicil.gate.play` (gölge Swift) | Y4 | KIRMIZI | KIRMIZI | `swiftc -parse` ✓ | ✓ |
| M11 md canlı tabloyu yanlış alıntıladı | Y10 | KIRMIZI | KIRMIZI | ✓ | ✓ |
| KONTROL-1 JSON'a not alanı | — | YEŞİL | YEŞİL | ✓ | — |
| KONTROL-2 EN bekleyene YORUM içinde referans adı | — | YEŞİL | YEŞİL (yorum ayıklanır) | ✓ | — |

Geri alma doğrulandı (gölge nöbet yeniden yeşil; dört paket dosyası yedekle
birebir). Y4'ün canlı kanıtı mutasyon değil, canlı ağacın kendisidir: yasa bu
gün gerçek bir kusurda ısırdı.
<!-- KARNE-SONU -->

---

## 9 · KALAN — üretilmeyen ne, NİYE

| ne | niye | durum |
|---|---|---|
| kazanılmış unvanlar satırı | `identityTitleEarned` ayrı kanal DEĞİL — aynı `EARNED_*` kayıtlarının türevi (`leaderboard.service.ts`: unvan yalnız beş parçanın beşi de kazanılmışsa). Rafta ayrı satır, aynı kaydın ikinci görünümü olurdu. | YAPILMAYACAK |
| "Sezon 3 · Rütbe 12" etiketi / sezon dilimi satırı | canlı yazıcı YOK (cümle yalnız iki yorumda); istemcide üretmek kanıt uydurmak. Sezon dilimi = LEADERBOARD hattı (günlük/haftalık/aylık cron) ve etiketi sunucu yazar. | YAPILMAYACAK |
| bekleyen-ödül "!" rozeti (okunmamış satır) | okundu-durumu için alan yok (`seenAt` ne sunucuda ne lokalde); lokal saklama cihazlar arası ayrışır — önce kanal kararı | PARK-READER |
| kaide nefesi · yaldız süpürmesi · yeni satır varışı | ölçülmemiş maliyet eklenmez; taban KIRMIZI | PARK-OLCUM |
| lore + mantra adayının canlı tabloya montajı | tablo kardeş hattın elinde; `.pending` blok sahibine hazır | KARDEŞ HAT |
| `KazanimIzi.swift:159` ölü anahtar | kardeş hattın dosyası; tek satır (`opening` → `event`) | KARDEŞ HAT — bu nöbet Y4 kırmızı tutar |
| TR `sourceLabel` | cümleyi sunucu yazar; çok dilli etiket sunucu kalemi | PARK-SUNUCU |
| `bash tools/nobetler.sh` süit koşumu | süit daha ilk adımda duruyor: başka bir hattın **commit'siz** `tools/numbers/unvan_muhru_mutasyon.py` (23:15) keşif desenini (`sys.exit(main())`) taşıyor ve koşucu haklı olarak tümünü KIRMIZI kesiyor (TestFlight 347 dersi). Bu nöbet süitte KOŞMADI; elle koşuldu (0,2 s). Dosya o hattın; buradan dokunulmadı. | BAŞKA HAT — ana oturum bilsin |
