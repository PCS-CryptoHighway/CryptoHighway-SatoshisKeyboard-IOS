//
//  MarketProvenanceLine.swift
//  CryptoHighway
//
//  L1 — TÜREV (Derivation). CryptoMarket'te elindeki gücün NEREDEN geldiğini
//  söyleyen sessiz satır. Kanonik lehçe `ReforgeTrialBridge.swift`:
//  9pt mono, %35 opacity, tracking 2, buton yok, baskı yok, geri sayım yok.
//  LEAF: CryptoView gövdesi bu VM'leri observe ETMEZ; yalnız bu satır eder.
//
//  ─── ÜÇ İMZA (denetim bulgusu F1) ─────────────────────────────────────────
//  Zincir LFA( ItemTerminal( CryptoMarket ) ). İçteki katmanın güç sayısı
//  DIŞTAKİNİN imzasını taşımak zorundadır — ve Market'in dıştakisi LFA değil
//  TERMINAL'dir. Gücü yalnız dōjō'ya yazmak, tam da reddedilen düzleştirmeyi
//  bayrak gemisinde yapmak olurdu. Satır bu yüzden üç imzalıdır:
//    • MARKET  — kaldıraç (klavye seviyesi + 1), bu ekranın kendi sayısı
//    • DŌJŌ    — klavyeyi düşüren yer (lfa.drop.ts resolveTieredDrop)
//    • TERMINAL— bir üst basamağın GOLD bedeli (refinement.service.ts:53-61)
//
//  ─── UYDURMA SAYI YASAĞI (denetim bulgusu F2) ─────────────────────────────
//  Tasarım taslağı "EARNED IN {chains} CHAINS" diyordu; kaynağı
//  `SignalProgress.currentChainCount` — kendi tanımıyla "aktif streak boyunca
//  biriken Omegatsu sayısı, streak bozulunca 1'e reset" (SignalProgress.swift:20-22).
//  Yani +1010 klavyeli ama streak'i kırılmış oyuncu "EARNED IN 1 CHAINS"
//  okurdu: `highestEquippedCryptoLeverage` dersinin (iki kaynak ayrıştı → UI
//  yalan söyledi) birebir tekrarı. LIFETIME bir sayaç sunucudan GELMEDİĞİ için
//  "EARNED IN" ibaresi tümüyle ÇIKARILDI. Uydurma sayı basılmaz.
//
//  Aynı disiplin "yakılan GOLD" için de geçerlidir: klavye seviyesi yakılan
//  GOLD'un kanıtı DEĞİLDİR — `lfa.drop.ts` TIER_LEVEL_MAP bir klavyeyi
//  doğrudan Ancient (1010) ya da Primal (11010) seviyesinde düşürebilir, yani
//  tek bir GOLD yakmadan. Bu yüzden satır oyuncunun GEÇMİŞİ hakkında hiçbir
//  toplam iddia etmez; yalnız merdivenin BİLİNEN bedelini okur.
//
//  ─── EKSİK FİYAT YASAĞI (denetim bulgusu F5 — en ağırı) ───────────────────
//  Satırın ilk hâli "+N COSTS N GOLD · NB P1X" diyordu; bu, bedelin YALNIZ
//  İKİ kalemini TAMMIŞ gibi basmaktı. `refinement.service.ts` doğrulandı —
//  bir basamağın GERÇEK bedeli DÖRT kalem + bir rulodur:
//    1) GOLD      = targetLevel               (calcGoldCost:64, burn:362)
//    2) P1X       = targetLevel × 1e9         (calcP1xCost:63, withdraw:336)
//    3) KURBAN    = aynı item'ın ikinci kopyası (:221-297). Standard'da tam
//       aynı seviye (:261-270); Paragon/Ancient'te tier tabanı VEYA aynı
//       seviye (:271-293, aynı seviye +50 şans). Copy Scroll yalnız Standard
//       ve +9→+10 DIŞINDA kurbanın yerine geçer (:188-197) — yani her koşulda
//       "bir kopya" gider: ya item ya scroll. Satır bu yüzden COPY der.
//    4) REFINE MASTER = seviyesi mevcut seviyeden KÜÇÜKSE 400
//       REFINE_MASTER_INSUFFICIENT (:162-178). Tüketilmez ama ELDE OLMAK
//       ZORUNDA; bedelin parçasıdır. Satır MASTER der.
//    5) RULO      = calcBaseChance (:73-79). level < 10 → %100; 10'dan
//       itibaren 99'dan başlayıp %25'e inen şans. BAŞARISIZLIKTA GOLD + P1X
//       + kurban YİNE YANAR (deduct :336/362 → roll :370 → fail dalı :395).
//  Tek satırlık bütçede beş kalemi de sayamayan bir metin YALAN olurdu; bu
//  yüzden fiil ayrımı taşır: %100 dalda TAKES (alınır, basamak kesin gelir),
//  <%100 dalda RISKS (aynı bedel yanar, basamak gelmeyebilir). Eşit-seviye
//  kurban + boost scroll şansı 100'e geri çıkarabilir (:367) — ama o EK bedel
//  ödeyerek olur, yani "RISKS" varsayılan hâli dürüstçe adlandırır.
//
//  ─── TEK KAYNAK (denetim bulgusu F6) ──────────────────────────────────────
//  Kaldıraç sunucuda `deployment.service.ts:52-67` ile çözülür: crypto
//  slotunda YALNIZ itemCode == KEYBOARD olan item'ın seviyesi + 1. Slot 3
//  üç item taşır (`v3-badge/badge.service.ts:75-89` sırasız findMany), yani
//  `equippedItems.first` KLAVYE OLMAYABİLİR. Bu satır kendi türetimini
//  sunucununkiyle birebir hizalar (`keyboardLevel` — itemCode filtreli).
//
//  ─── DÜRÜST EŞİK DİLİ (denetim bulgusu F4) ────────────────────────────────
//  "It asks for the hand you trained" YALANDIR: `resolveTieredDrop` tüm
//  non-consumable item'lar arasından DÜZGÜN RASTGELE seçer — klavye
//  antrenmanla değil KURA ile gelir. Klavyesiz oyuncuya bu yüzden dürüst
//  cümle basılır: THE DEEP ASKS FOR A KEYBOARD · THE DŌJŌ DROPS THEM.
//  (Terminal GOLD'u ile klavyeye DETERMİNİSTİK yol = FAZ 2 tasarım maddesi.)
//
//  Kilit/kapı/geri alma YOK: satır salt okunur, hiçbir erişimi koşullamaz.
//

