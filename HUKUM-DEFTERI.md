# HUKUM-DEFTERI.md — The Reader'ın hükümleri (canlı iOS hattı)

> Her hüküm verildiği AN buraya, **Reader'ın kendi cümlesiyle** (parafraz yasak) yazılır:
> tarih · hüküm · teşhis · yapılan. Dipte iki kalıcı liste büyür: **YASAKLAR** ve
> **DOKUNULMAZLAR**. Yeni tura girmeden önce okunur. Sunucu hattının defteri
> `CryptoH1/CryptoHighwayServer/HUKUM-DEFTERI.md` (T1-T11) — oradaki hükümler burada da
> geçerlidir; kopyalanmaz, atıf yapılır (kopya bir gün ayrışır).

## Hükümler (yeni üstte)

### 2026-09-03 · motor sahipliği
> **Reader:** *"tabiki burasi (kim ki o oturum sohbetin adi ne?)"*
**Teşhis:** canlı iOS'ta iki oturum vardı — `kusak-0` (sunucu worktree, bu) ve `86a3c33f`
(ana klasör `CryptoH1/CryptoHighwayServer`, dal `main`; LFA outbox commit'leri onun).
**Yapılan:** motor **bu oturum** tarafından kuruldu (bu dosyalar); diğer oturuma yazılmaz.

### 2026-09-03 · plana güven
> **Reader:** *"I cant trust this plan, WHY?"*
**Teşhis:** 640 KB'lık plan bir günlüktü; güven koşulmuş kontrolden doğar.
**Yapılan:** `PLAN.md` (≤300 satır) + `00-INDEKS.md` + `indeks_kapisi.py`; damgayı script koyar
(`🟢 DENETLENEBİLİR` = "bitti" değil; ÖLÇÜLMEDİ sayısı damgada durur).

### 2026-08-31 · inceleme
> **Reader:** *"Tamam IN REVIEW da kalsin."*
**Yapılan:** build 272 incelemede KALIR; her fazın TestFlight'ı **düz build**; takas yapılmaz.

### 2026-08-31 · tıklama sayımı (LFA)
> **Reader:** *"4 defa tikladigim halde sadece 1 defa onegetsu atmisim gibi davraniyor"*
**Teşhis (diğer oturum, `0655dae6`):** WS kopukken tap sessizce düşüyordu; outbox kondu.
**Açık kalan:** WS'nin saniyede bir kopması — **kök neden ölçülmedi** (backlog).

### 2026-08-31 · sıralama
> **Reader:** *"leaderboards çalışmıyor, insanlar gerçek rekabet haline giremiyor, saliselik
> güncellenmesi ve gerçekten çalışması gerekiyor, üstelik ödülleri de gelmiyor, ne ödül
> alacaklarını bile bilmiyorlar, ödül geldi diye bildirim geliyor ne ödül geldiğini
> göstermiyor, görsel deneyim çok kusurlu"*
**Yapılan:** `eedee120` (anında canlı) · `541718aa` (ödül görünür) — **kare YOK**, F25 açık.

### 2026-08-31 · ritim
> **Reader:** *"her bir basamakta TestFlight'a build atacaksın — düz build, submission değil"*
> *"benim telefona atacaksın, ben ilerle diyeceğim"*
> *"önce telefona attım bak bakim diyeceksin, ben de baktım deyince test flight'a da atacaksın."*

### 2026-08-30 · öncelik (T9, sunucu defteri)
> **Reader:** *"once ios a odaklan IOS ve Back end tamamlandiktan sonra Andriodi gelistiricez"* ·
> *"sunucuyu backendi ve IOS u bozma"*

### 2026-08-14 · ara işler
> **Reader:** *"bunu yazmadan önceki hâlini aktifleştir."* → 5-buton navigatör + tembel kök +
> LFA testi **geri alındı** (`7d3d29b`). Yeniden açılırsa Reader açıkça söyler.

### 2026-07-24 · $+5 tek dil
> **Reader:** *"her şey, istisna yok"* (FAZ-3 LFA combo → tam $+5 dili, `155eb50`)
**Sonuç:** `ComboTier.fillGradient` bağlanmaz (mühürlü, çağrısız, silinmez).

### 2026-05 · LFA tap zone
İki revert: tap zone'a yeni gesture / tap-frekans animasyonu **ASLA**.

## YASAKLAR (reddedilenler — bir daha denenmez)

1. Tap zone'a yeni gesture / tap-frekans animasyonu (iki revert).
2. `ComboTier.fillGradient`i bağlamak (Reader iki kez reddetti).
3. Departure Card (hakem RET: *"balanced focus üretir — imza mekaniğin inkârı"*).
4. 5-buton navigatör / tembel kök **askıda** — Reader açmadan denenmez.
5. Submission / build takası — 272 incelemede kalır.
6. `main`e push, force-push.
7. Yeni ses varlığı satın alma (Ş-16; launch'a kadar sıfır harcama).
8. Sahte rakip / bot / uydurma sayı / sahte kıtlık / "geri al" satışı (T10: zorluk satılamaz).
9. Kod varlığını deneyim kanıtı saymak — `İNMİŞ` yalnız kanıt dosyasıyla.
10. Başka worktree'nin (`-gorsel`, `-anatomi`) dosyasına yazmak.

## DOKUNULMAZLAR (beğenilenler — sonraki hiçbir değişiklik bozamaz)

1. **LFA mekaniği** (combo/drop/tier/sıralama/quantum/pasif) — `scoreBN += 1n` çiğ sayım.
2. **`LFACard` toplam-pop** (Reader kararıyla kalıcı).
3. **`PnLCelebrationOverlay` DNA'sı** + `RealizePop` `$+5` grameri (efekt ayarlarından muaf).
4. **SIMULATED etiketi** ve çerçevesi.
5. **Tören üç yasası** (`omegatsuResult` gating · `onDisappear` · tek `.ceremony`).
6. **`MainTabView` kök disiplini** (reaktif kaynak yok; `overlayPreferenceValue`+`Anchor` yasak).
7. **Native `TabView`** (`CustomTabBar` mührü: 120Hz invaryantı bu yüzeye karşı ölçüldü).
8. Görsel stüdyonun **Terminal rakam çekirdeği** (`pulse_cekirdegi_guard`, kırmızı ASLA).
9. `RelicLore` 41 dize [K] — çevrilmez (F3.1 mührü).
