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

// MARK: - Söz sayısı (KARAR 171 N1 · #361; Foundation, nöbet kesip derler)

/// Kutu sayısı = pilottaki SÖZ sayısı. Sunucu `cumle[]`'i satır satır yollar ama hangi satırların
/// tek söz olduğunu söylemez; söz biçimi dersin pilotundan okunur (`icerik/pilotlar/P*.html` `.karakter`):
///   · iki ayrı söz `#cumle1` · `#cumle2` → her satır kendi kutusu (P01 · P11 · P12 · P13);
///   · tek kutu, ikinci satır soluk `c1<br><span class="soluk">c2` (P03 · P10 · P15 · P16 · P18);
///   · tek kutu, cümleler paragraf (P06 · P14 `map(s=>'<p>'+s+'</p>')`; öteki dersler tek `.karakter`).
/// 12 ayrı kutu tek sözü 12 söz gibi gösteriyordu (P06 kare 5).
enum SKOgretmenSozu {
    enum Bicim: Equatable { case ayriKutular, tekKutu, tekKutuSolukIkinci }

    struct Kutu: Equatable {
        let metin: String
        var paragraflar: [String] = []
        var soluk: String? = nil
    }

    static let ayriKutuDersleri: Set<String> = ["P01", "P11", "P12", "P13"]
    static let solukIkinciDersleri: Set<String> = ["P03", "P10", "P15", "P16", "P18"]

    /// Bilinmeyen ders (yeni pilot) tek söz sayılır: bir sözün cümleleri aynı kutuda (KARAR 171).
    static func bicim(dersId: String) -> Bicim {
        // Sunucu kimliği büyük harfle yollar (`dersler/p06.json` `"id": "P06"`); yerelsiz büyütme yok (buyuk_harf_yereli).
        if ayriKutuDersleri.contains(dersId) { return .ayriKutular }
        if solukIkinciDersleri.contains(dersId) { return .tekKutuSolukIkinci }
        return .tekKutu
    }

    /// Hiçbir satır düşmez (eksiltme yok): soluk biçimde üçüncü ve sonraki satırlar da soluk kalır.
    static func kutular(_ metinler: [String], bicim: Bicim) -> [Kutu] {
        guard let ilk = metinler.first else { return [] }
        let kalan = Array(metinler.dropFirst())
        switch bicim {
        case .ayriKutular: return metinler.map { Kutu(metin: $0) }
        case .tekKutu: return [Kutu(metin: ilk, paragraflar: kalan)]
        case .tekKutuSolukIkinci:
            return [Kutu(metin: ilk, soluk: kalan.isEmpty ? nil : kalan.joined(separator: "\n"))]
        }
    }
}

private struct SKOgretmenSozBicimiAnahtari: EnvironmentKey {
    static let defaultValue: SKOgretmenSozu.Bicim = .ayriKutular
}

extension EnvironmentValues {
    /// Karne dersin pilot biçimini buradan verir (`SKKarne` › `SKOgretmenCumlesi`).
    var skOgretmenSozBicimi: SKOgretmenSozu.Bicim {
        get { self[SKOgretmenSozBicimiAnahtari.self] }
        set { self[SKOgretmenSozBicimiAnahtari.self] = newValue }
    }
}

// MARK: - Görünüm

struct SKKarakterSatiri: View {
    let metin: String
    /// Brif 549 (denetim K9 d · pilot P03-T014:224 `c1<br><span class="soluk">c2</span>`): aynı kutunun içinde ikinci,
    /// SOLUK satır. `nil` (varsayılan) → bugünkü tek satır birebir (P01/P02/P04/P05).
    var ikinci: String? = nil
    /// KARAR 171 N1: aynı sözün sonraki cümleleri AYNI kutuda paragraf (pilot `.karakter p{margin:0 0 6px}`).
    /// Boş (varsayılan) → bugünkü tek satır birebir.
    var paragraflar: [String] = []

    /// Pilot `border-left:2px solid var(--amber)`.
    static let cizgiGenisligi: CGFloat = 2
    /// Pilot `border-radius:0 6px 6px 0`.
    static let koseYaricapi: CGFloat = 6
    /// Pilot `.karakter p{margin:0 0 6px}` (P06-Y012:31 · P14-Y032:31).
    static let paragrafAraligi: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: metin)
            ForEach(Array(paragraflar.enumerated()), id: \.offset) { _, p in
                Text(verbatim: p).padding(.top, normalizeHeight(Self.paragrafAraligi))
            }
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
