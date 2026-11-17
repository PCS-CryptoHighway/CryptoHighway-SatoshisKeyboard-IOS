//
//  SKAltNavigator.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  SK'nin alt navigatörü: beş dünyalı cam kapsül; kaydırınca Instagram gibi
//  KÜÇÜLÜR, kaybolmaz (Reader 2026-09-15 + 2026-09-25, ekran kaydıyla).
//
//  ═══ NEDEN SİSTEM ÇUBUĞU DEĞİL (ölçüldü, 2026-09-25) ══════════════════════
//  Reader'ın Instagram kaydı kare kare ölçüldü (736 kare, 59,98 fps, iPhone
//  Air 420×912 pt): kapsül 373 → 313 pt (×0,84), yükseklik 57 → 49, ikon
//  22 → 18,5 pt — merkezi sabit; BEŞ ikon da kalır; yukarı kaydırmanın ilk
//  karesinde büyümeye başlar (tepeye varmayı beklemez). Tablo `IOS/DURUM.md`.
//  iOS 26'nın `tabBarMinimizeBehavior(.onScrollDown)`u bunu YAPMAZ: yalnız
//  seçili sekmeyi bırakıp SOLA küçülür (Reader 19:0x: "sola değil"). Sistem
//  çubuğunun boyu UIKit'in elindedir, ölçeklenemez (`KayanNavigator.swift`
//  başlığı, 2026-09-15 — kanal o gün bunun için yazılmıştı, bugün bağlandı).
//  ⇒ Native `TabView` KALIR (yığınlar, seçim, `-sk_tekrar_probe`, fren, hepsi
//    `secim` bağlamasından geçer — `sk_kabuk_sozlesme_guard` Y4 aynen);
//    yalnız ÇUBUĞU gizlenir ve bu kapsül çizilir. Classic'in native çubuğu
//    ve `.onScrollDown`u aynen durur (`MainTabView.swift` 0 satır).
//  ⚠ `CustomTabBar.swift` (Chrome Dalga 6 mührü) "uygulama native TabView'da
//    KALIR" der; o karar Classic'indir ve bozulmadı. Burada ikinci bir
//    TabView değil, native TabView'ın üstünde bir yaprak var.
//
//  ═══ GEOMETRİ ═════════════════════════════════════════════════════════════
//  Bugün ekranda olan native iOS 26 kapsülü ölçüldü (karne, iPhone 18 Pro):
//  yükseklik 61 pt · yanlardan 22 pt · alt kenardan 22 pt. Aynı yer, aynı boy;
//  değişen yalnız küçülebilmesi. M0 `.tabbar.five` (62 · 10 · 20) aynı şeklin
//  taslağıydı; ölçü native'ten alındı çünkü Reader onu gördü.
//  Cam: HER iOS sürümünde SK camı — `.ultraThinMaterial` + `rdlCam` zemin +
//  `rdlCizgi` çerçeve (DERSLER KARAR 161 h, 2026-11-15 · X289; M0 `.tabbar`
//  panel %78 + bulanıklık, plan §0.3 Chrome cam tanımı, üst camla aynı rol).
//  Eski iOS 26 `glassEffect` (Liquid Glass) dalı kalktı: alttan geçen parlak
//  öğenin rengini alıp yazısını kırıyordu («LONG 25X AÇ» kapsülü yeşile
//  boyuyordu, `TF-2017-kanit/elle-deneme/27`). Ölçü native'ten alındı,
//  malzeme değil; tek satırla geri alınır. Seçili tuş: `.tb.sel` (M0) — tint rengi + %13 zemin. Yazı satır
//  metni rolü (gövde 12 px, cümle düzeni — dünya adları büyütülmez), ikon
//  `.title3` (semantik 20 pt).
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Oran `NavigatorKuculmesi.skKabuk.kucul` (0 tam · 1 küçük); geçiş oradan,
//  kanon `RDLMotion.panel` (yay 0,34 — videoya en yakın kanon süre; ölçüm
//  `KayanNavigator.swift` başlığı), jest başına en fazla bir. Tek abone.
//  Ölçek `1 − 0,16·kucul`, çapa MERKEZ: kapsül yerinde küçülür.
//

import SwiftUI

// MARK: - Sekme anahtarları (Environment)

