//
//  SignalReactionsBar.swift
//  CryptoHighway
//

import SwiftUI

//  2026-08-22 — RDL / PK-gorsel-20: bu bar ham emoji BASIYORDU.
//  `validEmojis` dizisi doğrudan `Text(emoji)` ile çiziliyordu, yani oyuncu
//  RDL yüzeyini değil SİSTEM EMOJİ FONTUNU görüyordu. RDL "SF Symbol veya
//  RDL token" der.
//
//  AMA bu üç dize yalnız görsel DEĞİL, KİMLİK: sunucu
//  `CryptoHighwayServer/src/features/mission/mission.schema.ts` SEMBOL
//  `VALID_EMOJIS`, `POST /intel/{id}/react` gövdesini bu üç değere karşı
//  doğrular (`z.string().max(4).refine(...)`) ve başka bir değere 400 döner.
//  Sayaç eşleşmesi de aynı değere bakar
//  (`SignalViewModel.reactions` → `$0.emoji == emoji`).
//  Yani emojiyi "SF Symbol'e çevirmek" düzeltme değil REGRESYON olurdu.
//
//  Bu yüzden TEL ile RENDER ayrıldı: `wire` sunucuya AYNEN gider ve hiçbir
//  koşulda değişmez; `symbol` yalnız çizim içindir. Ayrımın sessizce
//  çürümesini `tools/numbers/rdl_glif_guard.py` engeller — iki depoyu AYRI
//  okuyup `wire` kümesiyle `VALID_EMOJIS`i karşılaştırır.

struct SignalReactionsBar: View {
    @EnvironmentObject var signalVM: SignalViewModel

    /// Tepki katalogu. `wire` SUNUCU SÖZLEŞMESİDİR — çevrilmez, düzenlenmez.
    private struct Reaction: Identifiable {
        let wire: String    // 🔴 sunucuya giden değer — DEĞİŞTİRİLEMEZ
        let symbol: String  // yalnız render — SF Symbol adı
        var id: String { wire }
    }

    private let reactionCatalog: [Reaction] = [
        Reaction(wire: "⚡️", symbol: "bolt.fill"),
        Reaction(wire: "🪖", symbol: "shield.lefthalf.filled"),
        Reaction(wire: "🔥", symbol: "flame.fill"),
    ]

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            ForEach(reactionCatalog) { reaction in
                ReactionButton(
                    symbol: reaction.symbol,
                    count: countFor(reaction.wire),
                    onTap: { signalVM.react(emoji: reaction.wire) }
                )
            }
            Spacer()
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlKart)
        )
    }

    /// Sayaç eşleşmesi de TEL değeriyle yapılır: sunucudan dönen
    /// `ReactionCount.emoji` alanı `wire` ile aynı dizedir. `symbol` ile
    /// eşleştirmek her sayacı sessizce 0 gösterirdi.
    private func countFor(_ wire: String) -> Int {
        signalVM.reactions.first(where: { $0.emoji == wire })?.count ?? 0
    }
}

private struct ReactionButton: View {
    let symbol: String
    let count: Int
    let onTap: () -> Void

    @State private var isBouncing = false

    var body: some View {
        Button {
            SFXManager.shared.playEnhanced(.select, haptic: .light)
            withAnimation(RDLMotion.honest(.spring(response: 0.3, dampingFraction: 0.5))) {
                isBouncing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isBouncing = false
            }
            onTap()
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                // `foregroundStyle` ZORUNLU: emoji kendi rengini taşırdı, SF
                // Symbol ise taşımaz — Button etiketi içinde varsayılan accent
                // tonuna (mavi) düşer. Sayaç metniyle aynı token verilir.
                // Punto (18) ve HStack aralığı AYNEN korundu: dokunma hedefi,
                // kapsül genişliği ve `scaleEffect` töreni kaymasın.
                Image(systemName: symbol)
                    .font(.system(size: normalize(16)))
                    .foregroundStyle(Color.rdlMetin)
                Text(verbatim: SKSayi.sayi(Double(count), hane: 0, dil: AppLocale.paraDili))
                    .rdlYazi(.satirMetni).bold()
                    .foregroundStyle(Color.rdlMetin)
                    .contentTransition(.numericText())
                    .skTekSatir()
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                Capsule()
                    .foregroundStyle(Color.rdlMetin.opacity(0.08))
            )
        }
        .buttonStyle(LFAPressStyle())
        .scaleEffect(isBouncing ? 1.2 : 1.0)
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        SignalReactionsBar()
            .environmentObject(SignalViewModel())
            .padding()
    }
}
