---
name: feedback-dolu-alan-dogru-deger-degil
description: Dolu alan ≠ doğru değer — aynı anahtarı iki kaynak yazıyorsa hangisinin kazandığını ölç; ham sayı önce ORTAMI sorar (F20.4, 2026-09-04)
metadata:
  type: feedback
---

MetricKit çöküş satırında `build` doluydu ("1.2") — prop, zarfın gerçek build'ini ("281") eziyordu; 13 çöküşün 13'ünde "hangi build
çöktü" cevapsızdı ve alan dolu olduğu için kimse bakmamıştı. Aynı turda `unclean_shutdown` 910/1237 "%74 ölüm" okunuyordu; ortam
süzgeciyle (sim/dbg) gerçek cihaz %16 çıktı.

**Why:** Bir alanın dolu olması sorunun cevaplandığı anlamına gelmez; iki yazıcı (zarf + props) aynı anahtara yazıyorsa sonuncusu
kazanır ve bilgi sessizce kaybolur. Ham sayaçlar ise kaynağın ortamını taşımıyorsa test/geliştirme gürültüsünü gerçek sanar.
Akraba: [[feedback-var-olmak-anlamli-degil]] · [[feedback-ham-sayi-yaniltir]] · [[feedback-vakum-basari]].

**How to apply:** (1) Bir telemetri alanını okumadan önce KİM yazıyor ve son yazan kim — birleştirme sırasını koddan oku; kardeş
olaylarda (hang vs crash) aynı alan farklı görünüyorsa ezme var. (2) Her sayaç önce ortam bayrağıyla (sim · dbg · yok) sınıflanır,
manşet yalnız gerçek ortamdan; kural yorumda değil KODDA (karne servisi + test + mutasyon) yaşar. (3) Bir iddiayı kapatan commit,
iddianın yazıldığı doktrin/plan dosyasına da damga vurur — aksi hâlde mühür 29 gün bayat kalır.

- **2026-09-05 (HAT ⑱, 20.30):** `lfa_session_end.peak` 2669 satırın 2388'inde 99999999 — alan OTURUM zirvesi değil cihazın TÜM-ZAMAN rekoruydu (sayaç Sensei hafızası için rekorla tohumlanıyordu; 77/77 install'da hiç düşmüyordu) ve `min(·, 99_999_999)` kırpması (= GODLIKE basamağının son değeri) ≥1e8 rekorlu cihazları tek sayıya dondurdu. Kaynak: dev/test hesaplarının Redis combo'su (51B–644B); o hesaba giren telefon rekoru kalıcı olarak taşır. Gerçek oyuncuda 0 vaka. Kural: bir alanın adı onu DOLDURAN satırdan okunur (tohum rekorsa alan rekordur); tavan gerekiyorsa sayı kırpılmaz, SINIF gönderilir (tier); aynı değişken iki efendiye (UI hafızası + telemetri) hizmet edemez.
