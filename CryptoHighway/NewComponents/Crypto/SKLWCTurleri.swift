//
//  SKLWCTurleri.swift
//  CryptoHighway
//
//  X255: LightweightCharts paketinin `Rectangle` türü SwiftUI'nin `Rectangle`ıyla çakışır; modül ile sınıfın adı aynı
//  olduğu için (`LightweightCharts.LightweightCharts`) nitelikli ad da çözülmez. Bu dosya SwiftUI'yi içe aktarmaz →
//  `Rectangle` yalnız paketinkidir; `TradingChart.Coordinator`ın `TimeScaleDelegate` uyumu bu adı kullanır.
//

import LightweightCharts

typealias SKLWCDikdortgen = Rectangle
