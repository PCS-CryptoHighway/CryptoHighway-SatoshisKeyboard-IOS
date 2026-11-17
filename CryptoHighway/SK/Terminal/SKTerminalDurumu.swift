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
    /// X286 · B108: girdinin değişmesi açılış reddinin bandını siler (`bant.girdiDegisti`).
    var marjMetni = "" { didSet { if marjMetni != oldValue { bant.girdiDegisti() } } }
    var tpMetni = "" { didSet { formSembolu = sembol; if tpMetni != oldValue { bant.girdiDegisti() } } }
    var slMetni = "" { didSet { formSembolu = sembol; if slMetni != oldValue { bant.girdiDegisti() } } }
    var trailMetni = "" { didSet { if trailMetni != oldValue { bant.girdiDegisti() } } }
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
    /// Tek satır dürüst durum (409 vb.); `nil` = satır yok. Kaynağıyla birlikte `bant`ta tutulur.
    var durumSatiri: SKTerminalHatasi? { bant.satir }
    /// X286 · B108 (TF 2017 pozisyon akışı 2): bant KAYNAĞINI bilir. 5 sn'lik kotasyon tazelemesi
    /// yalnız kotasyonun kendi bandını siler; açılış reddi (geçersiz tetik · sanal dolar · batarya ·
    /// pozisyon açık · teminat yok) yeni basışa ya da girdinin değişmesine dek kalır.
    private(set) var bant = SKTekSatirBant<SKTerminalHatasi>()
    /// SK·AI'ın formda işaretlediği taraf ("Order ready: LONG SOL $250"):
    /// formun tarafını seçer (`secilenYon`), basmaz (I-d; ajan tetiği çekmez).
    /// Pilot `fill` formun `side`ını da yazar (`terminalStore.ts:38`).
    var onerilenYon: SKYon? { didSet { if let y = onerilenYon { secilenYon = y } } }
    /// X262 · KARAR 160 (e) (TF 2017 S4): formun tarafı = SON BASILAN taraf (pilot
    /// `form.side`, `OrderPanel.tsx:76,86`; varsayılan `long`, `terminalStore.ts:27`).
    /// Kotasyon bu tarafla istenir (SHORT'a basan oyuncu formda SHORT'un likidasyonunu
    /// görür) ve tuş SEÇİLİ görünümüyle vurgulanır. Pazar değişince KALIR (pilot korur).
    var secilenYon: SKYon = .long { didSet { if secilenYon != oldValue { bant.girdiDegisti() } } }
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

    /// X286 · B99-a: kuşanılı klavyenin kaldıracı — NEW POSITION başlığı ve EQUIPPED KEYBOARD yuvası
    /// AYNI rol, TEK kaynak: önce sunucu kotasyonunun kaldıracı, yoksa açık SK_1 pozisyonunun
    /// (`PositionDTO.leverage`, sunucunun). İkisi de yoksa `nil` → «—» (uydurma yok, B99 BİLEREK).
    /// Önce başlık yalnız kotasyonu okuyordu: açık pozisyonla açılan uygulamada başlık «—», yuva «1,0x».
    func kusanilanKaldirac(_ acikPozisyonlar: [SKPozisyonDTO]) -> Double? {
        kaldirac ?? Self.sk1Pozisyonu(acikPozisyonlar)?.leverage
    }

    /// Bu kural setinin (SK_1) açık pozisyonu; CH_13 satırı klavyeyi anlatmaz.
    nonisolated static func sk1Pozisyonu(_ acikPozisyonlar: [SKPozisyonDTO]) -> SKPozisyonDTO? {
        acikPozisyonlar.first { $0.rulesVersion == "SK_1" }
    }

    /// Terminal-pazar (KUYRUK, 544-b karesi: ETH formunda BTC'nin 77932 TP/SL'si). Pilot
    /// `terminalStore.setMarket` gibi: pazara bağlı alanlar boşalır — TP · SL mutlak fiyattır,
    /// TRAIL pilotla birlikte gider; eski pazarın kotasyonu (giriş · likidasyon fiyatı) yeni
    /// kotasyon gelene dek ETH formunda BTC fiyatı basmasın diye düşer. Marj (USD) · kaldıraç
    /// (klavyenin) · önerilen yön pazardan bağımsızdır, kalır (pilot da korur).
    private func pazarDegisti() {
        tpMetni = ""; slMetni = ""; trailMetni = ""
        sonKotasyon = nil
        bant.girdiDegisti()
    }

    func mesgulYap(_ v: Bool) { mesgul = v }
    func kapatKur() { kapatKuruluAni = Date() }
    func kapatKurulumuDus() { kapatKuruluAni = nil }
    /// Bandı yazar ya da (`nil`) siler; `kaynak` kimin yazdığını söyler (X286 · B108).
    func durum(_ h: SKTerminalHatasi?, kaynak: SKBantKaynagi) { bant.yaz(h, kaynak: kaynak) }
    /// Düşüşün TEK sesi: hata sınıflanır ve `SKYuzeyDurumu` tek satırında
    /// oyuncuya okunur (`yutan_dusus_guard` bu huniyi konuşan dal sayar).
    func hataGoster(_ e: Error, kaynak: SKBantKaynagi) { bant.yaz(SKTerminalHatasi.sinifla(e), kaynak: kaynak) }
    /// Başarılı kotasyon tazelemesi: yalnız KOTASYONUN bandını siler (açılış reddi kalır).
    func kotasyonBandiniSil() { bant.kotasyonGeldi() }

    /// Girdi alanına UYGULAMANIN yazdığı sayı (dil-rol K7): ondalık ayraç
    /// seçili dilden (TR `2,99` · EN `2.99`), binlik yok — klavye TR'de virgül
    /// verir; `sayi` iki ayracı da okur. Tek kapı: %10 çipi, TP/SL/TRAIL ön
    /// dolumu, ajan ön dolumu (nöbet `dil_rol_guard` G1).
    /// K6 · I-K6-2: gövde `SKSayi` (gruplamasız, kesin yuvarlama). `hane` yoksa
    /// 0–8 hane, sondaki sıfır düşer — `String(v)` kayan nokta kuyruğu
    /// (`0,30000000000000004`) ya da üs (`1e-05`) basamaz.
    nonisolated static func girdiMetni(_ v: Double, hane: Int? = nil, dil: SKParaDili) -> String {
        let ham = SKSayi.sayi(v, hane: hane.map { $0...$0 } ?? 0...8, dil: .en, gruplama: false)
        // X404 · KARAR (B): uygulamanın yazdığı sayı belirsiz biçime düşmez — `187.125`
        // (1-3 hane + tam 3 ondalık) okurken belirsizdir; sona sıfır eklenir (`187,1250`), değer aynı.
        let dolgu = SKAjanKomut.miktarOkuma(ham) == .belirsiz ? "0" : ""
        return ham.replacingOccurrences(of: ".", with: dil.ondalik) + dolgu
    }

    /// Oyuncunun yazdığı sayı → değer; belirsiz (`1,500` · `1.500`) ve okunamayan → `nil`.
    /// X404 · 28. denetim B1: kural SK·AI ile TEK (`SKAjanKomut.miktarOkuma`). Önce burada
    /// ayrı bir kural vardı (son virgül hep ondalık): EN `10,000` → 10 (ajan 10000),
    /// `1,250,000` → 1250 — aynı rolde 1000 kat fark.
    static func sayi(_ s: String) -> Double? { okuma(s).deger }

    /// X404 · Onay 296 Ş2: alanların her biri boş ya da okunur mu? Yazılı ama okunamayan (belirsiz ya da
    /// geçersiz) alan varken açılış / tetik isteği gitmez; bant `.sayiOkunamadi`.
    static func okunur(_ metinler: [String]) -> Bool {
        metinler.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty || sayi($0) != nil }
    }

    /// Alanın okunuşu (boşluklar atılır). `belirsiz` alanla açılış yapılmaz (`SKEmirPaneli.ac`).
    static func okuma(_ s: String) -> SKMiktarOkuma {
        SKAjanKomut.miktarOkuma(s.replacingOccurrences(of: " ", with: ""))
    }
}

