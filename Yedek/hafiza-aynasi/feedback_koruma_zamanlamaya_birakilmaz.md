---
name: feedback-koruma-zamanlamaya-birakilmaz
description: "Yarış testini Promise.all'a bırakmak yalancı yeşil üretir; ve bir catch'in VAR OLMASI doğru aralığı sardığı anlamına gelmez."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-22T03:12:54.330Z
---

Aynı turda (2026-08-22) iki koruma da "duruyor gibi görünüp" işini yapmadı:

**1. Zamanlamaya bırakılan yarış testi.** Çift-teminat-iadesi testini
`Promise.all([closeAll(u), closeAll(u)])` ile yazdım. Mutasyon (yüklemi sök)
uygulandığında **tek pozisyonlu senaryo YEŞİL kaldı** — iki `$transaction` DB
kilidinde sıralandı, yarış penceresi kendiliğinden kapandı. Üç pozisyonluda
yakalandı. Yani koruma kurala değil **pozisyon sayısına** bağlıydı.
Çözüm: yarışı deterministik kur — `findMany`yi bir kez yap, **aynı diziyi iki
akışa ver**. Bu, "iki istek aynı kümeyi okudu" durumunun tam karşılığıdır ve
kilit zamanlamasından bağımsızdır. (Gerekirse iç fonksiyonu test için export
et; gerekçesini kodda yaz.)

**2. Yanlış aralığı saran catch.** Onegetsu ücretinin iade telafisini
dosyadaki mevcut dış `catch`e bağladım. Ölçüm: o `try` satır 330'da başlıyor,
kusurun gerçekleştiği `Promise.all([getLFAState, …])` satır 271'de — yani
telafi **kapsamın dışındaydı**. Davranış testi kırmızı kaldı ve sebebi buydu.
Çözüm: gövdeyi iç fonksiyona alıp telafiyi **en dışa** koymak.

**Why:** İkisi de "koruma var mı" sorusuna EVET cevabı veriyor ama "koruma
gerçekten o anı kapsıyor mu" sorusuna hayır. Bu, exit-0 vakumunun kontrol-akışı
biçimidir: başarısızlık başarıyla aynı şekle sahip.

**How to apply:** Yarış testi yazarken önce sor: *bu testin yakalaması için
hangi iki işlemin hangi sırada olması gerekiyor, ve bunu ZAMANLAMA mı yoksa
KURULUM mu sağlıyor?* Zamanlama ise deterministik hâle getir. `try/catch`
eklerken `try`ın **ilk satırını** kusurun gerçekleştiği satırla karşılaştır —
satır numarasıyla, gözle değil. Her ikisinde de kanıt aynı: mutasyonu uygula,
**tam o testin** kırıldığını gör; kırılmıyorsa koruma yoktur.

İlgili: [[feedback-vakum-basari]] · [[feedback-flaky-test-is-signal]] ·
[[feedback-var-olmak-anlamli-degil]] · [[feedback-ikiz-ekran]]
