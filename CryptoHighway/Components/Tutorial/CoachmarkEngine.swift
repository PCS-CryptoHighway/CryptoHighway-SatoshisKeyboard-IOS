//
//  CoachmarkEngine.swift
//  CryptoHighway
//
//  Bağlamsal tutorial (coachmark / spotlight) motoru.
//  =================================================
//  Her ekrana ilk girişte: tüm oyun kararıp silikleşir (dim scrim), sonra
//  SIRAYLA her tıklanabilir tuş spotlight'lanır (cutout + parlak halka) +
//  açıklama kartı (Next/Skip + ilerleme noktaları). Klasik rehberli tur.
//
//  Mimari (4 tip + 2 model, hepsi bu dosyada):
//   • CoachmarkAnchorKey  — PreferenceKey, tuş frame'lerini root'a taşır.
//   • .coachmarkAnchor(_) — anchorPreference modifier. GESTURE EKLEMEZ
//     (yalnız layout okur) → LFA tap-zone "yeni gesture yasak" kuralı korunur.
//   • TutorialCoordinator — state machine + UserDefaults persistence.
//   • CoachmarkAnchorBox  — anchor frame kutusu; kare-başı yayının TEK
//     abonesi overlay gövdesidir (20.43 · 2026-09-06).
//   • CoachmarkOverlayView — root'ta mount (ince sarmalayıcı) →
//     CoachmarkOverlayGovde: anchor resolve + dim + spotlight.
//
//  RDL (Reader Design Language) token'larıyla çizilir; omegatsuResult aktifken
//  gizlenir (overlay exclusion); pulse animasyonu reduce-motion + onDisappear
//  snap ile lifecycle-temiz; izole leaf olduğu için MainTabView re-render YOK.
//

import SwiftUI

// MARK: - Anchor preference (tuş frame yakalama)

/// Tıklanabilir hedeflerin GLOBAL frame'lerini ID→CGRect olarak root'a taşır.
///
/// ⚠️ 2026-07-15 CİHAZ FIX — eski tasarım `Anchor<CGRect>` +
/// `.overlayPreferenceValue` idi. O kombinasyon GERÇEK CİHAZDA (iOS 26.5.1,
/// iPhone Air) kalıcı AttributeGraph döngüsü yaratıyordu ("cycle detected"
/// ×2 sabit attribute); TabView içindeki herhangi bir ekran gövdesine
/// reaktif modifier (.sheet / .onChange zinciri) eklendiğinde o ekran aynı
/// update transaction'a katılıp SONSUZA DEK donuyordu (build 71-78 Terminal
/// "Select Pair açılmıyor" bug'ının kök nedeni; simülatör aynı grafı tolere
/// ediyor). Yeni tasarım: GeometryReader → global CGRect preference +
/// MainTabView'da ASENKRON `.onPreferenceChange` → TutorialCoordinator'da
/// yayınsız saklama. Overlay içeriği artık preference'a senkron bağlı değil
/// → döngü oluşamaz.
struct CoachmarkAnchorKey: PreferenceKey {
    static var defaultValue: [String: CGRect] { [:] }
    static func reduce(
        value: inout [String: CGRect],
        nextValue: () -> [String: CGRect]
    ) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

extension View {
    /// Bir tuşu coachmark hedefi olarak işaretle. YALNIZ görünmez bir
    /// background GeometryReader ekler — hit-testing/gesture EKLEMEZ,
    /// mevcut davranış bit-for-bit korunur.
    func coachmarkAnchor(_ id: String) -> some View {
        background(
            GeometryReader { geo in
                Color.clear.preference(
                    key: CoachmarkAnchorKey.self,
                    value: [id: geo.frame(in: .global)]
                )
            }
        )
    }
}

// MARK: - Step + Screen modelleri

struct CoachmarkStep: Identifiable {
    let id = UUID()
    let anchorID: String
    let title: String
    let body: String
    /// Scrollable ekranlarda bu adıma gelince kaydırılacak `.id()`. nil = kaydırma yok
    /// (sticky/üst eleman). Ekran `coachmark.scrollToken` değişince bu id'ye scrollTo yapar.
    var scrollID: String? = nil

