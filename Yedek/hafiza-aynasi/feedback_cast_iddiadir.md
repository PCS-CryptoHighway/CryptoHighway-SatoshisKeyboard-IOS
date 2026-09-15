---
name: feedback-cast-iddiadir
description: "TypeScript cast'i (`as`) bir kontrol değil bir İDDİADIR; dış girdi üzerinde kullanılınca hatayı gizler ve çalışma zamanında patlar — tip iddia edilmez, DARALTILIR."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-19T02:17:16.748Z
---

`x as T` bir doğrulama değildir. Derleyiciyi **susturur**; girdiyi
denetlemez. Dış girdi (query/params/body/JSON/env) üzerinde kullanıldığında
tipin yanlış olduğu an çalışma zamanına ertelenir ve orada patlar.

**Yaşanmış (2026-08-19, canlıda, App Store incelemesi açıkken):**
`const q = (req.query.lang as string | undefined)?.toLowerCase();`
`?lang=tr&lang=en` gelince Express `['tr','en']` üretir; dizide
`toLowerCase` yoktur → TypeError → **500**. Altı genel URL birden döküldü,
`/privacy` ve `/terms` dahil — yani ASC formunda Apple'a **verilen**
adresler. Cast, tam da denetlenmesi gereken yeri denetimden muaf tutuyordu.

**Why:** Cast, tipin doğru olduğunu SÖYLEMEKTİR. Bir kontrol yerine geçmez
ve `tsc` temiz kalır — yani yeşil derleme, denetlenmemiş bir varsayımı
"doğrulanmış" gibi gösterir. Aynı sınıfın diğer yüzleri: `SUM(NULL)`ı 0
sanmak, `.has()` ile "satılabilir mi" diye sormak, bellekteki bayat bir
alanı DB gerçeği sanmak. Hepsi *çıkarım*ı *ölçüm* yerine koyuyor.

**How to apply:**
- Dış girdiyi `as` ile geçme — **daralt**: `Array.isArray(raw) ? raw.at(-1) : raw`,
  sonra `typeof v === 'string'`.
- Tekrarlanabilen query parametresi DAİMA dizi olabilir; tek kural seç ve
  yaz (bu depoda: **son yazılan kazanır**).
- Aynı ayrıştırma iki dosyada varsa ikisi de kırıktır — tek kaynağa bağla
  ([[feedback-ikiz-ekran]]).
- Kapı yazarken sorulan soruyla üretilen mesajın aynı şeyi söylediğini
  doğrula: *"satır var mı"* ile *"satılabilir mi"* aynı soru değildir.

İlgili: [[feedback-ham-sayi-yaniltir]] · [[feedback-solve-dont-diagnose]] ·
[[feedback-ikiz-ekran]]
