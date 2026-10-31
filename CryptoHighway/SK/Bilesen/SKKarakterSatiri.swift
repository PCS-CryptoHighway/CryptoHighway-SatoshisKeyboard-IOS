//
//  SKKarakterSatiri.swift
//  CryptoHighway · Satoshi's Keyboard · öğretmen cümlesinin rolü: `.karakter` (R3 I1 · Brif 543 · KARAR 141)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Pilotun karakter satırı (`icerik/pilotlar/_zemin.css:70-71`, M0 kaynak):
//  sol 2 pt amber çizgi · amber %6 zemin · köşe 0-6-6-0 · iç 6/10 · gövde
//  metni (`.satirMetni` 12). Öğretmenin cümlesi sonuçtan SONRA gelir ve
//  yüzeyde kalır (ⓘ'ye gitmez). Beş ders (P01 · P02 · P03 · P04 · P05) aynı
//  bileşeni kullanır — tek çağıran `SKKarne` › `SKOgretmenCumlesi`; iflas
//  ekranı (2.10, dilim 548) da bunu çağırır. Rol kuralı: aynı rol, aynı
//  görünüm; başka yerde amber %6 zemin + sol çizgi elle dizilmez
//  (`sk_ortak_roller_543_guard` K).
//
//  ═══ GELİŞ (KARAR 141) ════════════════════════════════════════════════════
//  Geliş anını SUNUCU seçer: istemci `cumle[]`'i ilk dolu okumada gösterir.
//  P02 sefer bitince 2,4 sn sonra (pilot P02-T022:23 `.sonra … 2.4s`); öteki
//  derslerde gecikme 0. Geliş `RDLMotion.reveal` TEK geçiş (Reduce Motion
//  kapısı `RDLMotion.akici`). Aynı geliş kimliğinde metin değişirse (P04
//  «her yeni sonuçla yenilenir») İKİNCİ animasyon yok — yalnız metin değişir.
//  Kural saf katmanda (`SKKarakterGelisi`, Foundation): nöbet bu bloğu kesip
//  swiftc'de fikstürle sınar. Yeni ses yok (pilotta yok; plan §3.3 kataloğu).
//

import SwiftUI

// MARK: - Saf geliş kuralı (Foundation; nöbet kesip derler)

enum SKKarakterGelisi {
    /// Bir gelişin kimliği ve gecikmesi. Kimlik değişmedikçe yeni geliş yoktur.
    struct Gelis: Equatable {
        let kimlik: String
        let gecikme: Double
    }

    /// Görünüm ne yapsın: cümle yok → gizle · yeni geliş → (gecikmeyle) göster · aynı geliş → koru.
    enum Karar: Equatable {
        case gizle
        case goster(gecikme: Double)
        case koru
    }

    /// P02 pilotu (P02-T022:23 `.sonra{animation:gel .6s ease 2.4s}`): sefer BİTİNCE cümle 2,4 sn sonra.
    static let p02Gecikmesi: Double = 2.4

    /// Geliş anı sunucunun seçtiği andır: kimlik sefer başına bir; P02'de sefer bitişi (iflas / 30. işlem)
    /// ayrı bir geliştir (ara karnenin `bitis[]` satırları sürerken görünmüş olabilir).
    static func gelis(kalip: SKTrainKalip, seferId: String, seferAcik: Bool) -> Gelis {
        guard kalip == .sinyalSeferi else { return Gelis(kimlik: seferId, gecikme: 0) }
        return Gelis(kimlik: seferId + (seferAcik ? "·acik" : "·bitti"), gecikme: seferAcik ? 0 : p02Gecikmesi)
    }

    /// `gorulen`: bu görünümün en son gösterdiği geliş kimliği (`nil` = hiç göstermedi).
    static func karar(gorulen: String?, gelis: Gelis, dolu: Bool) -> Karar {
        guard dolu else { return .gizle }
        return gorulen == gelis.kimlik ? .koru : .goster(gecikme: gelis.gecikme)
    }
}

// MARK: - Görünüm

struct SKKarakterSatiri: View {
    let metin: String
    /// Brif 549 (denetim K9 d · pilot P03-T014:224 `c1<br><span class="soluk">c2</span>`): aynı kutunun içinde ikinci,
    /// SOLUK satır. `nil` (varsayılan) → bugünkü tek satır birebir (P01/P02/P04/P05).
    var ikinci: String? = nil

    /// Pilot `border-left:2px solid var(--amber)`.
    static let cizgiGenisligi: CGFloat = 2
    /// Pilot `border-radius:0 6px 6px 0`.
    static let koseYaricapi: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: metin)
            if let ikinci {
                Text(verbatim: ikinci).foregroundStyle(Color.rdlSoluk)
            }
        }
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetin)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, RDLOlcu.yogunKartIcBosluk) // pilot 10 = RDL ritminin 10'u (kap_dili K4)
            .background(
                UnevenRoundedRectangle(bottomTrailingRadius: normalize(Self.koseYaricapi),
                                       topTrailingRadius: normalize(Self.koseYaricapi))
                    // Pilot `background:rgba(255,194,75,.06)`. `brandAmber` = `rdlAmber` (Color.swift); yazım malzeme
                    // sözlüğündeki mevcut amber %6 ile aynı — yeni kart malzemesi doğmaz (kap_zemini Z1).
                    .fill(Color.brandAmber.opacity(0.06))
            )
            .overlay(alignment: .leading) {
                Rectangle().fill(Color.rdlAmber).frame(width: Self.cizgiGenisligi)
            }
    }
}
