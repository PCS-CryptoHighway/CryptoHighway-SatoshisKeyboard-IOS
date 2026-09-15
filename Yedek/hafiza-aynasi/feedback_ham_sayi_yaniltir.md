---
name: feedback-ham-sayi-yaniltir
description: "Bir kalemin büyüklüğü ham grep sayısıyla ölçülmez; sayıyı önce sınıflandır, yoksa olmayan borcu kovalarsın."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-17T08:13:58.876Z
---

**Bir plan kalemi "N tane şu var" diyorsa, N'i ÖNCE sınıflandır. Bu depoda
ham sayı 2026-08-17 oturumunda BEŞ KEZ ÜST ÜSTE yanılttı:**

| Kalemin dediği | Ham sayı | Gerçek iş | Aradaki fark neden |
|---|---|---|---|
| kararsız test | "flaky" | **kod ırksaldı** | test aralıklı DOĞRU'ydu |
| sessiz hata alanı | 107 | **5 gerçek defekt** | alan okunmuyor ≠ oyuncuya ulaşmıyor |
| hardcoded hex | 264 | **8 site** | 35'i token TANIMI · 154'ü token'sız = tasarım kararı |
| üç-duyu boşluğu | 107 | **0** | haptik ALTI ayrı yoldan gelebiliyor |
| ölü piksel butonu | 149 | **1 site** | varsayılan stil metin butonuna zaten basılı-hâl verir |

**Why:** Yanlış sayı iki ayrı zarar üretir. (1) **Olmayan borcu kovalarsın** —
264 hex'in 154'ü tasarım kararıydı; körlemesine token'a çevirmek ya pikseli
değiştirirdi ya numunesiz kütüphane doğururdu. (2) **Daha kötüsü: kalemin
cümlesini harfiyen uygularsan ZARAR verirsin** — §3C *"her tıklanabilir"*
diyordu; uygulansaydı 10pt'lik bir Terms linkine ölçek animasyonu eklenirdi.

**How to apply:**
- Doğru soru **"kaç tane"** değil **"hangisi oyuncuya değiyor"**.
- Naif grep bu depoda sistematik olarak yanılır çünkü sinyal **çok yoldan**
  gelir: adlandırılmış yardımcı (`signatureHaptic`) · sarmalayıcı
  (`emitDefaultHaptic`) · ternary (`haptic: k ? a : b`) · **ayrı bir döngüde
  saniyeler sonra** (Primal kaskadı) · SwiftUI ortam mirası (`.buttonStyle`
  ataya uygulanır) · ve **yorumlar kodu alıntılar** (bu depo kararlarını uzun
  uzun yazar → yorumu kanıt saymak sayıyı şişirir).
- Pencere genişliği bile yanıltır: bir yanlış pozitif penceremin **BİR satır**
  dışındaydı. Şüphedeysen **dosya bağlamına** bak, satıra değil.
- Sayı sınıflandırılınca **sınıflandırmayı yaz** (kalemin `remainingWork`üne
  ya da kapanış kanıtına). Kalemin değeri çoğu zaman düzeltmede değil,
  **bir sonraki turun hayalet kovalamasını engellemekte**.
- Ölçüm "iş yok" derse bu bir kayıp DEĞİL kazançtır — şüphe ölçülmüş gerçeğe
  döner. Ama **"iş yok" da yazılır**, sessizce geçilmez.
- Tekrarlanabilir olması gereken ölçüm **alete** dönüşür (`strings_doctor` ·
  `three_senses`) — bir kezlik tablo ilk commit'te bayatlar, cırcır bayatlamaz.

İlgili: [[feedback-solve-dont-diagnose]] · [[feedback-flaky-test-is-signal]] ·
[[feedback-acilis-karnesi]] · [[feedback-no-defer]]

**2026-08-30 — EN PAHALI ŞEKLİ: BİR ORANIN HEM PAYI HEM PAYDASI YANLIŞTI.**
Bütün gün *"cüzdan sapması ekonominin **%58,9'u**"* diye raporladım. İkisi de
yanlıştı ve ikisi de aynı kusurun yüzüydü:

