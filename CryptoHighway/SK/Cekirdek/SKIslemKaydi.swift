//
//  SKIslemKaydi.swift
//  CryptoHighway · SK çekirdeği
//
//  İMZALI İŞLEM KAYDI — tablonun yeniden hesaplanabilir olması
//  ==========================================================
//
//  Üründe her işlem, fiyatı ve zaman damgasıyla bir oturum anahtarıyla
//  imzalanır; böylece liderlik tablosunu HERKES yeniden hesaplayabilir.
//  Prototipte bunun yerine demo bir oturum sırrıyla HMAC-SHA256 duruyor.
//
//  Kaynak: `sk-prototype/src/sim/trade-log.ts`.
//
//  ⚠ İKİ ALAN KÜMESİ, TEK SEBEP: eski kayıtlar mod · yüzde · maliyetler
//    listeye GİRMEDEN önce imzalanmıştı. Doğrulama önce bugünkü kümeyi,
//    tutmazsa V1 kümesini dener. Eski kaydı "geçersiz" saymak, oyuncunun
//    geçmişini silmek olurdu.
//
//  ⚠ SAYI BİÇİMİ SÖZLEŞMENİN PARÇASI: her sayı sekiz ondalıkla yazılır
//    (`toFixed(8)`). Bir basamak oynarsa imza tutmaz — bu yüzden biçim
//    burada, imzayla aynı dosyada.
//
import Foundation

/// İmzalanan kapanmış işlem. Alanlar prototipin `ClosedTrade`ıyla aynı adda.
public struct SKKapanmisIslem: Sendable {
    public let id: String
    public let marketId: String
    public let side: String
    public let leverage: Double
    public let margin: Double
    public let size: Double
    public let entryPrice: Double
    public let exitPrice: Double
    public let openedAt: Double
    public let closedAt: Double
    public let reason: String
    public let payout: Double
    public let pnlNet: Double
    public let mode: String
    public let waived: Bool
    public let pnlPct: Double
    public let maliyetToplami: Double

    public init(id: String, marketId: String, side: String, leverage: Double, margin: Double,
                size: Double, entryPrice: Double, exitPrice: Double, openedAt: Double,
                closedAt: Double, reason: String, payout: Double, pnlNet: Double,
                mode: String, waived: Bool, pnlPct: Double, maliyetToplami: Double) {
        self.id = id; self.marketId = marketId; self.side = side; self.leverage = leverage
        self.margin = margin; self.size = size; self.entryPrice = entryPrice
        self.exitPrice = exitPrice; self.openedAt = openedAt; self.closedAt = closedAt
        self.reason = reason; self.payout = payout; self.pnlNet = pnlNet
        self.mode = mode; self.waived = waived; self.pnlPct = pnlPct
        self.maliyetToplami = maliyetToplami
    }
}

public enum SKIslemKaydi {

    private static func sayi(_ d: Double) -> String { String(format: "%.8f", d) }

    /// V1 alanları — mod, yüzde ve maliyetler listeye girmeden önceki küme.
    private static func v1Alanlari(_ t: SKKapanmisIslem) -> [String] {
        ["id=\(t.id)", "marketId=\(t.marketId)", "side=\(t.side)",
         "leverage=\(sayi(t.leverage))", "margin=\(sayi(t.margin))", "size=\(sayi(t.size))",
         "entryPrice=\(sayi(t.entryPrice))", "exitPrice=\(sayi(t.exitPrice))",
         "openedAt=\(sayi(t.openedAt))", "closedAt=\(sayi(t.closedAt))",
         "reason=\(t.reason)", "payout=\(sayi(t.payout))", "pnlNet=\(sayi(t.pnlNet))"]
    }

    private static func bugunkuAlanlar(_ t: SKKapanmisIslem) -> [String] {
        v1Alanlari(t) + ["mode=\(t.mode)", "waived=\(t.waived)", "pnlPct=\(sayi(t.pnlPct))"]
    }

    /// Kapanış DTO'sunun `mode`u → kanondaki mod adı (X406, 2026-11-17).
    ///
    /// Sunucu kanonu satırın `skMode`'undan kurar (Server `terminal.adapter.ts`
    /// `skdenMod`: RANKED → `craft`, öteki her şey → `play`); DTO ise ekrana
    /// `classic` yazar (`terminal.service.ts` `modAdi`). Classic satırı
    /// (`skMode` null) kanonda **`play`**dır. Eski eşleme (`SKMod(rawValue:)`
    /// olmayınca adı aynen bırakmak) Classic'i `mode=classic` diye kurdu ve
    /// her Classic kaydı yerelde «GEÇERSİZ» çıktı (A'2b Y-B1).
    /// Bilinmeyen ad eşlenmez, aynen kalır → imza tutmaz (uydurma eşleme yok).
    public static func kanonModu(_ dtoModu: String) -> String {
        if dtoModu == "classic" { return SKMod.fun.prototipAdi }
        return SKMod(rawValue: dtoModu)?.prototipAdi ?? dtoModu
    }

    /// İmzalanan kanonik dize.
    public static func kanonik(_ t: SKKapanmisIslem) -> String {
        bugunkuAlanlar(t).joined(separator: "|") + "|costs=\(sayi(t.maliyetToplami))"
    }

    public static func oturumSirri(dunyaTohumu: String, adres: String) -> String {
        SKZar.sha256Hex("sk-session:\(dunyaTohumu):\(adres)")
    }

    public static func oturumAnahtariId(sir: String) -> String {
        String(SKZar.sha256Hex(sir).prefix(16))
    }

    /// ⚠ Ad `imzala`: `imza` adı `dogrula`nın parametre etiketiyle çakışıyor
    ///   ve derleyici çağrıyı parametreye bağlıyordu (ölçüldü, derleme hatası).
    public static func imzala(_ t: SKKapanmisIslem, sir: String) -> String {
        SKZar.hmacSha256Hex(anahtar: sir, mesaj: kanonik(t))
    }

    /// Kayıt bu sırla imzalanmış mı? Eski (V1) imzayı da kabul eder.
    public static func dogrula(_ t: SKKapanmisIslem, oturumAnahtariId kimlik: String,
                               imza gelenImza: String, sir: String) -> Bool {
        guard kimlik == oturumAnahtariId(sir: sir) else { return false }
        if gelenImza == imzala(t, sir: sir) { return true }
        return gelenImza == SKZar.hmacSha256Hex(anahtar: sir,
                                                mesaj: v1Alanlari(t).joined(separator: "|"))
    }
}