/// Kapsülün dokunuşu kökün `secim` bağlamasına BU kapanışla ulaşır; görünen
/// dünya da Environment'tan okunur. Neden Environment, neden kardeş/alan
/// değil (2026-09-25, on üç build ölçüldü — iOS 27.0 simülatörü, UIKit
/// tabanlı `TabView`ın yanında): (1) `TabView`ın `safeAreaInset`ine konan
/// kapsül dokunuş almadı; (2) ZStack KARDEŞİ olarak alt hizalı kapsülün
/// gövdesi ilk çizimden sonra hiç koşmadı (aynı kardeş üst hizalıyken
/// canlıydı); (3) üst hizalı konunca bu kez KÖKÜN gövdesi koşmadı (dünya
/// değişmedi). Çözüm: kapsül İÇERİĞİN içinde yaşar — üst çubukla aynı yol
/// (`SKKabuk`, dünya kökü + itilen ekranlar, `safeAreaInset(edge: .bottom)`);
/// orada hem dokunuş hem güncelleme ölçüldü. Çekmecenin ☰ deseni
/// (`skCekmeceAc`) aynı yol.
private struct SKSekmeSecKey: EnvironmentKey {
    static let defaultValue: (SKDunya) -> Void = { _ in }
}
private struct SKSeciliDunyaKey: EnvironmentKey {
    static let defaultValue: SKDunya = .terminal
}

extension EnvironmentValues {
    var skSekmeSec: (SKDunya) -> Void {
        get { self[SKSekmeSecKey.self] }
        set { self[SKSekmeSecKey.self] = newValue }
    }
    /// Görünen dünya — kök yazar (`SKKokKabuk`), kapsül okur.
    var skSeciliDunya: SKDunya {
        get { self[SKSeciliDunyaKey.self] }
        set { self[SKSeciliDunyaKey.self] = newValue }
    }
}

struct SKAltNavigator: View {
    /// Görünen dünya (kökten Environment ile).
    @Environment(\.skSeciliDunya) private var dunya
    /// Dokunuş → kökün `secim` setter'ı (tekrar basış = `kendiTusu`, fren,
    /// haptik tek yerde; `sk_kabuk_sozlesme_guard` Y4).
    @Environment(\.skSekmeSec) private var sec
    @ObservedObject private var kuculme = NavigatorKuculmesi.skKabuk
    /// Sol tuşun adı modun adıdır (§0.3).
    @ObservedObject private var durum = SKKabukDurumu.ortak
    @EnvironmentObject private var router: MainFlowRouter
    @AppStorage("identityAmbienceLine") private var wornAmbienceRaw: String = ""
    // PULSE — dünya rozetinin kaynakları (I4-K2). Classic kökünün okuduğu
    // AYNI düşük frekanslı anahtarlar (`MainTabView` `activityPulseCount` ·
    // `lastChainTs` · `lastChainStreak`); yeni yayıncı aboneliği yok.
    @AppStorage(PulseLedger.activityBadgeKey) private var toplanacak: Int = 0
    @AppStorage("lfaLastChainTs") private var sonZincirTs: Double = 0
    @AppStorage("lfaLastChainStreak") private var sonZincirSeri: Int = 0
    // TI-K: Train nabzı (bekleyen karne + açık sinyal) — `PulseLedger.trainNabiz` (TI-4 kancası).
    @ObservedObject private var nabiz = PulseLedger.shared

    /// X412 (TF 2017 son tarama ✗2): AX1'de beş dünya adı birbirine değiyordu («Train KeyboardSignal») — her ad
    /// `skTekSatir`le KENDİ oranında küçülüyordu: «Keyboard» 0,76'ya inerken komşuları tam boyda kalıp hücresini
    /// dolduruyordu (rol kuralı: aynı rol aynı boy). Onay 294 · 1.d kalıbı (`TerminalNumpad` eylem etiketleri):
    /// EN GENİŞ adın ölçek 1'deki doğal eni (gizli kopya) ve hücre eninden TEK oran
    /// (`SKMetinSozlesmesi.ortakOran`, şerit merdiveni 1 · 0,92 · 0,84 · 0,76); beş ada birden `skYaziOlcegi` ile verilir.
    @State private var etiketDogal: CGFloat = 0
    @State private var etiketYuva: CGFloat = 0
    private var etiketOrani: CGFloat { SKMetinSozlesmesi.ortakOran(dogal: etiketDogal, yuva: etiketYuva) }

    /// Seçili tuşun rengi — Classic `MainTabView.currentTabTint`in üç dalı,
    /// SK rolleriyle (`SKKokKabuk.tabRengi` ile AYNI fonksiyon).
    private var tint: Color {
        SKKokKabuk.tabRengi(dunya, proCoin: router.proSelectedCoin,
                            buy: router.terminalIsBuyMode, worn: wornAmbienceRaw)
    }

