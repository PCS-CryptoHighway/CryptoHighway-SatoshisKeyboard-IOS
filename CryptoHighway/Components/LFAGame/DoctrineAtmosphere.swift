//
//  DoctrineAtmosphere.swift
//  CryptoHighway
//
//  Doktrin DÜNYASININ hafif, tüm-sayfa versiyonu (kullanıcı: "LFA sayfasındaki
//  görsel+renk dönüşümünü tüm sayfalarda aktifleştir"). Her sayfanın ZEMİNİ
//  kuşandığın doktrinin renk-dünyasına döner — chrome/UI authentic cyan kalır
//  (okunur), ama ATMOSFER senin doktrinin: Still Dōjō altın / Storm cyan /
//  Forge turuncu. Doktrin değişince tüm oyunun havası dönüşür.
//
//  Perf: FocusChamberEnvironment'ın aksine STATİK — repeatForever/particle/motif
//  YOK (StarfieldBackdrop dersi: çok yüzey × animasyon = donma). Yalnız doktrin
//  renk-derecelendirmesi + ölçülü accent glow + vinyet. Tam yaşayan dünya LFA
//  KALBİNDE kalır. Kuşanılmamışsa nötr colorTabBar (mevcut görünüm birebir).
//  allowsHitTesting(false) — içerik/scroll'a temassız.
//

import SwiftUI

struct DoctrineAtmosphere: View {
    /// Geriye-uyumluluk için kabul edilir ama KULLANILMAZ — atmosfer artık
    /// identityAmbienceLine'ı REAKTİF okur (@AppStorage). Böylece doktrin
    /// değişince/TEMİZLENİNCE tüm ekranların atmosferi ANINDA güncellenir
    /// (kullanıcı: item çıkarınca eski doktrin teması takılı kalıyordu —
    /// imperatif okuma re-render'a kadar güncellenmiyordu).
    var worn: IdentitySet? = nil
    /// Atmosfer yoğunluğu — data-yoğun sayfalarda daha sakin (0.6), hero
    /// sayfalarda tam (1.0). Okunabilirlik için ayarlanabilir.
    ///
    /// ⚠️ ÖLÇÜLDÜ 2026-08-24 — **PARAMETRE PRATİKTE ÖLÜ.**
    /// `DoctrineAtmosphere(` çağrısı: **87** · `intensity:` geçiren: **2**
    /// (`ThresholdBackdrop` 0.85 · `Market` 0.6 — ve `Market.swift` zaten
    /// mühürlü ölü yüzey). Yani %97,7 çağrı varsayılan `1.0`'da; "atmosfer
    /// şiddeti" diye bir eksen kodda **var görünüyor, yok**.
    ///
    /// 🔴 BU TURDA DAVRANIŞ DEĞİŞTİRİLMEDİ, YALNIZ ÖLÇÜLDÜ. Sebebi:
    /// bir "mastery → intensity" ekseni açmak (Ryu #12 `PathMastery`) **85
    /// çağrı yerine dokunmak** demektir ve o ayrı bir dalgadır. Kapsamı
    /// ölçmeden bir eksen açmak, ölçmek değildir.
    ///
    /// 🔓 EKSEN AÇILIRSA ÖN KOŞUL: önce hangi yüzeyin hangi şiddeti hak
    /// ettiği YAZILI olmalı (hero/oda/şerit ↔ 1.0/0.7/0.4 gibi), sonra 85
    /// çağrı yeri tek turda hizalanmalı. Parça parça geçiş, aynı ekranda iki
    /// farklı şiddet üretir — bu, kaldırmaktan kötüdür.
    ///
    /// ═══ 2026-08-24 · YUKARIDAKİ MÜHÜR HÂLÂ GEÇERLİ, AMA EKSEN İKİ TANE ═══
    /// Ryu #12 iki AYRI ekseni tek parametreye yıkmıştı ve o yüzden pahalı
    /// görünüyordu. Ayrıldılar:
    ///
    ///   · **YÜZEY ekseni** (hero/oda/şerit) → `intensity` parametresi.
    ///     HÂLÂ MÜHÜRLÜ, hâlâ 85 çağrı yerine dokunmak demek, ve yukarıdaki
    ///     ön koşul aynen durur. BU TURDA DA AÇILMADI.
    ///
    ///   · **USTALIK ekseni** (kim kazandı) → `ustalikCarpani`, aşağıda.
    ///     Çağrı yerlerine SIFIR dokunuşla açıldı, çünkü `identitySetComplete`
    ///     köprüsü ÖLÜ BAĞLAR dalgasında indi: bileşen ustalığı kendi okur,
    ///     kimse ona parametre geçirmez. Mührün korktuğu risk ("parça parça
    ///     geçiş, aynı ekranda iki farklı şiddet") burada YAPISAL OLARAK
    ///     imkânsız — tek kaynak, tüm yüzeyler aynı anda döner.
    ///
    /// İkisi ÇARPIM olarak birleşir (`etkinSiddet`), yani yüzey ekseni bir
    /// gün açılırsa ustalık onun ÜSTÜNE biner, yerine geçmez.
    var intensity: CGFloat = 1.0
    /// Kenar vinyeti — full-screen zeminde derinlik verir AMA ince şerit/panel
    /// (sticky sekme başlığı gibi) zeminlerinde kararan köşeler "yamalı kutu"
    /// gibi görünür. Bounded şeritlerde false geç: gradyan + accent glow (görünür
    /// tema) kalır, vinyet-kutusu gitmez.
    var showVignette: Bool = true

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var activeWorn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    // MARK: - Ustalık ekseni (Ryu #12 — dünyayı KAZANILMIŞLIK yükseltir)

