# Ekran Görüntüsü Seti — DURUM (2026-08-12, ilk çekim turu)

Cihaz: **iPhone 17 Pro Max simülatör (6.9")** · Debug build · İngilizce UI ·
durum çubuğu 09:41 sabitli · hesap `decision` (TETSU kuşanılı) ·
onboarding/disclaimer/coachmark tohumlanmış.

Caption'lar ve zorunlu checklist: `../screenshot-captions.md`.

| # | Kare | Durum | Not |
|---|---|---|---|
| 1 | LFA | ✅ **HAZIR** | İ-01 kalıcı etiketleri kadrajda (`ULTI/BURN COMBO` · `TAP/ATTACK` · `ONE/1M P1X`). Gerçek-para iması yok. |
| 2 | Terminal | ⚠️ **YENİDEN ÇEKİLECEK** | SIMULATED çipi kadrajda ✅ ama fiyat satırı **"= 0 Gold"** — piyasa verisi henüz yüklenmemişti. 26 sn bekleme yetmedi; fiyat gelene kadar bekleyen bir çekim gerekiyor. |
| 3 | P1X anı (Omegatsu) | ❌ **ÇEKİLEMEDİ** | Aşağıya bak — engel gerçek ve tasarımsal. |
| 4 | Quantum Forge | ✅ **HAZIR** | "How it works" + "Full path cost" affordance'ları kadrajda; caption'ın "olasılık baştan açık" iddiasını taşıyor. |
| 5 | Lider tablosu | 🔴 **GİZLİLİK ENGELİ** | Aşağıya bak. |
| 6 | Kurucu töreni | ❌ **ÇEKİLEMEDİ** | Probe eklendi ama bu turda kurulu binary eskiydi; sonraki turda çekilir. |

---

## #3 — neden çekilemedi (tahmin değil, ölçüldü)

`-uiProbe omegatsu` rotası eklendi ve **çalışıyor**: sekme LFA'ya geçiyor,
`LFAOmegatsuResultHost.onAppear` sahneyi kuruyor. Ama sahne kurulduğu anda
`onChange(omegatsuResult)` zinciri de koşuyor ve **achievement recompute**
tetikleniyor. Sonuç: kadraja Omegatsu sonucu yerine achievement kutlaması
giriyor. İki farklı turda iki farklı kutlama yakalandı:
"Repetition Master" ve "14-DAY WATCH — NEW RECORD".

**Bu bir hata DEĞİL** — kutlama yönlendirme kuralının (`feedback-celebration-routing`)
doğru çalıştığının kanıtı. Ama çekim için engel.

**Çözüm yolu (sonraki tur):** achievement borcu OLMAYAN taze bir hesapla
çekmek. Kutlama sırası boşsa Omegatsu sonucu slotu alır.

**Alternatif yüzey (caption aynı kalır):** `CurrencyPrimerSheet` —
*"İki para. Tek kural."* cümlesi tam olarak "P1X asla satılmaz" mesajı için
tasarlanmış ve tören çekişmesi yok.

## #5 — GİZLİLİK ENGELİ (karar gerekiyor)

Kare **içerik olarak setin en güçlüsü.** Ekranda birebir şunlar yazıyor:

> 🏆 HALL OF FAME
> **This board cannot be bought.**
> Rank is raw taps inside the 3.7 s phase. Items, VIP and
> subscriptions move nothing here.

Bu, Aşama-5 karşı-konumlamasının (*"zahmetsizlik satmıyoruz"*) tek karede
kanıtı ve caption #5 ile birebir örtüşüyor.

**Ama kadrajda gerçek kullanıcıların adları var** — kullanıcı adları ve
en az bir gerçek ad-soyad. Herkese açık bir App Store sayfası, üçüncü
kişilerin gerçek adlarını onayları olmadan yayınlayamaz.

**Asistan bu kareyi bu hâliyle yayına hazırlamaz.** Üç çıkış yolu:
1. **Tohumlu tablo** — çekim için bot/test adları taşıyan bir board
   (`BOTS_ENABLED` zaten var, kapalı).
2. **Tek satır kadrajı** — yalnız 1. sıra (çeken hesabın kendisi) kadrajda;
   alt sıralar kadraj dışında kalacak şekilde kırpma.
3. **The Reader'ın kararı** — adlar kendi kullanıcıları; yayınlama izni
   onun verebileceği bir şey, benim varsayabileceğim bir şey değil.

Öneri: **(2)** — hem gizlilik sorununu bitirir hem "This board cannot be
bought" cümlesini kadrajın merkezine alır.
