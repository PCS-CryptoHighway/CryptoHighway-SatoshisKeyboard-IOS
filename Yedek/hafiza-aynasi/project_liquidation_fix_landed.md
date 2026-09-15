---
name: Liquidation Channel Fix Landed (2026-05-09)
description: Bug 1 (positions:change → activeMissions:change) production'da; LiquidationWatcher + worker heartbeat + /health workers field aktif
type: project
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
---
**2026-05-09'da production'a deploy edilen kritik fix:**

Commit `7b09155` (main HEAD). MARKET pozisyon CREATED event'i artık doğru kanala (`activeMissions:change`) gidiyor. Worker (`ActiveMissionWorker`) ve API-side `LiquidationWatcher` her ikisi de event'i alıp cache'i senkron tutuyor. -100% PnL'de otomatik liquidation %100 çalışıyor (LIMIT path zaten doğruydu, MARKET path bu commit'te düzeldi).

**Production'da aktif:**
- `/health` → `workers: { activeMission: alive, liquidationWatcher: alive }`
- Worker heartbeat (`health:heartbeat:activeMissionWorker`) Redis SETEX 10s TTL
- LiquidationWatcher heartbeat (`health:heartbeat:liquidationWatcher`) her tick'te
- Defense-in-depth: worker process ölse bile API-side watcher devam eder
- Emergency script: `node dist/scripts/liquidate-underwater-positions.js [--apply]`

**Why:** ETH -219% pozisyonu kanal bug'ı yüzünden cache'te değildi, worker görmüyordu, manuel `pm2 restart` ile çözüldü. Aynı durum tekrarlanmasın diye Bug 1 fix + observability + emergency tooling birlikte deploy edildi.

**How to apply:** Yeni pozisyon-yaratma path'i eklerken **`activeMissions:change`** kanonik kanal — başka kanal kullanma. Yeni `prisma.activeMission.create` çağrısı `createActiveMissionWithEvent` wrapper'ından geçmeli (tek-noktalı publish garantisi).

**Bilinen ama bu turda çözülmeyen:**
- Inventory bloat: kullanıcılarda 9+ KEYBOARD oluşabiliyor (drop logic'inde stack/upgrade yerine new-row üretimi). Ayrı tur.
- iOS UI'da leverage display: backend doğru hesaplıyor (DB'de 1000x kayıtlı) ama UI'da 1x görünmüştü (cosmetic skin "Primal Ancient Keyboard" → backend `KEYBOARD level+1`). Ayrı tur.
- Boot crash root cause: ilk deploy denemesinde `backfillTradePairsForOwnedItems is not a function` hatası vardı, `rm -rf dist` + clean build sonrası reproduce edilemedi. Şüpheli: stale incremental build cache. `server.ts:73` çağrısı try/catch ile sarılmış (commit `7b09155`) — namespace kaybolsa bile API ayakta kalır.
