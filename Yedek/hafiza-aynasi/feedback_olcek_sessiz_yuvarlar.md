---
name: feedback-olcek-sessiz-yuvarlar
description: Bir değer farklı ölçekli iki kolon arasında geçerken DB sessizce yuvarlar; borç ve alacak bacakları asimetrik yuvarlanınca para YARATILIR.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-21T20:09:54.717Z
---

**Bir değer, ölçeği farklı iki kolon arasında geçiyorsa orada sessiz bir para hareketi vardır.** Postgres `numeric(p,s)` kolonuna sınır dışı ondalık yazarken **hata vermez** — sıfırdan uzağa yuvarlar. Yani aracın başarısı ile başarısızlığı aynı şekle sahiptir ([[feedback-vakum-basari]]).

**Why:** 2026-08-21'de ölçüldü — `price numeric(36,6)` → `reservedAmount numeric(36,2)` → `p1xBalance numeric(36,0)`. Borç bacağı `round(B−a)`, alacak bacağı `round(R+a)` olarak yuvarlanıyordu ve **bu ikisi eşit değil**: `10000−0.5 → 10000` (hiç düşmedi) ama `0+0.5 → 1` (kilitlendi). Sonuç: 0,5'lik bir emri açıp iptal etmek bakiyeyi **10.000 → 10.002** yapıyordu, tekrarlanabilir ve sınırsız. Aynı huniden geçen **üç canlı yüzey** vardı. Kusur aylardır oradaydı çünkü hiçbir test kesirli bir **toplam** kullanmamıştı — kesirli **fiyat** kullananların hepsi tamsayı toplam üretiyordu.

**How to apply:**
- Şemada bir tutar zincirini takip ederken **ölçekleri yan yana yaz**. Farklı ölçek gördüğün her sınır bir şüphe noktasıdır.
- Kapıyı **kolonun sahibine** koy (huninin boğazı), her çağrı yerine değil — bu iş için 11 çağrı yeri vardı, kapı **1**.
- **Taahhüt ↔ uzlaşma** ayır: yeni para bağlayan yol **REDDEDER**; açılmış işi kapatan yol **YUVARLAR + `logger.error`**. Uzlaşmada da reddetmek çıkmaz üretir (iptal edilemeyen emir = kilitli para).
- Sınırı **birim** üzerinde uygula, **toplam** üzerinde değil — kısmi dolum birim birim olur.
- Ölçeği büyütmek çözüm **değildir**; sorunu bir alt katmana taşır.
- Nöbeti **gerçek DB'de davranışla** kur: para say, iddia etme.

İlgili: [[feedback-vakum-basari]] · [[feedback-ham-sayi-yaniltir]] · [[feedback-ikiz-ekran]] · [[feedback-cast-iddiadir]]