import SwiftUI

struct MarketProvenanceLine: View {
    @EnvironmentObject private var lfaVM: LFAViewModel
    /// Aynı ekrandaki `ReforgeTrialBridgeLine` ile aynı singleton; fetch'i
    /// CryptoView.onAppear zaten yapıyor (CryptoView.swift:351) — bu leaf
    /// yalnız OKUR, yeni istek üretmez.
    @ObservedObject private var trialVM = ReforgeTrialViewModel.shared

    /// Primal Ancient — üstünde basamak yok (refinement.service.ts ANCIENT_MAX).
    private let maxLevel = 11010
    /// `refinement.service.ts` STANDARD_MAX — altında `calcBaseChance` %100.
    private let guaranteedBelow = 10
    /// `deployment.service.ts:33` KEYBOARD_ITEM_CODE — sunucunun filtresi.
    private let keyboardItemCode = "KEYBOARD"

    // MARK: - Sunucu aynası (denetim bulgusu F6)

    /// Klavye seviyesi — `deployment.service.ts:52-67` ile BİREBİR aynı türetim:
    /// crypto slotundaki (slot 3) item'lar arasından YALNIZ `itemCode ==
    /// KEYBOARD` olanın seviyesi. Kaynak `LFAViewModel.cryptoKeyboardLevel`
    /// filtresizdir (`equippedItems.first`) — slotta klavye dışında bir item
    /// varsa yanlış kaldıraç verir. Kaynağı düzeltmek BURAYA AİT DEĞİL: aynı
    /// property `isKeyboardEquipped` üzerinden ticaret butonunu kapatan
    /// gate'leri besliyor (MarketBottomControls.swift:44, LongShortSheet.swift:84);
    /// salt-gösterim bir satırın ödevi erişim davranışını değiştirmek olamaz.
    /// Bu yüzden düzeltme burada, satırın KENDİ türetiminde yapılır.
    private var keyboardLevel: Int? {
        lfaVM.badgeSlot(forSlot: 3)?
            .equippedItems
            .first { $0.itemCode == keyboardItemCode }?
            .level
    }

