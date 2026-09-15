---
name: project-lfacore-score-truth
description: "LFA sıralaması ÇİĞ APS'ye bağlıdır, item'a değil — kod kanıtlı; 'abonelik skor satıyor' iddiası YANLIŞTIR"
metadata:
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-10T22:50:31.602Z
---

**LFA leaderboard skoru = Omegatsu fazında (3.7 sn) yapılan ÇİĞ PARMAK DOKUNUŞU sayısı.
Item çarpanı YOKTUR.** Kanıt, kodun kendi yorumu `src/features/lfa/lfa.redis.ts:190-200`:
*"Leaderboard skoru = ... RAW tap sayısı. Combo/damage çarpanı YOK: Dash bir tap
(combo +3 ama skor +1), Onegetsu bir tap."* → `scoreBN += 1n`.
`lfa.socket.ts:136-137` → `bestScore = finalState.score` (çiğ tap), `mr = peak_aps`.

**Combo NEREYE gider:** `comboMultiplier` (lfa.redis.ts:120-125) combo'yu büyütür;
combo `lfa.service.ts:322-337` ile **P1X**'e döner (Ultimate'ta consumed_combo × 1 P1X).
Yani item/abonelik **P1X kazanma hızını** artırır — **sıralamayı DEĞİL**.

**Why:** 2026-08-10 ekonomi denetimi "abonelik lvl10 master → comboMultiplier → bestScore
→ sıralama satılıyor" dedi. Zincir SON HALKADA kopuyor; iddia yanlıştı. Bu yanlış öncüle
dayanarak VIP'in doğru olan cümlesi zayıflatıldı, sonra geri alındı (iOS 7a12b61).
The Reader itiraz etti ve haklıydı: *"sıralama çiğ aps'ye bağlı, itemli de olsa itemsiz
de olsa rekor kırabilir; itemler APS'yi arttırmaz."*

**How to apply:**
- "Abonelik/item sıralama satıyor" cümlesi bir daha KURULMAZ — kurulacaksa önce
  `lfa.redis.ts` skor bloğu okunur.
- Doğru ayrım her yerde bu: **sıralama SATILAMAZ (kanun)** · **P1X kazanma hızı ve forge
  tempo'su abonelikle artar (bilinçli tasarım — endgame grind bedel ister)**.
- Bu yüzden `VIPStatusView` cümlesi kanıtlıdır ve korunur: *"Leaderboard scores are raw
  taps: earned in play, never bought."*
- LFACore spec'i (`[[project-lfa-core-mechanics-spec]]`) kodda YAŞIYOR; "LFACore bozuldu"
  iddiası da bu turda çürüdü.

İlişkili: [[feedback-lfa-exploration]], [[feedback-solve-dont-diagnose]], [[feedback-lfa-locked]]