    // MARK: - Dil (TR/EN). Disclaimer pattern'i: app_language == "tr" → Türkçe.
    // Step tanımları EN tek-kaynak; TR çeviriler anchorID ile merkezi sözlükte
    // (CoachmarkText.tr). Eksikse EN'e düşer.
    private var isTR: Bool { (UserDefaults.standard.string(forKey: "app_language") ?? "en") == "tr" }
    var displayTitle: String {
        if isTR, let t = CoachmarkText.tr[anchorID]?.title { return t }
        return title
    }
    var displayBody: String {
        if isTR, let b = CoachmarkText.tr[anchorID]?.body { return b }
        return body
    }
}

/// Coachmark Türkçe metin sözlüğü — anchorID → (title, body). EN step
/// tanımlarıyla lock-step güncellenir; eksik anahtar EN'e düşer.
enum CoachmarkText {
    static let tr: [String: (title: String, body: String)] = [
        // Inventory (Adım 7)
        "inventory.summary": ("Cephaneliğin", "Kazandığın her şey burada yaşar. Kademe merdivenini okumak için ⓘ'ye dokun — Standard'dan Primal'a."),
        "inventory.filters": ("Kademeye Göre Filtrele", "Çipler listeyi kademeye göre daraltır. Master'lar kalıcı buff veren eşyalarındır."),
        // LFA Play
        "lfa.game": ("Odak Odası", "Ekranda herhangi bir yere dokun. Kaydırarak dash yap. Sayma — oda senin yerine sayar. Nasıl diye sor, sonra tekrar sor."),
        // Terminal
        "terminal.pair": ("Çiftini Seç", "Hangi oyun içi eşya çiftini alıp satacağını seçmek için buraya dokun."),
        "terminal.swap": ("Al ya da Sat", "Alış (yeşil) ile satış (kırmızı) arasında geçiş için kartın tepesindeki ↕ düğmeye dokun."),
        "terminal.items": ("İşlemin", "Bu kartlar ne ödediğini ve ne aldığını gösterir."),
        "terminal.action": ("Miktar & Onayla", "Tuş takımından miktarı gir, sonra Onayla. Her şey oyun içi — yalnızca sanal para."),
        "terminal.store": ("Mağaza & Pazar", "Sanal eşyalara ve pazara buradan göz at."),
        // Pro
        "pro.coin": ("Coin Seç", "BTC, ETH ve SOL piyasaları arasında geçiş yap."),
        "pro.chart": ("Canlı Grafik", "Fiyat, zaman aralıkları ve mum grafiği. Canlı veri Binance'ten — sanal para, gerçek işlem yok."),
        "pro.attack": ("Attack — Short", "Short açmak için A'ya dokun — fiyat düşerse kazanırsın. Oyun içi, 2–50x kaldıraç."),
        "pro.action": ("Action — Kapat", "Ortadaki Action düğmesi tüm açık pozisyonlarını güncel fiyattan kapatır."),
        "pro.reinforce": ("Reinforce — Long", "Long açmak için R'ye dokun — fiyat yükselirse kazanırsın. Oyun içi, 2–50x kaldıraç."),
        "pro.tabs": ("İşlemlerin", "Açık pozisyonların, bekleyen emirlerin ve geçmişin burada."),
        // Streak
        "streak.hero": ("Streak'in", "Günde bir hareket yeter: bir LFA zinciri, kapanmış bir pozisyon ya da bir Günlük Operasyon."),
        "streak.drop": ("Düşüş Artışı", "Streak, Omegatsu içinde komboyu daha hızlı büyütür — düşüş oranlarını yükselten şey kombodur."),
        "streak.play": ("Devam Ettir", "LFA'ya atla ve günün zincirini gece yarısından önce tamamla."),
        // Forge
        "forge.hero": (AppLocale.t("page.quantumForge"), "Eşyalarını Ancient ve Primal seviyelerine itmek için kopyalarını feda et."),
        "forge.guide": ("Oranları Bil", "“Nasıl çalışır”a dokun — her deneme kesin başarı oranını gösterir ve her zaman %100 garantili bir yol vardır."),
        // Activity
        "activity.hero": ("Merkezin", "Profilin, sanal $ bakiyen ve güncel Streak'in — hepsi tek bakışta."),
        "activity.core": ("LFACore", "Kombonu buradan hızlıca oyna — bu ekrandan çıkmadan tap, Ultimate ve Omegatsu."),
        "activity.nav": ("Hızlı Geçiş", "LFA, Pazar ve günün Görevi için kısayollar."),
        // Profile
        "profile.wallet": ("Cüzdanın", "Sanal $ bakiyen. Cüzdanı açıp geçmişini görmek için dokun."),
        "profile.inventory": ("Envanter", "Tüm eşyaların ve kuşanılı teçhizatın burada."),
        // Wallet
        "wallet.balance": ("Bakiyelerin", "Sanal $ ve Gold — hepsi sanal, oyun-içi para."),
        "wallet.barbell": ("Barbell Stratejisi", "Oyun içi Pro işlemi açmak için Barbell'i aç."),
        // Crypto Equipment (giyme ekranı)
        "equip.slots": ("Klavyeni Kuşan", "Boş bir yuvaya dokun ve listeden klavyeni seç. Pozisyon açmak için Crypto yuvasında bir klavye kuşanılı olmalı."),
        "equip.hero": ("Kaldıraç", "Kaldıracın = klavye seviyesi + 1 — seviye 0 seni 1x ile başlatır. Oyun içi işlem, yalnızca sanal para."),
        // ADIM-6 tek-atış adlandırma kapsülleri
        "chain.badge": ("Bugünün Zinciri Bekliyor", "LFA'daki ! bugünün tamamlanmamış zinciridir."),
        "secondtap.lfa": ("LFA, Bir Daha", "LFA'ya ikinci dokunuş Merkez'i açar."),
        "secondtap.terminal": ("Terminal, Bir Daha", "İkinci dokunuş alış ↔ satışı çevirir."),
        "secondtap.pro": ("Pro, Bir Daha", "İkinci dokunuş coin seçimini değiştirir."),
        "chain.surface": ("Zincirin İçinde Duruyorsun", "Başlık doktrinin notasyonunu okur: LFA( ItemTerminal( CryptoMarket ) )."),
    ]
}

/// Tutorial olan ekranlar. Her ekran kendi step listesini taşır (data-driven).
/// Faz 1: yalnız `.lfaPlay`. Faz 2'de `.terminal`/`.pro`/`.mainTabs` eklenir.
enum CoachmarkScreen: String, CaseIterable {
    case lfaPlay
    case terminal
    case pro
    case streak
    case forge
    case activity
    case profile
    case wallet
    /// 2026-07-05 — Crypto Equipment (giyme) ekranı: klavye nasıl kuşanılır.
    /// Keyboard-required UX'in tutorial ayağı (LongShortSheet → Equip Keyboard).
    case cryptoEquip
    // ANLATIM ADIM 7 (2026-08-09) — .inventory turu OTOMATİK başlar (K5
    // köprüsünün yaşadığı ekran; araştırma: tur sayısı değil YERİNDELİK).
    case inventory
    // MÜHÜR — .purchase ve .market turları BİLEREK YOK: satın alma ve pazar
    // yüzeyleri PULL'dur (yalnız ⓘ / RDLInfoButton primer'ları). 2025-26
    // retention bulgusu: zorunlu coachmark AŞIRI kullanımı bağı DÜŞÜRÜR —
    // dört yeni zorunlu tur açmak bağ onarımını tersine çevirirdi. Yeni
    // otomatik tur eklemek isteyen önce bu kararı devirmek zorundadır.
    //
    // ADIM-6 TEK-ATIŞ ADLANDIRMA KAPSÜLLERİ (2026-08-15) — bunlar EKRAN
    // TURU DEĞİLDİR ve yukarıdaki mührü DELMEZ: her biri, oyuncunun ZATEN
    // karşılaştığı görünmez bir davranışı İLK karşılaşma anında bir kez
    // İSİMLENDİRİR (İLK İZ sınıfı). Copy öğretmez, adlandırır (didaktik
    // duvar yasası); tetik ekran-onAppear değil OLAY sitesidir.
    /// "!" rozetinin ilk görünümü — bugünün tamamlanmamış zinciri adlanır.
    case chainBadge
    /// Main-navigator ikinci-tap davranışları (LFA→Hub · Terminal toggle ·
    /// Pro cycle) — ilk ikinci-tap'te üçü birden adlanır.
    case secondTap
    /// İlk zincir-yüzeyi görünümü — başlıktaki doktrin notasyonu adlanır.
    case chainSurface

