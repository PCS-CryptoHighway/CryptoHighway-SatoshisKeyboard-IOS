---
name: LFA Oyun Glossary
description: LFA sistemi — nar gibi tek bir şey, farklı isimler sadece parçaları tarif eder
type: project
originSessionId: 8c58c243-1f71-454c-8a6f-8b352a2cb4bb
modified: 2026-07-19T19:21:51.978Z
---
## LFA Temel Kuralı

LFA = tek bir oyun. Ayrı sayfalar/modlar DEĞİL. Nar gibi — narın içindeki taneler de nar.

- **LFA** = tüm sistem (3 tuş + MRBox + HUD + equipment + badge + laser + her şey)
- **LFACore** = **LFA'nın ÇEKİRDEĞİ — SİSTEMİN KENDİSİ.** Bir arayüz parçası DEĞİL.
  (The Reader'ın 2026-08-11 düzeltmesi: *"LFACore lfa'nin çekirdeği (sistemi)"*.)
  Mekanik katman: 6 aksiyon (Normal/Dash/Secondary/1. Skill/2. Skill/Ulty), APS,
  combo, decay, faz kuralları, skor. Kodda karşılığı **UI değil servis**:
  `lfa.redis.ts` (combo/APS/skor), `lfa.service.ts` (effects/ödül), `lfa.config.ts`,
  `lfa.drop.ts`, `lfa.socket.ts`. Spec: [[project-lfa-core-mechanics-spec]].
  ⚠ ÖNCEKİ KAYIT YANLIŞTI — "LFACore = Activity'deki 3 tuş" yazıyordu ve bu
  yanlış okuma bir turu yanlış yere harcattı. "LFACore'u düzelt" = **sistemi**
  düzelt (skor APS'ye göre mi, combo doğru mu, faz kuralı tutuyor mu).
- **LFA tuşları** = 3-tuş cluster (`LFAButton.swift`) — TUŞLARIN KENDİSİ.
  Hem **LFACard**'da hem **LFAPage**'de bulunur.
  ClaimButton (⚡ + combo) sol/Ultimate · ClickerButton (cyan) orta/Normal ·
  OnegetsuIndicator (ay) sağ/Onegetsu
- **LFACard** = **Activity ekranından OYNAMA YERİ** (`InstantComboView.swift` — glass zemin, combo sayacı, eyebrow + içindeki 3 tuş). LFACore İLE KARIŞTIRMA: LFACore sistem, LFACard bir oynama yüzeyi.
- **LFAPage** = LFA'nın kendi sayfası; orada da **3 LFA tuşu** vardır (`LFAGame.swift` hub / `LFAPlayView.swift` tam ekran).
- **LFACore-Screen** = LFA'nın tam ekran oyun modu (narın iç görünümü, tam açılmış)
  - Kodda: `LFAPlayView.swift`
  - Sub-header "Laser Focus Again", 72pt combo counter, 3 action button cluster
  - LFASlashOverlay + Omegatsu result overlay + ItemDropPopup overlay'leri
- **LFA sayfası** = `LFAGame.swift` hub (stats + equipment + badge + appearance settings + PLAY → LFACore-Screen)
- **LFALaser** = pasif gelir modu (v3-tycoon backend)

Bunlar ayrı şeyler değil. Hepsi LFA.

## LFA Terimleri

| Terim | Anlam |
|---|---|
| APS | Actions Per Second — Omegatsu fazındaki tıklama hızı |
| Combo | Tıklama serisi, 1.9s duraksarsan sıfırlanır |
| Onegetsu | Ay fazı — 1M P1X, +10 combo, intense mod |
| Omegatsu | Boss fazı — 3.7s, skor + drop |
| Overload | Cash-out — combo'yu USD'ye çevirir |
| Decay | 1.9s hareketsizlikte combo -1 |
| Drop Tier | Primal > Ancient > Paragon > Normal > Basic |
| **Chain / Zincir** | **Mekanik birim:** bir Omegatsu tamamlaması = 1 Chain (`currentChainCount`, seri boyunca birikir; gün kaçırılınca 1'e döner). Kanonik yazım: EN **Chain** (birimi adlandırırken büyük harf; cümle içinde "chain resets" serbest), TR **Zincir/zincir** — TR'de İngilizce "Chain" ASLA (nöbet: `tools/numbers/zincir_yazim_guard.py`, 2026-09-10 İÇ-B6). Oyun-içi tanım: `lfa.tut.mech.attempt.t` "Each Chain = Attempt" + `streak.tut.chains.1` "Each Omegatsu completion = 1 Chain". **Aynı kelimenin iki komşusu bu birim DEĞİLDİR:** (a) `TETSU_CHAIN` — Tetsu setinin bir reliki (item kodu; lore: "Every link, a session that did not break"), (b) "tap-chain dōjō" — yalnız pazarlama dili (`site.route.ts` · `landing.route.ts`), oyun içi sözlüğe girmez (nöbet EN tablosunda `tap-chain` = 0 kilitler). |

**Why:** Kullanıcı "LFACore'un rengini APS'ye göre değiştir" dediğinde = Activity'deki 3 tuşun rengini tıklama hızına göre değiştir demek.
**How to apply:** LFA ile ilgili her talimatı bu glossary'ye göre yorumla. Ayrı sayfa/mod olarak düşünme.
