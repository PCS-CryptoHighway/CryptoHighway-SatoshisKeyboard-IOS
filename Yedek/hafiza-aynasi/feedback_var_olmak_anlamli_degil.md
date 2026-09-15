---
name: feedback-var-olmak-anlamli-degil
description: Bir kaydın/alanın VAR OLMASI anlamlı olduğunu göstermez; iki sayının AYRIŞMASI da tek başına kusur değildir — önce NEYİ ölçtükleri sorulur.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-22T03:12:25.016Z
---

İki kardeş yanılgı, ikisi de 2026-08-22'de aynı turda para gösterdi:

**1. `first(where:)` bulduğu için "veri var" sanmak.** Sunucu her hesabı
`percentage: pool === 'MAIN' ? 100 : 0` ile yaratıyordu; MARKET/SIGNAL
satırları **vardı, değerleri 0**. iOS o tabloyu birinci sırada okuyunca
`total × 0/100` = 0 çıkıyor ve Cüzdan **tüm parayı sıfır** gösteriyordu —
üstelik doğru olan fallback (%90/%10) tam da o kayıt yüzünden gölgeleniyordu.
Kayıt hiç doldurulmamış bir varsayılandı. (`?? 0` yasağının akrabası:
orada yokluk, burada anlamsız varlık.)

**2. "Ayrışıyor" demeyi teşhis sanmak.** `marketPoolAllocation` ile
`marketAvailableBalance` farklı sayılar veriyordu ve bunu kusur sayıp ikisini
tek kaynağa bağladım. Ölçüm tersini gösterdi: biri havuzun **boyu**, diğeri
**şu an harcanabilen** — ayrışmaları DOĞRU. Birleştirme 40 P1X'i ekranda
buharlaştırdı (%90+%10 şeritleri 960 ediyordu).

**Why:** İki kontrol de "bir şey bulundu mu" sorusuna bakıyor, "bulunan şey ne
anlama geliyor" sorusuna değil. Boş/eksik veriye karşı yazılan korumalar
(`?? 0`, `if let`, `first(where:)`) **dolu ama anlamsız** veriye karşı kör.

**How to apply:** Bir kaydı okumadan önce sor: *bu alanı KİM dolduruyor ve
doldurulmadıysa ne görünüyor?* Yazan kod yoksa (repo taraması: 0 çağrı) o alan
ölüdür ve fallback'i gölgelememelidir — kapı **anlamlılık** üzerine kurulur
(ör. toplam > 0), tek alanın varlığı üzerine değil. İki sayı ayrıştığında ise
önce **neyi ölçtüklerini** yaz; farklı büyüklükse ayrışma doğrudur, aynı
büyüklükse hangisinin kaynağa yakın olduğunu ölç.

İlgili: [[feedback-ham-sayi-yaniltir]] · [[feedback-vakum-basari]] ·
[[feedback-solve-dont-diagnose]] · [[feedback-satir-referansi-curur]]

**2026-09-05 eki — kod kanıtı ≠ etki kanıtı:** lens "arka plan zincirleri Prisma'yı yeniden bağlıyor → bağlantı merdiveni" dedi; mekanizma kodda VARDI. Düzeltmeyi yazdım, testleri geçti. Sonra tam süit boyunca saniyede bir bağlantı sayımı (boşta + yük altında): maks 12/100, merdiven yok. Düzeltme UYGULANMADI, dosyalar silindi, yeniden açma ölçütü yazıldı. Kural: bir mekanizmanın var olması etki ettiğini göstermez; ölçülmemiş etki için yazılan düzeltme ciladır ve bir sonraki kusurun saklanacağı yerdir. Kök neden bilinmiyorsa "bilmiyorum" yazılır, uydurulmaz.
