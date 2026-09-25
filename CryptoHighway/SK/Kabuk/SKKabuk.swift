//
//  SKKabuk.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Üst çubuk + ray satırını bir dünyanın KÖK EKRANINA takan modifier.
//
//  ═══ NEDEN `safeAreaInset`, NEDEN KÖKÜN ÜSTÜNDE DEĞİL ═════════════════════
//  İki aday vardı (tasarım notu §3.3):
//   (A) çubuk TabView'ın DIŞINDA, tek örnek. Tek abonelik, ama her sekmenin
//       kendi `NavigationStack`i olduğu için çubuk İTİLEN ekranların da
//       üstünde kalırdı.
//   (B) çubuk dünyanın KÖK ekranına takılır. Beş örnek, ama native TabView
//       hiç bozulmaz (kaydırma davranışı aşağıda: CAM + KAYAN CHROME) ve derinlik
//       ekranı kendi başlığını taşır — bugünkü CH'nin davranışı (`HeaderView`
//       `ActivityView`in içindedir, kökün üstünde değil).
//  (B) seçildi.
//
//  ⚠ BİLİNEN FARK (M0 taslağıyla): taslak tek sayfalık bir uygulamadır ve
//    orada ray HER ZAMAN görünür. Burada ray dünyanın KÖKÜNDE durur; bir çip
//    bir CH ekranını ittiğinde o ekran kendi başlığıyla gelir ve ray görünmez.
//    Bu, 64 CH ekranı kendi başlıklarını taşıdığı sürece DOĞRU olan davranış;
//    ekranlar M1-E'de SK grameri̇ne göçünce yeniden bakılacak. Fark burada
//    YAZILI, çünkü karne karesinde görünecek.
//
//  ═══ CAM CHROME — İÇERİKLE KAYAR (hüküm 37 · Reader 2026-09-25 düzeltmesi) ═══
//  Plan §0.3 "Üst chrome": üst çubuk + ray CAMDIR (`.ultraThinMaterial` +
//  `rdlCam` = M0 `.chrome`: zemin %62 + bulanıklık). Davranış Reader'ın
//  Instagram ekran kaydından ölçüldü (2026-09-25, 12 sn, 0,1 sn adımla):
//   · üst çubuk sabit bir chrome DEĞİL, içeriğin başıdır: kaydırınca içerikle
//     birlikte yukarı kayar, tepeye dönünce içerikle birlikte geri gelir;
//     solma, gizlenme animasyonu, "yukarı kaydırınca geri gelme" YOK
//     (ilk hâl M0 `.chrome.hide` gibi gizliyordu — Reader: "bir şey yok
//     olmuyor", düzeltildi);
//   · durum çubuğu şeridi (saat) SABİT camdır, içerik onun altından geçer.
//  Neden `safeAreaInset` + kayma, içeriğin içine koymak değil: dünya kökleri
//  paylaşılan CH ekranları (`CryptoView`, `Signal`, `LFAPlayView`); onların
//  `ScrollView`ine girmek Classic'in dosyasına girmektir. Çubuk ofseti
//  içerikle 1:1 izler (kendi boyuna kadar), yani gözle içeriğin başı olmakla
//  aynı şeydir; M1-E ekranları göçürünce gerçekten içeriğe taşınır.
//  Build 214 dersi: kaydırma ofseti KÖKE girmez. Okuma `onScrollGeometryChange`
//  (iOS 18); ham ofset `NavigatorKuculmesi`ye yazılır (yayınsız; alt kapsülün
//  oranı yalnız eşik geçilince yayınlanır), üst çubuğun kayması `SKUstKayma`ya
//  — onu YALNIZ `SKUstCam` yaprağı gözler ve yayın çubuğun boyuna kadar
//  (0…`SKUstKayma.tavan`) sürer, ötesinde değer sabit kalır, yayın durur.
//  iOS 17.6'da okuma yok ⇒ çubuk sabit, cam yine cam (KAYIP YOK).
//

import SwiftUI

extension NavigatorKuculmesi {
    /// SK kabuğunun TEK küçülme durumu — alt kapsül okur (`SKAltNavigator`).
    static let skKabuk = NavigatorKuculmesi()
}

/// Üst çubuğun içerikle kayması. Yalnız `SKUstCam` gözler.
@MainActor
final class SKUstKayma: ObservableObject {
    static let skKabuk = SKUstKayma()
    /// Çubuğun kayabileceği en çok — çubuktan uzun her şey "tam gitti"dir;
    /// ötesi yayınlanmaz (üst çubuk + ray bugün ≈ 90 pt).
    static let tavan: CGFloat = 240
    @Published private(set) var ofset: CGFloat = 0
    func yaz(_ ham: CGFloat) {
        let yeni = min(max(0, ham), Self.tavan)
        if yeni != ofset { ofset = yeni }
    }
}

