//
//  LFAPairSelectCard.swift
//  CryptoHighway
//
//  LFA mode select kartı — Pro/CryptoView'daki `ProCoinCard` ve Terminal/
//  NewTerminalView'daki `TerminalMerchantsCard` ile birebir aynı pozisyon
//  (HeaderView'ın hemen altı, ScrollView dışı sticky) ve görsel dilde.
//
//  LFAPlayView'da HeaderView altına yerleştirilir; tap → LFAModeSelectSheet
//  açılır, kullanıcı LFA ile ilgili sayfalardan birini seçer:
//    • Core      → bu sayfa (gameplay tap chains)
//    • Laser     → router.pushLFALaser()  (passive yield)
//    • Equipment → router.pushLFA()       (loadout & stats — LFAGame)
//
//  Layout: ProCoinCard pattern (12pt all-side padding, 12pt full corner
//  radius, .colorBlack.opacity(0.2) fill). Brand teal #2DD4A8 accent —
//  LFA ortak rengi (BTC orange / ETH blue / SOL purple gibi mode-spesifik
//  renk YOK; LFA tek brand).
//

import SwiftUI

// MARK: - LFAMode

enum LFAMode: String, CaseIterable, Identifiable {
    case core
    case hub
    case laser
    case equipment
    case rank
    case information

    var id: String { rawValue }

    // KARAR 122 (Blok 414): ikizi olan mod adları anahtardan — TR «LFA
    // Teçhizatı» (118 a · 120 b); Hub/Laser özel ad, TR = EN. Anahtar, eski
    // literalin AYNI cümle-anahtarı: literal onu kullanıyordu, başka anahtara
    // geçmek onu yetim bırakır (`strings_doctor` C20 ARTAMAZ). Information
    // Onay 287 G6 ile anahtardan (TR «LFA Bilgileri», sıradan başlık; EN aynı
    // bayt): noktalı anahtar — yeni cümle-anahtar C4 cırcırını kırar (G11
    // emsali). Core · Rank'ın anahtarı yok: literal kalır.
    var title: String {
        switch self {
        case .core:        return "LFA Core"
        case .hub:         return AppLocale.t("LFA Hub")
        case .laser:       return AppLocale.t("LFA Laser")
        case .equipment:   return AppLocale.t("LFA Equipment")
        case .rank:        return "LFA Rank"
        case .information: return AppLocale.t("lfa.mode.title.information")
        }
    }

    var subtitle: String {
        // ADIM-6: altyazılar anahtarlı (EN+TR lock-step). Hub yeni metin
        // (denetçi hükmü: "Your unbroken days."); Laser dürüst getiri dili
        // (E-16 nedensellik sökümüyle hizalı — Masters iması yok).
        switch self {
        case .core:        return AppLocale.t("lfa.mode.sub.core")
        case .hub:         return AppLocale.t("lfa.mode.sub.hub")
        case .laser:       return AppLocale.t("lfa.mode.sub.laser")
        case .equipment:   return AppLocale.t("lfa.mode.sub.equipment")
        case .rank:        return AppLocale.t("lfa.mode.sub.rank")
        case .information: return AppLocale.t("lfa.mode.sub.information")
        }
    }

    var systemIcon: String {
        switch self {
        case .core:        return "scope"
        case .hub:         return "rectangle.grid.2x2.fill"
        case .laser:       return "bolt.fill"
        case .equipment:   return "wrench.adjustable.fill"
        case .rank:        return "trophy.fill"
        case .information: return "questionmark.circle.fill"
        }
    }
}

// MARK: - LFAPairSelectCard

struct LFAPairSelectCard: View {
    /// V21 (2026-08-17) — KAPIDAKİ SLAB, LENTO OLUR.
    ///
    /// Bu bileşen Pro'nun coin seçicisi ve Terminal'in tüccar satırıyla BİREBİR
    /// aynı dolguyu (`.colorBlack.opacity(0.2)` slab) taşıyor. LFA Core'da dünya
    /// full-bleed ve sahne ışıklı — üstteki slab dōjōnun içindeki EN GÜRÜLTÜLÜ
    /// chrome oluyor. Lento (kapı üstü kiriş) bir MEKÂNIN işaretidir; slab bir
    /// LİSTENİN.
    ///
    /// Varsayılan `.card`: diğer 5 mode ve tüm mevcut çağrı yerleri BİREBİR aynı.
    /// Yalnız `.core` sahnesi `.lintel` geçer.
    enum Chrome { case card, lintel }

    let mode: LFAMode
    var chrome: Chrome = .card
    var action: () -> Void = {}

