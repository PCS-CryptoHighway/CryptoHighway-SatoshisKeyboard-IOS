//
//  IdentityLinesRail.swift
//  CryptoHighway
//
//  ANA EKRAN VİTRİNİ (Ryu Etkisi) — üç doktrin hattının ilk-bakış sergisi.
//  Kullanıcı geri bildirimi (2026-07-19): "oyuna girdim, görsel gelişim
//  göremiyorum" — bağ makinesi kurulmuştu ama vitrin alt ekranlardaydı.
//  Bu rail HERKESE görünür: sahip olunanlar sayaçla, olmayanlar EXPLORE
//  hâliyle — ilk ekrandan Merchant'a inen canlı yol (MONEY IN hunisi).
//
//  120Hz: tamamen statik kartlar; animasyon yok. Kendi verisini userVM'den
//  okur (item refetch frekansı — tap-frequency değil).
//

import SwiftUI

struct IdentityLinesRail: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    /// Takılı doktrin — vitrin section header'ını hat aksanına boyar.
    /// Kuşanılmamışsa nötr (beyaz — mevcut davranışla birebir aynı).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var wornAccent: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? .white
    }
    /// Terminal'de tap zaten oradadır → scroll hedefi yok; Activity'den
    /// gelişte Terminal tab'ına geçirir.
    var switchesToTerminal: Bool = false

    private func ownedCount(_ set: IdentitySet) -> Int {
        let owned = Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode))
        return set.codes.filter { owned.contains($0) }.count
    }

    /// Hattın vitrin (amiral) item'ı — sahip olunan en yüksek seviyeli, yoksa amiral kod.
    private func heroCode(_ set: IdentitySet) -> String {
        let ownedOfLine = userVM.userItems
            .filter { $0.quantity > 0 && set.codes.contains($0.itemCode) }
            .max { $0.level < $1.level }
        return ownedOfLine?.itemCode ?? set.codes[set.codes.count - 1]
    }

    /// P11 — ilk sahip OLUNMAYAN relic (silüet için); dürüst ilerleme
    /// gösterimi: 4/5'te beşincinin gölgesi görünür, sahte kıtlık değil.
    private func nextMissingCode(_ set: IdentitySet) -> String? {
        let owned = Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode))
        return set.codes.first { !owned.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(AppLocale.t("identity.rail.title"))
                    .foregroundStyle(wornAccent.opacity(0.6))
                    .rdlYazi(.bolum)
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(IdentitySet.allCases, id: \.rawValue) { set in
                        lineCard(set)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            }
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen. Koşul aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            if userVM.userItems.isEmpty {
                userVM.getUserItems(forceRefresh: false)
            }
        }
    }

    @ViewBuilder
    private func lineCard(_ set: IdentitySet) -> some View {
        let owned = ownedCount(set)
        let complete = owned >= set.codes.count

        Button {
            hapticFeedback()
            // Dalga 7 (ses denetimi) — gezinme katmanı (0.38, fısıltı).
            SFXManager.shared.playEnhanced(ActionSound.select)
            AnalyticsManager.shared.track(
                "identity_rail_tap",
                props: ["line": set.rawValue, "owned": "\(owned)"]
            )
            // 2026-07-19 kullanıcı direktifi — rail tap'i Terminal'de o
            // item'ın pair'ini SEÇER (yalnız tab değiştirmek yetmiyordu).
            // Hedef: hattın vitrin item'ı (sahip olunan en yüksek, yoksa amiral).
            router.pendingPairItemCode = heroCode(set)
            if switchesToTerminal {
                // 🔴 BU SATIR SESSİZCE YANLIŞ EKRANA GİDİYORDU (2026-09-15)
                //    Parametrenin adı `switchesToTerminal` ve 2026-07-19
                //    kullanıcı direktifi "rail tap'i TERMINAL'de o item'ın
                //    pair'ini SEÇER" diyor. Ama sekmeler LFA · Activity ·
                //    Pro olarak yeniden dizilince `.main` artık TERMINAL
                //    DEĞİL ACTIVITY oldu — ve bu satır güncellenmedi.
                //    Sonuç: oyuncu doktrin hattına basıyor ve ZATEN
                //    BULUNDUĞU sayfada kalıyordu; `pendingPairItemCode`
                //    hiçbir yerde tüketilmiyordu.
                //
                //    Aynı bayatlamanın prob rota tablosundaki kardeşi
                //    hüküm 21.226'da kayıtlı. Bir sekme yeniden dizildiğinde
                //    `.main`e YAZAN her satır okunmak zorundadır; bu satır
                //    o turda gözden kaçtı ve KULLANICI YOLUNDAYDI.
                //
                //    ⇒ Terminal artık bir SEKME değil İTİLEN bir ekran.
                router.navigateToTerminal(.item)
            }
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                // Ryu Etkisi — 5/5 tamamlama vitrin relic'ini KALICI altına
                // çevirir (CR Star Level): tamamlama ana ekranda görünür bir
                // costly-signal olur. brandGold yıldız = kazanılan dil.
                ItemIcon(itemCode: heroCode(set), imageUrl: nil, size: normalize(40), gilded: complete)

                VStack(alignment: .leading, spacing: 2) {
                    Text(set.rawValue.buyukHarf(.kod))
                        .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                        .foregroundStyle(set.accent)
                        .tracking(1.5)

                    if complete {
                        // Kazanılan unvan — brandGold kanon.
                        Text(set.title)
                            .rdlYazi(.satir)
                            .foregroundStyle(Color.inkOnGold)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.brandGold))
                            .skTekSatir()
                    } else if owned > 0 {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(String(format: AppLocale.t("identity.collected"), owned, set.codes.count))
                                .foregroundStyle(Color.rdlMetin.opacity(0.65))
                                .rdlYazi(.satir)
                            // P11 — eksik relic'in gölgesi (grayscale silüet).
                            if let missing = nextMissingCode(set) {
                                ItemIcon(itemCode: missing, imageUrl: nil, size: normalize(14))
                                    .grayscale(1)
                                    .opacity(0.35)
                            }
                        }
                    } else {
                        Text(AppLocale.t("identity.rail.explore"))
                            .foregroundStyle(set.accent.opacity(0.85))
                            .rdlYazi(.satir)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(
                        LinearGradient(
                            colors: [set.accent.opacity(0.16), Color.white.opacity(0.03)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(set.accent.opacity(complete ? 0.55 : 0.3), lineWidth: 1.2)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