    var steps: [CoachmarkStep] {
        switch self {
        case .lfaPlay:
            // ══ K5 HÜKMÜ (2026-08-12) — TUR BEŞ ADIMDAN BİRE İNDİ ═════════
            //
            // Skil kuralı `§3.3 ÜRÜN ≠ ÇÖZÜM`: "Çoğu tutorial ÜRÜNÜ anlatır —
            // 'şu düğme şunu yapar.' Anlatması gereken MEKANİZMA."
            // Silinen dört adımın (lfa.tap / lfa.ulti / lfa.omeg / lfa.score)
            // DÖRDÜ DE tam olarak düğme açıklamasıydı — ve o düğmelerin adları
            // İ-01'den sonra KALICI OLARAK EKRANDA (SALDIR · COMBO'YU YAK ·
            // 1M P1X ↔ BOSS · 3,7 sn). Yani tur, oyuncunun zaten okuduğu şeyi
            // 180 saniye boyunca tekrar ediyordu.
            //
            // `§3.2`: tutorial'da maliyet eşiği para değil ÇABA + ZAMAN + KAFA
            // KARIŞIKLIĞI. Bu tur ilk oturumda İKİ TÖRENİ birden yiyordu
            // (dōjō 8,2 sn + FOUNDER 15 sn).
            //
            // Kendini göstermeyen TEK mekanizma swipe = dash'tir ve onu
            // `lfa.game` gövdesi ZATEN taşıyor.
            //
            // YAN KAZANÇ (plan B6): tap zone'daki dört anchor ölü koda döndü ve
            // silindi — LFA tap-zone riski (iki revert geçmişi) SIFIRLANDI.
            //
            // Onegetsu'nun "+10 combo" ayrıntısı EL KİTABINA aittir
            // (`LFATutorialView`), zorunlu tura değil: performans ÖNCESİ sayı
            // vermek 6. Kural'ın ihlalidir ve silinen adım bunu yapıyordu.
            return [
                CoachmarkStep(
                    anchorID: "lfa.game",
                    title: "Focus Chamber",
                    // 6. KURAL — performans ÖNCESİ sayı verilmez ("+1"/"+3"
                    // doğrudan tersiydi). "Ask how, then ask again" ürünün
                    // adının kendisidir (LASER FOCUS AGAIN = tekrar sor) ve
                    // LFAPlayView'ın +1.0s'te bastığı "ask. how?" ile aynı ses.
                    body: "Tap anywhere. Swipe to dash. Don't count — the chamber counts for you. Ask how, then ask again."
                ),
            ]
        case .terminal:
            return [
                CoachmarkStep(
                    anchorID: "terminal.pair",
                    title: "Choose Your Pair",
                    body: "Tap here to pick which in-game item pair you want to trade."
                ),
                CoachmarkStep(
                    anchorID: "terminal.swap",
                    title: "Buy or Sell",
                    body: "Tap the ↕ button at the top of this card to flip between buying (green) and selling (red).",
                    scrollID: "itemSection"
                ),
                CoachmarkStep(
                    anchorID: "terminal.items",
                    title: "Your Trade",
                    body: "These cards show what you pay and what you receive.",
                    scrollID: "itemSection"
                ),
                CoachmarkStep(
                    anchorID: "terminal.action",
                    title: "Amount & Execute",
                    body: "Type the quantity on the keypad, then Execute. Everything is in-game — virtual currency only.",
                    scrollID: "actionPanel"
                ),
                CoachmarkStep(
                    anchorID: "terminal.store",
                    title: "Store & Market",
                    body: "Browse virtual items and the Marketplace down here.",
                    scrollID: "storeSection"
                ),
            ]
        case .pro:
            return [
                CoachmarkStep(
                    anchorID: "pro.coin",
                    title: "Pick a Coin",
                    body: "Switch between BTC, ETH and SOL markets."
                ),
                CoachmarkStep(
                    anchorID: "pro.chart",
                    title: "Live Chart",
                    body: "Price, timeframes and the candle chart. Live data via public market data feeds (e.g. Binance) — virtual money, no real trading.",
                    scrollID: "proChart"
                ),
                CoachmarkStep(
                    anchorID: "pro.attack",
                    title: "Attack — Short",
                    body: "Tap A to open a Short — you profit if the price falls. In-game, 2–50x leverage.",
                    scrollID: "proAction"
                ),
                CoachmarkStep(
                    anchorID: "pro.action",
                    title: "Action — Realize",
                    body: "The middle Action button realizes (closes) all your open positions at the current price.",
                    scrollID: "proAction"
                ),
                CoachmarkStep(
                    anchorID: "pro.reinforce",
                    title: "Reinforce — Long",
                    body: "Tap R to open a Long — you profit if the price rises. In-game, 2–50x leverage.",
                    scrollID: "proAction"
                ),
                CoachmarkStep(
                    anchorID: "pro.tabs",
                    title: "Your Trades",
                    body: "Your open positions, pending orders and history live here.",
                    scrollID: "listAnchor"
                ),
            ]
        case .streak:
            return [
                CoachmarkStep(
                    anchorID: "streak.hero",
                    title: "Your Streak",
                    body: "One activity a day keeps it: an LFA chain, a closed position, or a Daily Operation."
                ),
                CoachmarkStep(
                    anchorID: "streak.drop",
                    title: "Drop Boost",
                    body: "Streak makes combo grow faster inside Omegatsu — and combo is what lifts drop odds.",
                    scrollID: "streak.drop"
                ),
                CoachmarkStep(
                    anchorID: "streak.play",
                    title: "Keep It Going",
                    body: "Jump into LFA and finish today's chain before midnight.",
                    scrollID: "streak.play"
                ),
            ]
        case .forge:
            return [
                CoachmarkStep(
                    anchorID: "forge.hero",
                    title: AppLocale.t("page.quantumForge"),
                    body: "Sacrifice duplicate items to push your gear toward Ancient and Primal tiers."
                ),
                CoachmarkStep(
                    anchorID: "forge.guide",
                    title: "Know the Odds",
                    body: "Tap “How it works” — every attempt shows its exact success rate, and there's always a 100% guaranteed path."
                ),
            ]
        case .activity:
            // Dalga 4 P5a — sıra hero→nav→CORE: tur oyunun kalbinin
            // ÜSTÜNDE biter; "Got it" sonrası parmak bir sonraki hamlenin
            // yanında, first-tap hint scrim altında değil görünür yanar.
            return [
                CoachmarkStep(
                    anchorID: "activity.hero",
                    title: "Your Hub",
                    body: "Your profile, your Virtual $ and current streak — all at a glance."
                ),
                CoachmarkStep(
                    anchorID: "activity.nav",
                    title: "Jump In",
                    body: "Shortcuts to LFA, the Market and today's Challenge.",
                    scrollID: "activity.nav"
                ),
                CoachmarkStep(
                    anchorID: "activity.core",
                    title: "LFACore",
                    body: "Quick-play your combo right here — tap, Ultimate and Omegatsu without leaving this screen.",
                    scrollID: "activity.core"
                ),
            ]
        case .profile:
            return [
                CoachmarkStep(
                    anchorID: "profile.wallet",
                    title: "Your Wallet",
                    body: "Your Virtual $. Tap to open the wallet and see your history."
                ),
                CoachmarkStep(
                    anchorID: "profile.inventory",
                    title: "Inventory",
                    body: "All your items and equipped gear live here."
                ),
            ]
        case .wallet:
            return [
                CoachmarkStep(
                    anchorID: "wallet.balance",
                    title: "Your Balances",
                    body: "Virtual $ and Gold — all virtual, in-game currency."
                ),
                CoachmarkStep(
                    anchorID: "wallet.barbell",
                    title: "Barbell Strategy",
                    body: "Toggle Barbell to enable in-game Pro trading.",
                    scrollID: "wallet.barbell"
                ),
            ]
        case .inventory:
            return [
                CoachmarkStep(
                    anchorID: "inventory.summary",
                    title: "Your Arsenal",
                    body: "Everything you've earned lives here. Tap the ⓘ to read the tier ladder — Standard to Primal."
                ),
                CoachmarkStep(
                    anchorID: "inventory.filters",
                    title: "Filter by Tier",
                    body: "Chips narrow the list by tier. Masters are your permanent buff relics."
                ),
            ]
        case .cryptoEquip:
            return [
                CoachmarkStep(
                    anchorID: "equip.slots",
                    title: "Equip Your Keyboard",
                    body: "Tap an empty slot and pick your Keyboard from the list. A Keyboard must be equipped in a Crypto slot to open positions."
                ),
                CoachmarkStep(
                    anchorID: "equip.hero",
                    title: "Leverage",
                    body: "Your leverage equals the Keyboard's level + 1 — level 0 starts you at 1x. In-game trading, virtual currency only."
                ),
            ]
        case .chainBadge:
            // Anchor'sız (native tab bar işaretlenemez) → overlay tam-dim +
            // kart alt kenara pinlenir (rect nil yolu) — kart rozetin dibinde.
            return [
                CoachmarkStep(
                    anchorID: "chain.badge",
                    title: "Today's Chain Waits",
                    body: "The ! on LFA is today's unfinished chain."
                ),
            ]
        case .secondTap:
            // Anchor'sız (native tab bar işaretlenemez) → overlay tam-dim +
            // kart alt kenara pinlenir (rect nil yolu) — kart sekmelerin dibinde.
            //
            // 🔴 BU KAYIT BİR DENETİM BULGUSUNU KAPATIYOR (2026-08-22, PK-doktrin-13).
            // Denetim `secondtap.lfa/.terminal/.pro` anchorID'lerinin hiçbir yerde
            // `.coachmarkAnchor(...)` ile KAYITLI OLMADIĞINI ölçtü ve bunu "spotlight
            // kayboldu" kusuru sandı; önerilen düzeltme anchor'ları `.tabItem { }`
            // içine koymaktı. UYGULANMADI, çünkü ölçüm doğru, TEŞHİS yanlıştı:
            //   • `.tabItem { }` gövdesi UITabBarItem'a (image + text) çevrilir;
            //     içindeki GeometryReader SwiftUI ağacına MOUNT EDİLMEZ →
            //     preference hiç yayılmaz. Nöbet yeşil yanar, çalışan hiçbir şey
            //     değişmez: aracın başarısızlığı başarısıyla aynı şekle sahip olur.
            //   • Anchor `.tabItem` DIŞINA (NavigationStack'e) konursa TÜM SAYFA
            //     hedef olur; dim deliği ekranı yutar, kart üste kaçar — bugünkü
            //     hâlden KÖTÜ. Ayrıca kök TabView'a yeni preference yayıcı ekler
            //     (build 71-78 AttributeGraph donması sınıfı).
            // Yani nil-rect BU YÜZEYİN DOĞRU YOLU. `.chainBadge` aynı kararı zaten
            // taşıyordu; eksik olan anchor değil, BU KAYITTI — üç kapsül de tab
            // bar'ı hedefler ve kart 110pt alt padding'le rozetlerin dibine oturur.
            // tools/numbers/tab_gorunurluk_guard.py bu satırı ("Anchor'sız") arar:
            // silinirse nöbet kırmızı yanar, çünkü kayıtsız anchor'ın SEBEBİ
            // ortadan kalkmış olur.
            return [
                CoachmarkStep(
                    anchorID: "secondtap.lfa",
                    title: "LFA, Again",
                    body: "A second tap on LFA opens your Hub."
                ),
                CoachmarkStep(
                    anchorID: "secondtap.terminal",
                    title: "Terminal, Again",
                    body: "A second tap flips buy ↔ sell."
                ),
                CoachmarkStep(
                    anchorID: "secondtap.pro",
                    title: "Pro, Again",
                    body: "A second tap cycles the coin."
                ),
            ]
        case .chainSurface:
            return [
                CoachmarkStep(
                    anchorID: "chain.surface",
                    // Notasyonun kendisi doktrin metnidir ([K]) — iki dilde EN.
                    title: "You Stand Inside the Chain",
                    body: "The title reads the doctrine: LFA( ItemTerminal( CryptoMarket ) )."
                ),
            ]
        }
    }
}

// MARK: - Anchor kutusu (kare-başı yayının TEK abonesi · 2026-09-06 · 20.43)

/// Anchor frame'lerini TAŞIYAN dar gözlemlenebilir.
///
/// ═══ NEDEN AYRI BİR NESNE ════════════════════════════════════════════════
/// Frame'ler `TutorialCoordinator`ın alanıydı ve `updateAnchorFrames` tur
/// AKTİFKEN her karede `coordinator.objectWillChange.send()` yolluyordu.
/// Koordinatörün 14 abonesi var (11'i AYNI ZAMANDA anchor ÜRETİCİSİ) →
/// yayın → gövde yeniden değerlendirme → yeni preference → yayın. Tur
/// açıkken NewTerminalView + CryptoView + LFAPlayView (~4.200 satır) her
/// karede yeniden değerlendiriliyordu (120Hz = 8,33 ms bütçe).
///
/// Kutu bu zinciri KESER: kare-başı yayın YALNIZ bu nesneye gider ve tek
/// abonesi `CoachmarkOverlayGovde`dir (spotlight — zaten taze frame İSTER,
/// ve anchor ÜRETMEZ, yani yankı yok). Koordinatör yayını ADIM başına
/// kalır (start/next/complete).
///
/// ⚠ `frames` bilinçli olarak `@Published` DEĞİL: scroll tur KAPALIYKEN de
/// her karede frame üretir; `@Published` olsaydı overlay tur yokken de her
/// karede yeniden değerlendirilirdi. Yayın elle ve YALNIZ tur aktifken.
@MainActor
final class CoachmarkAnchorBox: ObservableObject {
    private(set) var frames: [String: CGRect] = [:]

