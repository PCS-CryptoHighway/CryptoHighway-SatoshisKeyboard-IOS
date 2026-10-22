//
//  SKIsitmaPrototipi.swift
//  CryptoHighway
//
//  iOS Blok 356 · K2 · Ö2-b ÖLÇÜM PROTOTİPİ (2026-10-16) — ÜRÜN KODU DEĞİLDİR.
//  ------------------------------------------------------------------
//  Soru (mimari not `IOS-ILK-DOKUNUS-MIMARI-NOTU.md` §3 Ö2-b, §6 K2): Pro ve
//  Pro › ACTIVITY ilk ağacının tip kümesi açılıştan sonra, boşta, GÖRÜNMEZ bir
//  `UIHostingController`da (pencereye eklenmeden) bir kez kurulursa
//  (1) `onAppear` / `.task` / ağ isteği / `kokGorundu` / push izni / telemetry
//      o host'ta ateşlenir mi (DEBUG sayaç; biri bile > 0 ise ürüne girmez),
//  (2) ilk dokunuştaki koşan dilim (conformance + metadata + body) kaç ms iner.
//
//  Bayrak: bu dosya ve yuvaları yalnız `DEBUG || SK_ISITMA_OLCUM` altında
//  derlenir — Release'te YOK. `SK_ISITMA_OLCUM` yalnız ölçüm kopyasının
//  xcodebuild satırında verilir (`project.pbxproj`a yazılmaz; nöbet
//  `tools/perf/sk_isitma_prototip_guard.py`). DEBUG'da varsayılan KAPALI;
//  `-sk_isitma_prototip` ile açılır, `-sk_isitma_kontrol` yalnız sayaç
//  penceresini açar (host kurmaz — aynı penceredeki gerçek uygulama
//  trafiğinin tabanı). `-sk_isitma_yontem yerlesim|olcu` kuruluş yöntemi.
//
//  "Her şey gerçek": ağaç gerçek `router` + gerçek VM'lerle (`AppCoordinator.
//  ortakOrtam`) kurulur; sahte nesne yok. Ağaç ekrana HİÇ eklenmez, 5 s sonra
//  bırakılır. Sayaç özeti os_log `sk.isitma` + `tmp/sk-isitma-sayac.txt`.
//

#if DEBUG || SK_ISITMA_OLCUM
import SwiftUI
import UIKit
import OSLog

/// Ölçüm kipi — Release'te bu enum yoktur.
enum SKIsitmaKipi: String {
    case kapali, prototip, kontrol
}

/// Yan etki sayacı: pencere açıkken yuvalardan gelen her çağrı sayılır.
/// Yuvalar: `APIClient.send` (ağ) · `SKKokYanEtkileri.kokGorundu` ·
/// `FunnelTelemetry.emit` · `NotificationsDevicesViewModel.askForPermission`
/// (push izni) · `SKIsitmaProbu` (`onAppear` / `.task` / `onDisappear` / gövde).
final class SKIsitmaSayaci {
    static let ortak = SKIsitmaSayaci()

    enum Tur: String, CaseIterable {
        case govde, onAppear, task, onDisappear, ag, kokGorundu, pushIzni, telemetry
    }

    static let gunluk = Logger(subsystem: "sk.isitma", category: "sayac")

    private let kilit = NSLock()
    private var pencere = false
    private var sayim: [Tur: Int] = [:]
    private var notlar: [String] = []

    private init() {}

    func pencereAc() {
        kilit.lock(); defer { kilit.unlock() }
        pencere = true
        sayim = [:]
        notlar = []
    }

    /// Pencere kapalıyken hiçbir şey saymaz (gerçek kök bugünkü gibi koşar).
    func say(_ tur: Tur, _ not: String = "") {
        kilit.lock(); defer { kilit.unlock() }
        guard pencere else { return }
        sayim[tur, default: 0] += 1
        notlar.append(not.isEmpty ? tur.rawValue : "\(tur.rawValue) · \(not)")
    }

    func pencereKapat() -> (sayim: [Tur: Int], notlar: [String]) {
        kilit.lock(); defer { kilit.unlock() }
        pencere = false
        return (sayim, notlar)
    }
}

/// Ağacın köküne ve her dilimine sarılan prob: gövde değerlendirmesi ve
/// görünüm yaşam döngüsü olaylarını sayar. Ürün görünümüne dokunmaz.
struct SKIsitmaProbu<Icerik: View>: View {
    let ad: String
    @ViewBuilder let icerik: () -> Icerik

    var body: some View {
        SKIsitmaSayaci.ortak.say(.govde, ad)
        return icerik()
            .onAppear { SKIsitmaSayaci.ortak.say(.onAppear, ad) }
            .task { SKIsitmaSayaci.ortak.say(.task, ad) }
            .onDisappear { SKIsitmaSayaci.ortak.say(.onDisappear, ad) }
    }
}

/// Görünmez host'ta Pro + ACTIVITY tip kümesi ısıtması — ölçüm prototipi.
enum SKIsitmaPrototipi {
    static let gunluk = Logger(subsystem: "sk.isitma", category: "prototip")

    /// Varsayılan KAPALI. DEBUG: `-sk_isitma_prototip` / `-sk_isitma_kontrol`.
    /// Ölçüm kopyası (`SK_ISITMA_OLCUM`): açık; `-sk_isitma_kapali` kapatır.
    static let kip: SKIsitmaKipi = {
        let a = ProcessInfo.processInfo.arguments
        if a.contains("-sk_isitma_kontrol") { return .kontrol }
        #if SK_ISITMA_OLCUM
        return a.contains("-sk_isitma_kapali") ? .kapali : .prototip
        #else
        return a.contains("-sk_isitma_prototip") ? .prototip : .kapali
        #endif
    }()

