//
//  BarterSheet.swift
//  CryptoHighway
//
//  TAKAS MASASI — M3 (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 BU YÜZEYİN TEK ZOR İŞİ: "İKİ KİLİT" KURALINI GÖRÜNÜR KILMAK.
//
// Sunucuda masaya HER dokunuş İKİ kilidi birden düşürür. Sebebi takasın
// klasik dolandırıcılığıdır: A değerli kalem gösterir, B onaylar, A teklifi
// değersizle DEĞİŞTİRİR ve takas B'nin görmediği masayla yürür.
//
// Kural sunucuda çivili (mutasyon-kanıtlı). Buradaki iş onu SÖYLEMEK: oyuncu
// tarafını değiştirdiğinde karşı tarafın onayının neden düştüğünü bilmeli.
// Bilmezse kural bir koruma değil, anlaşılmaz bir aksaklık gibi görünür.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct BarterSheet: View {
    let toUserId: String
    let toUsername: String
    let myUserId: String

    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var vm = BarterViewModel()
    @Environment(\.dismiss) private var dismiss

    /// Boş durum — kanonik bileşen, dört-parça yasasına TABİ.
    private var emptyState: some View {
        EmptyListView(
            title: AppLocale.t("barter.sheet.empty"),
            subtitle: AppLocale.t("barter.sheet.reason"),
            actionTitle: AppLocale.t("barter.sheet.empty.cta"),
            action: {
                dismiss()
                router.pushLFA()
            }
        )
    }

    private var benimKilidim: Bool { vm.benimKilidim(myUserId: myUserId) }
    private var rakipKilidi: Bool { vm.rakipKilidi(myUserId: myUserId) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            Text(AppLocale.t("barter.sheet.title"))
                .font(.dmSans(normalize(11), weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(.colorTextMutedDark2)

            Text("@\(toUsername)")
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(.colorTextDark)

            Text(AppLocale.t("barter.sheet.reason"))
                .font(.dmSans(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)

            if vm.isLoading {
                // ⚠ AD-HOC `ProgressView` DEĞİL: `tek_yukleme_dili_guard`
                // haklıydı — her ekranın kendi spinner'ı, oyuna 80 farklı
                // "bekle" dili verir. Kanonik perde kuşanılan doktrinin
                // rengini ve unvanını da taşır.
                ReaderLoadingView(note: AppLocale.t("loading.barter"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(20))
            } else if vm.benimKalemler.isEmpty {
                emptyState
            } else {
                // ── RAKİBİN TARAFI ────────────────────────────────────────
                // ⚠ Kalem ADLARI GÖSTERİLMEZ, yalnız SAYI. Sunucu rakibin
                // `userItemId`lerini veriyor ama adlarını çözmek için ayrı
                // bir sorgu gerekir; uydurmak yerine sayıyı söylemek dürüst.
                HStack {
                    Text(AppLocale.t("barter.sheet.theirs"))
                        .font(.dmSans(normalize(10), weight: .semibold))
                        .tracking(1.0)
                        .foregroundStyle(.colorTextMutedDark2)
                    Spacer()
                    Text(verbatim: String(
                        format: AppLocale.t("barter.sheet.theirs.count"),
                        vm.rakipKalemSayisi(myUserId: myUserId)
                    ))
                    .font(.dmSans(normalize(11), weight: .medium).monospacedDigit())
                    .foregroundStyle(.colorTextMutedDark2)
                }

                // ── SENİN TARAFIN ─────────────────────────────────────────
                Text(AppLocale.t("barter.sheet.yours"))
                    .font(.dmSans(normalize(10), weight: .semibold))
                    .tracking(1.0)
                    .foregroundStyle(.colorTextMutedDark2)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(6)) {
                        ForEach(vm.benimKalemler) { item in
                            Button {
                                hapticFeedback()
                                if vm.secili.contains(item.id) {
                                    vm.secili.remove(item.id)
                                } else {
                                    vm.secili.insert(item.id)
                                }
                            } label: {
                                HStack(spacing: normalizeWidth(8)) {
                                    Text(verbatim: item.displayName)
                                        .font(.dmSans(normalize(13), weight: .medium))
                                        .foregroundStyle(.colorTextDark)
                                    Spacer()
                                    Text("×\(item.availableQuantity)")
                                        .font(.dmSans(normalize(12), weight: .regular).monospacedDigit())
                                        .foregroundStyle(.colorTextMutedDark2)
                                }
                                .padding(.horizontal, normalizeWidth(12))
                                .padding(.vertical, normalizeHeight(10))
                                .background(
                                    RoundedRectangle(cornerRadius: normalizeWidth(8))
                                        .fill(Color.colorSurfaceDark)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: normalizeWidth(8))
                                        .stroke(
                                            vm.secili.contains(item.id)
                                                ? Color.colorPrimary2 : Color.clear,
                                            lineWidth: 1
                                        )
                                )
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                }
                .frame(maxHeight: normalizeHeight(180))

                // 🔴 İKİ KİLİT KURALI — SÖYLENİR, saklanmaz.
                Text(AppLocale.t("barter.sheet.warn.reset"))
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)

                CustomButton(
                    title: vm.isSaving
                        ? AppLocale.t("barter.sheet.saving")
                        : AppLocale.t("barter.sheet.save"),
                    bgColor: .colorSurfaceDark,
                    textColor: vm.secili.isEmpty ? .colorTextMutedDark2 : .colorPrimary2,
                    action: { vm.masayiKaydet() }
                )
                .disabled(vm.secili.isEmpty || vm.isSaving)
                .opacity(vm.secili.isEmpty || vm.isSaving ? 0.6 : 1)

                // SESSİZ KAPI OLMAZ — sebep yazılır.
                if vm.secili.isEmpty && !vm.isSaving {
                    Text(AppLocale.t("barter.sheet.pick"))
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                }

                CustomButton(
                    title: vm.isLocking
                        ? AppLocale.t("barter.sheet.locking")
                        : AppLocale.t("barter.sheet.lock"),
                    bgColor: .colorSurfaceDark,
                    textColor: benimKilidim ? .colorTextMutedDark2 : .colorPrimary2,
                    action: {
                        vm.kilitle {
                            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
                .disabled(benimKilidim || vm.isLocking || vm.teklif == nil)
                .opacity(benimKilidim || vm.isLocking ? 0.6 : 1)

                // İki tarafın durumu AYRI cümlelerle — hangisinin sırası
                // olduğunu okumadan anlamak mümkün olmalı.
                if benimKilidim {
                    Text(AppLocale.t("barter.sheet.locked.you"))
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.colorPrimary2)
                } else if rakipKilidi {
                    Text(AppLocale.t("barter.sheet.locked.them"))
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.colorPrimary2)
                }
            }

            if vm.tamamlandi {
                Text(AppLocale.t("barter.sheet.done"))
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorPrimary2)
            }

            if let hata = vm.hata {
                Text(hata)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if vm.teklif != nil {
                Button {
                    hapticFeedback()
                    vm.iptal { dismiss() }
                } label: {
                    Text(AppLocale.t("barter.sheet.cancel"))
                        .font(.dmSans(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextMutedDark2)
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(20))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.colorTabBar)
        .onAppear { vm.baslat(toUserId: toUserId, userItems: userVM.userItems) }
    }
}
