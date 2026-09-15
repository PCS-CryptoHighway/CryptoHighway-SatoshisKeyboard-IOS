---
name: Streak = OmegatsuMaster Pasifi Modeli
description: Streak günü = Omegatsu fazı sırasında her tap'in combo çarpanı (max(1, streak)). Drop rate'e direkt etkisi yok; combo amplification yoluyla dolaylı.
type: project
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
User (2026-04-25) net söyledi: streak'in ödül modeli **OmegatsuMaster item pasifinin tamamen aynısı** olmalı — başka türlü tasarımlar reddedildi ("bu degil").

**Doğru model:**
- Streak günü = Omegatsu fazı boyunca per-tap combo çarpanı: `comboMultiplier = 10n × max(1, streakDays)`
- Streak 0/1 → ×10 (baseline Omegatsu phase mul)
- Streak 10 → ×100 per tap
- Streak 100 → ×1000 per tap

**Drop rate'e DOĞRUDAN etki YOK** (önceki yanlış denemeler: streak × dropMultiplier yapmak — kullanıcı reddetti).

**Drop rate'e DOLAYLI etki VAR:** yüksek streak → Omegatsu fazında combo daha hızlı birikir → consumed_combo daha yüksek → `calculateDrop`'taki `comboMultiplier = combo × 0.0001` daha büyük → tier şansları yükselir → Primal "look-maxxing" yüksek streak'te gerçek hissedilir.

**Kod konumları:**
- `src/features/lfa/lfa.types.ts` — `LFARedisState.omegatsu_streak_mul` field
- `src/features/lfa/lfa.redis.ts` — `processBiologicalInput(streakDaysAtOmegatsuTrigger)` parameter; Omegatsu trigger'da Redis cache; per-tap during phase Redis read; `comboMultiplier = 10n × omegatsuStreakMul`
- `src/features/lfa/lfa.service.ts` — `payload.action === "Omegatsu"` ise streak DB fetch + pass; per-tap DB hit yok
- `src/features/lfa/lfa.waterfall.ts` — `calculateDrop(consumedCombo)` sadece (streak parametresi YOK; combo'ya zaten yansımış)
- `src/features/mission/mission.progress.service.ts` — `computeStreakOmegatsuMultiplier(streak) = max(1, streak)` helper; API response `omegatsuComboMultiplier` field
- iOS `Model/SignalProgress.swift` — `omegatsuComboMultiplier: Int?` (eski `dropBonusPercent` kaldırıldı)
- iOS `StreakHubView` — "OMEGATSU MUL ×N per tap in phase" tile + Drop Rate Analysis "COMBO ×N" + "OMEGATSU ×N" iki chip

**Bonus reward (drop rate ayrı):**
- Daily streak P1X reward: `streakDays × 1000` her günün ilk chain'inde — `recordActivity` MemoryCore + Pool grant. Bu drop rate ile alakasız, ayrı feature.
- Chain count: aktif streak boyunca biriken Omegatsu sayısı — `currentChainCount`/`longestChainCount`. Ayrı feature.

**Cap:** `calculateDrop` cap'i %1.000.000 (user net istedi). Roll [0,100) olduğu için cap %100 üstündeki değerler de "guaranteed Primal" davranışı verir; cap büyütme görsel headroom için.
