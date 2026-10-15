//
//  SKCuzdanDurtusu.swift
//  CryptoHighway · Satoshi's Keyboard · `sk:wallet` dürtüsünün SAF kuralı (M4 · I5-d eki)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server M2 (`features/sk-cuzdan/cuzdan.socket.ts`) bakiye değişince kişiye
//  `{ type: 'sk:wallet', payload: { reason } }` gönderir. Bu bir DÜRTMEDİR,
//  yükleme değil: bakiye TAŞIMAZ; gerçek tek yerde (REST) kalır. Bu dosya
//  kareden yalnız sebebi okur — hiçbir sayı okumaz. Bakiyeyi yeniden okutan
//  bağ `SKCuzdanDurtusuBagi.swift`tedir (UIKit/ViewModel'e dokunur; bu dosya
//  Foundation-only kalır ki nöbet `swiftc` ile tek başına derleyip koşsun).
//
//  Emsal: RN `cuzdanDurtusu.ts` (dal `sk-ws-cuzdan`) · iOS `clash:changed`.
//  Yoklama eklenmez: dürtü gelince okunur, gelmezse okunmaz.
//

import Foundation

enum SKCuzdanDurtusu {
    /// Server `SkCuzdanDurtuSebebi` aynası (nöbet her koşuda karşılaştırır).
    /// Tanınmayan sebep de bakiyeyi okutur — yeni bir sunucu sebebi sessizce
    /// kaybolmasın; liste yalnız ayrışmayı görünür kılar.
    static let sebepler: [String] = [
        "starterPack",
        "starterKit",
        "forge",
        "pack",
        "streak",
        "trial",
        "quest",
        "topup",
    ]

    /// Bu sebep `/sk/path`i de tazeler mi (Blok 267 · T3): deneme başladı ya da
    /// ember — sunucu denemesi değişti (web `onTrialNudge`). Ötekiler yalnız bakiye.
    static func yolTazeler(_ sebep: String) -> Bool { sebep == "trial" }

    /// Kare `sk:wallet` ise sebebi döner (sebep yoksa ya da metin değilse ""),
    /// değilse `nil`. Payload'dan sayı OKUNMAZ.
    static func sebep(_ veri: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: veri) as? [String: Any],
              json["type"] as? String == "sk:wallet" else { return nil }
        let payload = json["payload"] as? [String: Any]
        return payload?["reason"] as? String ?? ""
    }
}