    /// `yayinla` = tur aktif mi. Kapalıyken frame SAKLANIR ama kimse
    /// uyandırılmaz (turun ilk karesi güncel haritayı hazır bulur).
    func guncelle(_ yeni: [String: CGRect], yayinla: Bool) {
        frames = yeni
        if yayinla { objectWillChange.send() }
    }
}

// MARK: - Coordinator (state machine + persistence)

@MainActor
final class TutorialCoordinator: ObservableObject {
    @Published private(set) var activeScreen: CoachmarkScreen? {
        // Observation'sız gate aynası — bkz. CelebrationExclusion.
        didSet { CelebrationExclusion.coachmarkActive = activeScreen != nil }
    }
    @Published private(set) var stepIndex: Int = 0
    /// Her adım değişiminde (start/next) artar. Scrollable ekranlar bunu dinleyip
    /// mevcut step'in `scrollID`'sine programatik kayar (tur dim'i kullanıcı
    /// scroll'unu bloke ettiği için fold-altı hedefler bu sayede görünür olur).
    @Published private(set) var scrollToken: Int = 0

    /// Anchor global frame'leri AYRI bir kutuda (20.43). `@Published` DEĞİL
    /// ve olmamalı: kutunun yayını buraya SIÇRAMAZ, yoksa kare-başı yayın
    /// 14 abonenin tamamına geri dönerdi. Referans sabittir (`let`).
    let anchorKutusu = CoachmarkAnchorBox()

