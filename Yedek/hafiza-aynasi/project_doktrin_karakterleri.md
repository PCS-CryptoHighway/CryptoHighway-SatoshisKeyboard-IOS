---
name: project-doktrin-karakterleri
description: "Doktrin Karakterleri tasarım yönü: karakter KAZANILIR (etkinlik/rank/streak), mevcut doktrinler artık KOSTÜM (satılabilir); ayrı slot"
metadata:
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-10T23:08:52.972Z
---

The Reader'ın 2026-08-11 tasarım direktifi. Kataloğun "İKİ DEFTER" önerisinin
(kazanılan Item ↔ satılan Regalia) onun kendi diliyle çok daha güçlü hâli.

**AYRIM — kanonun yeni omurgası:**
- **DOKTRİN KARAKTERİ = KAZANILIR, asla satılmaz.** LFA slotunda DEĞİL, **ayrı bir
  slotta** kuşanılır. Drop değildir; **etkinlik başarısı** ve **sıralama rank ödülü**
  olarak doğrudan verilir. (Streak milestone'ları da aday kanal — ayrı tasarım turunda.)
- **MEVCUT DOKTRİNLER (BUSHIDO / TEMPEST / TETSU) → KOSTÜM.** Her karaktere giydirilir;
  satılabilir; Highway Pass şeridinde ve etkinliklerde de dağıtılır. Yeni kostümler eklenir.
- Başlangıç: **3 karakter.**

**KARAKTER TAKSONOMİSİ:** Karakterler İNSAN'dır ve üç gücü taşıyabilir/kontrol edebilir:
bir **ELEMENTİN** Fiziksel/Evrensel gücü · bir **HAYVANIN** Duygusal/Mental gücü ·
bir **ROBOTUN** AI/Computer gücü.
- 3 insan tipi: **KEEPER** (sabırlı inanan) · **RUSHER** (sabırsız inanan) ·
  **BREAKER** (yalancı bozguncu)

> 🔒 **İSİM KARARI VERİLDİ — [66], The Reader, 2026-08-23.** Üçlü
> `Reader / Rusher / Hacker` idi; **`KEEPER · RUSHER · BREAKER`** oldu.
>
> **Neden değişti ve neyin değişmediği** (ikisi de karışıyor, ayrı yazılıyor):
> · `READER` bir **UNVAN** olarak KALIR — bu ayrı bir karar ([199] = *kalsın*).
>   The Reader kimliği oyunda görünür olmaya devam eder; değişen yalnız
>   **karakter sınıfının adı**.
> · `Hacker` → `BREAKER`: "hacker" gerçek dünyada bir meslek/kimlik ve
>   *"yalancı bozguncu"* anlamını taşımıyor — ad, tarif ettiği şeyi
>   söylemiyordu. `BREAKER` söylüyor.
> · Üçü de **[K] sınıfıdır** (çevrilmez — `glossary_naming`) ve **KAZANILIR**;
>   satılmaz. Kostüm satılabilir, karakter satılamaz.
>
> ⚠ Kodda henüz karar izi YOK ve olmamalı: doktrin karakterleri **F7**'dir,
> F6 (ilk gerçek satın alma) kapanmadan başlamaz. Bu mühür, isim kararının
> kod yazılana kadar bayatlamamasını sağlar.
- 10 element: Karbon(C) · Hidrojen(H) · Oksijen(O) · Azot(N) · Kripton(Kr) *lazer ve
  aydınlatma* · Silisyum(Si) · Alüminyum(Al) *hız ve soğutma* · Demir(Fe) · Uranyum(U)
  *dayanıklılık ve yıkım* · Lityum(Li) *batarya ve teknoloji*

**Why:** Onboarding'in "doktrin kazanılır, asla satın alınmaz" cümlesi bugün prod'da
YANLIŞ — doktrin parçaları vendor'da 25.000-120.000 Gold'a satılıyor. Bu tasarım yalanı
metinle örtmek yerine ÜRÜNÜ ikiye ayırarak çözüyor: kazanılan şey (karakter) gerçekten
satılamaz olur, satılan şey (kostüm) hiçbir şey iddia etmez.

**How to apply:**
- Kanon cümlesi bu ayrıma göre yeniden yazılır (eski "yaldıza taşı" önerisi ARTIK GEÇERSİZ
  — tasarım değişti; cümle karakter/kostüm ayrımını söylemeli).
- Karakter **yapısal olarak** satılamaz kılınır (şema gerçeği, kural değil): `Item`
  tablosunda DEĞİL → drop havuzuna giremez, oyuncu pazarında listelenemez.
- Kostüm hiçbir güç taşımaz; kartında kalıcı "bu parça hiçbir stat vermez" etiketi.
- Karakter güç taşıyacaksa LFA'ya DOKUNAMAZ (LFA mekanikleri DONUK) ve
  "güç → daha iyi sıralama → daha çok karakter" döngüsü yapısal olarak kesilmelidir.
- Kombinatoryal patlama riski (3 × 10 × hayvan × robot × kostüm): v1 kapsamı skill
  tarafından sınırlanır.

İlişkili: [[project-identity-lines]], [[glossary-lfa]], [[glossary-naming]],
[[project-lfacore-score-truth]], [[feedback-transform-dont-delete]]
