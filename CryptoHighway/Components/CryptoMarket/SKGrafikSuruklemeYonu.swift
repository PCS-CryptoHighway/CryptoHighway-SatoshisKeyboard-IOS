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