    /// Sunucudaki `leverage = cappedLevel + 1` (deployment.service.ts:93).
    /// Klavye yokken sunucu 403 KEYBOARD_REQUIRED döner → kaldıraç YOK,
    /// bu yüzden 1× varsayılmaz (trial karşılaştırması da bunu kullanır).
    private var keyboardLeverage: Int? {
        keyboardLevel.map { $0 + 1 }
    }

    var body: some View {
        Group {
            if lfaVM.badgeSlots.isEmpty {
                // R6 defansif deseni (LongShortSheet.swift:79-81 emsali):
                // cache boşken SATIR YOK — "klavyen yok" demek yanlış-negatif
                // olurdu. Sıfır boyutlu kap, onAppear'ın çalışması için durur.
                Color.clear.frame(height: 0)
            } else {
                HStack(spacing: normalizeWidth(8)) {
                    // X60 (547 kare once-pm-en-2-panel): iki satır ORTALI ve farklı genişlikteydi — sol hatları
                    // tutmuyor, panel kenarıyla hizasız. Sola hizalı, 16 pt kenar payı (dış padding).
                    // X416 (orkestra 1116a9d7 · X417 gördü): AX1'de iki satır `minimumScaleFactor(0.6)`da da sığmayıp «…» ile
                    // kesiliyordu («HENÜZ…» · «1 GOLD ·…») — söz kesilirse dürüstlük de kesilir (aşağıdaki bedel notu); iki
                    // satır da AYRI oranla küçülüyordu (rol kuralı). Onay 292 kalem 5 + Onay 294 1.d: iki satır ORTAK oranla
                    // şerit merdiveninde (`SKSigmaMerdiveni`, 1 · 0,92 · 0,84 · 0,76; emsal X414 Fun grafik başlığı); tabanda da
                    // sığmazsa ikisi de TAM sarar (söz baytı aynı, eksiltme yok).
                    SKSigmaMerdiveni {
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            whisper(edgeLine, tekSatir: true)
                            whisper(provenanceLine, tekSatir: true)
                        }
                    } tasarsa: {
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            whisper(edgeLine, tekSatir: false)
                            whisper(provenanceLine, tekSatir: false)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .allowsHitTesting(false)
                    // KAYNAK İZİ — kaldıraç = klavye seviyesi + 1 ve basamak
                    // bedeli. Satır tek satır kalır; kod satırın yanında, kesilmez.
                    SKIzKodu("KLMKM9Z6")
                }
                .padding(.horizontal, normalizeWidth(16))
                // X60-C (548 çapraz #4): satır üstündeki kapı kartına 2–3 pt yapışıktı; sayfanın
                // kart aralığı 8 pt. Üst pay alt payla aynı — satır iki kartın arasında ortada durur.
                .padding(.vertical, normalizeHeight(8))
            }
        }
        // Blok 263 — Pro dünyasının ilk kuruluş turu (533–595 ms takılma):
        // ağ çağrısı `.task` ile bir sonraki tura; koşul ve çağrı aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            // Bayrak gemisi soğuk girişte ÖLÜ DOĞMASIN: `fetchAllBadgeSlots`
            // CryptoView'dan hiç çağrılmıyordu (LFA equipment'a uğramadan
            // Market'e giren oyuncu satırı hiç görmezdi). Leaf-local, tek
            // atış, yalnız cache boşken (LongShortSheet.swift:289-290 emsali).
            if lfaVM.badgeSlots.isEmpty { lfaVM.fetchAllBadgeSlots() }
        }
    }

    // MARK: - Satır 1 — bu ekranın kendi sayısı (MARKET imzası)

    // DİL (Y7, 2026-10-08) — şerit uygulama dilinde: özel adlar iki dilde aynı
    // (DŌJŌ · TERMINAL · PRIMAL · GOLD · P1X · MASTER), eşya TR'de klavye
    // (KARAR 57 d), fiil ve bağlaç anahtarda. Şerit bütün cümle anahtarıdır;
    // yarım çeviri yok.
    private var edgeLine: String {
        // REFORGE TRIAL — server `max(gerçek klavye, trial)` çözüyor
        // (deployment.service.ts:115-119). Trial yükseltmişken klavye sayısını
        // "senin edge'in" diye basmak, gücü olduğundan küçük göstermek olurdu;
        // satır neyin geçerli olduğunu söyler.
        // Trial KLAVYE YERİNE GEÇMEZ: `resolveKeyboardMultiplier` 403
        // KEYBOARD_REQUIRED'ı trial'dan ÖNCE atar (deployment.service.ts:108-119),
        // yani klavyesiz oyuncunun trial'ı olsa da edge'i yoktur — o dalda
        // satır aşağıdaki dürüst hâle düşer.
        if let own = keyboardLeverage, let trial = trialVM.activeLeverage, trial > own {
            return AppLocale.t("market.edge.trial", "\(trial)")   // KARAR 62 b: sonda küçük x
        }
        guard let level = keyboardLevel else {
            // ZERO LAW (N-4) — sayaç kımıldamadıysa rakam değil KELİME.
            // "1×" basmak ayrıca yalan olurdu: klavye yokken sunucu
            // 403 KEYBOARD_REQUIRED döner, yani ortada bir edge yoktur.
            return AppLocale.t("market.edge.none", ZeroLaw.notYet)
        }
        // ZERO LAW (2. kural) — TEK GEÇİT. Taban klavye (level 0) ekrana
        // "KEYBOARD +0" basıyordu: erken-kullanıcı ödülüyle klavye alan HER
        // oyuncunun ilk gördüğü hâl, tam da bayrak gemisinde sıfır glifi.
        // `ZeroLaw.count` sayaç kımıldamadığında KELİME döner; sahte seviye
        // uydurulmaz. Kaldıraç (level + 1) GÜÇ değeridir, kelimeye düşmez:
        // taban klavye sunucuda gerçekten 1× ve o klavyeyle ticaret açılır.
        let rung = ZeroLaw.count(level, empty: ZeroLaw.notYet)
        let stamp = AppLocale.t(ZeroLaw.isWord(rung) ? "market.edge.keyboardWord" : "market.edge.keyboardPlus", rung)
        return AppLocale.t("market.edge.line", stamp, "\(level + 1)")
    }

    // MARK: - Satır 2 — üç imza (DŌJŌ · TERMINAL · merdivenin bedeli)

    private var provenanceLine: String {
        guard let level = keyboardLevel else {
            return AppLocale.t("market.prov.noKeyboard")
        }
        guard level < maxLevel else {
            return AppLocale.t("market.prov.max")
        }
        let next = level + 1
        // 🔴 BEDEL AŞAĞI YUVARLANIYORDU (indeks:8.6). `formatToShortNumber`
        // `floor` yuvarlar; bu KAYIP için doğru, BEDEL için tersidir. Ölçüm:
        // seviye 1011'de gerçek 1,011T ekranda "1T" görünüyordu — 11 milyar
        // P1X eksik. Oyuncu ödeyeceğinden AZINI okuyordu.
        // dalga-8 (h.34): P1X bedeli sanal $ (÷100), kısa, yön YUKARI.
        let p1x = P1XSymbol.kisaBedel(Double(next) * 1_000_000_000, dil: AppLocale.paraDili)
        // Fiil = rulonun dürüst adı. `calcBaseChance` level < 10'da %100
        // (bedel alınır, basamak kesin gelir) → TAKES. 10'dan itibaren şans
        // 99'dan başlayıp %25'e iner ve BAŞARISIZLIKTA da GOLD + P1X + kopya
        // yanar → RISKS. İki dal da aynı DÖRT kalemi sayar; hiçbir dal eksik
        // fiyatı tam fiyat diye basmaz.
        let fiil = level < guaranteedBelow ? "market.prov.takes" : "market.prov.risks"
        // İmza sırası korunur: DŌJŌ (düşüren) → TERMINAL (yükselten) → bedel.
        // Kısaltılmış ok lehçesi ReforgeTrialBridge'den ("REFINE MASTER →
        // KEYBOARD"): Ancient/Primal basamaklarında 6 haneli sayılar tek
        // satıra sığsın diye — kelime kesilirse dürüstlük de kesilir.
        return AppLocale.t(fiil, "\(next)", p1x)
    }

    // MARK: - Lehçe (ReforgeTrialBridgeLine ile birebir)

    /// X416: `tekSatir` — merdiven basamağında tek satır (küçültme YALNIZ merdivenden, ortak oran); `false` = taşma
    /// basamağı, satır tam sarar.
    @ViewBuilder
    private func whisper(_ text: String, tekSatir: Bool) -> some View {
        if tekSatir {
            whisperGovde(text)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            // X416 · 41. denetim Ş1 (emsal X415 `TallySeridi.basamakAyraci`): sarılan satırda « · » ayracı satır başında
            // tek kalıyordu («· 1x»). Ekranda ayraç bölünmez boşluklu; söz tablosu baytı aynı (yalnız çizim).
            whisperGovde(text.replacingOccurrences(of: " · ", with: TallySeridi.basamakAyraci))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func whisperGovde(_ text: String) -> some View {
        RDLCarpanliMetin(text)   // kaldıraç `12x`: `.satir` kasası x'i büyütmez (KARAR 62 b)
            // 🔴 SESSİZ ≠ GÖRÜNMEZ (2026-09-15 · hüküm 21.235)
            //    Gerçek kareden ÖLÇÜLDÜ (`tools/numbers/kare_kontrasti.py`,
            //    `karne/probe/pro-alt.png`): bu şerit **2.58 : 1** kontrastla
            //    çiziliyordu — WCAG'ın İRİ metin eşiği olan 3.0'ın bile
            //    ALTINDA. Dosyanın başlığındaki niyet ("baskı yok, geri sayım
            //    yok") DOĞRU ve korunuyor; kusur niyette değil DEĞERDEYDİ.
            //    Zemin ≈23, mürekkep ≈90, tam güç ≈214 ölçüldü ⇒ 4.5:1 için
            //    gereken opaklık ≈0.55; ölçüm 0.55te 4.42 dedi (metin gri değil
            //    TURKUAZ tonlu — analitik tahmin biraz eksik kalıyor), 0.58te
            //    kapı geçildi. Şerit hâlâ karttaki EN SESSİZ şey.
            //    ⚠ Bir sayı yorumda değil ÖLÇÜMDE doğrulanır: değişiklik
            //      sonrası kare yeniden ölçüldü.
            .foregroundStyle(Color.rdlSoluk)
            .rdlYazi(.satir)
    }
}
