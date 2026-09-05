//
//  CrashFrames.swift
//  CryptoHighway
//
//  ÇÖKÜŞÜN YERİ — MetricKit çağrı ağacından YALNIZ KENDİ BINARY'MİZİN
//  ofsetleri (2026-09-05, F20 · 20.17)
//
//  ═══ NEDEN VAR ═════════════════════════════════════════════════════════════
//  F20.4 ölçümü: gerçek cihazda 13 çöküş tanısı, hepsi Swift trap (sig 5 ·
//  exc 6 · code 1 = fatalError / precondition / force-unwrap / dizin taşması),
//  hepsi TEK cihazdan — ve NEREDE olduğu kayıtlı değil. `CrashDiagnostics`
//  bilerek `callStackTree`e dokunmuyordu: "serbest metin / kullanıcı verisi
//  GEÇMEZ" kuralı (AuthTelemetry mühürlü kural, tasarım kararı — Reader hükmü
//  değil). Kural KORUNUR ve yer bulunur:
//
//  ═══ GÖNDERİLEN ŞEY — kapalı küme, yalnız sayılar ═══════════════════════════
//  · YALNIZ `binaryName == "CryptoHighway"` (kendi uygulamamız) çerçeveleri.
//    Sistem kütüphaneleri (libswiftCore, UIKit, Foundation…) GÖNDERİLMEZ —
//    ne adları ne ofsetleri. Kapalı küme: tek binary.
//  · Her çerçeve bir SAYI: `offsetIntoBinaryTextSegment` (hex). Dosya adı,
//    sembol, satır YOK — onlar yalnız bu Mac'teki dSYM ile
//    (`~/Library/Developer/Xcode/DerivedData/chw-tf/CryptoHighway-<build>.xcarchive`)
//    `atos -o … -arch arm64 -l 0x100000000 0x1000<ofset>` ile çözülür.
//  · `binaryUUID` (hex, 36 kr): doğru dSYM'i seçmek için. Kullanıcıya dair
//    hiçbir şey taşımaz.
//  · En fazla 5 çerçeve (yığının TEPESİNDEN: çöken satıra en yakın olan önce).
//  · Çöken iş parçacığı (`threadAttributed == true`); yoksa ilk iş parçacığı.
//
//  MetricKit JSON biçimi (`MXCallStackTree.jsonRepresentation()`):
//    { "callStacks": [ { "threadAttributed": Bool,
//        "callStackRootFrames": [ { "binaryName", "binaryUUID",
//           "offsetIntoBinaryTextSegment", "address", "sampleCount",
//           "subFrames": [ … aynı biçim … ] } ] } ],
//      "callStackPerThread": Bool }
//  Kök çerçeve iş parçacığının BAŞLANGICIDIR; çöküş noktası EN DERİN
//  `subFrames` yaprağıdır. Bu yüzden yaprağa inilir, yol TERS çevrilir.
//
//  Nöbet: tools/numbers/cokus_cerceve_guard.py (kapalı küme + ≤5 + yalnız
//  sayı) · tools/numbers/cokus_cerceve_probe.swift (fikstürle ayrıştırıcı sınavı).
//

import Foundation

enum CrashFrames {
    /// Kendi uygulamamızın binary adı (Info.plist CFBundleExecutable).
    static let appBinary = "CryptoHighway"
    static let maxFrames = 5

    struct Ozet: Equatable {
        /// Yığının tepesinden aşağı, yalnız uygulama çerçevelerinin hex ofsetleri (≤5).
        let offsets: [String]
        /// Uygulama binary'sinin UUID'si (dSYM eşleşmesi için); yoksa boş.
        let uuid: String
        /// Yığının EN TEPESİNDEKİ çerçeve uygulamamız mı (1) yoksa sistem mi (0).
        let topIsApp: Bool
    }

    /// `MXCallStackTree.jsonRepresentation()` verisinden özet. Hata/şekil
    /// uyumsuzluğunda `nil` — sessiz tahmin yok.
    static func ozetle(json: Data) -> Ozet? {
        guard let kok = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let stacks = kok["callStacks"] as? [[String: Any]], !stacks.isEmpty
        else { return nil }
        let secilen = stacks.first { ($0["threadAttributed"] as? Bool) == true } ?? stacks[0]
        guard let rootFrames = secilen["callStackRootFrames"] as? [[String: Any]],
              let root = rootFrames.first
        else { return nil }

        // Kökten yaprağa in (her düzeyde ilk alt çerçeve — örneklenmiş yol).
        var yol: [[String: Any]] = []
        var cur: [String: Any]? = root
        var derinlik = 0
        while let f = cur, derinlik < 512 {
            yol.append(f)
            cur = (f["subFrames"] as? [[String: Any]])?.first
            derinlik += 1
        }
        let tepedenAsagi = Array(yol.reversed())
        guard let tepe = tepedenAsagi.first else { return nil }

        var offsets: [String] = []
        var uuid = ""
        for f in tepedenAsagi where (f["binaryName"] as? String) == appBinary {
            guard let off = f["offsetIntoBinaryTextSegment"] as? NSNumber else { continue }
            offsets.append("0x" + String(off.uint64Value, radix: 16))
            if uuid.isEmpty, let u = f["binaryUUID"] as? String { uuid = u }
            if offsets.count >= maxFrames { break }
        }
        return Ozet(offsets: offsets, uuid: uuid, topIsApp: (tepe["binaryName"] as? String) == appBinary)
    }

    /// Telemetri props'una yazılacak KAPALI küme: `f0…f4` (hex), `fuuid`, `ftop`, `fn`.
    /// ⚠ `FunnelTelemetry.emit` her değeri `AuthTelemetry.acceptToken`dan geçirir:
    /// ≤32 karakter, alfasayısal + `._-:`; uymayan çift SESSİZCE DÜŞER. UUID 36
    /// karakterdir (tireli) → tireler atılır, 32 hex kalır; kimlik kaybolmaz.
    static func props(_ o: Ozet) -> [String: String] {
        var p: [String: String] = ["ftop": o.topIsApp ? "1" : "0", "fn": String(o.offsets.count)]
        for (i, off) in o.offsets.prefix(maxFrames).enumerated() { p["f\(i)"] = off }
        if !o.uuid.isEmpty {
            p["fuuid"] = String(o.uuid.replacingOccurrences(of: "-", with: "").prefix(32))
        }
        return p
    }
}
