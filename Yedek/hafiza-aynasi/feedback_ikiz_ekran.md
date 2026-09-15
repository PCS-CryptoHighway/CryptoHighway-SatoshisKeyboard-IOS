---
name: feedback-ikiz-ekran
description: "Bir kusur tek yerde düzeltilirse İKİZİNDE yaşamaya devam eder — ikiz ekranlar (OTP/kurtarma, equip/unequip, worn/nötr) YAN YANA okunur, tek tek değil."
metadata:
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-17T11:26:46.337Z
---

**Bir yüzeyin İKİZİ varsa, o yüzeyde bulunan her kusur ikizinde de aranır —
ve düzeltme AYNI TURDA ikisine birden uygulanır.**

Bu depoda ikiz aileleri: `VerifyEmail` ↔ `ForgotPasswordVerify` (OTP bekleyişi)
· `CreatePassword` ↔ `ResetPassword` · `equipItem` ↔ `equipCryptoItem` ↔ badge
slotu · kuşanmış (B1) ↔ kuşanmamış (B0) hâl · `.storekit` ×2 dosya.

**Why (2026-08-17, ölçüldü — bir turda İKİ kez):**

1. **Doktrin satırı.** `VerifyEmail:176` onaylı cümleyi taşıyor
   (`referans/24` ADIM 3/E5 onu ÖZELLİKLE övüp "KALIR" demiş);
   `ForgotPasswordVerify`'da o satır **hiç yoktu** → kurtarma bekleyişi
   sessiz geçiyordu.
2. 🔴 **Ve daha ağırı, yalnız yan yana koyunca çıktı:** kurtarma sayacı
   `timeString(remainingSec)` kullanıyordu; ikizin **ZeroLaw koruması**
   `max(1, ...)` **yoktu**. Sebebi ikizin kendi yorumunda zaten yazılı:
   *"ticker `remainingSec = 0` ile `canResend = true`'yu AYNI tick'te
   yazıyor; crossfade sırasında ekranda **00:00 YANABİLİYORDU**."*
   Yani ZeroLaw turunda söktüğümüz sıfır glifi **ikizde yaşamaya devam
   ediyordu** ve hiçbir denetim onu görmemişti — çünkü her ekran **tek
   tek** okunmuştu.

3. **Kayıt ekranı kendi tavsiyesini ölçmüyordu.** `CreatePassword` *"sayılar,
   yazılar ve semboller karışık olsun"* **diyor** ama ölçmüyordu; ikiz tam
   bunu ölçüp yeşile döndürüyor. **Alet vardı, ekran görmüyordu.**
4. **T11(c) yarım inmiş.** Kayıt ikizi generik "Suggestions"ı RDL mono doktrin
   başlığıyla değiştirmiş; kurtarma ikizi düz gri "Öneriler" ile kalmıştı.
   *Bu yalnız KARELER yan yana konunca görüldü — kod diff'i göstermez.*
5. 🔴 **Giriş yolunda canlı kusur.** `SignIn` kanonik
   `AuthViewModel.normalizedEmail`i (trim+lowercase) **dört yerde** kullanıyor
   ama **doğrulama kararını verdiği yerde kullanmıyordu** (elle `lowercased()`,
   trim yok) — ve sınır (`AuthViewModel`) hiç normalize etmiyordu. Boşluklu
   e-posta `isFormValid`'i geçiyor, Firebase'e ham gidiyor, **doğrulanmış
   oyuncu VerifyEmail'e düşüyor.** Bu, memory'de **KAPALI** kayıtlı
   "büyük-harf e-posta katili" ile **aynı sınıf** — başka ikizde.
   *Kapalı bir kusur sınıfı, ikizde yaşıyordu.*

⚠ **VE ALET YOKLUK DA KANITLAR (aynı gün, 3. aile).** `equipItem` ↔
`equipCryptoItem` ↔ badge slotu üçlüsü **TEMİZ** çıktı: badge dalının
filtresizliği bilinçli ve sunucu doğruladı (`userItemEquipment` ekipman
tablosunun kendisi). Planın "tuzak" kaydı BAYATTI. **Yalnız kusur bulan alet
ölçmüyor demektir** — temiz sonuç da rapor edilir ve plana işlenir.

Aynı kök: [[feedback-ham-sayi-yaniltir]] (tekil bakış yanıltır) ve
[[feedback-push-dogrulama]] (iddiasını doğrulamayan kapı). Buradaki biçimi:
**tek yerde kapatılan kusur, kapatıldığı iddiasını ikizde doğrulamaz.**

**How to apply:**
- Bir ekrana dokunmadan önce sor: **bunun ikizi hangisi?** Cevabı varsa iki
  dosya YAN YANA açılır ve fark satır satır çıkarılır (`diff` yeter).
- İkizin **yorumları en değerli kaynaktır** — düzeltmenin *sebebini* orada
  bulursun. Kurtarma ikizindeki `max(1, ...)` gerekçesi zaten yazılıydı;
  aktarmak için yeniden keşfetmek gerekmedi.
- Düzeltme ikizine aktarılırken **yorum da aktarılır** (sebep taşınmazsa
  bir sonraki denetim onu "gereksiz" diye söker).
- Ama **KÖRÜ KÖRÜNE kopyalama değil**: aynı tez farklı AN'da farklı cümle
  ister. Kurtarma bekleyişinde oyuncu KİLİTLİ ve korkusu *"kazandıklarımı
  kaybettim mi?"* — cümle ikizin kopyası değil, **aynı gramerin o AN'daki
  doğru hâli** oldu.
- Anahtar ikizden kopyalanmaz: eski **cümle-anahtarları** legacy'dir, yeni
  kalem `nokta.anahtar` alır (F3.2).

İlgili: [[feedback-solve-dont-diagnose]] · [[feedback-done-list-reporting]]
