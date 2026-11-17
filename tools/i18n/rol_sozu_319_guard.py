#!/usr/bin/env python3
"""ROL SÖZÜ NÖBETİ 2 — iOS Blok 319 (KARAR 110 L1; Denetim 316 §A–§F)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Denetim 316 aynı rolün iOS'ta iki-üç sözle yazıldığını ölçtü (KARAR 57: bir
 EN rol her TR yüzeyde tek söz):
   gate      «kapı» 15 satır ↔ «kontrol» 2 + «geçit» 1
   drop      «düşüş/düşer» 43 satır ↔ «drop» + TR ek 55 satır (aynı ekranda iki söz)
   PnL       «Gerçekleşmemiş/Gerçekleşmiş PnL» ↔ KARAR 101 «Sonuçlanmış»
   son değer «son bilinen fiyat» ↔ KARAR 97 «son görülen»
   dōjō      EN'de makronsuz «dojo/DOJO» 5 · TR'de kesmesiz «Dōjōda» 1
 KARAR 110 (a)(b)(c)(d)(f) tek sözü seçti; bu nöbet her rolü ölçer.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  A1 KAPI ÇAPASI — gate rolündeki çapa satırları TR'de bayt bayt BEKLENEN.
  A2 KAPI ROLÜ — EN değeri «gate» ADI taşıyan her anahtarın (fiil «gates»
     hariç) TR'si «kapı/KAPI» taşır; «kilit», «geçit/geçid», «kontrol» (fiil
     «kontrol et» = EN "Check" ayrı rol) 0. Unvan EN = TR adıyla istisna.
  B1 DÜŞÜŞ — TR değerlerinde (tr.lproj tablo + stringsdict · ContentPacks TR
     tablo · ContentPacks JSON TR alanı) «drop» (her biçim, ekli/eksiz,
     büyük/küçük) 0. Server aynası satırlar ADIYLA geçici istisna (İ2).
  C1 PnL — TR'de «Gerçekleşm… PnL/PNL», «Unrealized/Realized», «realize ed» 0;
     çapa satırları BEKLENEN (Açık PnL · Sonuçlanmış PnL).
  D1 SON GÖRÜLEN — TR'de «son bilinen» 0; `terminal.err.stalled.body` BEKLENEN.
  F1 DŌJŌ — EN ve TR değerlerinde makronsuz «dojo/DOJO» 0 (anahtar metni
     sayılmaz); TR'de kesmesiz ek («Dōjōda», «DŌJŌDA») 0; EN çapaları BEKLENEN.
  E1 EŞYA (iOS Blok 333 · KARAR 94) — TR değerlerinde (tablo · stringsdict ·
     ContentPacks TR · JSON TR alanı) «item» her biçim (Item · ITEM · item'lar ·
     item'ı · Blok 344 eki: kesmesiz «itemlar/Itemları/itemın» …) 0. Tek istisna dünya adı «Item Terminal / ITEM TERMINAL» (KARAR
     94 metni: Keyboard istisnası gibi) — ad metinden düşülerek ölçülür.
  G1 TP/SL (iOS Blok 333 · KARAR 58 c) — TR değerlerinde «Take Profit» /
     «Stop Loss» (her harf büyüklüğü) 0; çapa `Take Profit` «Kâr Al» ·
     `Stop Loss` «Zarar Durdur» (EN etiket harf düzeni).
  H1 GERÇEKLEŞ (iOS Blok 336 · KARAR 104 / 110 c) — realize/PnL rolünde TR
     «gerçekleş…» 0. TR değerinde «gerçekleş» yalnız ADIYLA: başka rol
     (`H1_ROL`: emir dolumu fill · perform · olmak). Realize/PnL rolündeki iki
     `sk.*` satırı Server 241 baytına indi (`ayna.py` SERVER_ONCE). Yeni satır
     ya da bayat istisna 🔴.
  E2 · T2 (onay 44 §L) — TR değerde «Equipment» 0 · «ticaret/Trading» 0. Blok
     342 (KARAR 113 a): `silkroad.merchant.open` istisnası KALKTI — ilan rolünde de
     «ticaret» 0 (sheet başlığı «İlan Aç»).
  M1 İLAN (iOS Blok 342 · KARAR 113 a) — TR değerde «ilan ver» · «satışa çıkar» ·
     «Merchant» + TR ek 0; çapalar `BEKLENEN_113` (İlan Aç · Listele · ENVANTERİNDEN
     LİSTELE); `OpenMerchant.swift` sol düğmesi EN literal `Text("Cancel")` 0,
     `AppLocale.t("common.cancel")` var.
  HV HASAT (iOS Blok 342 · KARAR 113 b) — harvest rolü anahtarlarında
     (`market.harvest.*` · `harvest.title` · `harvest.empty` · stringsdict
     `market.harvest.confirm`) TR «topla» · «kazanç» · şapkasız «kar» · «realiz» ·
     «kapat» · «gerçekleş» 0; çapalar `BEKLENEN_113` (Kâr Hasadı ×2 · «Hasat
     ediliyor…» · boş hâl · onay gövdesi) + EN `market.harvest.cta.busy`
     "Harvesting…". `harvest.passive.*` (lazer/pasif) ayrı yüzey, bu kurala girmez.
  R1 REALİZ (iOS Blok 339 · onay 46 §B b · KARAR 104 c) — TR değerde «realiz»
     (büyük/küçük harf duyarsız, «REALİZ»/«Realize Et»/«realize ed…» dahil) 0;
     `PNL_YASAK` «realize ed» yalnız küçük harfti, «Realize Et» kör noktaydı.
     Adlı geçici istisna `R1_ISTISNA` (harvest rolü, karar bekliyor); satır
     artık «realiz» taşımıyorsa bayat 🔴. `DUZELT46` çapası: `terminal.realizeAll`
     = `wallet.realizeAll` TR baytı (KARAR 57 aynı EN aynı TR) + defterde kalır.
  S1 SWIFT LİTERAL TR (iOS Blok 339 · onay 46 D-3) — `.strings` dışında oyuncuya
     görünen TR Swift dizeleri de aynı yasalarla ölçülür: E1 item · E2 Equipment ·
     T2 ticaret/trading · H1 gerçekleş · B1 drop · R1 realiz · TK takas (KARAR
     103 e; barter dışı 0). Kapsam (yalnız `CryptoHighway/**/*.swift`, yorumlar
     atlanır, `\(…)` interpolasyonu yer tutucu olur):
       (a) `CoachmarkText.tr` sözlüğü — her girişin title/body literali,
           ASCII-only olsa da («Drop Bonusu»); anahtar
           `CoachmarkText.tr[<anchorID>].title|body` (defter bu anahtarla yazar);
       (b) `isTR ? "…"` / `== .tr ? "…"` üçlüsünün TR kolu;
       (c) Türkçe harf (ç ğ ı İ ö ş ü) taşıyan her literal.
     Kör nokta (yazılı): (a)/(b) dışındaki ASCII-only TR literal (c)'ye girmez.
     İstisna yalnız `SWIFT_ISTISNA`da (dosya, kural, alıntı) adıyla: hukuki metin
     (Kullanım Şartları · Disclaimer, Server aynası) Reader'da. Alıntı artık
     hiçbir isabette yoksa bayat 🔴. `SWIFT_339` çapası: değişen 10 coachmark
     alanı bayt bayt (onay 47: 9'u ONAY → ters kural; `wallet.barbell` DUZELT47,
     koçmarkta «Varsayılan kapalı» / "Off by default" 0 — Barbell yeni oyuncuda
     AÇIK, Server `schema.prisma` @default(BARBELL)).
  TK TAKAS (iOS Blok 344 · KARAR 103 e) — TR değerde (tablo · stringsdict ·
     ContentPacks · JSON TR alanı) «takas» yalnız gerçek BARTER rolünde: anahtar
     öneki `TK_BARTER_ONEK` (BarterSheet · arkadaş TAKAS düğmesi · sosyal barter
     hataları; eşya ↔ eşya, para yok) ya da adıyla `TK_DEVIR` ("traded" = barter'a
     konamaz: P1X · klavye/Master · yaldız; RN aynı bayt). Uyum cümlesi
     `TK_KARAR_BEKLER` adıyla (karar bekliyor, öneri yazılı). Başka her yer 0
     (yuva değişimi «değiştir» · mecaz «ödün verilmez» · alım-satım «işlem» /
     «al ve sat» · kripto swap Server 241 baytı). Adlı satır artık «takas»
     taşımıyorsa bayat 🔴. Çapalar `BEKLENEN_344`.
  CT1 AD ≠ EYLEM (iOS Blok 347 · KARAR 103 d) — `CoinDetailView` alt CTA
     `page.trade.cta` (TR «İşlem Yap», EN "Trade") okur, başlık anahtarı
     `page.trade`i paylaşmaz; `Trade.swift` başlığı `page.trade` «İşlem» kalır.
  TD TRADE (iOS Blok 347 · KARAR 103 a) — TR değerde (tablo · stringsdict ·
     ContentPacks · JSON TR alanı · S1 Swift TR literal) İngilizce «trade /
     trader / trading» her biçim 0; stringsdict biçim değişkeni `%#@…@` düşülür.
     Adlı geçici istisna yalnız `TD_SERVER` (Server aynası `sk.cekmece.trade` ·
     `sk.bolum.market.trade`; Server kökü okunur: «trade»siz yazınca 🔴 İNDİ,
     ayrışırsa 🔴) + Swift hukuki alıntı (`SWIFT_ISTISNA`, Reader). Çapalar
     `BEKLENEN_347`.
  K1 DEFTER — `karar110_onaysiz_tr.txt` her satırı (tablo · anahtar · değer)
     bugünkü TR değeriyle bayt bayt aynı (bayat defter 🔴; KARAR 81 · 23:
     yazan oturum satırı çıkarmaz, onay = ayrı okuma). Onay 39 (DENETIM-TR-
     ONAY-39-IOS-2026-10-15): 62 satır ONAY → `ONAY39` (ters kural: deftere
     dönerse 🔴; 9 TR çapa ayrıca BEKLENEN_TR ile bayt bayt), 3 DÜZELT
     onay 43'te (DENETIM-TR-ONAY-43-IOS-RN-2026-10-15) ONAY → `ONAY43` ters
     kural: deftere dönerse ya da TR değeri §A metninden saparsa 🔴. Defter
     0 veri satırı (dosya kalır; boş defter K1'de boş geçer). Onay 46
     (DENETIM-TR-ONAY-46-IOS-2026-10-15 §A/§L): onay 44 §B'nin 5 satırı +
     Blok 336'nın 4 satırı 9/9 ONAY → `ONAY46` (ters kural + değer bayt bayt).
     Onay 49 (DENETIM-TR-ONAY-49-IOS-2026-10-15 §A/§L): `BEKLENEN_344` 17 +
     `DUZELT47` 1 = 18/18 ONAY → `ONAY49` ters kural (deftere dönerse 🔴; değer
     ÇAPA 344 / DÜZELT47 ile bayt bayt). DUZELT47'nin Server şema okuması
     (`@default(BARBELL)`) defterden bağımsız olgu nöbeti olarak sürer.
     Blok 347 satırları (`BEKLENEN_347`) defterde bekler (onay 50).
     Onay 50 (DENETIM-TR-ONAY-50-2026-10-15 §A/§L): `BEKLENEN_347`in 9 satırı
     ONAY → `ONAY50` ters kural (deftere dönerse 🔴; değer ÇAPA 347 ile bayt
     bayt); 1 DÜZELT (#7 `lfa.tutorial.hurts.i1.d` «Pozisyon kızardığındaki»,
     §B-2, KARAR 57: kızaran = açık pozisyon) defterde bekler (onay 52).
     Onay 52 (DENETIM-TR-ONAY-52-IOS-2026-10-15 §L): 7/7 ONAY (348 stringsdict
     2 · onay 51 §D 2 · DUZELT50 1 · D-3 2) → `ONAY52` ters kural + değer bayt
     bayt (stringsdict satırı yol ile).
     Onay 53 (DENETIM-TR-ONAY-53-2026-10-15 §A/§L): iOS 2/4 ONAY (#2
     `lfa.laser.harvestBody` · #4 stringsdict `lfa.laser.blurb.tavan/hours/
     other`) → `ONAY53` ters kural + değer bayt bayt. 2 DÜZELT (§B-1 «dön ve
     topla») yeni metinle defterde bekler; claim rolü `laser_claim_parity` T5.
     Onay 54 (DENETIM-TR-ONAY-54-IOS-2026-10-15 §A/§L): §B-1'in 2 satırı
     (`lfa.laser.blurb` · stringsdict `lfa.laser.blurb.tavan` biçimi) 2/2
     ONAY → `ONAY54` ters kural + değer bayt bayt. Defter 0 satır.
     Onay 56 (DENETIM-TR-ONAY-56-IOS-2026-10-16 §A/§L): Blok 351 D-1 41
     (`BEKLENEN_351`) · D-2 7 (`BEKLENEN_351_D2`) · Blok 353 8 (`BEKLENEN_353_LX`
     TR 3 + `BEKLENEN_353_CP` TR 5) = 56/56 ONAY → `ONAY56` ters kural (deftere
     dönerse ya da değer §A metninden saparsa 🔴). `ACILAN_351` boşaldı (onay 49
     18 − 0 = 18). Defter 0 satır. SZ · ST · LX · CP olgu nöbetleri kalır.
  SZ «SİZ» HİTABI (iOS Blok 351 · onay 49 §D-1 · KARAR 92 «sen») — bütün TR
     değerlerde (tablo · stringsdict · ContentPacks · JSON TR alanı) 2. çoğul
     kişi: «siz/sizin/size/sizi…» zamiri, iyelik/kişi eki (…nız/niz/nuz/nüz;
     henüz · yalnız · deniz · önizleme serbest) ve 2. çoğul emir («…yın», «edin»,
     «seçin» …) 0. Gerekçeli istisna yalnız `SZ_ISTISNA`da, adıyla: (hukuki 3 Blok 448de kalktı)
     çoğul özne 3 (hitap değil); istisna «siz»i kaybederse BAYAT 🔴.
     41 satır «sen»e indi; metin origin/sk-ios-feda-266 (3fd7fa81, 224 zinciri
     ucu) ile bayt bayt (`BEKLENEN_351`; birleşimde çakışma yok); onay 56 ile
     onaylı (`ONAY56`).
  ST "DIDN'T SETTLE" (iOS Blok 351 D-2 · KARAR 57) — EN değeri "… didn't
     settle" olan her anahtarın TR'si «tamamlanmadı» ile biter (266 baytı,
     `BEKLENEN_351_D2` 7); TR'de «yerleşme…» · «tamamlanamadı» · «kaldırılamadı» 0.
  LX LFK KOŞUSU TEK AD "LASER" (iOS Blok 353 · KARAR 114 a · DENETIM-ROL-SOZU-4
     §L L2) — EN+TR değerlerde (tablo · stringsdict · ContentPacks) ad olarak
     "REFLEX / Reflex / REFLEKS / Refleks" (tam sözcük, büyük harfli) 0; küçük
     harf betimleme ("reflex game" / «refleks oyunu») serbest. Üç anahtar EN+TR
     ve `SKLfkMetin.enYedek` §L baytında. ⓘ `lfa.icerik(.tr).json`: ad 0.
     SERVER_ONCE adlı geçici istisna (Blok 353: 4 alan × 2 dil) Blok 396'da
     boşaldı — Server «LASER» yazdı, ayna indi. İstisna yeniden eklenirse:
     iOS değeri Server'ınkine eşit ve Server hâlâ «Reflex» taşıyorsa geçer;
     Server «LASER» yazınca 🔴 SERVER İNDİ; listede olup isabet etmeyen yol
     (0 isabet dahil) 🔴 bayat.
     Küçük harf rol kullanımı (onay 56 §D-1 · KARAR 114 a eki): EN+TR tablo
     değerlerinde ve `SKLfkMetin.enYedek`te tam sözcük "reflex"/«refleks» 0
     (`lsa.power.reflexOnly` "LASER only"/«yalnız LASER» = web `focus.reflexOnly`
     6e6f983 baytı, `BEKLENEN_D1_56`). Cins ad betimlemesi "reflex game"/«refleks
     oyunu» kalıpla serbest; öteki betimlemeler yalnız `LX_BETIMLEME`de adıyla
     (Dōjō «Train the reflex») — «reflex»i kaybederse BAYAT 🔴. ⓘ gövdeleri
     Server aynasıdır (küçük harf taranmaz). Onay 57 §B-1: `lfk.items.empty`
     «ilk refleks zarın» koşunun adı (Server `lfa.drops.nasil[3]` + web aynı rol)
     → «ilk LASER zarın» / "first LASER roll" (`BEKLENEN_57_B1`; istisnadan çıktı,
     `LX_ROL` doğal yakalar). Onay 57 D-3 (orkestra KARARI, KARAR 57): afiş TR
     «%@ LASER KOŞULARINDA ÇALIŞIR» (EN "RUNS" çoğulu, web baytı); onay 56
     onayı yeniden açık (`ACILAN_57_D3`, ONAY56 = 56 − 1), yeni bayt defterde.
     Onay 58 (DENETIM-TR-ONAY-58-2026-10-16 §A #2): afiş «KOŞULARINDA» ONAY →
     `ONAY58` ters kural + değer bayt bayt; `ACILAN_57_D3` boşaldı (ONAY56 56).
  ZR "DROP ROLL" = «ATIŞ» (onay 58 §B · orkestra KARARI · KARAR 57 + 58 b) —
     LFK tablosu `SKLfk.strings` TR değerlerinde ve EN'i "drop … roll(s)" /
     "rolls done" olan her TR değerde «zar» ailesi (zar · zarı · zarın · ZARI …;
     «zarar» değil) 0: düşüş atışının TR sözü «atış» (Server ⓘ `lfa.drops` tek
     kaynak; etiket ⓘ'nin sözünü taşır, 58 b). «zar» forge zarı (nesne) rolünde
     serbest — LFK tablosunda yalnız `ZR_FORGE_ZARI`da adıyla; «zar»ı kaybederse
     BAYAT 🔴. HUD etiketleri §B-3 baytında (`BEKLENEN_58_B3`).
     Onay 59 (DENETIM-TR-ONAY-59-2026-10-16 §A #1–#3): `lfk.items.empty` §B-1 ·
     `laser.hud.nextDrop` · `.done` §B-3 3/3 ONAY → `ONAY59` ters kural (deftere
     dönerse ya da değer saparsa 🔴). Defter 0 satır.
     Onay 57 (DENETIM-TR-ONAY-57-2026-10-16 §A.2 #11): TR `lsa.power.reflexOnly`
     «yalnız LASER» ONAY → `ONAY57` ters kural (deftere dönerse ya da değer
     saparsa 🔴); `BEKLENEN_D1_56` çapası kalır.
  CP COUNT=1 (iOS Blok 353 · KARAR 114 b) — Realize All gövdesi
     `positions.closeAll.body` · `wallet.realizeAll.body`: TR'de `one` dalı var,
     "tüm/tümünü/tamamını/all" yalnız `other`da (biçim dizesinde ve `one`da 0);
     değerler §L baytında.
  KB KATEGORİ BAŞLIĞI (onay 50 §B-1 · KARAR 103 a · 57 f) — `SideMenuView`
     `CollapsibleMenuSection(title:)` başlığının ürettiği anahtar (`-` → boşluk,
     `.kod` büyük harf) EN ve TR tablosunda VAR; `initiallyExpanded` ve
     `onToggle` aynı başlığı taşır. Yoksa SwiftUI anahtarı ham basar (0a09bdd4'ten
     beri ekranda «TRADE FORGE»: tablo anahtarı yeniden adlandırıldı, Swift kaldı).
  AS ALIM-SATIM (onay 50 §D-3 · KARAR 103 d) — TR değerde (tablo · stringsdict ·
     ContentPacks · JSON TR alanı) «alım-satım / alım satım» 0: ad «işlem»,
     nesnesiz «işlem yap». Swift hukuki alıntı (TOS) Reader'dadır, taranmaz.
     Çapalar `BEKLENEN_D3_50` (a11y.simulated · ölü «alım-satıma başla» satırı).
  İ1 İSTİSNA — yalnız ISTISNA'da, adıyla; iOS değeri artık «drop» taşımıyorsa
     bayat 🔴 (istisnayı sil).
  İ2 SERVER AYNASI ÖLÇÜLÜR — iOS değeri Server kaynağında TAM literal olarak
     durmalı. Server «düşüş» yazdıysa 🔴 «SERVER DİLİMİ İNDİ — aynayı yeniden
     üret, istisnayı sil»; ikisi de yoksa 🔴 AYRIŞMA.
  V1 VAKUM — tr tablo ≥ 20 · taranan TR ≥ 3000 · taranan EN ≥ 3000 ·
     gate EN satırı ≥ 15 · defter dosyası var (onay 43 sonrası 0 satır kabul) ·
     ONAY39 = 61 (capReached D-3 ile yeniden açık) · ONAY43 = 3 ·
     ONAY44 = 43 · ONAY46 = 9 · Swift dosya ≥ 900 · coachmark TR alanı ≥ 60 ·
     Swift TR literal ≥ 250 · Server kökü okunur.
"""
from __future__ import annotations

