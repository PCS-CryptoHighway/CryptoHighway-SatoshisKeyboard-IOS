//
//  SKGrafikSuruklemeYonu.swift
//  CryptoHighway
//
//  X365 (TF 2017 doğrulama 5cedb065 · RAPOR-AKIS-1 Y1) — Piyasa › Pozisyonlar «boş»tu: satırlar vardı (kapat tuşları
//  etkin, `getPositions` count 2), ama kıvrımın altındaydı ve sayfa kaymıyordu. Grafiğin dokunma katmanı
//  (`CandleStickGraph` › `OverlayGestureView`) `.gesture(DragGesture(minimumDistance: 0))` ile her sürüklemeyi
//  kendine alıyordu; Piyasa'da grafik kaydırma penceresinin çoğunu kaplıyor (X321: pencereye sığar), dikey sürükleme
//  sayfayı kaydırmıyordu (cihazda ölçüldü: sekme başlığından kaydırınca satır görünüyor, grafikten kaydırınca hiçbir
//  şey olmuyor — `TF-2017-kanit/x365-piyasa-liste/once/x365-teshis-*`). Pro'nun grafiği aynı bileşen.
//  Kural: sürüklemenin yönü ilk anlamlı harekette (her eksende 6 pt'lik ölü bölgeden çıkınca) seçilir; YATAY → grafik
//  kayar (eskisi gibi), DİKEY → grafiğin sürüklemesi hiç başlamaz, sayfa kayar (`SKGrafikDokunmaKatmani`
//  `gestureRecognizerShouldBegin`). Saf: nöbet (x365 L) swiftc ile koşar.
//

import CoreGraphics

enum SKGrafikSuruklemeYonu: Equatable {
    case yatay
    case dikey

    /// Grafik kaydırmasının eski ölü bölgesi (`OverlayGestureView` «tiny»): iki eksende de bunun altı karar değildir.
    static let oluBolge: CGFloat = 6

    /// `nil` → henüz karar yok (ölü bölge). Eşitlikte yatay (grafik eskisi gibi kayar).
    static func sec(dx: CGFloat, dy: CGFloat) -> SKGrafikSuruklemeYonu? {
        if abs(dx) < oluBolge && abs(dy) < oluBolge { return nil }
        return abs(dx) >= abs(dy) ? .yatay : .dikey
    }
}

/// X365 · denetim tur 19 § 6 — dokunma katmanının (`SKGrafikDokunmaKatmani`) karar mantığı SAF: nöbet (x365 T) swiftc
/// altında koşar. UIKit tanıyıcısı yalnız ham durumu / çeviriyi / hızı buraya verir, sonucu uygular.
enum SKGrafikDokunmaKarari {
    enum Evre: Equatable { case suruyor, bitti, yok }

    /// `UIGestureRecognizer.State.rawValue` → evre: began(1) · changed(2) → sürüyor; ended(3) · cancelled(4) ·
    /// failed(5) → bitti (inceleme / kaydırma kapanır); possible(0) → yok.
    static func evre(hamDurum: Int) -> Evre {
        switch hamDurum {
        case 1, 2: return .suruyor
        case 3, 4, 5: return .bitti
        default: return .yok
        }
    }

    /// Grafiğin sürüklemesi başlar mı: çeviri ölü bölgeden çıktıysa yönü (yalnız yatay), çıkmadıysa hızın yönü
    /// (yavaş başlayan DİKEY sürükleme sayfaya kalır; eşitlik yatay).
    static func panBaslar(dx: CGFloat, dy: CGFloat, vx: CGFloat, vy: CGFloat) -> Bool {
        if let yon = SKGrafikSuruklemeYonu.sec(dx: dx, dy: dy) { return yon == .yatay }
        return abs(vx) >= abs(vy)
    }
}

/// X365 · denetim tur 19 § 6 — sürükleme / inceleme bitince grafiğin hâli (eski `onEnded`in dört satırının üçü;
/// canlı izleme kararı tarihe bağlı, `CandleStickGraph`ta kalır). İnceleme kapanmazsa yatay kaydırma bir daha çalışmaz.
struct SKGrafikDokunmaHali: Equatable {
    var inceleniyor: Bool
    var secili: Int?
    var sonDx: CGFloat

    mutating func bitir() {
        inceleniyor = false
        secili = nil
        sonDx = 0
    }
}
