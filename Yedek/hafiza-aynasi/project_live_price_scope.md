---
name: Live Price Scope — BTC/ETH/SOL Only
description: Canlı fiyat kapsamı kararları (2026-05-09): coverage BTC/ETH/SOL, staleness + iOS background ertelenmiş, gerekçeleri
type: project
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
---
**Live price coverage launch için BTC/ETH/SOL ile sınırlı.** Üç coin yeterli; Binance WS hardcoded liste (`binance.service.ts:13–17`) genişletilmeyecek. CoinGecko fallback `BINANCE_WS_ENABLED=true` iken bypass — bu doğru.

**Why:** User 2026-05-09'da "3 coin istiyoruz" dedi; oyun mekaniği bu üç coin etrafında kurgulu, daha geniş kapsam MONEY IN'e yakınlık taşımıyor.

**How to apply:** Yeni coin önerisi gelse bile launch öncesi listeyi genişletme. TradePair backfill GOLD karşılığı pair açar ama UI'da non-BTC/ETH/SOL coin gösterimi varsa o pair canlı tick almaz — bilinçli kabul.

---

**Backend staleness heartbeat (Binance WS no-data-for-N-sec) ertelenmiş.** Mevcut `close`-event-tetikli 5 s reconnect (`binance.service.ts:51`) yeterli kabul edildi.

**Why:** Binance public stream'in tek garantili kesilmesi 24 h forced disconnect → bu close event verir, reconnect yakalar. Silent freeze pratikte olmuyor (protokol-içi ping/pong var). Binance ToS keepalive yükümlülüğü dayatmıyor; Apple guideline'ı yok.

**How to apply:** Launch öncesi monitoring/heartbeat kodu yazma. Üretimde "fiyat dondu" şikâyeti gelirse o zaman observability turu başlar.

---

**iOS scenePhase background WS disconnect ertelenmiş.** `URLSessionWebSocketTask` (foreground session) zaten iOS tarafından app suspend'de otomatik askıya alınıyor; manuel disconnect zorunlu değil.

**Why:** Apple 2.5.4 background services bizi ilgilendirmiyor (background mode talep etmiyoruz). Sistem zaten WS'i suspend ediyor → battery drain riski abartılıydı. RealTimeService reconnect logic foreground dönüşünde devreye giriyor.

**How to apply:** Launch öncesi `scenePhase` observer eklemeye gerek yok. App rejection riski yok; pil performansı kabul edilebilir.