import json
import pathlib
import plistlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
PAKET = KOK / "ContentPacks"
DEFTER = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

LZ = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
LZ_EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

# A1 · C1 · D1 · F1 — TR çapaları (Denetim 316 §A(b) · §C(b) · §D D2 · §F(a), bayt bayt).
BEKLENEN_TR: dict[tuple[str, str], str] = {
    (LZ, "forge.rfm.exempt"): "Refine Master kendi kapısından muaftır.",
    (LZ, "RefineMaster is exempt from this check"): "Refine Master kendi kapısından muaftır.",
    (LZ, "guest.entry.disabledBody"): "Misafir kapısı mühürlü. Hesap aç — kazandığın her şey saklanır.",
    (LZ, "pnl.unrealized"): "Açık PnL",
    (LZ, "pnl.realized"): "Sonuçlanmış PnL",
    (LZ, "wallet.unrealizedPnl"): "Açık PNL",
    (LZ, "Unrealized PNL"): "Açık PNL",
    (LZ, "terminal.err.stalled.body"): "Sinyal yeniden eşitleniyor — son görülen fiyat gösteriliyor.",
    (LZ, "a11y.esc.hint"): "Dōjō'da kalmak için basılı tut. Çıkmak için yine basılı tut.",
}
# F1 — EN çapaları (§F(a): dōjō iki dilde tek yazım).
BEKLENEN_EN: dict[tuple[str, str], str] = {
    (LZ_EN, "handoff.provisions.body"): "Return to the dōjō",
    (LZ_EN, "dojo.return.cta"): "Return to the dōjō",
    (LZ_EN, "nav.esc.dojo"): "DŌJŌ",
    (LZ_EN, "item.band.equippedDojo"): "EQUIPPED · DŌJŌ SLOT %d",
}

# K1 · Onay 39 (DENETIM-TR-ONAY-39-IOS-2026-10-15 §A/§L, başka göz; KARAR 81 c):
# defterden silinen 62 ONAY satırı — deftere dönerse 🔴 (onay 33/34 `ONAY33` kalıbı).
ONAY39: set[tuple[str, str]] = {
    (LZ, 'One chain a day. Each day stacks your drop pool.'),
    (LZ, 'Complete an Omegatsu in LFA for your first drop. Higher combo = better odds.'),
    (LZ, 'Earn them via Omegatsu drops or subscription rewards.'),
    (LZ, 'lfa.drop.locked.banner'),
    (LZ, 'LASER FOCUS AGAIN DROP RATES'),
    (LZ, 'DROP RATE × STREAK'),
    (LZ, 'Each UTC day a different rule transforms LFA.\nAdapt. Chase the bonus drop.'),
    (LZ, 'Switch filter or earn items via Omegatsu drops + Reforge.'),
    (LZ, 'lfa.manual.a11y'),
    (LZ, 'Drops'),
    (LZ, 'Earn score, collect drops, repeat.'),
    (LZ, 'Boosts Drop Rates'),
    (LZ, 'Streak days × base rate = drop chance. 60 days = 60x rare drops.'),
    (LZ, 'Drop Rates'),
    (LZ, 'Streak Protocol & drop analysis'),
    (LZ, 'equip.empty.reason'),
    (LZ, 'createstore.empty.body'),
    # (LZ, 'highway.earn.capReached') — onay 39'da «Turların» metniyle onaylıydı; D-3 «Koşuların»
    # (RN bayt bayt) metni değiştirdi → onay yeniden açık, `BEKLENEN_D3` + defter.
    (LZ, 'highway.earn.drop'),
    (LZ, 'DROP RATE — BASE'),
    (LZ, 'streak.drop.title'),
    (LZ, 'streak.how.body'),
    (LZ, 'empty.inventory.body'),
    (LZ, 'caravan.sealed.body'),
    (LZ, 'createstore.empty.listable.body'),
    (LZ, 'inventory.filter.empty.body'),
    (LZ, 'lfa.card.wiifm'),
    (LZ, 'forge.scroll.source'),
    (LZ, 'forge.status.rmRequired.none'),
    (LZ, 'guide.drop.title'),
    (LZ, 'lfa.tut.nav.hub.sub'),
    (LZ, 'lfa.tut.moves.drops.t'),
    (LZ, 'lfa.tut.flow.s4.d'),
    (LZ, 'lfa.tut.mech.odds.t'),
    (LZ, 'lfa.tut.mech.odds.d'),
    (LZ, 'lfa.tut.rates.title'),
    (LZ, 'lfa.tut.rates.basic.t'),
    (LZ, 'lfa.tut.rates.normal.t'),
    (LZ, 'lfa.tut.rates.paragon.t'),
    (LZ, 'lfa.tut.rates.ancient.t'),
    (LZ, 'lfa.tut.rates.primal.t'),
    (LZ, 'streak.tut.sec.drop'),
    (LZ, 'streak.tut.drop.5'),
    (LZ, 'streak.tut.anticheat.3'),
    (LZ, 'streak.tut.tips.2'),
    (LZ, 'purchase.drop.title'),
    (LZ, 'forge.err.gold'),
    (LZ, 'forge.err.masterNone'),
    (LZ, 'ev.card.sub'),
    (LZ, 'onboarding.point.streak.multiplies'),
    ('ContentPacks/anteroom/Anteroom.tr.strings.pending', 'anteroom.shortlist.empty.reason'),
    (LZ, 'forge.rfm.exempt'),
    (LZ, 'RefineMaster is exempt from this check'),
    (LZ, 'guest.entry.disabledBody'),
    (LZ, 'pnl.unrealized'),
    (LZ, 'pnl.realized'),
    (LZ, 'wallet.unrealizedPnl'),
    (LZ, 'Unrealized PNL'),
    (LZ, 'terminal.err.stalled.body'),
    (LZ, 'a11y.esc.hint'),
    ('CryptoHighway/Localization/tr.lproj/Loadout.strings', 'loadout.dial.fire'),
    ('CryptoHighway/Localization/tr.lproj/Kunye.strings', 'kunye.effect.FIRE_MASTER'),
}
# D-3 (onay 40 §L · onay 43 §D-3): run = koşu, RN `highway.earn.capReached` ile bayt bayt.
# Yeni metin onaysız defterde bekler (başka göz); onaylanınca ONAY kümesine taşınır.
BEKLENEN_D3: dict[tuple[str, str], str] = {
    (LZ, "highway.earn.capReached"):
        "Sönük satırların bugünkü HXP kotası doldu. Koşuların sayılmaya devam ediyor — skor, Sanal $ ve düşüş etkilenmiyor. HXP yarın yenilenir.",
}

# Onay 44 (DENETIM-TR-ONAY-44-IOS-2026-10-15, başka göz): 43 ONAY — defterden çıktı;
# ters kural: deftere dönerse 🔴 (capReached değeri BEKLENEN_D3 ile bayt bayt sürer).
ONAY44: set[tuple[str, str]] = {
    (LZ, 'highway.earn.capReached'),
    (LZ, 'No items yet'),
    (LZ, 'Omegatsu can drop rare items. Higher combo = better odds.'),
    (LZ, 'Epic — Any Item +3'),
    (LZ, 'All currencies and items stay inside the game.'),
    (LZ, 'equip.empty.title'),
    (LZ, 'sales.empty.reason'),
    (LZ, 'orders.mine.empty.body'),
    (LZ, 'orders.mine.locks.item'),
    (LZ, 'orders.mine.confirm.sell'),
    (LZ, 'trade.bid.accept.confirm'),
    (LZ, 'The top lane is bought once and never closes. Gold and items only — never Virtual $.'),
    (LZ, 'empty.market.body'),
    (LZ, 'empty.wallet.items.title'),
    (LZ, 'purchase.subs.wiifm'),
    (LZ, 'subs.p1xRule'),
    (LZ, 'pair.owned.emptyTitle'),
    (LZ, 'pair.owned.buyFirst'),
    (LZ, 'forge.status.pickSacrifice'),
    (LZ, 'guide.subs.i1'),
    (LZ, 'guide.drop.i1'),
    (LZ, 'guide.drop.i3'),
    (LZ, 'guide.forge.i2'),
    (LZ, 'subs.basic.desc'),
    (LZ, 'subs.basic.ok1'),
    (LZ, 'subs.premium.fp2'),
    (LZ, 'subs.premium.em2'),
    (LZ, 'subs.premium.ok1'),
    (LZ, 'subs.pro.desc'),
    (LZ, 'subs.pro.fp2'),
    (LZ, 'subs.pro.em2'),
    (LZ, 'subs.pro.ok1'),
    (LZ, 'subs.ultimate.desc'),
    (LZ, 'subs.ultimate.fp2'),
    (LZ, 'subs.ultimate.em2'),
    (LZ, 'lfa.tut.moves.drops.d'),
    (LZ, 'lfa.tut.virtual.value.d'),
    (LZ, 'subsTut.compliance.body'),
    (LZ, 'trade.empty.listings.body'),
    (LZ, 'forge.selectItem'),
    (LZ, 'menu.row.itemTerminal'),
    (LZ, 'Take Profit'),
    (LZ, 'Stop Loss'),
}
# Onay 46 (DENETIM-TR-ONAY-46-IOS-2026-10-15 §A, başka göz; KARAR 81 c): onay 44 §B'nin 5 satırı
# (2 DÜZELT + aynı "trading"/"Equipment" rolünde 3) + Blok 336'nın 4 satırı 9/9 ONAY — defterden çıktı.
# Ters kural: deftere dönerse ya da değer §A metninden saparsa 🔴 (anahtar kaybı da 🔴).
SEFER_TR = "CryptoHighway/Localization/tr.lproj/Sefer.strings"
SEFER_PENDING = "ContentPacks/sefer/Sefer.tr.strings.pending"
# Blok 415: KARAR 124 + onay 95 → onay 98 (ölçüm 416: «tablo») → Server 417 `bosDurumTr` (sha256[:12] bd509ec9ddc8).
# Onay 293 (KARAR 44 b): «Sefere yollayacak» → «Gönderecek» (sha256[:12] 4b73738272b8).
SEFER_BOS = ("Gönderecek teçhizat yok. Yol yalnız kazandığını alır: LFA'da düşen ya da "
             "tablonun ödediği teçhizat.")
ONAY46: dict[tuple[str, str], str] = {
    (LZ, 'subs.basic.fp2'):
        "Reforge'a hazır 1 taban eşya",
    (LZ, 'cryptoEquip.intro'):
        'Pro işlem üstünlüğünü büyütmek için CryptoMarket eşyalarını kuşan. Tier rengi ve reforge seviyesi gücü belirler.',
    (LZ, 'rank.empty.reason.market'):
        'İşlem sıralaması, oyuncular pozisyon kapattıkça güncellenir.',
    (LZ, 'Activate Barbell in Wallet to start trading.'):
        "İşlem yapmaya başlamak için Cüzdan'dan Barbell'i aktif et.",
    (LZ, 'activity.market.subtitle'):
        'Pro İşlem · Blockchain',
    (LZ, 'sk.m3.piyasa.board.bos'):
        'BOŞ · BUGÜN SONUÇLANMIŞ İŞLEM YOK',
    (LZ, 'sk.pro.tus.realizeAll'):
        'Tümünü Kapat',
    (SEFER_TR, 'sefer.empty'): SEFER_BOS,
    (SEFER_PENDING, 'sefer.empty'): SEFER_BOS,
}
# Onay 46 §B b (aynı rol, defter dışı): realize rolü «kapat» (KARAR 104 c). Yeni metin defterde
# KALIR (sonraki okuma); değer bayt bayt + `wallet.realizeAll` TR ile aynı bayt (aynı EN cümle).
DUZELT46: dict[tuple[str, str], str] = {
    (LZ, 'terminal.realizeAll'): 'Tüm Pozisyonları Kapat',
}
DUZELT46_KARDES = {(LZ, 'terminal.realizeAll'): (LZ, 'wallet.realizeAll')}
# R1 — «realiz» (büyük/küçük harf duyarsız; Türkçe büyük İ ve noktasız ı dahil).
REALIZ = re.compile(r"(?i)real[iİı]z")
# Blok 339'daki `market.harvest.cta.busy` geçici istisnası Blok 342'de silindi: KARAR 113 b «Hasat ediliyor…».
R1_ISTISNA: dict[tuple[str, str], str] = {}

