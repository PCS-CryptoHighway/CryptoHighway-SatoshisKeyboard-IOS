# M1-B1 · Ham renk süpürmesi — ölçüm ve sınıflama (süpürme YAPILMADI, sebebi ölçüldü)

**Tarih:** 2026-09-21 · **Dal:** `sk`

## 0 · Önce sayı: "149 ham nokta" bugünün tablosu değil

Plan §0.5 "149 ham hex temizlenir" diyor. Bu sayı `Color.swift`in kendi
yorumundan geliyor ve o yorum **2026-05-10'un donmuş fotoğrafıdır** —
dosyanın kendisi bunu yazıyor ("ölçülmeyen bir sözleşme tam olarak böyle
ölür"). Bugünün tablosu `rdl_token_guard`ın kendi çıktısıdır:

```
210 `Color(hex:` çağrısı / 733 dosya
   TOKEN_DOSYASI  46   (kanon — mandal dışı)
   LITERAL        98   (kanon dışı ham hex — MANDALLI)   ← süpürülecek olan
   KARMA           0
   DINAMIK        66   (veri güdümlü — serbest)
```

**98 literal · 36 dosya.** (Ayrıca nöbetin kendi notu: bunların 17'si
ikinci-derece token tablolarında, "gerçek ad-hoc" 81.)

## 1 · Asıl bulgu: bu süpürme MEKANİK DEĞİL

Süpürmenin mekanik olabilmesi için her ham hex'in **aynı değerde bir kanon
token'ı** olmalı — o zaman iş "hex'i adıyla değiştir"tir ve piksel oynamaz.
Ölçüldü:

> **98 literalin 97'sinin kanonda karşılığı YOK.** Tek isabet
> `LFAPlayView.swift:2214` `FFFFFF` — ve orada beyaz bir metin rolü değil,
> combo merdiveninin "absolute" basamağı (`// pure white (transcend)`).

Yani ortada kopya değil, **adı olmayan 97 renk** var. Onları token'a taşımak
bir arama-değiştirme değil, **isim koyma** işidir: her rengin hangi role ait
olduğuna karar vermek gerekir. Bu, kit sözlüğünü büyütmektir — M1-B2/B3'ün
işi ve Perşembe'nin konusu. Bu gece yapılsaydı:

- ya renkler mevcut rollere **yaklaştırılırdı** → Pro'da piksel oynardı ve
  bu turun kabul ölçütü ("Pro'da kare değişmez") çiğnenirdi;
- ya da 97 renk kanona **oldukları gibi** dökülürdü → kanon, oyunun tasarım
  dili olmaktan çıkıp bir hex çöplüğüne dönerdi. `Color.swift`in kendi
  kuralı bunu zaten reddediyor: "aynı rol = aynı görünüm".

⇒ Süpürme yapılmadı. Mandal **98 = taban 98** olarak duruyor (artmadı).

## 2 · Sınıflama — Perşembe'nin girdisi

| # | aile | dosyalar | ne yapılmalı (öneri, KARAR değil) |
|---|---|---|---|
| 28 | **A · kademe / combo merdiveni** | `LFAPlayView` `ItemTier` `StreakHubView` `TierFrameView` `LFAOmegatsuResultHost` | Bunlar bir **merdiven**: her basamağın rengi anlam taşıyor (Ancient · Primal · Transcendent · drop kademeleri). `Color.swift`in kendi notu eşya kademesini ayrı eksen ilan ediyor. Doğru ev: `KimlikRenkleri` emsalinde **kademe paleti** (saf veri), tema rolü değil. |
| 28 | **B · sahne atmosferi** | `FocusChamberEnvironment` `DoctrineAtmosphere` `StarfieldBackdrop` `DisclaimerModal` `ReaderLoadingView` | Üçlü gradyanlar (top/mid/bottom), doktrin başına. Bunlar rol değil **sahne**. Doğru ev: sahnenin yanında adlandırılmış palet; temaya bağlanacak olan, sahnenin kendisi değil **zemin rolüyle ilişkisi**. |
| 12 | **E · para ve piyasa yüzeyleri** | `PositionsCard` `TradesCard` `TerminalCashCard` `PriceSheet` `CryptoTickerRow` `Coins` `Wallet` `PurchaseScreen` `DailyReturnGoldBurst` | **En çok tema rolüne aday olan küme** — kazanç/zarar/amber/veri burada yaşıyor. M1-D (CryptoTerminal) bu yüzeyleri zaten yeniden yazacak; süpürme oraya bağlanmalı, iki kez yapılmasın. |
| 18 | **F · tek tük yüzey** | 13 dosya, dosya başına 1-3 | Tek tek bakılır; çoğu bir kez kullanılan aksan. |
| 6 | **D · dövüş / dōjō** | `FightBoutView` `DojoGateView` `FightStance` | Dōjō'nun kendi kimliği var (tema tablosunda Dōjō teması); buradaki renkler o kimliğe bağlanabilir. |
| 6 | **C · ÇEKMECE** | `SideMenuView` | ⛔ **Bu gece dokunulmadı** — çekmece Reader'ın "dokunma" listesinde (M1-B2). |

## 3 · Sonraki turun kabul ölçütü (değişmeden kalmalı)

Hangi isim verilirse verilsin, süpürmenin kapısı aynıdır:

1. **Değer korunur.** Bir hex token'a taşınırken değeri değişmez; değişecekse
   o ayrı bir karardır ve ayrı yazılır.
2. **Tek build + `rdl_token_guard`** — LITERAL yalnız AŞAĞI iner.
3. **Pro karelerinde fark yok** (`scripts/tema-kare.sh` + `piksel-diff.py`,
   Δ>2/255'te %0,0000; taban gürültü aynı koşuda ölçülür).
4. Dosya grupları ayrık; bir ajan yalnız kendi dosyalarına dokunur.

Bu tur için hazır olan araçlar: `tools/ortak/rdl_tokenlari.py` (token → Pro
hex), `scripts/tema-kare.sh` (oturumsuz kare), `scripts/piksel-diff.py`.
