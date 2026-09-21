//
//  SKKokKabuk.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  SK kabuğunun KÖKÜ: beş dünyalı native TabView + çekmece kardeşi.
//
//  ═══ NEDEN `MainTabView`İN İÇİNDE BİR DAL DEĞİL ═══════════════════════════
//  `MainTabView`in gövdesi Xcode 27'nin tip denetleyicisi pes ettiği için
//  `let` duraklarına bölünmüş durumda (o dosyanın kendi başlığı, hüküm
//  21.259). İki sekme + ikinci bir çekmece kardeşi + bir kabuk dalı o
//  bütçeyi ikinci kez zorlardı ve hata EKLENEN SATIRDA çıkmazdı.
//
//  Ama asıl sebep bütçe değil: kabul ölçütü *"Pro temasında Classic kabuk
//  DEĞİŞMEMİŞ"* diyor. Ayrı kök, o cümleyi bir ümit olmaktan çıkarıp
//  `git diff --stat`e çevirir — **`MainTabView.swift` 0 satır.** Classic'i
//  ölçen dört nöbet (`kok_gozlem_guard` · `root_purity_guard` ·
//  `sayfa_kenari` · `kok_kabuk_normalize_guard`) dünkü şeyi ölçmeye
//  devam eder.
//
//  ⚠ BEDELİ YAZILI: ortak tören/overlay host'ları (LFA Onegetsu · Achievement ·
//    Drop · AccountLink · Coachmark köprüsü) bu kökte **YOK**. B2'nin teslimi
//    KABUKTUR; iki kökün törenleri M1-E'nin ayrı kararı. Bu bir eksiltme
//    değil bir SIRA — ve sırada olduğu için yazılı.
//
//  ═══ KÖK NEYİ GÖZLER ══════════════════════════════════════════════════════
//   · `router` — beş yığının binding'i ve Pro'nun coin'i (Classic de gözler).
//   · `durum`  — YALNIZ `mod`, çünkü SOL TUŞUN ADI modun adıdır (§0.3).
//     Bu gözlem kasıtlı ve ölçülü: pil dokunuşu saniyede en fazla bir kez
//     olan, oyuncunun BİLEREK yaptığı bir harekettir. Build 214'ün dersi
//     yüksek frekanslı yayınlarla ilgiliydi (kaydırma karesi, fiyat tiki);
//     ray satırı ve üst çubuk o yüzden kendi dar yayıncılarını okur, kök
//     onları GÖRMEZ.
//

import SwiftUI

struct SKKokKabuk: View {
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var durum = SKKabukDurumu.ortak

    @State private var dunya: SKDunya = SKKokKabuk.acilisDunyasi
    @State private var cekmeceAcik = false

    var body: some View {
        ZStack {
            TabView(selection: secim) {
                ForEach(SKDunya.allCases) { d in
                    SKDunyaSekmesi(dunya: d)
                        .tabItem {
                            Label(d.etiket(mod: durum.mod),
                                  systemImage: d.ikon(mod: durum.mod))
                        }
                        .tag(d)
                }
            }
            // iOS 26'nın kendi yüzen sekme çubuğu — M0 taslağının
            // `.tabbar.five` kapsülü (yuvarlak, bulanık, alttan 20) tam olarak
            // BU şeklin taklidiydi. İkinci bir çubuk yazılmaz.
            .modifier(KuculenSekmeCubugu())
            .tint(tabRengi)
            .environment(\.skCekmeceAc, { cekmeceAcik = true })

            SKCekmece(acik: $cekmeceAcik)
        }
        .onAppear { router.activeTab = dunya.yigin; router.selectedBottomTab = dunya.yigin }
    }

    // ── Açılış dünyası ───────────────────────────────────────────────────

    /// Uyanış "Open the terminal" ile Fun › Terminal'e iner (§0.3), yani
    /// kabuğun açılış dünyası `terminal`dir. Ölçüm argümanı (`-sk_dunya`)
    /// yalnız kare çekimi içindir.
    private static var acilisDunyasi: SKDunya {
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-sk_dunya"), ix + 1 < a.count,
           let d = SKDunya(rawValue: a[ix + 1]) {
            return d
        }
        return .terminal
    }

