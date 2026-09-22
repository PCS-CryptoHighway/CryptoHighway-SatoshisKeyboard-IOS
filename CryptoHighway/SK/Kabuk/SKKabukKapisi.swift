//
//  SKKabukKapisi.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2 · anahtar M1-B4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Hangi kabuk açılacak: bugünkü CH (Classic) mı, Satoshi's Keyboard mı.
//
//  ═══ NEDEN BU KADAR KÜÇÜK ═════════════════════════════════════════════════
//  Tek bir `if` olması bir tasarım kararıdır: `MainTabView`in gövdesine
//  dokunmadan iki kök yan yana yaşasın. M1-B4'te o `if`in kaynağı bir
//  `static let`ten `SKKabukSecimi`ye geçti — kapı hâlâ tek `if`, ama artık
//  CANLI (Reader hükmü 1c: *"kök canlı yeniden kurulsun; 'uygulamayı yeniden
//  başlat' yazısı YOK"*).
//
//  ⚠ ABONELİK BURADA, TabView'IN İÇİNDE DEĞİL. `root_purity_guard`ın
//    kapattığı kusur "TabView İÇİNDEKİ ekran gövdesine reaktif modifier"dir;
//    bu kapı TabView'ın ÜSTÜNDEDİR (`AppCoordinator.startMainFlow`). Yayın
//    geldiğinde yeniden değerlendirilen şey bir TabView'ın gövdesi değil,
//    HANGİ TabView'ın kurulacağıdır. Gerekçenin tamamı `SKKabukSecimi`de.
//
//  ⚠ VARSAYILAN `.classic` DEĞİŞMEDİ: bugün uygulamayı açan biri yine
//    Classic'te açar. B4'ün eklediği şey varsayılan değil, KAPIdır.
//

import SwiftUI

struct SKKabukKapisi: View {

    @ObservedObject private var secim = SKKabukSecimi.ortak

    /// 2.0'ın tek seferlik kartı duruyor mu. Açılışta BİR KEZ okunur —
    /// `UserDefaults`a her karede sorulmaz.
    @State private var kartDuruyor = !SKKabukKarti.yanitlandi

    var body: some View {
        // ⚠ KART BİR `.overlay`, BİR `ZStack` KARDEŞİ DEĞİL. Kabuğu bir
        //   `ZStack`e sarmak Classic'in gövdesine bir yerleşim katmanı ekler
        //   ve bu adımın kabulü *"bugün uygulamayı açan için hiçbir şey
        //   değişmemeli"*. `.overlay` tabanın yerleşimine dokunmaz; emsal
        //   `MainTabView`in kendi overlay host'ları.
        kabuk
            .overlay {
                if kartDuruyor {
                    SKKartDisclaimerSirasi { kartDuruyor = false }
                }
            }
            // DEBUG-only ölçüm kapısı: canlı kabuk değişimini kareyle ölçer.
            // Gerekçesi `SKKareProbu`da; RELEASE'te derlenmez.
            .skKareProbuKabukDegisimi()
            // DEBUG-only: kök kusurlarının sayısal kanıtı (SKKareProbu).
            .skKokProbu()
    }

    // ⚠ `.id(...)` BİLEREK YOK. İki dal İKİ AYRI TİPTİR; SwiftUI'nin
    //   `_ConditionalContent`i zaten eski ağacı söküp yenisini kurar.
    //   Üstüne bir kimlik yazmak aynı işi ikinci kez ısmarlamak olurdu.
    @ViewBuilder
    private var kabuk: some View {
        if secim.mod == .sk {
            SKKokKabuk()
        } else {
            MainTabView()
        }
    }
}

/// 🔴 KART, ZORUNLU DISCLAIMER'IN ÜSTÜNE BİNMEZ (2026-09-22, denetim #44).
///
/// Kart kapının overlay'idir, yani HER İKİ kökün de üstündedir — Classic'in
/// `DisclaimerModal`ının da. İlk açılışta ikisi birden doğuyordu ve kart
/// kapatılamaz compliance metnini örtüyordu: oyuncu "Dene"ye basıp metni hiç
/// görmeden geçebiliyordu. Kart artık disclaimer açıkken DOĞMAZ; disclaimer
/// kabul edilince gelir. Politika sürümü değişip disclaimer yeniden açılırsa
/// kart da çekilir, sonra döner.
///
/// ⚠ Gözlem bu yaprakta — kapının kendisi `disclaimerVM`i GÖZLEMEZ (kapı iki
///   kökün üstünde; orada yeni reaktif kaynak iki kökü birden yeniden
///   değerlendirirdi).
private struct SKKartDisclaimerSirasi: View {
    @EnvironmentObject private var disclaimerVM: DisclaimerViewModel
    let kapandi: () -> Void

    var body: some View {
        ZStack {
            if !disclaimerVM.showFirstLaunchModal {
                SKYeniKabukKarti(cevaplandi: kapandi)
            }
        }
        .onAppear {
            #if DEBUG
            // Ölçüm kapısı `-sk_disclaimer_goster` (iki kabukta da): `-kabukProbe`
            // yalıtımı `fetchDisclaimer()`ı atlar, ilk açılış kontrolü koşmaz.
            // ÜRETİMİN kendi çağrısı koşulur — hasSeen false ise modal açılır.
            if ProcessInfo.processInfo.arguments.contains("-sk_disclaimer_goster") {
                disclaimerVM.checkFirstLaunch()
            }
            #endif
        }
    }
}
