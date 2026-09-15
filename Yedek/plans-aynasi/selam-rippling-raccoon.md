# KURUCU HEDİYESİ (keyboard early-reward · FOUNDER) — ölçülmüş durum + ana plana satır önerileri

ÖLÇÜM: 2026-09-03 · prod salt-okunur sorgu (ubuntu@api, `node -r dotenv/config` + prisma) + kod okuması (dosya:satır) · yazan: bu oturum (ana klasör, `main`)
**İndekse YAZILMADI** — tek plan kuralı (`PLAN.md` + `fazlar/00-INDEKS.md`); satırları kimin işleyeceği Reader'ın (çakışma kuralı: canlı hattın motoru `kusak-0`).
**Kod yazılmadı · prod'a yazılmadı · testler koşulmadı.** Bu belge plandır, icra değil.

## 0. Feature nedir (kanon)
Ücretsiz hediye = **FOUNDER** (ilk 10.000 · 3.000 Gold + FIRE_MASTER + KEYBOARD + REFINE_MASTER + ömür boyu Basic), ücretli pack = **GENESIS** ($4.99, prod'da bilinçli pasif). Kapsam dört parça: **sunucu** hediye + klavye kapısı (kaldıraç = klavye seviyesi + 1) · **iOS** iniş (kart · 403 CTA · giyme coachmark'ı · kurucu töreni) · **site** (`/founders`, COUNT MY SEAT, sayaç gizli) · **pazarlama motoru** (TestFlight public link 11.4 · ön-sipariş 11.6 · davet hakkı). Oyuncunun cümlesi (VAY): *"Kaydoldum, klavye elimde, masaya oturdum."* — ANINDA · OKUNUR · KİŞİSEL.

## 1. ÖLÇÜLMÜŞ DURUM (kanıt: §K)

