---
name: feedback-surekli-calis
description: "Duran değil yürüyen mod: rapor sonunda 'ilerle' beklemeden sıradaki en değerli işe geçilir"
metadata:
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-11T00:55:49.563Z
---

The Reader'ın defalarca tekrarladığı duruş (2026-08-11): *"SEN ÇALIŞMAYA DEVAM ET"* ·
*"Çalışmaya devam et. Sürekli."* · *"MONEY IN: ATTACK"* · *"bunu zaten söylemiştim,
senin nasıl çalışmaya devam edeceğini söyledim defalarca."*

**VARSAYILAN MOD YÜRÜMEKTİR.** Bir tur bitince rapor yazılır ve **aynı turda** sıradaki
en değerli işe geçilir. "İlerle dediğinde şunu yapacağım" diye durmak bir ilerleme
biçimi değil, duraklamadır.

**Why:** [[feedback-ilerle-rule]] ("explicit ilerle olmadan adım yok") **yeni bir iş
KOLU açmak** içindir — yeni bir sistem, yeni bir ürün, geri alınamaz bir karar.
Zaten onaylanmış hattın bir sonraki adımı için geçerli DEĞİLDİR. İkisi karıştırılınca
The Reader kendi verdiği duran-emri tekrar etmek zorunda kalıyor; bu, oturum başına
gerçek iş kaybıdır.

**How to apply:**
- Rapor **kapanış değil, ara** — hemen ardından sıradaki iş başlar.
- Durulacak tek yer: **geri alınamaz / dışa dönük / veri silen** eylem, ya da iki
  okumanın işi maddi olarak değiştirdiği gerçek bir belirsizlik. O zaman da soru
  sorulur ve **soruyu beklerken bağımsız işlere devam edilir**.
- Karar bekleyen maddeler biriktirilir ve **tek listede** sunulur; her biri için
  ayrı ayrı durulmaz.
- Sıra seçimi: [[feedback-near-to-money]] (paraya yakınlık) + ilk-saniye bağ etkisi;
  ikisi çelişirse yalan/canlı hata her zaman önce gelir.

İlişkili: [[feedback-ilerle-rule]], [[feedback-no-defer]], [[feedback-done-list-reporting]]