struct SKKabuk: ViewModifier {
    let dunya: SKDunya
    let etkinCip: String?

    func body(content: Content) -> some View {
        content
            .modifier(SKKaydirmaOkuyucu())
            .safeAreaInset(edge: .top, spacing: 0) {
                SKUstCam(dunya: dunya, etkinCip: etkinCip)
            }
            .modifier(SKAltKapsul())
    }
}

/// Alt kapsül — içeriğin `safeAreaInset`i (dünya kökü + itilen ekranlar).
/// Neden burada, kökün ZStack'inde değil: `SKAltNavigator.swift` başlığı.
/// Sistem çubuğu gizli (`SKDunyaSekmesi`), içerik payını bu inset verir
/// (61 + 8 − 12 = 57 pt; native 49).
struct SKAltKapsul: ViewModifier {
    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                SKAltNavigator()
                    .padding(.top, normalize(SKAltNavigator.insetUst))
                    .padding(.bottom, normalize(SKAltNavigator.insetAlt))
            }
    }
}

/// Dünya kökündeki ilk `ScrollView`in ofsetini iki kanala yazar.
/// Ofset tepeye göre ölçülür (`contentOffset.y + contentInsets.top` → tepede 0).
private struct SKKaydirmaOkuyucu: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content
                .onScrollPhaseChange { _, yeni in
                    NavigatorKuculmesi.skKabuk.faz(parmakta: yeni == .interacting)
                }
                .onScrollGeometryChange(for: CGFloat.self) { g in
                    g.contentOffset.y + g.contentInsets.top
                } action: { _, ofset in
                    MainActor.assumeIsolated {
                        NavigatorKuculmesi.skKabuk.kaydirdi(ofset)
                        SKUstKayma.skKabuk.yaz(ofset)
                    }
                }
        } else {
            content
        }
    }
}

/// Cam zemin: malzeme bulanıklığı + zeminin kimliği (`rdlCam`).
private struct SKCamZemin: View {
    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(Color.rdlCam)
    }
}

/// Üst çubuk + ray — camda, içerikle birlikte kayan yaprak.
private struct SKUstCam: View {
    let dunya: SKDunya
    let etkinCip: String?
    @ObservedObject private var kayma = SKUstKayma.skKabuk

    var body: some View {
        let o = kayma.ofset
        VStack(spacing: 0) {
            SKUstBar(dunya: dunya)
            SKRaySatiri(dunya: dunya, etkinCip: etkinCip)
        }
        .background(SKCamZemin())
        // İçerikle 1:1, en çok kendi boyu kadar; yerleşim değişmez.
        .visualEffect { v, g in v.offset(y: -min(o, g.size.height)) }
        .allowsHitTesting(o < SKUstKayma.tavan)
        // Durum çubuğu şeridi — kayan çubuğun ÜSTÜNDE, sabit; içerik altından geçer.
        .overlay(alignment: .top) {
            Color.clear
                .frame(height: 0)
                .background { SKCamZemin().ignoresSafeArea(edges: .top) }
        }
    }
}

extension View {
    /// SK kabuğunu bu görünüme takar. Yalnız DÜNYA KÖKLERİNDE çağrılır.
    func skKabugu(_ dunya: SKDunya, etkinCip: String?) -> some View {
        modifier(SKKabuk(dunya: dunya, etkinCip: etkinCip))
    }

    /// 🔴 İKİ SATIRLIK BİR İKİZ, VE SEBEBİ YAZILI.
    ///
    /// `MainTabView.swift`teki `withRouterDestinations` **`fileprivate`**.
    /// Onu kullanmanın tek yolu o dosyaya dokunmaktı — ve bu adımın kabulü
    /// *"Classic kabuk değişmemiş"*, yani `MainTabView.swift` diff'i SIFIR
    /// satır. İki satırı burada tekrar yazmak, o dosyanın erişim seviyesini
    /// gevşetmekten ucuz.
    ///
    /// ⚠ İKİZ OLAN ŞEY BAĞLAMA, HEDEF DEĞİL: her iki taraf da
    ///   `MainFlowRouter.destinationView(for:)`i çağırır. Ekran tablosu TEK
    ///   yerdedir; bir ekran eklenince iki kabukta da doğar.
    func skRotaHedefleri(router: MainFlowRouter) -> some View {
        navigationDestination(for: MainFlowRouter.Screen.self) { ekran in
            router.destinationView(for: ekran)
                // Kapsül itilen ekranda da durur (native çubuk gibi).
                .modifier(SKAltKapsul())
        }
    }
}
