---
name: feedback-siklik-olcumdur
description: "Bir kusurun mekanizması koddan okunur ama SIKLIĞI ölçümdür; \"her karede\" gibi büyüklük iddiaları senaryo yazılmadan tahmindir."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-06T09:18:05.850Z
---

Kod okuması bir MEKANİZMA verir, bir BÜYÜKLÜK vermez. `20.43`te indeks satırı bir yorumdan
doğmuştu: *"tur aktifken her karede `objectWillChange.send()`"*. Kod doğruydu; sıklık ölçüldüğünde
ikiye ayrıldı — **kaydırırken** 321 yayın / 5 sn (≈64/sn, iddia DOĞRU), **durağan turda** 14 yayın /
30 sn (iddia YANLIŞ). Aynı cümle, aynı kod, iki farklı gerçek.

Üç türev kural:
1. **Fanout ≠ abone sayısı.** "14 abone" doğruydu ama ölçümde `CryptoView` gövdesi 0 kez koştu:
   SwiftUI TabView sayfaları tembel kurulur, ziyaret edilmemiş sayfanın bedeli yoktur. N×M çarpımı,
   N'in kaçının AYAKTA olduğu ölçülmeden yazılamaz ([[feedback-ham-sayi-yaniltir]] sınıfı).
2. **A/B'de tek değişken düzeltmenin KENDİSİ olsun.** Eski hâli git'ten geri almak yerine yeni koda
   kaldırılan tek satırı geri koy; izler/harness/rota/süre aynı kalır. O satır aynı zamanda nöbetin
   birinci mutasyonudur — ölçüm ile kapı birbirini doğrular.
3. **Kapının koruduğu şeyi de ölç.** Sadeleştirme (alanı `@Published` yapmak) tur KAPALIYKEN de her
   kaydırma karesinde overlay'i uyandırırdı; tur-kapalı koşusu (322 güncelleme, 0 yayın) bunu gösterdi.

**Why:** Ölçülmemiş büyüklük, doğru bir mekanizmayı yanlış bir öncelikle sıralatır (bu kalem
"1–3 sn donma" sanılıyordu; kanıt yine çıkmadı, hitch olarak kapandı).

**How to apply:** Bir kalem "her X'te / sürekli / N kat" diyorsa, düzeltmeden ÖNCE o iddiayı
üreten senaryoyu yaz ve say. Senaryo yazılamıyorsa iddia "ÖLÇÜLMEDİ" diye kalır, manşet olmaz.
