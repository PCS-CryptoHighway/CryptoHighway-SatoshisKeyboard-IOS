//
//  SKX459PopVitrini.swift
//  CryptoHighway · #459 Signal kutlama pop'u vitrini (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  #459 (TF 2017 son kapı): Signal › Uygula sonrası merkez kutlama pop'u (`SignalViewModel.showExecuteToast`,
//  APPLIED_FIRST_TIME · ROTATED_TO_NEW_SIGNAL) canlıda kanıtlandı ama karesi yakalanamadı: pop `RealizeSpec`in
//  varsayılan `duration` 1,4 sn'sinde yaşar (yazı 0,8 sn'de sönmeye başlar, 1,2 sn'de görünmez, 1,4 sn'de kalkar);
//  `simctl io screenshot` her karede 25 sn alarma takılıyordu. Bu kök `-sk_x459_pop_vitrin <ilk|tasindi>` ile oturumsuz
//  açılır ve GERÇEK yolu (`RealizePopHost` → `RealizeSpec.fromPayload` → `RealizePopView`, `.realizePop` bildirimi) SignalViewModel'in GERÇEK yükü ve anahtarlı
//  dizeleriyle çizer. Tek fark `duration`: yazı ekranda kalsın diye 3600 sn (yerleşim süreden bağımsızdır; süre yalnız
//  sönme gecikmesini belirler). Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKX459PopVitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_x459_pop_vitrin") }

    /// `-sk_x459_pop_vitrin <ilk|tasindi>` — bayraktan sonraki değer; yoksa `ilk`.
    static var hal: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_x459_pop_vitrin"), i + 1 < a.count else { return "ilk" }
        return a[i + 1]
    }

    /// Vitrinin TEK farkı: pop'un ekranda kalma süresi (canlıda `RealizeSpec` varsayılanı 1,4 sn). Bir hareket süresi
    /// değildir (hareket dili alfabesine girmez): yalnız sönme gecikmesini erteler, kare alınabilsin diye.
    static let ekrandaKalma: TimeInterval = 3600

    /// SignalViewModel.showExecuteToast ile aynı anahtarlar ve aynı yük (magnitude .medium · tone .gain · sound .silent).
    static func yuk(_ hal: String) -> RealizePayload {
        let anahtar = hal == "tasindi" ? "rotated" : "applied"
        return RealizePayload(
            heroText: AppLocale.t("signal.pop.\(anahtar).hero"),
            subtitle: AppLocale.t("signal.pop.\(anahtar).sub"),
            magnitude: .medium,
            tone: .gain,
            sound: .silent,
            duration: Self.ekrandaKalma
        )
    }

    @StateObject private var lfa = LFAStore()

    /// Kabuktaki yolun aynısı: `SKKokKatmani` merkez overlay'i `RealizePopHost` + `.realizePop` bildirimi
    /// (SignalViewModel `post(name: .realizePop, object: RealizePayload(…))`). Bildirim kök ekrana oturduktan 1 sn sonra.
    var body: some View {
        Color.rdlZemin
            .ignoresSafeArea()
            .overlay(alignment: .center) { RealizePopHost() }
            .environmentObject(lfa)
            .preferredColorScheme(.dark)
            .accessibilityIdentifier("x459.pop.\(Self.hal)")
            .task {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                NotificationCenter.default.post(name: .realizePop, object: Self.yuk(Self.hal))
            }
    }
}
#endif
