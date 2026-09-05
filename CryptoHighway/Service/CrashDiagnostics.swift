import Foundation
import MetricKit

/// ÇÖKME TANISI — Apple'ın kendi kaynağı, üçüncü-parti SDK YOK.
///
/// ─────────────────────────────────────────────────────────────────────────
/// 🔴 NEDEN VAR (2026-08-16, prod telemetrisi)
///
/// `unclean_shutdown` sayısı okundu ve ürünün en büyük kaybı oradaydı:
///
///     gerçek kurulumlar   97 ölüm / 139 açılış = **%70**
///     tek tek cihazlarda  25/26 · 18/19 · 13/14 · 12/13  →  ~%95
///     nerede öldüğü       reached_game 140 · lfa_session_start 44
///                         · ceremony_shown 26 · lfa_session_end 25
///
/// Ve `ceremony_shown` sırasındaki 26 ölüm, İ-12'nin neden tutmadığını da
/// açıklıyor (dōjō %26, FOUNDER %4,3 — hedef >%80): tören tetiklenmiyor
/// değil, tören SIRASINDA uygulama ölüyor.
///
/// ⚠ AMA `unclean_shutdown` yalnız "ön planda öldü" der. NEDEN öldüğünü
/// söylemez. Ve `uncaught_exception` SIFIR — yani ObjC istisnası değil;
/// geriye Swift trap, OOM ve watchdog kalıyor ve üçü ayırt edilemiyordu.
/// Görünür ama teşhis edilemez bir kayıp, kapatılamaz bir kayıptır.
///
/// ─────────────────────────────────────────────────────────────────────────
/// NEDEN METRICKIT
///
/// Uygulamanın gizlilik sayfası "no third-party advertising or tracking
/// SDKs" taahhüdü taşıyor ve bu taahhüt korunur. MetricKit Apple'ın kendi
/// çerçevesidir: veri cihazda toplanır, günde bir kez teslim edilir, kişisel
/// veri içermez. Crashlytics/Sentry gibi bir SDK EKLENMEDİ.
///
/// ⚠ TESLİM GECİKMELİDİR — MetricKit raporu ~24 saatte bir verir ve İLK
/// rapor bir sonraki gün gelir. Yani bu dosya bugünün 263 ölümünü geriye
/// dönük AÇIKLAMAZ; bundan sonrakileri açıklar. Bu bilerek böyle: alternatif
/// bir SDK eklemekti ve o, taahhüdü bozardı.
///
/// ─────────────────────────────────────────────────────────────────────────
/// GÖNDERİLEN ŞEY
///
/// Serbest metin YOK. `AuthTelemetry`nin mühürlü kuralı burada da geçerlidir:
/// yalnız SABİT sözlükten kodlar ve sayılar. Dosya adı, sembol, kullanıcı
/// verisi GÖNDERİLMEZ. 2026-09-05'e (20.17) kadar `callStackTree`e hiç
/// dokunulmuyordu; 13 gerçek çöküşün YERİ bilinmeyince kural ŞÖYLE daraltıldı:
/// yalnız KENDİ binary'mizin (`CryptoHighway`) çerçeve OFSETLERİ (hex sayılar,
/// ≤5) + binaryUUID gider — sistem kütüphanelerinin ne adı ne ofseti. Kapalı
/// küme, yalnız sayılar: kural korunur, yer bulunur (`CrashFrames.swift`).
@available(iOS 14.0, *)
final class CrashDiagnostics: NSObject, MXMetricManagerSubscriber {
    static let shared = CrashDiagnostics()

    private override init() { super.init() }

    /// `AppDelegate.didFinishLaunchingWithOptions` içinden çağrılır.
    /// Ağ yapmaz, disk okumaz — yalnız abonelik.
    func start() {
        MXMetricManager.shared.add(self)
    }

    // MARK: - MXMetricManagerSubscriber

