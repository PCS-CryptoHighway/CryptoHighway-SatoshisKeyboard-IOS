# KURTARILAN — iOS Bileşen Katmanı Envanteri (tam detay)

> Düşen Ajan 4'ün bir alt-ajanının tamamladığı bileşen envanteri. Kök: `CryptoHighwayIOS/CryptoHighway/`. Hariç (başka ajanda): Auth/, MainTab/, Welcome/, Tutorial/. Ortak altyapı: hemen her kutlama `CelebrationExclusion` bayrak kafesiyle çakışma önler, `EffectsSettings` (popsOn/flashesOn/glowOn/screenShakeOn/intensity) kapılarına tabidir, `repeatForever` yasağı ve "tören zamanlamasına dokunmak YASAK" mühürleri yaygın kanondur. Kimlik tek kaynağı `IdentitySet`.

## Components/Animations/ — kutlama/tören motoru (14 dosya)

**PnLCelebrationOverlay.swift (957)** — Kanonik feedback dili "RealizePop": TÜM görsel geri bildirim tek animasyonla konuşur (tam-ekran softLight accent flash + merkez monospace hero + rise/fade). İki giriş: `.positionClosed` (PnL, 6 yayıncı) ve `.realizePop` (genel). Şiddet merdiveni `RealizeMagnitude`: subtle/medium/strong/massive → font 28/34/40/46pt, scale 1.1/1.3/1.5/1.8, flash 0.08/0.15/0.22/0.35, glow 4/8/14/22 (145-176); miktar eşikleri <100/<10K/<1M/üstü, PnL% eşikleri <5/<50/<200/üstü (325-332). Hero "$" değil P1X sembollü ("SEMBOL SINIRI": dolar yalnız gerçek para, 334-340). Likidasyon="LIQUIDATED/LİKİDE OLDUN"+`lessonLine`; tek-seferlik **firstHurt**="THE FIRST FALL/İLK DÜŞÜŞ", simetriği **firstTriumph** (kâr≥strong)="THE FIRST EDGE"; süre 2.6s (normal kâr 1.4, likidasyon 1.8, zarar 1.2; 364). Çapa cihaz-yerel UserDefaults — bilinçli mühürlü kusur (264-309). `hurtShake`: yalnız likidasyonda (TraumaScale.liquidation, pnlUsd/4000). **heatBand**: kârlı kapanışta "×3 ASCENDING → ×5 UNCHAINED (amber) → ×8 UNSTOPPABLE (köz FF6B2C)" (588-619). **Deed Stamp** finisher (.massive kâr): BUSHIDŌ tek çapraz katana, TEMPEST çatallı çift bant, TETSU yatay örs slam (648-674)+unvan damgası+doktrin sting+imza haptiği (214-245). `ClosePopDedup`: aynı kapanış çift pop atmaz (30s TTL; likidasyon ASLA susturulmaz, 78-118). Sinyaller: `.founderFirstWinCandidate`, `.identityClaimCandidate`, `.dojoReturnCandidate`. Ses: pnlGain merdiveni win/combo/success/rare, pnlLoss'ta rare+heavy+warning (900-956).

**AchievementCelebrationOverlay.swift (578)** — `.achievementUnlocked` ilk-kez eşik aşımında tam-ekran rozet: 0.55 perde + kategori renginde radyal glow + trim ile çizilen dış halka (12 tik) + SF ikon + "◇ ACHIEVEMENT UNLOCKED ◇"; opak `deepNavy` metin plakası (428-475). `isMilestone`=TROPHY SLAM: ekran sarsıntısı (TraumaScale.achievement=0.50), 16 ışın, şok halkası, badge punch 0.6→1.28→1.08, "◇ MILESTONE ◇", worn sting + 0.35s sonra .win; dwell 5s (normal 3.5s). CONTINUE butonu `ctaRoute` ile varışa döner (Convergence→"ENTER THE HALL"→Order Hub). Host: Omegatsu/PurchaseAscension/DailyReturn açıkken payload beklet-replay, `packRevealActive` karşılıklı gate.

