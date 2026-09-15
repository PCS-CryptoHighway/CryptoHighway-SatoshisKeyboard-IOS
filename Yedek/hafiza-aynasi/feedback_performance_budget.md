---
name: Performans Bütçesi — 120 FPS + iPhone Air baseline
description: Her iOS kodu 120Hz ProMotion bütçesinde yazılacak; iPhone Air baseline; enerji minimum, ceiling yüksek.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (The Reader) 2026-04-23'te talimat verdi: "standart ekranlarin 120 fps seviyesine yukselebilecek olarak iPhone Air i baz aralak oyunun performans ayarlarini fps performansina dolayli yoldan enerji tuketim seviyesine cok minimum yaklasmaliyiz, amac yuksek performansi baz alip minimum mutlakta tutarken iphone air e gore. oyunun her yerini bu seviyede performans odakli uretmeye calisabilir misin?"

**Hedef:** Yüksek ceiling (120Hz), düşük floor (minimum enerji). iPhone Air baseline.

## Bütçe sınırları

- **Main thread frame budget**: 8.33 ms (120 FPS). Ağır iş main thread'e çıkmaz.
- **GPU-accelerated animation**: `.drawingGroup()` karmaşık overlayler için. `Shape` > `Canvas` tercih.
- **Animation curve**: `.interpolatingSpring` (stiffness/damping kontrolü), stutter yok.
- **Particle / effect**: object pool pattern. `append + removeAll(by: id)` O(n) — pool ile O(1).
- **Haptic**: `UIImpactFeedbackGenerator.prepare()` üst seviyede, `impactOccurred()` anında tetik — ilk gecikme yok.
- **Audio**: `AVAudioPlayer.prepareToPlay()` veya `AVAudioEngine` node preload — ilk tap'te disk read yok.
- **WebSocket**: message parsing background queue, UI update `.receive(on: DispatchQueue.main)`.
- **Image**: @3x asset, `preparingForDisplay()` için heavy images.
- **Timer**: `CADisplayLink` 120Hz, `DispatchSourceTimer` off-main için.

## Enerji

- 120Hz ProMotion sadece aktif animasyon olurken → idle'da iOS auto-throttle.
- Audio: ambient drone loop düşük dB + loop iç noktası (transient yok).
- Network: WebSocket keep-alive heartbeat OK; gereksiz polling yasak.
- Timer: `setInterval`-style sürekli wakeup yok — idle'da gerçekten idle.
- Location/sensors: kullanılmıyorsa çağrılmasın.

## Prensipleri uygulama

1. **Her yeni feature commit öncesi**: "bu kod frame bütçemden ne yedi?" Instruments Time Profiler check (veya mantıksal muhakeme).
2. **Animasyon**: SwiftUI `.animation()` modifier'ı implicit; explicit `withAnimation` gerektiğinde tercih.
3. **Loop**: for-in sync OK küçük koleksiyonlarda (<1000). Büyükler için async/await + TaskGroup.
4. **State update**: gereksiz `@Published` yayımlama yok — filtered/throttled.
5. **Memory**: retain cycle yok (weak self), büyük image cache TTL'li (Kingfisher zaten).

## Mevcut LFA kodunda iyi olanlar (korunacak)

- Optimistic combo (client prediction) — server latency-free UX
- Dumb client fire stacks — server authoritative
- Redis WATCH/MULTI atomic ops — race condition yok
- LFA workers active-only set (sadece aktif user'lar taranır) — iOS uzak konu ama mental model aynı

## Dikkat edilecek noktalar (LFA mevcut)

- `LFASlashFX.swift`: particle append/removeAll O(n) → pool pattern candidate
- `InstantComboView` pump animation spring: stiffness/damping test
- `LFAPlayView` shakeRotation + ripple overlays: aynı anda 2 overlay — perf check

**Why:** Kullanıcı "hızlı ve hafif" ürün istiyor. ProMotion 120Hz destekliyor, oyun bu avantajı kullanmalı. Enerji tüketimi = retention (telefon ısınırsa kullanıcı uzaklaşır).

**How to apply:**
- Her iOS edit sonrası: "main thread'e yük bindi mi? animasyon stutter'lı mı?" check.
- Yeni feature eklerken bütçe düşün — "buna değer mi" sor.
- Var olan kodu değiştirirken regression check.
