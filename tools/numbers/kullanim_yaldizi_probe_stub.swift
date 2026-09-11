import Foundation

// KULLANIM YALDIZI PROBE — STUB (2026-09-11)
// Yalnız derleme/sınav: gerçek `AppLocale`in `WornMetin`in kullandığı iki
// üyesi. Uygulama hedefine GİRMEZ (tools/ altında). Nöbet Y0 bu stub'ı
// `WornMetin.swift` + `kullanim_yaldizi_probe.swift` ile `swiftc` ile derler
// ve KOŞTURUR — derlenmeyen kanıt kanıt değildir.
enum AppLocale {
    static var code: String { "en" }
    static func bundle(for code: String) -> Bundle { Bundle.main }
}