**ItemDropPopup.swift (778)** — Item drop, 5 kademe: basic=üst toast (2.2s), normal=kart (2.8s), paragon (+6 partikül, 3.4s), ancient (+Diablo loot beam 2pt şaft, 4.0s), primalAncient (kırmızı, glow 0.30, 12 partikül, 3 aşamalı haptik, 5.5s). CHAOS SPLIT-REVEAL (Brawl Stars): ikon önce KARALTI (colorMultiply 0.22), tier-ışık dikişi kademeli parlar, reveal'da dikiş 24× ikiye açılır; anticipation nadirlikle uzar 0.25/0.45/0.65/0.85s (710-719). Reveal sırası: önce NADİRLİK (T+0.12), 0.4s sonra içerik. **Set ilerleme şeridi**: doktrin setindense "N/5" (381-398). Köprü "YOURS · SEE IT IN INVENTORY" DOKUNULABİLİR → envanter (43-71). "YASAK" mührü 6 kez.

**PackRevealHost.swift (463)** — MONEY IN teslim töreni: satın alınan paketin BİLİNEN içeriği taç töreninden SONRA iner — "DELIVERED/TESLİM EDİLDİ", Gold amber count-up (+X GOLD; brandGold DEĞİL — kazanılmış-altın kanonu), item'lar 0.25s stagger, kapanış t+1.8s. Mystery-box değil: rigged reveal/şans yok. Abonelik first-grant Gold: Basic 1.500 / Premium 4.000 / Pro 22.500 / Ultimate 225.000 (eski 10M Ultimate 44× fazla-iddia mührü, 147-191). Kapanışta `grantsLFABuff==true` → `.dojoHandoff` (yalnız Premium/Pro/Ultimate). Gate: coronation/omegatsu/drop/achievement/sheet/disclaimer açıkken 12×0.5s retry.

**PurchaseAscensionHost.swift (269)** — Her gerçek satın alma TAÇ GİYME: ekran kararır (0.72), tier renginde ışık sütunu + bloom + 16/24 ışın burst + `crown.fill` spring, başlık ("PREMIUM ASCENDED"). rank≥2=supernova: 24 ışın, sarsıntı TraumaScale.supernova=0.85 (normal purchase=0.40), dwell 3.2s. Ses: worn sting ?? .win. **Order-tanıklık satırı** (yalnız gerçek harcama+worn+server-truth): "MARKED AMONG THE <N> <UNVAN>" / "THE VANGUARD WITNESSES THIS ASCENSION", T+0.85 (140-151,264-267). Bu host bilerek exclusion OKUMAZ — kafesin tepesi (59-93).

**DojoHandoffHost.swift (185)** — LFA buff'lı alım sonrası alt CTA pili: "PROVISIONS LANDED / ERZAK İNDİ" + "Return to the dojo" + chevron; tap→streak tab (LFA kökü), 6.5s auto-dismiss, swipe-down kapatır. Dōjō kökündeyse açılmaz; meşgulken 12×2s retry.

**ForgeAnimationOverlay.swift (541)** — Quantum Forge sonucu. Başarı: t+0.5 partikül + item 1.3× + şok halkası (yeni tier renginde), tier atlamasında dikey ışın süpürmesi + "PARAGON/ANCIENT/PRIMAL ANCIENT <item>!" + "TIER UPGRADE!"; Ancient/Primal'da worn sting, Primal Ancient'ta ikinci çan + 5 heavy haptik. Başarı satırı "STRONGER · WEAR IT NOW" → onEquip köprüsü. Iska: kırmızı flash + X + shake + "MISS/ISKA", **costLine**: fiilen ödenen P1X/GOLD/BOOST SCROLL tam sayı + uygulanan şans yüzdesi (yuvarlama yok, 237-285) + worn doktrin cümlesi + "BACK TO THE ANVIL".

**MarketAttackOverlay.swift (245)** — Trade fill patlaması: `.tradeExecuted` ile Bull=2 çapraz yeşil slash, Bear=3 pençe izi; merkezde "NX" (46pt, 1.8×→1.3 pop) + kademe künyesi (tier renginde). Renk: worn accent varsa o; yoksa kaldıraç-RGB (long ≤100 beyaz→yeşil, >500 turkuaz; short kademeli kırmızı, 156-167). Hit-test kapalı; ~0.4s.