/// X286 · B108: tek satır bandı kim yazdı.
enum SKBantKaynagi: Equatable, Sendable {
    /// `POST /quote` döngüsü (ulaşılamadı · Ranked kapalı …): bir sonraki başarılı kotasyon siler.
    case kotasyon
    /// LONG / SHORT basışının reddi: yeni basış ya da girdinin değişmesi siler, kotasyon döngüsü DEĞİL.
    case acilis
}

/// X286 · B108: kaynağını bilen tek satır bant — saf (nöbet probe'u derler). Önce kotasyon döngüsü her
/// başarılı tazelemede (5 sn) bandı koşulsuz siliyordu: açılış reddi 0–5 sn arası rastgele bir süre yaşıyordu.
struct SKTekSatirBant<Satir: Equatable>: Equatable {
    private(set) var satir: Satir?
    private(set) var kaynak: SKBantKaynagi?

    mutating func yaz(_ s: Satir?, kaynak k: SKBantKaynagi) {
        satir = s
        kaynak = s == nil ? nil : k
    }

    /// Başarılı kotasyon: yalnız kotasyonun yazdığı bant düşer.
    mutating func kotasyonGeldi() {
        if kaynak == .kotasyon { yaz(nil, kaynak: .kotasyon) }
    }

    /// Formun girdisi (teminat · TP · SL · TRAIL · taraf · pazar) değişti: açılış reddi artık eski girdinin.
    mutating func girdiDegisti() {
        if kaynak == .acilis { yaz(nil, kaynak: .acilis) }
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
