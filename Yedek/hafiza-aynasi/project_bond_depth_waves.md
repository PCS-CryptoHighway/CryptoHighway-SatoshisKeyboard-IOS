---
name: project_bond_depth_waves
description: Ryu bağ-DERİNLİĞİ profesyonelleşme — yüzey-kopyadan gerçek-veri+birikim mekanizmalarına; RealizePop engine + EffectsSettings + wave-1/2 landed
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-24T08:31:33.697Z
---

Kullanıcı sorusu: "mevcut baglarimiz gercekten bag kurmalarina sebep verecek DETAYLARA sahip mi?" → yüzey-copy'den DERİNLİĞE geçiş. Derinlik kriteri = gerçek-veri + çok-sinyal + BİRİKİM (persistence) + anlatı. Her bağ mekanizmasını bu 4 teste karşı doğrula.

**Altyapı (build 181-183):**
- **RealizePop engine** (`Components/Animations/PnLCelebrationOverlay.swift`): PnL $+5 pop → `RealizePopView`+`RealizeSpec`+`RealizePayload`+`.realizePop` notif+`RealizePopHost`. Tüm feedback tek animasyon kaynağı. `bypassGates=true` (fromPnL) → $+5 EffectsSettings gate'lerinden MUAF (kullanıcının en sevdiği referans efekt, hep tam).
- **EffectsSettings.swift** (Utils): 5 preset (lowPower/balanced/medium/max/ultra) + per-efekt UserDefaults toggle (fx.pops/flashes/screenShake/glow/slash/ambient/intensity). TraumaShake + AchievementCelebration + LFAPlayView glow bunlara gate'li.
- Omegatsu ceremony traumaShake DIŞINDA (dünya sarsılır, seremoni sabit).

**Bond-depth wave-1 (build 184):** LFAPlayView senseiLines (combo tier+streak atfı), DailyReturnSceneHost "Day N of your vigil", OrderHubView myMembers+"N STAND THIS WEEK", OrderPresenceCard "N strong·you #rank", CharacterHeroCard masteryRecord "N OF M TRIALS" (achVM eklendi).

**Bond-depth wave-2 (build 185, commit fa166a4) — 4 DERİN mekanizma:**
- **CharacterHeroCard** (reconcile: 3 stat blogu üst üste binmez → epithet+stats+chronicle 3 ayrı katman): (a) masteryRecord jenerik sayaçtan STRAND EPITHET'ine (dominant achievement kategorisi = MASTER OF THE CHAIN/KEEPER OF THE FLAME/HAND OF THE FORGE/LORD OF THE VAULT/KEEPER OF RELICS; origin stamp + ROSE AS X·NOW Y yolculuk). (b) THE CHRONICLE = deeds sicili (en uzun nöbet·chain·zirve APS·toplam oyun; signalProgress all-time rekor).
- **OrderHubView THE RETURN** (`OrderHomecomingBanner` file-private): dönüşte UserDefaults snapshot vs server diff → "away N days · Order stood without you" + kolektif puan/üye/Convergence/Crest/rank deltaları. ≥1 gün+gerçek delta yoksa gizli.
- **LFAPlayView Sensei Memory**: persisted `lfaPeakCombo` (oturumlar-arası hafıza). 3-vuruş: hatırla(somut rakam)→geç(ilk aşınca tek-atış ritüel fireSurpassRitual)→birikim(onDisappear flush). `surpassRitualShown = lastComboValue > senseiRememberedPeak` (zaten üstünde girildiyse "geçtin" demez). LFA-freeze: salt COPY.