# TK — iOS Blok 344 (KARAR 103 e: barter dışı «takas» 0). Rol koddan ölçüldü (DURUM Blok 344).
TK_BARTER_ONEK = re.compile(r"^(?:barter\.sheet\.|friends\.barter\.|errors\.social\.barter)")
TK_DEVIR: dict[tuple[str, str], str] = {
    (LZ, "lfa.tut.virtual.p1x.d"): "EN traded — P1X barter'a konamaz (errors.social.barterCurrency); RN bayt bayt",
    (LZ, "errors.sk.notTransferable"): "EN traded — SK_ITEM_NOT_TRANSFERABLE; RN bayt bayt",
    ("CryptoHighway/Localization/tr.lproj/Worn.strings", "worn.rule"): "EN traded — yaldızlı parça devredilemez",
}
# Blok 345 (orkestra KARARI, KARAR 57 + emsal `lfa.tut.virtual.p1x.d` «bozdurulamaz» = EN "exchanged"):
# `sim.notice.*` «bozdurma» yazıldı → "karar bekliyor" istisnası silindi.
TK_KARAR_BEKLER: dict[tuple[str, str], str] = {}
BEKLENEN_344: dict[tuple[str, str], str] = {
    # Blok 345 — KARAR 103 a/b: Trade ekranı başlığı (`Trade.swift` pageTitle) + coin detay CTA (`CoinDetailView`)
    (LZ, "page.trade"): "İşlem",
    # KARAR 103 b bildirim konusu: Bildirimler sekmesi (`NotificationType.title` "Trade") + ayar konusu (RN bayt)
    (LZ, "Trade"): "İşlem",
    (LZ, "settings.notif.topic.trade"): "İşlem",
    (LZ, "notifications.primer.body"):
        "Beş konu, her birinin kendi anahtarı var: Sistem, Pazar, İşlem, Pazarlama, Sosyal — ayrıca yerel Streak ve Günlük Dönüş hatırlatmaları. Kapalı bıraktığın konu hiçbir şey göndermez, anahtarların hepsi bu ekranda kalır. Sırada iOS soracak ve iOS bir kez sorar.",
    # Blok 345 — uyum cümlesi EN "no real money or exchange": exchange = «bozdurma» (cümlenin kalanı aynı)
    (LZ, "sim.notice.positions"): "Oyun içi pozisyonlar — sanal para birimi; gerçek para ya da bozdurma yok.",
    (LZ, "sim.notice.trade"): "Oyun içi işlem — sanal para birimi; gerçek para ya da bozdurma yok.",
    # Blok 344 eki — KARAR 94 «eşya», RN 343 f8d281e0 `src/sk/ekranlar/magaza/dil/tr.json` bayt bayt
    (LZ, "guide.forge.i1"): "Eşyaları 4 kademede yükselt: Standard > Paragon > Ancient > Primal Ancient",
    (LZ, "guide.forge.i4"): "Copy Scroll feda eşyasının yerine geçer (feda koruması)",
    (LZ, "guide.subs.i2"): "Premium: girişte tüm taban eşyalar Standard + APS Master — sonra 4.000 Gold ve taban set yeniden",
    (LZ, "guide.subs.i3"): "Pro: girişte tüm taban ve fonksiyon eşyaları Paragon +0 + iki Master — ikinci ay Standard'a döner",
    (LZ, "showcase.limit.full"): "Dolu — değiştirmek için bir yuvayı boşalt.",
    (LZ, "settings.graphics.preset.d.performance.4"): "Pop, flash ve slash kalır — okunurluktan ödün verilmez",
    (LZ, "market.err.trade"): "İşlem tamamlanmadı",  # 351 D-2 (266 baytı; onay 49 onayı yeniden açık)
    (LZ, "etiket.trade"): "İŞLEM",
    # iOS Blok 351 D-1: «siz» → «sen» (266 baytı); onay 49 onayı yeniden açık (ACILAN_351), «takas» 0 sürer.
    (LZ, "Securely link a wallet to trade and\n manage your assets."):
        "İşlem yapmak ve varlıklarını\n yönetmek için bir cüzdanı güvenle bağla.",
    (LZ, "sk.ajan.oyunMuGercekMi"):
        "Oyun mu gerçek mi? Oyunda gold bataryayı doldurur ve paket açar. Gerçek swap bu uygulamanın parçası değil.",
    ("CryptoHighway/Localization/tr.lproj/Localizable.stringsdict", "identity.piecesHeld/p/other"):
        "%1$d/%2$d parça sende — sahada kazan, Terminal'de al ve sat.",
}
# Onay 49 (DENETIM-TR-ONAY-49-IOS-2026-10-15 §A/§L, başka göz; KARAR 81 c): 18/18 ONAY — `BEKLENEN_344`
# (Blok 344 11 + Blok 345 6) + `DUZELT47` 1 defterden çıktı. Ters kural: deftere dönerse ya da değer saparsa 🔴
# (değer sapması ÇAPA 344 / DÜZELT47 ile; kümeye `main()` içinde birleşir, sözlükler aşağıda).
# Blok 347 (orkestra; KARAR 103 a/d) — yeni TR satırlar; defterde bekler (onay 50).
BEKLENEN_347: dict[tuple[str, str], str] = {
    # KARAR 103 d: eylem düğmesi nesnesiz «işlem yap»; `CoinDetailView` alt CTA başlıkla anahtar paylaşmaz
    # (başlık `page.trade` «İşlem» kalır, düğme `page.trade.cta` «İşlem Yap»).
    (LZ, "page.trade.cta"): "İşlem Yap",
    # KARAR 103 a (TD): TR'de İngilizce «trade» 0 — rol koddan (DURUM Blok 347)
    (LZ, "Trade / Ask"): "İşlem / Teklif",  # birleşim 1022: onay 56 D-2 (266 «Teklif» pili)
    (LZ, "No Trade Yet!"): "Henüz İşlem Yok!",
    (LZ, "TRADE REFORGE"): "İŞLEM REFORGE",
    (LZ, "orderhub.feeds.line"): "Her zincir, her işlem %@ saflarını besler. Yalnız değilsin.",
    (LZ, "orderhub.feeds.quiet"): "Her zincir, her işlem %@ saflarını besler. Bu hafta salon sessiz — onu dolduran zincir seninki.",
    # Onay 50 §B-2 DÜZELT (KARAR 57: kızaran açık pozisyondur; RN rehber/dil/tr.json:146 aynı bayt) — defterde bekler.
    (LZ, "lfa.tutorial.hurts.i1.d"): "Canlı grafikler senden izin almadan hareket eder. Pozisyon kızardığındaki o batma — antrenman tam olarak o.",
    (LZ, "page.tradeDetail"): "İşlem Detayı",
    (LZ, "market.positions.emptyCta"): "Hemen pozisyon aç!",
    (LZ, "history.market.emptyBody"): "Terminal pazarında tamamladığın işlemler burada görünür.",
}
# Onay 50 (DENETIM-TR-ONAY-50-2026-10-15 §A/§L, başka göz; KARAR 81 c): Blok 347'nin 9 satırı ONAY → defterden çıktı.
# Ters kural: deftere dönerse 🔴 (değer ÇAPA 347 ile bayt bayt sürer). #7 DÜZELT yeni baytla defterde (onay 52).
DUZELT50 = {(LZ, "lfa.tutorial.hurts.i1.d")}
# Onay 52 (DENETIM-TR-ONAY-52-IOS-2026-10-15 §A/§L, başka göz; KARAR 81 c): 7/7 ONAY → defterden çıktı. Ters kural:
# deftere dönerse 🔴; değer burada bayt bayt (laser_onizleme L7/L9 ve ÇAPA 347 / D3-50 aynı değeri ayrıca çiviler).
LZ_DICT_ONAY52 = "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict"
ONAY52: dict[tuple[str, str], str] = {
    (LZ_DICT_ONAY52, "lfa.laser.status.capped/NSStringLocalizedFormatKey"): "Sen yokken lazerin ürettiği. %#@hours@ dolmayı bırakır.",
    (LZ_DICT_ONAY52, "lfa.laser.status.capped/hours/other"): "%d saatte",
    (LZ, "lfa.laser.harvestTitle"): "Laser Verimi — Sunucu Hasadı",
    (LZ, "lfa.tut.nav.laser.sub"): "Laser Verimi — sunucu hasadı",
    (LZ, "lfa.tutorial.hurts.i1.d"): "Canlı grafikler senden izin almadan hareket eder. Pozisyon kızardığındaki o batma — antrenman tam olarak o.",
    (LZ, "a11y.simulated"): "Sanal dolar — oyun içi işlem, gerçek işlem yok",
    (LZ, "No items yet.\n Explore the market to start trading."): "Henüz eşya yok.\n Marketi keşfet, işlem yapmaya başla.",
}
ONAY50: dict[tuple[str, str], str] = {k: v for k, v in BEKLENEN_347.items() if k not in DUZELT50}
# SZ — iOS Blok 351 (onay 49 §D-1 · KARAR 92): 2. çoğul hitap 0. Dedektör iOS 224 `sor_s_224_guard` S1 ile
# aynı (emir listesi · ek · izinli sözcük) + ayrı sözcük «siz» zamiri ailesi (224 S1 «siz yokken»i kaçırıyordu).
SZ_ISTISNA: dict[tuple[str, str], str] = {
    (LZ, "dm.empty.reason"): "«ikiniz» çoğul özne (sen + öbür oyuncu), hitap değil",
    (LZ, "rift.subtitle"): "«kazarsınız» çoğul özne (kadro), hitap değil",
    (LZ, "errors.social.friendAlready"): "«arkadaşsınız» çoğul özne",
    # Blok 448: S03 · S07 · S41 «sen»e geçti (hukuki metin orkestrada, Reader 10-22) → üç HUKUKİ istisna kalktı.
}
SZ_EMIR = re.compile(
    r"(?<![^\W\d_])(?:yapın|girin|kullanın|edin|seçin|olun|alın|verin|bakın|deneyin|oluşturun|belirleyin|yazın|"
    r"ekleyin|bağlayın|başlayın|açın|doğrulayın|dokunun|bekleyin|tıklayın|gidin|kaydedin|onaylayın|"
    r"silin|güncelleyin|bırakın|dönün|tutun|okuyun|oynayın|kuşanın|yükleyin|gönderin|doğrulayınız)(?![^\W\d_])")
SZ_EKI = re.compile(r"[^\W\d_]*n[ıiuü]z[^\W\d_]*")
SZ_ZAMIR = re.compile(r"(?<![^\W\d_])(?:siz|sizin|size|sizi|sizde|sizden|sizinle|sizler|sizce)(?![^\W\d_])")
SZ_IZINLI = {"henüz", "yalnız", "yalnızca", "yalnızlık", "deniz", "denizi", "organizasyon", "organızasyon"}
SZ_IZINLI_KOK = ("öniz",)


def sz_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def siz_hitabi(v: str) -> str | None:
    k = sz_kucuk(BICIM_DEGISKENI.sub(" ", v))
    for desen in (SZ_EMIR, SZ_ZAMIR):
        m = desen.search(k)
        if m:
            return m.group(0)
    for w in SZ_EKI.findall(k):
        if w not in SZ_IZINLI and not w.startswith(SZ_IZINLI_KOK):
            return w
    return None


# LX — iOS Blok 353 (KARAR 114 a): LFK koşusu tek ad LASER.
LX_AD = re.compile(r"(?<![^\W\d_])(?:REFLEX|Reflex|REFLEKS|Refleks)(?![^\W\d_])")
LFK_EN = "CryptoHighway/Localization/en.lproj/SKLfk.strings"
LFK_TR = "CryptoHighway/Localization/tr.lproj/SKLfk.strings"
BEKLENEN_353_LX: dict[str, tuple[str, str]] = {  # anahtar → (EN, TR); EN aynı zamanda SKLfkMetin.enYedek
    "lfk.tab.reflex": ("LASER", "LASER"),
    "lfk.run.laser": ("LASER · combo %d", "LASER · kombo %d"),
    # Onay 57 D-3 (orkestra KARARI, KARAR 57): TR çoğul = EN "RUNS" ile birebir, web «LASER KOŞULARINDA» baytı.
    "lsa.banner.reflexOnly": ("%@ WORKS IN LASER RUNS", "%@ LASER KOŞULARINDA ÇALIŞIR"),
}
SKM4_METIN = "CryptoHighway/SK/Bilesen/SKM4Metin.swift"
LX_BILGI = {"en": ("CryptoHighway/SK/Bilgi/icerik/lfa.icerik.json", "src/content/sk/info/lfa.icerik.json"),
            "tr": ("CryptoHighway/SK/Bilgi/icerik-tr/lfa.icerik.tr.json", "src/content/sk/info-tr/lfa.icerik.tr.json")}
# SERVER_ONCE (Server 352 / 241 dilimi `lfa.reflex` başlığını ve «Reflex:» etiketini LASER'a çevirecek; iOS aynası betikle iner).
# Blok 396: Server LASER yazdı, ayna indi (iOS + Server ikisi de LASER, isabet 0) → liste boşaldı. Boşaltmak serbest;
# eklemek karar. Dolu liste isabet etmezse 🔴 (0 isabet de sayılır).
LX_SERVER_ONCE: tuple[str, ...] = ()
# LX küçük harf — onay 56 §D-1 (KARAR 114 a eki): koşunun rol sözü küçük harfle de "reflex"/«refleks» değil, LASER.
# Tam sözcük (ekli «refleksi» · «reflekslerin» · "reflexes" cins ad, taranmaz). "reflex game"/«refleks oyunu» kalıpla serbest.
LX_ROL = re.compile(r"(?<![^\W\d_])(?:reflex|refleks)(?![^\W\d_])")
LX_CINS = re.compile(r"(?<![^\W\d_])(?:reflex game|refleks oyun[^\W\d_]*)")
LX_BETIMLEME: dict[tuple[str, str], str] = {
    ("CryptoHighway/Localization/en.lproj/Localizable.strings", "activity.gameModules.sub"):
        "Dōjō cins adı «Train the reflex» — koşu adı değil (KARAR 114 a betimleme)",
}
# Onay 57 §B-1: `lfk.items.empty` betimleme değil koşunun adı → istisnadan çıktı (enYedek'te de istisna yok).
LX_SKM4_BETIMLEME: set[str] = set()
# Onay 57 §B-1 (DENETIM-TR-ONAY-57-2026-10-16; KARAR 57 + 114 a): anahtar → (EN, TR); EN aynı zamanda enYedek.
# Onay 58 §B-1 (orkestra KARARI, KARAR 57 + 58 b): TR "drop roll" = «atış» («zar atılır» → «bir düşüş atılır» ·
# «LASER zarın» → «LASER atışın»; web lfk:items.empty baytı); EN değişmez. TR satırı defterde (onay 59).
BEKLENEN_57_B1: dict[str, tuple[str, str]] = {
    "lfk.items.empty": (
        "Build a combo: a drop rolls the first time a run's combo reaches 10, 20, 30 and 40, and your first LASER roll is a sure item.",
        "Kombo kur: bir koşunun kombosu ilk kez 10, 20, 30 ve 40'a ulaştığında bir düşüş atılır; ilk LASER atışın kesin eşyadır."),
}
SKM4_GIRIS = re.compile(r'^\s*"([^"]+)"\s*:\s*"((?:[^"\\]|\\.)*)"')  # anahtar adı taranmaz, yalnız değer
# Onay 56 §D-1: odak gücü olmayan eşyanın güç satırı (`SKLsaEkrani.swift` yuvaTusu) — web `focus.reflexOnly`
# (origin/w-laser-349 6e6f983 `src/i18n/{en,tr}/lfk.json`) ile aynı rol aynı söz, bayt bayt. TR satırı defterde (onay sonra).
BEKLENEN_D1_56: dict[str, tuple[str, str]] = {"lsa.power.reflexOnly": ("LASER only", "yalnız LASER")}
# Onay 57 (DENETIM-TR-ONAY-57-2026-10-16 §A.2 #11, başka göz; KARAR 81 c): D-1 TR satırı 1/1 ONAY → defterden çıktı.
# Ters kural: deftere dönerse 🔴; değer bayt bayt.
ONAY57: dict[tuple[str, str], str] = {(LFK_TR, a): tr for a, (_en, tr) in BEKLENEN_D1_56.items()}
# CP — iOS Blok 353 (KARAR 114 b): Realize All gövdesi, count=1 dalı (§L bayt bayt).
LZ_DICT_EN = "CryptoHighway/Localization/en.lproj/Localizable.stringsdict"
BEKLENEN_353_CP: dict[tuple[str, str], str] = {
    (LZ_DICT_ONAY52, "positions.closeAll.body/p/one"): "%d pozisyonunu güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir.",
    (LZ_DICT_ONAY52, "positions.closeAll.body/p/other"): "%d pozisyonun tümünü güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir.",
    (LZ_DICT_ONAY52, "wallet.realizeAll.body/NSStringLocalizedFormatKey"):
        "%#@positions@ güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir. Oyun içi — sanal para, gerçek para değil.",
    (LZ_DICT_ONAY52, "wallet.realizeAll.body/positions/one"): "%d pozisyonunu",
    (LZ_DICT_ONAY52, "wallet.realizeAll.body/positions/other"): "%d pozisyonun tümünü",
    (LZ_DICT_EN, "wallet.realizeAll.body/NSStringLocalizedFormatKey"):
        "Closes %#@positions@ at current prices. Virtual $ balance updates. In-game — virtual currency, no real money.",
    (LZ_DICT_EN, "wallet.realizeAll.body/positions/one"): "your %d position",
    (LZ_DICT_EN, "wallet.realizeAll.body/positions/other"): "all %d positions",
}
CP_HEPSI = re.compile(r"(?i)(?<![^\W\d_])(?:tüm|tümünü|tamamını|all)(?![^\W\d_])")