    private let accent = Color.brandCyan
    /// Lentonun hairline'ı kuşanılan kimliğin tonunu taşır (kuşanmamışta
    /// `brandCyan`e düşer — LFAPlayView'daki `wornAccent` ile aynı kaynak).
    private var wornAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? .brandCyan
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: mode.systemIcon)
                    .font(.system(size: normalize(16), weight: .semibold))
                    .foregroundStyle(accent)
                    .frame(
                        width: normalizeWidth(32),
                        height: normalizeWidth(32)
                    )
                    .background(
                        Circle()
                            .fill(accent.opacity(0.15))
                            .frame(
                                width: normalizeWidth(32),
                                height: normalizeWidth(32)
                            )
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 0) {
                        Text(mode.title)
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.rdlSolukAcik)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    Text(mode.subtitle)
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlSolukAcik)
                        .lineLimit(1)
                }

                Spacer()
            }
            .padding(normalizeWidth(12))
            .background(alignment: .bottom) {
                switch chrome {
                case .card:
                    // AYNEN — diğer 5 mode ve Pro/Terminal paritesi bozulmaz.
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.rdlKart)
                case .lintel:
                    // Dolgu KALKAR; yerine tek alt hairline. Aynı ikon/başlık/
                    // caret, aynı dokunma alanı, aynı sheet — yalnız AĞIRLIK gider.
                    //
                    // X60-548b (G2) — LENTO ÖRTER. Dolgusuz lentonun ardından
                    // K28 ustasının kapüşonu geçiyordu: başlık yazısı figürün
                    // ÜSTÜNE biniyor, hairline başını kesiyordu (kare:
                    // X60-548-kare/once/L-tr-sabit.png). Kiriş artık odanın
                    // kendi koyu tonuyla (kart değil, köşesiz, ekran kenarına
                    // kadar) örter; usta kirişin ALTINDAN belirir. Slab geri
                    // gelmedi: açık kart dolgusu yok, yalnız dünyanın zemini.
                    ZStack(alignment: .bottom) {
                        // Üst kenar yumuşar (sert bant çizgisi olmasın), alt
                        // kenar kirişin hairline'ında keskin biter.
                        LinearGradient(
                            stops: [.init(color: Color.rdlDerinlik.opacity(0), location: 0),
                                    .init(color: Color.rdlDerinlik.opacity(0.94), location: 0.35),
                                    .init(color: Color.rdlDerinlik.opacity(0.94), location: 1)],
                            startPoint: .top, endPoint: .bottom)
                            .padding(.horizontal, -normalizeWidth(16))
                            .padding(.top, -normalizeHeight(12))
                        Rectangle()
                            .fill(wornAccent.opacity(0.18))
                            .frame(height: 0.5)
                    }
                }
            }
        }
        .buttonStyle(LFAPressStyle())
    }
}

// MARK: - View+authenticCard
//
// 2026-05-04 — Terminal master pattern parite. Tüm LFA-ilişkili sayfaların
// content kartları bu modifier ile sarılır → Pro/Terminal/LFA Core ile
// birebir aynı görsel dil (12pt full corner + .colorBlack.opacity(0.2) bg
// + 12pt all-side padding). Tek kaynak — her sayfa custom background
// yazmak yerine `.authenticCard()` çağırır.
extension View {
    func authenticCard() -> some View {
        self
            .padding(normalizeWidth(12))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
            //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
            //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
            //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
            .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
    }
}

// MARK: - LFAModeRouter
//
// 6 LFA mode'unun route helper'ı. Her sayfa kendi `currentMode`'unu bilir;
// bu helper sheet'ten gelen mode seçimine göre router'a doğru push'u atar.
// Tekrar kodu tek yerde toplar (her sayfa kendi switch'ini yazmaz).
enum LFAModeRouter {
    @MainActor
    static func go(
        to mode: LFAMode,
        router: MainFlowRouter,
        currentMode: LFAMode
    ) {
        // Aynı sayfadayız — sheet kapanır, navigate yok.
        guard mode != currentMode else { return }
        switch mode {
        case .core:        router.pushLFAPlay()
        case .hub:         router.pushStreakHub()
        case .laser:       router.pushLFALaser()
        case .equipment:   router.pushLFACoreSettings()
        case .rank:        router.pushLeaderBoard(context: .lfa)
        case .information: router.pushTutorials()
        }
    }
}

