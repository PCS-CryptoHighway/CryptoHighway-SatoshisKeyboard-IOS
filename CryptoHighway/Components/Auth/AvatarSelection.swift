// AvatarSelection.swift
import SwiftUI

struct AvatarSelection: View {
    // ViewModel'i Environment'tan alıyoruz (StoryPages'de inject etmiştik)
    @EnvironmentObject var avatarVM: AvatarViewModel

    // Seçili resmin URL'sini tutuyoruz artık
    @Binding var selectedAvatarUrl: String

    // UI Durumları
    @State private var animalSelected = true
    @State private var humanSelected = false
    @State private var aiSelected = false

    @Binding var username: String
    @FocusState private var isFocused: Bool
    @Binding var firstUserName: String

    var body: some View {
        //
        VStack {  // Ana yapıyı VStack içine aldım scroolview vb gerekirse diye
            HStack {
                Text("choose an avatar*")
                    .font(.dmSans(normalize(16), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                Spacer()
            }
            .padding(.top, normalizeHeight(16))

            // Seçili Büyük Profil Resmi
            ZStack {
                Circle()
                    .fill(Color.colorSurfaceDark)
                    .frame(
                        width: normalizeWidth(120),
                        height: normalizeWidth(120)
                    )

                if !selectedAvatarUrl.isEmpty {
                    AsyncImage(url: URL(string: selectedAvatarUrl)) { image in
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
                        .foregroundStyle(.gray)
                        .frame(
                            width: normalizeWidth(120),
                            height: normalizeWidth(120)
                        )
                }
            }
            .padding(.top, normalizeHeight(8))

            // Kullanıcı Adı Alanı (Değişmedi)
            HStack {
                TextField(
                    "",
                    text: $username,
                    prompt: Text(firstUserName).font(
                        .dmSans(normalize(16), weight: .bold)
                    ).foregroundStyle(.colorTextDark)
                )
                .font(.dmSans(normalize(16), weight: .bold))
                .frame(width: normalizeWidth(172))
                .foregroundStyle(.colorTextDark)
                .autocapitalization(.none)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .accentColor(.colorPrimary1)
                .focused($isFocused)

                Button {
                    isFocused.toggle()
                } label: {
                    Image("PencilSimpleLine")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                        .foregroundStyle(.colorTextDark)
                }
            }
            .onChange(of: username) { _, newValue in
                let trimmed = String(newValue.prefix(20))
                let filtered = trimmed.filter { !$0.isWhitespace }
                if username != filtered {
                    username = filtered
                }
            }
            .padding(.top, normalizeHeight(8))

            // KATEGORİ SEÇİMİ
            HStack(spacing: normalizeWidth(12)) {
                AvatarCategory(name: "Animal", selected: $animalSelected) {
                    selectCategory(kind: "animal")
                }
                AvatarCategory(name: "AI", selected: $aiSelected) {
                    selectCategory(kind: "ai")
                }
                AvatarCategory(name: "Human", selected: $humanSelected) {
                    selectCategory(kind: "human")
                }
            }
            .padding(.top, normalizeHeight(40))

            // GRID VIEW (API Data ile)
            if avatarVM.isLoading {
                ProgressView()
                    .padding(.top, normalizeHeight(50))
            } else {
                ScrollView {
                    ImageGridView(
                        avatars: avatarVM.avatars,
                        selectedAvatarUrl: $selectedAvatarUrl
                    )
                    .padding(.top, normalizeHeight(22))
                }
            }
        }
        .onAppear {
            selectCategory(kind: "animal")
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
