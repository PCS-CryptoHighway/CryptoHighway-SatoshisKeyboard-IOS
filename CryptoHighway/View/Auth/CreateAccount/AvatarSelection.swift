// AvatarSelection.swift
import SwiftUI

struct AvatarSelection: View {
    // ViewModel'i Environment'tan alıyoruz (StoryPages'de inject etmiştik)
    @EnvironmentObject var router: AuthFlowRouter

    @StateObject private var authVM = AuthViewModel()
    @StateObject private var avatarVM = AvatarViewModel()

    // Seçili resmin URL'sini tutuyoruz artık
    @State private var selectedAvatarUrl: String = ""
    @State private var avatarTypeSelection: Int = 0

    // UI Durumları
    @State private var animalSelected = true
    @State private var humanSelected = false
    @State private var aiSelected = false

    @FocusState private var isFocused: Bool

    var body: some View {
        //
        ZStack(alignment: .top) {
            ThresholdBackdrop()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Pick an avatar") {
                        router.pop()
                    }
                    Spacer()

                    // D-12 — "Skip" bugün router.pop() yapıyordu: "atla" diyen
                    // buton kullanıcıyı BİR ÖNCEKİ ekrana atıyordu, avatarsız
                    // ilerlemek İMKÂNSIZDI. Artık gerçekten ilerler.
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        // Boş = uygulamanın kanonik "avatar yok" sentinel'i
                        // (Avatar.swift:21-23 → isValidUrl false → human_1
                        // fallback). StartView de artık bunu deterministik
                        // çiziyor (DENETİM FIX 4).
                        router.selectedAvatarUrl = ""
                        router.pushStart()
                    } label: {
                        // Çıkış değil erteleme — alttaki "You can change your
                        // avatar anytime." ile aynı sözü söyler.
                        Text(LocalizedStringKey("Later"))
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                }

                ThresholdEyebrow(.face)
                    .padding(.top, normalizeHeight(12))

                // Seçili Büyük Profil Resmi
                ZStack {
                    Circle()
                        .fill(Color.colorSurfaceDark)
                        .frame(
                            width: normalizeWidth(120),
                            height: normalizeWidth(120)
                        )

                    if !selectedAvatarUrl.isEmpty {
                        AsyncImage(url: URL(string: selectedAvatarUrl)) {
                            image in
                            image.resizable().scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(
                            width: normalizeWidth(120),
                            height: normalizeWidth(120)
                        )
                        .clipShape(Circle())
                    } else {
                        // Varsayılan boş ikon
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            // D-10 · sistem grisi değil tema yüzeyi (yüksek-kontrast sistem görünümü gitti)
                            .foregroundStyle(Color.colorSurfaceDark3)
                            .frame(
                                width: normalizeWidth(120),
                                height: normalizeWidth(120)
                            )
                    }
                }
                .padding(.top, normalizeHeight(8))

                Text(router.createName)
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(16))

                Text("@\(router.createUsername.replacingOccurrences(of: "@", with: ""))")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))

                // KATEGORİ SEÇİMİ
                HStack(spacing: normalizeWidth(12)) {
                    RoundedSegmentedPicker(
                        selection: $avatarTypeSelection,
                        items: ["Robotic", "Human", "Animal"]
                    )
                }
                .padding(.top, normalizeHeight(40))
                .onChange(of: avatarTypeSelection) { _, newValue in
                    switch newValue {
                    case 0:
                        selectCategory(kind: "ai")
                    case 1:
                        selectCategory(kind: "human")
                    case 2:
                        selectCategory(kind: "animal")
                    default:
                        break
                    }
                }

                // GRID VIEW (API Data ile)
                if avatarVM.isLoading {
                    VStack(spacing: normalizeHeight(8)) {
                        ProgressView().tint(.brandCyan)
                        Text(AppLocale.t("auth.avatar.summoning"))
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandCyan.opacity(0.7))
                            .tracking(2)
                    }
                    .padding(.top, normalizeHeight(48))
                } else if let fault = avatarVM.errorMessage {
                    // SESSİZ EKRAN (2026-08-05): avatar listesi çekilemediğinde
                    // `avatarVM.errorMessage` doluyordu ama bu dosyada hiç
                    // okunmuyordu — kullanıcı BOŞ bir grid görüyor, sebebini
                    // bilmiyor, tekrar deneme yolu da yok. Kayıt hunisinin
                    // sondan bir önceki adımı buydu.
                    VStack(spacing: normalizeHeight(12)) {
                        AuthGuardLine(.fault, fault)
                        CustomButton(
                            title: "Try again",
                            bgColor: .brandTunes500,
                            textColor: .brandTunes950
                        ) {
                            reloadCurrentCategory()
                        }
                    }
                    .padding(.top, normalizeHeight(40))
                } else if avatarVM.avatars.isEmpty {
                    VStack(spacing: normalizeHeight(12)) {
                        AuthGuardLine(
                            .guidance,
                            "No faces in this set. Try another set, or continue with Later."
                        )
                    }
                    .padding(.top, normalizeHeight(40))
                } else {
                    ScrollView {
                        ImageGridView(
                            avatars: avatarVM.avatars,
                            selectedAvatarUrl: $selectedAvatarUrl
                        )
                        .padding(.top, normalizeHeight(20))
                    }
                }
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
            .safeAreaInset(
                edge: .bottom,
                content: {
                    VStack {
                        // D-13 — iki uç netleşir: seç → onayla, seçme → Later.
                        // 15.2 · devre dışı etiket DURUMU söyler ("Bir avatar seç"),
                        // görünümü CustomButton kanonu çizer (renk/opaklık icat edilmez).
                        CustomButton(
                            title: AppLocale.t(selectedAvatarUrl.isEmpty ? "auth.chooseAvatar.pick" : "auth.chooseAvatar"),
                            bgColor: .brand,
                            textColor: .brandTunes950
                        ) {
                            guard !selectedAvatarUrl.isEmpty else { return }
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            router.selectedAvatarUrl = selectedAvatarUrl
                            router.pushStart()
                        }
                        .padding(.top, normalizeHeight(16))
                        .disabled(selectedAvatarUrl.isEmpty || authVM.isLoading)

                        Text(
                            "You can change your avatar anytime."
                        )
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .padding(.top, normalizeHeight(16))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .overlay(alignment: .top) {
                        Rectangle()
                            .frame(height: 1)
                            .foregroundStyle(.colorTextDark.opacity(0.1))
                    }
                    .background(.colorTabBar)
                }
            )
            .onAppear {
                // BUG FIX: segmented picker default'u index 0 = "Robotik" iken
                // burada "animal" yükleniyordu → Robotik sekmesinde HAYVAN avatarları
                // görünüyordu. Default sekme (Robotik) ile eşleş: "ai".
                selectCategory(kind: "ai")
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

    /// Hata bandındaki "Try again" — o an açık olan sekmeyi yeniden çeker.
    private func reloadCurrentCategory() {
        switch avatarTypeSelection {
        case 1: selectCategory(kind: "human")
        case 2: selectCategory(kind: "animal")
        default: selectCategory(kind: "ai")
        }
    }
}

#Preview {
    AvatarSelection()
        .environmentObject(AuthFlowRouter())
}
