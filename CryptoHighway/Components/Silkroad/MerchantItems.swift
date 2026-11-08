//
//  MerchantItems.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import SwiftUI

struct MerchantItems: View {
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    var games: [GameModel]
    @Binding var selectedSearchIndex: Int
    @Binding var searchText: String
    @Binding var sort: String
    @Binding var selectedItem: StoreItem?
    var ownerItem: Bool = false
    /// E-07 — boş pazarın İLERLETEN yolu: oyuncu envanterinden İLAN VERİR
    /// (pazarı canlandıran eylem "yenile" değil "arz"). Sahibi
    /// TerminalCaravanView geçirir; nil ise eski yenile davranışı kalır.
    var onListTap: (() -> Void)? = nil

    /// X60b — ZIPLAMA ONARIMI (ölçüldü, tahmin değil): TerminalCaravanView pazarı 8 sn'de bir sessizce tazeler
    /// (`refreshTimer` → `loadFirstPage(forceRefresh:)`). Pazar boşken her tazelemede boş sahne (~126 pt) yerini
    /// kısa ProgressView'a bırakıp geri geliyordu: SE'de kaydırıcının içerik yüksekliği 969 ↔ 1095 arasında
    /// 8 sn'de bir zıpladı (`[X60OLCU]` konsol ölçümü, ofset sabit 501). Halka artık yalnız İLK yüklemede ve oyuncunun
    /// kendi filtre/arama değişikliğinde çıkar; arka plan tazelemesinde son bilinen hâl yerinde kalır.
    @State private var sonHalCizildi = false

