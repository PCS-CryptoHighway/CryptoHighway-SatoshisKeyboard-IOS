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
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))

                // Çevrimdışı satırı yazma şeridinde (`WorldChatYazmaSeridi`): gönder
                // tuşunun yanında, kapalı olmasının nedeni olarak.

                if vm.messages.isEmpty {
                    emptyState
                        .padding(.top, normalizeHeight(24))
                    Spacer()
                } else {
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {
                                ForEach(vm.messages) { m in
                                    WorldChatMesajSatiri(mesaj: m, benimId: benimId) { secilenMesaj = $0 }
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

                WorldChatYazmaSeridi(vm: vm, yaziyor: $yaziyor)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(12))
            }
        }
        .onAppear { vm.baglan() }
        .onDisappear { vm.ayril() }
        .sheet(item: $secilenMesaj) { m in
            WorldChatModerasyonSayfasi(vm: vm, mesaj: m) { secilenMesaj = nil }
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(300))])
        }
        .pageTitle(AppLocale.t("page.chat"))
    }

    // Mesaj satırı · yazma şeridi · moderasyon sayfası → `WorldChatParcalari.swift`
    // (SK terminalinin FUN CHAT paneliyle paylaşılır; moderasyon üçlüsü tek yerde).
}