    /// Kuruluş yöntemi: `yerlesim` = `sizeThatFits` + `layoutIfNeeded`
    /// (varsayılan) · `olcu` = yalnız `sizeThatFits`.
    static let yontem: String = {
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-sk_isitma_yontem"), a.indices.contains(i + 1) { return a[i + 1] }
        return "yerlesim"
    }()

    /// Açılıştan sonra boşta: gerçek kök kurulduktan `gecikme` s sonra.
    static let gecikme: TimeInterval = 2.5
    /// Sayaç penceresi: kuruluştan sonra bu kadar süre açık kalır.
    static let pencereSuresi: TimeInterval = 5.0

    @MainActor private static var hostlar: [UIHostingController<AnyView>] = []
    @MainActor private static var planlandi = false

    /// Tek giriş: `AppCoordinator.startMainFlow` gerçek kökü kurduktan sonra.
    /// `ortam` gerçek `ortakOrtam` zinciridir (aynı router, aynı VM'ler).
    @MainActor
    static func planla(router: MainFlowRouter, ortam: @escaping @MainActor (AnyView) -> AnyView) {
        guard kip != .kapali, !planlandi else { return }
        planlandi = true
        gunluk.notice("planlandı · kip \(kip.rawValue, privacy: .public) · yöntem \(yontem, privacy: .public) · \(gecikme) s sonra")
        DispatchQueue.main.asyncAfter(deadline: .now() + gecikme) {
            kur(router: router, ortam: ortam)
        }
    }

    @MainActor
    private static func kur(router: MainFlowRouter, ortam: @escaping @MainActor (AnyView) -> AnyView) {
        let sayac = SKIsitmaSayaci.ortak
        let bellek0 = bellek()
        sayac.pencereAc()
        gunluk.notice("pencere AÇILDI · kip \(kip.rawValue, privacy: .public) · bellek \(bellek0, format: .fixed(precision: 1)) MB")
        var sureler: [String] = []

        func dilim(_ ad: String, _ agac: AnyView) {
            let t0 = CACurrentMediaTime()
            let kok = ortam(AnyView(SKIsitmaProbu(ad: ad) { agac }))
            let host = UIHostingController(rootView: kok)
            let boyut = UIScreen.main.bounds.size
            host.view.frame = CGRect(origin: .zero, size: boyut)
            // `yukle`: yalnız `loadView` (gövde değerlendirilmez mi? ölçülür) ·
            // `olcu`: `sizeThatFits` · `yerlesim`: `sizeThatFits` + `layoutIfNeeded`.
            var olcu = CGSize.zero
            if yontem != "yukle" {
                olcu = host.sizeThatFits(in: boyut)
            }
            if yontem == "yerlesim" {
                host.view.setNeedsLayout()
                host.view.layoutIfNeeded()
            }
            hostlar.append(host)
            let ms = (CACurrentMediaTime() - t0) * 1000
            let satir = "dilim \(ad) · \(onda(ms)) ms · ölçü \(Int(olcu.width))x\(Int(olcu.height)) · pencerede=\(host.view.window != nil) · main=\(Thread.isMainThread)"
            sureler.append(satir)
            gunluk.notice("\(satir, privacy: .public)")
        }

        if kip == .prototip {
            // Dilim 1: Pro dünyası kökü — SK kökündeki yolun aynısı
            // (`SKDunyaKoku` → `CryptoView` + A8 bayrağı).
            dilim("pro", AnyView(SKDunyaKoku(dunya: .pro, pilDegeri: "")))
            // Dilim 2: ayrı main-queue turunda Pro › ACTIVITY — itilen ekranın
            // yolunun aynısı (`MainFlowRouter.destinationView` + `SKItilenKabuk`).
            DispatchQueue.main.async {
                dilim("activity", AnyView(router.destinationView(for: .activity)
                    .modifier(SKItilenKabuk(dunya: .pro))))
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + pencereSuresi) {
            let bellek1 = bellek()
            hostlar.removeAll()   // ağaç bırakılır; tip/uygunluk önbelleği süreçte kalır
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                let bellek2 = bellek()
                let (sayim, notlar) = sayac.pencereKapat()
                var rapor = ["== SK ISITMA SAYACI · kip \(kip.rawValue) · yöntem \(yontem) · pencere \(pencereSuresi) s =="]
                rapor += sureler
                rapor.append("bellek MB: önce \(onda(bellek0)) · ağaç tutulurken \(onda(bellek1)) · bırakınca \(onda(bellek2))")
                for t in SKIsitmaSayaci.Tur.allCases {
                    rapor.append("\(t.rawValue) = \(sayim[t, default: 0])")
                }
                rapor.append("-- notlar (\(notlar.count)) --")
                rapor += notlar
                let metin = rapor.joined(separator: "\n")
                gunluk.notice("\(metin, privacy: .public)")
                let yol = FileManager.default.temporaryDirectory.appendingPathComponent("sk-isitma-sayac.txt")
                try? metin.write(to: yol, atomically: true, encoding: .utf8)
            }
        }
    }

    /// Ondalık tek hane (günlük metni; `SKSayi` oyuncu yüzeyi içindir, bu değil).
    private static func onda(_ v: Double) -> Double { (v * 10).rounded() / 10 }

    /// Süreç fiziksel ayak izi (MB); okunamazsa -1.
    private static func bellek() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        return kr == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : -1
    }
}
#endif