    func updateAnchorFrames(_ frames: [String: CGRect]) {
        // Yayın YALNIZ kutuya (tek abone: overlay gövdesi). Koordinatörün
        // kendi yayını ADIM başına kalır.
        anchorKutusu.guncelle(frames, yayinla: isActive)
    }

    private let donePrefix = "coach_"
    private func doneKey(_ s: CoachmarkScreen) -> String { donePrefix + s.rawValue + "_done" }
    private func isDone(_ s: CoachmarkScreen) -> Bool { UserDefaults.standard.bool(forKey: doneKey(s)) }
    private func setDone(_ s: CoachmarkScreen) { UserDefaults.standard.set(true, forKey: doneKey(s)) }

    var steps: [CoachmarkStep] { activeScreen?.steps ?? [] }
    var currentStep: CoachmarkStep? {
        let s = steps
        return s.indices.contains(stepIndex) ? s[stepIndex] : nil
    }
    var isActive: Bool { activeScreen != nil }
    var isLastStep: Bool { stepIndex >= steps.count - 1 }

    /// İlk-giriş tetikleyici. Done flag + zaten-aktif kontrolü içeride.
    /// Caller runtime gate'leri (disclaimer/omegatsu) kendi sağlar.
    /// 0.45s gecikme: layout otursun, anchor'lar resolve olabilsin.
    func startIfNeeded(_ screen: CoachmarkScreen) {
        guard activeScreen == nil, !isDone(screen) else { return }
        let target = screen
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 450_000_000)
            // MONEY IN öncelik zinciri: Welcome Carousel bekliyor/görünüyorsa
            // tutorial ONDAN SONRA başlar (bayrak yalnız yeni-kullanıcı
            // akışında true olur; mevcut kullanıcılarda döngüye hiç girilmez).
            var waitBudget = 180
            while CelebrationExclusion.welcomeCarouselBlocking, waitBudget > 0 {
                waitBudget -= 1
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            guard let self, self.activeScreen == nil, !self.isDone(target) else { return }
            self.stepIndex = 0
            self.activeScreen = target
            self.scrollToken += 1
            self.reportStep(target, 0)
        }
    }

