---
name: Overlay Exclusion — Omegatsu Gating
description: Yeni overlay/celebration host eklenirken `lfaStore.omegatsuResult` gating eklemeli. Eş zamanlı render kullanıcıyı flash + renk çakışmasıyla bombalar.
type: feedback
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
---
# Overlay Exclusion (RDL §priority focus)

Yeni bir celebration/overlay host (Achievement, PnL, Streak, Drop, Daily Challenge tipi) eklenirken **mutlaka** `@EnvironmentObject lfaStore` + `pendingPayload` slot + `omegatsuResult == nil` gating yazılır.

## Why

User direktifi (2026-05-10): "omegatsu animasyonu sırasında diğer animasyonlar şeffaflaşacak. omegatsu değil." Maximinimalist felsefe: tek seferde tek sinyal. Audit'te (Faz 1.1) Achievement + Omegatsu eş zamanlı render edildiğinde red flash + badge glow **renk çakışması** yaratıp ekran kaotik görünüyordu.

## How to apply

```swift
@EnvironmentObject var lfaStore: LFAStore
@State private var pendingPayload: PayloadType? = nil

private func present(_ payload: PayloadType) {
    guard lfaStore.omegatsuResult == nil else {
        pendingPayload = payload
        return
    }
    // normal present akışı
}

// onChange'de modal kapanınca pending'i present
.onChange(of: lfaStore.omegatsuResult) { _, newValue in
    if newValue == nil, let queued = pendingPayload {
        pendingPayload = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
            present(queued)
        }
    }
}
```

Kuyruk birikmesi yok: tek-element pending, eskisi düşer (tek sinyal).

## Reference

- AchievementCelebrationHost.swift:50-95 (commit `586f3ba`)
- PnLCelebrationHost.swift:25-60 (commit `586f3ba`)
- MainTabView OmegatsuTransparencyModifier (commit `0487934`)