    /// 5/5 set köprüsü — `SetCompletionHost.refreshSetCompleteBridge` yazar,
    /// `UserViewModel.userItems` didSet'inde tazelenir. VM istemez
    /// (`identityAmbienceLine` köprüsünün birebir aynı deseni).
    @AppStorage(IdentitySet.setCompleteKey) private var setTam: Bool = false
    /// Bayrağın HANGİ hat için yazıldığı. Hat eşleşmiyorsa bayrak BAYATTIR.
    @AppStorage(IdentitySet.setCompleteForKey) private var setHat: String = ""

    /// ⚠ ÜÇ KOŞUL BİRDEN — `IdentityTitleNameplate.earnedResolved` ile AYNI
    /// desen (bilerek: iki yüzey aynı gerçeği farklı okursa 5/5 oyuncu bir
    /// ekranda ustalığını görür, öbüründe göremez — [[feedback-ikiz-ekran]]).
    /// Bayat bayrak sessizce YÜKSELTMEZ: hat uyuşmazsa taban şiddete düşer.
    private var ustalikVar: Bool { setTam && !wornRaw.isEmpty && setHat == wornRaw }

    /// **1.14** — ölçülü. `PurchaseScreen` nötr kanonu: fark VAR ama
    /// "sanki kazanmışsın" demeyecek kadar sakin. Accent glow 0.22→0.251,
    /// wash 0.07→0.080, vinyet 0.38→0.433: dünya hem biraz daha aydınlık
    /// hem biraz daha derin.
    ///
    /// ⚠ 5/5 OLMAYAN İÇİN TAM 1.0 ⇒ **piksel-birebir aynı**. Prod ölçümü
    /// (2026-08-24): 29 doğrulanmış hesabın 4'ü 5/5 ⇒ oyuncuların ~%86'sı
    /// için bu değişiklik NO-OP'tur. Kimlik merdiveni yasası: her basamak
    /// bir öncekinin GÖRÜNÜR farkıdır — ama alt basamak fakirleşmez.
    private var ustalikCarpani: CGFloat { ustalikVar ? 1.14 : 1.0 }

    // MARK: - Zincir ekseni (Ryu #2 — SABIR da dünyayı yükseltir)

    /// LFA zincir streak'i — `LFAOmegatsuResultHost` yazar, salt-okuma.
    ///
    /// 🔴 PLANIN "yeni gözlemci gerektirir" HÜKMÜ ÇÜRÜDÜ (ölçüldü 2026-08-24).
    /// Ryu #2 streak eksenini *"bilerek alınmadı — yeni gözlemci gerektirir"*
    /// diye kapalı tutuyordu. Ama köprü ZATEN VAR ve **dört yüzey** onu böyle
    /// okuyor (`MainTabView` · `CaravanSection` · `TerminalCaravanView` ·
    /// `NotificationsSettingsView`). Emsalin gerekçesi de yazılı —
    /// `DoctrineInvestitureHost.journeyLine`: *"salt-okuma, environment
    /// dependency YOK → leaf-izolasyonu korunur."*
    /// ⇒ Yeni `@EnvironmentObject` YOK, yeni yayın YOK, `signalVM` YOK.
    @AppStorage("lfaLastChainStreak") private var zincir: Int = 0

    /// Eşikler SİHİRLİ SAYI DEĞİL — `StreakTier.milestones`ten türer
    /// (`[7, 30, 90, …]`). Rozet merdiveni değişirse atmosfer onunla birlikte
    /// döner; iki yerde iki farklı "anlamlı gün" tanımı doğmaz.
    ///
    /// ⚠ ZeroLaw: zincir 0 ⇒ TAM 1.0. Zincir kazanılmamışken dünyayı
    /// yükseltmek, `StreakBadge`in sıfırda rozet basma kusurunun ikizidir.
    /// ⚠ Ustalıkla ÇARPILIR ama tavanı birlikte aşmazlar: 1.14 × 1.10 = 1.254
    /// (nöbetin toplam tavanı 1.30). Ustalık KOLEKSİYONU, zincir SABRI ölçer —
    /// TME doktrininin iki ayrı ekseni, ve ikisi birden hak edilebilir.
    private var zincirCarpani: CGFloat {
        let esik = StreakTier.milestones
        guard esik.count >= 2 else { return 1.0 }
        if zincir >= esik[1] { return 1.10 }   // 30 gün
        if zincir >= esik[0] { return 1.05 }   // 7 gün
        return 1.0
    }

