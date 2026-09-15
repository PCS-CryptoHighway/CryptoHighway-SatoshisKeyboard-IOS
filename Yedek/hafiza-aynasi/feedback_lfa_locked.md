---
name: LFA Mechanics LOCKED — Don't Touch
description: Kullanıcı LFA oyun mekaniklerini finalize etti. Bu alanlara dokunma; sadece UI/compliance/bug fix yapılır.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (The Reader) 2026-04-23'te net söyledi: "oyunu ayarladım zaten ... ki bozma yeter."

**LOCKED alanlar — değiştirilemez:**

1. **Combo matematiği**: Normal +1, Dash +3, Onegetsu +10, Omegatsu 10× multiplier (during boss), Ultimate combo yakma (leaves 2), Passive (3-dash streak) +1
2. **Drop rate formülleri**: Primal 0.00009%, Ancient 0.0009%, Paragon 0.0099%, Normal 0.0999%, Basic 1% base; combo bonus multiplier = combo × 0.0001 (clamp 1-1M), cap per tier %100; waterfall top-down cumulative; 1B+ combo → all max
3. **Tier hiyerarşisi**: Primal > Ancient > Paragon > Normal > Basic. İsimler, seviye eşleştirmeleri (Primal=11010, Ancient=1010, Paragon=10, Normal=0) sabit
4. **Item seviyeleri**: 0-10 standard scaling, 11-1000 paragon scaling. Stat formülü `base + min(lvl,10)*standardScaling + max(0,lvl-10)*paragonScaling`
5. **Item pasifleri**: ATACK_MASTER (combo damage bonus), APS_MASTER (APS bonus limit), OMEGATSU_MASTER (boss multiplier), FIRE_MASTER (fire stacks), ULTIMATE_MASTER (P1X multiplier, base 20 + scaling)
6. **Quantum Forge (refinement)**: item upgrade mekanikleri, Gold+P1X+sacrifice+LFA Villain requirement
7. **Leaderboard**: Redis lexicographic, 50-digit padded score + 10-digit peak APS + 16-digit inverted timestamp + userId, daily/weekly/monthly reset 00:00 UTC
8. **Ödül dağıtımı**: 1=Primal, 2-3=Ancient, 4-10=Paragon, 11-25=Normal, 26-100=Basic
9. **Anti-cheat thresholds**: APS > 35 reject, flatline streak > 100 flag
10. **Chain windows**: 1.9s (Normal/Dash → Ultimate), 1.9s (Ultimate → Omegatsu), 3.7s Omegatsu boss fazı, 1.9s decay penalty

**DOKUNULABİLİR alanlar:**
- UI render (yeni ekranlar, yeni görselleştirmeler — ör. focus time-graph)
- Copy/metin (tutorial, reflection, leaderboard başlıkları)
- Compliance (response sanitize, JWS verification, privacy manifest)
- Terminology (iOS usdBalance → p1xBalance, "$" → "P1X")
- Bug fix, performance, error handling, logging
- Animations, haptics, SFX
- Yeni feature'lar (mevcut mekanikleri değiştirmeyen) — ör. zaman grafiği, biosignal HUD

**Why:** Kullanıcı oyun tasarımını finalize etti. Combo oranları, drop rate'leri, item scaling vs. onun zihninde birbirine bağlı ekosistem. Bir sayıyı değiştirmek kırar. Ustalık yolunu (Primal→Basic) o tasarladı.

**How to apply:**
- Bir kod değişikliği LOCKED listedeki bir şeye dokunuyorsa → **yapma, sor**.
- Yeni feature önerilerken bu bölgeleri korur şekilde tasarla.
- Refactor yaparken numeric constants'a dokunma — sadece isim ve yapı değiştir.
- "Bu değeri şöyle yapalım?" önerisi bile açıkça izin istemelidir.