    // ── Sekme seçimi ve kendi tuşu ───────────────────────────────────────

    private var secim: Binding<SKDunya> {
        Binding(
            get: { dunya },
            set: { yeni in
                guard yeni != dunya else { kendiTusu(yeni); return }
                // Yön-ölçekli geçiş: içeri `.medium`, dışarı `.light`
                // (Classic'in `zincirSirasi` haptiği, aynı doktrin §2.7).
                let sira = SKDunya.allCases
                let e = sira.firstIndex(of: dunya) ?? 0
                let y = sira.firstIndex(of: yeni) ?? 0
                hapticFeedback(style: y > e ? .medium : .light)
                dunya = yeni
                router.activeTab = yeni.yigin
                router.selectedBottomTab = yeni.yigin
            }
        )
    }

    /// Bulunduğun dünyanın tuşu (plan §0.3 + Reader 2026-09-21 · h.49/h.50).
    ///
    /// BİRİNCİ KADEME — "önce tepeye" (h.50). B2'de bu YIĞIN düzeyinde
    /// uygulanır: itilmiş bir ekran varsa köke dönülür. KAYDIRMA düzeyindeki
    /// "tepeye" bugün CH'de yalnız Pro'da var (`proScrollToTopCounter`) ve
    /// aşağıda o da gönderilir; SK dünyalarının kendi kökleri doğunca
    /// (M1-D) genelleşir. Yani kademe VAR ama bugün bir kısmı ölçülemiyor,
    /// ve bu cümle o eksiğin adıdır.
    ///
    /// İKİNCİ KADEME — Pro'da coin döngüsü, ötekilerde çekmece.
    private func kendiTusu(_ d: SKDunya) {
        if !router.activePathFor(d.yigin).isEmpty {
            router.popToRoot()
            return
        }
        switch d.kendiTusu {
        case .coinDongusu:
            // Classic'in bugünkü davranışının aynısı: önce tepeye, sonra
            // döngü (`MainTabView` ikisini birlikte gönderiyor).
            router.proScrollToTopCounter += 1
            router.proCoinCycleCounter += 1
        case .cekmece:
            hapticFeedback()
            cekmeceAcik = true
        }
    }

    /// Sekme tinti. Pro'da coin rengi (Classic'in bugünkü sinyali), ötekilerde
    /// vurgu — M0 taslağının `.tb.sel{color:var(--mint)}` kuralı.
    private var tabRengi: Color {
        guard dunya == .pro else { return .rdlVurgu }
        switch router.proSelectedCoin {
        case "BTC": return .coinBTC
        case "ETH": return .coinETH
        case "SOL": return .coinSOL
        default:    return .rdlVurgu
        }
    }
}

// MARK: - Bir dünya sekmesi

/// Her dünya AYRI bir `struct`tır ve sebebi ölçüye dayanır: beş sekmenin
/// `NavigationStack` + `tabItem` + `tag` zinciri tek gövdeye yazılsaydı
/// kökün tip denetleme bütçesi Xcode 27'de ikinci kez zorlanırdı. Burada
/// kökün gövdesinde tek satır kalıyor.
private struct SKDunyaSekmesi: View {
    let dunya: SKDunya

    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var durum = SKKabukDurumu.ortak

    private var pilDegeri: String {
        durum.pilDegeri(dunya, proCoin: router.proSelectedCoin)
    }

    var body: some View {
        NavigationStack(path: yol) {
            SKDunyaKoku(dunya: dunya, pilDegeri: pilDegeri)
                .skRotaHedefleri(router: router)
                .enableFullSwipeBack()
                .skKabugu(dunya, etkinCip: dunya.ray(pilDegeri).first?.ad)
        }
        .toolbar(.visible, for: .tabBar)
    }

    private var yol: Binding<[MainFlowRouter.Screen]> {
        switch dunya.yigin {
        case .main:     return $router.mainPath
        case .streak:   return $router.streakPath
        case .lfa:      return $router.lfaPath
        case .activity: return $router.activityPath
        case .pro:      return $router.proPath
        }
    }
}
