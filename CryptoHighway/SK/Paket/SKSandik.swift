//
//  SKSandik.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  SANDIK — SK paketinin KENDİ töreni (CH IAP paketinin `PackRevealHost`u
//  ayrı bir olaydır ve dokunulmaz, M2 §2.2 "Korunan").
//
//  ═══ TEK ATIŞ, 550 ms (M2 §6 · `surekli_kare_guard`) ═══════════════════════
//  Prototip (`Packs.tsx` `Crate`) sandığı `repeat: Infinity` ile nadirliğe göre
//  1,1–2,3 sn sallıyordu. Burada sarsıntı TEK bir 550 ms jesttir ve bir kez
//  oynar; `repeatForever`, `TimelineView` yok. Açılış SUNUCU CEVABINI bekler:
//  cevap sarsıntıdan önce gelirse sonuç sarsıntının bitişinde, sonra gelirse
//  geldiği anda açılır. Beklerken sandık DURUR (döngü yok) ve altında tek
//  satır "sunucu bekleniyor" yazar — oyuncu donmuş bir animasyona bakmaz.
//
//  ⚠ Sonucun nadirliği sunucudan gelmeden BİLİNMEZ; prototipin açılıştan
//    önce nadirlik renginde parlayan sandığı burada yok (önceden ipucu
//    vermek için sonucu bilmek gerekir — istemci bilmiyor).
//
//  Kulak: `crate` açılışta, `rarity` sonuçta (perde nadirliğe göre, prototip
//  tablosu). Göz: sonuç kartında `TorenVurusu` + parçacık host'u. Dokunuş:
//  açılış ve sonuç anında.
//

import SwiftUI

private struct SandikKaresi {
    var aci: Double = 0
    var y: CGFloat = 0
}

struct SKSandik: View {
    let paketAdi: String
    /// `nil` = sunucu henüz cevap vermedi.
    let acilis: SKPaketAcilisiDTO?
    let odenen: String?
    let kapat: () -> Void

    /// M2 §2.2 / §6: sandık 550 ms tek atış.
    static let sure: Double = 0.55

    @State private var sarsTetik = 0
    @State private var sarsintiBitti = false
    @State private var cerceve: CGRect = .zero

    private var hareketAcik: Bool { EffectsSettings.motionOn && !UIAccessibility.isReduceMotionEnabled }
    private var gosterilen: SKPaketAcilisiDTO? { sarsintiBitti ? acilis : nil }

    var body: some View {
        ZStack {
            Color.black.opacity(0.90)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .accessibilityHidden(true)

            VStack(spacing: normalize(20)) {
                Text(verbatim: paketAdi)
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)

                if let a = gosterilen {
                    SKPaketSonucu(acilis: a, odenen: odenen, kapat: kapat)
                        .transition(.scale(scale: 0.7).combined(with: .opacity))
                } else {
                    sandik
                    if sarsintiBitti {
                        Text(AppLocale.t("sk.paket.bekliyor", value: "Waiting for the server…"))
                            .rdlYazi(.satirMetni)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
            }
            .padding(.horizontal, normalize(16))

            SKParcacikKatmani(havuz: .ortak)
        }
        .background(GeometryReader { g in
            Color.clear.onAppear { cerceve = g.frame(in: .global) }
        })
        .task {
            SKSesCalar.ortak.hazirla()
            SKSesCalar.ortak.cal(.crate, kazanc: 0.7)
            hapticFeedback(style: .medium)
            if hareketAcik { sarsTetik += 1 }
            try? await Task.sleep(for: .seconds(hareketAcik ? Self.sure : 0))
            RDLMotion.akici(RDLMotion.reveal) { sarsintiBitti = true }
        }
        // Sonuç GÖRÜNDÜĞÜ an (sarsıntı bitti VE cevap geldi — hangisi sonra
        // olursa) üç duyu bir kez çalar. `.task` kopyası bayat `acilis` taşır;
        // gözlenen değer gövdenin güncel hâlidir.
        .onChange(of: gosterilen?.id) { _, yeni in
            guard yeni != nil, let a = gosterilen else { return }
            acildi(a)
        }
    }

    private var sandik: some View {
        // Kabuk kanondan (`cardStyle`, `kap_zemini_guard` Z1): sandık yeni bir
        // kart malzemesi doğurmaz; kalın çerçeve ve çapraz kuşaklar soluk rolde.
        ZStack {
            Color.rdlSoluk.frame(height: normalize(12))
            Color.rdlSoluk.frame(width: normalize(12))
        }
        .frame(width: normalize(208), height: normalize(160))
        .clipShape(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .cardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
                .stroke(Color.rdlSoluk, lineWidth: 4)
        )
        .keyframeAnimator(initialValue: SandikKaresi(), trigger: sarsTetik) { icerik, k in
            icerik.rotationEffect(.degrees(k.aci)).offset(y: k.y)
        } keyframes: { _ in
            // Prototipin sarsıntı dizisi (0, −4, 4, −6, 6, −3, 3, 0) — TEK tur,
            // 550 ms'e eşit aralıkla bölünür; yeni süre harfi doğmaz.
            KeyframeTrack(\.aci) {
                for derece in [-4.0, 4, -6, 6, -3, 3, 0] {
                    LinearKeyframe(derece, duration: Self.sure / 7)
                }
            }
            KeyframeTrack(\.y) {
                for dy in [-2.0, 0, -4, 0] {
                    LinearKeyframe(CGFloat(dy), duration: Self.sure / 4)
                }
            }
        }
        .accessibilityLabel(AppLocale.t("sk.paket.sandik", value: "Crate opening"))
    }

    /// Sonucun üç duyusu — AYNI koşuldan (hareket_dili H5 emsali).
    private func acildi(_ a: SKPaketAcilisiDTO) {
        let n = a.nadirlik ?? .common
        let perde: Double
        switch n {
        case .common: perde = 0.8
        case .rare: perde = 1
        case .epic: perde = 1.15
        case .relic: perde = 1.3
        }
        SKSesCalar.ortak.cal(.rarity, kazanc: 0.8, perde: perde)
        hapticFeedback(style: n == .relic || n == .epic ? .heavy : .medium)
        guard EffectsSettings.celebrationsOn else { return }
        let merkez = CGPoint(x: cerceve.midX, y: cerceve.midY)
        let havuz = SKParcacikHavuzu.ortak
        switch n {
        case .relic:
            havuz.yay(.keycap, nokta: merkez, sayi: 90, guc: 1.5)
            havuz.yay(.spark, nokta: merkez, sayi: 70, guc: 1.8)
        case .epic:
            havuz.yay(.spark, nokta: merkez, sayi: 50, guc: 1.4)
            havuz.yay(.ember, nokta: merkez, sayi: 40, guc: 1.2)
        case .rare:
            havuz.yay(.spark, nokta: merkez, sayi: 30, guc: 1)
        case .common:
            havuz.yay(.spark, nokta: merkez, sayi: 14, guc: 1)
        }
    }
}
