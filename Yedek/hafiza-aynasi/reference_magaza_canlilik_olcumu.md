---
name: reference-magaza-canlilik-olcumu
description: "Oyun App Store'da mı" dört kapıdan ayrı ölçülür; numarayla iTunes sorgusu yayından 89 dk sonra hâlâ 0 döndü, ASC "removed from sale" şeridi bayat kaldı (21.263)
metadata:
  type: reference
---

App Store canlılığı TEK kapıdan ölçülmez — katmanlar farklı hızda tazelenir. 2026-09-15 ölçümü (yayın 16:48 İstanbul):

1. **Sayfa** `https://apps.apple.com/<ülke>/app/id6758083635` — tarayıcı kimliğiyle sor (curl kimliği 429 alır); HTTP 200 + başlık + sayfadaki `"offers"` fiyatı. 83. dakikada TR+US canlıydı.
2. **Paket adıyla** `itunes.apple.com/lookup?bundleId=com.pcs.cryptohighway&country=<cc>` — sayfayla birlikte canlı (TR 1 · US 1, "Free", 1.2).
3. **Adla arama** `itunes.apple.com/search?term=cryptohighway&country=<cc>&entity=software` — TR buldu; US 89. dakikada bulmadı (43 sonuç, limit 50, kesilme değil).
4. **Numarayla** `itunes.apple.com/lookup?id=6758083635` — EN YAVAŞ; 89. dakikada TR+US hâlâ 0. Tek başına "yok" kanıtı DEĞİL.

ASC tarafı: sürüm sayfasındaki "This app was removed from sale" şeridi, API kayıtları (`appStoreState READY_FOR_SALE` · `downloadable true` · 175 ülkede `releaseDate` bugün · `AVAILABLE`) ve canlı sayfa "yayında" derken bayat kaldı. Hakem halka açık sayfadır.

Apple dilinde "sale" = mağazada bulunabilirlik; ücretsiz uygulama da fiyat 0 ile "satıştadır". Reader'a "mağaza" dili kullanılır.

**How to apply:** "mağazada mı" sorulunca dört kapıyı ayrı sor, her cevabı kapının adıyla yaz; `asc-reach-report.ts`e canlı mağaza satırı eklenecekse 1+2'yi kullan, 4'ü değil.

İlgili: [[feedback-vakum-basari]] · [[feedback-yokluk-iddiasi]]
