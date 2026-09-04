# CEVAPLAR.md — The Reader'ın sorularının cevabı (STÜDYO · anatomi · EN YENİ ÜSTTE)

> Ekran yedek kanal, defter asıl kanal. **Asıl kanal sunucu deposundaki `CEVAPLAR.md`**
> (`CryptoH1/CryptoHighwayServer`); bu dosya anatomi hattına ait cevapların aynasıdır.

## 2026-09-04 · "ilerle" (② anatomi) — şeritlerin tuşları neden ölüydü: ÜÇ sebep, ikisi kapandı, biri bende (yerleşim kararı, ölçümle)

**Ne görüyordun:** prototipte (CH Anatomi) üst/alt şeritlerdeki tuşlara basınca hiçbir şey
olmuyordu; 7 parmak testinden 1'i geçiyordu; defterde "kök neden bulunamadı" yazıyordu.

**Ne buldum (29 kez derleyip gerçek parmakla bastım, her seferinde tek şeyi değiştirerek):**
1. Kabuk yönü iki yerde tutuyordu, biri yaşamıyordu — tuş basılıyor, ekran ölü kopyaya bakıyordu.
2. Odalar arası geçiş kablosu gevşekti — komut bazen sayfaya ulaşmıyordu. Sağlam kabloya bağladım.
3. Alt şerit bir kez çizilip yenilenmiyordu — ekran ölçüsü yardımcısı çizim sırasında
   sistemden pencere ölçüsü okuyordu. Sabit sayı yazınca şerit uyandı.
Ayrıca sekme çubuğu "çizilmez" deniyordu ama çiziliyordu → gizledim; testleri kör düşüren
perdeleri test başında kapattım.

**Sonuç:** 7 testten 6'sı + alet kontrolü yeşil. İki bağlantıyı (ODA'nın ileri kapısı · madalyon)
bilerek kopardım, ilgili iki test kırmızı verdi; üç kök düzeltmenin her biri kendi turunda tek
değişkenle ileri yönde ölçüldü (gölge kopya önceki turdan devralındı — ayrıca bozulmadı).

**Bende kalan (yerleşim kararı — SKILL ölçüp karara bağlar, sana yalnız karar + veto hakkı gelir):**
ODA'da tek tuş, oyunun TAP/SALDIR tuşunun tam üstünde; oyunun tuşu dokunuşu alıyor (mekaniğe
dokunmadım). Tuvalin kuralı "tek tuş her ekranda aynı yerde" dokunulmaz; oyunun tap alanı da
dokunulmaz — ikisini birden koruyan çözüm var mı, ölçeceğim. Test bu satırı "beklenen kırmızı"
olarak tutuyor; karar gelince kendi bağırır.

**Ölçtüm, çözmedim:** odaya girdikten sonraki ilk 1-2 saniyede dokunuş kaybolabiliyor
(0.3 sn kayıp · 1 sn sınırda · 2 sn tamam). Oda gövdesi dokunulmaz; ayrı kalem.

**Neye dokunmadım:** LFA mekaniği/tap alanı · canlı uygulama · `main` · sunucu.
**Para bağı:** harcama — prototip canlıya inmeden gelir üretmez; planın ②'siydi.