    /// Force start (TutorialHub "tekrar izle" — done flag'i yok sayar).
    func start(_ screen: CoachmarkScreen) {
        stepIndex = 0
        activeScreen = screen
        scrollToken += 1
        reportStep(screen, 0)
    }

    func next() {
        guard let screen = activeScreen else { return }
        if stepIndex + 1 < screen.steps.count {
            SFXManager.shared.playEnhanced(ActionSound.step)
            stepIndex += 1
            scrollToken += 1
            reportStep(screen, stepIndex)
        } else {
            complete()
        }
    }

    /// Skip = turu bitir + done işaretle (bir daha açılmaz).
    func skip() {
        // Yalnız ÖLÇÜM için: "bitirdi" ile "atladı" veride ayrılabilsin.
        // Davranış aynen korunur (skip hâlâ complete()'e düşer).
        exitWasSkip = true
        complete()
    }

    func complete() {
        if activeScreen != nil { SFXManager.shared.playEnhanced(ActionSound.step) }
        if let screen = activeScreen {
            reportDone(screen, stepIndex, skipped: exitWasSkip)
            setDone(screen)
        }
        exitWasSkip = false
        activeScreen = nil
        stepIndex = 0
    }

    // MARK: - Ölçüm (2026-08-06 — saf gözlem, akış değişmez)

