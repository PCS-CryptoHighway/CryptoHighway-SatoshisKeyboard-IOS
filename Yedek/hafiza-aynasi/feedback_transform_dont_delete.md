---
name: Dönüştür, Silme/Gizleme — MONEY IN Prensibi
description: Gated/hidden her feature silinmez; her biri bir MONEY IN rolü ile dönüştürülür. Launch'ta gate, post-launch'ta transform.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Bir feature launch'a hazır değilse **silinmez ve kaybedilmez**. Route mount atlanır veya UI gate'lenir, kod latent kalır. Her gated feature için plan'da bir **dönüşüm rolü** tanımlanır: hangi revenue angle'a bağlanır, v1.1+ iteration'da hangi MONEY IN mekaniği ile canlanır.

**Why:** Kullanıcı (2026-04-23) açıkça koydu: "bir seyleri silmek ve ya gizlemek yerine onlari donustur gercekten MONEY IN." Silmek = geçmişteki iş kaybı. Gizlemek = ekonomik potansiyel kaybı. Dönüştürmek = aynı koddan yeni revenue kanalı.

**How to apply:**
- Yeni iş önerirken "feature X silinecek / gizlenecek" diyorsan dur, dönüşüm rolü bul
- Launch kapsamı LFA-only + Premium CTA + StoreItem marketplace; diğer her feature gated → her birinin post-launch transform hedefi plan §16'da yazılı
- Örnek: `features/p2p/` (USDT/ONCHAIN currency exchange, ban riski) → silinmedi, Gold Auction House'a dönüştürme roadmap'i var
- Örnek: Pro tab → silinmedi, Ultimate-tier Trading Simulator'a dönüştürme var
- Örnek: Signal tab → silinmedi, Daily LFA Challenge'a dönüştürme var

Kural: "Hide & forget" değil — "**Gate & transform**". Her hidden feature bir v1.1+ update için hazır revenue fırsatı.