    /// 🔴 ÇIKIŞ METRİKLERİ — OOM'un DÜRÜST SAYACI (2026-09-05, 20.18).
    ///
    /// 45 günde hiçbir ortamda `memory_warning` gelmedi ve temiz-kapanış bayrağı
    /// arka plandaki ölümü görmez (tasarım gereği). iOS'un kendi sayacı burada:
    /// `MXAppExitMetric` — ön plan/arka plan çıkışlarının SEBEBE göre birikimli
    /// sayıları (bellek sınırı · bellek baskısı · watchdog · anormal · bad access ·
    /// illegal instruction · normal). Kapalı küme, yalnız sayılar; günde bir teslim.
    /// Sunucu karnesi K7 bunları toplar: "OOM hipotezi" artık veriyle kapanır/açılır.
    func didReceive(_ payloads: [MXMetricPayload]) {
        for payload in payloads {
            guard let exits = payload.applicationExitMetrics else { continue }
            let fg = exits.foregroundExitData
            let bg = exits.backgroundExitData
            FunnelTelemetry.shared.emit(
                .appExit,
                props: [
                    "fg_mem": String(fg.cumulativeMemoryResourceLimitExitCount),
                    "fg_watchdog": String(fg.cumulativeAppWatchdogExitCount),
                    "fg_abnormal": String(fg.cumulativeAbnormalExitCount),
                    "fg_badaccess": String(fg.cumulativeBadAccessExitCount),
                    "fg_illegal": String(fg.cumulativeIllegalInstructionExitCount),
                    "fg_normal": String(fg.cumulativeNormalAppExitCount),
                    "bg_mem": String(bg.cumulativeMemoryResourceLimitExitCount),
                    "bg_pressure": String(bg.cumulativeMemoryPressureExitCount),
                    "bg_watchdog": String(bg.cumulativeAppWatchdogExitCount),
                    "bg_abnormal": String(bg.cumulativeAbnormalExitCount),
                    "bg_badaccess": String(bg.cumulativeBadAccessExitCount),
                    "bg_normal": String(bg.cumulativeNormalAppExitCount),
                    "bg_cpu": String(bg.cumulativeCPUResourceLimitExitCount),
                    "bg_task": String(bg.cumulativeBackgroundTaskAssertionTimeoutExitCount),
                ]
            )
        }
    }

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        for payload in payloads {
            for crash in payload.crashDiagnostics ?? [] {
                emit(crash)
            }
            // Watchdog/donma ayrı bir tanı ailesidir: uygulama ÖLDÜ ama
            // "çökme" değil, ana thread'in yanıt vermemesidir. `unclean_shutdown`
            // ikisini de aynı kovaya atıyordu; burada AYRILIR.
            for hang in payload.hangDiagnostics ?? [] {
                var props: [String: String] = [
                    "kind": "hang",
                    "ms": String(Int(hang.hangDuration.converted(to: .milliseconds).value)),
                ]
                // 2026-09-05 (HAT ⑮): donmanın YERİ de çöküşle aynı kapalı kümeyle
                // gider — yalnız kendi binary ofsetleri (≤5) + UUID. 21 dış-oyuncu
                // donması ilk oturumda (giriş duvarı · coachmark · tören) kümeleniyordu
                // ama sahnesi ±30 sn belirsizdi; ana thread'in NEREDE takıldığı buradan okunur.
                if let ozet = CrashFrames.ozetle(json: hang.callStackTree.jsonRepresentation()) {
                    for (k, v) in CrashFrames.props(ozet) { props[k] = v }
                }
                FunnelTelemetry.shared.emit(.crashDiagnostic, props: props)
            }
        }
    }

    // MARK: - Sınıflandırma

    private func emit(_ crash: MXCrashDiagnostic) {
        var props: [String: String] = ["kind": "crash"]

        // `signal` Swift trap'ini (SIGTRAP=5), OOM'u ve diğerlerini ayırır.
        if let signal = crash.signal?.intValue {
            props["sig"] = String(signal)
        }
        if let excType = crash.exceptionType?.intValue {
            props["exc"] = String(excType)
        }
        if let excCode = crash.exceptionCode?.intValue {
            props["code"] = String(excCode)
        }
        // ⚠ `terminationReason` SERBEST METİNDİR (ör. watchdog gerekçesi) ve
        // OLDUĞU GİBİ GÖNDERİLMEZ. Yalnız bilinen aileler SABİT bir koda
        // indirilir; tanınmayan hiçbir şey dışarı çıkmaz.
        props["why"] = Self.terminationCode(crash.terminationReason)

        // Hangi build çöktü — sürüm karşılaştırması bu alan olmadan yapılamaz.
        //
        // 🔴 2026-09-04 (F20.4): burası `crash.applicationVersion`ı — yani
        // PAZARLAMA sürümünü, "1.2" — `build` anahtarına yazıyordu ve
        // `FunnelTelemetry.emit` props'u zarfın üstüne yazdığı için prod'daki
        // 13 gerçek çöküşün 13'ünde `build` = "1.2" oldu: "hangi build çöktü"
        // sorusu, bu satırın kendi gerekçesi, cevaplanamadı. CFBundleVersion
        // `metaData.applicationBuildVersion`dadır; pazarlama sürümü `ver`e gider.
        // Nöbet: tools/numbers/cokus_build_guard.py.
        props["build"] = String(crash.metaData.applicationBuildVersion.prefix(12))
        props["ver"] = String(crash.applicationVersion.prefix(12))

        // 🔴 2026-09-05 (F20 · 20.17): ÇÖKÜŞÜN YERİ. 13 gerçek çöküşün 13'ü Swift
        // trap'ti ve NEREDE olduğu kayıtsızdı. `callStackTree`den YALNIZ kendi
        // binary'mizin ofsetleri (sayılar) + binaryUUID gider — sistem
        // kütüphaneleri, sembol, dosya adı, kullanıcı verisi GEÇMEZ. Kapalı küme
        // kuralı korunur; sembolizasyon yalnız bu Mac'teki dSYM ile yapılır.
        // Ayrıştırıcı ve sözleşme: `CrashFrames.swift`; nöbet cokus_cerceve_guard.py.
        if let ozet = CrashFrames.ozetle(json: crash.callStackTree.jsonRepresentation()) {
            for (k, v) in CrashFrames.props(ozet) { props[k] = v }
        }

        FunnelTelemetry.shared.emit(.crashDiagnostic, props: props)
    }

    /// Serbest metni KAPALI bir sözlüğe indirger. Eşleşmeyen her şey
    /// `other`dır — metnin kendisi ASLA gönderilmez.
    static func terminationCode(_ reason: String?) -> String {
        guard let r = reason?.lowercased(), !r.isEmpty else { return "none" }
        if r.contains("memory") || r.contains("jetsam") { return "oom" }
        if r.contains("watchdog") { return "watchdog" }
        if r.contains("cpu") { return "cpu" }
        if r.contains("thermal") { return "thermal" }
        if r.contains("namespace signal") || r.contains("signal") { return "signal" }
        return "other"
    }
}
