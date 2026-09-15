---
name: money-in-master-plan
description: "Limit-dayanıklı MONEY IN yol haritası ~/.claude/plans/money-in-master-plan.md — PULSE+TRIAL workflow resume ID'si, gelir-açılış operasyonu (OFFERS/SEASON-premium/EVENTS/ORDERS/ADS), prod flag gerçek durumu"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-30T14:50:12.922Z
---

**MONEY IN master planı:** `~/.claude/plans/money-in-master-plan.md` — kesinti sonrası TEK devam kaynağı (2026-07-30).

Kritik anlık gerçekler:
- Prod flag'leri (salt-okuma doğrulandı 2026-07-30): DAILY/QUESTS/SEASON/VIP **AÇIK %100**; OFFERS/EVENTS/ORDERS/ADS kapalı; `season_launch_1` ACTIVE (19 Ağu'ya kadar) ama `premiumPackKey=null` (premium satılamıyor); 3 LiveEvent bayat tarihli. Eski "6 flag karanlık" notları BAYAT.
- Aktif tasarım workflow'u: PULSE (MLBB red-dot ağı) + TRIAL/REFORGE (CryptoMarket 1x→11000x tadımı) — run `wf_a6356767-0cc`, resume komutu planda.
- Backend'de commit'lenmemiş: purchase idempotency regresyon testleri + mock deterministik tx yolu (jest sonucu bekliyordu).
- Revenue kod yolu uçtan uca doğrulandı: (provider,transactionId) unique + replay-200 + 409 + atomik grant PROD'DA CANLI.

**Why:** Kullanıcı limit kesintilerinde iş kaybı yaşamamak için kalıcı plan istedi; gelir açılışı governance (ASC teyidi) + uygulama (flip komutları) olarak bölündü.
**How to apply:** Oturum başında planı oku; her büyük adımdan sonra planı GÜNCELLE; flip'ler yalnız kullanıcı onayıyla. İlgili: [[project_launch_flags_runbook]] [[project_iap_launch_audit]]

**PULSE+TRIAL LANDED (2026-07-30 gece, build 218):** PULSE v1 iOS'ta (ebf0c49 — PulseLedger 4 kaynak + tab/SideMenu rozetleri, orderVictory düşürüldü); REFORGE TRIAL uçtan uca (backend b0181cd PROD'DA karanlık: UserTrialGrant migration uygulandı + REFORGE_TRIAL_ENABLED kapalı seed + LIMIT-fill consume dürüstlük fix'i; iOS 925e8ca TASTE THE FORGE). Trial açılışı = flag flip (kullanıcı kararı). İdempotency testleri commit'li (7fbe931; 4 pre-existing kırık topup testi kuyrukta).
