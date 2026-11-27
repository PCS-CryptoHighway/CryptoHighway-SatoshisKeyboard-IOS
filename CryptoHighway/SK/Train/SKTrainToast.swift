//
//  SKTrainToast.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · olay tostu (R3 I3 · Brif 545 · KARAR 143)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Pilot `.toast` (P04-T013:38, :557-565): panel zemini, 1 pt AMBER kenar, köşe 8,
//  iç 10/12 (gölge yok — offscreen mandalı); metin sunucunun olay cümlesi (yeni bayt yok — `olay` alanı),
//  4,5 sn sonra kendiliğinden kapanır. Ekrandaki olay için tek katman; kalıcı iz
//  zilde (Server 541, push yok). Bileşen METİN ÜRETMEZ: çağıran cümleyi verir.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  YÜZEY katmanı (`rdl_benimseme` anatomi): geliş/gidiş `RDLMotion.reveal`,
//  `RDLMotion.honest` kapısından (oyuncunun hareket düğmesi · Reduce Motion).
//  Süre `SKBolgeSunum.toastSuresi` (pilotun 4500 ms'si); yeni süre icat edilmez.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  Tost SESSİZDİR: olayın sesi çağıranın tek ses noktasında (`SKKalipBolge.cal`)
//  çalar — tost ve ses ayrı katman, çift çalma yok.
//

import SwiftUI

/// Gösterilen tost — kimlik değişince süre baştan sayar (aynı cümle iki olayda da yeniden görünür).
struct SKTrainToastIcerigi: Equatable, Identifiable {
    let id: String
    let metin: String
}

struct SKTrainToast: View {
    @Binding var icerik: SKTrainToastIcerigi?

    var body: some View {
        ZStack(alignment: .top) {
            if let i = icerik {
                Text(verbatim: i.metin)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, RDLOlcu.yogunKartIcBosluk)
                    .padding(.horizontal, normalizeWidth(12))
                    // Pilotun `box-shadow`u yok: tam genişlikte gölge offscreen çizim ister (`offscreen_census` mandalı) —
                    // ayrım amber kenar + OPAK yüzeyden (545 d1 K1: pilot `--panel` opak; `rdlKart` tek başına α saydam,
                    // bant rengi içinden görünüyordu → sayfa zemini + kart katmanı, kartın sayfadaki rengiyle aynı).
                    // Kart malzemesi tek (`rdlKart`, `kap_zemini` Z1); altında sayfa zemini — yeni malzeme değil.
                    .background(RoundedRectangle(cornerRadius: normalize(8)).fill(Color.rdlKart))
                    .background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: normalize(8)))
                    .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlAmber, lineWidth: 1))
                    .transition(.opacity)
                    .id(i.id)
                    .task(id: i.id) {
                        try? await Task.sleep(for: .seconds(SKBolgeSunum.toastSuresi))
                        guard !Task.isCancelled, icerik?.id == i.id else { return }
                        RDLMotion.akici(RDLMotion.reveal) { icerik = nil }
                    }
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .padding(.horizontal, normalizeWidth(12))
        .allowsHitTesting(false)
    }
}

// MARK: - #540 · oynatıcı kaydırma köprüsü

/// Kalıbın (P04) olay anında değen satırı görünür kaydırması için oynatıcının `ScrollViewProxy`sine uzanan tek referans.
/// Sınıf: ortam değeri kimlik olarak sabit kalır, oynatıcı gövdesi yeniden kurulunca okuyanlar boşuna yeniden çizilmez.
@MainActor
final class SKKaydirKoprusu {
    var eylem: ((String) -> Void)?
    /// Oyuncunun parmağıyla kaydırdığı son an (oynatıcının `DragGesture`i yazar) — hız kesme payıyla «elle kaydırıyor».
    var elleSon: Date = .distantPast
    var elleKaydiriyor: Bool { Date().timeIntervalSince(elleSon) < 1.2 }
    func kaydir(_ kimlik: String) { eylem?(kimlik) }
}

private struct SKKaydirAnahtari: EnvironmentKey {
    static let defaultValue: SKKaydirKoprusu? = nil
}

extension EnvironmentValues {
    var skKaydir: SKKaydirKoprusu? {
        get { self[SKKaydirAnahtari.self] }
        set { self[SKKaydirAnahtari.self] = newValue }
    }
}
