---
name: feedback-nobet-sadakati
description: "Kanıt nöbeti gerçek oyuncunun görmediği bir hâl üretiyorsa kanıt değil, yanlış yönlendirmedir — sahte bug ürettirir."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-17T22:13:09.782Z
---

Bir DEBUG nöbeti (`-uiProbe …`) bir yüzeyi sahneye koyarken **kaynakta**
gate'lenir — türev dallarda değil. Nöbet gerçek bir oyuncunun asla
görmediği **melez** bir hâl üretiyorsa, o kare kanıt değildir ve
**olmayan bir kusur icat ettirir.**

**Why:** 2026-08-18, B7. `OrderHubView`'ın üye-olmayan dalını kanıtlamak
için nöbeti yalnız `if let me = s.me` dalına koydum. Sonuç: ekranda **üye
hero'su + üye arma salonu + üye-olmayan boş durumu** aynı anda çıktı. O
uzun melez sayfada yeni eklediğim CTA tab bar'ın altında görünüyordu →
"layout hatası" teşhisi koyup `.padding(.bottom, 40)` ekledim. İki kare
**birebir aynı** çıktı (değişiklik iddiasını doğrulamıyordu) ve geri
alındı. Nöbet kaynakta gate'lenince (`let me = force ? nil : s.me` —
`myOrder`, hero aksanı, üye sayısı, arma salonu, standing **hepsi** ondan
türüyor) gerçek sayfa çıktı: kısa, nötr, ve buton tab bar'ın **tamamen
üstünde**. **Layout hatası hiç yoktu; hatalı olan aletti.**

**How to apply:**
1. Nöbet yazmadan önce sor: *"bu hâli gerçek bir oyuncu hangi koşulda
   görür?"* Cevap yoksa nöbet yanlış yerde.
2. Ekranın **tek türetme kaynağını** bul (burada `s.me`) ve gate'i ORAYA
   koy; alt dalları tek tek gate'lemek melez üretir.
3. Nöbet ile üretim **aynı gövdeyi** koşsun — kapının mantığı tek yere
   çıkarılır (`b3OpenStage()` emsali), yoksa nöbet kendi yazdığı yolu
   doğrular ve kanıt değeri sıfırdır.
4. `#if DEBUG` + Release'de sabit `false` computed property → derleyici
   katlar, sürüm etkisi sıfır.
5. ⚠ `sim-probe.sh` **build/install YAPMAZ**: yeni nöbet eklenince
   `simctl install` şart, yoksa nöbet **eski ikilide** koşar, iz basılır
   ama `case` sessizce eşleşmez ve kare yanlış ekranı gösterir.

İlgili: [[feedback-ham-sayi-yaniltir]] (ölçüm aleti yanlışsa sayı yalan
söyler) · [[feedback-solve-dont-diagnose]] · [[feedback-done-list-reporting]]
(kanıt metin değil görüntüdür — ama görüntü de ancak DOĞRU yüzeyi
gösteriyorsa kanıttır).

**2026-08-30 — SADAKATSİZ FIXTURE BİR KUSURU GİZLEMEDİ, *UYDURDU*.**
M-3 düzeltmesi `v3-tycoon`u ekonomi fasadına bağladı. Tam süit kırmızıya
döndü: `tests/tycoon/pasif-oran-sozlesmesi` → **`Pool balance not found: MAIN`**.

İlk refleks *"düzeltmem bir şeyi kırdı, geri alayım"*dı. **Yanlış olurdu.**
Ölçüm: fixture cüzdanı `prisma.memoryCore.upsert({ create: { userId } })` ile
yaratıyordu — yani **havuz satırı OLMAYAN** bir MemoryCore. Oysa kanonik
yaratıcı `createMemoryCore` dört havuzu da doğurur (`ALL_POOLS.map`), ve prod
ölçümü doğruluyor: **74 cüzdanın 74'ünde tam 4 havuz satırı var**.

⇒ Kırmızı, **üretimde imkânsız bir hâlden** geliyordu. Fixture gerçek doğum
yoluna bağlandı (`createMemoryCore(userId)`), nöbet **gevşetilmedi** — 3/3
yeşil ve artık gerçek şekli ölçüyor.

**İki taraflı ders:**
- Bir nöbet, üretimde doğamayan bir durumu kurarsa, **yeşilken körlük**
  (kusuru göremez) ya da **kırmızıyken yalancı** (olmayan kusuru bildirir)
  olur. İkisi de aynı sadakatsizliğin yüzleridir.
- Ve **fixture'ı kanonik yaratıcıya bağlamak** en ucuz çözümdür: nesneyi elle
  kurmak, o nesnenin gerçek doğum sözleşmesini sessizce çatallar.

⚠ Yan ders — **kapsam sınırını SÖYLE:** "regresyon riski yok" derken prod'da
*mevcut* 74 hesabı ölçmüştüm; o ölçüm **yeni doğan** hesapları kapsamıyordu ve
bunu yazmamıştım. Doğru cevap `createMemoryCore`u okuyunca geldi
([[feedback_yokluk_iddiasi]]: yokluk iddiası KAPSAM + YÖNTEM kanıtı ister).