    /// Turun HANGİ ADIMINDA bırakıldığı ilk oturumun en somut drop-off
    /// sinyallerinden biri; bugüne dek bu dosyada tek satır telemetri yoktu.
    /// Anonim kanal: tur ilk kez auth sonrası açılıyor olsa da aynı hat
    /// kullanılır ki huninin tamamı TEK zaman ekseninde okunabilsin.
    /// İsimlendirme: `coachmark_step_3` değil → `coachmark_step` + `ix`.
    ///
    /// YAYINSIZ (`@Published` değil): tur state'ine yeni bir gözlemci bağı
    /// eklemez, dolayısıyla hiçbir view yeniden çizilmez.
    private var exitWasSkip = false

    private func reportStep(_ screen: CoachmarkScreen, _ index: Int) {
        FunnelTelemetry.shared.emit(
            .coachmarkStep,
            props: ["screen": screen.rawValue, "ix": String(index)]
        )
    }

    private func reportDone(_ screen: CoachmarkScreen, _ index: Int, skipped: Bool) {
        FunnelTelemetry.shared.emit(
            .coachmarkDone,
            props: [
                "screen": screen.rawValue,
                "ix": String(index),
                "how": skipped ? "skip" : "finish",
            ]
        )
    }

    /// Tüm ekranların done flag'lerini sıfırla (Faz 3 "tekrar izle / skip-all" için).
    func resetAllFlags() {
        for s in CoachmarkScreen.allCases {
            UserDefaults.standard.removeObject(forKey: doneKey(s))
        }
    }
}

// MARK: - Overlay (root mount: dim + spotlight + kart)

/// Kök montaj noktası. YALNIZ koordinatörü ortamdan alır ve anchor kutusunu
/// gövdeye ELDEN geçirir — bu sarmalayıcı adım başına (start/next/complete)
/// yeniden değerlendirilir, kare başına DEĞİL.
struct CoachmarkOverlayView: View {
    @EnvironmentObject private var coachmark: TutorialCoordinator

    var body: some View {
        CoachmarkOverlayGovde(anchorlar: coachmark.anchorKutusu)
    }
}

/// Spotlight gövdesi — kare-başı yayının TEK alıcısı (`anchorlar`).
struct CoachmarkOverlayGovde: View {
    /// Kare başına yayın buraya gelir; anchor ÜRETMEDİĞİ için yankı yok.
    @ObservedObject var anchorlar: CoachmarkAnchorBox
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var lfaStore: LFAStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Doctrine threads the chrome — yardım spotlight'ı da kuşandığın doktrinin
    // sesiyle konuşur (spotlight halkası + adım noktaları + buton + kart accent'i).
    // Kuşanılmamışsa brandCyan (nötr) — sıfır regresyon.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var coachAccent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    @State private var pulse: CGFloat = 1.0

    // omegatsuResult aktifken overlay gizlenir (RDL overlay exclusion). active
    // değilken hit-test KAPALI → alttaki oyun bit-for-bit tıklanabilir kalır.
    private var shouldShow: Bool { coachmark.isActive && lfaStore.omegatsuResult == nil }

    // Buton etiketleri (İleri/Atla/Anladım) için dil — disclaimer pattern'i.
    private var isTR: Bool { (UserDefaults.standard.string(forKey: "app_language") ?? "en") == "tr" }

    var body: some View {
        GeometryReader { geo in
            content(geo)
        }
        .ignoresSafeArea()
        .allowsHitTesting(shouldShow)
    }

    @ViewBuilder
    private func content(_ geo: GeometryProxy) -> some View {
        if shouldShow, let step = coachmark.currentStep {
            // Global frame -> overlay-local koordinat (overlay tam ekran ama
            // safe-area/insets farkına karşı açık çeviri güvenli).
            let overlayGlobal = geo.frame(in: .global)
            let rect: CGRect? = anchorlar.frames[step.anchorID]?
                .offsetBy(dx: -overlayGlobal.minX, dy: -overlayGlobal.minY)
            ZStack(alignment: .topLeading) {
                dim(rect: rect, size: geo.size)
                if let r = rect { glowRing(rect: r) }
                cardLayer(step: step, rect: rect, size: geo.size)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .transition(.opacity)
            // reduce-motion: spotlight'ın adımlar arası kayması anlık olur.
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: coachmark.stepIndex)
            .onAppear { startPulse() }
            .onDisappear { stopPulse() }
        }
    }