# iOS Blok 351 D-1: «sen»e inen 41 satır — origin/sk-ios-feda-266 3fd7fa81 baytı (defterde, onay sonra).
BEKLENEN_351: dict[tuple[str, str], str] = {
    (LZ, "Create Your Account"):
        "Hesabını Oluştur",
    (LZ, "Use at least 8 characters. A mix of letters and numbers works best"):
        "En az 8 karakter kullan. Harf ve sayıların karışımı en iyi sonucu verir",
    (LZ, "welcome_message"):
        "**CryptoHighway**'e\nHoş geldin",
    (LZ, "Sign In With Google"):
        "Google ile Giriş Yap",
    (LZ, "Sign In With Apple"):
        "Apple ile Giriş Yap",
    (LZ, "You can reset your CryptoHighway password from this menu. A verification code will be sent to your e-mail address."):
        "Bu menüden CryptoHighway şifreni sıfırlayabilirsin. E-posta adresine bir doğrulama kodu gidecek.",
    (LZ, "Check your email"):
        "E-postanı kontrol et",
    (LZ, "Please check your email"):
        "Lütfen e-postanı kontrol et",
    (LZ, "Your new password must be different from previous used password."):
        "Yeni şifren daha önce kullandığın şifreden farklı olmalı.",
    (LZ, "Use 8 or more characters with a mix of letters, numbers, and symbols."):
        "Harf, sayı ve simgelerin karışımından oluşan 8 veya daha fazla karakter kullan.",
    (LZ, "Your password has been changed successfully"):
        "Şifren başarıyla değiştirildi",
    (LZ, "Your Password Has Been\nSuccessfully Changed"):
        "Şifren Başarıyla\nDeğiştirildi",
    (LZ, "Connect your Solana wallet"):
        "Solana cüzdanını bağla",
    (LZ, "Securely link a wallet to trade and\n manage your assets."):
        "İşlem yapmak ve varlıklarını\n yönetmek için bir cüzdanı güvenle bağla.",
    (LZ, "Order Placed!\n You can view it in Open Orders"):
        "Emir Verildi!\nAçık Emirler'de görebilirsin.",
    (LZ, "You are acting outside the analysis on the Streak page"):
        "Streak sayfasındaki analizin dışında hareket ediyorsun",
    (LZ, "You will see your requests here once someone invites you."):
        "Biri seni davet ettiğinde isteklerini burada göreceksin.",
    (LZ, "You Have No Notifications Yet"):
        "Henüz Bir Bildirimin Yok",
    (LZ, "Your Requests"):
        "Tekliflerin",
    (LZ, "You can change the language to English or Turkish."):
        "Dili İngilizce veya Türkçe olarak değiştirebilirsin.",
    (LZ, "Select which types of notifications you want to receive"):
        "Hangi bildirim türlerini almak istediğini seç",
    (LZ, "Enter your current password and choose a new one to update your account security."):
        "Hesap güvenliğini güncellemek için mevcut şifreni gir ve yeni bir şifre seç.",
    (LZ, "Add a short note for the seller (optional)."):
        "Satıcı için kısa bir not ekle (isteğe bağlı).",
    (LZ, "Welcome to"):
        "Hoş geldin",
    (LZ, "Get Started"):
        "Başla",
    (LZ, "Sign in to your account"):
        "Hesabına giriş yap",
    (LZ, "Sign in to your CryptoHighway account."):
        "CryptoHighway hesabına giriş yap.",
    (LZ, "Create your CryptoHighway account."):
        "CryptoHighway hesabını oluştur.",
    (LZ, "Set your password"):
        "Şifreni belirle",
    (LZ, "Set a new password"):
        "Yeni şifreni belirle",
    (LZ, "To permanently delete your account, please re-authenticate by entering your password."):
        "Hesabını kalıcı olarak silmek için şifreni yeniden girip kimliğini doğrula.",
    (LZ, "Equipped Masters quietly farm Virtual $ while you're away. Up to 12 hours accumulate."):
        "Kuşanılı Master'lar sen yokken sessizce Sanal $ biriktirir. 12 saate kadar birikir.",
    (LZ, "Your Items"):
        "Eşyaların",
    (LZ, "notif.fallback.body"):
        "Yeni bir mesajın var",
    (LZ, "auth.username.title"):
        "Kullanıcı adını belirle",
    (LZ, "auth.verify.createAccount"):
        "Hesabını oluştur",
    (LZ, "friends.remove.done"):
        "Arkadaş listenden kaldırıldı.",
    (LZ, "settings.avatar.choose"):
        "bir avatar seç*",
    (LZ, "silkroad.merchant.note"):
        "Alıcı için not ekle (isteğe bağlı)",
    (LZ, "account.delete.reauth"):
        "Hesabını kalıcı olarak silmek için kimliğini yeniden doğrula.",
    (LZ, "auth.name.placeholder"):
        "Adını yaz",
}
# Onay 49'un yeniden açılan satırları (351 D-1 Securely link · D-2 market.err.trade) onay 56 ile yeni baytıyla onaylı
# (DENETIM-TR-ONAY-56-IOS-2026-10-16 §A #14 · #48) → küme boş; onay 49 sayımı 18 − 0 = 18 (değer ÇAPA 344 ile bayt bayt).
ACILAN_351: set[tuple[str, str]] = set()
# ST — iOS Blok 351 D-2 (onay 49 §D-2 · KARAR 57): EN "… didn't settle" rolü TR'de tek söz «tamamlanmadı»
# (266 baytı, Blok 266 L2 KARAR 98/99/101). Rol EN değerinden ölçülür; TR'de «yerleş…» · «tamamlanamadı» 0.
ST_EN = re.compile(r"(?i)\bdidn['’]t settle\.?$")
ST_SOZ = "tamamlanmadı"
ST_YASAK = re.compile(r"(?i)yerleşme|tamamlanamad|kaldırılamad")
BEKLENEN_351_D2: dict[tuple[str, str], str] = {
    (LZ, "trade.fault.rejectBid"): "Ret tamamlanmadı",
    (LZ, "orders.mine.fault.cancel"): "Geri çekme tamamlanmadı",
    (LZ, "trade.fault.cancelBid"): "Geri çekme tamamlanmadı",
    (LZ, "trade.fault.acceptBid"): "Satış tamamlanmadı",
    (LZ, "market.err.list"): "İlan tamamlanmadı",
    (LZ, "market.err.delist"): "İlan kaldırma tamamlanmadı",
    (LZ, "market.err.trade"): "İşlem tamamlanmadı",
}
# Onay 53 (DENETIM-TR-ONAY-53-2026-10-15 §A/§L, başka göz; KARAR 81 c): iOS 2/4 ONAY → defterden çıktı. Ters kural:
# deftere dönerse 🔴; değer bayt bayt. §B-1 DÜZELT (blurb · blurb.tavan «dön ve topla») defterde bekler (onay 54+).
ONAY53: dict[tuple[str, str], str] = {
    (LZ, "lfa.laser.harvestBody"): "Sen yokken lazerin ürettiği.",
    (LZ_DICT_ONAY52, "lfa.laser.blurb.tavan/hours/other"): "%d saat",
}
# Onay 54 (DENETIM-TR-ONAY-54-IOS-2026-10-15 §A/§L, başka göz; KARAR 81 c): onay 53 §B-1'in 2 satırı 2/2 ONAY → defterden
# çıktı. Ters kural: deftere dönerse 🔴; değer bayt bayt (claim fiili «topla»; rol nöbeti laser_claim_parity T5).
ONAY54: dict[tuple[str, str], str] = {
    (LZ, "lfa.laser.blurb"): "Lazer, senin kurduğun şeyle çalışır — dön ve topla.",
    (LZ_DICT_ONAY52, "lfa.laser.blurb.tavan/NSStringLocalizedFormatKey"):
        "Lazer, senin kurduğun şeyle çalışır. En fazla %#@hours@ tutar — dön ve topla.",
}
# Onay 56 (DENETIM-TR-ONAY-56-IOS-2026-10-16 §A/§L, başka göz; KARAR 81 c): 56/56 ONAY — Blok 351 D-1 41 · D-2 7 ·
# Blok 353 8 (SKLfk TR 3 + stringsdict TR 5) defterden çıktı. Ters kural: deftere dönerse 🔴; değer §A metniyle bayt bayt.
# Onay 57 D-3 (orkestra KARARI; KARAR 57): afiş TR «… KOŞUSUNDA» → «… KOŞULARINDA» (EN "RUNS" çoğulu, web 6e6f983 baytı)
# → onay 56 onayı yeniden açık: ONAY56'dan çıkar, yeni bayt defterde bekler (onay 58).
# Onay 58 (DENETIM-TR-ONAY-58-2026-10-16 §A #2) yeni baytı onayladı → küme boş (ONAY56 yeniden 56; değer ONAY58'de de çivili).
ACILAN_57_D3: set[tuple[str, str]] = set()
# Onay 58 (başka göz; KARAR 81 c): D-3 afiş TR 1/1 ONAY → defterden çıktı. Ters kural: deftere dönerse 🔴; değer bayt bayt.
ONAY58: dict[tuple[str, str], str] = {(LFK_TR, "lsa.banner.reflexOnly"): "%@ LASER KOŞULARINDA ÇALIŞIR"}
ONAY56: dict[tuple[str, str], str] = {k: v for k, v in {
    **BEKLENEN_351,
    **BEKLENEN_351_D2,
    **{(LFK_TR, a): tr for a, (_en, tr) in BEKLENEN_353_LX.items()},
    **{k: v for k, v in BEKLENEN_353_CP.items() if k[0] == LZ_DICT_ONAY52},
}.items() if k not in ACILAN_57_D3}
# ZR — onay 58 §B (orkestra KARARI; KARAR 57 + 58 b): "drop roll" TR = «atış»; «zar» forge zarı rolünde.
ZR_ZAR = re.compile(r"(?<![^\W\d_])zar(?!ar)[^\W\d_]*", re.I)
ZR_DROP_EN = re.compile(r"(?i)\bdrops?\b[^.]*\brolls?\b|\brolls?\s+done\b")
ZR_FORGE_ZARI: dict[tuple[str, str], str] = {
    (LFK_TR, "lfk.forge.closed"): "Quantum Reforge'un doğrulanabilir zarı — forge zarı (nesne), düşüş atışı değil",
    # iOS Blok 469 (LFK I-5): `+`/reforge tuşlarının altındaki satır — aynı nesne (forge zarı), atış okuması değil.
    (LFK_TR, "lfk.forge.dice"): "Quantum Reforge'un doğrulanabilir zarını atar — forge zarı (nesne), düşüş atışı değil",
}
# Onay 58 §B-3: HUD etiketleri (`SKLaserEkrani.swift:101/106`, `<Info lfa.drops>` yanı) — web `lfk:reflex.nextRoll` /
# `reflex.rollsDone` ile bayt bayt (§B-3); EN değişmez. TR satırları defterde (onay 59).
BEKLENEN_58_B3: dict[str, str] = {
    "laser.hud.nextDrop": "SIRADAKİ DÜŞÜŞ ATIŞI",
    "laser.hud.nextDrop.done": "4 atışın hepsi yapıldı",
}
# Onay 59 (DENETIM-TR-ONAY-59-2026-10-16 §A #1–#3, başka göz; KARAR 81 c): 3/3 ONAY → defterden çıktı. Ters kural: deftere
# dönerse 🔴; değer bayt bayt (§B-1 `BEKLENEN_57_B1` TR · §B-3 `BEKLENEN_58_B3`).
ONAY59: dict[tuple[str, str], str] = {
    **{(LFK_TR, a): tr for a, (_en, tr) in BEKLENEN_57_B1.items()},
    **{(LFK_TR, a): v for a, v in BEKLENEN_58_B3.items()},
}
# KB — onay 50 §B-1: yan menü kategori başlığı anahtarı iki tabloda var olmalı.
SIDE_MENU = "CryptoHighway/Components/MainTab/SideMenuView.swift"
KB_BASLIK = re.compile(r'CollapsibleMenuSection\(\s*title:\s*"([^"]+)"')
# AS — onay 50 §D-3 (KARAR 103 d «alım-satım» 0; onaylı «alım-satıma başla» → «işlem yapmaya başla»).
ALIM_SATIM = re.compile(r"(?i)alım[\s-]*sat[ıi]m")
BEKLENEN_D3_50: dict[tuple[str, str], str] = {
    (LZ, "a11y.simulated"): "Sanal dolar — oyun içi işlem, gerçek işlem yok",
    (LZ, "No items yet.\n Explore the market to start trading."): "Henüz eşya yok.\n Marketi keşfet, işlem yapmaya başla.",
}

# TD — iOS Blok 347 (KARAR 103 a): TR değerde İngilizce «trade/trader/trading» (ek takılı, her harf
# büyüklüğü) 0. Stringsdict biçim değişkeni (`%#@trades@`) söz değildir, düşülür. Server aynası iki satır
# adıyla geçici istisna (`ayna.py` SERVER_ONCE kalıbı): Server kökünde de aynı değer ve «trade» → geçerli;
# Server «trade»siz yazınca 🔴 SERVER DİLİMİ İNDİ (ayna.py --i18n koş, istisnayı sil); değerler ayrışırsa 🔴.
TRADE = re.compile(r"(?i)(?<![^\W\d_])trad(?:e|ing)")
BICIM_DEGISKENI = re.compile(r"%#@[A-Za-z0-9_]+@")
# Birleşim 1022 (iOS 1022-I): Server 241 kökte indi, `ayna.py --i18n` yazdı → iki istisna kapandı.
TD_SERVER: dict[tuple[str, str], tuple[str, str]] = {}

# M1 · HV — iOS Blok 342 (KARAR 113; DENETIM-ROL-SOZU-3-2026-10-15 §L L1, bayt bayt).
LZ_DICT = "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict"
OPEN_MERCHANT = "CryptoHighway/Components/Silkroad/OpenMerchant.swift"
# CT1 (Blok 347 · KARAR 103 d): ad (başlık) ve eylem (düğme) ayrı anahtar — aynı söz iki rolü taşımaz.
COIN_DETAY = "CryptoHighway/View/Main/Pro/CoinDetailView.swift"
TRADE_EKRANI = "CryptoHighway/View/Main/Profile/ProfileSubViews/Trade.swift"
CT1_KOD: tuple[tuple[str, str, str], ...] = (
    (COIN_DETAY, 'title: AppLocale.t("page.trade.cta")', "alt CTA eylem anahtarı `page.trade.cta` («İşlem Yap»)"),
    (TRADE_EKRANI, '.pageTitle(AppLocale.t("page.trade"))', "ekran başlığı ad anahtarı `page.trade` («İşlem»)"),
)
CT1_YASAK = ((COIN_DETAY, 'AppLocale.t("page.trade")', "CTA başlık anahtarını paylaşıyor (ad ≠ eylem)"),)
CT1_EN: dict[tuple[str, str], str] = {(LZ_EN, "page.trade.cta"): "Trade", (LZ_EN, "page.trade"): "Trade"}
BEKLENEN_113: dict[tuple[str, str], str] = {
    (LZ, "silkroad.merchant.open"): "İlan Aç",
    (LZ, "silkroad.merchant.list"): "Listele",
    (LZ, "empty.market.cta.list"): "ENVANTERİNDEN LİSTELE",
    (LZ, "market.harvest.cta.busy"): "Hasat ediliyor…",
    (LZ, "market.harvest.title"): "Kâr Hasadı",
    (LZ, "harvest.title"): "Kâr Hasadı",
    (LZ, "harvest.empty"): "Şu an hasat edilecek kâr yok.",
    (LZ_DICT, "market.harvest.confirm/p/other"):
        "%1$@ pozisyon hasat edilecek, kâr %2$@. Ücret: %3$@ GOLD. Devam edilsin mi?",
}
BEKLENEN_113_EN: dict[tuple[str, str], str] = {(LZ_EN, "market.harvest.cta.busy"): "Harvesting…"}
ILAN_YASAK = re.compile(r"(?i)ilan ver|İLAN VER|satışa çıkar|SATIŞA ÇIKAR|merchant'?[a-zçğıöşü]")
HASAT_ANAHTAR = re.compile(r"^(?:market\.harvest\..+|harvest\.title|harvest\.empty)$")
HASAT_YASAK = re.compile(r"(?i)topla|TOPLA|kazanç|KAZANÇ|(?<![^\W\d_])[Kk]ar(?:lar|ları|ı|ın)?(?![^\W\d_])"
                         r"|real[iİı]z|kapat|KAPAT|gerçekleş|GERÇEKLEŞ")

