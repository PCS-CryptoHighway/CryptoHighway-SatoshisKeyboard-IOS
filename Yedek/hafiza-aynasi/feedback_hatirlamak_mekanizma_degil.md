---
name: feedback-hatirlamak-mekanizma-degil
description: "Bir kusur tekrarlıyorsa çözüm 'bir dahakine hatırla' olamaz. Tekrarın şekli, kapının nereye kurulacağını söyler: kapsam ELLE yazılmışsa desenden TÜRET."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-23T03:55:01.577Z
---

Bir kusur ikinci kez oluyorsa, ilk seferki çözüm **yorumdu**. Bu depoda üç
sezon boyunca aynı hat üç kez kırıldı ve her seferinde düzeltme "bir dahakine
dikkat et" biçiminde yazıldı:

| Sezon | Eksik olan | Sonuç |
|---|---|---|
| **1** | ASC ürünü hiç yaratılmadı | **61 ilerleme · 0 premium satış** — talep sinyali sanıldı, oysa satılamıyordu |
| **2** | `PackDefinition` yoktu | devir gecesine 6 gün kala yakalandı |
| **3** | fiyat haritası + aktivasyon listesi | ürün ASC'de READY oldu ama satılsa geliri **0 USD** ölçülürdü |

Her seferinde kod tarafı doğruydu; eksik olan **bir satırdı** ve o satırın
yokluğu hiçbir şey bağırtmıyordu. Highway Pass, kataloğun **tek tekrarlayan
gelir hattı** — yani en pahalı yerde en sessiz kusur.

Ve her seferinde dosyanın kendi yorumu bir öncekini anlatıyordu:
*"anahtar burada durursa kimsenin hatırlaması gerekmez"*. **Hatırlanmadı.**

**Why:** Tekrarlayan kusurun sebebi dikkatsizlik değil **yapıdır**: bir bilgi
N ayrı yere ELLE yazılıyorsa, N−1'i güncellenip biri unutulur ve unutulan
sessiz kalır. Yorum bir kapı değildir; yalnız kapıyı yazacak kişiye
hitap eder ve o kişi zaten oradan geçmiştir.

**How to apply:**
- Bir kusur **ikinci kez** olduğunda düzeltmenin kendisini değil, **tekrarın
  şeklini** düzelt: aynı bilgi kaç yerde yaşıyor? Nöbet o kümenin **tamamını**
  gezsin.
- **Kapsamı elle listeleme, DESENDEN TÜRET.** Elle liste sessizce eskir:
  `packler.filter(p => /__premium_pass$/.test(p.key))` — yeni sezon eklendiği
  anda nöbetin kapsamına kendiliğinden girer. Emsal:
  `tests/store-product/sezon-aktivasyon-kapsami.test.ts`.
- Türetilen kümeye **vakum koruması** şart — desen tutmazsa küme boşalır ve
  `every`/`for` sessizce geçer ([[feedback-vakum-basari]]).
- Bir alet *"tek komut hepsini denetler"* diye iddia ediyorsa, **o cümleyi de
  denetle**: liste gerçekten kapsıyor mu? (Sezon 3'te o cümle sessizce
  yanlışa dönmüştü.)
- Aynı aile: [[feedback-ikiz-ekran]] (tek yerde kapatılan kusur ikizinde
  yaşar) · [[feedback-satir-referansi-curur]] (çapa çürür, sembolle bağla) ·
  [[feedback-yokluk-iddiasi]] ("kapı yok" demeden önce ara — çoğu zaman
  yazılmıştır, yalnız koşturulmamıştır).

**2026-08-30 — YENİ YÜZ: kusur "ikinci kez doğmadı", HÜKÜM HİÇ UYGULANMADI.**
Ve sebebi ölçüldü: **nöbetin kendisi kusuru çiviliyordu.**

TME tasarımı 6 hakem turundan geçmiş ve karara bağlamış
(`Doctrine/TME_STREAK_DESIGN_V5.md:976`):
`HOW DO YOU FINISH 4 MORE?` ✘ → `HOW DO YOU FINISH THE SITTING?` ✔
Gerekçe Reader'ın kendi 6. kuralı: *"performans sırasında sayı yok; SAYI
ZİHNİ LİMİTİN ALTINDA TUTAN ÇIPADIR"* ([[user_sinav_cekme_doktrini]]).

Kod **reddedilen biçimi** taşıyordu. Ve düzeltince tam süit onu **regresyon**
saydı, çünkü `tests/tme/tme.service.test.ts:956` birebir
`expect(home.askLine).toBe('HOW DO YOU FINISH 6 MORE?')` diyordu.

⇒ **Hüküm tasarımda kaldı çünkü test onun TERSİNİ savunuyordu.** Düzeltmeye
kalkan herkes kırmızı görür ve *"bir şeyi bozdum"* diye geri alırdı. Kapı,
koruduğunu sandığı şeyin **yerine kusuru bekliyordu**.

**İki ders, ikisi de mekanizma:**
1. **Bir tasarım belgesi kapı DEĞİLDİR.** Hakem ✔/✘ yazdı, kimse kodun uyup
   uymadığını SORMADI. Mühür ancak bir teste bağlıysa yaşar.
2. **Kırmızı bir nöbet her zaman "sen bozdun" demez.** Önce sor: *nöbet doğru
   şeyi mi çiviliyor?* Burada test kararsız değildi (`feedback_flaky_test_is_signal`
   sınıfı değil) — **kararlı biçimde yanlıştı**, ki bu daha sinsidir.

⇒ **Açık soru (ölçülmedi, yazılıyor):** `Doctrine/` altındaki hakem
hükümlerinden başka kaçı koda ulaşmamış? Bu bir örnek olabilir.

**2026-09-06 — ÜÇÜNCÜ YÜZ: kapsamı ELLE yazan bendim ve %32'sini kaçırdım.**
20.33'te (cihazdaki hesap sınırı) kaynağı elle taradım, **61 anahtar**
sınıflandırdım ve listeyi doğru sandım. Sonra nöbeti yazdım; nöbet aynı
kaynağı KENDİ tarayınca **32 anahtar daha** çıktı (`ordersHomecoming*` ·
`patronTenure*` · `vipReign*` · `achievement.unlocked.*` · `fx.*` ·
`reviewPrompt.*`…). Son kapsam 68 anahtar + 11 önek.

Farkı yaratan şey nöbetin SORUSUYDU: *"listem doğru mu"* değil,
**"listede olmayan bir anahtar var mı"**. Birincisi listeyi doğrular,
ikincisi listeyi ÜRETTİRİR — ve yeni bir anahtar ekleyeni onu
sınıflandırmaya MECBUR bırakır.

⇒ Bir kapsam listesi yazdığında, onu doğrulayan değil **tamamlayan** nöbeti
yaz. Ben bile elle taradığımda üçte bir kaçırıyorum.
