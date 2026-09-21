//
//  Sinav.swift — SK çekirdeğinin ÖLÇÜM HARNESS'İ (ürün kodu DEĞİL)
//
//  `swiftc` ile çekirdek dosyalarıyla birlikte derlenir, çalıştırılır ve
//  JSON basar. `tools/numbers/sk_cekirdek_guard.py` o JSON'u prototipin
//  ürettiği referansla karşılaştırır. Uygulama hedefine GİRMEZ: bu dosya
//  `tools/` altındadır, `CryptoHighway/` altında değil.
//
import Foundation

func j(_ v: Any) -> String {
    let d = try! JSONSerialization.data(withJSONObject: v, options: [.sortedKeys, .fragmentsAllowed])
    return String(data: d, encoding: .utf8)!
}

var cikti: [String: Any] = [:]

// ── (a) klavye düzeni ────────────────────────────────────────────────────
cikti["duzen"] = [
    "olcu": [
        "U": SKKlavyeDuzeni.birim,
        "GAP": SKKlavyeDuzeni.bosluk,
        "PAD": SKKlavyeDuzeni.kenar,
        "COLS": SKKlavyeDuzeni.sutun,
        "CHIN": SKKlavyeDuzeni.cene,
        "WIDTH": SKKlavyeDuzeni.genislik,
        "HEIGHT": SKKlavyeDuzeni.yukseklik,
        "KEYS_BOTTOM": SKKlavyeDuzeni.tuslarAlt,
        "dalgaKatsayisi": SKKlavyeDuzeni.dalgaKatsayisi,
        "flashMs": SKKlavyeDuzeni.parlamaSuresiMs,
    ],
    "satirSayisi": SKKlavyeDuzeni.satirlar.count,
    "tusSayisi": SKKlavyeDuzeni.tuslar.count,
    "satirlar": SKKlavyeDuzeni.satirlar.map { satir in
        satir.map { ["code": $0.kod, "label": $0.etiket, "w": $0.birim] as [String: Any] }
    },
    "yerlesim": SKKlavyeDuzeni.tuslar.map {
        ["code": $0.kod, "x": $0.x, "y": $0.y, "width": $0.genislik,
         "height": $0.yukseklik, "cx": $0.merkezX, "cy": $0.merkezY] as [String: Any]
    },
    "gecikmeler": [
        "Space": SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: "Space"),
        "KeyQ": SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: "KeyQ"),
        "Escape": SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: "Escape"),
    ],
    "engraved": SKKlavyeDuzeni.kazima,
    "cracks": SKKlavyeDuzeni.catlaklar,
]

print(j(cikti))
