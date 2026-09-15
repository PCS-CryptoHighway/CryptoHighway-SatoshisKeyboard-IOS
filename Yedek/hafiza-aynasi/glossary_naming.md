---
name: Kanonik İsim Sözlüğü
description: Oyundaki her feature'ın TEK kanonik ismi ve eski isimleri — kullanıcı bu isimleri kullanır
type: project
originSessionId: 8c58c243-1f71-454c-8a6f-8b352a2cb4bb
modified: 2026-09-10T16:11:00.415Z
---
## Kanonik İsimler

| Kanonik İsim | Ne | Eski İsimler (kodda) |
|---|---|---|
| **Streak (DailyQuest)** | Günlük sinyal/quest sistemi | mission/, /intel, Signal, Mission |
| **ActivePosition** | Açık kaldıraçlı pozisyon | leverage/activeMission/, /active-intel, ActiveMission |
| **PositionOrder** | Bekleyen limit emir | leverage/deployment/, /processing-queue, Deployment |
| **Core** | Oyuncu cüzdanı/bakiye | memoryCore/, /memory-cores, MemoryCore |
| **rPNL** | Portföy analizi/kar-zarar | p1xelScore/, /pcs, MemoreCoreSnapshot |
| **Store** | Mağaza (IAP, gold, top-up) | caravan/, /caravan, CaravanItem |
| **Trade** | P2P item satışı | store/, /store, StoreItem |
| **ItemOrder** | Order-book item trading | marketplace/, /marketplace, TechNetwork |
| **LFA** | Tıklama aksiyon oyunu (tek oyun, nar gibi) | lfa/, /lfa |
| **Quantum Reforge** | Item yükseltme sistemi | refinement/, /refinement |
| **CHARACTER** | Kazanılan kimlik nesnesi (KEEPER · RUSHER · BREAKER) — yalnız rank/etkinlik ödülü, ASLA satılmaz/drop olmaz | (henüz kodda yok — F06 FAZ 1+) |
| **COSTUME** | Karaktere giydirilen görsel katman; doktrinin temasını taşır ("BUSHIDO Costume"); satın alınır ya da kazanılır | (F06 FAZ 1+; palet `DoctrineAtmosphere`) |
| **RELIC** | Doktrin hattının kazanılan eşyaları (`BUSHIDO_*` · `TEMPEST_*` · `TETSU_*` Item'ları) | doktrin item, "relik" |
| **LOADOUT** | Kuşanılan karakter + kostüm çifti (`UserLoadout { characterId?, costumeId? }`) | (F06 FAZ 2) |
| **DOCTRINE** | Hat + Order + relikleri — ANLAM KAYMASI YAPILMAZ (kostüm değildir) | doktrin, identity line |
| **ORDER** | Doktrin aidiyeti (Convergence/Feed/Vanguard); reliklerden türer | orders/ |

> 🔒 **Sözlük mührü (F06 FAZ 0.4, 2026-09-10)** — kaynak `docs/skill-doktrin-karakterleri-2026-08-11.md §3.6`.
> `KEEPER · RUSHER · BREAKER` **[K] sınıfıdır**: çevrilmez, iki dil dosyasında aynı ([66], 2026-08-23).
> `READER` bir **unvan** olarak kalır ([199]); "HACKER" karakter adı olarak KULLANILMAZ (ölçüldü: EN/TR/seed'de 0).
> Element **bir satırdır** (`Kr · Kripton`), bir ekran değil. "SET" DONUK (`SetCompletionHost` anlamı korunur).

> 🔴 **T18 (2026-09-07) — Reader: "Onun ismi Quantum Reforge".** Bu satır önce
> yalnız **Quantum** diyordu ve proje anayasası **Forge** diyordu; ölçüm ikisinin de
> shipped gerçekle uyuşmadığını gösterdi (oyuncu dilinde Forge 133 : Quantum 10 :
> Refine 49). Reader üçünü de reddedip **Quantum Reforge**'u koydu. Fiil hâli
> **reforge**. ⚠ Kapsam: hüküm oyuncunun GÖRDÜĞÜ adı bağlar; **anahtar adları**
> (`forge.*`) ve **sunucu klasörü** (`refinement/`) İÇ KİMLİKTİR ve değişmez —
> ayrıca **eşya adları** (`RefineMaster`) [K] mühürlüdür, mekaniğin adı değildir.
> Nöbet: `CryptoHighwayIOS/tools/numbers/quantum_reforge_adi_guard.py` (mutasyon 5/5).
| **Multiplayer** | Multiplayer oyun sunucusu | photon/, /photon |
| **Leaderboard** | Sıralama tabloları | leaderboard/, /leaderboards |
| **Badge** | Rozet slot sistemi | v3-badge/, /v3/badges |
| **LFALaser** | Pasif gelir sistemi | v3-tycoon/, /v3/tycoon |

## 🔴 DEĞİŞİM AİLESİ — dört ayrı kavram, dört ayrı ad (2026-08-27)

Bir "takas" sezgisiyle dört farklı sistem çağrılabilir ve **dördü de ayrı**.
Tek ad verilirse bir gün **yanlış tablo sorgulanır**.

| Ad | Ne değişir | Nerede |
|---|---|---|
| **Trade** | item **↔ Gold** (satış) | `store/`, `/store`, `StoreItem` |
| **ItemOrder** | item ↔ Gold, **emir defteri** | `marketplace/`, `/marketplace` |
| **P2PTrade** | **para birimi** ↔ para birimi (PCS/USD/USDT) | `p2p/trade/`, bugün `LFA_ONLY_LAUNCH` ile kapalı |
| **Barter** | item **↔ item**, para YOK, arkadaşa | `barter/`, `/barters` |
| **Gift** | item **tek yönlü**, karşılıksız, arkadaşa | `gift/`, `/gifts` |

⚠ **Hepsi `transferUserItem`den geçer** ve nakit→Gold kapısı (GEREK-1353)
**orada** durur — hiçbiri kuralı tekrarlamaz.

## 🔴 FightArena İKİ OYUNU BİRDEN ADLANDIRIYOR (ölçüldü 2026-08-27)

| Ad | Ne | Nerede |
|---|---|---|
| **DŌJŌ** | tek kişilik **ritim** oyunu (kata chart · ±150ms hit) | `features/fightarena/`, `/fight-arena` — `FIGHTARENA_ENABLED` **DB satırı hiç yok** ⇒ karanlık |
| *(legacy lobi)* | oda/katılımcı, kazananı **istemci** bildiriyor | `features/photon/fightarena/` — mount edilmiyor, audit CRITICAL |
| **Clash** | rekabetçi **kart maçı** (6 tur · 3 alan · bahis/çekilme) | `clash/`, `/clashes` |

⚠ `Clash` bilerek `FightArena` DEĞİL: aynı adı üçüncü kez kullanmak
karışıklığı üçe katlardı. Reader'a görünen etiket ayrı bir karardır.

## Terminal ≠ CryptoMarket (KARIŞTIRMA — kullanıcı 2026-07-24 düzeltti)
- **Terminal** = Gold↔item takas PAZARI; oyuncular tezgah/pazar açar (Merchant Zone / Caravan / Silkroad). Tab `MainTabView:293 → NewTerminalView()`; `MarketPlaceViewModel`. **Likidasyon/kayıp YOK** — burası ticaret/edinim.
- **CryptoMarket** = kaldıraçlı kripto TRADING (pozisyon/PnL/**likidasyon**); "it hurts more" burada. Tab `MainTabView:310 → CryptoView()` (Terminal klasöründe olsa da CryptoMarket ekranı); `PositionsViewModel`/`unrealizedPnl`/`openPositions`/`PnLCelebrationOverlay`. Ayrıca `CryptoMarket.swift` (View/Main/CryptoHighway).

## Para Birimleri
- **Gold** = GOLD item (envanterdeki item quantity)
- **$** = p1xBalance (Core/MemoryCore'daki ana bakiye)

**Why:** Kullanıcı bu isimleri kullanır. Kodda farklı isimler olsa da bu sözlük referans alınır.
**How to apply:** Kullanıcı "Streak" dediğinde = mission feature. "Store" dediğinde = caravan feature.

## Doktrin Karakterleri — üçlü (karar [66], 2026-08-23)

**`KEEPER` · `RUSHER` · `BREAKER`** — üç insan tipi, hepsi **[K]** (çevrilmez).

| Ad | Kim | Not |
|---|---|---|
| `KEEPER` | sabırlı inanan | eski adı `Reader`di; unvan `READER` ile karışmasın diye değişti |
| `RUSHER` | sabırsız inanan | değişmedi |
| `BREAKER` | yalancı bozguncu | eski adı `Hacker`dı; "hacker" tarif ettiği şeyi söylemiyordu |

⚠ **`READER` AYRI BİR ŞEYDİR ve KALIR** ([199]): The Reader'ın kendi kimliği,
bir karakter sınıfı değil. İkisini aynı sözcük sanmak bu kararın tam sebebiydi.

⚠ Karakterler **KAZANILIR** (etkinlik/rank), satılmaz. Satılabilir olan
**kostümdür** (BUSHIDO/TEMPEST/TETSU). Kod F7'de yazılır — F6 kapanmadan değil.
