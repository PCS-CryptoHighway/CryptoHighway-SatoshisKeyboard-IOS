# CLAUDE.md — CryptoHighwayIOS-anatomi proje katmanı (STÜDYO · ANATOMİ hattı)

> ## 🔴 OTURUMA BAŞLARKEN — SIRAYLA, İŞE BAŞLAMADAN ÖNCE
> 1. **`DURUM.md`** — nerede kaldık, sıradaki adım ne (imleç `~/.claude/plans/PLAN.md`nin aynasıdır)
> 2. **`THE_NEW_READER.md`** — bu ustayla bu stüdyoda nasıl çalışılır, kararların içyüzü
> 3. **`HUKUM-DEFTERI.md`** — YASAKLAR ve DOKUNULMAZLAR; yeni tura girmeden okunur
>
> Üçü okunmadan iş başlamaz. Sohbet RAM'dir ve silinir; bu dosyalar diskte kalır.
> Motor 2026-09-04'te kuruldu (F0.8'in anatomi yarısı; Reader'ın sorusu *"motorlar aktif mi
> kaybolmamak için?"*). Kuran: `kusak-0` sunucu oturumu, Reader'ın *"ilerle"* kelimesiyle.

---

## Bu hat ne

**CH Anatomi** — canlı oyunun **tıpatıp kopyası**, tek farkı ANATOMİ: oyunun **omurgası**
sekme çubuğu değil **matruşka**dır. EV (kök) → ODA (LFA) → TERMINAL → MARKET (→ PRO derinlik),
ve her ekranda aynı yerde duran **TEK TUŞ** (ESC madalyonu). Bu, F7 · YENİ ANATOMİ'nin
(19+5 alt-faz; indeks 7.1-7.24) yaşadığı yerdir; canlıya iniş ayrı bir karardır (F7.18 / F24.11).

| Ne | Değer |
|---|---|
| Klasör / dal | `CryptoHighwayIOS-anatomi` · `feat/ev-ekrani` (worktree; ana depo `CryptoHighwayIOS`) |
| Kardeşler | `CryptoHighwayIOS` = canlı hat (`feat/simulated-framing-compliance`, kendi motoru var) · `CryptoHighwayIOS-gorsel` = görsel stüdyo (kendi motoru var) |
| Bundle / ad | `com.pcs.cryptohighway.anatomi` · ekranda **CH Anatomi** (canlı uygulamanın yanında kurulur) |
| Kaynak zinciri | **Tuval** `~/Documents/CryptoHighwayRaporlari/anatomi-tuvali/` → `SPEC.md` (davranış) + `YERLESIM-TABLOSU.md` (~120 yüzeyin yeri) + 17 artboard · kararların gerekçesi `~/Documents/CryptoHighwayRaporlari/HUKUM-DEFTERI.md` **T8-T12** — çelişkide **HUKUM-DEFTERI kazanır** |
| Plan | `~/.claude/plans/PLAN.md` (imleç) · `~/.claude/plans/fazlar/00-INDEKS.md` **F7** (7.1-7.24) |

Başka worktree'nin dosyasına **yazılmaz**. Canlı dala ve `main`e push **yok**; merge **yok**.

## Kuzey yıldızı — MONEY IN (sıralama ölçütü, hedef değil)

Bu hat bugün **harcamadır**: anatomi canlıya inmeden gelir üretmez. Planın ilk dalgasında
yer alması, Reader'ın külliyatının kapanmayan tek yapısal çelişkisini çözmesindendir (T8:
X modeli = `LFA(ItemTerminal(CryptoMarket))` tezinin ekrandaki karşılığı). Asıl amaç
**Gerçek Zihin Eğitimi**: odak/sabır önce, ticaret sonra; anatomi oyuncuyu mağazanın
ortasına değil **eşiğe** (EV) indirir. Ağırlık merdiveni sunucu CLAUDE.md'dekiyle aynı.

## Güvenlik çiti — bu stüdyoda dokunulmayanlar

- **Oda gövdeleri bit-for-bit:** `LFAPlayView` · `NewTerminalView` · `CryptoView` (ve içleri)
  canlı oyunun malıdır; matruşka onların ÜSTÜNE takılan ince şerittir (`HalkaBar`,
  `halkaBariyle`). Odayı değiştirmek anatomi işi değildir.
- **LFA mekaniği DONUK · tap-zone'a yeni gesture ASLA** (ODA'nın dokunuş yüzeyi
  `MultiTouchTapView`, tam ekran; TAP/ULTI/ONE SwiftUI `Button`). Kabuğun alt payı sayfaya
  ulaşmıyorsa tuş satırı madalyonun altına iner (7.20) — çözüm kabuk tarafında, odada değil.
