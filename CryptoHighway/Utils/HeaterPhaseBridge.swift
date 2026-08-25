//
//  HeaterPhaseBridge.swift
//  CryptoHighway
//
//  🔥 THE HEATER — kitabın yaşayan dünyası, artık TERMINAL'de de (2026-08-25)
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  Görsel vizyonun #18 kalemi ("The Heater — a living trading world that
//  surges with your book") YARIM inmişti ve karnesi bunu böyle yazıyordu:
//
//      "İşlev BAŞKA İSİMLE İNMİŞ: CryptoView.heaterPhase … Yalnız Pro'da —
//       Terminal (NewTerminalView) ÇIPLAK."
//
//  Terminal oyunun VARSAYILAN İNİŞ EKRANIDIR: oyuncunun en çok baktığı yer.
//  Yani dünya tam da en çok görülen yerde ölüydü — `DoctrineAtmosphere`
//  statik bir zemin çiziyordu, kitabın hâline dair tek bir işaret yoktu.
//
//  ═══ NİYE KÖPRÜ, NİYE DOĞRUDAN VM DEĞİL ═════════════════════════════════
//  `CryptoView` fazı iki VM'den okuyor (`positionsVM.openPositions` +
//  `realTimeVM.unrealizedPnl`). `NewTerminalView`de ikisi de ENJEKTE DEĞİL —
//  ve bir SEKME KÖKÜNE yeni `@EnvironmentObject` eklemek bu deponun kayıtlı
//  donma sınıfıdır (AttributeGraph; MainTabView'da 8 ayrı yerde yazılı).
//
//  Deponun kanonik cevabı `@AppStorage` köprüsüdür — `identityAmbienceLine`
//  (~30 yüzey), `identitySetComplete`, `lfaLastChainStreak` aynı desen:
//  VERİNİN SAHİBİ yazar, YAPRAK okur, arada gözlemci yoktur.
//
//  ═══ SIFIR EK MALİYET (ölçüldü) ═════════════════════════════════════════
//  · Faz KABADIR: üç değer (idle/active/ultimate). uPNL saniyede onlarca kez
//    değişir ama faz yalnız SIFIR ÇİZGİSİ geçildiğinde değişir.
//  · Yazım `!=` kapısından geçer ⇒ aynı faz tekrar yazılmaz, `@AppStorage`
//    okuyucuları boşuna uyanmaz.
//  · Yazma noktaları ZATEN bir değişim kapısının içinde (`RealTimeViewModel`
//    uPNL sink'i kendi `!=` kontrolünü taşıyor; `PositionsViewModel` açık
//    pozisyon dizisini `removeDuplicates` ile yayınlıyor).
//
//  ⚠ `CryptoView` DEĞİŞTİRİLMEDİ: orada faz doğrudan VM'lerden hesaplanıyor
//  ve o yol kanıtlı. Köprü onun yerine geçmez, YANINDA durur — çalışan bir
//  yolu "tekilleştirmek" için bozmak, bu turda kaçınılan şey.
//
import Foundation

/// Kitabın ısısı — yaprakların gözlemci olmadan okuyabildiği tek sayı.
enum HeaterPhaseBridge {
    static let key = "heaterPhase"

    /// İki yarı ayrı ayrı yazılır: sahibi olan VM kendi yarısını bilir,
    /// ikisini birden bilen bir yer YOKTUR (ve olması da gerekmez).
    private static let acikKey = "heater.hasOpenPositions"
    private static let karliKey = "heater.inProfit"

    /// `PositionsViewModel` yazar — açık pozisyon var mı.
    static func setHasOpenPositions(_ v: Bool) {
        let d = UserDefaults.standard
        guard d.bool(forKey: acikKey) != v else { return }
        d.set(v, forKey: acikKey)
        recompute()
    }

    /// `RealTimeViewModel` yazar — kitap kârda mı.
    static func setInProfit(_ v: Bool) {
        let d = UserDefaults.standard
        guard d.bool(forKey: karliKey) != v else { return }
        d.set(v, forKey: karliKey)
        recompute()
    }

    /// `CryptoView.heaterPhase` ile BİREBİR aynı kural — ve bilerek birebir:
    /// iki ekran aynı kitabı farklı okursa oyuncu iki farklı dünya görür.
    ///   açık pozisyon yok → idle · var ve zararda → active · kârda → ultimate
    private static func recompute() {
        let d = UserDefaults.standard
        let acik = d.bool(forKey: acikKey)
        let karli = d.bool(forKey: karliKey)
        let faz = !acik ? 0 : (karli ? 2 : 1)      // ChamberPhase.rawValue
        guard d.integer(forKey: key) != faz else { return }
        d.set(faz, forKey: key)
    }

    /// Oturum başında temiz zemin — eski bir oturumun ısısı yeni oturuma
    /// sızmasın (oyuncu pozisyonsuz açılışta yanan bir dünya görmemeli).
    static func reset() {
        let d = UserDefaults.standard
        d.set(false, forKey: acikKey)
        d.set(false, forKey: karliKey)
        d.set(0, forKey: key)
    }
}