# S1 — Swift literal TR (iOS Blok 339 · onay 46 D-3).
APP = KOK / "CryptoHighway"
COACH = "CryptoHighway/Components/Tutorial/CoachmarkEngine.swift"
TOS = "CryptoHighway/NewComponents/Sheets/TermsOfUseSheet.swift"
TR_HARF = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
TERNER_TR = re.compile(r'(?:\bisTR|==\s*\.tr)\s*\?\s*$')
TAKAS = re.compile(r"[Tt]akas|TAKAS")
_HUKUK = "hukuki metin — Reader (CLAUDE.md: hukuki metin Reader'da kalır)"
# (dosya, kural, alıntı) → gerekçe. Alıntı o dosyanın o kurala değen bir TR literalinde durmalı.
# iOS Blok 477 (Server 476 · onay 121 B7/B12/B13/B15): 17+ «sanal parayla işlem», §8 «(gerçek dünya işlemi)»,
# feragat «Gerçek işlem» / «gerçek dünya işlem sonucu» → beş istisna kalktı; «ticaret»e dönerse T2/TD 🔴.
SWIFT_ISTISNA: dict[tuple[str, str, str], str] = {
    # Blok 480: gövde Server TERMS_TR'ye bayt bayt eşitlendi (kosullar_esitlik_480_guard) → eski dört istisna
    # (item'lar · Itemler · trade işlemi · gerçekleşen) kalktı. Aşağıdaki üçü Server baytıdır (onay 121).
    (TOS, "H1", "sonuçlanma tamamen Uygulama içinde gerçekleşir"):
        _HUKUK + "; Server TERMS_TR §3 Pazar maddesi baytı (onay 121 · 482 «Pazar»), rol «yer almak», realize değil",
    (TOS, "TK", "Uygulama dışında satılamaz veya takas edilemez"):
        _HUKUK + "; Server TERMS_TR §4 baytı, «takas» burada barter (eşya karşılığı eşya)",
    (TOS, "TK", "satmaya veya takas etmeye çalışmak"):
        _HUKUK + "; Server TERMS_TR §8 baytı, «takas» burada barter (gerçek dünya işlemi yasağı)",
}
# iOS Blok 339: değişen 10 coachmark alanı (KARAR 94 · 103 b/d/e · 104 c · 110 b). Onay 47'de 9'u ONAY
# (aşağıda `ONAY47`e katılır; defterden çıktı, ters kural); `wallet.barbell` gövdesi DÜZELT → `DUZELT47`.
SWIFT_339: dict[tuple[str, str], str] = {
    (COACH, "CoachmarkText.tr[terminal.pair].body"):
        "Hangi oyun içi eşya çiftini alıp satacağını seçmek için buraya dokun.",
    (COACH, "CoachmarkText.tr[terminal.items].title"): "İşlemin",
    (COACH, "CoachmarkText.tr[terminal.store].body"): "Sanal eşyalara ve oyuncu pazarına buradan göz at.",
    (COACH, "CoachmarkText.tr[pro.chart].body"):
        "Fiyat, zaman aralıkları ve mum grafiği. Canlı veri Binance'ten — sanal para, gerçek işlem yok.",
    (COACH, "CoachmarkText.tr[pro.action].title"): "Action — Kapat",
    (COACH, "CoachmarkText.tr[pro.action].body"):
        "Ortadaki Action butonu tüm açık pozisyonlarını güncel fiyattan kapatır.",
    (COACH, "CoachmarkText.tr[streak.drop].title"): "Düşüş Bonusu",
    (COACH, "CoachmarkText.tr[streak.drop].body"):
        "Streak, Omegatsu içinde komboyu daha hızlı büyütür — düşüş oranlarını yükselten şey kombodur.",
    (COACH, "CoachmarkText.tr[equip.hero].body"):
        "Kaldıracın = klavye seviyesi + 1 — seviye 0 seni 1x ile başlatır. Oyun içi işlem, yalnızca sanal para.",
}

# iOS Blok 382 (DERSLER KARAR 118 b · d · f + 99; orkestra 571a6c0f): dört onaylı satırın sözü 118'le değişti.
# Çapa yeni bayta taşınır; yeni bayt `soz382_onaysiz_tr.txt` defterinde (soz_382_guard H3) onay 82'yi bekler.
DEVIR_382: dict[tuple[str, str], str] = {
    (LZ, "guide.forge.i4"): "Copy Scroll, Standard'da +9'a kadar feda eşyasının yerine geçer; Paragon geçişi ve üstü gerçek feda ister.",
    (LZ, "guide.subs.i3"): "Pro: girişte tüm taban ve işlev eşyaları Paragon +0 + iki Master — ikinci ay Standard'a döner",
    (COACH, "CoachmarkText.tr[pro.action].body"): "Ortadaki Action düğmesi tüm açık pozisyonlarını güncel fiyattan kapatır.",
    (COACH, "CoachmarkText.tr[streak.drop].title"): "Düşüş Artışı",
}
for _k, _v in DEVIR_382.items():
    for _s in (BEKLENEN_344, SWIFT_339):
        if _k in _s:
            _s[_k] = _v

# iOS Blok 395 (DERSLER KARAR 120 a · b; orkestra 571a6c0f): iki satırın sözü 120'yle değişti (scroll iki motor ·
# equipment = teçhizat). Çapa yeni bayta taşınır; yeni bayt `soz395_onaysiz_tr.txt` defterinde (soz_395_guard S5)
# onay 88'i bekler. ONAY46'nın ters kuralı (deftere dönme) aynen.
DEVIR_395: dict[tuple[str, str], str] = {
    (LZ, "guide.forge.i4"): "Copy Scroll feda eşyasının yerine geçer: klavyede ve Quantum Reforge Master'ında her adımda; teçhizatta yalnız Standard'da +9'a kadar — Paragon geçişi ve üstü gerçek feda ister.",
    (LZ, "subs.basic.fp2"): "Reforge'a hazır 1 taban teçhizat",
}
for _k, _v in DEVIR_395.items():
    for _s in (BEKLENEN_344, SWIFT_339, ONAY46):
        if _k in _s:
            _s[_k] = _v

# iOS Blok 427 (DERSLER KARAR 123 S1; orkestra 571a6c0f): ekisiz tier → kademe (59 c). Çapa yeni bayta taşınır;
# yeni bayt `ek391_onaysiz_tr.txt` defterinde (ek_391_guard Y5 · Y7) onay 94'ü bekler. ONAY46'nın ters kuralı aynen.
DEVIR_427: dict[tuple[str, str], str] = {
    (LZ, "cryptoEquip.intro"): "Pro işlem üstünlüğünü büyütmek için CryptoMarket eşyalarını kuşan. Kademe rengi ve reforge seviyesi gücü belirler.",
}
for _k, _v in DEVIR_427.items():
    for _s in (BEKLENEN_344, SWIFT_339, ONAY46):
        if _k in _s:
            _s[_k] = _v

# X60-550 d (Onay 252, KARAR 121 c + 136 ad ailesi): «reforge seviyesi» → «Reforge seviyesi» (ad tamlaması tek
# yazım). Çapa yeni bayta taşınır; ONAY46 ve DEVIR_427 tarihçe olarak kalır, aynı döngüyle üstlerine yazılır.
DEVIR_550D: dict[tuple[str, str], str] = {
    (LZ, "cryptoEquip.intro"): "Pro işlem üstünlüğünü büyütmek için CryptoMarket eşyalarını kuşan. Kademe rengi ve Reforge seviyesi gücü belirler.",
}
for _k, _v in DEVIR_550D.items():
    for _s in (BEKLENEN_344, SWIFT_339, ONAY46):
        if _k in _s:
            _s[_k] = _v

# iOS Blok 489 (DERSLER KARAR 78 c; orkestra ffeacdcc): «oyuncu pazarı» → «pazar». Çapa yeni bayta taşınır;
# yeni bayt `pazar489_onaysiz_tr.txt` defterinde (tr_pazar_yatirilan_guard P6) onay 142'yi bekler. Ters kural aynen.
DEVIR_489: dict[tuple[str, str], str] = {
    (COACH, "CoachmarkText.tr[terminal.store].body"): "Sanal eşyalara ve pazara buradan göz at.",
}
for _k, _v in DEVIR_489.items():
    for _s in (BEKLENEN_344, SWIFT_339, ONAY46):
        if _k in _s:
            _s[_k] = _v

# Onay 47 (DENETIM-TR-ONAY-47-2026-10-15 §A/§L, başka göz; KARAR 81 c): 17/18 ONAY — `terminal.realizeAll`
# (DUZELT46) · koçmark 9 alan (SWIFT_339) · KARAR 113 7 satır (BEKLENEN_113'ün defterdeki 7'si). Ters kural:
# deftere dönerse ya da değer saparsa 🔴. Kümeye `main()` başında birleşir (sözlükler aşağıda tanımlı).
ONAY47_ANAHTAR_113 = ("silkroad.merchant.open", "empty.market.cta.list", "market.harvest.cta.busy",
                      "market.harvest.title", "harvest.title", "harvest.empty", "market.harvest.confirm/p/other")
# Onay 47 §B: `wallet.barbell` «Varsayılan kapalı» motorun tersi (Server `schema.prisma` strategyMode
# @default(BARBELL) → yeni oyuncuda Barbell AÇIK). Yeni metin onay 49'da ONAY (defterden çıktı, ONAY49); TR «Varsayılan kapalı» ve EN
# "Off by default" koçmark literallerinde 0 (orkestra EN hükmü).
DUZELT47: dict[tuple[str, str], str] = {
    (COACH, "CoachmarkText.tr[wallet.barbell].body"): "Oyun içi Pro işlemi açmak için Barbell'i aç.",
}
BARBELL_YANLIS = re.compile(r"(?i)varsayılan kapalı|VARSAYILAN KAPALI|off by default")
# Blok 345: DUZELT47'nin dayanağı Server'da ölçülür — `prisma/schema.prisma` strategyMode varsayılanı BARBELL
# değilse (ya da okunamazsa) çapa bayat 🔴 (koçmark cümlesi motorla yeniden karşılaştırılmalı).
SCHEMA = "prisma/schema.prisma"
BARBELL_VARSAYILAN = re.compile(r"^\s*strategyMode\s+StrategyMode\??\s+@default\((\w+)\)", re.M)

# E2 · T2 (onay 44 §L): TR değerde «Equipment» 0 · "trading" rolünde «ticaret/Trading» 0.
EQUIPMENT = re.compile(r"(?i)(?<![a-z0-9_])equipment(?![a-z0-9_])")
TICARET = re.compile(r"(?i)(?<![a-zçğıöşü0-9_])(?:ticaret|tİcaret|trading)", re.UNICODE)
# Blok 342 (KARAR 113 a): `silkroad.merchant.open` istisnası kalktı — ilan rolünde «ticaret» 0.
TICARET_ISTISNA: dict[tuple[str, str], str] = {}

# Onay 39'un 3 DÜZELT satırı (§B) — onay 43'te (DENETIM-TR-ONAY-43-IOS-RN-2026-10-15 §A)
# 3/3 ONAY: defterden çıktı. Ters kural: deftere dönerse ya da değer §A metninden saparsa 🔴.
ONAY43: dict[tuple[str, str], str] = {
    (LZ, "equip.empty.reason.keyboard"):
        "Klavyeyi LFA düşüşlerinden ya da pazardan kazan, sonra burada kuşanıp işlem yap.",
    (LZ, "The market is not open. Items come from drops — free, for everyone, right now."):
        "Pazar açık değil. Eşyalar düşüşlerden gelir — ücretsiz, herkese, şu anda.",
    (LZ, "empty.wallet.items.body"):
        "Düşüş kazanmak için LFA oyna — nadir kombo, nadir eşya.",
}

# A2 · unvan: EN = TR özel ad (Tally sigil adı), «kapı» istemez.
GATE_ISTISNA = {("CryptoHighway/Localization/tr.lproj/Tally.strings", "tally.sigil.the-gate.name")}

GUN = "src/content/gun-defteri/gun-defteri.icerik.ts"
CIPLAK = "src/content/ciplak-zincir/ciplak-zincir.yuzey.ts"
# İ1 · (göreli yol, anahtar/JSON yolu) → Server kaynağı. Boşaltmak serbest; eklemek karar.
# Server dilimi gerekir (Blok 319 raporu: «Server sonrası ayna»); Server düzeltince İ2 kırmızı yanar.
# Birleşim 1022 (iOS 1022-I): Server 318 kökte indi, ayna Server baytına çekildi → altı istisna kapandı.
ISTISNA: dict[tuple[str, str], str] = {}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
TR_ALAN = re.compile(r"(^tr[A-Z])|(^TR$)|(_TR(_|$))")
EN_ALAN = re.compile(r"(^en[A-Z])|(^EN$)|(_EN(_|$))")
TS_BITISIK = re.compile(r"['\"`]\s*\+\s*\n\s*['\"`]")

DROP = re.compile(r"(?i)(?<![a-z0-9_.-])drop")
GATE_AD = re.compile(r"\b(?:gate|Gate|GATE)\b")
GATE_YASAK = re.compile(r"[Kk]ilit|KİLİT|[Gg]eçi[dt]|GEÇİ[DT]|[Kk]ontrol(?!\s+et)|KONTROL(?!\s+ET)")
KAPI = re.compile(r"kapı|Kapı|KAPI")
PNL_YASAK = re.compile(r"[Gg]erçekleşm\w*\s+P[Nn]L|GERÇEKLEŞM\w*\s+PNL|(?i:\b(?:un)?realized\b)|realize ed")
SON_BILINEN = re.compile(r"(?i)son bilinen")
# E1 · G1 — iOS Blok 333 (KARAR 94 eşya · KARAR 58 c TP/SL).
# Blok 344 eki (RN 343 ölçümü): eski desen `item(?![a-z0-9_])` kesmesiz ekli biçimi («itemlar» · «Itemları» ·
# «itemın») KAÇIRIYORDU — yalnız «item'lar» (kesmeli) ve yalın «item» yakalanıyordu. Yeni desen söz başında
# «item» ile başlayan her biçimi yakalar (İ dahil); dünya adı ve doktrin notasyonu «ItemTerminal» düşülür.
ITEM = re.compile(r"(?i)(?<![a-z0-9_])[iİ]tem")
ITEM_DUNYA = re.compile(r"Item Terminal|ITEM TERMINAL|ItemTerminal")   # dünya adı (KARAR 94) + doktrin notasyonu
TPSL = re.compile(r"(?i)\btake[\s-]*profit\b|\bstop[\s-]*loss\b")
# H1 — iOS Blok 336: TR «gerçekleş» adıyla (rol, gerekçe). Başka roller kalır.
GERCEKLES = re.compile(r"gerçekleş|Gerçekleş|GERÇEKLEŞ")
H1_ROL: dict[tuple[str, str], str] = {
    (LZ, "trade.locked.limitOnBuy"): "emir dolumu (EN fill) — orkestra 336 adıyla",
    (LZ, "market.filledAt"): "emir dolumu (EN filled) — orkestra 336 adıyla",
    (LZ, "We are currently performing scheduled maintenance to improve our platform. "
         "We are apologize for the inconvenience and will be back shortly."):
        "EN perform (bakım) — realize rolü değil",
    (LZ, "errors.http.forbidden"): "EN perform this action — realize rolü değil",
    ("CryptoHighway/Localization/tr.lproj/SKBtcFall.strings", "btcfall.void.ledger"):
        "EN could not have happened — realize rolü değil",
}
# Server aynası bekleyen satırlar (sk.m3.piyasa.board.bos · sk.pro.tus.realizeAll) Blok 336'da
# Server 241 baytına indi; ölçüleri `ayna.py` › SERVER_ONCE'da (Server inince kendiliğinden kırmızı).
H1_SERVER: dict[tuple[str, str], tuple[str, str]] = {}

BEKLENEN_333: dict[tuple[str, str], str] = {
    (LZ, "Take Profit"): "Kâr Al",
    (LZ, "Stop Loss"): "Zarar Durdur",
    (LZ, "sk.cip.item.terminal"): "ITEM TERMINAL",
    (LZ, "menu.row.itemTerminal"): "Item Terminal",
}
DOJO_DUZ = re.compile(r"\b(?:[Dd]ojo|DOJO)\b")
DOJO_KESMESIZ = re.compile(r"[Dd]ōjō(?=[a-zçğıöşü])|DŌJŌ(?=[A-ZÇĞİÖŞÜ])")


def coz(v: str) -> str:
    return v.replace('\\"', '"').replace("\\n", "\n").replace("\\\\", "\\")


def tablo(yol: pathlib.Path) -> list[tuple[str, str]]:
    cikti = []
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            cikti.append((coz(m.group(1)), coz(m.group(2))))
    return cikti


def json_alan(o, yol: list, rx: re.Pattern, cikti: list) -> None:
    if isinstance(o, dict):
        for k, v in o.items():
            if isinstance(v, str) and rx.search(k):
                cikti.append(("/".join(map(str, yol + [k])), v))
            else:
                json_alan(v, yol + [k], rx, cikti)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            # Kimlikli nesne listesi: yol okunur olsun (`metinler/<id>/TR`); yoksa sıra numarası.
            ad = v.get("id") if isinstance(v, dict) and isinstance(v.get("id"), str) else i
            json_alan(v, yol + [ad], rx, cikti)


