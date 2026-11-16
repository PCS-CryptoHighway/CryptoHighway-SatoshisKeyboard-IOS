//
//  ChooseLanguageView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.02.2026.
//

import SwiftUI

struct ChooseLanguageView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @AppStorage("app_language") var currentLanguage: String = "en"
    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere()
            VStack(spacing: 0) {

                ScrollView(showsIndicators: false) {
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    ChooseLanguageItem(
                        flagName: "tr-flag",
                        title: "Türkçe",
                        description: AppLocale.t("language.option.turkish"),
                        isSelected: currentLanguage == "tr"
                    ) {
                        LanguageManager.shared.setLanguage("tr")
                    }
                    ChooseLanguageItem(
                        flagName: "en-flag",
                        title: "English",
                        description: AppLocale.t("language.option.english"),
                        isSelected: currentLanguage == "en"
                    ) {
                        LanguageManager.shared.setLanguage("en")
                    }
                }
                .padding(.top, normalizeHeight(20))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .pageTitle(AppLocale.t("page.language"))
    }
}

#Preview {
    ChooseLanguageView()
}

struct ChooseLanguageItem: View {
    var flagName: String
    var title: String
    var description: String
    var isSelected: Bool = false
    var action: () -> Void = {}

    /// Satırın tek seçim eylemi: daire düğmesi de satırın kendisi de bunu çağırır.
    private func sec() {
        SFXManager.shared.playEnhanced(.success, haptic: .successPop)
        action()
    }

    var body: some View {
        HStack(alignment: .top) {
            Image(flagName)
                .resizable()
                .frame(width: normalizeWidth(40), height: normalizeWidth(40))

            VStack {
                HStack {
                    VStack(alignment: .leading) {
                        Text(title)
                            .font(.inter(normalize(16), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)

                        Text(description)
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(Color.griNotr)
                    }
                    .padding(.leading, normalizeWidth(20))

                    Spacer()

                    Button {
                        sec()
                    } label: {
                        if isSelected {
                            Image("checkGreen")
                                .resizable()
                                .frame(
                                    width: normalizeWidth(24),
                                    height: normalizeWidth(24)
                                )
                        } else {
                            Circle()
                                .frame(
                                    width: normalizeWidth(24),
                                    height: normalizeWidth(24)
                                )
                                .foregroundStyle(Color.rdlMetin.opacity(0.1))
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                }

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
                    .padding(.vertical, normalizeHeight(20))
            }

        }
        // X328 (TF 2017): dokunuşu yalnız sağdaki daire alıyordu; bayrak ve ad ölüydü. Bütün satır
        // dokunulur (görünüm aynı): daire kendi düğmesi olarak önce yakalar, öteki her nokta aynı eylem.
        .contentShape(Rectangle())
        .onTapGesture { sec() }
    }
}
