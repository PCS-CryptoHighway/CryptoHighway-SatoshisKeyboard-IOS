//
//  SKTerminalDurumu.swift
//  CryptoHighway · Satoshi's Keyboard · terminalin ekran durumu (M1-D I-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Kökün gözlediği TEK nesne (mimari notu §2 kök disiplini): seçili piyasa,
//  emir formu (marj · tetikler), son sunucu kotasyonu, meşgul bayrağı ve tek
//  satırlık dürüst durum. Olayda değişir, saniyede değil; fiyat burada YOK
//  (`SKTerminalBeslemeOkuyucu` yapraklarda).
//
//  `@Observable`: her yaprak yalnız OKUDUĞU alana abonedir — marj yazılırken
//  market şeridi yeniden değerlendirilmez.
//
//  ═══ TEMA HEX (grafik için) ═══════════════════════════════════════════════
//  WKWebView rol okuyamaz; çizgi rengi `SKTemaHex` ile temanın paletinden
//  string olarak verilir (`kanon_disi_hex`: ham hex yazılmaz, palet okunur).
//

import Foundation
import Observation

@MainActor
@Observable
final class SKTerminalDurumu {
    static let ortak = SKTerminalDurumu()

    /// Seçili piyasa (`SKPazarDTO.id` = sembol: BTC · ETH · SOL · JUP). Üç yazan (pazar
    /// listesi · tahta kopyası · SK·AI ön dolumu) bu tek kapıdan geçer.
    var sembol = "BTC" { didSet { if sembol != oldValue { pazarDegisti() } } }
    /// Emir formu — metin olarak (girdi alanları), sayı `marj`/`tp`/`sl`/`trailPct`.
    var marjMetni = ""
    var tpMetni = "" { didSet { formSembolu = sembol } }
    var slMetni = "" { didSet { formSembolu = sembol } }
    var trailMetni = ""
    /// 544-b d1 (denetim K1): form TP/SL'nin YAZILDIĞI pazar. Önizleme çizgisi yalnız bu
    /// pazarda çizilir — yoksa eski pazarın fiyatı yeni grafiğin otomatik ölçeğini ezer
    /// (BTC TP'si ETH grafiğinde mumları düz çizgiye indirir). Ajanın sırası fark etmez.
    /// Pazar değişince form zaten boşalır (`pazarDegisti`); bu kapı ikinci kat.
    private(set) var formSembolu = "BTC"
    /// Son sunucu kotasyonu (bağlayıcı sayılar) ve hangi girdiyle alındığı.
    private(set) var sonKotasyon: SKKotasyonDTO?
    private(set) var sonKotasyonAnahtari = ""
    /// Sunucunun bu klavye için verdiği kaldıraç (kotasyondan; `nil` = henüz bilinmiyor).
    private(set) var kaldirac: Double?
    /// Sunucunun kotasyonla verdiği kuşanılmış klavye özeti (`nil` = henüz yok).
    private(set) var klavye: SKKlavyeOzetiDTO?
    /// Açılış isteği yolda (ikinci basış yutulur, §2.6).
    private(set) var mesgul = false
    /// Tek satır dürüst durum (409 vb.); `nil` = satır yok.
    private(set) var durumSatiri: SKTerminalHatasi?
    /// SK·AI'ın formda işaretlediği taraf ("Order ready: LONG SOL $250"):
    /// formun tarafını seçer (`secilenYon`), basmaz (I-d; ajan tetiği çekmez).
    /// Pilot `fill` formun `side`ını da yazar (`terminalStore.ts:38`).
    var onerilenYon: SKYon? { didSet { if let y = onerilenYon { secilenYon = y } } }
    /// X262 · KARAR 160 (e) (TF 2017 S4): formun tarafı = SON BASILAN taraf (pilot
    /// `form.side`, `OrderPanel.tsx:76,86`; varsayılan `long`, `terminalStore.ts:27`).
    /// Kotasyon bu tarafla istenir (SHORT'a basan oyuncu formda SHORT'un likidasyonunu
    /// görür) ve tuş SEÇİLİ görünümüyle vurgulanır. Pazar değişince KALIR (pilot korur).
    var secilenYon: SKYon = .long
    /// SK·AI "close" dedi: CLOSE tuşu KURULU (8 s nabız, I-c kartı okur).
    /// Kurulan tuşa yine oyuncu basar.
    private(set) var kapatKuruluAni: Date?

    private init() {}

    var marj: Double? { Self.sayi(marjMetni) }
    var tp: Double? { Self.sayi(tpMetni) }
    var sl: Double? { Self.sayi(slMetni) }
    var trailPct: Double? { Self.sayi(trailMetni) }

    /// Kotasyonu geçersiz kılan girdilerin anahtarı (`.task(id:)` bunu izler).
    /// X262: taraf da anahtardadır — taraf değişince yeni kotasyon (pilot `quoteCosts(market, form.side, …)`).
    var kotasyonAnahtari: String { "\(sembol)|\(marjMetni)|\(secilenYon.rawValue)" }

