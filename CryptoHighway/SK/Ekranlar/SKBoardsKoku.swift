//
//  SKBoardsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS kökü (I4-K2 · tur 18)
//
//  M0 `CHIP2 'BOARDS':'boards'` — SK'nin kesim kulvarlı tabloları. Kök önce
//  modülün kapısını yoklar (`GET /sk/boards/me`, `SKM3KokYoklamasi`): modül
//  açıksa (kayıt var ya da boş) kulvar tablosu çizilir (`SKKulvarTahtasi`,
//  `GET /sk/boards` satırları + sunucunun ödülü); kapalı/çevrimdışı/yolda
//  iken iskelet tek satır dürüst durumu yazar. Tablonun altında kesim kayıtları
//  kartı (`SKKesimKayitlari`, `GET /sk/cutoff/history`, tur 19) durur; aynı
//  cevap tablonun WINNER RECORDS satırını açar. CH'nin liderlik tablosu Pro ›
//  LEADERBOARDS çipinde aynen yaşar.
//

import SwiftUI

struct SKBoardsKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.boards)
    /// `GET /sk/cutoff/history` (tur 19): kayıt kartı + tablonun WINNER RECORDS satırı aynı cevaptan.
    @State private var kesimler = SKKesimKayitlariServisi()
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        ScrollView {
            switch yoklama.durum {
            case .acik, .bos:
                cerceve(SKKulvarTahtasi(sonKayitVar: kesimler.hal.sonKayitVar))
                    .task {
                        // Web `HISTORY_MS` 60 s; hata-durur (`istek_seli_envanter`):
                        // kayıtlar gelmezse döngü biter, ekrana dönüş yeniden başlatır.
                        while !Task.isCancelled {
                            await kesimler.yukle()
                            // 429: bir dakika sonra TEK yeniden sorma; ikinci 429'da döngü yine biter.
                            await SKSinirliYenidenSorma.birKez({ kesimler.hal == .sinirli }) { await kesimler.yukle() }
                            guard case .kayitlar = kesimler.hal else { return }
                            try? await Task.sleep(for: .seconds(60))
                        }
                    }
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
        let govde = VStack(spacing: normalize(12)) {
            tablo
            SKKesimKayitlari(hal: kesimler.hal)
        }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t("sk.cekmece.boards"))
        }
    }
}