// MARK: - LFAModeStickyHeader
//
// LFA-ilişkili tüm sayfalarda (Core / Hub / Laser / Equipment / Rank /
// Information) HeaderView'ın hemen altına yerleştirilen sticky kart +
// mode select sheet wrapper. Pro/Terminal'deki ProCoinCard /
// TerminalMerchantsCard pattern'iyle birebir aynı pozisyon ve görsel dil.
//
// Kullanım (her sayfada HeaderView'dan sonra):
//   LFAModeStickyHeader(currentMode: .laser)
//
struct LFAModeStickyHeader: View {
    let currentMode: LFAMode
    /// V21 — varsayılan `.card`; yalnız LFA Core sahnesi `.lintel` geçer.
    var chrome: LFAPairSelectCard.Chrome = .card
    @State private var showModeSheet = false
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        LFAPairSelectCard(mode: currentMode, chrome: chrome) {
            hapticFeedback()
            showModeSheet = true
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
        .sheet(isPresented: $showModeSheet) {
            LFAModeSelectSheet(currentMode: .constant(currentMode)) { mode in
                LFAModeRouter.go(to: mode, router: router, currentMode: currentMode)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
    }
}

// MARK: - LFAYapiskanIcerik (X265)
//
// Yapışkan kartı KAYDIRMA KABININ İÇİNE alır: kart `LazyVStack`in sabitlenen
// bölüm başlığıdır (Pro kökünün şeridiyle aynı mekanizma, gezinme #9). SK'de
// itilen ekran çubuğu içerikte çizerken (`skCubukIcerikte`, kabuk
// `SKItilenKabuk(cubukIcerikte:)`) çubuk + ray kabın İLK çocuğudur: içerikle
// kayıp gider, kart saat şeridinin altına yapışır — boş bant kalmaz.
// Classic'te ve SK dışında çubuk çizilmez; kart yine kabın tepesinde sabit
// durur (eski hâlle aynı yer: kabın hemen üstü ↔ kabın tepesi).
//
// Kullanım (kaydırma kabının gövdesi):
//   ScrollView { LFAYapiskanIcerik(mod: .hub) { …sayfa içeriği… } }
//
struct LFAYapiskanIcerik<Icerik: View>: View {
    let mod: LFAMode
    @ViewBuilder let icerik: () -> Icerik
    @Environment(\.skCubukIcerikte) private var cubukIcerikte
    @Environment(\.skSeciliDunya) private var dunya
    @Environment(\.skEtkinCip) private var etkinCip
    /// X311 · G19 — kartın alt kenarı + içeriğin üst kenarı (global). Referans kutuda
    /// durur: kaydırmada her kare yazılır ama yazımı görünümü GEÇERSİZ KILMAZ.
    @State private var olcu = LFAYapiskanOlcu()
    /// X311 · G19 (orkestra düzeltmesi) — görünümü yalnız yapışık DURUMU değişince
    /// tazeler: kaydırma boyunca en çok iki yazım (yapıştı / bıraktı), her karede değil.
    @State private var yapisikMi = false

    /// X311 · G19 — kart sabitlenmiş mi: içerik kartın altına girmişse.
    /// Dinlenmede içerik kartın hemen altından başlar (eşit), yapışıkken
    /// kart aşağı kayar, alt kenarı içeriğin başını geçer.
    static func yapisik(kartAlt: CGFloat, icerikUst: CGFloat) -> Bool {
        icerikUst < kartAlt - 1
    }

    /// İki ölçüden biri değişince durum yeniden hesaplanır (sıra bağımsız: kareyi son
    /// yazan ikisinin de tazesini görür); `@State`e YALNIZ durum değişince yazılır.
    private func durumuTazele() {
        let y = Self.yapisik(kartAlt: olcu.kartAlt, icerikUst: olcu.icerikUst)
        if y != yapisikMi { yapisikMi = y }
    }

    var body: some View {
        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
            if cubukIcerikte {
                // Dünya kökünde rayın seçili çipi; itilen ekranda `nil` (çipsiz ray,
                // `SKItilenUstCam` ile aynı) — `skEtkinCip`i kabuk yazar.
                SKCamCubuk(dunya: dunya, etkinCip: etkinCip)
            }
            Section {
                // İçeriğin üst işareti (0 pt, yığın aralığı 0: yer kaplamaz; sayfaların
                // içeriği çok çocuklu olabilir). Kutuya yazar, `@State`e değil.
                Color.clear.frame(height: 0)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { olcu.icerikUst = $0; durumuTazele() }
                icerik()
            } header: {
                // X311 · G19 (`tur2/39`, `56`): başlığın 12 pt üst payı ve yan payları
                // saydamdı — kart saat şeridinin altına yapışınca kayan içerik kartın
                // ÜSTÜNDEN ve yanlarından görünüyordu. Yapışıkken başlık Pro kökünün
                // sabitlenen şeridiyle aynı zemini alır (`CryptoView` `DoctrineBarTint`);
                // dinlenmede zemin yok, sayfa atmosferi aynen.
                //
                // X321 · G19 kalanı (`son-dogrulama-7629847f/tr/13b`, `13d`): zemin başlığın
                // kendi çerçevesinde bitiyordu; başlık saat bandının ALTINA yapışır, bandın
                // alt %20'si saydamlaşan saat şerididir (`SKSaatSeridi.dolu` 0,8) → kayan
                // içerik kartın ÜSTÜNDEN o şeritte görünüyordu. Yapışıkken zemin başlığın
                // alt kenarından ekranın tepesine uzar (yükseklik = `kartAlt`, global; yapışık
                // kartın alt kenarı sabittir, yeni ölçüm / yazım yok — gövde yalnız
                // `yapisikMi` değişince kurulur).
                LFAModeStickyHeader(currentMode: mod)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { olcu.kartAlt = $0; durumuTazele() }
                    .background(alignment: .bottom) {
                        if yapisikMi {
                            DoctrineBarTint()
                                .frame(height: max(0, olcu.kartAlt))
                        }
                    }
            }
        }
    }
}

/// X311 · G19 — `LFAYapiskanIcerik` ölçü kutusu: `ObservableObject` DEĞİL; yazımı
/// gövdeyi yeniden kurmaz (ilk değer ∞: ölçülmeden yapışık sayılmaz).
final class LFAYapiskanOlcu {
    var kartAlt: CGFloat = 0
    var icerikUst: CGFloat = .infinity
}

// MARK: - LFAModeSelectSheet

struct LFAModeSelectSheet: View {
    @Binding var currentMode: LFAMode
    let onSelect: @MainActor (LFAMode) -> Void
    @Environment(\.dismiss) private var dismiss