| | Kullandığım | Gerçek |
|---|---|---|
| **Pay** | 8,2 katrilyon "sapma" | **251.948.023** — gerisi PARA DEĞİL, **ETİKET**: `p1xBalance` sapması `+8.210.212.515.581.149`, `p1xReserved` sapması `−8.210.212.263.633.126`, yani **birbirinin aynası**. Para rezervdeydi; aggregate onu "harcanabilir" sanıyordu |
| **Payda** | 13,95 katrilyon "ekonomi" | **5,68 katrilyon** — o sayı `SUM(p1xBalance)`dı, yani **balance-only**, ve negatif rezervle (aggregate `p1xReserved` −4,5 katrilyona kadar iniyordu) **şişmişti** |

**Doğru oran: %0,0000044.** Yani gerçek defter deliği, iddia ettiğimin
**13 milyonda biri** kadardı.

**Kök hata tek cümle:** bir "toplam" sütunu okurken **o sütunun NEYİ
topladığını** sormadım. `p1xBalance` bir cüzdan değil, cüzdanın BİR
BİLEŞENİDİR; cüzdan `balance + reserved`tır. İki bileşenli bir şeyin tek
bileşenini "toplam" diye okumak, farkı da oranı da bozar.

⇒ **Kural:** bir oran kurmadan önce **payı ve paydayı AYRI AYRI** sınıflandır.
"Sapma" bir para farkı mı yoksa bir ETİKET farkı mı? "Ekonomi" bütün mü yoksa
bir sütun mu? İkisinden biri yanlışsa oran, doğru görünen bir yalandır —
ve bu kez ben onu üst üste beş mesajda tekrarladım.

*(Emsal ölçüm: `(hbal+hres) − (bal+res)` ile sorulunca gerçek fark tek hamlede
göründü. Bileşenleri TOPLAYIP karşılaştırmak, bileşenleri tek tek
karşılaştırmaktan farklı bir soru sorar.)*

- **2026-09-05 (HAT ⑮):** "81 dış kurulum, 78'i tek açılış" manşeti → 77'si Apple'ın beta inceleme otomasyonuydu (her TestFlight build'inde 2–8 dk sonra otomatik oturum; sunucu istek logu 139.178.128.0/17). Payda üç kez ayıklandı (K1 sim · K1' dev telefon · K1'' Apple) — **"gerçek kullanıcı" varsayılan değil, elemeden geriye kalandır**; huni/karne manşeti okunmadan önce paydayı KİMİN doldurduğu sorulur. Kaynak sınıfı `src=apple` ingest'te damgalanır (`src/features/ui-log/kaynak-etiketi.ts`), IP saklanmaz.

- **2026-09-06 (HAT ㉒, 20.27) — AYNI DERS ÜÇÜNCÜ KEZ:** "gerçek oyuncuda 21 ilk-oturum donması" → uygulamayı İKİNCİ kez açan kohortta 129 açılış / **0 donma**; 21'in 21'i bir daha dönmeyen (Apple beta-inceleme imzalı) kurulumlarda. ⑭'te "%84 temiz kapanış" iki geliştirme telefonuydu, ⑮'te "81 yeni oyuncu" Apple'dı, bugün "21 oyuncu donması" inceleme cihazıydı. Ortak kusur ALETTEYDİ: karne "gerçek" kovasını bir kez tanımlayıp bıraktı. Kural: **kohort tanımı koda girer ve damga geçmişe uygulanamıyorsa DAVRANIŞ ayırır** (dönmek insanın işaretidir → K1‴ `donen` / `tekAcilis`, manşet dönenden). Ve manşetin devrilmesi kalemi küçültmez, YERİNİ değiştirir: donmalar oyuncunun değil App Store inceleyicisinin ekranındaydı — gelir kapısı orası.
