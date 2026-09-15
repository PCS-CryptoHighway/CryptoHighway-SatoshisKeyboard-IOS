---
name: feedback-route-at-birth
description: "Yeni bulgu/kapı envantere yazılırken route AYNI yazımda atanır; route'suz kalem Reader'a gitmez — üç soruluk yetki testi."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-17T15:29:10.021Z
---

**Bir dalga yeni bir kapı üretiyorsa (yeni bulgu, çelişki, eşik), o kalem
envantere yazılırken `route` alanı AYNI YAZIMDA doldurulur.** `route`suz kalem
yoktur; `route`suz kalem Reader'a **gitmez**.

Üç soru, sırayla — ilk `EVET`te durur:

| Soru | EVET ise |
|---|---|
| Apple hesabında el gerektiriyor mu? Üçüncü kişinin kimliği/rızası mı? TME flip mi? | **`READER-EL`** |
| Ekonomi / LiveOps / prod verisi mi? | **`OLCUM`** — ölçüm karar verir |
| Copy · ton · anlatım · eşik · kadraj · adlandırma · compliance-[Ç] mi? | **`SKILL`** — karar VERİLMİŞTİR, Reader'ın **veto** hakkı vardır |

Üçüne de `HAYIR` → `BLOCKED-*` ya da `STALE`. Reader'a giden **dördüncü yol
yoktur**.

**Why:** 2026-08-17'de The Reader *"hala neden bana soruyorsun"* dedi ve
ölçüm onu doğruladı. Triyaj mekanizması ÇALIŞIYORDU — `autenticity-envanter`
devraldığı 206 kalemi `route` taşıyan bir array'de tutuyor, 11'i
`KARAR-VERİLDİ`. Kusur unutmak değil **ASİMETRİ**: o oturumda ürettiğim 6 yeni
kalemi `route` taşıyamayan bir şekle (düz string) yazdım, altısının metni de
"Karar Reader'in" ile bitti. Tabloya vurunca 1'i Reader'ın, 1'i embargolu,
1'i zaten kapanmış, **4'ü benimdi**. Yani devraldığım kalemleri yönlendirdim,
kendi ürettiklerimi yönlendirmedim.

Daha kötüsü: asimetri **derlenen koda** sızdı —
`PasswordPolicy.swift`'te tek işi *"Reader kapısı"* demek olan bir
`static let kayitKapisiReaderdaBekliyor` duruyordu. Yetki bendeyken yazılmış
bir bekleme sabiti.

**How to apply:** yeni kalemi yazarken önce `route`u yaz, sonra metni. Kalem
`SKILL`e düşüyorsa dalgayı *"sende bekleyen N karar"* satırıyla KAPATMA —
hükmü ver, gerekçesini yaz, uygula; Reader veto etmezse geçerlidir. Bir kararı
koda `= true` sabiti olarak park etme: karar senin yetki alanındaysa o sabit
kusurun kendisidir. Kapı gerçekten `READER-EL` ise envanterde öyle yazar ve
canlı raporun imlecinde neyin beklendiği görünür.

İlgili: [[glossary-autenticity-money-in]] · [[feedback-ilerle-rule]] ·
[[feedback-skill-always-active]] · [[feedback-ikiz-ekran]] ·
[[feedback-ham-sayi-yaniltir]]
