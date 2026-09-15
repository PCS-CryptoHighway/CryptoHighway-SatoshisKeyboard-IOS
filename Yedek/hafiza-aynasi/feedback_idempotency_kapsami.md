---
name: feedback-idempotency-kapsami
description: "Bir idempotency anahtarı YANLIŞ KAPSAMDA olabilir — anahtar satır başınayken korunması gereken şey kullanıcı başınaysa, \"tekrar-güvenli\" kod aynı ayda iki kez öder."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-22T09:06:34.135Z
---

**Bir idempotency anahtarının VAR OLMASI, doğru şeyi koruduğu anlamına gelmez.**

`subscription-monthly-grant.job` anahtarı `(subscriptionId, reason, monthIndex)`
taşıyordu ve başlığı *"idempotency ile tekrar-güvenli"* diyordu. **Doğruydu ve
yetersizdi:** anahtar **satır** başına tekilleştiriyor, ama korunması gereken şey
**kullanıcı** başına aylık ödemeydi. Bir kullanıcının aynı anda iki ACTIVE satırı
olduğunda ikisi de kendi anahtarını çözüyor ve ikisi de ödeniyordu.

**Prod kanıtı (2026-08-22, salt-okur):** 14 ACTIVE satır / 13 kullanıcı; biri iki
satırlı (HEDİYE Basic t1 + ÖDEMELİ Ultimate t4) ve `SubscriptionGrantLog` o
kullanıcı için `monthIndex=1, MONTHLY_RENEWAL` altında **iki kayıt** taşıyor.

**İki satır nasıl doğdu:** kurucu ödülü `originalTransactionId: null` ömürlük bir
satır yazıyor; satın alma yolu mevcut satırı **yalnız**
`findUnique({ where: { originalTransactionId } })` ile arıyor — `null`'lı satırı
hiçbir zaman bulamaz ve ikinci satırı yaratır. **Bir arama anahtarı, aramadığı
kaydı yok sayar; kod bunu "yeni müşteri" diye okur.**

**Why:** Bu sınıfın üç akrabası zaten kayıtlı — [[feedback-vakum-basari]] (aracın
başarısızlığı başarısıyla aynı şekle sahip), [[feedback-koruma-zamanlamaya-birakilmaz]],
[[feedback-var-olmak-anlamli-degil]]. Ortak kök: **bir korumanın varlığı denetlenir,
KAPSAMI denetlenmez.** Ve kapsam hatası ölçekle büyür: burada bugün 1 kullanıcı,
ama ödül *"ilk 10.000 kullanıcıya ömür boyu Basic"* olduğu için o kohorttan abonelik
alan **herkes** iki satırlı doğar — launch'ta sistematik.

**How to apply:** Bir idempotency/unique anahtarı gördüğünde iki soruyu ayrı ayrı
sor: **(1)** anahtar neyi tekilleştiriyor? **(2)** iş kuralı neyi tekilleştirmek
istiyor? İkisi farklıysa anahtar sessizce yanlıştır. Ölçüm komutu iddiadan ucuzdur:
`GROUP BY (userId, monthIndex, reason) HAVING COUNT(*) > 1` — kayıt, koda karşı
tartışılmaz.

Ve düzeltirken **kapsamı daraltan kapı kendi vakumunu üretir**: "kullanıcı başına
tek satır seç" kapısı, seçim haritası boş dönerse HER satırı atlar ve cron
`granted: 0` ile exit 0 verir. Kapının kendisi vakum korumasıyla birlikte iner.

İlgili: [[feedback-vakum-basari]] · [[feedback-ham-sayi-yaniltir]] ·
[[feedback-var-olmak-anlamli-degil]] · [[feedback-money-in]]
