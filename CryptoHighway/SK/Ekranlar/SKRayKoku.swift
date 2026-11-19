//
//  SKRayKoku.swift
//  CryptoHighway · Satoshi's Keyboard · ray çipinin DÜNYA İÇİNDE açılan kökü (M3 · I4-A + M1-E · E-2)
//
//  ═══ KARAR (orkestra 2026-09-28; kaynak plan §0.3 + M0 anatomisi) ═════════
//  M0 taslağında bir ray çipine dokununca sayfa DÜNYANIN İÇİNDE değişir: üst
//  çubuk + pil + ray yerinde kalır, çip seçili çizilir (`rails.js` çip
//  tıklaması). Bizde `.yol` ekranı İTİYORDU: ray ve üst çubuk kayboluyor,
//  CH ekranı kendi `HeaderView`ıyla geliyordu (gezinme #8: Pro'da iki, Dōjō'da
//  üç üst çubuk). Çekmece satırları itilen ekran KALIR — ama artık SK
//  chrome'uyla (`SKItilenKabuk`), kendi başlığıyla değil.
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `SKYol → içeride açılan kök görünüm` tablosu — TEK yer. `SKRaySatiri`
//  dokunuşta buraya sorar; `SKDunyaSekmesi` kökü buradan çizer; `-sk_yol`
//  kare kapısı da aynı tabloyu okur. Kabuk sözleşmesi (`SKDunya` · `SKYol`
//  · `SKCekmeceIcerigi`) DEĞİŞMEDİ: çipin hedefi yine `.yol(.activity)`,
//  nöbet yine aynı satırı ölçer; değişen şey varışın NEREDE çizildiğidir.
//
//  ═══ M1-E · E-2 PAYI (bu dosya) ═══════════════════════════════════════════
//  I4-A (`sk-m3-arcade` @ 59dfddb1) aynı mekanizmayı altı M3 çipi için
//  yazdı (ARCADE · MANIPULATION · EVENTS · COUNCIL · VOTE · HALL). Burası
//  CH ekranlarına giden ray çiplerinin tablosudur: varış `MainFlowRouter.Screen`
//  ve görünüm `router.destinationView(for:)` — ekran tablosu TEK yerde kalır
//  (`skRotaHedefleri`nin ikiz gerekçesi). Birleşimde iki tablo tek dosyada
//  buluşur (bilinen çakışma, DURUM'da yazılı): `icerideAcilanlar` birleşimi,
//  `gorunum` iki `switch`in birleşimi.
//
//  ═══ M3 · I4-A PAYI (dalga 2 birleşimi) ═══════════════════════════════════
//  Altı M3 çipi (Fun rayı 3 · Legend rayı 3) kendi `SK<Ad>Koku`suyla çizilir
//  (`m3Kokleri`); CH çipleri `ekranlar` tablosundan. I4-B/C/D bu dosyaya
//  DOKUNMAZ: her dilim yalnız kendi `SK<Ad>Koku`sunu doldurur. Aynı görünüm
//  çekmeceden İTİLİRSE bayrak yoktur ve başlığını kendi yazar.
//
//  ⚠ Kök bayrağı: içeride açılan kök `skKabukIcinde = true` alır
//    (`SKDunyaKoku` ile aynı), yani `HeaderView` çizmez ve paylaşılan
//    ekranlar ikinci üst çubuk doğurmaz (A8).
//  ⚠ Item Terminal içeride açılınca `terminalDeeplink = .item` yazılır
//    (`navigateToTerminal(.item)`in yaptığı şey); ekran belirince o sekmeye
//    kayar. TRUE MIND Activity'nin kartına kayar (`activityCipasi`).
//

import SwiftUI

enum SKRayKoku {
    /// Activity'de TRUE MIND kartının kaydırma çıpası (`ActivityView` `.id`).
    static let trueMindCipasi = "truemind"
    /// Activity'de DAILY QUESTS şeridinin kaydırma çıpası (`QuestStripView` `.id`).
    static let dailyQuestsCipasi = "quests"

    /// Ray çipi → Router ekranı. Dünya İÇİNDE açılan CH çipleri; sıra
    /// `SKYol`ün sırası. Çekmece-yalnız yollar (profile, market, history…)
    /// burada YOK: onlar rayda değildir, itilir.
    private static let ekranlar: [SKYol: MainFlowRouter.Screen] = [
        .activity:       .activity,
        .itemTerminal:   .newTerminal,
        .quantumForge:   .quantumForge,
        .inventory:      .inventory,
        .leaderboards:   .leaderBoard(context: .cryptoMarket),
        .wallet:         .wallet,
        .streakHub:      .streakHub,
        .dailyChallenge: .dailyChallenge,
        .achievements:   .achievements,
        .highwayPass:    .highwayPass,
        .liveEvents:     .liveEvents,
        .vip:            .vipStatus,
        .orders:         .orderHub,
        .clash:          .clashLobby,
        .fightArena:     .fightArenaGate,
        .rift:           .rift,
        .sefer:          .sefer,
        .hunt:           .huntLedger,
        .honestPart:     .provingLedger,
        .games:          .gamesHub,
        .tutorials:      .tutorials,
        .settings:       .settings,
        .notifications:  .notifications,
        .trueMind:       .activity,
        .dailyQuests:    .activity,
        .lfaPlay:        .lfaPlay,
        .lfaEquipment:   .lfaCoreSettings,
        .lfaLaser:       .lfaLaser,
        .dojoHome:       .dojoHome,
        // M2 I3-k: Workshop PACKS çipi `.skPacks` (SK açık oranlı paketler). Mağaza
        // paketleri `.packs` artık yalnız çekmece satırı — itilir, bu tabloda değil.
        .skPacks:        .skPaketlerKoku,
    ]