| Parça | Durum | Kanıt |
|---|---|---|
| Sunucu hediye + klavye auto-equip (slot 1, gameSlug crypto) | **İNMİŞ** — prod `427e380` = main; son 30 günde e-postalı gerçek kayıt **7/7** hediye + **7/7** klavye takılı | K1 · `early-user-reward.service.ts:41,159-172` |
| Kontenjan | 18/10.000 (1 PREREG + 17 GENERAL) · ön-kayıt 3 → genel 9.997 · advisory lock (`:170`) · çapa 18 = hediye 18 | K1 |
| Misafir | 56/56 misafir hediye ALMADI (tasarım: `reward.service.ts:277-280`); bağlanınca `handleGuestLinked:309` verir | K1 · 4.8/6.31 için ölçüm notu |
| iOS iniş | KOD VAR (2026-07-05): `LongShortSheet.swift:83-85,353-379` kart + 403 CTA → `router.pushCryptoEquipment()` · `CryptoEquipmentView.swift:84` `startIfNeeded(.cryptoEquip)` · tur 2 adım `CoachmarkEngine.swift:381-393` · kurucu töreni `MainTabView.swift:955-1043` (`isEarlyAdopterGrant` + gerçek envanter, RealizePop, telemetri k:founder) · EN+TR dizeler · build 269-272 taşıyor. **KARE YOK** | kod okuması |
| Site ↔ sunucu | `/founders` vaadi (3,000 Gold · FIRE_MASTER, KEYBOARD, REFINE_MASTER · Basic for life · "counted by the server at signup") ↔ kod **birebir**; sayaç basılmaz (kanon) | K4 · `site.route.ts:183-211` |
| Sayaç API | `/stats/user-count` → `count: 88` (**57 misafir dahil**), `remaining: 9912`; gerçek hediye **18** → iddia yanlış, halka açık uç | K2 · `statistics.public.route.ts:41-53` |
| Klavyesiz kurucu | **3** hediyeli hesap (16 Haz ×2, 3 Tem ×1 — eski paket APS/OMEGATSU/FIRE) crypto masasına oturamıyor | K1 |
| Reward kuyruğu | **108 failed**: ORDER_CREATED 81 · USER_LOGIN 14 · SIGNAL_APPLIED 12 · USER_CREATED 1 (silinmiş kullanıcı, FK). 95'i Reader'ın 2 hesabı — kampanya penceresi bitince `processRewardTask` **throw** (`reward.service.ts:329-332`) → 5 retry → failed. Oyuncu kaybı yok; gerçek bir USER_CREATED hatası bu çöpün içinde **görünmez** | K3 |
| Kurucu e-posta listesi | `PreRegistration` **3** (14-18 Ağu; biri `gmail-testi`) · istek 3/3 COMPLETED (double opt-in var) · formda **rıza/KVKK/GDPR metni YOK** (`site.route.ts` grep: 0) | K4 · `10-pazarlama §1.3 D3/D7` |
| Davet hakkı (referral) | sunucu 0 · iOS 0 (grep) | `10-pazarlama §3.1/4` |
| Test altyapısı | canlı hat `kusak-0`: süit + `tools/test-baseline.json` taban kapısı + 16 reward testi (kontenjan yarışı, çapa, misafir musluğu) **VAR**. **Ana klasör** (prod'un indiği `main`): `.env.test` `dev` rolü local'de YOK, `crypto-highway-test` şemasız (0/157) → oradan süit koşamaz; prod `427e380` için test-gate kanıtı bulunamadı | K5 |
| Reader hesabı | hediye ✓ · envanterde 9 klavye · 1 takılı | K1 |
| Ana plan | `PLAN.md`/`00-INDEKS.md`de kurucu/klavye satırı **yok** (grep 0); ilgili mevcut satırlar: 11.4 · 11.7 · 4.8 · 6.31 · 3.12 · 26.41 | grep |

## 2. ANA PLANA ÖNERİLEN SATIRLAR (indeks formatı · numara = fazın sonraki boş numarası · ağırlık merdiveni 1>2>3>4>5>6)

**F20 · SESSİZ KAYIP AVI**
| alt-faz | ad | durum | kanıt | kaynak |
|---|---|---|---|---|
| 20.15 | **klavyesiz kurucu** — 3 eski-paket hesabına level-0 KEYBOARD (crypto slot 1 boşsa takılı; eski item'lar kalır; REFINE eklenmez — master sayısı zaten 3) · tek seferlik `src/scripts/backfill-keyboard-early-users.ts` (`--dry-run` → gerçek → sorgu 0) · deploy gerekmez | AÇIK(prod 2026-09-03: holdersMissingKeyboard 3/18) | `selam-rippling-raccoon.md §K1` | `memory/project_keyboard_early_reward.md` |

**F19 · SÖZLEŞME HİZASI**
| alt-faz | ad | durum | kanıt | kaynak |
|---|---|---|---|---|
| 19.10 | **kurucu sayacı iddia doğruluğu** — `/stats/user-count` misafir dahil tüm User'ı sayar (88) oysa koltuk = `earlyUserReward` (18); sayaç `earlyUserReward.count` (+çapa) olur; site basmasa da API halka açık ("A number we cannot prove is a number we will not print") | AÇIK(prod: count 88 · misafir 57 · hediye 18) | `§K2` | `statistics.public.route.ts:41-53` |
| 19.11 | **reward worker kampanya-sonrası throw → return** — `processRewardTask` kampanya yoksa `return` (retry değil); failed kuyruğu bir kez temizlenir; USER_CREATED hataları için ayrı alarm satırı | AÇIK(prod: failed 108, 95'i kampanya-sonrası gürültü) | `§K3` | `reward.service.ts:329-332` |
| 19.12 | **KEYBOARD seed metni ↔ kod** — seed "slot 3 · maxLevel 999" vs kod slot 1 · cap 11010; `resolveKeyboardMultiplier` docstring "999→1000x" eski (ağırlık 6) | AÇIK(kod) | | `item.seed.json:224-239` · `deployment.service.ts:41-48,88` |

**F11 · TRAFİK VE GELİR**
| alt-faz | ad | durum | kanıt | kaynak |
|---|---|---|---|---|
| 11.15 | **kurucu listesi gerçeği + rıza kapısı** — liste 3 (1 test): "varlık değil yükümlülük" sorusu kapanır (yükümlülük küçük); forma dil bazlı açık rıza metni + `/privacy` GDPR bölümü (D3/D7) — copy SKILL, Apple/hukuk eli Reader | AÇIK(prod: 3 kayıt · form: rıza metni 0) | `§K4` | `10-pazarlama-oyuncu-bulma-plani.md §1.3 D3/D7` |
| 11.16 | **kurucu inişi cihaz karesi** — kayıt → RealizePop töreni → Pro sheet "The road starts at 1x" kartı → Equip Keyboard → CryptoEquipmentView coachmark → 1x pozisyon; kod 2026-07-05'ten beri var, **kare yok** (`karne/f11/founder-*.png`) | AÇIK(kod var · kare YOK) | | `MainTabView.swift:955` · `LongShortSheet.swift:83` |
| 11.17 | **kurucu davet hakkı** (§3.1 sonuç 4) — her kurucuya 3 kod, iki taraflı oyun-içi ödül (öneri: davet edene +500 Gold, davet edilene ek teçhizat — kesin değerler Reader'ın), k-faktör ≥0.3 testi (k<0.15 → kapatılır); sunucu kod üretimi+doğrulama + iOS yüzey; bugün 0/0. **Reader hükmü 2026-09-03: "Evet, plana gir"** | AÇIK(kod: referral altyapısı 0/0 · ödül değerleri READER-EL) | | `10-pazarlama-oyuncu-bulma-plani.md §3.1` |

**Mevcut satırlara ölçüm notu (satır eklenmez):** 11.4 TestFlight public link → kurucu hediyesi TF hesaplarında **otomatik** (aynı kayıt yolu; 7/7 kanıtı) · 11.7 ön kayıt → PREREG rezervasyonu canlı (3 rezerve, 1 verildi) · 4.8/6.31 misafir → hediye musluğu misafire **kapalı** (56/56), bağlanınca açılır · 0.13 teslim hattı hijyeni → **prod `main`den test-gate'siz indi** (ana klasörde süit koşamaz) → deploy yalnız `kusak-0` kapısından.

## 3. SIRA (ağırlığa göre) ve KİM
1. **20.15** klavyesiz kurucu — sunucu hattı (`kusak-0`; süit + `--dry-run` + prod koşu + sorgu 0). Ağırlık 1.
2. **19.10** sayaç doğruluğu — sunucu hattı. Ağırlık 2.
3. **11.16** kurucu inişi karesi — iOS hattı ritmiyle (cihaz karesi → "telefona attım, bak" → ilerle → düz build). Ağırlık 2.
4. **11.15** rıza kapısı — site copy (SKILL) + Reader-el (hukuk metni onayı). Ağırlık 3.
5. **19.11** kuyruk gürültüsü — sunucu. Ağırlık 5. · **19.12** seed metni — ağırlık 6.
6. **11.17** davet hakkı — Reader kararıyla girer; girerse F11'de 11.4/11.6 ile aynı dalga.
7. Defter: `memory/project_keyboard_early_reward.md` (KAYNAK kökü) stale — "kalan adımlar" yerine bu ölçüm; kusak-0 işler.

## 4. READER HÜKÜMLERİ (2026-09-03 — Reader'ın kendi sözleriyle) + kalanlar
- **Plan sahibi:** *"kusak-0 yazsın"* → bu dosya teslim belgesidir; satırları `00-INDEKS.md`'ye **kusak-0** işler, bu oturum indekse/PLAN.md'ye/motor dosyalarına yazmaz.
- **Davet hakkı:** *"Evet, plana gir"* → 11.17 plana girer; ödül miktarları hâlâ Reader'ın (öneri satırda).
- Bilgi: kodda kurucu penceresine **zaman sınırı yok** (yalnız 10.000 sayaç) → "90 güne yay" kararı zaten karşılanıyor; aksini isterse söyler.
- 20.15 backfill: ekonomi/prod → ÖLÇÜM yetkisi; karar **YAP** (3 gerçek oyuncunun para kapısı kapalı, maliyet ~0, eski item'lar kalır). Veto Reader'ın.
- Şınav ritüeli bu oturumda sorulmadı (borç).

## 5. KUSAK-0 İÇİN TESLİM NOTU
- Kaynak: bu dosya (`~/.claude/plans/selam-rippling-raccoon.md`) — KAYNAK kökü altında, `indeks_kapisi.py` çözer; §K kanıt bloğu `kanıt` sütununa `selam-rippling-raccoon.md §Kn` olarak işaret edilebilir (İNMİŞ için yine kare/prod çıktısı kuralı geçerli).
- Satırlar §2'de indeks formatında; numaralar fazın sonraki boş numarası (20.15 · 19.10-19.12 · 11.15-11.17) — indeks bu arada büyüdüyse yeniden numaralanır.
- Mevcut satırlara notlar §2 sonunda (11.4 · 11.7 · 4.8/6.31 · 0.13).
- `memory/project_keyboard_early_reward.md` (KAYNAK kökü) stale: "kalan adımlar 1-4" yerine §1 ölçümü; kusak-0 günceller.
- Sıra ve sahip §3; hiçbir madde bu oturum tarafından icra edilmeyecek.

## K — KANIT (prod salt-okunur, 2026-09-03; hesap id'leri kısaltıldı, e-postalar maskeli)

**K1 — hediye/klavye/kontenjan** (`prisma` probe):
`seedCodes [FIRE_MASTER, GOLD, KEYBOARD, REFINE_MASTER]` · `preRegTotal 3 · reservedPreRegSlots 3 · generalSlots 9997` · `preregGranted 1 · generalGranted 17 · anchors 18` · `usersTotal 87 · recentUsers30d 63 · recentWithReward 7 · recentWithKbEquipped 7` · `rewardHoldersTotal 18 · firstGrantAt 2026-04-13 · lastGrantAt 2026-09-02` · `holdersMissingKeyboard 3` (em***@gmail 2026-07-03 · do***@icloud 2026-06-16 · ad***@gmail 2026-06-16) · `holdersWithKbEquipped 14 · holdersWithKbNotEquipped 1` · Reader (`UgNBrIc…`): reward true · kbInInventory 9 · kbEquipped 1 · son 30 gün hediyesiz 56 hesabın tamamı `email ""` + `items 0` (misafir); worker log: `reward.userCreated.guest_quota_paths_skipped` · aylık kayıt: 2026-04 15 · 06 3 · 07 6 · 08 61 (54 misafir) · 09 3 (3 misafir) · e-postalı hesap toplam 31.

**K2 — sayaç:** `GET https://api.cryptohighway.app/stats/user-count` → `{"count":88,"limit":10000,"remaining":9912,"isEarlyBirdActive":true}`; `getUserCount()` tüm User (misafir dahil).

**K3 — reward kuyruğu:** `getJobCounts` → waiting 0 · active 0 · completed 0 · **failed 108** · delayed 0. Tür×hesap: ORDER_CREATED|REAL 81 · USER_LOGIN|REAL 14 · SIGNAL_APPLIED|DELETED 11 · SIGNAL_APPLIED|REAL 1 · USER_CREATED|DELETED 1 (`Foreign key constraint failed for UserItem` @ `early-user-reward.service.ts:146`, 2026-08-05). Son 30 gün gerçek-hesap hatası 95: `th***@uzayzihin.com` + `uz***@gmail.com`; stack `internalError ← prismaProblems ← handleRewardEvent:265 ← processRewardTask:339` ("User campaign not found yet, retrying…"). FIRST_N_USERS kampanyası prod'da **yok** (külliyat [ORTA] `reward.service.ts:53-114` uykuda). Ömür boyu Basic aktif 15. Worker: online · restarts 57 · unstable 0 · uptime 2D.

**K4 — kurucu listesi + site:** `PreRegistration` 3 satır (2026-08-14 source null · 08-18 unknown · 08-18 `gmail-testi`); `PreRegistrationRequest` COMPLETED 3. `/founders` metni: "Three thousand Gold, three master items and Basic for life… a fixed number of seats, counted by the server at signup" · "FIRE_MASTER, KEYBOARD and REFINE_MASTER" · "Ten thousand seats exist in the code, not in a banner… this page does not show a number" · form: yalnız e-posta + COUNT MY SEAT; rıza kutusu/metni yok. Ana sayfa: "◇ THE FIRST TEN THOUSAND ◇ First 10,000 founders arrive with 3,000 Gold + full gear."

**K5 — test altyapısı:** local `\du` → yalnız `ustareader` (superuser); `\l` → `crypto-highway-test`, `chw-test-tmp`, `cryptohighway`; `crypto-highway-test`: `relation "_prisma_migrations" does not exist`, repo `prisma/migrations` 157; ana klasör `.env.test` → `dev:***@127.0.0.1/crypto-highway-test`. `kusak-0` `.env.test` → `***@localhost/chw-test-tmp`; `tools/test-baseline.json` (2026-08-29, "taban ARTAMAZ, deploy'un önünde durur"); `tests/reward/` 16 dosya.

## Bu oturumun yapmadıkları (bilinçli)
İndekse/PLAN.md'ye yazmadı · CEVAPLAR/DURUM'a yazmadı (başka oturumun motoru) · memory'yi düzeltmedi · script yazmadı · prod'a dokunmadı. Hepsi Reader'ın "kim işler" kararından sonra, o hattın ritmiyle.
