---
name: LFA Tap Zone — Gesture Stack + Rapid-Tap Animation Yasağı
description: InstantComboView ve LFAPlayView rapid-tap surface'lerine yeni gesture YA DA tap-frequency state animation eklemek lag yapıyor — iki ayrı ders, ikisi de revert oldu
type: feedback
originSessionId: 87b8fe9e-a292-476b-8802-8899c9df2fc2
---
InstantComboView (Activity'deki LFACore tap zone, oval glass kart) zaten **3 gesture stack**'i taşıyor: `.onTapGesture` + `.simultaneousGesture(DragGesture)` + iç LFAButton overlay'inde `LFAMultiTouchSurface` (UIView wrapper, raw multi-touch). Bu kart'a 4. veya 5. gesture eklemek (örn `.onLongPressGesture(minimumDuration: 0)` + `SpatialTapGesture`) iki ayrı sorun çıkardı:

1. **Tap latency lag** — SwiftUI gesture coordination her tap'te 4 recognizer'ı disambiguate etmeye çalıştı; rapid-tap LFA gameplay'de hissedilir kasma yaptı (oyuncu raporu: "oyun kasmaya basladi").
2. **Görünür efekt yok** — `LFAMultiTouchSurface` (Plan §60 PASS 28, multi-finger raw `touchesBegan`) yeni SwiftUI gesture'ları swallow etti; press depress + sheen + ripple hiç tetiklenmedi. Oyuncu raporu: "gorsel olarak degisen bir sey yok".

**Why:** 2026-05-08 turunda kart container'a App Store kart press dili eklemek için `pressDepress` + `cardSheen` + `tap-point ripple` denedik (build 59, commit `e62d6a1` reverted). Build verify yeşil olsa da çalışma anında her iki problem birden çıktı. Performans bütçesi (8.33ms / 120Hz) ve "Erteleme Yok" kuralı gereği derhal revert edildi (commit `25eefbf`, build 60).

**How to apply:**
- InstantComboView'e **yeni gesture eklenmez** (`.onTapGesture` + `DragGesture` simultaneous donuk).
- Tap-point location-aware efekt isteniyorsa: ya `LFAMultiTouchSurface`'ın mevcut `onTap(location, size)` callback'inden geçecek (LFAButton.swift içinde) ya da SwiftUI tarafında **çocuk view**'lerde tap detect edilecek — kart-level gesture stack'ine eklenmez.
- Kart-level görsel polish istenirse: gesture-trigger değil, **state-trigger** kullan (örn `lfaStore.slashTrigger` `.onChange` üzerinden — zaten triggerPump böyle çalışıyor).
- Press-down feedback için `LFAPressStyle` (sistem-wide, dokunulmaz) yeterli — `onLongPressGesture(0)` ile mimic etmek yan etki getirir.

---

**2026-05-08 ek ders — LFAPlayView (kare tap zone, Main-Navigator'den açılan dedicated sayfa):**

Aynı pattern bu sefer **gesture stack çakışması olmadan** lag yarattı. Build 61'de:
- `MultiTouchTapView` UIView'a `onTouchDown`/`onTouchUp` callback eklendi (gesture stack temiz)
- Press-down depress: `tapDown` @State + `withAnimation(.spring(...))` her parmak değdiğinde toggle
- Card-wide sheen sweep: `cardSheen` @State -1.2 → 1.2 easeInOut(0.65s) `triggerPump` her tap'te tetiklenir

Rapid-tap'te (8+ APS) **state animation overlap** kasma yaptı: spring tamamlanmadan toggle yenileniyor, 0.65s sheen animation overlap'ında compositor pass yığıldı. Oyuncu raporu: "oyun kasiyor". Build 62 revert ile temizlendi (commit `64e44ec`).

**Genel kural — Rapid-tap LFA view'larında (LFAPlayView + InstantComboView) tap-frequency state animation YASAĞI:**
- `withAnimation(.spring/.easeInOut(...)){ stateA = X }` her tap'te tetiklenirse → 8+ APS rapid-tap'te animation overlap → kasma.
- **Mevcut `triggerPump()` tap'te 1.0 → 1.12 → 1.0 spring zaten var; yeni state animation eklenmez.** Ek görsel polish state-trigger eklemek istenirse, **rapid-tap dışı** state'ler kullanılır (örn `lfaStore.canUltimate`, `comboPhase` change — saniyede en fazla 1-2 fire).
- Tap-down/tap-up callback'leri kullanılabilir AMA **animation tetiklemez** — sadece flat state set (örn glow opacity instant set, animation `value:` modifier yerine).
- chamberFlash gibi mevcut tap-frequency animation'lar zaten korumalı (yorum: "GPU compositor only; main thread cost ≈ 0") — onlara eklenmez, üst üste binmez.
