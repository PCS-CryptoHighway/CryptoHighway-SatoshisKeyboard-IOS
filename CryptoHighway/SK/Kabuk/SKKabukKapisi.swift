//
//  SKKabukKapisi.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Hangi kabuk açılacak: bugünkü CH (Classic) mı, Satoshi's Keyboard mı.
//
//  ═══ NEDEN BU KADAR KÜÇÜK ═════════════════════════════════════════════════
//  Tek satırlık bir `if` olması bir tasarım kararıdır: `MainTabView`in
//  gövdesine dokunmadan iki kök yan yana yaşasın. `KabukModu.aktif` süreç
//  ömrü boyunca sabittir (açılışta bir kez okunur), yani bu `if` bir yayın
//  dinlemez — kök ağacı bir kez kurulur.
//
//  ⚠ VARSAYILAN `.classic`: bu adım bittiğinde uygulamayı açan hiç kimse
//    için hiçbir şey değişmez. Oyuncuya görünen anahtar M1-B4'ün işi
//    (Ayarlar › Mode · 2.0 ilk açılış kartı · çekmecenin tepesi).
//

import SwiftUI

struct SKKabukKapisi: View {
    var body: some View {
        if KabukModu.aktif == .sk {
            SKKokKabuk()
        } else {
            MainTabView()
        }
    }
}
