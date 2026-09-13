//
//  WorldChatView.swift
//  CryptoHighway
//
//  DÜNYA SOHBETİ — M2 yüzeyi (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 MODERASYON BU EKRANIN SÜSÜ DEĞİL, VAR OLMA KOŞULU.
//
// App Store 1.2 (UGC): filtre + rapor + engelleme ÜÇÜ BİRDEN. Biri eksikse
// özellik reddedilir. Filtre sunucuda; rapor ve engelleme HER MESAJIN
// yanında, iki dokunuş ötede. "Ayarlarda bir yerde" olması yetmez — App
// Review'ın aradığı şey, içeriğin GÖRÜLDÜĞÜ yerde bir yol olması.
//
// ⚠ Ve kural oyuncuya da SÖYLENİR (`chat.moderation.note`): görünmeyen bir
// koruma, olmayan bir korumadır.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct WorldChatView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var vm = ChatViewModel()
    @FocusState private var yaziyor: Bool

    /// Rapor/engelle sayfası açık olan mesaj.
    @State private var secilenMesaj: ChatMessage?

    private var benimId: String { authVM.user?.id ?? "" }

    private var emptyState: some View {
        EmptyListView(
            title: AppLocale.t("chat.empty"),
            subtitle: AppLocale.t("chat.empty.reason"),
            actionTitle: AppLocale.t("chat.empty.cta"),
            action: { yaziyor = true }
        )
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(
                worn: IdentitySet(
                    rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
                )
            )

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // ⚠ MODERASYON NOTU HER ZAMAN GÖRÜNÜR — görünmeyen koruma yok.
                Text(AppLocale.t("chat.moderation.note"))
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))

                if !vm.bagli {
                    // DÜRÜST BAĞLANTI HÂLİ: sayı uydurulmaz, durum söylenir.
                    Text(AppLocale.t("chat.offline"))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .padding(.top, normalizeHeight(6))
                }

                if vm.messages.isEmpty {
                    emptyState
                        .padding(.top, normalizeHeight(24))
                    Spacer()
                } else {
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {
                                ForEach(vm.messages) { m in
                                    mesajSatiri(m)
                                        .id(m.id)
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(12))
                        }
                        // 🔴 SOHBET ALTTAN BAŞLAR (2026-09-13,
                        //    `karne/probe/chat.png`). Üç mesajlık sohbette
                        //    satırlar tepeye yapışıyor ve yazma şeridiyle
                        //    aralarında YARIM EKRAN boşluk kalıyordu; ekran
                        //    "bozuk" okunuyordu.
                        //
                        //    ⚠ KURAL BU DOSYADA ZATEN YAZILIYDI — hemen
                        //      aşağıdaki `onChange` yorumu "sohbetin doğal
                        //      yönü" diyor. Ama `scrollTo`, içerik ekrandan
                        //      KISAYKEN kaydıracak bir şey bulamaz: kural
                        //      yalnız uzun sohbette uygulanıyordu. Açılış
                        //      hizası ayrı bir karardır ve ayrıca yazılır.
                        .defaultScrollAnchor(.bottom)
                        .onChange(of: vm.messages.count) { _, _ in
                            // Yeni mesaj gelince en alta — sohbetin doğal yönü.
                            if let son = vm.messages.last {
                                // ⚠ SÜRE İCAT EDİLMEZ (`rdl_benimseme_guard`).
                                // Elle yazdığım 0.22 zaten sözlükte VARDI:
                                // `RDLMotion.reveal`. Tek yerden ayarlanamayan
                                // arayüz, tek yerden İYİLEŞTİRİLEMEZ.
                                withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                                    proxy.scrollTo(son.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                }

                yazmaSeridi
            }
        }
        .onAppear { vm.baglan() }
        .onDisappear { vm.ayril() }
        .sheet(item: $secilenMesaj) { m in
            moderasyonSayfasi(m)
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(300))])
        }
        .pageTitle(AppLocale.t("page.chat"))
    }

    private func mesajSatiri(_ m: ChatMessage) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // ⚠ Ad SUNUCUDAN gelir; gelmiyorsa kimliğin ilk 8 hanesi.
            // Uydurma takma ad ÜRETİLMEZ — olmayan bir kişi gösterirdi.
            Text(verbatim: m.senderId == benimId ? "•" : m.displayName)
                .font(.inter(normalize(9), weight: .semibold))
                .foregroundStyle(.colorTextMutedDark2)
            // ⚠ `verbatim:` — oyuncu metni ÇEVİRİ ANAHTARI DEĞİLDİR.
            Text(verbatim: m.body)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            // Kendi mesajını raporlamak/engellemek anlamsız — sunucu da reddeder.
            guard m.senderId != benimId else { return }
            hapticFeedback()
            secilenMesaj = m
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    private var yazmaSeridi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if let hata = vm.gonderimHatasi {
                Text(hata)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorError)
            }
            if let sonuc = vm.moderasyonSonucu {
                Text(sonuc)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorPrimary2)
            }

            HStack(spacing: normalizeWidth(8)) {
                TextField(AppLocale.t("chat.placeholder"), text: $vm.taslak, axis: .vertical)
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                    .focused($yaziyor)
                    .lineLimit(1...3)
                    .onChange(of: vm.taslak) { _, yeni in
                        // Sunucu sınırı 300 — oyuncu 301. karakteri yazıp
                        // GÖNDERDİKTEN sonra öğrenmemeli. Kural yine sunucuda.
                        if yeni.count > ChatViewModel.azamiUzunluk {
                            vm.taslak = String(yeni.prefix(ChatViewModel.azamiUzunluk))
                        }
                    }

                Button {
                    hapticFeedback()
                    vm.gonder()
                } label: {
                    Text(AppLocale.t("chat.send"))
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(
                            vm.taslak.trimmingCharacters(in: .whitespaces).isEmpty
                                ? .colorTextMutedDark2 : .colorPrimary2
                        )
                }
                .buttonStyle(LFAPressStyle())
                .disabled(vm.taslak.trimmingCharacters(in: .whitespaces).isEmpty || !vm.bagli)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(10))
            .background(
                RoundedRectangle(cornerRadius: normalizeWidth(8))
                    .fill(Color.colorSurfaceDark)
            )
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
    }

    private func moderasyonSayfasi(_ m: ChatMessage) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(verbatim: m.body)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)

            CustomButton(
                title: AppLocale.t("chat.action.report"),
                bgColor: .colorSurfaceDark,
                textColor: .colorPrimary2,
                action: {
                    vm.raporla(messageId: m.id, reason: AppLocale.t("chat.report.reason"))
                    secilenMesaj = nil
                }
            )

            CustomButton(
                title: AppLocale.t("chat.action.block"),
                bgColor: .colorSurfaceDark,
                textColor: Color.brandRed,
                action: {
                    vm.engelle(userId: m.senderId)
                    secilenMesaj = nil
                }
            )

            Text(AppLocale.t("chat.moderation.note"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(20))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.colorTabBar)
    }
}
