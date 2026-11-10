import SwiftUI

/// EMİRLERİM — "kilitli olan her şey burada".
///
/// ─────────────────────────────────────────────────────────────────────────
/// NUMUNE (motor §6) — EKRAN 2
///   Oyuncu Seviye 4 ile gelir: ürünü de çözümü de bilir, eksik olan KENDİ
///   durumudur. İstenen TEK eylem: bir emri geri çekmek.
///   • kesinlik eşiği ölçüldü **2/10** — emirlerin 91/91'inde `expiresAt`
///     YOK, yani "kendiliğinden çözülür mü?" sorusunun cevabı HAYIR ve
///     hiçbir yerde yazmıyordu. Satır bunu açıkça söyler.
///   • güven eşiği 4/10 — para yüzeyinde geri dönülemezlik korkusu; onay
///     sheet'i ve karşılığın birebir yazılması şart.
///   ⭐ tetikleyici: satırın ✕ düğmesi → onay → bakiye hareketi.
///
/// Kapsam kararı motorundur (§7 karar yükü · §3.1 zincir · §3.3 ürün≠çözüm):
/// BUY ve SELL AYRI ekranlara bölünmez. Oyuncunun sorusu *"teklifim ne
/// oldu"* değil **"param nerede"** — tek zihinsel model.
struct MyOrdersView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var vm = MyOrdersViewModel.shared
    @State private var pendingCancel: MarketOrder?

    var body: some View {
        ZStack {
            DoctrineAtmosphere(
                worn: IdentitySet(
                    rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
                )
            )

            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(12))
                content
                Spacer(minLength: 0)
            }
        }
        .pageTitle(AppLocale.t("orders.mine.title"))
        .onAppear { vm.fetchIfStale() }
        .sheet(item: $pendingCancel) { order in
            AcceptOrRejectSheet(text: onayMetni(order)) {
                pendingCancel = nil
            } mainAction: {
                let id = order.id
                pendingCancel = nil
                vm.cancel(id: id) {
                    vm.load(force: true)
                } onFailure: { message in
                    SFXManager.shared.playEnhanced(ActionSound.error)
                    HapticManager.fire(.error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": AppLocale.t("orders.mine.fault.cancel"),
                            "message": message,
                            "icon": "exclamationmark.triangle.fill",
                            "color": Color.hataMercanHex,
                        ]
                    )
                }
            }
        }
    }

    // MARK: - İçerik

    @ViewBuilder
    private var content: some View {
        if vm.isLoading && vm.orders.isEmpty {
            ProgressView().tint(Color.rdlAmberCH).padding(.top, normalizeHeight(24))

        } else if let err = vm.errorMessage, vm.orders.isEmpty {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlZararCH)
                    .multilineTextAlignment(.center)
                Button(AppLocale.t("common.retry")) { vm.load(force: true) }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · yeniden dene — ikincil
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(Color.rdlKazancCH)
            }
            .padding(.top, normalizeHeight(24))

        } else if vm.openOrders.isEmpty {
            // AN-5 boş durum sözleşmesi: glif → başlık → SEBEP → ilerleten buton.
            EmptyListView(
                title: AppLocale.t("orders.mine.empty.title"),
                subtitle: AppLocale.t("orders.mine.empty.body"),
                actionTitle: AppLocale.t("orders.mine.empty.cta"),
                action: { router.pushTerminalCaravan() }
            )
            .padding(.top, normalizeHeight(24))

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(vm.openOrders) { order in
                        satir(order)
                    }
                }
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }

    private func satir(_ order: MarketOrder) -> some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            ItemIcon(
                itemCode: order.baseItemCode,
                imageUrl: order.baseItemImageUrl ?? "",
                size: normalizeWidth(36)
            )
            .clipShape(Circle())
            .padding(.leading, normalizeWidth(8))

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(order.baseItemName ?? "—")
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(Color.rdlMetin)
                // Emrin KİLİTLEDİĞİ şey — satırın tek cümlelik gerçeği.
                Text(kilitCumlesi(order))
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            Spacer()

            Button {
                // 12.0 · EMİR İPTALİ sessizdi. `.medium`: geri alınamaz
                // bir karar başlatıyor.
                hapticFeedback(style: .medium)
                pendingCancel = order
            } label: {
                Image("rejectButton")
                    .resizable()
                    .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                    // 12.4 · HEDEF ALANI (Apple HIG ≥44pt). Glif 24pt KALIYOR; büyüyen
                    // yalnız DOKUNULABİLİR alan. Bu tuş bir EMRİ İPTAL ediyor —
                    // ıskalanan bir iptal, emri açık bırakır.
                    .frame(width: normalizeWidth(44), height: normalizeHeight(44))
                    .contentShape(Circle())
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · emir iptali — ikonlu ikincil
            .disabled(vm.cancellingId == order.id)
            .opacity(vm.cancellingId == order.id ? 0.4 : 1)
            .accessibilityLabel(Text(AppLocale.t("orders.mine.cancel.a11y")))
            .padding(.trailing, normalizeWidth(8))
        }
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(Color.rdlGirdi)
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Copy

    /// BUY P1X kilitler, SELL item kilitler. Ayrım oyuncuya SÖYLENİR —
    /// "emir" soyut bir kelimedir, "10 P1X tutuluyor" değildir.
    private func kilitCumlesi(_ order: MarketOrder) -> String {
        // dalga-8 (h.34): fiyat P1X/birim → sanal $ (÷100).
        // ⚠ AÇIK (ölçüldü 2026-10-03): sunucu BUY'da `reservedAmount =
        // fiyat × adet` tutar (matching.engine.ts:191) ama uç onu göndermez;
        // bu satır BİRİM fiyatı "tutuluyor" diye basar. İstemci çarpımı
        // uydurmaz (taker dolumu daha ucuza düşebilir) → Server dilimi.
        let miktar = P1XSymbol.dolar(order.price ?? "0", dil: AppLocale.paraDili)
        return order.isBuy
            ? String(format: AppLocale.t("orders.mine.locks.p1x"), miktar)
            : String(format: AppLocale.t("orders.mine.locks.item"), order.remainingQty)
    }

    private func onayMetni(_ order: MarketOrder) -> String {
        order.isBuy
            ? AppLocale.t("orders.mine.confirm.buy")
            : AppLocale.t("orders.mine.confirm.sell")
    }
}
