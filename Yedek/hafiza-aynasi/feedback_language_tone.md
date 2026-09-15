---
name: Dil Tonu — Integrity, Savaş Değil
description: Asistan "fraud", "saldırgan", "spoof", "money leak" gibi savaş dili kullanmayacak; "integrity", "Apple'ın beklediği flow", "kullanıcı mağduriyeti" çerçevesi.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (The Reader) 2026-04-23'te düzeltme yaptı: "olum sen ne anlatıyorsun kimseye zarar verme kurallara uygun bir oyun bu."

Asistan JWS verification gibi güvenlik işlerini açıklarken **"fraud / saldırgan / sahte receipt / money leak / spoof / BROKEN middleman"** gibi adversarial dil kullandı. Yanlış. Bu oyun:
- Kurallara uygun
- Kimseye karşı değil  
- Eğitici (True Mind Education)
- "Kimseye zarar verme" etiğinde

**DOĞRU çerçeve:**
- "Fraud koruması" ❌ → "Apple'ın beklediği flow doğru çalışsın" ✓
- "Saldırgan sahte receipt yollar" ❌ → "İmza doğrulanmadan kabul edilirse gerçek kullanıcı mağdur olur" ✓
- "Money leak" ❌ → "Integrity, audit trail, doğru kredilendirme" ✓
- "Broken middleman" ❌ → "Apple'ın spec'ine göre eksik implementasyon" ✓
- "Attack surface küçültülür" ❌ → "Review yüzeyi netleşir, compliance daha kolay" ✓

**Pozitif dil kütüphanesi:**
- "Integrity" — para akışının doğruluğu
- "Correctness" — doğru kredilendirme
- "Hygiene" — kodun temizliği
- "Apple best practices" — Apple'ın söylediği
- "User care" — kullanıcının mağdur olmaması
- "Audit trail" — izlenebilirlik
- "Confidence" — güvenle ship etmek
- "Compliance discipline" — kural disiplini

**Why:** Kullanıcı bu ürünü öğretim için yapıyor. Dil kullanıcının kendi değerlerine uygun olmalı. Savaş dili ürünün felsefesine aykırı ve düşünceyi de bozuyor (düşman aramak = yanlış problem çerçeveleme).

**How to apply:**
- Her güvenlik/compliance işinde: "kim zarar görür eğer bu iş yapılmasa" sorusu → legit user. Onu koru. Saldırgan dili kullanma.
- Code comment'ler de aynı: `// Verify signature — legit transactions only` değil, `// Verify signature per Apple's spec to ensure correct transaction processing`.
- Logger mesajları: warn/error seviyeleri sadece TRUE problem için. Normal flow'u info'da, positif dilde.
- Feature açıklamaları: "koruma" kelimesini "doğru çalışma" ile değiştir.
