//
//  AvatarUpdateView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.12.2025.
//

import Kingfisher
import SwiftUI

struct AvatarUpdateView: View {
    @EnvironmentObject var avatarVM: AvatarViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @Binding var selectedAvatarUrl: String

    // UI Durumları
    @State private var animalSelected = true
    @State private var humanSelected = false
    @State private var aiSelected = false
    
    var action: () -> Void = { }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.rdlGirdi   // E1-8: `color-surface-dark2` ölü; girdi zemini rolü
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Text(AppLocale.t("settings.avatar.choose"))
                            .font(.inter(normalize(16), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(32))
                    .padding(.horizontal, normalizeWidth(16))

                    ZStack {
                        Circle()
                            .fill(Color.rdlGirdi)
                            .frame(
                                width: normalizeWidth(120),
                                height: normalizeWidth(120)
                            )

                        if !selectedAvatarUrl.isEmpty {
                            KFImage(URL(string: selectedAvatarUrl))
                                .placeholder {
                                    ProgressView()
                                }
                                .cacheMemoryOnly()
                                .resizable()
                                .frame(
                                    width: normalizeWidth(120),
                                    height: normalizeWidth(120)
                                )
                                .clipShape(Circle())
                        } else {
                            // Varsayılan boş ikon
                            KFImage(URL(string: authVM.user?.avatarUrl ?? ""))
                                .placeholder {
                                    ProgressView()
                                }
                                .cacheMemoryOnly()
                                .resizable()
                                .frame(
                                    width: normalizeWidth(120),
                                    height: normalizeWidth(120)
                                )
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, normalizeHeight(8))

                    // KATEGORİ SEÇİMİ
                    HStack(spacing: normalizeWidth(12)) {
                        AvatarCategory(
                            name: "Animal",
                            selected: $animalSelected
                        ) {
                            selectCategory(kind: "animal")
                        }
                        AvatarCategory(name: "AI", selected: $aiSelected) {
                            selectCategory(kind: "ai")
                        }
                        AvatarCategory(name: "Human", selected: $humanSelected)
                        {
                            selectCategory(kind: "human")
                        }
                    }
                    .padding(.top, normalizeHeight(40))

                    // GRID VIEW (API Data ile)
                    if avatarVM.isLoading {
                        ProgressView()
                            .padding(.top, normalizeHeight(48))
                    } else {
                        ScrollView {
                            ImageGridView(
                                avatars: avatarVM.avatars,
                                selectedAvatarUrl: $selectedAvatarUrl
                            )
                            .padding(.top, normalizeHeight(20))
                            .padding(.bottom, normalizeHeight(RDLOlcu.altBarPayi))
                        }
                    }

                    Spacer()
                }

                VStack {
                    Spacer()  // Butonu en alta it
                    // SESSİZ ASILMA fix (2026-08-09) — update hatası hiçbir
                    // yüzeyde görünmüyordu; guard grameriyle satır-içi göster.
                    if let err = authVM.updateAuthUserError {
                        AuthGuardLine(.fault, err)
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.bottom, normalizeHeight(8))
                    }
                    CustomButton(
                        title: AppLocale.t("etiket.update"),
                        bgColor: .colorPrimary1,
                        textColor: .colorBackgroundDark
                    ) {
                        // MARK: Update Avatar
                        // İstek uçuştayken ikinci istek yok (StartView deseni).
                        guard !authVM.updateAuthUserLoading else { return }
                        action()
                    }
                    .disabled(authVM.updateAuthUserLoading)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(20))
                }
            }
            .onAppear {
                selectCategory(kind: "animal")
                // Önceki denemenin bayat hatası sheet yeniden açılınca kalmasın.
                authVM.updateAuthUserError = nil
            }
        }
    }

    // Kategori Seçim Mantığı
    private func selectCategory(kind: String) {
        // UI Güncelleme
        animalSelected = (kind == "animal")
        aiSelected = (kind == "ai")
        humanSelected = (kind == "human")

        // Veriyi Çek
        avatarVM.loadAvatars(kind: kind)
    }
}

#Preview {
    @Previewable @State var show = true
    @Previewable @State var avatarUrl: String = ""
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        AvatarUpdateView(selectedAvatarUrl: $avatarUrl)
    }
    .environmentObject(AvatarViewModel())
    .environmentObject(UserViewModel())
    .environmentObject(AuthViewModel())
}
