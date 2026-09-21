//
//  SKParcacik.swift
//  CryptoHighway · SK çekirdeği
//
//  PARÇACIK FİZİĞİ — sabitler ve adım fonksiyonu (ÇİZİM YOK)
//  ========================================================
//
//  Kutlamaların dört parçacığı: köz, kıvılcım, tuş konfetisi, buhar. Bu dosya
//  yalnız DOĞUŞ ve HAREKET'i taşır; renk, gölge, canvas M1-C'de.
//
//  Kaynak: `sk-prototype/src/fx/particles.tsx` (`emit` ve kare döngüsünün
//  fizik yarısı; çizim yarısı taşınmadı).
//
//  ⚠ `adim = dt * 60` — prototip hızları 60 fps'lik KAREYE göre yazılmış ve
//    her karede `dt` ile ölçekliyor. 120 Hz'de de aynı hızda görünmesinin
//    sebebi bu; sabitleri "iki katına çıkarmak" hareketi bozardı.
//
//  ⚠ `dt` 0,05 sn'de KIRPILIR: uygulama arka plandan dönünce tek bir dev
//    adım atılıp parçacıklar ekrandan fırlamasın diye.
//
//  ⚠ AZALTILMIŞ HAREKET: prototip sayıyı dörtte bire indiriyor. Karar
//    burada taşınıyor (erişilebilirlik), uygulanması çağırana ait.
//
import Foundation

public enum SKParcacikTuru: String, CaseIterable, Sendable {
    case ember, spark, keycap, steam
}

public struct SKParcacik: Equatable, Sendable {
    public var tur: SKParcacikTuru
    public var x: Double
    public var y: Double
    public var vx: Double
    public var vy: Double
    public var yas: Double
    public var omur: Double
    public var boy: Double
    public var aci: Double
    public var aciHizi: Double
    public var karakter: String
}

public enum SKParcacikFizigi {

    public static let enFazla: Int = 900
    public static let dtTavani: Double = 0.05
    /// Hızlar 60 fps'lik kareye göre yazılmış; her kare `dt * 60` ile ölçeklenir.
    public static let kareCarpani: Double = 60
    /// Kıvılcım ve tuş konfetisine uygulanan yerçekimi (kare başına).
    public static let yercekimi: Double = 0.25
    /// Közün yatay titremesi (kare başına).
    public static let kozTitremesi: Double = 0.05
    /// Azaltılmış harekette sayı dörtte bire iner.
    public static let azaltilmisBolen: Int = 4

    public static let tusKarakterleri: [String] =
        ["S", "A", "T", "O", "H", "I", "K", "E", "Y", "1", "0", "#", "$", "₿"]

    /// Bir patlama üretir. `rastgele` dışarıdan verilir — ölçümde tohumlu,
    /// üründe sistem (`SKSesSentezi`in aynı gerekçesi).
    public static func uret<G: SKGurultuKaynagi>(
        tur: SKParcacikTuru, x: Double, y: Double, sayi: Int = 24, guc: Double = 1,
        azaltilmisHareket: Bool = false, mevcut: Int = 0, gurultu: inout G
    ) -> [SKParcacik] {
        let n = azaltilmisHareket
            ? Int((Double(sayi) / Double(azaltilmisBolen)).rounded(.up))
            : sayi
        var cikti: [SKParcacik] = []
        var toplam = mevcut
        var i = 0
        while i < n && toplam < enFazla {
            let aci = gurultu.sonraki() * 2 * .pi
            let hiz = (0.4 + gurultu.sonraki()) * guc
            var p = SKParcacik(
                tur: tur, x: x, y: y,
                vx: cos(aci) * hiz, vy: sin(aci) * hiz,
                yas: 0, omur: 1, boy: 2,
                aci: gurultu.sonraki() * 2 * .pi,
                aciHizi: (gurultu.sonraki() - 0.5) * 0.3,
                karakter: tusKarakterleri[Int(gurultu.sonraki() * Double(tusKarakterleri.count))])
            switch tur {
            case .ember:
                p.vx = (gurultu.sonraki() - 0.5) * 0.6 * guc
                p.vy = -(0.3 + gurultu.sonraki() * 1.1) * guc
                p.omur = 1.2 + gurultu.sonraki() * 1.6
                p.boy = 1 + gurultu.sonraki() * 2.2
            case .spark:
                p.vx *= 5
                p.vy = p.vy * 5 - 2
                p.omur = 0.35 + gurultu.sonraki() * 0.45
                p.boy = 1 + gurultu.sonraki() * 1.5
            case .keycap:
                p.vx *= 6
                p.vy = -(4 + gurultu.sonraki() * 7) * guc
                p.omur = 1.6 + gurultu.sonraki() * 1.2
                p.boy = 12 + gurultu.sonraki() * 10
            case .steam:
                p.vx = (gurultu.sonraki() - 0.5) * 0.4
                p.vy = -(0.4 + gurultu.sonraki() * 0.6)
                p.omur = 1.4 + gurultu.sonraki() * 1.2
                p.boy = 8 + gurultu.sonraki() * 16
            }
            cikti.append(p)
            toplam += 1
            i += 1
        }
        return cikti
    }

    /// Bir kare ilerletir; ömrü dolanlar düşer.
    public static func adim<G: SKGurultuKaynagi>(
        _ parcaciklar: [SKParcacik], dt ham: Double, gurultu: inout G
    ) -> [SKParcacik] {
        let dt = min(dtTavani, ham)
        let adim = dt * kareCarpani
        var cikti: [SKParcacik] = []
        cikti.reserveCapacity(parcaciklar.count)
        for var p in parcaciklar {
            p.yas += dt
            if p.yas >= p.omur { continue }
            if p.tur == .spark || p.tur == .keycap { p.vy += yercekimi * adim }
            if p.tur == .ember { p.vx += (gurultu.sonraki() - 0.5) * kozTitremesi * adim }
            p.x += p.vx * adim
            p.y += p.vy * adim
            p.aci += p.aciHizi * adim
            cikti.append(p)
        }
        return cikti
    }

    /// Kalan ömür oranı — çizim katmanının saydamlık/renk için okuyacağı tek sayı.
    public static func kalanOran(_ p: SKParcacik) -> Double {
        1 - p.yas / p.omur
    }
}
