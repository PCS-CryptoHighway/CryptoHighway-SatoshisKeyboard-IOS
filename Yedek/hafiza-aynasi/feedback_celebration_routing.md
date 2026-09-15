---
name: feedback-celebration-routing
description: "Yeni kutlama anları achievement host'a route edilir (isMilestone→worn.sting+ışık burst); izole ses çalma clutter yaratır; milestone burst tüm oyunu kapsar"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-21T08:03:42.116Z
---

**Celebration routing deseni — yeni "büyük an" kutlamaları için (2026-07-21).** Kullanıcı direktifi: "oyunun tüm detaylarında feeling — özellikle ses ve ışık; bağ kuracakları karakterler." Ortaya çıkan tekrarlanabilir kural.

**Kural:** Yeni bir kutlama anı (tier-up, rank-up, zafer...) `NotificationCenter.post(.achievementUnlocked, AchievementUnlockPayload(isMilestone:...))` ile **AchievementCelebrationHost'a route edilir** — kendi başına `SFXManager.play(...)` çalınmaz.

**Neden:** Host'un milestone yolu ZATEN çalıyor: kuşanılan doktrinin `worn.sting`'i (BUSHIDO davul / TEMPEST fırtına / TETSU örs = **karakter leitmotif'i**, `IdentitySet.sting`) + 0.35s sonra `.win` (ışık chime). Ayrıca VM'de `equipPrimal` vb. çalmak → **üçüncü ses katmanı = clutter** (VIP rank-up'ta bu vardı, kaldırıldı `a4977d6`). Tek karakter sesi, temiz cascade.

**Ses+ışık aynı vuruş:** `AchievementCelebrationOverlay` milestone'da artık doktrin renginde (`categoryColor`) **tek-atış ışın patlaması** (16 capsule, `sin(π·burstProgress)` opaklık, easeOut, repeatForever YOK) çalıyor — worn.sting davuluyla eşzamanlı. TÜM oyunun her milestone kutlaması bunu kazandı (`a4977d6`).

**Karakter sesi:** worn doktrin → `IdentitySet` accent/title/doctrineLine; header'da doktrini isimle an ("◇ STORMBORN · TIER 5 ◇"). Doktrin yoksa celebration tagline'ı [[project-item-visuals]] değil **MantraVault.earnedTexts().first** (kişisel kazanılmış bilgelik) → generic'ten önce (`10d20ae`).

**Baseline tespiti (tier-up/rank-up):** per-scope UserDefaults key; **ilk görüşte sessiz seed** (mevcut oyuncu update'inde 0→N sahte patlama yok); `available:false` iken hiç dokunma (karanlık = sıfır iz). Örnek: `HighwayPassViewModel.checkTierUp` (`highwaySeenTier.<code>`), `VIPViewModel.detectRankUp`, `OrdersViewModel.checkVictory`.

Bu turda landed: tier-up seremonisi (`a3ecd4f`) + milestone burst & VIP declutter (`a4977d6`) + mantra tagline (`10d20ae`), branch `feat/simulated-framing-compliance`. Bkz [[feedback-celebration-gold-standard]], [[feedback-overlay-exclusion]], [[feedback-animation-lifecycle]], [[glossary-lfa]].
