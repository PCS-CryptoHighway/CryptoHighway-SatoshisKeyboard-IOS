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
//  ═══ CAM + KAYAN CHROME (hüküm 37 · Reader 2026-09-18 / 09-25) ════════════
//  Plan §0.3 "Üst chrome": üst çubuk + ray CAMDIR, içerik altından akar;
//  aşağı kaydırınca yukarı kayıp gizlenir, yukarı kaydırınca geri gelir
//  (M0 `ch-sk-m0.html` `.chrome` / `.chrome.hide{translateY(-100%);opacity:0}`).
//  TF 2004'te eksik bulundu: çubuk opak `rdlZemin` ile takılıydı ve kaydırma
//  okumuyordu.
//   · Zemin: `.ultraThinMaterial` + `rdlCam` (zemin α0,62) = M0'ın
//     `color-mix(var(--bg) 62%) + blur` reçetesi. `safeAreaInset` KALIR:
//     `ScrollView` güvenli alanın altına kayar, yani içerik camın altından
//     akar; çubuk gizlenince yer değişmez (M0 `.body` üst dolgusu da kalır),
//     sayfa zıplamaz.
//   · Kural TEK: `NavigatorKuculmesi` (KayanNavigator.swift) — yön okunur,
//     12 pt eşik, tepeye 24 pt'de koşulsuz geri, hareket `RDLMotion.state`.
//     Alt navigatör AYNI nesneyi okur (`SKKokKabuk` › `SKAltCubukKaymasi`):
//     iki çubuk aynı yön, aynı eşik, aynı anda.
//   · Durum çubuğunun zemini SABİTTİR; çubuk onun ALTINA kayar (M0'da durum
//     şeridi chrome'un dışında durur). Yoksa saat içeriğin üstüne binerdi.
//   · Kaydırma kaynağı dünyanın kökündeki ilk `ScrollView` (iOS 18
//     `onScrollGeometryChange`); kök ekranlara (paylaşılan CH ekranları)
//     dokunulmaz. iOS 17.6'da okuma yok ⇒ çubuk sabit, cam yine cam.
//   · Build 214 dersi: yüksek frekanslı yayın köke girmez. Ofset her karede
//     bir SINIFA yazılır (yayın yok); `kucul` yalnız eşik geçilince, jest
//     başına EN FAZLA BİR kez yayınlanır ve onu yalnız iki yaprak okur
//     (bu dosyadaki `SKUstCam` + sekme çubuğu modifier'ı).
//

import SwiftUI

extension NavigatorKuculmesi {
    /// SK kabuğunun TEK kaydırma durumu — üst cam ve alt navigatör birlikte.
    static let skKabuk = NavigatorKuculmesi()
}

struct SKKabuk: ViewModifier {
    let dunya: SKDunya
    let etkinCip: String?

    func body(content: Content) -> some View {
        content
            .navigatoreGeometriyleBagla(NavigatorKuculmesi.skKabuk)
            .safeAreaInset(edge: .top, spacing: 0) {
                SKUstCam(dunya: dunya, etkinCip: etkinCip)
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

/// Üst çubuk + ray — camda, kaydırmayla kayan yaprak.
private struct SKUstCam: View {
    let dunya: SKDunya
    let etkinCip: String?
    @ObservedObject private var kuculme = NavigatorKuculmesi.skKabuk

    var body: some View {
        let k = kuculme.kucul
        VStack(spacing: 0) {
            SKUstBar(dunya: dunya)
            SKRaySatiri(dunya: dunya, etkinCip: etkinCip)
        }
        .background(SKCamZemin())
        // Kendi boyu kadar yukarı (M0 translateY(-100%)); yerleşim değişmez.
        .visualEffect { v, g in v.offset(y: -g.size.height * k) }
        .opacity(1 - k)
        .allowsHitTesting(k == 0)
        .accessibilityHidden(k != 0)
        // Durum çubuğu şeridi — kayan çubuğun ÜSTÜNDE, sabit.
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
        }
    }
}
