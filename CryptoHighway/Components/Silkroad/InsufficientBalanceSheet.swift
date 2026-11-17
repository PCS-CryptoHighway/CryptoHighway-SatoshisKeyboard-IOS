//
//  InsufficientBalanceSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.10.2025.
//

import SwiftUI

struct InsufficientBalanceSheet: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    var itemPrice: String = P1XSymbol.dolar(5_200.0, dil: .en)
    var yourBalance: String = P1XSymbol.dolar(3_800.0, dil: .en)
    @Binding var bidAskText: String
    var action: () -> Void = {}
    var addFunds: () -> Void = {}
    /// E-05 (2026-08-13) — ÇIKIŞ BUTONUNUN ADI ÇAĞIRANDAN GELİR.
    /// Eskiden sabit "Add Funds"tı ve her ilan için Gold mağazasına
    /// gidiyordu. Ama ilanın para birimi P1X ise oradan alınacak bir şey
    /// YOKTUR — P1X yalnız oynayarak kazanılır. Butonun adı gittiği yerle
    /// aynı şeyi söylemek zorunda; aksi hâlde kapı bir yalan olur.
    var ctaTitle: String = AppLocale.t("insufficient.cta.getGold")
    var body: some View {
        ZStack{
            Color.rdlGirdi
                .ignoresSafeArea()
            
            VStack{
                Image("Warning")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(72), height: normalizeWidth(72))
                    .foregroundStyle(Color.rdlZararCH)
                    .padding(.top, normalizeHeight(32))
                
                Text(AppLocale.t("balance.title"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(48))
                
                Text(AppLocale.t("balance.body"))
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(32))
                
                // Mono ledger satırı — ASKING künyesi (kervan defter dili).
                Text("ASKING  \(itemPrice)")
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .semibold))
                    .tracking(0.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(24))
                
                Text(AppLocale.t("balance.purse", yourBalance))
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .semibold))
                    .tracking(0.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(4))

                Text(AppLocale.t("caravan.iapDisclaimer"))
                    .font(.inter(normalize(9), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(16))
                    .padding(.horizontal, normalizeWidth(24))

                // E-05 (2026-08-13) — KİMLİK-AİDİYET BASKISI KALDIRILDI.
                //
                // Burada şu satır duruyordu: "The Order stocks the Vault for
                // the <UNVAN> — provision your path." Ödeme butonunun ~40pt
                // üstünde, oyuncunun parası YETMEDİĞİ anda, kuşandığı kimliği
                // hatırlatarak harcamaya çağırıyordu.
                //
                // Bu bir bilgi değil BASKI aracıydı: satır hiçbir gerçeği
                // bildirmiyor (Vault'un stoğu unvanla değişmiyor), yalnız
                // aidiyet duygusunu ödeme kararına bağlıyordu. Skil hükmü
                // (13-esikler): baskı GÜVENİ DÜŞÜRÜR — yani uzun vadede
                // dönüşümü de düşürür. Yerine hiçbir şey konmadı; bu ekranda
                // söylenecek doğru şey zaten yukarıda yazılı (fiyat + bakiye).

                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(454))])
        .scrollDismissesKeyboard(.immediately)
        // BID/ASK sayı klavyesi: "Tamam" + dışarı dokunuş (`SKSayiKlavyesi`).
        .skSayiKlavyesiKapanisi(cubuk: true)
        .safeAreaInset(edge: .bottom) {
            HStack{
                BidAskButton(bidAskText: $bidAskText)
                Spacer()
                let isAddFunds: Bool = bidAskText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty
                // E-05 (2026-08-14) — kimlik aksanı satın-alma CTA'sını
                // SÜSLEYEMEZ (C-12 ile aynı yasa). wornAccent okuması söküldü:
                // ödeme kapısındaki buton nötr yüzey renginde kalır.
                // A · PARA — bakiye yükleme / satın alma kapısı.
                Button {
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    //MARK: BUY / Add Funds Button
                    if isAddFunds {
                        addFunds()
                    } else {
                        action()
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(148), height: normalizeHeight(42))
                            .foregroundStyle(Color.rdlGirdi)

                        Text(isAddFunds ? ctaTitle : AppLocale.t("silkroad.insufficient.bidAsk"))
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }
            .padding(.horizontal, normalizeWidth(32))
            .padding(.bottom, normalizeHeight(8))
        }
    }
}

#Preview {
    @Previewable @State var show: Bool = true
    @Previewable @State var bidAskText: String = ""
    ZStack{
        Color.rdlZemin
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        InsufficientBalanceSheet(bidAskText: $bidAskText)
            .presentationDragIndicator(.visible)
    }
}
