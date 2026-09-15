//
//  TraumaShake.swift
//  CryptoHighway
//
//  Foundations of Feel — magnitude-ölçekli EKRAN SARSINTISI (Squirrel Eiserloh
//  trauma² modeli). Büyük anlar (MUGETSU zirvesi, taç giyme, dev kâr) ekranı
//  fiziksel olarak SARSAR → küçük aksiyon MASİF hisseder, sinir sistemi "sert
//  indi" der. Şiddet olayın boyutuyla ölçekli — yalnız büyük kazançlar ekranı
//  sallar (spektaklın kendisi skorbord olur).
//
//  GÜVENLİ MİMARİ: kök seviye AttributeGraph freeze bug'ı overlayPreferenceValue
//  + Anchor'dan kaynaklanıyordu; bu bir GeometryEffect TRANSFORM (leaf render,
//  PreferenceKey/Anchor YOK → cycle yok). NotificationCenter-driven (ObservableObject
//  @Published subtree re-render'ı YOK). Rest'te identity transform (offset 0).
//  Tek-atış decay (repeatForever YOK). reduce-motion'da atlanır.
//

import SwiftUI

extension Notification.Name {
    /// object: CGFloat magnitude (0.1–1.0). Büyük kutlamalardan post edilir.
    static let screenShake = Notification.Name("screenShake")
}

/// Sönümlenen 2B sarsıntı — animatableData 0→1 sürüldükçe salınır ve söner.
struct TraumaShakeEffect: GeometryEffect {
    var travel: CGFloat
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat   // 0→1 decay sürücüsü

    func effectValue(size: CGSize) -> ProjectionTransform {
        // decay: 1→0 (sarsıntı söner); trauma² hissi için decay'i kareliyoruz.
        let decay = (1 - animatableData) * (1 - animatableData)
        let osc = sin(animatableData * .pi * shakesPerUnit * 2)
        let oscY = sin(animatableData * .pi * shakesPerUnit * 2.37 + 0.6)
        let x = travel * decay * osc
        let y = travel * 0.55 * decay * oscY
        return ProjectionTransform(CGAffineTransform(translationX: x, y: y))
    }
}

struct TraumaShakeModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = 0
    @State private var travel: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .modifier(TraumaShakeEffect(travel: travel, animatableData: phase))
            .onReceive(NotificationCenter.default.publisher(for: .screenShake)) { note in
                // Ayarlardan kapatılabilir + kalite intensity çarpanı.
                guard !reduceMotion, EffectsSettings.screenShakeOn else { return }
                #if DEBUG
                // Merdiven kendini sınar (muhur.py deseni) — sözlük bozuksa
                // sessiz kalmaz. Yalnız DEBUG; Release davranışı birebir aynı.
                if !TraumaScale.merdivenSinandi {
                    TraumaScale.merdivenSinandi = true
                    // Tanı SEMBOL + SAYI basar; cümle kurmaz, glif taşımaz
                    // (ikisi de nöbetli sınıf ve bir tanı metni ekrana sızabilir).
                    switch TraumaScale.dogrula() {
                    case .sirasiz(let i):
                        let m = TraumaScale.merdiven
                        print("TraumaScale", m[i - 1].ad, m[i - 1].deger, m[i].ad, m[i].deger)
                    case .tavanKirpilir(let i):
                        let m = TraumaScale.merdiven
                        print("TraumaScale", m[i].ad, m[i].deger)
                    case .none:
                        break
                    }
                }
                #endif
                // ⚠ Varsayılan `0.4` = `TraumaScale.purchase` DEĞİL: bu, object'i
                // OKUNAMAYAN bir post'un düşeceği yer. Merdivenin bir basamağı
                // değil, bozuk çağrının sığınağıdır — o yüzden sözlükten gelmez.
                let mag = min(1.0, max(0.1, (note.object as? CGFloat) ?? 0.4))
                // Denetim fix (HIGH, build 206) — master taban 10px ile en şiddetli
                // olay bile ~7px tepe yapıyordu (MLBB 10-30px sınıfının ALTINDA →
                // "dünya sarsılır" fiilen hissedilmiyordu). 24px: likidasyon 0.72 →
                // ~14.5px, coronation 0.85 → ~17px, order-fill hafif kalır. Merdiven
                // sırası değişmedi; reduce-motion + screenShakeOn gate'leri aynen.
                travel = mag * normalize(24) * CGFloat(EffectsSettings.intensity)
                // Anında sıfırla (snap), sonra tek-atış decay sür.
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { phase = 0 }
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { phase = 1 }
            }
    }
}

extension View {
    /// Kök içeriğe magnitude-ölçekli trauma sarsıntısı iliştirir.
    func traumaShake() -> some View { modifier(TraumaShakeModifier()) }
}
