---
name: project-referans-analizi-43
description: "43 ekran görüntülük rakip/emsal analizi — arayüz anatomisi + 33 eksik feature; dönüşüm authenticity süzgecinden geçer"
metadata:
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-10T23:35:53.879Z
---

The Reader 2026-08-11'de **43 ekran görüntüsü** verdi (kaynak: "Self Improvement (HQ)" —
chess-rank + coin + power-up ekonomisi olan bir kampüs/topluluk uygulaması). Direktif:
*"hem hangi tuşun nerede olduğunu analiz edeceksin hem de bizde eksik olan features'ları
tespit edeceksin ki sonradan authenticity içerisinde bizim planlara bağlı kalarak bu eksik
features ve yanlış arayüz kullanıcı deneyimlerini, tuş yerlerini vs dönüştüreceksin."*

**Tam analiz:** `~/.claude/plans/referans-analizi-43.md` (43 ekran, iki katman: arayüz
anatomisi + eksik feature; her ekranda ayrıca "kopyalanmayacaklar").

**En kritik altı bulgu:**
1. **🔴 GÜN NE ZAMAN BİTİYOR?** Emsalde oyuncu **timezone + günlük sıfırlama saatini
   kendi seçiyor** ve "Next reset: <tarih saat>" yazılı; checklist ekranında **geri sayım**
   duruyor. Bizde `mission.progress.service.ts` `getToday()` → **`Date.UTC(...)`** sabit,
   ve gün sınırı **hiçbir ekranda yazmıyor**. Streak bizim en saf kazanılmış eksenimiz.
2. **ÜÇ SEKMELİ PROFİL** (Info / Journey / Stats) — kim olduğun · ne yaptın · ne kadar.
   **JOURNEY** = tarihli, ekli, başkasına görünür zafer günlüğü → bizim CHRONICLE'ımızın
   kodu (planda var, kod yok). **STATS** = çizgi/halka/nokta grafikleri (statik, 120Hz'e etkisiz).
3. **ÇİFT KAPI, ÇİFT ÇUBUK** — ürün hem rütbe koşulu hem bedel isteyebilir, **ikisi ayrı
   ilerleme çubuğuyla** gösterilir; "neden alamıyorum" tek bakışta cevaplanır.
   Bedel bir **ilerleme** olarak sunulur (`6.821 / 10.000`), çıplak fiyat değil.
4. **BAKİYE + KAZANMA YOLU YAN YANA** — "6821 coin'in var" ile "coin şöyle kazanılır"
   arasında sıfır mesafe. Bizim mağaza Gold'u yalnız SATIYOR.
5. **INBOX / bildirim merkezi** — kart yapılı, tek tek kapatılabilir, satır-içi medya.
   Planın "geri dönüş ekranı (3 gün sonra)" sorusunun en güçlü cevabı. Bizde YOK.
6. **ÜÇ AYRI "ALINAMAZ" HÂLİ görsel olarak ayrıştırılmış** (alınabilir / geçici kapalı /
   kilitli). Bizde dark-launch her şeyi tek biçimde gizliyor.

**KOPYALANMAYACAKLAR (hüküm ihlali, kayda geçti):** `COMING SOON` üç yerde → bizde
`Sealed.` · üstü çizili çapa fiyat + "Save $X vs monthly" → fiyat/çapa uydurma yasağı ·
`SOLD OUT` + `$500/mo` + uygulama-dışı satış → sahte kıtlık + Apple 3.1.1 ·
`Rate Locked While Subscribed` → kayıp korkusuyla tutma · `SPEED UP %25 daha hızlı` →
zahmetsizlik yasağı · kırpılan açıklamalar · `✕` kare/daire tutarsızlığı (RDL ihlali).

**How to apply:** kopyalama değil — motor kuralı (`strategic-marketing` §6): **taktiği
değil İLKEYİ** çıkar, sonra **çeviri testi** (bu ilke bizim talep/sofistikasyon/hacmimize
çevrilebiliyor mu). Her dönüşüm `continue-nifty-pnueli.md` (True Power Chain + 5 yasa),
satış kataloğu ve demir kurallarla sınanır. Öncelik **MONEY IN yakınlığı** ve
**ilk-saniye bağ** etkisidir.

İlişkili: [[project-doktrin-karakterleri]], [[project-lfacore-score-truth]],
[[project-bond-depth-waves]], [[glossary-rdl]], [[feedback-near-to-money]]