    /// Yüzey ekseni × ustalık ekseni × zincir ekseni. Tek okuma noktası —
    /// gradyanların hiçbiri ham `intensity`yi okumaz (nöbet bunu çiviler).
    private var etkinSiddet: CGFloat { intensity * ustalikCarpani * zincirCarpani }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let worn = activeWorn {
                    let c = Self.palette(worn)
                    // 1) Doktrin renk-derecelendirmesi (dünyanın rengi — doygun).
                    LinearGradient(
                        colors: [c.top, c.mid, c.bottom],
                        startPoint: .top, endPoint: .bottom
                    )
                    // 2) BASKIN accent glow — üstten güçlü (dünyanın ışığı).
                    RadialGradient(
                        colors: [c.accent.opacity(0.22 * etkinSiddet), c.accent.opacity(0.07 * etkinSiddet), .clear],
                        center: .top,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height) * 0.8
                    )
                    // 3) Tam-ekran accent WASH — doktrin rengi HER YERDE hissedilir
                    //    (kullanıcı: "atmosfer her yerde baskın olsun").
                    c.accent.opacity(0.07 * etkinSiddet)
                        .blendMode(.plusLighter)
                    // 4) İkinci glow — alt köşe (derinlik + doktrin baskınlığı).
                    RadialGradient(
                        colors: [c.accent.opacity(0.10 * etkinSiddet), .clear],
                        center: .bottomTrailing,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height) * 0.6
                    )
                    // 5) Kenar vinyet — içeriği merkeze toplar. Bounded şeritlerde
                    //    (showVignette=false) atlanır: kararan köşeler kutu yapar.
                    if showVignette {
                        RadialGradient(
                            colors: [.clear, .clear, Color.black.opacity(0.38 * etkinSiddet)],
                            center: .center,
                            startRadius: min(geo.size.width, geo.size.height) * 0.3,
                            endRadius: max(geo.size.width, geo.size.height) * 0.85
                        )
                    }
                } else {
                    // M1-E K1 (mimari notu §5.1 adım 3): kuşanmasız zemin temaya
                    // BAĞLI derinlik rolü — Pro'da bugünkü `colorTabBar`ın kendisi
                    // (`rdlDerinlik` Pro dalı), açık temalarda #F1F1F1. Kuşanılmış
                    // doktrin dalı KİMLİKTİR, temaya bağlanmaz (D5).
                    Color.rdlDerinlik
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // Doktrin dünya renkleri (FocusChamberEnvironment WorldConfig ile aynı damar).
    // FocusChamber ile BİREBİR paylaşılan üç durak M1-B1'de, ayrışan altı ara ton
    // M1-E E-1 süpürme (a)'da kanona alındı (değer birebir; D5: FocusChamber ile
    // birleşmez, fark görünür kalır).
    static func palette(_ set: IdentitySet) -> (top: Color, mid: Color, bottom: Color, accent: Color) {
        switch set {
        case .bushido: // Still Dōjō — sıcak altın
            return (Color.doktrinBushidoUst, Color.doktrinBushidoOrta, Color.doktrinBushidoAlt, set.accent)
        case .tempest: // Storm — yüklü cyan
            return (Color.doktrinTempestUst, Color.doktrinTempestOrta, Color.doktrinTempestAlt, set.accent)
        case .tetsu: // Forge — molten turuncu
            return (Color.doktrinTetsuUst, Color.doktrinTetsuOrta, Color.doktrinTetsuAlt, set.accent)
        }
    }
}

/// Sticky bar/şerit zemini — doktrin dünyasının DÜZ orta tonu (gradyan/glow/
/// vignette YOK). İnce sticky şeritte tam-atmosfer accent-glow'u ortada leke
/// yapıyor, `.ultraThinMaterial` ise koyu temada açık-gri "ucuz" bant oluyor.
/// Bu düz koyu doktrin tonu, sayfanın atmosfer zemininin o bölgedeki tonuyla
/// KAYNAŞIR → şerit görünmez olur, yalnız pill + seçili chip premium eleman
/// olarak kalır (merchant filtresi hissi). Opak → sticky scroll-altını gizler.
/// Worn yoksa nötr colorTabBar. Reaktif (@AppStorage) — doktrin değişince döner.
struct DoctrineBarTint: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    var body: some View {
        if let worn = IdentitySet(rawValue: wornRaw) {
            let c = DoctrineAtmosphere.palette(worn)
            ZStack {
                // Tab şeridi sayfada mid↔bottom arası bölgede → ikisinin ortalaması
                // en iyi kaynaşmayı verir (leke/band olmadan görünmez).
                c.bottom
                c.mid.opacity(0.5)
                c.accent.opacity(0.05).blendMode(.plusLighter)  // atmosfer wash'i eşle
            }
        } else {
            Color.rdlDerinlik   // M1-E K1: kuşanmasız şerit = derinlik rolü
        }
    }
}
