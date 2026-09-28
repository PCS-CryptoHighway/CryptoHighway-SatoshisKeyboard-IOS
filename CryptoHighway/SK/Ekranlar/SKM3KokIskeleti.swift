//
//  SKM3KokIskeleti.swift
//  CryptoHighway · Satoshi's Keyboard · M3 yüzeylerinin BOŞ KÖKÜ (I4-K)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  M3'ün on yüzeyi (Arcade · Events · Manipulation · Token Launch · Legend ·
//  Council · Vote · Hall of Champions · Transparency · Invite & Gift) bugün
//  bir ÇİPTEN ulaşılan gerçek bir köke sahip. Kökün içi bu iskelettir:
//  ekranın adı, ⓘ sayfası (`<grup>.page`, ev Server) ve TEK SATIR durum.
//
//  ═══ NEDEN OFFLINE ════════════════════════════════════════════════════════
//  Plan §0.3: *"her şey gerçek … bağlantı yoksa OFFLINE"*. Bu kökün bugün
//  bir servisi YOK; yani veri gelmiyor ve bunun dürüst adı OFFLINE'dır.
//  Örnek kart, sahte havuz, "yakında" nesri YOK. Servis gelince (I4-A/B/C/D)
//  kök `durum`u servisin gerçek hâlinden alır: veri yoksa `.bos`, sunucu
//  cevap vermezse `.offline`, veri varsa iskelet yerine ekranın kendisi.
//
//  ⚠ KİLOMETRE TAŞI OYUNCUYA ÇİZİLMEZ (`sk_insaatci_notu_guard`): hangi
//    dilimin dolduracağı yalnız bu yorumda yaşar.
//

import SwiftUI

/// Kökün veri hâli. Üçüncü hâl (veri var) iskelet değil, ekranın kendisidir.
enum SKM3KokDurumu {
    /// Servis yok ya da sunucu cevap vermiyor.
    case offline
    /// Sunucu cevap verdi, gösterilecek kayıt yok (0 oyuncu).
    case bos

    /// Tek satır durum — katalogdan (`sk.m3.durum.*`, EN + TR).
    var metin: String {
        switch self {
        case .offline: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")
        case .bos:     return AppLocale.t("sk.m3.durum.bos", value: "EMPTY · NO ENTRIES YET")
        }
    }
}

struct SKM3KokIskeleti: View {
    /// Başlığın dil anahtarı — çipin kendi anahtarı (`sk.cip.*`/`sk.cekmece.*`),
    /// ikinci bir ad doğmaz.
    let dilAnahtari: String
    let baslik: String
    /// ⓘ sayfası (`arcade.page` gibi). Katalogda yoksa ⓘ çizilmez.
    let bilgi: String
    var durum: SKM3KokDurumu = .offline
    /// İtilen ekran kendi başlığını yazar; dünya kökü (Legend) yazmaz —
    /// başlığı SK üst çubuğu taşır.
    var itilen: Bool = true

    var body: some View {
        if itilen {
            icerik.pageTitle(AppLocale.t(dilAnahtari, value: baslik))
        } else {
            icerik
        }
    }

    /// Kaydırma bağlamı KÖKÜN kendisindedir (`ScrollView { SKM3KokIskeleti }`),
    /// `kaydirma_baglami_guard` itilen hedefi dosyasında ölçer; I4-A/B/C/D
    /// iskeletin yerine ekranı koyunca bağlam yerinde kalır.
    private var icerik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                SKYuzeyEtiketi(metin: baslik, dilAnahtari: dilAnahtari, bilgi: bilgi)
                SKYuzeyDurumu(metin: durum.metin)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(RDLOlcu.kartIcBosluk)
            .cardStyle()
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
    }
}

extension View {
    /// M3 köklerinin zemini — tek yer.
    func skM3KokZemini() -> some View {
        self.background(Color.rdlZemin)
    }
}
