//
//  AcceptSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.11.2025.
//

import SwiftUI

struct AcceptOrRejectSheet: View {
    /// ⚠ VARSAYILAN DEĞER YOK — VE BU BİLEREKTİR (PK-compliance-34).
    ///
    /// Eskiden `= "Do you want to accept this request?"` yazıyordu ve o cümle
    /// İKİ ÇEVİRİ TABLOSUNDA DA YOKTU. Bugün yalnız `#Preview` varsayılanı
    /// kullanıyordu; ama `text:` yazmayı unutan herhangi bir yeni çağrı yeri
    /// Türkçe ekranda ham İngilizce basardı — SESSİZCE, hiçbir nöbet ısırmadan.
    ///
    /// Varsayılanı sökmek bu kusuru çalışma-zamanından DERLEME zamanına taşır:
    /// unutmak artık bir sızıntı değil, bir derleme hatasıdır. Bu yüzeyde
    /// metin bir süs değil PARA SONUCUNUN BEYANIDIR (kardeşleri "Tuttuğu P1X
    /// sana geri döner" diyor) — çağıran onu söylemek ZORUNDADIR.
    var text: String
    var cancelAction: () -> Void = {}
    var mainAction: () -> Void = {}
    var body: some View {
        ZStack{
            Color.colorBackgroundDark
                .ignoresSafeArea()
            
            VStack(spacing: 0){
                Text(LocalizedStringKey(text))
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(32))
                
                Spacer()
                
                HStack{
                    Button {
                        hapticFeedback()
                        cancelAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorTextMutedDark2)

                            Text(AppLocale.t("trade.offer.cancel"))
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    Spacer()
                    Button {
                        hapticFeedback()
                        mainAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorPrimary1)

                            Text(AppLocale.t("trade.offer.accept"))
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                }
                .padding(.horizontal, normalizeWidth(16))
                
            }
        }
        .presentationDetents([.height(normalizeHeight(140))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    AcceptOrRejectSheet(text: AppLocale.t("trade.bid.cancel.confirm"))
}