    /// Kapsülün boyu — native ölçüsü (başlık).
    static let yukseklik: CGFloat = 61
    /// Alt kenardan uzaklık (ekran kenarı).
    static let altKenar: CGFloat = 22
    /// Yanlardan uzaklık.
    static let yanKenar: CGFloat = 22
    /// Küçülmüş hâlin oranı — ÖLÇÜLDÜ (Instagram kaydı, 736 kare): genişlik
    /// 373 → 313 pt (0,839), ikon 22 → 18,5 pt (0,84), ikon aralığı 284 → 238,5
    /// (0,84); yükseklik 57 → 49 (0,86). Tek oran: 0,84, çapa merkez.
    static let kucukOran: CGFloat = 0.84
    /// Kapsülün yanlardaki iç payı (hücreler bu payın içinde dizilir). X336: uç
    /// hücrelerin dokunma şekli bu payı da kapsar — dokunuş kapsülün iç kenarına dek.
    static let icPay: CGFloat = 4
    /// `safeAreaInset(edge: .bottom)` içinde: üstte 8 pt nefes, altta −12 pt
    /// (kapsül güvenli alanın 12 pt içine sarkar ⇒ native'in 22 pt'si:
    /// 34 − 12). Güvenli alanı olmayan cihazda sarkma ekran dışına düşmez:
    /// `SKAltKapsul` orada 8 pt kullanır.
    static let insetUst: CGFloat = 8
    static let insetAlt: CGFloat = -12
    /// X107: güvenli alanı olmayan cihazda (SE, ana tuşlu) kapsül ekran dibinden 8 pt yukarıda.
    /// Önce yorum böyle diyordu ama kod her cihazda −12 kullanıyordu → SE'de kapsül 12 pt ekran
    /// dışına sarkıyor, tuş yazıları dipte kesiliyordu (X97 kareleri).
    static let insetAltKenarsiz: CGFloat = 8
    /// Cihazın alt güvenli alanı (ana tuşlu cihazda 0). Pencere yoksa 0 sayılır: sarkmamak güvenli taraf.
    @MainActor static var altGuvenliAlan: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.bottom ?? 0
    }
    /// Kapsülün alt payı: güvenli alan varsa içine 12 pt sarkar, yoksa ekran dibinden 8 pt.
    @MainActor static var altPay: CGFloat { altGuvenliAlan > 0 ? insetAlt : insetAltKenarsiz }
    /// Kapsülün güvenli alan dibinin üstünde örttüğü yükseklik + nefes payı. Kaydırmayan,
    /// dibe oturan yüzeyin alt payı (LFA araç rayı, X97 #1). Kapsül ölçüsüyle tek kaynak.
    @MainActor static var ortuPayi: CGFloat { normalize(yukseklik + altPay + insetUst) }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SKDunya.allCases) { d in
                tus(d)
            }
        }
        .padding(.horizontal, normalizeWidth(Self.icPay))
        .frame(height: normalize(Self.yukseklik))
        // X412: ortak oranın iki ölçüsü — en geniş adın doğal eni (max) ve en dar hücre (min).
        .onPreferenceChange(SKSekmeAdiDogalEni.self) { etiketDogal = $0 }
        .onPreferenceChange(SKSekmeHucreEni.self) { etiketYuva = $0 }
        .background { cam }
        .padding(.horizontal, normalizeWidth(Self.yanKenar))
        // Çapa MERKEZ (ölçüldü: Instagram'da kapsül merkezi sabit — tam 858,5 ↔
        // küçük 858,75 pt; üst kenar 4 pt iner, alt kenar 4 pt çıkar).
        .scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor: .center)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(AppLocale.t("sk.sekme.navigator", value: "Main navigator"))
    }

    private func tus(_ d: SKDunya) -> some View {
        let secili = dunya == d
        let mod = durum.mod
        // His kökün `secim` setter'ında: dünya değişimi yön-ölçekli
        // (`.medium`/`.light`, Classic'in zincir haptiği), tekrar basış
        // `kendiTusu`de; fren yutunca his YOK (Reader 2026-09-24). Tuşa ikinci
        // bir titreşim eklemek her geçişi iki kez titretirdi (muafiyet 69 → 70).
        // his:[YOK]
        return Button {
            sec(d)
        } label: {
            VStack(spacing: normalize(4)) {
                // Semantik punto (`.title3` = 20 pt): Dynamic Type mandalı.
                Image(systemName: d.ikon(mod: mod))
                    .font(.title3)
                    .frame(height: normalize(22))
                    .overlay(alignment: .topTrailing) {
                        if let r = Self.rozet(d, toplanacak: toplanacak,
                                              seriRiskte: Self.seriRiskte(ts: sonZincirTs, seri: sonZincirSeri),
                                              trainNabiz: nabiz.trainNabiz) {
                            PulseMark(count: r.sayi, kind: r.tur)
                                .offset(x: normalizeWidth(6), y: -normalize(2))
                        }
                    }
                // Satır metni rolü (gövde · 400 · 12 px · kasasız) — ray
                // çipleriyle aynı seçim grameri, aynı renk kuralı (vurgu/soluk).
                // Büyük harf rolü (rozet) KULLANILMAZ (orkestra 2026-09-25):
                // dünya adları çevrilmez ve büyütülmez — `.textCase(.uppercase)`
                // TR yerelde "Signal"i "SİGNAL" yapıyordu; önceki biçim
                // (Classic ve native çubuk) cümle düzeni: Fun · Train · … · Pro.
                // X412: beş ada TEK oran (`etiketOrani`); ölçü kopyası ölçek 1'de, kısıtsız, çizilmez. Emsal gibi
                // yalnız `lineLimit(1)` (37. denetim: `skTekSatir`in `minimumScaleFactor`ı tabanda tek adı ayrıca
                // küçültürdü — Onay 294 1.d «tek tek minimumScaleFactor YOK»).
                Text(AppLocale.t(d.dilAnahtari(mod: mod), value: d.etiket(mod: mod)))
                    .rdlYazi(.satirMetni)
                    .environment(\.skYaziOlcegi, etiketOrani)
                    .lineLimit(1)
                    .background {
                        Text(AppLocale.t(d.dilAnahtari(mod: mod), value: d.etiket(mod: mod)))
                            .rdlYazi(.satirMetni)
                            .environment(\.skYaziOlcegi, 1)
                            .lineLimit(1)
                            .fixedSize()
                            .hidden()
                            .background(GeometryReader { g in
                                Color.clear.preference(key: SKSekmeAdiDogalEni.self, value: g.size.width)
                            })
                    }
            }
            .foregroundStyle(secili ? tint : Color.rdlSoluk)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(GeometryReader { g in
                Color.clear.preference(key: SKSekmeHucreEni.self, value: g.size.width)
            })
            .padding(.vertical, normalize(4))
            .background {
                if secili {
                    Capsule().fill(tint.opacity(0.13))
                }
            }
            // X336 · dokunma hücresi kapsülün dilimidir. `.plain` düğme yalnız
            // ÇİZİLEN içerikte (ikon + ad, seçiliyse hap) dokunuş alıyordu:
            // `maxWidth: .infinity` yerleşimi genişletir, dokunma şeklini değil;
            // hücrenin geri kalanı camın üstündeydi ve dokunuş camda yutuluyordu
            // (küçükken Fun'ın 22 pt solu ölü, RAPOR-AKIS N4). Hap ÖNCE çizilir
            // (boyu aynen), sonra hücre kapsülün tam boyunu alır ve şekli
            // dikdörtgendir; uç hücrede kapsülün iç payı da eklenir. Ölçek
            // çizimi ve dokunuşu birlikte küçültür: iki hâlde aynı dilim.
            .frame(maxHeight: .infinity)
            .contentShape(Self.hucreSekli(d))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? [.isSelected] : [])
        .accessibilityValue(rozetSesi(d))
    }

    // ── Dünya rozeti (I4-K2 · 1.3 `MainTabView.swift:149-184,454`) ──────────
    //
    // Classic sekme çubuğunda HER AN TEK rozet (ekonomi-guard #1): toplanacak
    // claim varsa SAYI, yoksa seri riskteyse "!". SK'de rozet, noktaya basan
    // oyuncunun aradığını BULACAĞI dünyada yanar (`PulseLedger` kuralı —
    // yanlış kapıyı gösteren nokta kusurdur):
    //   · claim sayısı → Pro (Activity ve Daily Challenge Pro rayında)
    //   · seri riskte  → Train (LFA zinciri Train › Dōjō'da)
    // Tek rozet kuralı korunur: claim varken "!" çizilmez.

    /// Saf karar — rozet hangi dünyada, hangi türde. TI-K (2026-10-08): Train
    /// nabzı (bekleyen karne · açık sinyal penceresi) seri uyarısından önce —
    /// sayı var; tek rozet kuralı aynen (claim varken Train'de hiçbir şey).
    static func rozet(_ d: SKDunya, toplanacak: Int, seriRiskte: Bool, trainNabiz: Int = 0) -> (sayi: Int, tur: PulseMark.Kind)? {
        if toplanacak > 0 { return d == .pro ? (toplanacak, .claim) : nil }
        if trainNabiz > 0 { return d == .train ? (trainNabiz, .notice) : nil }
        if seriRiskte { return d == .train ? (1, .notice) : nil }
        return nil
    }

    /// `MainTabView.streakAtRisk`in ikizi (Classic'te `private`): seri var ve
    /// son zincir SUNUCU gününden (00:00 UTC) önce — `DayClock` tek kaynak.
    static func seriRiskte(ts: Double, seri: Int) -> Bool {
        guard seri > 0, ts > 0 else { return false }
        return DayClock.utcDayDifference(from: Date(timeIntervalSince1970: ts)) > 0
    }

    private func rozetSesi(_ d: SKDunya) -> String {
        guard let r = Self.rozet(d, toplanacak: toplanacak,
                                 seriRiskte: Self.seriRiskte(ts: sonZincirTs, seri: sonZincirSeri),
                                 trainNabiz: nabiz.trainNabiz)
        else { return "" }
        if r.tur == .claim { return SKKabukMetin.t("kabuk.rozet.toplanacak", r.sayi) }
        // Train nabzı: "N WAITING" (Train kataloğunun kendi sözü); seri uyarısı aynen.
        if nabiz.trainNabiz > 0 { return "\(TrueScale.exact(r.sayi, dil: AppLocale.paraDili)) " + AppLocale.t("sk.train.durum.bekliyor", value: "WAITING") }
        return SKKabukMetin.t("kabuk.rozet.seri")
    }

    /// X336 · hücrenin dokunma şekli: ilk dünya (Fun) solda, son dünya (Pro)
    /// sağda kapsülün iç payı kadar dışa uzanır; aradaki hücreler kendi dilimi
    /// (HStack aralığı 0 — hücreler arasında ölü bant yok). Uçlar kapsülün
    /// yarım daireleriyle kesilir (`yari` = kapsülün yarı boyu): dokunma alanı
    /// kapsülün İÇİNDE kalır, köşelerin dışındaki içerik kendi dokunuşunu alır
    /// (DENETIM-TUR6 A-3).
    @MainActor static func hucreSekli(_ d: SKDunya) -> SKKapsulHucreSekli {
        let pay = normalizeWidth(Self.icPay)
        return SKKapsulHucreSekli(sol: d == SKDunya.allCases.first ? pay : 0,
                                  sag: d == SKDunya.allCases.last ? pay : 0,
                                  yari: normalize(Self.yukseklik) / 2)
    }

    /// SK camı her sürümde (KARAR 161 h · X289): Liquid Glass dalı yok.
    private var cam: some View {
        Capsule()
            .fill(.ultraThinMaterial)
            .overlay(Capsule().fill(Color.rdlCam))
            .overlay(Capsule().strokeBorder(Color.rdlCizgi, lineWidth: 1))
    }
}

