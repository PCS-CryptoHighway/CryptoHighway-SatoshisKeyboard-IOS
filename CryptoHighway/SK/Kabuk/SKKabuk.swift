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
//       hiç bozulmaz, `KuculenSekmeCubugu` çalışmaya devam eder ve derinlik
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

import SwiftUI

struct SKKabuk: ViewModifier {
    let dunya: SKDunya
    let etkinCip: String?

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 0) {
                    SKUstBar(dunya: dunya)
                    SKRaySatiri(dunya: dunya, etkinCip: etkinCip)
                }
                .background(Color.rdlZemin)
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