    var body: some View {
        // Outer ScrollView yok — parent (NewTerminalView veya legacy
        // TerminalCaravanView) zaten kendi scroll context'ini sağlıyor.
        // İç ScrollView gesture conflict + virtualization bozulmasına yol açıyordu.
        Group {
            if storeItemsVM.isLoadingFirstPage && storeItemsVM.items.isEmpty && !sonHalCizildi {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(48))
            } else if let error = storeItemsVM.itemsError,
                storeItemsVM.items.isEmpty
            {
                // Authenticity D1 (yasa 2,3,5) — stilsiz default text-button Retry
                // yerine QuantumForgeView emptyState iskeleti (ikon + başlık +
                // açıklama + LFAPressStyle'lı RDL aksiyon).
                marketStateView(
                    icon: "antenna.radiowaves.left.and.right",
                    title: AppLocale.t("empty.market.signalLost.title"),
                    message: error,
                    actionLabel: AppLocale.t("empty.market.cta.retry"),
                    action: { updateFilterAndLoad(force: true) }
                )
            } else if storeItemsVM.items.isEmpty {
                // Authenticity D1 (yasa 2,3,5) — tek satır soluk 'No Items Found'
                // yerine dünya-anlatılı, dürüst boş-pazar sahnesi (QuantumForge
                // emptyState kalıbı): ikon + başlık + neden + RDL aksiyon.
                marketStateView(
                    icon: "shippingbox.fill",
                    // E-07 — filtreli boşluk KENDİ başlığını alır: "restokta"
                    // demek filtre eşleşmezliğini gizliyordu (yanlış sebep).
                    title: hasActiveFilters
                        ? AppLocale.t("empty.market.title.filtered")
                        : AppLocale.t("empty.market.title"),
                    message: hasActiveFilters
                        ? AppLocale.t("empty.market.body.filtered")
                        : AppLocale.t("empty.market.body"),
                    actionLabel: hasActiveFilters
                        ? AppLocale.t("empty.market.cta.clearFilters")
                        : (onListTap != nil
                            ? AppLocale.t("empty.market.cta.list")
                            : AppLocale.t("empty.market.cta.refresh")),
                    action: {
                        if hasActiveFilters {
                            searchText = ""
                            sort = ""
                            selectedSearchIndex = 0
                            updateFilterAndLoad(force: true)
                        } else if let onListTap {
                            onListTap()
                        } else {
                            updateFilterAndLoad(force: true)
                        }
                    }
                )
            } else {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.items) { item in
                        Button {
                            HapticManager.fire(.soft)
                            selectedItem = item
                        } label: {
                            ItemView(
                                item: item,
                                ownerItem: FirebaseAuthService.shared
                                    .currentUser?.uid == item.sellerId
                            )
                        }
                        .buttonStyle(LFAPressStyle())
                        .onAppear {
                            DispatchQueue.main.async {
                                if item.id
                                    == storeItemsVM.items.suffix(5).first?.id
                                {
                                    storeItemsVM.loadMore()
                                }
                            }
                        }
                    }

                    // Load More Indicator
                    if storeItemsVM.isLoadingMore {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text(AppLocale.t("market.loadingMore"))
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    }
                }
                .padding(.top, normalizeHeight(16))
            }
        }
        .onAppear {
            DispatchQueue.main.async {
                updateFilterAndLoad()
            }
        }
        // İŞLEV #8 — arama debounce: her tuş vuruşu network isteği atmaz;
        // .task(id:) yeni vuruşta öncekini otomatik iptal eder. Boş metin
        // (temizleme) beklemeden akar; VM imzaları aynen.
        .task(id: searchText) {
            let newValue = searchText
            if !newValue.isEmpty {
                try? await Task.sleep(nanoseconds: 350_000_000)
                if Task.isCancelled { return }
            }
            let normalized = newValue.isEmpty ? nil : newValue
            guard storeItemsVM.searchText != normalized else { return }
            storeItemsVM.searchText = normalized
            sonHalCizildi = false   // X60b: oyuncunun araması
            storeItemsVM.refresh()
        }
        .onChange(of: sort) { _, newValue in
            storeItemsVM.sort = newValue.isEmpty ? nil : newValue
            sonHalCizildi = false   // X60b: oyuncunun sıralaması
            storeItemsVM.refresh()
        }
        .onChange(of: selectedSearchIndex) { _, _ in
            updateFilterAndLoad()
        }
        .onChange(of: games.count) { _, _ in
            if selectedSearchIndex > 0 {
                updateFilterAndLoad()
            }
        }
        // X60b: ilk yükleme (ya da oyuncunun değişikliği) bitince son hâl çizildi sayılır.
        .onChange(of: storeItemsVM.isLoadingFirstPage) { _, yukleniyor in
            if !yukleniyor { sonHalCizildi = true }
        }
    }

    // Authenticity D1 (yasa 2) — aktif filtre var mı? (boş-pazar copy'si ve
    // aksiyonu buna göre dürüstçe ayrışır: filtre sıfırla vs. tazele)
    private var hasActiveFilters: Bool {
        !searchText.isEmpty || selectedSearchIndex != 0 || !sort.isEmpty
    }

    // Authenticity D1 (yasa 2,3,5) — QuantumForgeView emptyState kalıbının
    // Merchant Zone uyarlaması: ikon (kervan amber'i) + başlık + açıklama +
    // LFAPressStyle'lı aksiyon. Hata ve boş-pazar aynı iskeleti paylaşır.
    private func marketStateView(
        icon: String,
        title: String,
        message: String,
        actionLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: normalizeHeight(16)) {
            Spacer().frame(height: normalizeHeight(28))

            Image(systemName: icon)
                .font(.system(size: normalize(40)))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandAmber, Color.brandGold],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text(title)
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(message)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))

            Button {
                hapticFeedback()
                action()
            } label: {
                Text(actionLabel)
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .skHarfAraligi(1.5)
                    .foregroundStyle(Color.inkOnGold)
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.brandAmber, Color.brandGold],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .skTekSatir()
            }
            .buttonStyle(LFAPressStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.top, normalizeHeight(12))
    }

    private func updateFilterAndLoad(force: Bool = false) {
        sonHalCizildi = false   // X60b: oyuncunun kendi değişikliği — yükleme halkası dürüstçe görünür
        storeItemsVM.searchText = searchText.isEmpty ? nil : searchText
        storeItemsVM.sort = sort.isEmpty ? nil : sort

        // GAME ID BELİRLEME MANTIĞI
        // Index 0 -> "All" -> gameId = nil
        // Index 1 -> games[0]
        if selectedSearchIndex == 0 {
            storeItemsVM.gameId = nil
        } else if selectedSearchIndex - 1 < games.count {
            storeItemsVM.gameId = games[selectedSearchIndex - 1].id
        } else {
            storeItemsVM.gameId = nil
        }

        if force {
            storeItemsVM.refresh()
        } else {
            storeItemsVM.loadFirstPage()
        }
    }
}
