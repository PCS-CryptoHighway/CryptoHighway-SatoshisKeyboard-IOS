//
//  SKKapaliYon.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu · kapalı kökün TEK yön düğmesi (KARAR 167 · sk-orkestra #231)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════
//  TF 2017 aday taraması (bbadec94): bayrağı kapalı Keyboard sekmesi tek
//  satır «KAPALI» yazıp bitiyordu — ürünün adını veren sekme çıkmaz sokaktı.
//  KARAR 167 (2): kapalı modülün kökü = başlık + ⓘ · tek satır durum · TEK
//  düğme; düğme HER ZAMAN açık bir yere gider: önce aynı dünyanın rayındaki
//  ilk açık çip, yoksa Pro kökü. Kapalı yere giden düğme çizilmez. (3) kilit
//  rozeti yok; «yakında» / tarih vaadi yok (iskelet kuralı kalır).
//
//  ═══ «AÇIK» NE DEMEK ═════════════════════════════════════════════════════
//  İstemci yalnız AÇIKLIĞINI BİLDİĞİ yere yönlendirir (`SKRayKoku.acikligiBilinir`):
//  CH ekranları, kabuk 2 sayfaları ve Train çipleri — kapısı (`SKKapiDurumu`)
//  kapalı değilse. M3/M4 modül kökleri (LASER · ARCADE · COUNCIL …) ve dünya
//  kökleri (`.kok`) hedef OLMAZ: kendi bayrakları istemcide bilinmez, düğme
//  oyuncuyu bir kapalı kökten ötekine taşıyabilirdi. Pro kökü her zaman açıktır.
//  Nöbet: `tools/numbers/x231_kapali_yon_guard.py`.
//

import SwiftUI

/// Kapalı kökten gidilecek açık yer.
enum SKKapaliYonHedefi: Equatable {
    /// Aynı dünyanın rayındaki çip (dünya içinde açılır ya da o dünyanın yığınına itilir).
    case cip(SKYol, ad: String, dilAnahtari: String)
    /// Hiçbir çip açık değilse Pro'nun kökü.
    case proKoku

    /// Düğmenin taşıdığı ad — çipin kendi onaylı adı (yeni söz doğmaz).
    var ad: String {
        switch self {
        case .cip(_, let ad, let anahtar): return AppLocale.t(anahtar, value: ad)
        case .proKoku: return AppLocale.t("sk.cip.pro", value: "PRO")
        }
    }
}

/// Saf seçim — görünüm kurmadan sınanır.
enum SKKapaliYon {
    static let dugmeAnahtari = "kabuk.kapali.yon"

    /// `kendi`: kapalı kökün kendi yolu (rayda kendine yönlendirmesin); dünya kökü `nil`.
    static func hedef(dunya: SKDunya, pilDegeri: String, kendi: SKYol?,
                      kapali: (SKCipHedefi) -> Bool) -> SKKapaliYonHedefi {
        for cip in dunya.ray(pilDegeri) {
            guard case .yol(let yol) = cip.hedef, yol != kendi,
                  SKRayKoku.acikligiBilinir(yol), !kapali(cip.hedef) else { continue }
            return .cip(yol, ad: cip.ad, dilAnahtari: cip.dilAnahtari)
        }
        return .proKoku
    }
}

/// Kapalı kökün TEK düğmesi. Yalnız SK kabuğunda çizilir (Classic'in kendi sekme çubuğu var).
struct SKKapaliYonDugmesi: View {
    let kendi: SKYol?
    @Environment(\.skSeciliDunya) private var dunya
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var kapi = SKKapiDurumu.ortak

    var body: some View {
        if SKKabukSecimi.ortak.mod == .sk {
            let durum = SKKabukDurumu.ortak
            let hedef = SKKapaliYon.hedef(dunya: dunya,
                                          pilDegeri: durum.pilDegeri(dunya, proCoin: router.proSelectedCoin),
                                          kendi: kendi, kapali: { kapi.kapali($0) })
            SKAksiyonTusu(etiket: SKKabukMetin.t(SKKapaliYon.dugmeAnahtari, hedef.ad), bicim: .birincil) {
                git(hedef, durum: durum)
            }
            .accessibilityIdentifier("sk.kapali.yon")
        }
    }

    private func git(_ hedef: SKKapaliYonHedefi, durum: SKKabukDurumu) {
        switch hedef {
        case .cip(let yol, _, _): durum.raydaAc(yol, dunya: dunya, pil: nil, router: router)
        case .proKoku:            durum.dunyaKokuneGit(.pro, pil: nil, router: router)
        }
    }
}
