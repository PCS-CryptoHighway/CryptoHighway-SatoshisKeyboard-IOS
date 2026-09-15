---
name: project-faz-a-fightarena
description: "Faz A (Games Hub + FightArena v2 \"DŌJŌ\") landed — backend prod'da karanlık, iOS telefonda; kalan v2 backlog ve flag açılışı kullanıcı kararı"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-20T01:23:22.009Z
---

**Faz A — Games Hub + FightArena v2 "DŌJŌ" LANDED (2026-07-20).** Plan: [[continue-nifty-pnueli]] (mini-oyun nihai planı). Üç eski mini-oyunun kurallara uygun yeniden doğuşunun ilk fazı.

**Backend (main a120415 + a1bf105, PROD'DA CANLI-KARANLIK):**
- `src/features/fightarena/` — kata.catalog (5 kata kod sabiti, chartVersion'lı), kata.sim (deterministik re-sim: ±150/±60ms, unmatched cezası 15 → spam-tape değersiz), fightarena.service (home/start/finish), fightarena.route (`/fight-arena/*`)
- `FIGHTARENA_ENABLED` flag'i YOK/false → available:false (dark). Açılış = kullanıcı kararı (DB'ye flag row + redis `feature-flags:all` sil).
- Slot şeması: günde 1-3 tam / 4-6 %50 / 7+ 0 Gold; yenilgi (D bandı) slot YAKMAZ. Ödül tablosu S/A/B/C = 120/80/50/20, `applyMutationTx` `fightarena:<uid>:<runId>`. Kata merdiveni sıralı kilit. Advisory lock ile slot yarışı serileşir.
- FightArenaRun + FightKataProgress tabloları (elle additive SQL, prod'a uygulandı). QuestMetric += FIGHTARENA_BOUT.
- Kanonik regresyon kapısı: faz0+faz1+faz2+fazA = 61/61 yeşil. TAM suite (42 suite) 137 pre-existing hata içerir (purchase/refinement/photon eski seed'leri şema-evrimiyle çürümüş) — Faz A'yla İLGİSİZ, kapı faz* suite'leridir.

**iOS (feat/simulated-framing-compliance 23371ab, TELEFONDA):**
- GameModulesCard (Activity, LFA kartının ALTINDA; self-gating sıfır iz) → GamesHubView (DŌJŌ canlı + MergeFall/MineRift "IN FORGING") → DojoGateView (merdiven + slotlar + ödül tablosu + stance şeridi) → StanceChamberView (sahiplikten kilit; satış dili yok) → FightBoutView (fullScreenCover; TimelineView+Canvas stateless; 3 pad touch-down; tören + "IT HURTS MORE — ATTACK AGAIN" bedava rematch).
- FightStance: RONIN + BUSHIDŌ/TEMPEST/TETSU (IdentitySet köprüsü; ≥1 item duruş açar, 5/5 master çipi). Salt kozmetik.
- Router: gamesHub/fightArenaGate/stanceChamber case'leri.

**Kalan (v2+, sırası plan gereği Faz B MergeFall'dan sonra da olabilir):** başka oyuncu ghost'ları, FIGHT_ARENA_LEADERBOARD haftalık, Belt Road, Stance Mastery, Incense sink (economy fasadına negatif Gold gerekir — FAZ-0 kısıtı), S-band ilk-temizleme milestone item'ı (item kodu kullanıcı kararı), FIGHTARENA_BOUT quest tanımı seed'i.

**Canlı uçtan uca test flag açılmadan İMKÂNSIZ** (allowlist mekanizması yok; flag herkese açar) — kullanıcı kararı bekliyor.
