---
name: Animation Lifecycle — onDisappear Cleanup
description: SwiftUI repeatForever animation eklerken zorunlu .onDisappear ile baseline'a snap. Yoksa ghost loops birikip 120Hz ProMotion bütçesini düşürür.
type: feedback
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
---
# Animation Lifecycle Cleanup

Yeni bir `repeatForever` animation `.onAppear` içinde başlatılırsa, **mutlaka** karşılığı `.onDisappear` ile baseline'a snap yazılır.

## Why

User direktifi (2026-05-10): performans bütçesi feedback (`feedback_performance_budget.md`) iPhone Air ProMotion 120Hz hedefli (8.33ms/frame). Audit'te (Faz 1.3) LFAPlayView'in 3 chamber breath animation'ı `.onDisappear` cleanup yokken hızlı tab geçişi (LFA→Terminal→LFA) → eski animation loop'ları SwiftUI view ağacında survive ediyor, ghost loop'lar GPU compositor load'unu artırıyor → frame drop.

## How to apply

```swift
.onAppear {
    withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
        breathState = peakValue
    }
}
.onDisappear {
    var snap = Transaction()
    snap.disablesAnimations = true
    withTransaction(snap) {
        breathState = baselineValue  // animation'sız direkt atama
    }
}
```

Kritik: `Transaction(disablesAnimations=true)` — yoksa onDisappear'da yine animate eder ve repeatForever loop'u tekrar tetiklenebilir.

## Reference

- LFAPlayView.swift:289-336 (commit `248b445`)
- 3 breath: chamberBreath, glowBreath, idleSubtitleBreath
