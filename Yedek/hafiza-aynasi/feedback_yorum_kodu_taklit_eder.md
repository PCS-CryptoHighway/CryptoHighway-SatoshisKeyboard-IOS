---
name: feedback-yorum-kodu-taklit-eder
description: Bir kusuru ANLATAN yorum kusurun metnini ALINTILAR; metin tabanlı her nöbet iddiası önce yorumları ayıklamalı — yoksa nöbet kendi açıklamasını kusur sanar
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-31T06:55:41.247Z
---

Kaynak dosyaya karşı kurulan (metin tabanlı) her nöbet iddiası, **yorumları
bir kez ayıklayıp** ona karşı ölçülür. Ham kaynağa karşı `match`/`indexOf`/
`slice` kullanmak yanlış hüküm üretir.

**Why:** bu depoda her düzeltme, kusuru gerekçesiyle **yorumda anlatıyor** —
ve o anlatım kusurun kendi metnini **alıntılamak zorunda**. Sonuç: nöbetin
aradığı desen, onu koruyan yorumun içinde de geçer. Tek oturumda **üç kez**
yaşandı ve üçü de farklı biçimdeydi:

| Nasıl bozdu | Nerede |
|---|---|
| Pencere kayması — araya giren blok iddiayı yanlış yere taşıdı | `anti-cheat-adaleti`: `indexOf('if (isFlagged) {')` dosyadaki İLK eşleşmeyi buluyordu |
| Yorum içindeki alıntı yüzünden **yanlış kırmızı** | `bitis-tarihi-yoklugu`: 700 karakterlik pencerede `newExpiresAt` bir AÇIKLAMA satırındaydı |
| Yorum içindeki alıntı yüzünden **sayım şişti** | `google-orderid-yoklugu`: `data.orderId \|\| purchaseToken` 2 beklenirken 3 saydı |

**How to apply:**

1. Test dosyasının tepesinde yorumları **bir kez** ayıkla ve sabitle:
   ```ts
   const KOD = KAYNAK.split('\n')
     .filter(s => { const t = s.trim();
       return !t.startsWith('//') && !t.startsWith('*') && !t.startsWith('/*'); })
     .join('\n');
   ```
   Sonra bütün metin iddialarını `KOD`a kur, `KAYNAK`a değil.
2. Ayıklamanın kendisi için **vakum testi** yaz: `KOD.length < KAYNAK.length`
   **ve** gövdenin hâlâ orada olduğu (bir anahtar sembol) — aksi hâlde boş bir
   dizeye karşı ölçüm yaparsın ve her iddia "geçer".
3. Bir bloğu pencereyle değil **kuralın kendi sembolüyle** çapala: bloğu
   koruduğu çağrıdan (`sRem`, `updateSubscriptionStatus(`) türet
   ([[feedback_satir_referansi_curur]]).
4. Sabit karakter penceresi (`slice(bas, bas + 700)`) son çare; kullanılırsa
   pencere **bir sonraki bloğa taşmayacak** kadar dar olmalı.

⚠ Bu, [[feedback_yokluk_iddiasi]]'nın "yorumun kodu taklidi" maddesinin
operasyonel karşılığıdır — orada teşhis var, burada reçete.