    // Dim scrim + hedef frame'de "delik" (destinationOut). Tap → next().
    private func dim(rect: CGRect?, size: CGSize) -> some View {
        ZStack {
            Rectangle().fill(Color.black.opacity(0.9))
            if let r = rect {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .frame(width: r.width + normalizeWidth(16), height: r.height + normalizeWidth(16))
                    .position(x: r.midX, y: r.midY)
                    .blendMode(.destinationOut)
            }
        }
        .frame(width: size.width, height: size.height)
        .compositingGroup()
        .contentShape(Rectangle())
        .onTapGesture { coachmark.next() }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    // Parlak halka (spotlight). scaleEffect pulse — frame'den SONRA, position'dan
    // ÖNCE (halka kendi merkezi etrafında nefes alsın, ekran merkezi değil).
    private func glowRing(rect: CGRect) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(coachAccent, lineWidth: 2)
            .frame(width: rect.width + normalizeWidth(16), height: rect.height + normalizeWidth(16))
            .scaleEffect(reduceMotion ? 1.0 : pulse)
            .shadow(color: coachAccent.glowShadow(), radius: 12)
            .position(x: rect.midX, y: rect.midY)
            .allowsHitTesting(false)
    }

    // Açıklama kartı — hedef üst-yarıdaysa altta, alt-yarıdaysa üstte pinlenir
    // (kendi hedefini ASLA kapatmaz). Edge-pinned → ölçüm gerekmez, taşmaz (SE-safe).
    private func cardLayer(step: CoachmarkStep, rect: CGRect?, size: CGSize) -> some View {
        let pinBottom = (rect?.midY ?? size.height / 2) < size.height * 0.55
        return VStack(spacing: 0) {
            if pinBottom { Spacer(minLength: 0) }
            card(step: step, maxWidth: min(size.width - normalizeWidth(32), normalizeWidth(320)))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, pinBottom ? 0 : normalizeHeight(70))
                .padding(.bottom, pinBottom ? normalizeHeight(110) : 0)
            if !pinBottom { Spacer(minLength: 0) }
        }
        .frame(width: size.width, height: size.height)
    }

    private func card(step: CoachmarkStep, maxWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(4)) {
                ForEach(0..<coachmark.steps.count, id: \.self) { i in
                    Circle()
                        .fill(i == coachmark.stepIndex ? coachAccent : Color.brandMuted.opacity(0.3))
                        .frame(width: normalizeWidth(6), height: normalizeWidth(6))
                }
                Spacer(minLength: 0)
                // Adım sayacı stepIndex + 1 → zaten 1'den başlıyor (ZERO LAW
                // uyumlu, ek geçit gerekmiyor). Salt stil: mono/tracked,
                // doktrin accent'inde.
                Text("\(coachmark.stepIndex + 1)/\(coachmark.steps.count)")
                    .rdlYazi(.satir)
                    .monospacedDigit()
                    .foregroundStyle(coachAccent.opacity(0.7))
            }
            .animation(.easeOut(duration: 0.18), value: coachmark.stepIndex)

            Text(step.displayTitle)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(step.displayBody)
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: normalizeWidth(12)) {
                // his:[YOK] — turu atlama — didaktik duvar yasağı gereği atlamak ucuz olmalı; his onu bir karar gibi ağırlaştırır.
                Button { coachmark.skip() } label: {
                    Text(isTR ? "Atla" : "Skip")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                Spacer()
                Button { coachmark.next() } label: {
                    Text(coachmark.isLastStep ? (isTR ? "Anladım" : "Got it") : (isTR ? "İleri" : "Next"))
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(IdentitySet(rawValue: wornRaw) == nil ? Color.rdlVurguUstu : Color.inkOnGold)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.vertical, normalizeHeight(8))
                        .background(Capsule().fill(coachAccent))
                        .skTekSatir()
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }
            .padding(.top, normalizeHeight(2))
        }
        .padding(normalizeWidth(16))
        .frame(width: maxWidth, alignment: .leading)
        .cardStyle(cornerRadius: 16, accent: coachAccent, fill: TemaYonetici.ortak.etkinTema == .pro ? .colorSurfaceDark : .rdlDerinlik)
        .shadow(color: Color.black.opacity(0.4), radius: 16, y: 6)
    }

    // MARK: - Pulse lifecycle (RDL §animation lifecycle)

    private func startPulse() {
        guard !reduceMotion else { return }
        withAnimation(RDLMotion.honest(.easeInOut(duration: 1.2).repeatForever(autoreverses: true))) {
            pulse = 1.06
        }
    }

    private func stopPulse() {
        var snap = Transaction()
        snap.disablesAnimations = true
        withTransaction(snap) { pulse = 1.0 }
    }
}

// MARK: - Replay button ("i" — turu yeniden başlat)

/// Her tur ekranının header'ına konan küçük "i" butonu. Basınca o ekranın
/// coachmark turunu BAŞTAN oynatır (`start` = done-flag'i yok sayar). RDL.
struct CoachmarkReplayButton: View {
    let screen: CoachmarkScreen
    /// X60-547d · simgenin kutudaki yeri (`RDLInfoButton.ikonHizasi`).
    var ikonHizasi: Alignment = .center
    @EnvironmentObject var coachmark: TutorialCoordinator

    var body: some View {
        // Gövde RDLInfoButton'a taşındı (Adım 0) — tek ⓘ reçetesi; bu sarmalayıcı
        // yalnız coachmark bağlamını bağlar. Sıfır görsel fark.
        RDLInfoButton(ikonHizasi: ikonHizasi, accessibility: AppLocale.t("coachmark.replay.a11y")) {
            coachmark.start(screen)
        }
    }
}