def literal(metin: str, s: str) -> bool:
    """`s` Server kaynağında TAM bir dize literali olarak duruyor mu (alt dize yetmez)."""
    t = ("'", '"', "`")
    adaylar = {s, s.replace("'", "\\'")}
    return any(a + x + b in metin for x in adaylar for a in t for b in t)


def topla(dil: str, bulgu: list[str]) -> tuple[list[tuple[str, str, str]], dict[str, int]]:
    """(göreli yol, anahtar, değer) — tablo + stringsdict + ContentPacks tablo + JSON alanı."""
    degerler: list[tuple[str, str, str]] = []
    sayac = {"tablo": 0, "dict": 0, "paket": 0, "json": 0}
    for p in sorted(LOC.glob(f"{dil}.lproj/*.strings")):
        sayac["tablo"] += 1
        degerler += [(str(p.relative_to(KOK)), a, v) for a, v in tablo(p)]
    for p in sorted(LOC.glob(f"{dil}.lproj/*.stringsdict")):
        sayac["dict"] += 1
        for i, v in enumerate(DICT_DEGER.findall(p.read_text(encoding="utf-8"))):
            degerler.append((str(p.relative_to(KOK)), f"<string #{i}>", v))
    for p in sorted({q for q in PAKET.rglob(f"*.{dil}.strings*") if q.is_file()}):
        sayac["paket"] += 1
        degerler += [(str(p.relative_to(KOK)), a, v) for a, v in tablo(p)]
    rx = TR_ALAN if dil == "tr" else EN_ALAN
    for p in sorted(q for q in PAKET.rglob("*-icerik*.json") if q.is_file()):
        try:
            veri = json.loads(p.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            bulgu.append(f"V1 {p.relative_to(KOK)} JSON okunamadı ({e}) — ölçülemedi")
            continue
        alanlar: list = []
        json_alan(veri, [], rx, alanlar)
        sayac["json"] += len(alanlar)
        degerler += [(str(p.relative_to(KOK)), a, v) for a, v in alanlar]
    return degerler, sayac


def defter_oku(bulgu: list[str]) -> list[tuple[str, str, str]]:
    if not DEFTER.is_file():
        bulgu.append(f"K1 DEFTER YOK: {DEFTER.relative_to(KOK)} (KARAR 81: yeni TR satırlar onaysız deftere)")
        return []
    satirlar = []
    for n, s in enumerate(DEFTER.read_text(encoding="utf-8").splitlines(), 1):
        if not s.strip() or s.startswith("#"):
            continue
        parca = s.split("\t")
        if len(parca) != 3:
            bulgu.append(f"K1 DEFTER satır {n} biçimi bozuk (tablo<TAB>anahtar<TAB>değer)")
            continue
        satirlar.append((parca[0], coz(parca[1]), coz(parca[2])))
    return satirlar


_KACIS = {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'", "0": "\0"}


def swift_literaller(metin: str) -> list[tuple[int, int, str]]:
    """(satır, başlangıç ofseti, değer) — `//` ve iç içe `/* */` yorumları atlanır; `"…"`, üç tırnaklı çok satırlı
    ve ham `#"…"#` dizeler okunur; `\(…)` interpolasyonu «⟨⟩» yer tutucusu olur (değişken adı söz sayılmaz)."""
    cikti: list[tuple[int, int, str]] = []
    i, n, satir = 0, len(metin), 1
    while i < n:
        c = metin[i]
        if metin.startswith("//", i):
            j = metin.find("\n", i)
            i = n if j < 0 else j
            continue
        if metin.startswith("/*", i):
            d, j = 1, i + 2
            while j < n and d:
                if metin.startswith("/*", j):
                    d, j = d + 1, j + 2
                elif metin.startswith("*/", j):
                    d, j = d - 1, j + 2
                else:
                    j += 1
            satir += metin.count("\n", i, j)
            i = j
            continue
        if c == '"' or metin.startswith('#"', i):
            ham = c == "#"
            bas = i + 1 if ham else i
            uc = '"""' if metin.startswith('"""', bas) else '"'
            kapa = uc + ("#" if ham else "")
            j = bas + len(uc)
            parca: list[str] = []
            while j < n:
                if metin.startswith(kapa, j):
                    j += len(kapa)
                    break
                ch = metin[j]
                if ch == "\\" and not ham:
                    if metin.startswith("\\(", j):
                        d, k = 1, j + 2
                        while k < n and d:
                            if metin[k] == "(":
                                d += 1
                            elif metin[k] == ")":
                                d -= 1
                            elif metin[k] == '"':
                                k += 1
                                while k < n and metin[k] != '"':
                                    k += 2 if metin[k] == "\\" else 1
                            k += 1
                        parca.append("⟨⟩")
                        j = k
                        continue
                    nx = metin[j + 1] if j + 1 < n else ""
                    parca.append(_KACIS.get(nx, "\\" + nx))
                    j += 2
                    continue
                if uc == '"' and ch == "\n":
                    break
                parca.append(ch)
                j += 1
            cikti.append((satir, i, "".join(parca)))
            satir += metin.count("\n", i, j)
            i = j
            continue
        if c == "\n":
            satir += 1
        i += 1
    return cikti


COACH_GIRIS = re.compile(r'^\s*"([^"\\]+)"\s*:\s*\(')


def swift_tr(bulgu: list[str]) -> tuple[list[tuple[str, str, str]], dict[str, int]]:
    """(göreli yol, anahtar, değer) — S1 kapsamı (a) coachmark sözlüğü · (b) isTR üçlüsü · (c) TR harfli."""
    degerler: list[tuple[str, str, str]] = []
    sayac = {"dosya": 0, "coach": 0, "terner": 0, "harf": 0}
    coach_bulundu = False
    for p in sorted(APP.rglob("*.swift")):
        ad = str(p.relative_to(KOK))
        metin = p.read_text(encoding="utf-8")
        sayac["dosya"] += 1
        satirlar = metin.split("\n")
        coach_aralik: tuple[int, int] = (0, 0)
        coach_anahtar: dict[int, str] = {}
        if ad == COACH:
            m = re.search(r"enum CoachmarkText\s*\{\s*static let tr:[^=]*=\s*\[", metin)
            if m:
                coach_bulundu = True
                bas = metin.count("\n", 0, m.end()) + 1
                son = bas
                while son < len(satirlar) and not re.match(r"^\s*\]\s*$", satirlar[son - 1]):
                    son += 1
                coach_aralik = (bas, son)
                for s in range(bas, son):
                    g = COACH_GIRIS.match(satirlar[s - 1])
                    if g:
                        coach_anahtar[s] = g.group(1)
        coach_satir: dict[int, list[tuple[int, str]]] = {}
        for s, ofs, v in swift_literaller(metin):
            if coach_aralik[0] <= s < coach_aralik[1] and s in coach_anahtar:
                coach_satir.setdefault(s, []).append((ofs, v))
                continue
            once = metin[max(0, ofs - 40):ofs]
            if TERNER_TR.search(once):
                sayac["terner"] += 1
                degerler.append((ad, f"L{s} isTR", v))
            elif TR_HARF.search(v):
                sayac["harf"] += 1
                degerler.append((ad, f"L{s}", v))
        for s, lits in sorted(coach_satir.items()):
            anchor = coach_anahtar[s]
            lits = [v for _, v in lits]
            if lits[0] == anchor:
                lits = lits[1:]
            satir_metni = satirlar[s - 1]
            baslik_literal = re.match(r'^\s*"[^"]+"\s*:\s*\(\s*"', satir_metni) is not None
            alanlar = (["title", "body"] if baslik_literal else ["body"])
            if not baslik_literal:
                lits = lits[-1:]   # başlık `AppLocale.t("…")` (tablo anahtarı, söz değil) — gövde son literal
            if len(lits) != len(alanlar):
                bulgu.append(f"S1 {ad} satır {s} coachmark girişi okunamadı ({len(lits)} literal) — ölçülemedi")
                continue
            for alan, v in zip(alanlar, lits):
                sayac["coach"] += 1
                degerler.append((ad, f"CoachmarkText.tr[{anchor}].{alan}", v))
    if not coach_bulundu:
        bulgu.append(f"S1 {COACH} › CoachmarkText.tr sözlüğü bulunamadı — ölçülemedi")
    return degerler, sayac


def main() -> int:
    bulgu: list[str] = []
    tr, tr_sayac = topla("tr", bulgu)
    en, en_sayac = topla("en", bulgu)
    tr_harita = {(ad, a): v for ad, a, v in tr}
    en_harita = {(ad, a): v for ad, a, v in en}

    # A1 · C1 · D1 · F1 çapaları
    for (ad, a), bek in BEKLENEN_TR.items():
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA TR {a} «{(v or '—')[:60]}» ≠ «{bek}» (KARAR 110)")
    for (ad, a), bek in BEKLENEN_EN.items():
        v = en_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA EN {a} «{(v or '—')[:60]}» ≠ «{bek}» (KARAR 110 f)")

    for (ad, a), bek in BEKLENEN_333.items():
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA 333 TR {a} «{(v or '—')[:60]}» ≠ «{bek}» (KARAR 94 / 58 c)")

    # A2 · gate rolü
    gate_n = 0
    for ad, a, ven in en:
        if not ad.endswith(".strings") or "/en.lproj/" not in ad or not GATE_AD.search(ven):
            continue
        gate_n += 1
        tad = ad.replace("/en.lproj/", "/tr.lproj/")
        vtr = tr_harita.get((tad, a))
        if vtr is None or (tad, a) in GATE_ISTISNA:
            continue
        if not KAPI.search(vtr) or GATE_YASAK.search(vtr):
            bulgu.append(f"A2 {tad.rsplit('/', 1)[-1]} {a[:50]} «{vtr[:60]}» gate = «kapı» (KARAR 110 a)")

    # B1 · C1 · D1 · F1 (TR) + İ1
    goruldu: dict[tuple[str, str], str] = {}
    r1_gorulen: set[tuple[str, str]] = set()
    tk_gorulen: set[tuple[str, str]] = set()
    td_gorulen: dict[tuple[str, str], str] = {}
    for ad, a, v in tr:
        if DROP.search(v):
            if (ad, a) in ISTISNA:
                goruldu[(ad, a)] = v
            else:
                bulgu.append(f"B1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» drop → düşüş (KARAR 110 b)")
        if PNL_YASAK.search(v):
            bulgu.append(f"C1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» → Açık / Sonuçlanmış PnL (KARAR 110 c)")
        if ITEM.search(ITEM_DUNYA.sub("", v)):
            bulgu.append(f"E1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» item → eşya (KARAR 94)")
        if EQUIPMENT.search(v):
            bulgu.append(f"E2 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» Equipment → eşya (onay 44, KARAR 57)")
        if TICARET.search(v) and (ad, a) not in TICARET_ISTISNA:
            bulgu.append(f"T2 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» trading → işlem (KARAR 103 d/f)")
        if ILAN_YASAK.search(v):
            bulgu.append(f"M1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» ilan rolü: «İlan Aç» · «Listele» (KARAR 113 a)")
        if ad == LZ and HASAT_ANAHTAR.match(a) and HASAT_YASAK.search(v):
            bulgu.append(f"HV {a[:50]} «{v[:60]}» harvest = «hasat» · «kâr» (KARAR 113 b)")
        if TAKAS.search(v):
            if (ad, a) in TK_DEVIR or (ad, a) in TK_KARAR_BEKLER:
                tk_gorulen.add((ad, a))
            elif not (ad == LZ and TK_BARTER_ONEK.match(a)):
                bulgu.append(f"TK {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» barter dışı takas 0 (KARAR 103 e)")
        if TRADE.search(BICIM_DEGISKENI.sub("", v)):
            if (ad, a) in TD_SERVER:
                td_gorulen[(ad, a)] = v
            else:
                bulgu.append(f"TD {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» trade → işlem (KARAR 103 a)")
        if REALIZ.search(v):
            if (ad, a) in R1_ISTISNA:
                r1_gorulen.add((ad, a))
            else:
                bulgu.append(f"R1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» realize → «kapat» (KARAR 104 c)")
        if TPSL.search(v):
            bulgu.append(f"G1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» → Kâr Al / Zarar Durdur (KARAR 58 c)")
        if SON_BILINEN.search(v):
            bulgu.append(f"D1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» → «son görülen» (KARAR 110 d)")
        if DOJO_DUZ.search(v) or DOJO_KESMESIZ.search(v):
            bulgu.append(f"F1 TR {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» → dōjō, ek düz kesmeyle (KARAR 110 f)")
    for (ad, a) in sorted((set(TK_DEVIR) | set(TK_KARAR_BEKLER)) - tk_gorulen):
        bulgu.append(f"TK istisna bayat: {a[:60]} artık «takas» taşımıyor — istisnayı sil")
    for (ad, a) in sorted(set(R1_ISTISNA) - r1_gorulen):
        bulgu.append(f"R1 istisna bayat: {a[:60]} artık «realiz» taşımıyor — istisnayı sil")
    for ad, a, v in en:
        if DOJO_DUZ.search(v):
            bulgu.append(f"F1 EN {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» → dōjō/DŌJŌ (KARAR 110 f)")

    # H1 · gerçekleş (iOS Blok 336)
    sunucu = ortak_kok("ev")
    h1_gorulen: set[tuple[str, str]] = set()
    for ad, a, v in tr:
        if not GERCEKLES.search(v):
            continue
        if (ad, a) in H1_ROL or (ad, a) in H1_SERVER:
            h1_gorulen.add((ad, a))
            continue
        bulgu.append(f"H1 {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» gerçekleş → realize = kapat / sonuçlanmış "
                     "(KARAR 104 / 110 c); başka rolse H1_ROL'a adıyla")
    for (ad, a) in sorted((set(H1_ROL) | set(H1_SERVER)) - h1_gorulen):
        bulgu.append(f"H1 istisna bayat: {a[:60]} artık «gerçekleş» taşımıyor — istisnayı sil")
    for (ad, a), (grup, anahtar) in sorted(H1_SERVER.items()):
        yol = sunucu / "src" / "content" / "sk" / "i18n" / "tr" / grup
        try:
            sv = json.loads(yol.read_text(encoding="utf-8")).get(anahtar)
        except (OSError, json.JSONDecodeError):
            sv = None
        if sv is None:
            bulgu.append(f"H1 Server {grup} › {anahtar} okunamadı ({sunucu.name}) — ölçülemedi, temiz DEĞİL")
        elif not GERCEKLES.search(sv):
            bulgu.append(f"H1 SERVER DİLİMİ İNDİ: {a} — Server {grup} «{sv[:50]}» yazıyor; "
                         "`ayna.py --i18n` koş, istisnayı sil")

    # TD · Server aynası istisnası (Blok 347)
    for (ad, a), (grup, anahtar) in sorted(TD_SERVER.items()):
        if (ad, a) not in td_gorulen:
            bulgu.append(f"TD istisna bayat: {a} artık «trade» taşımıyor — istisnayı sil (Server aynası mı indi?)")
            continue
        yol = sunucu / "src" / "content" / "sk" / "i18n" / "tr" / grup
        try:
            sv = json.loads(yol.read_text(encoding="utf-8")).get(anahtar)
        except (OSError, json.JSONDecodeError):
            sv = None
        if sv is None:
            bulgu.append(f"TD Server {grup} › {anahtar} okunamadı ({sunucu.name}) — ölçülemedi, temiz DEĞİL")
        elif not TRADE.search(sv):
            bulgu.append(f"TD SERVER DİLİMİ İNDİ: {a} — Server {grup} «{sv[:40]}» yazıyor; "
                         "`ayna.py --i18n` koş, istisnayı sil")
        elif sv != td_gorulen[(ad, a)]:
            bulgu.append(f"TD AYRIŞMA: {a} iOS «{td_gorulen[(ad, a)][:40]}» ≠ Server {grup} «{sv[:40]}»")

    # İ1 · İ2
    server_metin: dict[str, str | None] = {}
    for (ad, a), kaynak in ISTISNA.items():
        if (ad, a) not in goruldu:
            bulgu.append(f"İ1 İSTİSNA BAYAT: {ad} {a} artık «drop» taşımıyor — istisnayı sil")
            continue
        if kaynak not in server_metin:
            yol = sunucu / kaynak
            server_metin[kaynak] = TS_BITISIK.sub("", yol.read_text(encoding="utf-8")) if yol.is_file() else None
        metin = server_metin[kaynak]
        v = goruldu[(ad, a)]
        if metin is None:
            bulgu.append(f"İ2 Server {kaynak} okunamadı ({sunucu.name}) — istisna ölçülemedi, temiz DEĞİL")
        elif literal(metin, v):
            pass  # Server'da da «drop» — geçici istisna geçerli (Server dilimi gerekir)
        elif DROP.sub("düşüş", v) != v and any(literal(metin, DROP.sub(y, v)) for y in ("düşüş", "Düşüş")):
            bulgu.append(f"İ2 SERVER DİLİMİ İNDİ: {ad} {a} — Server {kaynak} «düşüş» yazıyor; "
                         "iOS aynasını yeniden üret ve istisnayı sil")
        else:
            bulgu.append(f"İ2 AYRIŞMA: {ad} {a} «{v[:50]}» Server {kaynak} içinde TAM literal değil")

    # M1 · HV çapaları (iOS Blok 342 · KARAR 113)
    import plistlib
    try:
        sd = plistlib.loads((KOK / LZ_DICT).read_bytes())
        tr_harita[(LZ_DICT, "market.harvest.confirm/p/other")] = sd["market.harvest.confirm"]["p"]["other"]
        tr_harita[(LZ_DICT, "identity.piecesHeld/p/other")] = sd["identity.piecesHeld"]["p"]["other"]
    except (OSError, KeyError, TypeError, plistlib.InvalidFileException) as e:
        bulgu.append(f"HV {LZ_DICT} › market.harvest.confirm okunamadı ({e!r}) — ölçülemedi")
    for (ad, a), bek in BEKLENEN_113.items():
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA 113 TR {a} «{(v or '—')[:60]}» ≠ «{bek}» (KARAR 113)")
        elif a.startswith("market.harvest.confirm") and HASAT_YASAK.search(v):
            bulgu.append(f"HV {a} «{v[:60]}» harvest = «hasat» · «kâr» (KARAR 113 b)")
    for (ad, a), bek in BEKLENEN_344.items():
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA 344 TR {a[:50]} «{(v or '—')[:60]}» ≠ «{bek[:60]}» (KARAR 103 e / 94)")
    for (ad, a), bek in BEKLENEN_347.items():
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA 347 TR {a[:50]} «{(v or '—')[:60]}» ≠ «{bek[:60]}» (KARAR 103 a/d)")
    for (ad, a), bek in BEKLENEN_113_EN.items():
        v = en_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA 113 EN {a} «{(v or '—')[:60]}» ≠ «{bek}» (KARAR 113 b d)")
    om = (KOK / OPEN_MERCHANT).read_text(encoding="utf-8") if (KOK / OPEN_MERCHANT).is_file() else ""
    if not om:
        bulgu.append(f"M1 {OPEN_MERCHANT} okunamadı — ölçülemedi")
    elif 'Text("Cancel")' in om or 'AppLocale.t("common.cancel")' not in om:
        bulgu.append(f"M1 {OPEN_MERCHANT.rsplit('/', 1)[-1]} sol düğme EN literal `Text(\"Cancel\")` → "
                     "`AppLocale.t(\"common.cancel\")` (TR «İptal»; KARAR 113 §L)")

    # CT1 · ad ≠ eylem (Blok 347, KARAR 103 d)
    for yol, iz, neden in CT1_KOD:
        kod = (KOK / yol).read_text(encoding="utf-8") if (KOK / yol).is_file() else ""
        if kod.count(iz) != 1:
            bulgu.append(f"CT1 {yol.rsplit('/', 1)[-1]} {neden}: `{iz}` {kod.count(iz)} kez (1 olmalı)")
    for yol, iz, neden in CT1_YASAK:
        kod = (KOK / yol).read_text(encoding="utf-8") if (KOK / yol).is_file() else ""
        if iz in kod:
            bulgu.append(f"CT1 {yol.rsplit('/', 1)[-1]} {neden}: `{iz}` var (KARAR 103 d)")
    for (ad, a), bek in CT1_EN.items():
        if en_harita.get((ad, a)) != bek:
            bulgu.append(f"CT1 EN {a} «{(en_harita.get((ad, a)) or '—')[:40]}» ≠ «{bek}»")

    # S1 · Swift literal TR (iOS Blok 339)
    sw, sw_sayac = swift_tr(bulgu)
    s1_kural = (("E1", lambda v: ITEM.search(ITEM_DUNYA.sub("", v)), "item → eşya (KARAR 94)"),
                ("E2", EQUIPMENT.search, "Equipment → eşya (KARAR 57)"),
                ("T2", TICARET.search, "ticaret/trading → işlem (KARAR 103 a/d/f)"),
                ("H1", GERCEKLES.search, "gerçekleş → kapat / sonuçlanmış (KARAR 104 / 110 c)"),
                ("B1", DROP.search, "drop → düşüş (KARAR 110 b)"),
                ("R1", REALIZ.search, "realize → kapat (KARAR 104 c)"),
                ("TK", TAKAS.search, "barter dışı takas 0 (KARAR 103 e)"),
                ("TD", TRADE.search, "trade → işlem (KARAR 103 a)"))
    s1_istisna_gorulen: set[tuple[str, str, str]] = set()
    for ad, a, v in sw:
        for kod, ara, neden in s1_kural:
            if not ara(v):
                continue
            ist = [k for k in SWIFT_ISTISNA if k[0] == ad and k[1] == kod and k[2] in v]
            if ist:
                s1_istisna_gorulen.update(ist)
                continue
            bulgu.append(f"S1·{kod} {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» {neden}")
    for k in sorted(set(SWIFT_ISTISNA) - s1_istisna_gorulen):
        bulgu.append(f"S1 istisna bayat: {k[0].rsplit('/', 1)[-1]} {k[1]} «{k[2]}» artık isabet değil — istisnayı sil")
    sw_harita = {(ad, a): v for ad, a, v in sw if a.startswith("CoachmarkText.tr[")}
    tr_harita.update(sw_harita)

    # K1 defter
    defter = defter_oku(bulgu)
    defter_anahtar = set()
    for ad, a, v in defter:
        defter_anahtar.add((ad, a))
        guncel = tr_harita.get((ad, a))
        if guncel is None and ad.endswith(".stringsdict") and "/" in a:
            # iOS Blok 348: stringsdict satırı `<giriş>/<alt anahtar…>` yoluyla
            # (ör. `lfa.laser.status.capped/hours/other`) plist'ten bayt bayt okunur.
            try:
                dugum = plistlib.loads((KOK / ad).read_bytes())
                for parca in a.split("/"):
                    dugum = dugum[parca]
                guncel = dugum if isinstance(dugum, str) else None
            except (OSError, KeyError, TypeError, plistlib.InvalidFileException):
                guncel = None
        if guncel is None:
            bulgu.append(f"K1 DEFTER {a[:50]} {ad} içinde yok")
        elif guncel != v:
            bulgu.append(f"K1 DEFTER BAYAT {a[:50]}: defter «{v[:40]}» ≠ tablo «{guncel[:40]}»")
    for (ad, a) in sorted(ONAY39 & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 39) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a) in sorted(set(BEKLENEN_TR) - ONAY39):
        bulgu.append(f"K1 çapa {a[:50]} onay 39 kümesinde yok — çapa onaylı olmalı")
    for (ad, a) in sorted(set(ONAY43) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 43) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a), bek in sorted(ONAY43.items()):
        v = tr_harita.get((ad, a))
        if v is not None and v != bek:
            bulgu.append(f"K1 onaylı (onay 43) {a[:50]} «{v[:50]}» ≠ onaylanan «{bek[:50]}»")
    for (ad, a), bek in sorted(BEKLENEN_D3.items()):
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"K1 D-3 {a[:50]} «{(v or '—')[:50]}» ≠ RN bayt bayt «{bek[:50]}» (run = koşu)")
    for (ad, a) in sorted(ONAY44 & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 44) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a), bek in sorted(ONAY46.items()):
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"K1 onaylı (onay 46) {a[:50]} {ad.rsplit('/', 1)[-1]} «{(v or '—')[:50]}» "
                         f"≠ onaylanan «{bek[:50]}»")
        if (ad, a) in defter_anahtar:
            bulgu.append(f"K1 onaylı (onay 46) {a[:50]} {ad.rsplit('/', 1)[-1]} deftere döndü — ters kural (KARAR 81 c)")
    onay47: dict[tuple[str, str], str] = {**DUZELT46, **SWIFT_339,
                                           **{k: v for k, v in BEKLENEN_113.items() if k[1] in ONAY47_ANAHTAR_113}}
    for (ad, a), bek in sorted(onay47.items()):
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"K1 onaylı (onay 47) {a[:50]} «{(v or '—')[:50]}» ≠ onaylanan «{bek[:50]}»")
        if (ad, a) in defter_anahtar:
            bulgu.append(f"K1 onaylı (onay 47) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a), kardes in sorted(DUZELT46_KARDES.items()):
        if tr_harita.get(kardes) != tr_harita.get((ad, a)):
            bulgu.append(f"K1 {a} «{(tr_harita.get((ad, a)) or '—')[:40]}» ≠ {kardes[1]} "
                         f"«{(tr_harita.get(kardes) or '—')[:40]}» (aynı EN aynı TR, KARAR 57)")
    for (ad, a), bek in sorted(DUZELT47.items()):
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"K1 DÜZELT47 {a[:50]} «{(v or '—')[:50]}» ≠ onay 47 §B «{bek[:50]}»")
    onay49: dict[tuple[str, str], str] = {k: v for k, v in {**DUZELT47, **BEKLENEN_344}.items() if k not in ACILAN_351}
    for (ad, a) in sorted(set(onay49) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 49) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    if len(onay49) != 18 - len(ACILAN_351):
        bulgu.append(f"V1 VAKUM onay 49 onaylı {len(onay49)} ≠ 18 − yeniden açılan {len(ACILAN_351)}")
    for (ad, a) in sorted(ACILAN_351 - defter_anahtar):
        bulgu.append(f"K1 yeniden açılan (351) {a[:50]} defterde yok — yeni bayt onay bekler (KARAR 81 c)")
    for (ad, a) in sorted(set(ONAY50) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 50) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    if len(ONAY50) != 9:
        bulgu.append(f"V1 VAKUM onay 50 onaylı {len(ONAY50)} ≠ 9")
    # Onay 52: DUZELT50 dahil 7 satır onaylı → defterde olmamalı, değer bayt bayt.
    for (ad, a) in sorted(set(ONAY52) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 52) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    def onayli_deger(ad: str, a: str) -> str | None:
        if not ad.endswith(".stringsdict"):
            return tr_harita.get((ad, a))
        try:
            dugum = plistlib.loads((KOK / ad).read_bytes())
            for parca in a.split("/"):
                dugum = dugum[parca]
            return dugum if isinstance(dugum, str) else None
        except (OSError, KeyError, TypeError, plistlib.InvalidFileException):
            return None

    for (ad, a), bek in sorted(ONAY52.items()):
        v = onayli_deger(ad, a)
        if v != bek:
            bulgu.append(f"K1 onaylı (onay 52) {a[:50]} «{(v or '—')[:50]}» ≠ onaylanan «{bek[:50]}»")
    if len(ONAY52) != 7 or not DUZELT50 <= set(ONAY52):
        bulgu.append(f"V1 VAKUM onay 52 onaylı {len(ONAY52)} ≠ 7 (DUZELT50 içinde olmalı)")
    # Onay 53: 2 satır onaylı → defterde olmamalı, değer bayt bayt.
    for (ad, a) in sorted(set(ONAY53) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 53) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a), bek in sorted(ONAY53.items()):
        v = onayli_deger(ad, a)
        if v != bek:
            bulgu.append(f"K1 onaylı (onay 53) {a[:50]} «{(v or '—')[:50]}» ≠ onaylanan «{bek[:50]}»")
    if len(ONAY53) != 2:
        bulgu.append(f"V1 VAKUM onay 53 onaylı {len(ONAY53)} ≠ 2")
    # Onay 54: onay 53 §B-1'in 2 satırı onaylı → defterde olmamalı, değer bayt bayt.
    for (ad, a) in sorted(set(ONAY54) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 54) {a[:50]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a), bek in sorted(ONAY54.items()):
        v = onayli_deger(ad, a)
        if v != bek:
            bulgu.append(f"K1 onaylı (onay 54) {a[:50]} «{(v or '—')[:50]}» ≠ onaylanan «{bek[:50]}»")
    if len(ONAY54) != 2:
        bulgu.append(f"V1 VAKUM onay 54 onaylı {len(ONAY54)} ≠ 2")
    # Onay 56: Blok 351 D-1 41 · D-2 7 · Blok 353 8 onaylı → defterde olmamalı, değer §A metniyle bayt bayt.
    for (ad, a) in sorted(set(ONAY56) & defter_anahtar):
        bulgu.append(f"K1 onaylı (onay 56) {a[:50]} {ad.rsplit('/', 1)[-1]} deftere döndü — ters kural (KARAR 81 c)")
    for (ad, a), bek in sorted(ONAY56.items()):
        v = onayli_deger(ad, a)
        if v != bek:
            bulgu.append(f"K1 onaylı (onay 56) {a[:50]} «{(v or '—')[:50]}» ≠ onaylanan «{bek[:50]}»")
    if len(ONAY56) != 56 - len(ACILAN_57_D3):
        bulgu.append(f"V1 VAKUM onay 56 onaylı {len(ONAY56)} ≠ 56 − yeniden açılan {len(ACILAN_57_D3)} (351 D-1 41 · D-2 7 · 353 8)")
    for (ad, a) in sorted(ACILAN_57_D3 - defter_anahtar):
        bulgu.append(f"K1 yeniden açılan (onay 57 D-3) {a} {ad.rsplit('/', 1)[-1]} defterde yok — yeni bayt onay bekler (KARAR 81 c)")

    # KB · yan menü kategori başlığı (onay 50 §B-1)
    try:
        sm = (KOK / SIDE_MENU).read_text(encoding="utf-8")
    except OSError:
        sm = ""
    basliklar = KB_BASLIK.findall(sm)
    if len(basliklar) < 7:
        bulgu.append(f"KB VAKUM {SIDE_MENU.rsplit('/', 1)[-1]} kategori başlığı {len(basliklar)} < 7 — ölçülemedi")
    en_anahtar = {a for (ad, a) in en_harita if ad == LZ_EN}
    tr_anahtar = {a for (ad, a) in tr_harita if ad == LZ}
    for b in basliklar:
        anahtar = b.replace("-", " ").upper()
        for dil, kume in (("EN", en_anahtar), ("TR", tr_anahtar)):
            if anahtar not in kume:
                bulgu.append(f"KB başlık \"{b}\" → anahtar «{anahtar}» {dil} tablosunda yok — ekrana ham anahtar basılır")
        for kalip in (f'initiallyExpanded: initialSection == "{b}"', f'lastSection = open ? "{b}" : ""'):
            if kalip not in sm:
                bulgu.append(f"KB başlık \"{b}\" `{kalip}` yok — açık bölüm hafızası başka adla")

    # SZ · «siz» hitabı 0 (iOS Blok 351 · onay 49 §D-1 · KARAR 92)
    sz_gorulen: set[tuple[str, str]] = set()
    sz_taranan = 0
    for ad, a, v in tr:
        sz_taranan += 1
        isabet = siz_hitabi(v)
        if not isabet:
            continue
        if (ad, a) in SZ_ISTISNA:
            sz_gorulen.add((ad, a))
            continue
        bulgu.append(f"SZ {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» «{isabet}» — oyuncu metni «sen» (KARAR 92)")
    for (ad, a), neden in sorted(SZ_ISTISNA.items()):
        if (ad, a) not in sz_gorulen:
            bulgu.append(f"SZ İSTİSNA BAYAT: {a[:50]} artık «siz» taşımıyor ya da yok — istisnayı sil ({neden[:30]})")
    if siz_hitabi("Hesabınızı oluşturun") is None or siz_hitabi("siz yokken") is None or siz_hitabi("henüz yalnız önizleme") is not None:
        bulgu.append("SZ DEDEKTÖR KÖR: bilinen «siz» cümlesi yakalanmıyor ya da izinli sözcük yakalanıyor")
    if sz_taranan < 3000:
        bulgu.append(f"V1 VAKUM SZ taranan TR {sz_taranan} < 3000")
    for (ad, a), bek in sorted(BEKLENEN_351.items()):
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA 351 TR {a[:50]} «{(v or '—')[:60]}» ≠ 266 baytı «{bek[:60]}» (birleşim çakışır)")
    if len(BEKLENEN_351) != 41:
        bulgu.append(f"V1 VAKUM BEKLENEN_351 {len(BEKLENEN_351)} ≠ 41")

    # ST · "didn't settle" rolü tek söz (iOS Blok 351 D-2 · KARAR 57)
    st_rol = sorted(a for (ad, a), v in en_harita.items() if ad == LZ_EN and ST_EN.search(v))
    for a in st_rol:
        v = tr_harita.get((LZ, a)) or ""
        if not v.endswith(ST_SOZ):
            bulgu.append(f"ST {a[:50]} «{v[:50]}» — EN \"didn't settle\" rolü TR'de «{ST_SOZ}» (KARAR 57 bir rol bir söz)")
    for ad, a, v in tr:
        if ST_YASAK.search(v):
            bulgu.append(f"ST {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:50]}» ikinci söz — «{ST_SOZ}» (KARAR 57)")
    if set(st_rol) != {a for (_, a) in BEKLENEN_351_D2}:
        bulgu.append(f"ST VAKUM rol anahtarları {len(st_rol)} ≠ çapa {len(BEKLENEN_351_D2)} (EN rolü değişti: çapayı ölç)")
    for (ad, a), bek in sorted(BEKLENEN_351_D2.items()):
        if tr_harita.get((ad, a)) != bek:
            bulgu.append(f"ÇAPA 351 D-2 {a} «{(tr_harita.get((ad, a)) or '—')[:40]}» ≠ 266 baytı «{bek}»")

    # LX · LFK koşusu tek ad LASER (iOS Blok 353 · KARAR 114 a)
    lx_taranan = 0
    for dil, liste in (("EN", en), ("TR", tr)):
        for ad, a, v in liste:
            lx_taranan += 1
            if LX_AD.search(v):
                bulgu.append(f"LX {dil} {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» — LFK koşusunun adı LASER (KARAR 114 a)")
    for a, (en_bek, tr_bek) in sorted(BEKLENEN_353_LX.items()):
        if en_harita.get((LFK_EN, a)) != en_bek:
            bulgu.append(f"ÇAPA 353 LX EN {a} «{en_harita.get((LFK_EN, a))}» ≠ «{en_bek}»")
        if tr_harita.get((LFK_TR, a)) != tr_bek:
            bulgu.append(f"ÇAPA 353 LX TR {a} «{tr_harita.get((LFK_TR, a))}» ≠ «{tr_bek}»")
    try:
        m4 = (KOK / SKM4_METIN).read_text(encoding="utf-8")
    except OSError:
        m4 = ""
    for a, (en_bek, _) in sorted(BEKLENEN_353_LX.items()):
        if f'"{a}": "{en_bek}",' not in m4:
            bulgu.append(f"ÇAPA 353 LX SKLfkMetin.enYedek {a} ≠ «{en_bek}» (EN kanonik gövde .strings ile birebir)")
    for s in m4.splitlines():
        if LX_AD.search(s.split("//", 1)[0]):
            bulgu.append(f"LX SKM4Metin.swift «{s.strip()[:60]}» — enYedek'te ad REFLEX 0")
    # LX küçük harf rol (onay 56 §D-1)
    lx_betim_gorulen: set[tuple[str, str]] = set()
    for dil, liste in (("EN", en), ("TR", tr)):
        for ad, a, v in liste:
            if not LX_ROL.search(LX_CINS.sub("", v)):
                continue
            if (ad, a) in LX_BETIMLEME:
                lx_betim_gorulen.add((ad, a))
                continue
            bulgu.append(f"LX {dil} {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» küçük harf rol sözü — koşunun adı LASER "
                         "(KARAR 114 a; onay 56 §D-1)")
    for (ad, a), neden in sorted(LX_BETIMLEME.items()):
        if (ad, a) not in lx_betim_gorulen:
            bulgu.append(f"LX BETİMLEME İSTİSNASI BAYAT: {ad.rsplit('/', 1)[-1]} {a} artık «reflex/refleks» taşımıyor ya da yok "
                         f"— istisnayı sil ({neden[:30]})")
    skm4_giris = 0
    for s in m4.splitlines():
        m = SKM4_GIRIS.match(s)
        if not m:
            continue
        skm4_giris += 1
        if LX_ROL.search(LX_CINS.sub("", m.group(2))) and m.group(1) not in LX_SKM4_BETIMLEME:
            bulgu.append(f"LX SKM4Metin.swift «{s.strip()[:60]}» — enYedek'te küçük harf rol sözü 0 (onay 56 §D-1)")
    if skm4_giris < 150:
        bulgu.append(f"V1 VAKUM LX SKM4Metin.swift enYedek girişi {skm4_giris} < 150 — küçük harf taraması kör")
    for a, (en_bek, tr_bek) in sorted(BEKLENEN_D1_56.items()):
        if en_harita.get((LFK_EN, a)) != en_bek:
            bulgu.append(f"ÇAPA D-1 56 EN {a} «{en_harita.get((LFK_EN, a))}» ≠ web focus.reflexOnly «{en_bek}»")
        if tr_harita.get((LFK_TR, a)) != tr_bek:
            bulgu.append(f"ÇAPA D-1 56 TR {a} «{tr_harita.get((LFK_TR, a))}» ≠ web focus.reflexOnly «{tr_bek}»")
        if f'"{a}": "{en_bek}",' not in m4:
            bulgu.append(f"ÇAPA D-1 56 SKLfkMetin.enYedek {a} ≠ «{en_bek}» (EN kanonik gövde .strings ile birebir)")
    # Onay 57: D-1 TR satırı onaylı → defterde olmamalı, değer bayt bayt.
    for (ad, a), bek in sorted(ONAY57.items()):
        if (ad, a) in defter_anahtar:
            bulgu.append(f"K1 onaylı (onay 57) {a} {ad.rsplit('/', 1)[-1]} deftere döndü — ters kural (KARAR 81 c)")
        if onayli_deger(ad, a) != bek:
            bulgu.append(f"K1 onaylı (onay 57) {a} «{(onayli_deger(ad, a) or '—')[:50]}» ≠ onaylanan «{bek}»")
    if len(ONAY57) != 1:
        bulgu.append(f"V1 VAKUM onay 57 onaylı {len(ONAY57)} ≠ 1")
    # Onay 58: D-3 afiş TR onaylı → defterde olmamalı, değer bayt bayt (ÇAPA 353 LX ile aynı bayt).
    for (ad, a), bek in sorted(ONAY58.items()):
        if (ad, a) in defter_anahtar:
            bulgu.append(f"K1 onaylı (onay 58) {a} {ad.rsplit('/', 1)[-1]} deftere döndü — ters kural (KARAR 81 c)")
        if onayli_deger(ad, a) != bek:
            bulgu.append(f"K1 onaylı (onay 58) {a} «{(onayli_deger(ad, a) or '—')[:50]}» ≠ onaylanan «{bek}»")
    if len(ONAY58) != 1 or BEKLENEN_353_LX["lsa.banner.reflexOnly"][1] != ONAY58[(LFK_TR, "lsa.banner.reflexOnly")]:
        bulgu.append("V1 VAKUM onay 58 onaylı ≠ 1 ya da ÇAPA 353 LX afiş baytından ayrı")
    # Onay 59: §B-1 + §B-3 TR onaylı → defterde olmamalı, değer bayt bayt.
    for (ad, a), bek in sorted(ONAY59.items()):
        if (ad, a) in defter_anahtar:
            bulgu.append(f"K1 onaylı (onay 59) {a} {ad.rsplit('/', 1)[-1]} deftere döndü — ters kural (KARAR 81 c)")
        if onayli_deger(ad, a) != bek:
            bulgu.append(f"K1 onaylı (onay 59) {a} «{(onayli_deger(ad, a) or '—')[:50]}» ≠ onaylanan «{bek[:50]}»")
    if len(ONAY59) != 3:
        bulgu.append(f"V1 VAKUM onay 59 onaylı {len(ONAY59)} ≠ 3")
    # ZR · "drop roll" = «atış» (onay 58 §B · KARAR 57 + 58 b)
    zr_rol = 0
    zr_gorulen: set[tuple[str, str]] = set()
    for ad, a, v in tr:
        en_v = en_harita.get((ad.replace("/tr.lproj/", "/en.lproj/"), a)) or ""
        lfk = ad == LFK_TR
        rol = bool(ZR_DROP_EN.search(en_v))
        if not (lfk or rol):
            continue
        zr_rol += rol
        if not ZR_ZAR.search(v):
            continue
        if lfk and not rol and (ad, a) in ZR_FORGE_ZARI:
            zr_gorulen.add((ad, a))
            continue
        bulgu.append(f"ZR {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» «{ZR_ZAR.search(v).group(0)}» — düşüş atışı «atış» "
                     "(«zar» forge zarı; KARAR 57 + 58 b)")
    for (ad, a), neden in sorted(ZR_FORGE_ZARI.items()):
        if (ad, a) not in zr_gorulen:
            bulgu.append(f"ZR FORGE ZARI İSTİSNASI BAYAT: {a} artık «zar» taşımıyor ya da yok — istisnayı sil ({neden[:30]})")
    if zr_rol < 3:
        bulgu.append(f"V1 VAKUM ZR \"drop roll\" rol satırı {zr_rol} < 3 — EN rolü ölçülemedi")
    for a, bek in sorted(BEKLENEN_58_B3.items()):
        if tr_harita.get((LFK_TR, a)) != bek:
            bulgu.append(f"ÇAPA 58 B-3 TR {a} «{tr_harita.get((LFK_TR, a))}» ≠ §B-3 «{bek}» (web ile bayt bayt)")
    # Onay 57 §B-1: çapa (EN · TR · enYedek) + yeni TR satır defterde (onay 58).
    for a, (en_bek, tr_bek) in sorted(BEKLENEN_57_B1.items()):
        if en_harita.get((LFK_EN, a)) != en_bek:
            bulgu.append(f"ÇAPA 57 B-1 EN {a} «{(en_harita.get((LFK_EN, a)) or '—')[:60]}» ≠ §B-1 baytı")
        if tr_harita.get((LFK_TR, a)) != tr_bek:
            bulgu.append(f"ÇAPA 57 B-1 TR {a} «{(tr_harita.get((LFK_TR, a)) or '—')[:60]}» ≠ §B-1 baytı")
        if f'"{a}": "{en_bek}",' not in m4:
            bulgu.append(f"ÇAPA 57 B-1 SKLfkMetin.enYedek {a} ≠ §B-1 EN baytı (EN kanonik gövde .strings ile birebir)")

    def json_yol(veri, yol: str):
        for parca in yol.split("/"):
            veri = veri[int(parca)] if isinstance(veri, list) else veri[parca]
        return veri

    def json_gez(o, yol=""):
        if isinstance(o, dict):
            for k, v in o.items():
                yield from json_gez(v, f"{yol}/{k}" if yol else k)
        elif isinstance(o, list):
            for i, v in enumerate(o):
                yield from json_gez(v, f"{yol}/{i}")
        elif isinstance(o, str):
            yield yol, o

    lx_istisna = 0
    for dil, (ios_rel, srv_rel) in sorted(LX_BILGI.items()):
        try:
            ios_veri = json.loads((KOK / ios_rel).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            bulgu.append(f"LX VAKUM {ios_rel} okunamadı — ölçülemedi")
            continue
        try:
            srv_veri = json.loads((sunucu / srv_rel).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            srv_veri = None
            bulgu.append(f"LX Server {srv_rel} okunamadı ({sunucu.name}) — SERVER_ONCE ölçülemedi, temiz DEĞİL")
        for yol, v in json_gez(ios_veri):
            if not LX_AD.search(v):
                continue
            if yol not in LX_SERVER_ONCE:
                bulgu.append(f"LX ⓘ {dil} {yol} «{v[:50]}» — LFK koşusunun adı LASER (KARAR 114 a)")
                continue
            lx_istisna += 1
            if srv_veri is None:
                continue
            try:
                sv = json_yol(srv_veri, yol)
            except (KeyError, IndexError, ValueError, TypeError):
                sv = None
            if sv is None or not LX_AD.search(sv):
                bulgu.append(f"LX SERVER DİLİMİ İNDİ ⓘ {dil} {yol}: Server «{(sv or '—')[:40]}» — ayna.py --i18n koş, LX_SERVER_ONCE'tan sil")
            elif sv != v:
                bulgu.append(f"LX AYRIŞMA ⓘ {dil} {yol}: iOS «{v[:40]}» ≠ Server «{sv[:40]}»")
    # Blok 396: isabet 0 da sayılır — liste doluyken hiçbir yol isabet etmezse istisna bayattır
    # (eski `if lx_istisna and …` kapısı 0 isabeti sessiz geçiriyordu: Blok 390 bulgusu).
    if lx_istisna != 2 * len(LX_SERVER_ONCE):
        bulgu.append(f"LX SERVER_ONCE {lx_istisna} isabet ≠ {2 * len(LX_SERVER_ONCE)} — istisna bayatladı (ad indiyse sil)")
    if lx_taranan < 6000:
        bulgu.append(f"V1 VAKUM LX taranan {lx_taranan} < 6000")

    # CP · Realize All gövdesi count=1 (iOS Blok 353 · KARAR 114 b)
    for (ad, a), bek in sorted(BEKLENEN_353_CP.items()):
        v = onayli_deger(ad, a)
        if v != bek:
            bulgu.append(f"CP {ad.split('/')[-2]} {a} «{(v or '—')[:50]}» ≠ §L «{bek[:50]}» (KARAR 114 b)")
    for ad in (LZ_DICT_ONAY52, LZ_DICT_EN):
        for giris, deg in (("positions.closeAll.body", "p"), ("wallet.realizeAll.body", "positions")):
            bicim = onayli_deger(ad, f"{giris}/NSStringLocalizedFormatKey") or ""
            bir = onayli_deger(ad, f"{giris}/{deg}/one")
            if bir is None:
                bulgu.append(f"CP {ad.split('/')[-2]} {giris} `one` dalı yok — count=1 «tüm 1» basılır (KARAR 114 b)")
            for parca, metin in (("biçim", bicim), ("one", bir or "")):
                if CP_HEPSI.search(metin):
                    bulgu.append(f"CP {ad.split('/')[-2]} {giris} {parca} «{metin[:50]}» «hepsi» sözü — yalnız `other`da (KARAR 114 b)")

    # AS · «alım-satım» 0 (onay 50 §D-3 · KARAR 103 d)
    for ad, a, v in tr:
        if ALIM_SATIM.search(v):
            bulgu.append(f"AS {ad.rsplit('/', 1)[-1]} {a[:50]} «{v[:60]}» — «alım-satım» 0; ad «işlem», nesnesiz «işlem yap» (KARAR 103 d)")
    for (ad, a), bek in BEKLENEN_D3_50.items():
        v = tr_harita.get((ad, a))
        if v != bek:
            bulgu.append(f"ÇAPA D3-50 TR {a[:50]} «{(v or '—')[:60]}» ≠ «{bek[:60]}» (KARAR 103 d)")
    for s, _ofs, lit in swift_literaller((KOK / COACH).read_text(encoding="utf-8")):
        if BARBELL_YANLIS.search(lit):
            bulgu.append(f"DÜZELT47 {COACH.rsplit('/', 1)[-1]} satır {s} «{lit[:60]}» Barbell yeni oyuncuda AÇIK "
                         "(schema @default(BARBELL)) — «varsayılan kapalı / Off by default» 0 (CLAUDE.md 7)")
    try:
        sema = (sunucu / SCHEMA).read_text(encoding="utf-8")
    except OSError:
        sema = None
    vm = BARBELL_VARSAYILAN.findall(sema) if sema is not None else []
    if sema is None or len(vm) != 1:
        bulgu.append(f"DÜZELT47 Server {SCHEMA} strategyMode varsayılanı okunamadı ({sunucu.name}; eşleşme {len(vm)}) "
                     "— ölçülemedi, temiz DEĞİL")
    elif vm[0] != "BARBELL":
        bulgu.append(f"DÜZELT47 ÇAPA BAYAT: Server {SCHEMA} strategyMode @default({vm[0]}) — Barbell artık yeni "
                     "oyuncuda açık başlamıyor; wallet.barbell koçmark cümlesini motorla yeniden karşılaştır")
    if len(onay47) != 17:
        bulgu.append(f"V1 VAKUM onay 47 onaylı {len(onay47)} ≠ 17")
    for (ad, a) in sorted(ONAY39 | set(ONAY43) | ONAY44 | set(ONAY46) | set(onay47) | set(onay49)):
        if (ad, a) not in tr_harita:
            bulgu.append(f"K1 onay 39 satırı {a[:50]} {ad} içinde yok (anahtar kayıp)")

    # V1
    taranan_tr = len(tr)
    taranan_en = len(en)
    for ad, sayi, alt in (("tr tablo", tr_sayac["tablo"], 20), ("taranan TR değer", taranan_tr, 3000),
                          ("taranan EN değer", taranan_en, 3000), ("gate EN satırı", gate_n, 15),
                          ("onay 39 onaylı", len(ONAY39), 61), ("onay 43 onaylı", len(ONAY43), 3),
                          ("onay 44 onaylı", len(ONAY44), 43), ("onay 46 onaylı", len(ONAY46), 9),
                          ("Swift dosya", sw_sayac["dosya"], 900), ("coachmark TR alanı", sw_sayac["coach"], 60),
                          ("Swift TR literal", len(sw), 250)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = (f"TR {taranan_tr} değer ({tr_sayac['tablo']} tablo + {tr_sayac['dict']} dict + "
            f"{tr_sayac['paket']} paket + {tr_sayac['json']} JSON alanı) · EN {taranan_en} · gate EN {gate_n} · "
            f"çapa TR {len(BEKLENEN_TR)} EN {len(BEKLENEN_EN)} · defter {len(defter)} · onay 39 {len(ONAY39)} · onay 43 {len(ONAY43)} · "
            f"onay 44 {len(ONAY44)} · onay 46 {len(ONAY46)} · Swift TR {len(sw)} (coachmark {sw_sayac['coach']} + "
            f"isTR {sw_sayac['terner']} + harf {sw_sayac['harf']}; {sw_sayac['dosya']} dosya) · Server aynası istisna {len(ISTISNA)}")
    if bulgu:
        print(f"🔴 rol_sozu_319_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ rol_sozu_319_guard: kapı · düşüş · Açık/Sonuçlanmış PnL · son görülen · dōjō tek söz [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
