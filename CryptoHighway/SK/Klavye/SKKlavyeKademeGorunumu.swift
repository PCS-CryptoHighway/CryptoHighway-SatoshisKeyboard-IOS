//
//  SKKlavyeKademeGorunumu.swift
//  CryptoHighway · Satoshi's Keyboard (M2 · I3-i)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Bir kademenin klavyesini GÖSTEREN yüzeylerin (Inventory kartı ve sahnesi,
//  Quantum Reforge, terminal klavye yuvası, trial) tek girişi. Uyanış
//  `SKKlavyeSanati`yi doğrudan kullanır (Standard/Paragon, nefessiz); bu
//  sarmalayıcı nefes alan kademelerin (Primal · PAL) SAATİNİ taşır.
//
//  ═══ NEFES — EKRAN BAŞINA TEK SÜRÜCÜ ══════════════════════════════════════
//  Nefes yalnız canlı kademede kurulur (`SKKlavyeDokusu.canli`); öteki beş
//  kademe HİÇ saat kurmaz. Sürücü `AmbientBreath(screenKey:)`: 20 fps taban,
//  `EffectsSettings.ambientOn` · azaltılmış hareket · düşük güç · sahne
//  aktif değil ⇒ saat KURULMAZ ve katman eğrinin ortalamasında durur.
//  ⚠ Aynı ekranda birden çok canlı klavye (ör. yedi kademe rafı) varsa bu
//    sarmalayıcı KULLANILMAZ: raf tek `SKKlavyeNefesSurucusu` kurar ve her
//    `SKKlavyeSanati`ye aynı `nefesAni`yi verir (ekran başına bir — Dalga 4).
//  ⚠ Nefesin yüzeyleri KAPALI bir listedir (`SKKlavyeNefesYuzeyi`, anahtarlar
//    DİZE LİTERAL'i): `nefes_yerlesimi_guard` her `screenKey`i izinli kümede
//    arar; değişkenle geçen anahtar o nöbete görünmez olurdu. Terminal
//    yuvası listede YOK (doktrin 26.22 — canlılığı gerçek veriden, ısı).
//
//  MÜHÜR 2026-09-28 — `SKKlavyeKademeGorunumu`nün bugün çağıranı yok: I3-i
//  yalnız `SK/Klavye/**`ya yazar; çağıranlar M2'nin öteki dilimleri (I3-c
//  Inventory/ItemStage · I3-a Quantum Reforge). Kareler `-skKlavyeKademe`
//  karne kancasıyla alındı. İlk çağıran bağlanınca bu mühür kalkar.
//
//  ═══ PAL KÖZ SIZINTISI (`KeyboardArt.tsx` `alive`) ═══════════════════════
//  PAL canlıyken 380 ms'de bir, rastgele bir tuşun sağ kenarından parçacık
//  katmanına tek köz (güç 0,6) sızar. Parçacık katmanı (`SKParcacikKatmani`)
//  olmayan ekranda köz ÇİZİLMEZ ve havuzda birikir — bu yüzden varsayılan
//  KAPALI; host'u olan ekran `korSizintisi: true` verir. Kapılar: sahne
//  aktif · ambient açık · düşük güç değil · klavye ≥ 120 pt ve ekranda
//  (prototipin `document.hidden` · `r.width < 120` · görünürlük denetimi).
//

import SwiftUI

struct SKKlavyeKademeGorunumu: View {
    let kademe: SKKlavyeKademesi
    /// Nefesin yüzeyi (ekran başına bir sürücü).
    let yuzey: SKKlavyeNefesYuzeyi
    var isi: Double = 0
    var nabizAni: Date? = nil
    var korSizintisi = false
    var basildi: (String, CGPoint?) -> Void = { _, _ in }

    /// Uygulama önde mi. `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep
    /// `.background` döner (Blok 527 ölçümü) → `willResign`/`didBecomeActive` bildirimi.
    @State private var onde = UIApplication.shared.applicationState == .active
    @State private var cerceve: CGRect = .zero

    var body: some View {
        Group {
            if SKKlavyeDokusu.canli(kademe) {
                SKKlavyeNefesSurucusu(yuzey: yuzey) { sanat(nefes: $0) }
            } else {
                sanat(nefes: nil)
            }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { cerceve = $0 }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .task(id: sizintiAcik) {
            guard sizintiAcik else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(SKKlavyeDokusu.korSizintisiMs))
                guard !Task.isCancelled else { return }
                sizdir()
            }
        }
    }

    private func sanat(nefes: Date?) -> some View {
        SKKlavyeSanati(kademe: kademe, uyanik: false, uyanmaAni: nil, koken: nil,
                       basildi: basildi, isi: isi, nabizAni: nabizAni, nefesAni: nefes)
    }

    private var sizintiAcik: Bool {
        korSizintisi && kademe == .pal && onde
            && EffectsSettings.ambientOn && !ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    /// Prototip: `emit('ember', r.left + (k.x + k.width)·ölçek, r.top + (k.y + rnd·k.height)·ölçek, 1, 0.6)`.
    private func sizdir() {
        let r = cerceve
        guard r.width >= SKKlavyeDokusu.korSizintisiEnDar,
              r.maxY >= 0, r.minY <= UIScreen.main.bounds.height,
              let t = SKKlavyeDuzeni.tuslar.randomElement() else { return }
        let olcek = r.width / SKKlavyeSanati.g
        SKParcacikHavuzu.ortak.yay(.ember,
                                   nokta: CGPoint(x: r.minX + (t.x + t.genislik) * olcek,
                                                  y: r.minY + (t.y + .random(in: 0...1) * t.yukseklik) * olcek),
                                   sayi: 1, guc: SKKlavyeDokusu.korSizintisiGucu)
    }
}

/// Klavye nefesinin izinli yüzeyleri — `nefes_yerlesimi_guard` `IZINLI`.
enum SKKlavyeNefesYuzeyi {
    /// Inventory (klavye kartı · kademe rafı · ItemStage sahnesi).
    case envanter
    /// Quantum Reforge (klavye seçiliyken örs).
    case ors
    /// DEBUG karne kancası (`-skKlavyeKademe`).
    case karne
}

/// Ekran başına TEK `AmbientBreath`. Anahtarlar literal (nöbet görsün).
struct SKKlavyeNefesSurucusu<Icerik: View>: View {
    let yuzey: SKKlavyeNefesYuzeyi
    @ViewBuilder let icerik: (Date?) -> Icerik

    var body: some View {
        switch yuzey {
        case .envanter: AmbientBreath(screenKey: "sk.klavye.envanter") { icerik(SKKlavyeNefes.an($0)) }
        case .ors: AmbientBreath(screenKey: "sk.klavye.ors") { icerik(SKKlavyeNefes.an($0)) }
        case .karne: AmbientBreath(screenKey: "sk.klavye.karne") { icerik(SKKlavyeNefes.an($0)) }
        }
    }
}
