// cokus_cerceve_probe.swift — CrashFrames ayrıştırıcısının FİKSTÜR sınavı (2026-09-05, 20.17)
//
// Derle + koş:
//   swiftc -O CryptoHighway/Service/CrashFrames.swift tools/numbers/cokus_cerceve_probe.swift -o /tmp/chw-cokus-probe && /tmp/chw-cokus-probe
// Çıkış 0 = 6 iddia geçti. Nöbet (cokus_cerceve_guard.py) bunu koşturur.
//
// Fikstür: MetricKit biçiminde iki iş parçacığı; ikincisi `threadAttributed`.
// Yol (kökten yaprağa): CryptoHighway(main) → UIKitCore → CryptoHighway(0x1a2b) →
// CryptoHighway(0x2c3d) → libswiftCore (trap). Beklenen: tepe sistem (ftop 0),
// uygulama ofsetleri tepeden aşağı: 0x2c3d, 0x1a2b, 0x100 (main) → 3 çerçeve.
import Foundation

@main
struct Probe {
    static var hata = 0
    static func iddia(_ ad: String, _ ok: Bool) {
        print((ok ? "   ✓ " : "   ✕ ") + ad)
        if !ok { hata += 1 }
    }

    static func main() {
        let fixture = """
        {"callStackPerThread":true,"callStacks":[
         {"threadAttributed":false,"callStackRootFrames":[{"binaryName":"libdispatch.dylib","binaryUUID":"D","offsetIntoBinaryTextSegment":1,"sampleCount":1,"subFrames":[]}]},
         {"threadAttributed":true,"callStackRootFrames":[
           {"binaryName":"CryptoHighway","binaryUUID":"AAAA-BBBB","offsetIntoBinaryTextSegment":256,"sampleCount":1,"subFrames":[
             {"binaryName":"UIKitCore","binaryUUID":"U","offsetIntoBinaryTextSegment":999,"sampleCount":1,"subFrames":[
               {"binaryName":"CryptoHighway","binaryUUID":"AAAA-BBBB","offsetIntoBinaryTextSegment":6699,"sampleCount":1,"subFrames":[
                 {"binaryName":"CryptoHighway","binaryUUID":"AAAA-BBBB","offsetIntoBinaryTextSegment":11325,"sampleCount":1,"subFrames":[
                   {"binaryName":"libswiftCore.dylib","binaryUUID":"S","offsetIntoBinaryTextSegment":4242,"sampleCount":1,"subFrames":[]}
                 ]}
               ]}
             ]}
           ]}
         ]}
        ]}
        """
        guard let ozet = CrashFrames.ozetle(json: Data(fixture.utf8)) else {
            print("   ✕ ayrıştırıcı nil döndü"); exit(1)
        }
        iddia("çöken iş parçacığı seçildi (threadAttributed), tepe sistem → ftop=0", ozet.topIsApp == false)
        iddia("uygulama ofsetleri TEPEDEN AŞAĞI: 0x2c3d, 0x1a2b, 0x100", ozet.offsets == ["0x2c3d", "0x1a2b", "0x100"])
        iddia("uuid uygulama binary'sinden", ozet.uuid == "AAAA-BBBB")
        let p = CrashFrames.props(ozet)
        iddia("props kapalı küme: f0..f2 + fuuid (tiresiz, ≤32: acceptToken kapısı) + ftop + fn; sistem adı YOK",
              p["f0"] == "0x2c3d" && p["f2"] == "0x100" && p["fn"] == "3" && p["fuuid"] == "AAAABBBB" && p["ftop"] == "0"
              && p.values.allSatisfy { $0.count <= 32 && !$0.contains("-") || $0.hasPrefix("0x") }
              && !p.values.contains { $0.contains("libswift") || $0.contains("UIKit") })
        // ≤5 sınırı: 8 uygulama çerçeveli zincir
        var derin = "{\"callStacks\":[{\"threadAttributed\":true,\"callStackRootFrames\":["
        var kapanis = ""
        for i in 0..<8 {
            derin += "{\"binaryName\":\"CryptoHighway\",\"binaryUUID\":\"X\",\"offsetIntoBinaryTextSegment\":\(100 + i),\"sampleCount\":1,\"subFrames\":["
            kapanis += "]}"
        }
        derin += kapanis + "]}]}"
        let o2 = CrashFrames.ozetle(json: Data(derin.utf8))
        iddia("en fazla 5 çerçeve, tepeden (107,106,105,104,103)", o2?.offsets == ["0x6b", "0x6a", "0x69", "0x68", "0x67"] && o2?.topIsApp == true)
        iddia("bozuk JSON → nil (sessiz tahmin yok)", CrashFrames.ozetle(json: Data("{}".utf8)) == nil)
        print(hata == 0 ? "✅ ÇÖKÜŞ ÇERÇEVESİ AYRIŞTIRICISI TEMİZ (6 iddia)" : "🔴 \(hata) iddia düştü")
        exit(hata == 0 ? 0 : 1)
    }
}
