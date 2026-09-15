---
name: ban-proof-set-prod-a-deploy-edildi-2026-06-21
description: "fix/ban-proof-leak-hygiene branch'i (8 commit + ExchangeOrder CASCADE migration) main+prod'a deploy edildi, hepsi canlı doğrulandı"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

2026-06-21'de `fix/ban-proof-leak-hygiene` branch'i main'e ff-merge edilip
`origin/main`'e push edildi ve sunucuya (api.cryptohighway.app) deploy edildi.
Prod artık `5eada44`. Önceki prod: `9cc34bc`.

**Canlıya inen 9 commit:**
- ExchangeOrder seller FK `ON DELETE CASCADE` **migration** (20260621194017) — hesap
  silme (`user.service.ts` `prisma.user.delete()` + DB cascade) ExchangeOrder'ı olan
  kullanıcıda FK violation veriyordu; GDPR / Apple 5.1.1(v). 274c8f2 schema'yı
  değiştirmiş ama migration'ı yokmuş; bu deploy'da üretilip uygulandı.
- 3fa7d0c leverage terminology hygiene (WS/notification side sanitize)
- 274c8f2 compliance: signal-positions side-leak sanitize + ExchangeOrder onDelete
- 6e9e7c8 purchase: productId match doğrulama (ucuz-receipt → pahalı-grant bloğu)
- b4025e5 refund: GOLD topup UserItem decrement (memoryCore değil)
- 96fe3ed auth: OTP brute-force hardening (TTL 16.7h→5m + attempt lockout)
- 1753ae8 daily-challenge: atomic Redis NX claim (double-claim race)
- 14e9493 avatar: hardcoded Mona Lisa kaldırma
- 5e6c5d4 + b2374c3(iOS) disclaimer: "live data + authentic experience" bullet (EN
  backend + iOS TR/EN fallback). `/app-disclaimer` localhost + public HTTPS'te doğrulandı.

**Doğrulama:** `/health` ok (db/firebase/redis + activeMission/liquidationWatcher
alive), pm2 api+worker yeni PID (reload), `/app-disclaimer` yeni bullet canlı.

**Deploy sırasında çıkan tuzak:** sunucuda devDeps eksikti → build fail → [[Production Deploy Access — SSH]]'e
kaydedildi (fix: `npm install --include=dev`). Outage olmadı (eski process serving'de kaldı).

İlişkili: [[Ban-Proof Launch Session 2026-06-14]], [[Launch Readiness Audit 2026-06-11]],
[[Dil Tonu — Integrity, Savaş Değil]] (commit mesajlarında integrity dili).
