//
//  SKOrsPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  SK motorunun kartlarını tek sırada kuran panel: seçici → örs → tarif →
//  merdiven → FAIRNESS → REFORGE LOG (prototip `Forge.tsx` sırası). Tek örs
//  kuralı (h.29): bu panel AYRI bir ekran değildir; `QuantumForgeView`in
//  içine dört kancayla (not §5) parça parça girer. E-1 o dosyayı geçene dek
//  (not §8.3) yalnız DEBUG probe'unda (`-sk_ors`) tek başına görünür.
//
//  Seçim ve Boost burada tutulur; önizleme seçim/Boost değiştikçe sunucudan
//  istenir (`task(id:)`, iptal edilebilir), gelene dek yerel çekirdek çizer.
//

import SwiftUI
import UIKit

struct SKOrsPaneli: View {
    @Bindable var servis: SKOrsServisi = .ortak
    /// Probe: FAIRNESS kartının ikinci katmanı açık doğar.
    var adaletAcik = false

    @State private var secili: String?
    @State private var boost = true
    @State private var sunucuOnizlemesi: SKOrsOnizlemeDTO?

    private var seciliNesne: SKOrsNesneDTO? {
        guard let e = servis.esyalar, let id = secili else { return nil }
        return (e.masters + e.keyboards).first { $0.id == id }
    }

    private var onizleme: SKOrsOnizleme? {
        guard let n = seciliNesne, let e = servis.esyalar else { return nil }
        return SKOrsOnizlemeHesabi.hesapla(nesne: n, master: e.masters.first, kit: e.scrolls,
                                           boost: boost, sunucu: sunucuOnizlemesi)
    }

    /// Merdivendeki işaret: kuşanılmış klavye, yoksa ilk trial olmayan.
    private var sizinki: SKKademe? {
        let k = servis.esyalar?.keyboards ?? []
        return (k.first { $0.equipped == true && !$0.trial } ?? k.first { !$0.trial })?.kademe
    }

    var body: some View {
        VStack(spacing: normalize(12)) {
            SKOrsKlavyeSecici(servis: servis, secili: $secili)
            if let n = seciliNesne {
                SKOrsVurusu(servis: servis, nesne: n, boost: boost, onizleme: onizleme)
                SKOrsTarif(servis: servis, nesne: n, boost: $boost, onizleme: onizleme)
            }
            SKKademeMerdiveni(sizinki: sizinki)
            SKAdaletKarti(servis: servis, acikBaslar: adaletAcik)
            SKOrsDefteri(servis: servis)
        }
        .overlay { SKParcacikKatmani(havuz: .ortak) }
        .task { await servis.yukle() }
        .onChange(of: servis.esyalar) { _, e in varsayilaniSec(e) }
        .task(id: "\(secili ?? "")|\(boost)|\(seciliNesne?.plus ?? -1)|\(seciliNesne?.tier ?? "")") {
            sunucuOnizlemesi = nil
            guard let id = secili else { return }
            sunucuOnizlemesi = await servis.onizle(id, boost: boost && (servis.esyalar?.scrolls.boost ?? 0) > 0, copy: true)
        }
    }

    /// Prototip: önce Master, sonra klavye ("The Master first, then the keyboard").
    private func varsayilaniSec(_ e: SKOrsEsyalarDTO?) {
        guard let e else { return }
        if let id = secili, (e.masters + e.keyboards).contains(where: { $0.id == id }) { return }
        secili = e.masters.first?.id ?? e.keyboards.first { !$0.trial }?.id
    }
}

// MARK: - Kare probe'u (DEBUG) — `-sk_ors <sk|verify>`

#if DEBUG
/// 🔴 KANCASIZ KARE KAPISI. `QuantumForgeView` E-1'in (not §8.3); kancalar o
/// dosyayı geçene dek yazılmaz. Panelin karesi bu kökle alınır:
///   `-kabukProbe -sk_ors sk`      → panel (seçici · merdiven · FAIRNESS · log)
///   `-kabukProbe -sk_ors verify`  → FAIRNESS ikinci katmanı açık
/// CH tarafının karesi aynı build'de `-kabukProbe -sk_yol quantumForge` ile
/// (dosyaya dokunulmadı → Classic diff 0 yapısal).
/// Oturum ve sahte veri kurmaz: probe oturumsuzdur, servis dürüst boş hâlini
/// (OFFLINE / oturum yok) çizer. RELEASE'te derlenmez.
@MainActor
enum SKOrsProbu {
    static var kip: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_ors"), ix + 1 < a.count else { return nil }
        return a[ix + 1]
    }

    /// `AppCoordinator.start()`ın DEBUG bloğundan tek satırla çağrılır.
    static func kur(_ pencere: UIWindow?) -> Bool {
        guard let k = kip, k == "sk" || k == "verify" else { return false }
        _ = LanguageManager.shared
        TemaYonetici.ortak.kapsamSec(.sk)   // SK kapsamı: `-sk_tema` yürürlüğe girsin (Classic'te tema sabit)
        pencere?.rootViewController = UIHostingController(rootView: SKOrsProbuKoku(adaletAcik: k == "verify"))
        pencere?.makeKeyAndVisible()
        return true
    }
}

private struct SKOrsProbuKoku: View {
    let adaletAcik: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalize(12)) {
                Text(verbatim: AppLocale.t("sk.ors.probe.baslik", value: "QUANTUM REFORGE"))
                    .rdlYazi(.bolum).skTekSatir()
                    .foregroundStyle(Color.rdlVurgu)
                SKOrsPaneli(adaletAcik: adaletAcik)
            }
            .padding(.horizontal, normalize(16))
            .padding(.vertical, normalize(12))
        }
        .background(Color.rdlZemin.ignoresSafeArea())
    }
}
#endif
