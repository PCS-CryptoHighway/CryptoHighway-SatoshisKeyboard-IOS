//
//  SKBtcFallGorunumu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL'un SKView'u (I5-e)
//
//  Neden SwiftUI `SpriteView` değil (ölçüldü, 2026-10-01): `isPaused: true`
//  ile doğan `SpriteView`, parametre `false`a dönünce sahnenin `update`ini
//  çağırmadı — koşu "LIVE" yazdı, toplar doğum ölçeğinde (0) kaldı, kare
//  sayacı hiç yazmadı. Bu sarmalayıcı `SKView`u kendisi kurar: 120 Hz ister,
//  `ignoresSiblingOrder` + görünmeyeni ayıklar, ve duraklatmayı DOĞRUDAN
//  `SKView.isPaused`a yazar (görünmezken çizim döngüsü durur — notu §6).
//  Üstünde cam/malzeme yok; saydam değil (`allowsTransparency` kapalı).
//

import SpriteKit
import SwiftUI

struct SKBtcFallGorunumu: UIViewRepresentable {
    let sahne: SKBtcFallSahnesi
    let duraklat: Bool
    /// Tema rolleri: oyun alanının zemini (`rdlKart`, kartla bir) ve metin (`rdlMetin`).
    let zemin: UIColor
    let metin: UIColor

    func makeUIView(context: Context) -> SKView {
        let v = SKView()
        v.preferredFramesPerSecond = 120
        v.ignoresSiblingOrder = true
        v.shouldCullNonVisibleNodes = true
        v.isMultipleTouchEnabled = false
        sahne.temaUygula(zemin: zemin, metin: metin)
        v.presentScene(sahne)
        v.isPaused = duraklat
        return v
    }

    func updateUIView(_ v: SKView, context: Context) {
        sahne.temaUygula(zemin: zemin, metin: metin)
        if v.scene !== sahne { v.presentScene(sahne) }
        if v.isPaused != duraklat { v.isPaused = duraklat }
        if sahne.isPaused { sahne.isPaused = false }
    }
}
