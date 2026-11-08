//
//  SKSohbetPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · FUN CHAT · GLOBAL (M1-D I-d)
//
//  ═══ NE (M0 `after-tall.png` sohbet kesiti · mimari notu §2) ══════════════
//  "FUN CHAT · GLOBAL" · "● N online" (soketin GERÇEK sayısı, üst çubukla
//  aynı kaynak) · mevcut CH dünya sohbeti GÖMÜLÜ: aynı `ChatViewModel`,
//  aynı satır, aynı yazma şeridi, aynı rapor/engelle sayfası
//  (`WorldChatParcalari`). Tepkiler M3. Ranked'de bu panel yoktur (sessiz).
//
//  ═══ MODERASYON BURADA DA ÜÇÜ BİRDEN ══════════════════════════════════════
//  Satıra dokun → rapor + engelle. Not `chat.moderation.note` görünür.
//  Kural sunucuda; istemci yalnız aracı sunar.
//
//  Kutu yüksekliği sabit (8 satırlık şerit); içerik kayar, alta çıpalı.
//  Uzun sohbet için "Open chat" tam ekranı açar (`WorldChatView`).
//

import SwiftUI

struct SKSohbetPaneli: View {
    @StateObject private var vm = ChatViewModel()
    @ObservedObject private var bar = SKUstBarDeposu.ortak
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var router: MainFlowRouter
    @FocusState private var yaziyor: Bool
    @State private var secilenMesaj: ChatMessage?

    private var benimId: String { authVM.user?.id ?? "" }
    /// Kutu yüksekliği — sekiz satırlık mesaj şeridi (taslak `max-h-64`).
    private var kutuYuksekligi: CGFloat { normalize(256) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.sohbet.baslik", value: "FUN CHAT · GLOBAL"))
                Spacer(minLength: 0)
                canlilik
                Button {
                    hapticFeedback(style: .light)
                    router.pushWorldChat()
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(width: 44, height: RDLOlcu.bilgiCapi)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(AppLocale.t("sk.terminal.sohbet.ac", value: "Open chat")))
            }
            // Moderasyon notu HER ZAMAN görünür (App Store 1.2) — paragraf, tek satır değil.
            Text(AppLocale.t("chat.moderation.note"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
            if vm.messages.isEmpty {
                SKYuzeyDurumu(metin: AppLocale.t("chat.empty"))
                    .frame(height: normalize(44))
            } else {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(alignment: .leading, spacing: normalize(8)) {
                            ForEach(vm.messages) { m in
                                WorldChatMesajSatiri(mesaj: m, benimId: benimId) { secilenMesaj = $0 }
                                    .id(m.id)
                            }
                        }
                    }
                    .defaultScrollAnchor(.bottom)
                    .frame(height: kutuYuksekligi)
                    .onChange(of: vm.messages.count) { _, _ in
                        if let son = vm.messages.last {
                            withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                                proxy.scrollTo(son.id, anchor: .bottom)
                            }
                        }
                    }
                }
            }
            WorldChatYazmaSeridi(vm: vm, yaziyor: $yaziyor)
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .onAppear { vm.baglan() }
        .onDisappear { vm.ayril() }
        .sheet(item: $secilenMesaj) { m in
            WorldChatModerasyonSayfasi(vm: vm, mesaj: m) { secilenMesaj = nil }
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(300))])
        }
    }

    /// "● N online" — üst çubuğun üç dürüst hâli: sayı · LINKING · RECONNECTING.
    private var canlilik: some View {
        HStack(spacing: normalize(4)) {
            Circle().fill(bar.ozet.bagli ? Color.rdlVeri : Color.rdlAmber)
                .frame(width: normalize(6), height: normalize(6))
            Text(verbatim: bar.ozet.bagli
                 ? (bar.ozet.cevrimici > 0 ? String(format: AppLocale.t("activity.live.online"), bar.ozet.cevrimici)
                                            : AppLocale.t("activity.live.linking"))
                 : (bar.ozet.devredildi ? AppLocale.t("activity.live.elsewhere") : AppLocale.t("activity.live.reconnecting")))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }
}
