---
name: MONEY IN — No Spend Until Revenue
description: Launch öncesi harcama minimum; LLM yok; statik copy yeter; revenue proven olmadan opsiyonel infra açılmaz.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (The Reader) 2026-04-23'te net söyledi: "tamam para harcama şu an ... önce parayı içeri alacağız. MONEY IN."

**LAUNCH öncesi disiplin:**

1. **LLM entegrasyonu YOK (v1)**
   - Claude API call'lar yapmayın, önermeyin.
   - In-game "mentor" veya reflection LLM karakteri YOK.
   - Reflection ekranları **statik copy / template-based** — koddaki önceden yazılmış 20-50 varyant metric'e göre seçilir.
   - BYOK premium tier sonraki faza (v2+).

2. **Infrastructure minimum**
   - AWS baseline yeter: Fargate 1-2 task, RDS t4g.small, ElastiCache t4g.small, S3 basic.
   - "İyi olur" tier yok (Multi-AZ dışındaki replica, backup premium, monitoring premium).
   - CloudWatch free tier sınırında tut.
   - Domain + Apple Dev zorunlu, onun dışında aboneliğe hayır.

3. **Feature ekleme mantığı: Revenue-gate**
   - Her yeni feature sorusuna: "Bu MONEY IN'i hızlandırıyor mu, hızlandırmıyor mu?"
   - Yavaşlatan her şey FAZ 2+ (launch sonrası).
   - Polish, animasyon iyileştirmeleri, tutorial redesign → revenue sonrası.
   - Compliance ZORUNLU (Apple onayı olmadan revenue yok) — bu hariç.

4. **Pricing sabit**
   - Mevcut storekit tier'ları (Premium / Pro / Ultimate) korunur.
   - IAP ürünleri rename edilir (USD → P1X) ama yeni tier eklenmez.
   - Subscription paywall UI değiştirilmez — mevcut Caravan/Purchase ekranı kullanılır.

**Why:** Kullanıcı ticari disiplin koyuyor — para içeri girmeden dışarı para çıkmamalı. Startup fly-wheel: revenue → reinvest. Pre-launch harcama yokluğu, kırılganlık riski ve opsiyonel maliyetlerin çarpmasını önler.

**How to apply:**
- "Şunu ekleyelim mi" önerisi getirmeden önce: MONEY IN testi. Geçmiyorsa önerme.
- "Daha iyi olur" uyarıları v2 sonrası; launch'ta "just enough" disiplini.
- Compliance + LFA core + IAP + launch submission — sadece bu 4 iş.
- Her harcama yapmadan önce sor.