    /// Dünya İÇİNDE açılan altı M3 ray çipi (M3 notu §2: Fun rayı 3 · Legend
    /// rayı 3) — kendi köküyle.
    private static let m3Kokleri: Set<SKYol> = [.arcade, .manipulation, .events, .council, .vote, .hallOfChampions]

    /// Dünya İÇİNDE açılan dört M4 ray çipi (M4 notu §2.5: Ranked PVP · LSA ·
    /// Workshop LASER · Pro BTC FALL) — kendi boş köküyle (I5-0). Çekmecedeki
    /// üç M4 satırı (LFK · PVP ROYALE · MERGE FALL) itilir, burada yok.
    private static let m4Kokleri: Set<SKYol> = [.arenaDuel, .lsa, .laser, .btcFall]

    /// Dünya İÇİNDE açılan dört kabuk 2 sayfası (I4-K2): Signal › SIGNAL
    /// BOARD · ALERTS, SK·AI › LIVE FLOW · TOKEN REPORT. Çekmeceden itilirse
    /// aynı görünüm kendi sayfa başlığıyla gelir.
    private static let kabuk2Sayfalari: Set<SKYol> = [.skSinyalTahtasi, .skUyarilar, .skAkis, .skJeton]

    /// Dünya İÇİNDE açılan dört Train çipi (TI-0): Train › Lessons rayının
    /// LESSONS · PATHS · MASTERCLASS · PROGRESS. Kökler `SK/Train/*`.
    private static let trainKokleri: Set<SKYol> = [.trainDersler, .trainYollar, .trainUstalik, .trainIlerleme]

    /// Dünya İÇİNDE açılan ray çipleri (M3 + M4 kökleri ∪ kabuk 2 ∪ CH
    /// ekranları). Saf küme — görünüm kurmadan sorulur (nöbet ve kare kapısı).
    static let icerideAcilanlar: Set<SKYol> = m3Kokleri.union(m4Kokleri).union(kabuk2Sayfalari).union(trainKokleri).union(ekranlar.keys)

    /// X367 — çipin dünya içinde açtığı CH ekranı (yerinde istek bunu taşır); M3/M4/kabuk 2/Train kökleri `nil`.
    static func ekran(_ yol: SKYol) -> MainFlowRouter.Screen? { ekranlar[yol] }

    /// KARAR 167 (#231): açıklığı İSTEMCİDE bilinen yer — CH ekranı, kabuk 2 sayfası ya da Train çipi (kapıyı
    /// `SKKapiDurumu` söyler). M3/M4 modül kökleri bilinmez (bayrakları sunucuda): kapalı kökün yön düğmesi oraya gitmez.
    static func acikligiBilinir(_ yol: SKYol) -> Bool {
        ekranlar[yol] != nil || kabuk2Sayfalari.contains(yol) || trainKokleri.contains(yol)
    }

    /// Bu yol bir ray çipi olarak DÜNYA İÇİNDE açılır mı.
    static func icindeAcilir(_ yol: SKYol) -> Bool {
        icerideAcilanlar.contains(yol)
    }

    /// Verilen dünyanın verilen pil tarafındaki rayında, bu yola giden ve
    /// içeride açılan çip — kare kapısı (`-sk_yol`) bunu sorar.
    static func cip(_ yol: SKYol, dunya: SKDunya, pilDegeri: String) -> SKCip? {
        guard icindeAcilir(yol) else { return nil }
        return dunya.ray(pilDegeri).first {
            if case .yol(let y) = $0.hedef { return y == yol }
            return false
        }
    }

    /// Çip seçildi — itmenin yaptığı yan etkilerin dünya-içi karşılığı.
    /// `yurut`un push'u yok; yalnız ekranın beklediği işaretler.
    @MainActor
    static func secildi(_ yol: SKYol, router: MainFlowRouter) {
        switch yol {
        case .itemTerminal: router.terminalDeeplink = .item
        case .trueMind:     SKKabukDurumu.ortak.activityCipasi = trueMindCipasi
        case .dailyQuests:  SKKabukDurumu.ortak.activityCipasi = dailyQuestsCipasi
        default:            break
        }
    }