    func kotasyonGeldi(_ k: SKKotasyonDTO, anahtar: String) {
        sonKotasyon = k
        sonKotasyonAnahtari = anahtar
        if let l = k.leverage { kaldirac = l } else if let m = marj, m > 0 { kaldirac = k.size / m }
        if let kb = k.keyboard { klavye = kb }
    }

    func kotasyonDustu() { sonKotasyon = nil }

    /// Terminal-pazar (KUYRUK, 544-b karesi: ETH formunda BTC'nin 77932 TP/SL'si). Pilot
    /// `terminalStore.setMarket` gibi: pazara bağlı alanlar boşalır — TP · SL mutlak fiyattır,
    /// TRAIL pilotla birlikte gider; eski pazarın kotasyonu (giriş · likidasyon fiyatı) yeni
    /// kotasyon gelene dek ETH formunda BTC fiyatı basmasın diye düşer. Marj (USD) · kaldıraç
    /// (klavyenin) · önerilen yön pazardan bağımsızdır, kalır (pilot da korur).
    private func pazarDegisti() {
        tpMetni = ""; slMetni = ""; trailMetni = ""
        sonKotasyon = nil
    }

    func mesgulYap(_ v: Bool) { mesgul = v }
    func kapatKur() { kapatKuruluAni = Date() }
    func kapatKurulumuDus() { kapatKuruluAni = nil }
    func durum(_ h: SKTerminalHatasi?) { durumSatiri = h }
    /// Düşüşün TEK sesi: hata sınıflanır ve `SKYuzeyDurumu` tek satırında
    /// oyuncuya okunur (`yutan_dusus_guard` bu huniyi konuşan dal sayar).
    func hataGoster(_ e: Error) { durumSatiri = SKTerminalHatasi.sinifla(e) }

    /// Girdi alanına UYGULAMANIN yazdığı sayı (dil-rol K7): ondalık ayraç
    /// seçili dilden (TR `2,99` · EN `2.99`), binlik yok — klavye TR'de virgül
    /// verir; `sayi` iki ayracı da okur. Tek kapı: %10 çipi, TP/SL/TRAIL ön
    /// dolumu, ajan ön dolumu (nöbet `dil_rol_guard` G1).
    /// K6 · I-K6-2: gövde `SKSayi` (gruplamasız, kesin yuvarlama). `hane` yoksa
    /// 0–8 hane, sondaki sıfır düşer — `String(v)` kayan nokta kuyruğu
    /// (`0,30000000000000004`) ya da üs (`1e-05`) basamaz.
    nonisolated static func girdiMetni(_ v: Double, hane: Int? = nil, dil: SKParaDili) -> String {
        let ham = SKSayi.sayi(v, hane: hane.map { $0...$0 } ?? 0...8, dil: .en, gruplama: false)
        return ham.replacingOccurrences(of: ".", with: dil.ondalik)
    }

    /// "1,250.50" · "1250,5" · "1250" → 1250.5 (oyuncu yazımı; virgül de nokta da).
    static func sayi(_ s: String) -> Double? {
        let t = s.replacingOccurrences(of: " ", with: "")
        guard !t.isEmpty else { return nil }
        // Hem "1,250.50" hem "1250,50": son ayraç ondalıktır.
        let sonVirgul = t.lastIndex(of: ","), sonNokta = t.lastIndex(of: ".")
        // K6 · I-K6-2: TR `1.250,50` → 125050 (100 kat) basıyordu — virgülün
        // indeksi `t`ninken noktası silinmiş dizede aranıyordu. RN `girdiSayisi`
        // gibi: sol yandaki iki ayraç da binliktir, sağ yan ondalıktır.
        var temiz = t
        if let v = sonVirgul, sonNokta == nil || v > sonNokta! {
            let ayrac: (Character) -> Bool = { $0 == "." || $0 == "," }
            temiz = String(t[..<v].filter { !ayrac($0) }) + "." + String(t[t.index(after: v)...].filter { !ayrac($0) })
        } else {
            temiz = t.replacingOccurrences(of: ",", with: "")
        }
        guard let d = Double(temiz), d.isFinite, d >= 0 else { return nil }
        return d
    }
}

/// Temanın rol renkleri, WKWebView için `#RRGGBB`. Tek yer.
enum SKTemaHex {
    private static func hex(_ h: String) -> String { h.hasPrefix("#") ? h : "#" + h }
    /// `rdlVeri` — Pro paletinin `veri`si `lfaSecondBlue` ile aynı hex (SKTema: 53EAFD).
    @MainActor static var veri: String { hex(TemaYonetici.palet.veri) }
    @MainActor static var zarar: String { hex(TemaYonetici.palet.zarar) }
    @MainActor static var amber: String { hex(TemaYonetici.palet.amber) }
    /// `rdlVurgu` (= `brandCyan`, `palet.vurgu`).
    @MainActor static var vurgu: String { hex(TemaYonetici.palet.vurgu) }
    @MainActor static var soluk: String { hex(TemaYonetici.palet.soluk) }
    @MainActor static var metin: String { hex(TemaYonetici.palet.metin) }
}
