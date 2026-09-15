---
name: feedback-goruntu-okuma-uclu
description: "Görüntüler Read ile EN FAZLA 3'ERLİ okunur; daha fazlası tool çıktısını BOŞ döndürür ve ajan boş içeriğe bakıp uydurur."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-20T15:26:02.316Z
---

Bir mesajda 3'ten fazla görüntü `Read` edilirse tool çıktısı **sessizce boş
döner**. Hata yok, uyarı yok — yalnız içerik yok. Ajan o boşluğa bakıp
**uydurmaya** başlar ve sonuç "analiz edildi" diye raporlanır.

**Yaşanmış (2026-08-19/20):** 228 referans ekranını taramak için üç ajan
kuruldu. Biri raporunda birebir şunu yazdı: *"ilk ~50 okuma boş tool çıktısı
döndürdü"*; bir diğeri çözümü buldu: *"3'erli okumada düzgün render oluyor."*
Üç ajan da haftalık limitte düştü ve geriye tek kalıcı çıktı olarak bu teknik
kısıt kaldı.

**Why:** Bu, [[feedback-ham-sayi-yaniltir]] ve [[feedback-cast-iddiadir]] ile
aynı aile: **ölçüm aracının kendisi ölçülmeden sonuca güvenilmez.** Burada araç
sessizce başarısız oluyor ve başarısızlığı çıktının kendisiyle aynı şekle
sahip (boş ≠ hata). Aynı sınıfın diğer yüzü aynı oturumda yaşandı: zsh `$T`
değişkenini kelimelere bölmediği için mutasyon turu **hiç koşmadı** ve
"mutasyon geçti" sanılacaktı.

**How to apply:**
- Görüntü okumada dilim boyu **3**. Ajanlara verilen partiler 3'ün katı olsun
  (6 = 2 tur, 9 = 3 tur).
- Ajan promptuna kısıtı **gerekçesiyle** yaz: *"daha fazlasını okursan çıktı boş
  döner ve sen boş içeriğe bakıp uydurursun."*
- Şemaya `okundu: boolean` alanı koy — görülmeyen dosya **uydurulmaz**,
  `false` ile geçilir ve raporda sayılır.
- Toplu görüntü işi DAİMA `resume`+cache'li workflow olsun: limit/kesinti
  kısmi sonucu yok etmesin.

İlgili: [[feedback-ham-sayi-yaniltir]] · [[feedback-cast-iddiadir]] ·
[[feedback-nobet-sadakati]]
