//
//  SKBoardsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS kökü (I4-K2 · tur 18)
//
//  M0 `CHIP2 'BOARDS':'boards'` — SK'nin kesim kulvarlı tabloları. Kök önce
//  modülün kapısını yoklar (`GET /sk/boards/me`, `SKM3KokYoklamasi`): modül
//  açıksa (kayıt var ya da boş) kulvar tablosu çizilir (`SKKulvarTahtasi`,
//  `GET /sk/boards` satırları + sunucunun ödülü); kapalı/çevrimdışı/yolda
//  iken iskelet tek satır dürüst durumu yazar. CH'nin liderlik tablosu Pro ›
//  LEADERBOARDS çipinde aynen yaşar.
//

import SwiftUI

struct SKBoardsKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.boards)
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        ScrollView {
            switch yoklama.durum {
            case .acik, .bos:
                cerceve(SKKulvarTahtasi())
            default:
                SKM3KokIskeleti(dilAnahtari: "sk.cekmece.boards", baslik: "BOARDS",
                                bilgi: "boards.periods", durum: yoklama.durum)
            }
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }

    /// İskeletle aynı başlık kuralı: itilen ekran kendi başlığını yazar, ray
    /// içinde başlığı ray taşır.
    @ViewBuilder
    private func cerceve(_ tablo: SKKulvarTahtasi) -> some View {
        let govde = tablo
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t("sk.cekmece.boards"))
        }
    }
}
