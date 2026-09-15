---
name: Erteleme Yok — Production-Line Disiplini
description: Sorun bulunursa üretim durur, önce çözülür. "Sonra yaparız / FAZ X'e bırakalım" erteleme dili yasak.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (The Reader) 2026-04-23'te net söyledi: "sakin bir daha bir şey erteleme. üretim hattında bir sorun çıkarsa üretimi durdur önce sorunu bir şey üretip çözelim."

**Temel prensip:** Sorun → üretim dur → sorunu çöz → üretime dön.

**Yasak davranışlar:**
- "Bu iş FAZ X'e kaldı" diye pas geçmek (ertelenmesi için bir karar gerek, keyfi erteleme yok)
- "Şimdilik TODO" comment bırakmak
- Compile hatası çıktığında "şimdi atla sonra bakarız" yapmak
- Bir fonksiyonu refactor ederken yarım bırakmak, başka bir fonksiyona geçmek
- "Bu kenar durumu sonra hallederiz" reflex'i

**Doğru pratikler:**
- Implementasyon sırasında bir bozukluk/çelişki ortaya çıkarsa **anında** o sorunu ele al, mevcut iş beklesin.
- Compile / tip hatası gördüğünde hemen çöz, continue.
- Test / doğrulama başarısız olursa üretim dur, root cause'u bul, çöz.
- Iş paketi tamamlanmadan başka paket açma.
- "Ertelendi" memory yazılırsa: açık gerekçe + kime bağlı olduğu + ne zaman dönüleceği net olmalı, yoksa yazma.

**Why:** Kullanıcı "parayı hareket ettirecek" bir üretim hattı işletiyor. Üretim hattında yarım iş = zayıf nokta = para kaçar. Birikim etkisiyle "sonra yaparız" yığılması ürünü yavaşlatır, hataları birleştirir. Her sorun ortaya çıktığında çözülürse hat temiz kalır.

**How to apply:**
- Kod yazarken yarıda bırakma reflexi görünce dur ve tamamla.
- Compile check her refactor sonunda yap — hata varsa çöz ondan sonra raporla.
- "Bunu sonra yaparız" demeden önce gerçek gerekçe var mı kontrol et. Yoksa şimdi yap.
- İşin tamamı görünmüyorsa daha küçük ama tam iş seç.