    private let accent = Color.brandCyan

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppLocale.t("lfa.pair.selectMode"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
            .padding(.bottom, normalizeHeight(12))

            VStack(spacing: normalizeHeight(8)) {
                ForEach(lfaModeGroups, id: \.0) { groupKey, groupModes in
                    // E-14 — karar yükü: 6 düz satır iki görsel kümeye ayrıldı.
                    // Denetim kalemi 3 küme önermişti (PLAY/PREPARE/MEASURE);
                    // skill hükmü 2 küme (OYNA/YÖNET) — daha geç ve onaylı
                    // karar kazanır.
                    Text(AppLocale.t(groupKey))
                        .foregroundStyle(Color.rdlSolukAcik)
                        .rdlYazi(.satir)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, normalizeHeight(4))
                ForEach(groupModes) { mode in
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        currentMode = mode
                        onSelect(mode)
                        dismiss()
                    } label: {
                        HStack(spacing: normalizeWidth(12)) {
                            Image(systemName: mode.systemIcon)
                                .font(.system(size: normalize(16), weight: .semibold))
                                .foregroundStyle(accent)
                                .frame(
                                    width: normalizeWidth(32),
                                    height: normalizeWidth(32)
                                )
                                .background(
                                    Circle()
                                        .fill(accent.opacity(0.15))
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(mode.title)
                                    .font(.inter(normalize(14), weight: .bold))
                                    .foregroundStyle(currentMode == mode ? accent : Color.rdlMetin)

                                Text(mode.subtitle)
                                    .font(.inter(normalize(12), weight: .medium))
                                    .foregroundStyle(Color.rdlSolukAcik)
                            }

                            Spacer()

                            if currentMode == mode {
                                Image(systemName: "checkmark")
                                    .font(.system(size: normalize(14), weight: .semibold))
                                    .foregroundStyle(accent)
                            }
                        }
                        .padding(normalizeWidth(12))
                        // Aktif seçim aksan kenarlığı + başlık tint — tam ekran
                        // detent'te 0.4/0.2 fill farkı okunmuyordu (RDL kart aksanı).
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(Color.rdlCukur(currentMode == mode ? 0.4 : 0.2))
                                .overlay(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .strokeBorder(accent.opacity(currentMode == mode ? 0.4 : 0), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(LFAPressStyle())
                }
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            Spacer()
        }
    }
}


/// E-14 kume tanimi — rotalar AYNEN, yalniz gruplama.
private let lfaModeGroups: [(String, [LFAMode])] = [
    ("lfa.mode.group.play", [.core, .laser]),
    ("lfa.mode.group.manage", [.hub, .equipment, .rank, .information]),
]
