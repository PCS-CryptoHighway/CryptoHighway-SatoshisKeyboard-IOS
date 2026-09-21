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

// ── (b) ses sentezi ──────────────────────────────────────────────────────
// Referans üreticiyle AYNI ölçüm koşulları: 48 kHz, tohum 1, TEK akış.
let kit = SKSesSentezi.kitiUret(sampleRate: 48_000, tohum: 1)
var sesler: [String: Any] = [:]
for ses in SKSesSentezi.sentezSirasi {
    let d = kit[ses]!
    var tepe: Double = 0
    var toplam: Double = 0
    for x in d { let m = abs(Double(x)); if m > tepe { tepe = m }; toplam += m }
    var her512: [Double] = []
    var i = 0
    while i < d.count { her512.append(Double(d[i])); i += 512 }
    sesler[ses.rawValue] = [
        "sampleRate": 48_000,
        "length": d.count,
        "peak": tepe,
        "ortalamaMutlak": toplam / Double(d.count),
        "ilk32": d.prefix(32).map { Double($0) },
        "son32": d.suffix(32).map { Double($0) },
        "her512": her512,
    ] as [String: Any]
}
cikti["ses"] = ["sampleRate": 48_000, "seed": 1, "sesler": sesler]

// ── (c) uyanış vuruşları ─────────────────────────────────────────────────
cikti["vuruslar"] = [
    "sayi": SKUyanisVuruslari.tablo.count,
    "siraSayisi": SKUyanisVuruslari.sira.count,
    "sira": SKUyanisVuruslari.sira.map { $0.rawValue },
    "beats": SKUyanisVuruslari.tablo.map {
        ["id": $0.rawValue, "label": $0.etiket!, "saniye": $0.tabloSaniyesi!] as [String: Any]
    },
    "zamanlar": [
        "T_LINE1": SKUyanisZamanlari.satir1BaslamaMs,
        "T_LINE1_END": SKUyanisZamanlari.satir1BitisMs,
        "T_LINE2_END": SKUyanisZamanlari.satir2BitisMs,
        "T_PROMPT": SKUyanisZamanlari.istemMs,
        "WAKE_MS": SKUyanisZamanlari.uyanmaMs,
        "AI_DELAY_MS": SKUyanisZamanlari.aiGecikmesiMs,
        "OFFER_AFTER_AI_MS": SKUyanisZamanlari.teklifAiSonrasiMs,
        "RESULT_TO_BOARD_MS": SKUyanisZamanlari.sonuctanTabloyaMs,
        "BOARD_TO_CONNECT_MS": SKUyanisZamanlari.tablodanBaglantiyaMs,
    ],
]

print(j(cikti))