**StreakHeroCard rekor bağı (build 186, commit 8bdab5c):** 3. satır (yalnız combo yönü) → bağlama-uyarlanır tek satır (clutter yok), gerçek `longestStreak` (fetch'leniyordu ama kullanılmıyordu): rekoru kovala ("Nd to your record") / uzun rekor yaz (">7d ◆ your longest yet") / yeni streak'te combo yönü korunur.

**Bond-depth wave-3 (build 186, commit 86b3412) — 8 money-in yüzeyi "Ledger" derinleşti.** Denetim: 8 tasarım + 8 adversarial doğrulama ajanı (workflow bond-depth-wave-3); 8/8 LAND [deep, dataReal grep-teyit, clutter=low, freeze-safe]. Hepsi salt-OKUMA, veri fakirse jenerik copy'ye düşer (sıfır regresyon), yeni animasyon yok:
- **PurchaseScreen** The Path Ledger (kalıcı streak+zirye combo+Order rank+diff), **TerminalCaravanView** Provisioner's Ledger, **CaravanSection** Doctrine Tenure, **SubscriptionStatus** Season Tenure, **HighwayPassView** Road Ledger, **DailyReturnSceneHost+VM** Return Tenure Ledger (KALICI `dailyReturnLifetimeCount`, server-onaylı claim +1, çift sayım yok, gerçek tabanla seed), **VIPStatusView** Throne Reign, **FounderPeakCardHost** Founding Ledger (all-time deeds → founding mührü, Chronicle ile aynı kaynak).
- Ortak desen: `@AppStorage`/UserDefaults snapshot diff + "since you last..." + all-time yüksek-su-işaretleri. Founder `@EnvironmentObject SignalViewModel` runtime-güvenli (AppCoordinator:269 root inject).

**Doctrine Investiture imza anı (build 187, commit 8b91028):** 5/5 doktrin kuşanma seremonisi (DoctrineInvestitureHost) herkese aynı diyordu ("YOU NOW WALK THE STORMBORN"); artık doktrin-felsefesi ile kazanılmış-unvan arasına "THE ROAD THAT NAMED YOU" satırı — kalıcı yüksek-su-işaretleri ("N days of watch · a chain of M"). Daralma: evrensel doktrin → kişisel yol → kazanılmış unvan. Salt-okuma UserDefaults (environment dependency YOK → leaf-izolasyon korundu), textIn stagger'a katılır (koreografi bozulmaz), veri yoksa çizilmez. Vizyon özü "dünya adını bilir" = artık SENİN yolunu bilir.

**Adversarial denetim + 4 fix (build 188, commit e6459bd):** 14-dosyalık bağ-sistemi 4-boyutlu adversarial denetimden geçti (workflow bond-depth-review: doğruluk/tekrar/runtime/regresyon, 14 ajan). Kritik/high/medium YOK → temelde sağlam. 4 [low] onaylandı (6 reddedildi), hepsi düzeltildi: (1) CaravanSection DoctrineOffersEyebrow header CaravanLedgerLine ile AYNI ekranda çift lfaPeakCombo → eyebrow doktrin sesine indi, caravanLedgerAckPeak kaldırıldı; (2) OrderHomecomingBanner else-Color.clear(h0) VStack spacing slot'u yiyordu → optional-nil view; (3) SubscriptionStatus same-day (tenureDays==0) "0 days" → tenureDays<1'de evergreen; (4) PathLedger nav push→pop bayat +N → tek-atış `appeared` guard. Uçtan-uca da doğrulandı: backend `/intel/progress` tüm ledger alanlarını (longestStreak/longestChainCount/bestPeakAps/totalExecutions) + Orders (crests/weekKey/members) serve ediyor → segmentler gizli değil. DERS: aynı-ekran çift-render coherence riski (birden çok leaf-host aynı persisted stat'ı okursa), her yeni ledger için "bu stat bu ekranda başka yerde var mı" kontrolü.

**Set-Progress Bridge (build 189, commit 1d4f871):** Tanıma ekseni doygun → FARKLI eksen: aspirasyon/YAKLAŞMA (Investiture'ın tersi). CharacterHeroCard loadoutRow footer bağlama-uyarlanır: worn doktrine 3-4/5 yakınken "◇ N RELICS FROM THE STORMBORN ◇" (gerçek ownedCount + worn.title, worn accent — brandGold DEĞİL) investiture'a çeker; 5/5 ya da <3/5 → mevcut "EQUIP TO CHANGE YOUR PATH". Bağ-döngüsü kapandı: bridge (yaklaşma) → investiture journey (varış, build 187). Tek surface (Profile showcase'te 3 sayı zaten var → tekrar riski). Yol haritası "Sıradaki" Set-Progress Bridge ✓.

DURUM: Ryu bağ vizyonu tüm eksenlerde kapsamlı — tanıma (recognition) + yolculuk (journey) + yaklaşma (anticipation) + yaşayan dünya (57 dosya) + 4 imza-anı. Adversarial denetlendi (build 188). Kullanıcı "ilerle" akışında; recognition-tekrarından kaçın (dilüsyon). Kalibrasyon backlog: 28 taş + bu oturum mekanizmaları cihazda ama kullanıcı görsel-kalibrasyonu bekliyor.

SIRADAKI: 106 dosya worn-identity kullanıyor ama çoğu accent+tek-cümle (yüzey). Derinlik uygulanmış: 4 (wave-2) + streak + 8 money-in (wave-3). Kalan yüksek-traffic sığ yüzeyler (QuestStrip zaten kimlik-aware, Leaderboard, History, Profile alt-görünümleri) gerekirse wave-4. İlgili: [[project_whole_game_sweep]] [[project_ryu_effect_vision]] [[feedback_celebration_gold_standard]] [[feedback_lfa_tapzone_gesture]]
