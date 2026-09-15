---
name: feedback-ios-once-gelir
description: iOS/SwiftUI ÖNCE üretildi ve gerçeğin kaynağıdır; sunucu ona göre şekillenir. Ayrışmada iOS yüzeyi EKSİLTİLMEZ — backend geliştirilir.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-25T06:30:17.382Z
---

**The Reader (2026-08-25):** *"Swift UI ve iOS'ta olan şeyler olacak, ona göre
sunucu ve server'ı işleyip geliştireceksin. Ben bu içeriği GÖRSEL OLARAK
ÜRETTİM, sonra server, sunucu ve backend üretildi. Sen UI/UX Swift'i
EKSİLTME, GELİŞTİR."*

**Yön:** iOS/SwiftUI **önce** doğdu ve gerçeğin kaynağıdır. Backend onun
hizmetkârıdır — tersi değil.

**Why:** Görsel içerik ve etkileşim Reader tarafından üretildi; sunucu o
içeriği beslemek için sonradan yazıldı. Dolayısıyla bir iOS↔backend
ayrışmasında **varsayılan suçlu backend'dir**. iOS yüzeyini kısmak, üretilmiş
bir içeriği geri almaktır — ve o içerik bu ürünün kendisidir.

**How to apply:**
- Sözleşme ayrışmasında (alan adı, tip, eksik alan, decode kırığı) **sunucu
  iOS'a uydurulur**. iOS modelini sunucuya uydurmak son çaredir ve gerekçesi
  yazılır.
- iOS bir alanı bekliyor ama sunucu göndermiyorsa → **alan sunucuya eklenir**
  (ör. `identitySetComplete`: `RankUserScore` 5/5 altınını çizemiyor çünkü
  sunucu bayrağı göndermiyor).
- Bir iOS yüzeyi "ölü" görünüyorsa önce sor: **sunucu onu besleyemediği için mi
  ölü?** Öyleyse mühürlemek değil, besleyen ucu yazmak doğrudur.
- `feedback_transform_dont_delete` ile aynı yöne bakar ama daha keskindir:
  orada "silme, dönüştür"; burada **"eksiltme, geliştir"**.
- ⚠ İstisna yalnız üç yerde: (a) Apple compliance bir yüzeyi zorunlu kılıyorsa,
  (b) `feedback_lfa_locked` gibi DONUK mekanik, (c) ölçülmüş performans bütçesi.
  Üçünde de gerekçe yazılır; "sunucu böyle" bir gerekçe DEĞİLDİR.

İlgili: [[feedback-transform-dont-delete]] · [[feedback-var-olmak-anlamli-degil]] ·
[[feedback-decode-sozlesme]] · [[user-vision-tme]]
