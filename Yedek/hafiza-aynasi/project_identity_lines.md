---
name: project-identity-lines
description: "Ryu Etkisi kimlik hatları sistemi (BUSHIDO/TEMPEST) — desenler, dosyalar, yeni hat ekleme reçetesi"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-19T10:20:34.462Z
---

Kimlik hattı sistemi (2026-07-19, Ryu Etkisi): kozmetik+felsefe koleksiyonları — LFA mekaniğine sıfır dokunuş, stat yolu YAPISAL bağsız (P2W imkânsız). ÜÇ hat canlı: **BUSHIDŌ** (sükûnet; sumi/kan/altın/fildişi; unvan STILL HAND), **TEMPEST** (öfke; storm-koyu/elektrik camgöbeği/mor; STORMBORN), **TETSU** (KURAL #1 acı-dayanımı; is-siyahı/dövme demiri/kor turuncu; UNBROKEN). Kanon dokümanı: iOS `ContentPacks/bushido-content-pack.md`. Ek sistemler: set-tamamlama töreni (`IdentitySet` + SetCompletionHost — unvan sahiplikten türetilir), veteran yaldızlama (UserItem.masteryCount/gildedAt — 25 Omegatsu chain takılıyken, lfa.socket fire-and-forget tick), dojo ambiyans temaları (identityAmbienceLine UserDefaults → AmbienceTrack dojo/storm/forge), leaderboard identityBadges (bushido|tempest|tetsu).

**Sistem parçaları (iOS):** `ItemIcon` (kod→ikon + tier varyantı `-paragon/-ancient/-primal`, `TEMPEST_`/`BUSHIDO_` prefix gate), `TierFrameMotif` (ensō halkası / kırık şimşek — TierFrameView), `SFXManager.identitySting(for:)` + `playEquip(tier:itemCode:)` leitmotif katmanı (0.30/0.40s gecikme, mix 0.6), `MantraVault` (kazanılır-satılmaz mantralar: 10/25 Omegatsu, 7g seri, ilk kâr), Dojo ritüeli (LFAPlayView onAppear, oturumda 1 taiko + mantra), `IdentityShowcaseCard` (Profile), leaderboard `identityBadges` (backend LFA leaderboard + RankUserScore mini glyph).

**Backend:** `scripts/seed-bushido-line.ts` / `seed-tempest-line.ts` — Item upsert (lore+mantra description'da) + ITEM/GOLD pair auto-create + vendor (system_caravan_trader) SELL (STOCK 3, fiyat merdiveni 25K/40K/60K/90K/120K Gold). Idempotent (yalnız kendi pair emirlerini tazeler).

**2026-07-19 eklemeleri:** (a) **LFACore giydirmesi** (InstantComboView, e705167): takılı hat (`@AppStorage identityAmbienceLine`) kartı statik giydirir — sağ-üst eyebrow, doktrin idle copy'si ("still hand. tap to begin" / "be the storm..." / "it will hurt more. attack"), idle glass tint + glow + LFA imza aksanı; combo tier merdiveni LFAPlayView ComboTier ile TAM senkron (1000+ artık MASSIVE→ABSOLUTE renk yolu). (b) **IdentityRevealHost** (5ac9ffd): Primal/Ancient Omegatsu kapanışında `.identityRevealCandidate` notification → sahip olunmayan ilk hattın baskısız tanıtım kartı (hat başına ömürde bir, `identityRevealShown.*`); LFA tabında çıkış kapısında bekler; `CelebrationExclusion.identityRevealActive` altıncı bayrak. (c) **FullPathCostView** (Forge sheet): 0→Primal kümülatif GOLD/P1X kapalı-form tablo (toplam 60,615,555 GOLD / 60.6Q P1X), kumar-değil kanıtı.

**Yeni hat ekleme reçetesi:** (1) 5 item tasarla — erdem + mekanik-metafor kilidi + lore + mantra (doktrin sesi; "you lost" dili yasak); (2) 5 SVG (96×96/4px, hat paleti) → imageset; `gen-bushido-tiers.py` BASES'e ekle → merdiven varyantları (merdiven süsleme dili KANON: çelik/fildişi/altın her hatta AYNI); (3) SOUNDS OF THE READER'dan 5 sting → `sfx_<hat>_*.caf` + ActionSound case + identitySting map + mix 0.6; (4) TierFrameMotif case + forItemCode prefix; (5) ItemIcon kod map + tier gate prefix; (6) dojo ritüeli sahiplik prefix'i; (7) backend seed script (mevcut kopya). Guardrail'ler: fiyat deterministik+önden görünür, kıtlık iddiası yok, Primal/yaldız satılmaz, sergi rozetleri sahiplik-bazlı ve skora etkisiz.
