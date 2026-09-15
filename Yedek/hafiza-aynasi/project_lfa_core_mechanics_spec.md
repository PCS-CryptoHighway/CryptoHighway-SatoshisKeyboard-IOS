---
name: LFACore Mechanics — User Spec (2026-04-28)
description: User'ın paylaştığı LFACore spec markdown. Action table, drop rates, leaderboard rules. Tüm code-level değişiklikler buna karşı validate edilir.
type: project
originSessionId: 3b290816-8120-4cd2-a639-4f427900a231
---
User 2026-04-28'de explicit LFACore spec markdown'ı paylaştı. Plan §60 PASS 22-25 bu spec'e karşı audit + fix (Plan §60.15-§60.19 dokümante).

**Why:** Onegetsu cost (PASS 17 yanlış 1M→0 yapmıştım), comboMultiplier (Onegetsu phase'de 10× alıyordu), pasif phase 10× (eksikti), fire damage decay reset (eksikti), drop waterfall additive vs multiplicative (kritik ihlal — combo amplification 100×–10000× az veriyordu) — hepsi user'ın explicit spec'iyle çelişiyordu.

**How to apply:** LFA mekanikleri ile ilgili her code change bu spec'e karşı doğrulanır. Mevcut kod ile spec arasında çelişki varsa spec doğru kabul edilir, kod düzeltilir.

## 1. Core Mechanics

| Action | Cost | Input | Output | Income |
|---|---|---|---|---|
| Normal | Mid Tap | +1 APS | 1 Damage | +1 Combo (10x in Omega) |
| Dash | Swipe | +3 APS | 3 Damage | +3 Combo (30x in Omega) |
| Onegetsu | Right Tap + 1M P1X | +1 APS | 10 Damage | +10 Combo (sabit, 10× yok) |
| Ultimate | Normal → Lft + All Combo | +1 APS | 2 Damage | (+1 P1X & +%0.0001 Drop) × Combo |
| Omegatsu | Ultimate → Rgt + 3.7s | +1 APS | 1NF1N1TE | Potential Combo + Score + Drop |
| Pasif Skill | Art arda 3× Dash | +1 APS | 1 Damage | +1 Combo (10x in omegatsu) |

**NOTE:** Omegatsu phase'inde 3.7 saniye boyunca SADECE Normal/Dash atılabilir (Onegetsu yasak — UI overlay tarafından bloklanmalı).

**Combo:**
- Damage vermek combo biriktirir.
- 1.9 saniye içerisinde tekrar damage verilmezse combo -1 (decay).
- Combo asla 0'ın altına düşmez.
- Damage vermenin tek yolu biyolojik action değildir (fire/passive damage da decay'i resetler).

**APS:**
- Sabit (Normal +1, Dash +3, Onegetsu +1, Ultimate +1, Omegatsu +1, Passive +1) — değiştirilemez.
- Peak APS: phase aktifken herhangi 1 saniyede en yüksek APS — leaderboard tie-breaker.

**Phase Mechanics (Omegatsu 3.7s):**
- Normal (1 APS Input) → Onegetsu patlatarak 10 damage + 10 combo
- Dash (3 APS Input) → 3 onegetsu patlatarak 30 damage + 30 combo
- Görsel: Dash phase'de 3 onegetsu görünmeli
- **Score: ham input adedi** (Normal=+1, Dash=+1 raw count, damage çarpanı YOK)

## 2. Drop Mechanics

**Base Rates (yüzde, roll 0-100):**
- Primal (+11010) — 0.00009%
- Ancient (+1010) — 0.0009%
- Paragon (+10) — 0.0099%
- Normal (+0) — 0.0999%
- Basic (Gold/Scroll) — 1.00%

**Bonus Rate:** `+0.0001% per combo` — User formula (PASS 27 final):
```
new_rate = base + (bonus × base) = base × (1 + bonus)
bonus = combo × 0.0001
```
Cap %100. **Multiplicative-with-base-1** (PASS 25 additive yanlıştı; PASS 26 floor-1 formula da yanlıştı; PASS 27 doğru).

| Combo | bonusMultiplier | Primal effective |
|---|---|---|
| 1.000 | 1.1 | 0.000099% |
| 9.000 | 1.9 | 0.000171% |
| 100.000 | 11 | 0.00099% |
| 1.000.000 | 101 | 0.00909% |
| 100.000.000 | 10.001 | 0.90009% |
| 1B | 100.001 | 9.0% |
| 1T+ | cap | 100% |

⚠️ User feedback: "sallıyorsun adam gibi hesapla". Doğru formula `base × (1 + combo × 0.0001)` — additive değil, multiplicative-with-base-1. Her combo'da orantılı boost.

**Waterfall:**
- Algoritma Primal'dan başlar, Basic'e iner: Primal → Ancient → Paragon → Normal → Basic.
- Combo Basic %100 olsa bile Primal pencere her zaman ilk taranır → Primal engel değil.

## 3. Leaderboard Rules

Tie-breaker sırası:
1. **Total Score** (yüksek olan zirvede)
2. **Peak APS** (eşitse phase'in tepe APS'i)
3. **Kronolojik Timestamp** (eşitse rekoru ilk yakalayan)

**Score:** Sadece phase'deki ham biological input adedi (Normal+Dash). Item amplification SAYILMAZ.

**Cycle Rewards (Daily/Weekly/Monthly):**
- 1. Slot — 1× Primal Item
- 2-3. — 1× Ancient Item
- 4-10. — 1× Paragon Item
- 11-25. — 1× Normal Item
- 26-100. — 1× Basic Item

## Multi-Touch Input Garantisi (Plan §60 PASS 28)

User direktifi: "biyolojik olarak ne kadar tıkladıysam bunu algılaman gerekiyor / 4 parmakla tıklayabilmeliyim". APS adaleti asla manipüle edilemez.

**iOS implementation:** SwiftUI standart Button + `.onTapGesture` single-touch — yetersiz. UIViewRepresentable + UIView subclass + `isMultipleTouchEnabled = true` + `touchesBegan(Set<UITouch>)` override = mobile rhythm game (Cytus/Phigros/Arcaea/Beatstar) standardı.

**Kritik mount point'ler:**
- `LFAButton.swift` (Activity LFACore) → `LFAMultiTouchSurface` (location-aware, zone Left/Center/Right)
- `LFAPlayView.swift` (gameArea) → `MultiTouchTapView` (mevcut, Normal/Dash)
- `OnegetsuOverlay.swift` (boss phase 3.7s) → `MultiTouchTapView` (PASS 28 öncesi single-touch'tu, root-cause "10 tap 2-3 score")

**Yasak pattern:** Yeni LFA tap surface'lerinde SwiftUI Button + `.onTapGesture` kullanmak. Her zaman UIViewRepresentable multi-touch wrapper kullan.

## Spec Anti-Patterns (kaçınılan yorumlar)

- ❌ Onegetsu phase'de +10 sabit (PASS 22 yorumu) — DOĞRU: +100 combo (base 10 × phase 10×). User: "Omegatsu sırasında 10× buf aktif Onegetsu atarsa direkt 100× vurur". PASS 27 revert.
- ❌ Pasif phase'de +1 combo (multiplier yok) — spec der +10
- ❌ Drop bonus rate yorumları:
  - PASS 25 additive (base + combo×0.0001) — YANLIŞ (1M %100 verir)
  - PASS 26 floor-1 multiplicative (base × max(1, combo×0.0001)) — YANLIŞ (combo<10K boost yok)
  - **PASS 27 doğru: `base × (1 + combo × 0.0001)`** — orantılı boost, 100M combo %0.90009
- ❌ Fire damage decay'i resetlemiyor — spec der "damage decay'i resetler, biyolojik tek yol değildir"
- ❌ Onegetsu cost 0 (PASS 17 yanlış varsayım) — spec der 1M P1X
