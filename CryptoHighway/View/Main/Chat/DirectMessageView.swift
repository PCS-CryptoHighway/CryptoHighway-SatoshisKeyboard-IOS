//
//  DirectMessageView.swift
//  CryptoHighway
//
//  1:1 MESAJLAŞMA (DM) — M2c yüzeyi (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// The Reader'ın listesindeki KAPANMAMIŞ kalem: *"mesajlaşma dünya chati vs"*.
// Dünya chati indi; bu 1:1 olanı.
//
// 🔴 MODERASYON BURADA DA VAR OLMA KOŞULU (App Store 1.2 · UGC): filtre +
// rapor + engelleme ÜÇÜ BİRDEN, ve içeriğin GÖRÜLDÜĞÜ yerde. Dünya chati'nin
// kalıbı aynen taşınır — ikinci bir moderasyon dili doğmaz.
//
// ⚠ DM'de ENGELLEME SOHBETİ KAPATIR: dünya sohbetinde engellenen kişinin
// mesajları akıştan düşer ve ekranda kalan başka içerik vardır. Burada başka
// içerik YOKTUR — geçmişi ekranda bırakmak "hâlâ konuşuyoruz" izlenimi
// verirdi. Engelleyen kişi geri gönderilir.
//
// ⚠ KANAL ANAHTARI SUNUCUDAN ÖĞRENİLİR, hesaplanmaz (bkz. ViewModel).
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct DirectMessageView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var vm: DirectMessageViewModel
    @FocusState private var yaziyor: Bool

    @State private var secilenMesaj: ChatMessage?

    init(peerId: String, peerUsername: String) {
        _vm = StateObject(wrappedValue: DirectMessageViewModel(
            peerId: peerId, peerUsername: peerUsername
        ))
    }

    private var benimId: String { authVM.user?.id ?? "" }

    /// Boş durum — dört-parça yasası: glif → başlık → SEBEP → İLERLETEN buton.
    private var emptyState: some View {
        EmptyListView(
            title: AppLocale.t("dm.empty"),
            subtitle: AppLocale.t("dm.empty.reason"),
            actionTitle: AppLocale.t("dm.empty.cta"),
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

                // KİMİNLE konuşulduğu her zaman görünür — yanlış sohbete
                // yazmak sessiz bir hatadır.
                Text(verbatim: "@\(vm.peerUsername)")
                    .rdlYazi(.kartBasligi)
                    .foregroundStyle(Color.rdlMetin)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(8))

                Text(AppLocale.t("chat.moderation.note"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(6))

                if vm.kanalAnahtari == nil {
                    // ⚠ DÜRÜST BEKLEME: anahtar sunucudan gelene kadar hiçbir
                    // mesaj kabul edilmez. Sessizce boş göstermek "kimse yazmamış"
                    // derdi — oysa daha BAĞLANMADIK.
                    Text(AppLocale.t("dm.connecting"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSolukIkincil)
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
                                    mesajSatiri(m).id(m.id)
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(12))
                        }
                        .onChange(of: vm.messages.count) { _, _ in
                            if let son = vm.messages.last {
                                // ⚠ SÜRE İCAT EDİLMEZ — sözlükte var.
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
        .onChange(of: vm.kanalAnahtari) { _, yeni in
            // ⚠ GELEN KUTUSUNA "bu sohbet AÇIK" denir: aksi hâlde rozet,
            // oyuncunun O AN OKUDUĞU mesaj için yanardı.
            // Anahtar SUNUCUDAN geldiği için ancak burada bilinir.
            DmInboxViewModel.shared.sohbetAcildi(channel: yeni)
        }
        .onDisappear {
            vm.ayril()
            DmInboxViewModel.shared.sohbetAcildi(channel: nil)
            // Okundu imi sunucuya da yazılır — ekrandan çıkarken sayaç
            // gerçekten sıfırlanmış olmalı.
            DmInboxViewModel.shared.markRead(peerId: vm.peerId)
        }
        .sheet(item: $secilenMesaj) { m in
            moderasyonSayfasi(m)
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(300))])
        }
        .pageTitle(AppLocale.t("page.dm"))
    }

    private func mesajSatiri(_ m: ChatMessage) -> some View {
        let benim = m.senderId == benimId
        return VStack(alignment: benim ? .trailing : .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: benim ? AppLocale.t("dm.you") : vm.peerUsername)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSolukIkincil)
            // ⚠ `verbatim:` — oyuncu metni ÇEVİRİ ANAHTARI DEĞİLDİR.
            Text(verbatim: m.body)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: benim ? .trailing : .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            guard !benim else { return }
            hapticFeedback()
            secilenMesaj = m
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    private var yazmaSeridi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if let hata = vm.gonderimHatasi {
                Text(hata)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlZararCH)
            }
            if let sonuc = vm.moderasyonSonucu {
                Text(sonuc)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlAmberCH)
            }

            // X276 (EN-TURU S-5): SEND = SK·AI gönder tuşu rolü (`SKAksiyonTusu` birincil · `rdlVeri` · 44 pt),
            // alan kutusu `SKAjanPaneli.girdiSatiri` ile aynı. Dünya sohbeti (`WorldChatYazmaSeridi`) de böyle.
            HStack(spacing: normalize(8)) {
                HStack(spacing: 0) {
                    TextField(AppLocale.t("chat.placeholder"), text: $vm.taslak, axis: .vertical)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlMetin)
                        .focused($yaziyor)
                        .lineLimit(1...3)
                        .onChange(of: vm.taslak) { _, yeni in
                            if yeni.count > DirectMessageViewModel.azamiUzunluk {
                                vm.taslak = String(yeni.prefix(DirectMessageViewModel.azamiUzunluk))
                            }
                        }
                }
                .padding(.horizontal, normalize(8))
                .padding(.vertical, normalizeHeight(8))
                .frame(minHeight: 44)
                .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
                SKAksiyonTusu(etiket: AppLocale.t("chat.send"), renk: .rdlVeri,
                              bicim: .birincil, boy: .esnek(asgariYukseklik: 44),
                              acik: !vm.taslak.trimmingCharacters(in: .whitespaces).isEmpty && vm.kanalAnahtari != nil) {
                    vm.gonder()
                }
                .fixedSize(horizontal: true, vertical: false)
            }

            // ⚠ SESSİZ KAPI OLMAZ: buton kapalıysa oyuncu NEDEN kapalı
            // olduğunu okumalı (`olu_tap_guard`).
            if vm.kanalAnahtari == nil {
                Text(AppLocale.t("dm.connecting"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
    }

    private func moderasyonSayfasi(_ m: ChatMessage) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(verbatim: m.body)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)

            CustomButton(
                title: AppLocale.t("chat.action.report"),
                bgColor: .rdlGirdi,
                textColor: Color.rdlAmberCH,
                action: {
                    vm.raporla(messageId: m.id, reason: AppLocale.t("chat.report.reason"))
                    secilenMesaj = nil
                }
            )

            CustomButton(
                title: AppLocale.t("chat.action.block"),
                bgColor: .rdlGirdi,
                textColor: Color.brandRed,
                action: {
                    secilenMesaj = nil
                    // ⚠ ENGELLEME SOHBETİ KAPATIR — ekranda kalan geçmiş
                    // "hâlâ konuşuyoruz" izlenimi verirdi.
                    vm.engelle { router.pop() }
                }
            )

            Text(AppLocale.t("chat.moderation.note"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(20))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.rdlDerinlik)   // M1-E: derinlik rolü
    }
}