    /// Dünya sekmesinin KÖKÜ: seçili çip içeride açılıyorsa onun kökü,
    /// yoksa dünyanın kendi kökü (`SKDunyaKoku`).
    @MainActor
    @ViewBuilder
    static func icerik(dunya: SKDunya, pilDegeri: String, cip: String?) -> some View {
        if let cip,
           let hedef = dunya.ray(pilDegeri).first(where: { $0.ad == cip })?.hedef,
           case .yol(let yol) = hedef,
           let kok = gorunum(yol) {
            #if DEBUG || SK_K4_ABLATION
            let _ = SKK4Kimlik.ortak.icerik(dunya, "cip")   // Blok 371 Ö7-e ölçüm (`kimlik`); varsayılan kapalı
            #endif
            kok
                // SK KÖKÜ bayrağı — `SKDunyaKoku` ile aynı sebep (A8).
                .environment(\.skKabukIcinde, true)
        } else {
            #if DEBUG || SK_K4_ABLATION
            let _ = SKK4Kimlik.ortak.icerik(dunya, "kok")   // Blok 371 Ö7-e ölçüm (`kimlik`); varsayılan kapalı
            #endif
            SKDunyaKoku(dunya: dunya, pilDegeri: pilDegeri)
        }
    }

    /// X265 · seçili çip dünya içinde yapışkan LFA kartlı bir sayfa açıyorsa çubuk
    /// İÇERİKTE çizilir (`MainFlowRouter.Screen.skCubukIcerikte`, itilen ekranla aynı
    /// tablo). Ölçülen kök: Pro › STREAK, Train › TUTORIALS / LFA EQUIPMENT / LFA
    /// LASER çipleri kökte açılır; çubuk inset kalınca kart çubuğun eski yerine
    /// yapışıyor, içerik kartın ÜSTÜNDEN akıyordu (`X258-kare/x265-sonra/*-orta`).
    static func cubukIcerikte(dunya: SKDunya, pilDegeri: String, cip: String?) -> Bool {
        guard let cip,
              let hedef = dunya.ray(pilDegeri).first(where: { $0.ad == cip })?.hedef,
              case .yol(let yol) = hedef,
              let ekran = ekranlar[yol] else { return false }
        return ekran.skCubukIcerikte
    }

    /// Tablo. `nil` = bu yol itilir (çekmece varışı).
    /// ⚠ Kaynaklar ayrık: bir yol hem M3/M4 kökü hem CH ekranı olamaz — DEBUG'da yakalanır.
    @MainActor
    static func gorunum(_ yol: SKYol) -> AnyView? {
        assert(m3Kokleri.isDisjoint(with: ekranlar.keys))
        assert(m4Kokleri.isDisjoint(with: ekranlar.keys) && m4Kokleri.isDisjoint(with: m3Kokleri))
        assert(kabuk2Sayfalari.isDisjoint(with: ekranlar.keys) && kabuk2Sayfalari.isDisjoint(with: m3Kokleri.union(m4Kokleri)))
        assert(trainKokleri.isDisjoint(with: ekranlar.keys) && trainKokleri.isDisjoint(with: m3Kokleri.union(m4Kokleri).union(kabuk2Sayfalari)))
        switch yol {
        case .arcade:          return AnyView(SKArcadeKoku())
        case .manipulation:    return AnyView(SKManipulationKoku())
        case .events:          return AnyView(SKEventsKoku())
        case .council:         return AnyView(SKCouncilKoku())
        case .vote:            return AnyView(SKVoteKoku())
        case .hallOfChampions: return AnyView(SKHallOfChampionsKoku())
        case .arenaDuel:       return AnyView(SKArenaDuelKoku())
        case .lsa:             return AnyView(SKLsaKoku())
        case .laser:           return AnyView(SKLaserKoku())
        case .btcFall:         return AnyView(SKBtcFallKoku())
        case .skSinyalTahtasi: return AnyView(SKSinyalTahtasiSayfasi())
        case .skUyarilar:      return AnyView(SKUyarilarKoku())
        case .skAkis:          return AnyView(SKAkisSayfasi())
        case .skJeton:         return AnyView(SKJetonSayfasi())
        case .trainDersler:    return AnyView(SKDersListesi())
        case .trainYollar:     return AnyView(SKYollar())
        case .trainUstalik:    return AnyView(SKYollar(cipa: SKYollar.ustalikCipasi))
        case .trainIlerleme:   return AnyView(SKTrainIlerleme())
        default:               break
        }
        guard let ekran = ekranlar[yol] else { return nil }
        return AnyView(SKRayEkrani(ekran: ekran))
    }
}

/// Router'ın ekran tablosundan çizilen dünya-içi kök. `AnyView` yalnız
/// dünya kökünde, bir kez — tablo heterojen, sarmalayıcı kaçınılmaz.
private struct SKRayEkrani: View {
    let ekran: MainFlowRouter.Screen
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        router.destinationView(for: ekran)
    }
}
