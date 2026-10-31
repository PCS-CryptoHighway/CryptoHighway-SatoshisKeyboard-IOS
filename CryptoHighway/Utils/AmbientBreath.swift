//
//  AmbientBreath.swift
//  CryptoHighway
//
//  CHROME DALGA 4 — ambient nefesin TEK sürücüsü.
//
//  İlke: idle = dünyanın açık olduğunun EN UCUZ kanıtı. Sorun canlılığın
//  yokluğu değil DAĞINIKLIĞI idi (dağınık repeatForever'lar, kapatma
//  anahtarı yok). Bu sürücü kuralı tekilleştirir:
//
//  - TimelineView 20fps TABAN: ±%2 genlikte 120fps'ten piksel-altı fark —
//    en büyük pil kazancı burada. Periyot RDLMotion.breathPeriod (4.0s,
//    sakin nefes kanonu).
//  - KAPILAR: EffectsSettings.ambientOn · ReduceMotion · LowPower · scene
//    aktif değil → TimelineView HİÇ KURULMAZ (gizlenmez, kurulMAZ; sıfır
//    kare maliyeti). Kapalıyken içerik dinlenme değeriyle (0.5) statik.
//  - EKRAN BAŞINA BİR (DEBUG assert): iki sürücü aynı ekranda yaşayamaz —
//    dağınıklığın geri sızma kapısı budur.
//
//  NEREDE VAR (yalnız 3 — tasarım kararı): LFA idle dōjō (mevcut nefes
//  KAPILANDI, sürücü eklenmedi) · çekmece avatar halkası (yalnız açıkken) ·
//  Activity hero. NEREDE YASAK: top nav, tab bar, sheet'ler, scroll satırı,
//  LFA tap zone. NEREDE BİLEREK YOK: Terminal/Pro/Settings/Leaderboard —
//  canlılıkları GERÇEK VERİDEN gelir; dekoratif nefes orada DÜRÜST ihlalidir.
//
//  KATMAN KİPİ (543-b): içerik yalnız opaklık nabzıysa `AmbientNabiz.swift`
//  (aynı kapılar, aynı `AmbientGate` defteri; opaklık Core Animation'da).
//

import SwiftUI

struct AmbientBreath<Content: View>: View {
    /// DEBUG tekillik anahtarı — aynı ekranda iki sürücü assert'le yakalanır.
    let screenKey: String
    var period: Double = RDLMotion.breathPeriod
    /// breath ∈ [0,1] — 0.5 dinlenme; okuyucu ±%2 genlikte kullanmalı.
    @ViewBuilder let content: (Double) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Uygulama önde mi. `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep
    /// `.background` döner (Blok 527 ölçümü) → `willResign`/`didBecomeActive` bildirimi.
    @State private var onde = UIApplication.shared.applicationState == .active
    /// Ekranda mı (onAppear/onDisappear). Blok 529-d1 ölçümü: Item Terminal
    /// öndeyken alttaki görünmeyen SK Terminal kökünün nefesi ~11 kare/sn sürdü.
    @State private var gorunur = false

    private var gatesOpen: Bool {
        EffectsSettings.ambientOn
            && !reduceMotion
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
            && onde
            && gorunur
    }

    var body: some View {
        // `content` TEK kez, tek TimelineView içinde (Blok 384 · DERSLER KARAR
        // 119 O1, rol kuralı). Eski hâl `if gatesOpen { TimelineView { content } }
        // else { content(0.5) }` idi: kapı her dönüşünde (uygulama arka plana
        // gidip gelince, Düşük Güç, Hareketi Azalt, ambient ayarı) sarılan alt
        // ağaç YENİ kimlikle yeniden kuruluyordu. Kapı kapalıyken zamanlama
        // DURUR (`paused`, kare başına iş yok) ve faz 0.5 dinlenmede kalır.
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: !gatesOpen)) { ctx in
            // Konfigürasyon zamandan TÜRETİLİR (Canvas-stateless
            // kuralıyla aynı damar): @State tohumlama zinciri yok.
            let t = ctx.date.timeIntervalSinceReferenceDate
            let phase = gatesOpen ? (sin(2 * .pi * t / period) + 1) / 2 : 0.5
            content(phase)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        #if DEBUG
        .onAppear { AmbientGate.register(screenKey) }
        .onDisappear { AmbientGate.unregister(screenKey) }
        #endif
    }
}

/// Generic-dışı yardımcı: DEBUG tekillik defteri + eski-nefes kapısı.
/// (Generic tipte static stored property yaşayamaz — defterin evi burası.)
enum AmbientGate {
    #if DEBUG
    @MainActor private static var activeKeys: [String: Int] = [:]

    /// 🔴 NÖBET GEÇİCİ ÖRTÜŞMEDE ARTIK ÖLDÜRMÜYOR (2026-08-14).
    ///
    /// Bu nöbet gerçek bir yapısal çifti yakaladı ve doğru yaptı: Activity
    /// iki sekme yığınında birden yaşıyordu, uygulama telefonda kapandı
    /// (signal 5). Kural haklı, nöbet kalıyor.
    ///
    /// AMA ÖLÇÜSÜ SERTTİ. Navigasyon geçişlerinde SwiftUI, giden view'ın
    /// `onDisappear`'ını gelen view'ın `onAppear`'ından SONRA çağırabilir —
    /// sayaç bir runloop turu boyunca MEŞRU olarak 2 olur. O anda uygulamayı
    /// öldürmek, ölçmek istediği şeyi (iki sürücünün AYNI ANDA yaşaması =
    /// pil israfı) değil, geçişin kendisini cezalandırır. `pushActivity`in
    /// yığın temizliği tam da böyle bir geçiş üretiyor.
    ///
    /// Yeni ölçü: çift kayıt ANINDA loglanır; assert yarım saniye sonra
    /// hâlâ 2 ise ateşler. Kalıcı çift = gerçek ihlal, geçici çift = geçiş.
    @MainActor static func register(_ key: String) {
        activeKeys[key, default: 0] += 1
        guard (activeKeys[key] ?? 0) > 1 else { return }
        print("⚠️ AmbientBreath: '\(key)' ikinci sürücü kaydı — geçiş mi kalıcı çift mi, 0,5 sn sonra ölçülecek.")
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            auditPersistentDuplicate(key)
        }
    }

    @MainActor private static func auditPersistentDuplicate(_ key: String) {
        assert(
            (activeKeys[key] ?? 0) <= 1,
            "AmbientBreath: '\(key)' ekranında KALICI İKİNCİ sürücü — ekran başına BİR (Dalga 4 kuralı). "
                + "Aynı ekranın iki canlı örneği var demektir; emsal çözüm: "
                + "MainFlowRouter.stripActivityFromAllStacks()"
        )
    }

    @MainActor static func unregister(_ key: String) {
        activeKeys[key] = max(0, (activeKeys[key] ?? 1) - 1)
    }
    #endif

    /// Sürücü DIŞI eski nefesler için statik kapı (LFA idle dōjō'nun mevcut
    /// withAnimation-repeatForever çifti buradan sorar; ön plan o view'ın
    /// kendi yaşam döngüsünde zaten var — onAppear/onDisappear).
    @MainActor static var legacyLoopAllowed: Bool {
        EffectsSettings.ambientOn
            && !UIAccessibility.isReduceMotionEnabled
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
    }
}