/// X412 · alt sekme adlarının ortak oranı: en geniş adın ölçek 1'deki doğal eni (en büyüğü kazanır).
private struct SKSekmeAdiDogalEni: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// X412 · alt sekme hücresinin eni (en darı kazanır; hücreler eşit, yine de güvenli taraf).
private struct SKSekmeHucreEni: PreferenceKey {
    static var defaultValue: CGFloat = .infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = min(value, nextValue()) }
}

/// X336 · kapsül hücresinin dokunma şekli: kapsülün hücreye düşen dilimi.
/// Dikey olarak kapsülün bandı (hücrenin ortası ± `yari`), uçta kapsülün iç
/// payı kadar dışa genişler ve o uçta kapsülün yarım dairesiyle kesilir
/// (çizilen `Capsule()` ile aynı yarıçap). Yalnız dokunuş; hiçbir şey çizmez.
struct SKKapsulHucreSekli: Shape {
    var sol: CGFloat = 0
    var sag: CGFloat = 0
    var yari: CGFloat = 0

    func path(in r: CGRect) -> Path {
        let bant = CGRect(x: r.minX - sol, y: r.midY - yari, width: r.width + sol + sag, height: 2 * yari)
        let solR: CGFloat = sol > 0 ? yari : 0
        let sagR: CGFloat = sag > 0 ? yari : 0
        return UnevenRoundedRectangle(topLeadingRadius: solR, bottomLeadingRadius: solR,
                                      bottomTrailingRadius: sagR, topTrailingRadius: sagR,
                                      style: .circular).path(in: bant)
    }
}