**TimeMachineAnimation.swift (38)** — Lottie "TimeMachine" loop + PageTitle overlay; `finish()` callback. Yükleme geçişi.

**TraumaScale.swift (165)** — Sarsıntı merdiveni tek sözlük: orderOpenBase 0.22 → purchase 0.40 → liquidationBase 0.45 → achievement 0.50 → orderOpenCap 0.55 → massiveGain 0.60 → mugetsuPeak 0.70 → liquidationCap 0.72 → supernova 0.85 (tavan). `orderOpen(lev)=min(0.55,0.22+lev/400)`, `liquidation(riskUsd)=min(0.72,0.45+|usd|/4000)`. DEBUG'ta monotonluk self-test.

**TraumaShake.swift (93)** — `.screenShake` GeometryEffect; trauma² sönüm, travel=mag×24pt×intensity (likidasyon ~14.5px, coronation ~17px), 0.42s tek atış; reduceMotion + screenShakeOn gate.

**BalanceDeltaWatcher.swift (151)** — Görünmez leaf: cüzdan P1X/GOLD ARTIŞINI izler → merkez "+X P1X/GOLD" + "EARNED" realize pop (tam sayı). Leading-throttle + 1.0s coalesce; azalışlar bilerek sessiz.

**AchievementWatcher.swift (64)** — Görünmez leaf: wallet/items/streak/`.gameActionPerformed` değişiminde `AchievementsViewModel.recompute` (1s debounce; LFA'da 20+/sn WS donduruyordu).

**OrderContributionToastHost.swift (73)** — Omegatsu WS sonuçlarından Order katkısı biriktirip alt "ORDER +N" çipi (flame ikonu); server aynası: omegatsu +1, drop +2; 2s söner. Order yoksa görünmez.

## Components/Identity/ — 3 kimlik hattı (5 dosya)

**SetCompletionHost.swift (439)** — **`IdentitySet` enum'unun TEK KAYNAĞI** (20-164). Üç hat, 5'er kod:
- **bushido**: BUSHIDO_ZANSHIN_BLADE, ENSO_BRUSH, MUSHIN_KEYS, FUDO_EMBER, IKKEN_TAIKO — unvan **"STILL HAND"** — mantra **"Stillness is speed. — The Reader"** — accent **D9A441** (altın) — sting `.bushidoTaiko` — haptik: tek keskin heavy.
- **tempest**: TEMPEST_RAIKO_FANG, ARASHI_KEYS, KAMINARI_DRUM, DENKO_COIL, SUSANOO_BANNER — unvan **"STORMBORN"** — mantra **"Don't measure the storm. Be the storm. — The Reader"** — accent **35E0FF** (cyan) — sting `.tempestDrum` — haptik: heavy + iki light (çatallı şimşek).
- **tetsu**: TETSU_ANVIL, HAMMER, CHAIN, BRAND, CORE — unvan **"UNBROKEN"** — mantra **"It is going to hurt more. — The Reader"** — accent **E0562B** (turuncu) — sting `.tetsuAnvil` — haptik: heavy ×2 (örs iki kez).
`isComplete` SAHİPLİKTEN (kuşanmadan değil — REJECTED-BY-DESIGN mührü + nöbet, 128-163); `refreshSetCompleteBridge` 5/5 durumunu `identitySetComplete(+For)` UserDefaults köprüsüne yazar. Tören (SetCompletionCeremonyView): hat başına ömürde bir — 5 relic yay diziliminde stagger reveal, soldan sağa "devre yakma" çizgisi + nabız, **brandGold 30pt unvan**, "◇ SET COMPLETE ◇", "Title earned — it will stand on your profile.", doktrin cümlesi; sting+heavy, 0.45s'te .win + imza haptiği; 4s auto ya da tap.

**DoctrineInvestitureHost.swift (263)** — THE INVESTITURE: equip yolunda hat GEÇİŞİNDE (`.doctrineInvested`) tören — doktrin flood + flash, amiral relic ATEŞLENİR (12 ışın + spring + glow flare), "◇ THE PATH IS WORN ◇", "YOU NOW WALK THE BUSHIDŌ/TEMPEST/TETSU", **journeyLine**: "N days of watch · a chain of M" (veri yoksa satır yok), 5/5 ise brandGold unvan çipi. Sting + imza haptiği T+0.15; ~2.4s. `.doctrineArenaIgnite` bildirimini tanımlar.

**IdentityClaimCeremonyHost.swift (112)** — MİSAFİR isim töreni sunum kararı: `.identityClaimCandidate` (ilk Omegatsu/ilk manuel kapanış) → sunucu `isCeremonyReady` (hak SUNUCUDA: identityNamedAt) → sheet. 15×2s retry (tanık BullMQ ile asenkron); oturum başına bir sunum.

**IdentityClaimSheet.swift (332)** — İsim verme: "THE NAMING/İSİMLENME" + "Claim your name." + "You made one. Now name yourself." (The Reader); canlı Available/Taken/ağ-hatası; CTA "Seal the name"; ilk isim bedava, rename Gold bedeli sunucudan. Başarıda mühür kartı: checkmark.seal + "Sealed." + ad + "The board carries this name from now on." (1.8s). 6 vakalı arıza sözleşmesi — her hata ilerleten aksiyonlu (258-305).

**IdentityRevealHost.swift (296)** — Primal/Ancient Omegatsu zirvesinden 4.5s sonra sahip OLUNMAYAN hattı tanıtan kart (hat başına ömürde bir): "◇ A NEW PATH REVEALED ◇" + amiral relic + hat adı + doktrin cümlesi + "N relics forge the <UNVAN>" + **EXPLORE THE LINE** (→Terminal, amiral relic pair'i seçili) + NOT NOW + "No timer. The dōjō does not rush." Sting çalar ama imza haptiği BİLİNÇLİ yok — tanışma≠kuşanma (96-113).

## Components/LFAGame/ (14 dosya)

**LFAOmegatsuResultHost.swift (1407)** — "CHAIN COMPLETE" sonuç modalı. Tören kapısı `ceremonyEngaged`: boşken body boş Group (30 APS tap re-render maliyeti sıfır, 149-167). Giriş: tier kutlaması — Primal: rare+3'lü haptik+kırmızı flash 0.15; Ancient: turuncu 0.13; Paragon rare; Normal/Basic success (1142-1182). Kart: tier şeridi + "CHAIN COMPLETE" + anti-cheat dürüstlük satırı "THIS RUN DID NOT COUNT FOR RANKING / BU KOŞU SIRALAMAYA GİRMEDİ" (yalnız `ranked==false`, 619-627) + **TRY AGAIN bandı**: "◇ THAT WAS ONE ◇" eyebrow + 24pt "TRY AGAIN" hero + dönen mantra (14 [K] havuzu: "700 attempts. 701 wins…", "Numbers are limits. You are not a number. — The Reader" + kazanılmış MantraVault, 114-146) + "chain #N" çipi. İlk streak==1'de "DAY ONE" + "Show up tomorrow to keep it alive" (cihazda tek sefer). Muhasebe töreni: SCORE/PEAK APS/STREAK kolonları 0.35/0.55/0.75s sırayla iner, count-up 0.7s, T+1.05 settle underline + **unvan damgası**: skor<40 "CLEAN CHAIN", <100 "APEX CHAIN", ≥100 **"MUGETSU · <DOKTRİN>"** (1384-1393) + gerçek rekorda "◆ NEW PEAK · MVP ◆" + SessionHeatTracker (×3/×5/×8). **MUGETSU zirvesi (skor≥100) beceriye bağlı, kimliğe değil**: kuşanmamışta da nötr mantra + cyan flash 0.11 + tam-ekran çapraz süpürme + mugetsuPeak sarsıntı (1319-1368; %92 kuşanmamış prod ölçümü). Auto-dismiss YOK (Z-02): "The chamber is still open — tap to continue." Omegatsu skoru eşiği sunucuda 1.000.000. Footer "LASER FOCUS AGAIN".

**FocusChamberEnvironment.swift (844)** — Doktrin DÜNYASI (tam-ekran arka plan, hit-test kapalı, tap zone'un altında). Üç dünya: BUSHIDŌ "The Still Dōjō" (altın; ışık huzmeleri + tatami, 20 mote), TEMPEST "The Storm" (cyan; 2-3 şimşek + ıslak zemin, 24 mote), TETSU "The Forge" (turuncu; örs ısısı + kor hattı, 26 mote); kuşanmasızda nötr cyan "chamber" (12 mote) — `neutralWorld` yalnız LFA Play. Coşku `ChamberPhase` idle/active/ultimate/omegatsu → 0/0.42/0.72/1.0. `bossActive`: tünel vignette; `anticipating`: "tutulan nefes" glow %22 dimlenir, ateşlenince snap (174-187). Merkezde **ChwWarpEmblem**: Logo.svg birebir 3 halka; ring 2&3 zıt döner (82°/s), oyunun HERHANGİ yerine tap→yön değiştirir (`GlobalTapMonitor` pencere-seviyesi pasif gözlemci), `driveEnabled` iken tap hızı derinlik besler. `AmbientGate.legacyLoopAllowed` (ambientOn+!ReduceMotion+!LowPower) kapılı. Mote blur'u kaldırılmış (kare başına ~10-12 offscreen pass hitch, 532-556).

**DoctrineAtmosphere.swift (218)** — Dünyanın hafif STATİK tüm-sayfa versiyonu (~87 çağrı yeri): doktrin gradyanı + üst accent glow + plusLighter wash + alt köşe glow + vignette. `etkinSiddet = intensity × ustalıkÇarpanı × zincirÇarpanı`: 5/5 set 1.14, streak ≥7 gün 1.05 / ≥30 gün 1.10 (tavan 1.254; kuşanmasız/0 zincir → piksel-birebir nötr, 86-132). `DoctrineBarTint`: sticky şeritler için düz doktrin orta tonu.

**DropMultiplierLockedOverlayHost.swift (291)** — Ultimate'ta consumed_combo kilitlenince üst banner: "DROP LOCKED" + ×N combo count-up; çarpan sunucu aynası `1 + combo×0.0001` (eski `max(1, combo×0.0001)` 10K altı hep "1×" gösteriyordu; fix 244-269). 6.0s fade (Ultimate→Chain Complete ~6.1s parite). Tier yüzdeleri K4 ile SÖKÜLDÜ.

**LFAMultiTouchSurface.swift (148)** — UIKit `isMultipleTouchEnabled`: 4 parmak = 4 bağımsız tap callback (Cytus II/Phigros); ≥30pt hareket=swipe (Dash). Zone-agnostik.

**LFAOnegetsuOverlayHost.swift (26)** — Scoped leaf: `lfaStore.isOverlayVisible` iken OnegetsuOverlay mount.

**LFADamageBurst.swift (90)** — Combo +N deltaları merkez realize pop'a: leading-throttle + 0.28s coalesce; tier banner sırasında `suppressUntil` susturur. `formatToShortNumber` (HALF-UP yasak).

**TierAnnouncerWatcher.swift (107)** — Global combo-tier spikeri (LFA Play + Activity tek kaynak): tier-UP geçişinde ses merdiveni (massive: success → legendary+: rare+heavy+worn sting), MASSIVE(1K)+ merkez proklamasyon banner. Sessiz-seed: ilk WS değeri ilan patlatmaz.

**LFAPairSelectCard.swift (338)** — LFA mode gezinme kartı + sheet: 6 mod (Core "scope", Hub, Laser, Equipment, Rank, Information) iki grupta (PLAY: core/laser; MANAGE: kalanlar); rotalar `LFAModeRouter`. `.lintel` kroması. `authenticCard()` ortak modifier burada.

**LFAScoreView.swift (91)** — "Best Score" mini kutusu: #rank + kısaltılmış skor; ZERO LAW — 0'da gizlenir.

**LFASelectionCard.swift (74)** — Jenerik başlıklı tek-seçim listesi.

**LaserFocusLine.swift (48)** — Dekoratif yatay lazer çizgisi (4 katman beyaz glow).

**CryptoMarketEquipSection.swift (187) / LFAItemEquipSection.swift (210)** — 3'er equip slotu: dolu slot TierFrameView + isim, boş slot kesikli "+"; tap→Swap/Unequip dialog veya picker sheet. LFA boş-envanterde EmptyListView→pushLFAPlay.

## Components/Signal/ (13 dosya)

**LFAButton.swift (594)** — LFA'nın 3 tuşu (130×55; Activity 240×70): CENTER normal tap (ultraThinMaterial disk + worn-accent tint + ripple), LEFT Ultimate (canUltimate: amber glass + glow halo + bounce + sheen; üstünde combo "NX" — endgame renk merdiveni 1K turuncu → 10K kırmızı → 100K magenta → 1M menekşe → 10M mor → 100M altın → 1B+ beyaz, 85-96), RIGHT Omegatsu/Onegetsu (mor cam; kapalıyken "ONE · <bedel>"). Görsel butonlar hit-test kapalı — giriş `LFAMultiTouchSurface`ten (x<%30 sol / >%70 sağ / orta; swipe=Dash). Sürekli pulse söküldü (120fps).

**OnegetsuOverlay.swift (275)** — Omegatsu boss fazı "silence": bembeyaz ekran + siyah sonsuz lazer (0.08s) + toz; beyaz 3.2s'de söner, lazer 2.5s. MultiTouch: tap=Onegetsu/Normal, swipe=Dash(+3 APS). **Bölge ayrımı K-LFA-1**: Onegetsu 1M P1X ister, %88 karşılayamıyor (medyan 3.000) → yalnız sağ ⅓ VE bakiye yetiyorsa Onegetsu; aksi Normal (12-26,112).

**RingChart.swift (52)** — Yarım-halka çift progress (sağ yeşil/sol kırmızı ayna, 0-0.4 trim).

**TruePositionCard.swift (141)** — "True Position" sinyal kartı: **Execute** butonu (kilitliyse lock ikonu), yürütme sayacı, %-dağılım satırları, açıklama.

**SignalStreakBar.swift (161)** — Streak çubuğu: gün pili (ZERO LAW: 0'da "DAY ONE"), Lv.N rozeti (Bronze/Silver/Gold; 3=brandGold), XP pili (0'da "NOT YET XP"). 316/640 eşik aynası ÖLÜ KOD olarak sökülmüş (27-57).

**BarbellToggleCard.swift (148)** — "Barbell Mode" toggle: açık "10% market risk active"; kapatma onayı "Turning off Barbell will close all open positions."; strategyMode BARBELL/MISSION_FOLLOW.

**CenterZeroBar.swift (79)** — Merkezden dolan çift-yön Canvas bar.

**Probabilities.swift (229)** — 3 panel: Macro Environment (mtpi dikey bar + veri-türevli hüküm, eşikler ±0.5/0, 32-47), Medium MTPI halkası, Long LTPI halkası.

**TrendChart.swift (42)** — signalArrow + CenterZeroBar + ölçek etiketi.

**SignalHistorySection.swift (274)** — "Streak History" listesi (varlıklar + Entry/Exit + Streak PnL / Your PnL renkli); hata Retry'lı; boş durum: glif+başlık+sebep+koşullu CTA.

**SignalLeaderboardSheet.swift (262)** — "Streak Leaderboard": Streak/Executions sekmeleri, madalya rozetli satırlar; SEN worn-accent'le yanarsın; top-50 dışıysan altta "You #N".

**SignalPositionsList.swift (54)** — PositionsListCore + WS PnL aboneliği.

**SignalReactionsBar.swift (120)** — 3 tepki butonu: sunucu emojiler (⚡️🪖🔥) render SF Symbol (bolt/shield/flame); sayaç + bounce.

## NewComponents/Activity/ (15 dosya)

**CharacterHeroCard.swift (708)** — Activity kalbi "evim" hero'su: rank eyebrow **UNSWORN → ASPIRANT → "◆ THE ◆"** (5/5), büyük unvan (34pt; 5/5'te brandGold), **masteryRecord**: dominant achievement epithet'i — "MASTER OF THE CHAIN / KEEPER OF THE FLAME / HAND OF THE FORGE / LORD OF THE VAULT / KEEPER OF RELICS" (≥2 sınav; 105-153). Avatar: prestij çerçevesi (unsworn hairline → doktrin ring → 5/5 gilded double-ring + 4 köşe gem) + AmbientBreath. Stat pilleri (→StreakHub, →Wallet; streak 0'da "DAY ONE"; P1X aşağı yuvarlanır). **THE CHRONICLE anıtı** (DeedsMonument): ≥2 all-time rekor taş kaidede — **DAY WATCH · CHAINS · PEAK COMBO · PEAK APS · PLAYS**; kaide deed sayısıyla genişler; yeni rekor kazıma parıltısı + "▲ NEW" (72 saat); tap→UserStats. Loadout: 5 slot, footer 3-4/5'te "◇ N RELICS FROM <UNVAN> ◇", kuşanmamışta "FIVE SLOTS · NONE CLAIMED".

**HeaderView.swift (799)** — Legacy sarmalayıcı → kompakt üst bar (~35 ekran): sol **GOLD + P1X hücreleri** (GOLD tap→CurrencyPrimerSheet — bakiye okuması satın-alma butonuna dönüşemez GEREK-0872; <10 Gold'da "GET GOLD" mikro kapsül; P1X tap→Wallet), orta kapı: "**LFA(TERMINAL(MARKET))** kapsama notasyonu · LINKING/N ONLINE/RECONNECTING · STREAK Nd/DAY ONE" + CompactTitleSigil (3 segmentli derinlik çubuğu) + PulseRootDot; tap→sidebar. `ChainNesting` whitelist tablosu (703-724).

**InstantComboView.swift (505)** — Activity'ye gömülü LFACore kartı: idle "the chamber is open. tap to begin" + WIIFM "Tap chains. Earn drops."; oynarken "AGAIN?" + combo sayacı ("13X LFA") — tier renk merdiveni LFAPlayView ile senkron (438-461). Kart tap: canOmegatsu→sendOmegatsu, canUltimate→sendUltimate, değilse sendNormal; drag≥30pt=Dash; her vuruşta çift pump + `.chwWarpPulse`. Cam tint: idle worn accent, Ultimate amber, Omegatsu mor. Sağ üst köşede doktrin imzası + brandGold unvan çipi. First-tap "First combo. It counts." (maks 3 kez).

**QuestStripView.swift (332)** — "DAILY OPS" görev şeridi (dark-launch: server kapalıyken SIFIR iz): görev satırı = progress halkası ("N/M" ya da "TO 5") + başlık + sağda durum — tamamlanmamışta "+Ng" + **GO/GİT** ışınlanma tuşu (OMEGATSU_COMPLETE/LFA_DROP→LFA, TRADE_COMPLETE→Trade), tamamlandıysa brandGold "CLAIM +N GOLD", claim'de ✓ morph. Board temizse "cleared" mührü + **kadans sayacı** ("next board HH:MM").

**GameModulesCard.swift (74)** — "GAME MODULES" (arena available ise): gamepad + "DŌJŌ LIVE" çipi→pushGamesHub; değilse sıfır iz.

**LFAActivityCard.swift (260)** — LFA nav kartı: full (HoloFrame mor, "FOCUS LOOP" + "Laser Focus Again" + "Train sustained attention. Earn Gold drops." + READY rozeti + "ENTER →") veya compact. "GAMEPLAY ONLY" çipi bilerek yok.

**LFABadgeSection.swift (292)** — "SET BONUS": 0/3'te davetkâr katlanmış (3 kesikli yuva + "equip 3"→CoreSettings); doluysa N/3 + progress (3/3 altın) + checklist + aktif rozet (pasif çarpanlar "Nx") ya da kilitli.

**LFAEquipmentSection.swift (219)** — 3 premium slot: LFA (→CoreSettings), TERMINAL (**SEALED** rozeti — varış yüzeyi yok), PRO (→CryptoEquipment); altta P.N / COMPLETE / N/3 / "TO 3".

**LFASlashFX.swift (306)** — Her tap'te doktrin lazer/slash: BUSHIDŌ vesica katana / TEMPEST çatallı şimşek / TETSU 1.7× kalın darbe + şok halkası; impact yıldızı + doktrin renk flash. Tetik `lfaStore.slashTrigger` + `.doctrineStrike`. Maks 5 eşzamanlı (FIFO), ömür 0.5s, `slashOn` kapılı.

**ActivityPnl.swift (143)** — "PNL 24h/7d" → pushPnlAnalysis; kısaltılmaz (`TrueScale.exactMoney`), yeşil/kırmızı, yüklenirken "--.--".

**CryptoMarketActivityCard.swift (213)** — Market kartı (HoloFrame cyan): "Simulated leverage. Virtual coins. No real money…" + "GAMEPLAY ONLY" çipi + "N OPEN/NOT YET OPEN" pili + "OPEN MARKET →" + disclaimer (Apple 2.1).

**DailyChallengeActivityCard.swift (230)** — "DAILY OPERATION" (HoloFrame turuncu): modifier başlık/açıklama + **ödül çarpanı çipi** (yalnız ≠1; çarpan 0.5 "+%50 bonus" DEĞİL, ikiz-ekran fix 93-105) + canlı UTC countdown + "ENTER →"; challenge nil'se sıfır iz.

**DailyReturnActivityCard.swift (167)** — "DAILY RETURN": claimable → brandGold "READY", değilse ✓ + "TOMORROW" önizleme + yerel açılış saati; server kapalıysa sıfır iz.

**OrderPresenceCard.swift (112)** — Order aidiyet kartı (yalnız üye): "YOU ARE THE STILL HAND/STORMBORN/UNBROKEN" + "N strong · your order #R · your P" + canlı feed teaser→pushOrderHub.

**PnLInfoCard.swift (77)** — Analiz metrik kartı: eyebrow + 22pt mono kahraman değer (signal işaretine göre renk, ActivityPnl ile zıt-renk) + açıklama.

## NewComponents/Terminal/ (13 dosya)

**CaravanSection.swift (1029)** — Terminal mağaza bölgesi. (1) **Genesis Founder rail**: taç glifli amber kart — pack adı + içerik satırı + `FounderCountdownLabel` + StoreKit fiyat CTA (fiyat hazır değilse "GET" disabled + "store not ready"); görünürlük tamamen server (72h pencere). (2) **OFFERS mini-ray**: server-driven maks 3 kart (ölü SKU çizilmez — `unknownProductIDs`), anchor değer satırı yalnız server gönderdiyse, endsAt varsa <48h canlı sayaç ("evergreen'e asla sayaç" — sıfır sahte kıtlık); fallback: Starter pack + **BEST RATE** Gold (oran StoreKit storefront fiyatından; tüm paketler fiyatlanamıyorsa rozet çizilmez, 249-285); `DoctrineOffersEyebrow`: "OFFERS" + worn unvan + doktrin aidiyet sesi (1016-1028). (3) RewardedAdsRail (flag'li). (4) Sekmeler: **Premium** (aktifse tier renkli taç kartı — "PREMIUM ACTIVE", expiry çipi "Renews/Expires" ayrımlı — yenilenende gün sayacı YOK (aciliyet yalan olurdu, 848-873), Manage CTA) / **Gold** ("Open Gold" → Purchase) / **P1X** ("earned in gameplay only" — satın alma CTA'sı YOK) / Items sekmesi GİZLİ ("Sealed."). IAP disclaimer altta.

**LongShortSheet.swift (792)** — Pro emir sheet'i. **Yön sözlüğü fix'i**: Long=REINFORCE, Short=ATTACK ham enum (eski eşleme yeşil butonla SHORT açıyordu, 4-15). Long/Short toggle + Market/Limit + "Pay in P1X" tutar kartı + Limit fiyat + Order Info (Entry
