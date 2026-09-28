//
//  SKOrsKancalari.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `QuantumForgeView.swift`e (CH motoru, E-1'in dosyası) düşecek DÖRT kancanın
//  gövdesi BURADA yaşar; o dosyaya yalnız tek satırlık çağrılar girer
//  (not §5: kanca ≤ 15 satır · §8.3: E-1 DURUM'da "QuantumForge geçti"
//  yazınca, E-1 dalının üstüne rebase'le). Kanca satırları:
//
//    K1 · eşya seçici sheet'i, CH listesinin ÜSTÜNE:
//         SKOrsSeciciKancasi(secili: $skSecili)
//    K2 · gövde, `if let item = vm.selectedItem, let preview = vm.preview`
//         dalından ÖNCE (SK seçiliyken CH tarifi çizilmez):
//         if let sk = SKOrsKancaDurumu.nesne(skSecili) { SKOrsGovdeKancasi(nesne: sk) } else
//    K3 · kart listesine, para beyanından ÖNCE:
//         SKOrsKartlarKancasi()
//    K4 · vuruş dağıtımı — iki seçim birbirini düşürür:
//         .onChange(of: skSecili) { _, y in if y != nil { vm.selectedItem = nil } }
//         .onChange(of: vm.selectedItem?.id) { _, y in if y != nil { skSecili = nil } }
//    + `@State private var skSecili: String?` (1 satır).
//
//  Vuruş düğmesi SK dalında `SKOrsVurusu`nun kendisidir (CH `forgeButton` o
//  dalda çizilmez) — dağıtım, hangi motorun seçili olduğuyla yapılır.
//
//  ═══ CLASSIC ══════════════════════════════════════════════════════════════
//  Bayrak kapalı ya da hesapta SK eşyası yoksa (`durum != .hazir` ya da liste
//  boş) hiçbir kanca bir şey çizmez → probe hesabında Classic diff 0 (not
//  §2.1). Eşyası olan Classic oyuncusu kendi eşyasını görür (§9 D2).
//

import SwiftUI

// MÜHÜR 2026-09-28 — `SKOrsSeciciKancasi` · `SKOrsGovdeKancasi` · `SKOrsKartlarKancasi`
// çağıranı `QuantumForgeView.swift` K1–K3 kancalarıdır; o dosya E-1'in
// (M2-MIMARI-NOTU §8.3), kanca commit'i E-1 DURUM'da "QuantumForge geçti"
// yazınca atılır. O ana dek bu üç görünüm kasıtlı olarak çağrısızdır.

/// Kancaların ortak okuması: servis hazır mı, seçilen kimlik hangi nesne.
@MainActor
enum SKOrsKancaDurumu {
    static func cizilir() -> Bool {
        let s = SKOrsServisi.ortak
        guard s.durum == .hazir, let e = s.esyalar else { return false }
        return !(e.keyboards.isEmpty && e.masters.isEmpty)
    }

    static func nesne(_ id: String?) -> SKOrsNesneDTO? {
        guard let id, let e = SKOrsServisi.ortak.esyalar else { return nil }
        return (e.masters + e.keyboards).first { $0.id == id }
    }
}

/// K1 — eşya seçicide SK satırları. Liste boşsa/servis kapalıysa boş görünüm.
struct SKOrsSeciciKancasi: View {
    @Binding var secili: String?
    @Bindable private var servis: SKOrsServisi = .ortak

    var body: some View {
        if SKOrsKancaDurumu.cizilir() {
            SKOrsKlavyeSecici(servis: servis, secili: $secili)
                .padding(.horizontal, normalize(16))
        }
    }
}

/// K2 — SK nesnesi seçiliyken örs + tarif (CH tarifinin yerine).
struct SKOrsGovdeKancasi: View {
    let nesne: SKOrsNesneDTO
    @Bindable private var servis: SKOrsServisi = .ortak
    @State private var boost = true
    @State private var sunucuOnizlemesi: SKOrsOnizlemeDTO?

    private var onizleme: SKOrsOnizleme? {
        guard let e = servis.esyalar else { return nil }
        return SKOrsOnizlemeHesabi.hesapla(nesne: nesne, master: e.masters.first, kit: e.scrolls,
                                           boost: boost, sunucu: sunucuOnizlemesi)
    }

    var body: some View {
        VStack(spacing: normalize(12)) {
            SKOrsVurusu(servis: servis, nesne: nesne, boost: boost, onizleme: onizleme)
            SKOrsTarif(servis: servis, nesne: nesne, boost: $boost, onizleme: onizleme)
        }
        .task(id: "\(nesne.id)|\(boost)|\(nesne.plus)|\(nesne.tier)") {
            sunucuOnizlemesi = nil
            sunucuOnizlemesi = await servis.onizle(nesne.id, boost: boost && (servis.esyalar?.scrolls.boost ?? 0) > 0, copy: true)
        }
    }
}

/// K3 — merdiven · FAIRNESS · REFORGE LOG (yalnız SK eşyası olan hesapta).
struct SKOrsKartlarKancasi: View {
    @Bindable private var servis: SKOrsServisi = .ortak

    private var sizinki: SKKademe? {
        let k = servis.esyalar?.keyboards ?? []
        return (k.first { $0.equipped == true && !$0.trial } ?? k.first { !$0.trial })?.kademe
    }

    var body: some View {
        if SKOrsKancaDurumu.cizilir() {
            VStack(spacing: normalize(12)) {
                SKKademeMerdiveni(sizinki: sizinki)
                SKAdaletKarti(servis: servis)
                SKOrsDefteri(servis: servis)
            }
        }
    }
}

/// Ekran açılışında servisi tek yerden yükler (K3'ün `.task`ı; ayrı satır değil).
extension SKOrsKartlarKancasi {
    func yukleyerek() -> some View {
        task { await SKOrsServisi.ortak.yukle() }
    }
}