- **Mühürlü kararlar:** SPEC §6 + `Doctrine/`; bir "kusur"u düzeltmeden önce okunur.
- **Kabuk şeridinin gövdesinde `normalize*` çağrısı YASAK** (ölçüldü 2026-09-04: gövde
  içinde UIKit `safeAreaInsets` okuması şeridi bir daha güncellemiyor — sabit padding).
- **Şerit `.id` ile yeniden kurulmaz** (madalyon bir kare yok olup dokunuşu altındakine
  kaçırıyor — ölçüldü). **Sekme çubuğu çizilmez** (`.toolbar(.hidden, for: .tabBar)` ×4).
- **Parmak testi harness'i:** `-uiProbe kabuk -seedProbeDefaults -noPushPrompt
  -noAutoDailyReturn` silinmez; tohum yeni bir perde görünce genişletilir
  (`ProbeDefaultsSeed`).
- **Secret değeri yazılmaz.** Prod'a dokunulmaz (bu hat sunucuya bağlanmaz).

## Bitiş tanımı (her kalem)

**Kod + GERÇEK PARMAK TESTİ yeşil + mutasyon (≥2, her biri kendi testini kırar) + kanıt
dosyası + ayrı commit.** Ekran karesi "çizildi"yi kanıtlar, "çalışıyor"u kanıtlamaz —
bu stüdyonun iki teslim hatası (08-29, 08-30) tam bundandı. Kalan kırmızı **adıyla** kalır
(`XCTExpectFailure` + indeks kalemi); "kök neden bulunamadı" kanıtsız yazılmaz.

## Alet kutusu (kopyala-çalıştır)

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
WT=~/Documents/CryptoHighwayIOS-anatomi; DD=~/Library/Developer/Xcode/DerivedData/chw-anatomi
SIM=76B6FCCD-38BC-422A-8EBC-C228F0AF0F93        # iPhone Air (Booted olmalı)
xcodebuild build-for-testing -project $WT/CryptoHighway.xcodeproj -scheme CryptoHighway \
  -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath $DD CODE_SIGNING_ALLOWED=NO
xcodebuild test-without-building -project $WT/CryptoHighway.xcodeproj -scheme CryptoHighway \
  -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath $DD \
  -only-testing:CryptoHighwayUITests -resultBundlePath /tmp/anatomi.xcresult
# okuma: grep -a "Test Case .*(passed|failed)" · xcresulttool export attachments (a11y ağaçları)
# iz:   NSLog("[iz] …") → xcrun simctl spawn $SIM log show --start "$T" --predicate 'process == "CryptoHighway"'
```
Testler: `CryptoHighwayUITests/AnatomiUITests.swift` (7 gerçek parmak, SPEC §1 + §2.1) ·
`PozitifKontrol.swift` (alet kör mü). Telefona kurulum: `TESTFLIGHT.md` / cihaz reçetesi.

## Roller

| Kim | Ne yapar |
|---|---|
| **The Reader** | Tuvalde karar verir (X modeli, tek tuş, forklar) · telefonda **hisseder** (T13: görev listesi değil) · veto. Kodcu değil; oyuncu diliyle. |
| **Claude (anatomi ajanı)** | Tuvali koda taşır · gerçek parmakla ölçer · tek değişkenli bisect · defter tutar. |

**Yetki testi (sunucu CLAUDE.md; üç soru, ilk EVET'te durur):** (1) Apple/Play/GitHub hesabında
el mi gerekiyor (TestFlight, cihaz profili)? → **READER-EL** · (2) ekonomi/ölçüm/prod mu? →
**ÖLÇÜM** karar verir · (3) yerleşim/copy/kadraj/adlandırma mı? → **SKILL** karar verir, Reader
**veto**. Üçüne de HAYIR ise kalem `BLOCKED`/`STALE`; Reader'a giden dördüncü yol yoktur.
SKILL bir DOKUNULMAZ'ı bozan seçeneği seçemez; iki dokunulmaz çatışırsa (7.20) ölçüm önce, tuval sonra.

## Çalışma kuralı — ÖNCE DEFTER, SONRA EKRAN

Her önemli anlayış/karar önce ilgili dosyaya tam yazılır, ekrana özet gider. Reader'ın
hükmü verildiği AN `HUKUM-DEFTERI.md`ye kendi cümlesiyle işlenir. Kullanıcı kimliği,
iletişim sözleşmesi ve MONEY-IN protokolü `~/.claude/CLAUDE.md`de (global) — oraya dokunulmaz.
