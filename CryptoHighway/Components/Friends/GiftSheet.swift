//
//  GiftSheet.swift
//  CryptoHighway
//
//  HEDİYE SEÇİMİ — M3 (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ BU YÜZEY BİR KURAL UYGULAMAZ, BİR KURALI GÖRÜNÜR KILAR.
//
// Gerçek parayla alınmış bir kopya hediye edilemez (GEREK-1353) ve o kapı
// sunucuda, `transferUserItem`in içindedir. Burada yapılan tek şey o kalemleri
// listeden ayıklamak ve KAÇ TANE ayıklandığını SÖYLEMEK.
//
// 🔴 Sessizce eksilen bir liste de bir yalandır: oyuncu "Ancient Keyboard'ım
// nerede?" diye sorar ve cevabı hiçbir yerde bulamaz. Sayı yazılır ve sebebi
// tek cümleyle söylenir.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct GiftSheet: View {
    let toUserId: String
    let toUsername: String

    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var vm = GiftViewModel()
    @Environment(\.dismiss) private var dismiss

    @State private var secili: UserItem?

    /// Boş durum — kanonik bileşen, dört-parça yasasına TABİ.
    private var emptyState: some View {
        EmptyListView(
            title: AppLocale.t("gift.sheet.empty"),
            subtitle: AppLocale.t("gift.sheet.reason"),
            // 🔴 DÖRDÜNCÜ PARÇA: glif → başlık → sebep → **İLERLETEN** buton.
            // `bos_durum_altin_standart_guard` haklıydı: butonsuz bir boş
            // durum bir ÇIKMAZDIR. Hediye edecek şeyi olmayan oyuncunun
            // ileri yolu bellidir — nesneler LFA'da kazanılır.
            actionTitle: AppLocale.t("gift.sheet.empty.cta"),
            action: {
                dismiss()
                router.pushLFA()
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(AppLocale.t("gift.sheet.title"))
                .font(.inter(normalize(11), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)

            Text("@\(toUsername)")
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)

            // SEBEP — kural, listeye BAKMADAN önce söylenir.
            Text(AppLocale.t("gift.sheet.reason"))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)

            if vm.items.isEmpty {
                // ⚠ ELLE ÇİZİLMİYOR: `tek_bos_durum_recete_guard` haklıydı —
                // `.isEmpty` dalının içine gömülen bir boş durum, dört-parça
                // yasasının (glif → başlık → SEBEP → ilerleten buton)
                // denetiminden KAÇIYOR. Kanonik bileşen kullanılır.
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(6)) {
                        ForEach(vm.items) { item in
                            Button {
                                hapticFeedback()
                                secili = (secili?.id == item.id) ? nil : item
                            } label: {
                                HStack(spacing: normalizeWidth(8)) {
                                    // ⚠ `verbatim:` — item adı SUNUCU VERİSİDİR,
                                    // çeviri anahtarı değil. `Text(x)` biçimi
                                    // "History" adlı bir item'ı TR'de "Geçmiş"
                                    // yapardı (F3.1 / Y-04 kuralı) ve C14
                                    // cırcırını kırdı.
                                    Text(verbatim: item.displayName)
                                        .font(.inter(normalize(13), weight: .medium))
                                        .foregroundStyle(Color.rdlMetin)
                                    Spacer()
                                    Text("\(item.availableQuantity)x")
                                        .font(.inter(normalize(12), weight: .regular).monospacedDigit())
                                        .foregroundStyle(Color.rdlSolukIkincil)
                                }
                                .padding(.horizontal, normalizeWidth(12))
                                .padding(.vertical, normalizeHeight(8))
                                .background(
                                    RoundedRectangle(cornerRadius: normalizeWidth(8))
                                        .fill(Color.rdlGirdi)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: normalizeWidth(8))
                                        .stroke(
                                            secili?.id == item.id
                                                ? Color.rdlAmberCH
                                                : Color.clear,
                                            lineWidth: 1
                                        )
                                )
                            }
                            // ⚠ `buton_merdiveni_guard` haklıydı: `hapticFeedback()`
                            // vardı ama `.buttonStyle(` yoktu — parmak titreşimi
                            // hissediyor, GÖZ hiçbir şey görmüyordu.
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                }
                .frame(maxHeight: normalizeHeight(240))
            }

            // ⚠ AYIKLANANIN SAYISI SÖYLENİR — sessizce eksilen liste yalandır.
            if vm.gizlenen > 0 {
                Text(verbatim: "· \(vm.gizlenen)")
                    .font(.inter(normalize(10), weight: .regular).monospacedDigit())
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .accessibilityLabel(AppLocale.t("gift.sheet.reason"))
            }

            CustomButton(
                title: vm.isSending
                    ? AppLocale.t("gift.sheet.sending")
                    : AppLocale.t("gift.sheet.cta"),
                bgColor: Color.rdlGirdi,
                textColor: secili == nil ? Color.rdlSolukIkincil : Color.rdlAmberCH,
                action: {
                    guard let secili else { return }
                    vm.send(toUserId: toUserId, item: secili) {
                        SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                        userVM.getUserItems(forceRefresh: true)
                        self.secili = nil
                        // ⚠ OTOMATİK KAPANMIYOR ve bu bir düzeltme:
                        // `strings_doctor` `gift.sheet.sent` anahtarını ÖLÜ
                        // buldu — çünkü sheet hemen kapanıyordu ve onay
                        // cümlesinin görünecek yeri yoktu. Sessiz bir başarı,
                        // oyuncuya olduğunu söylemeyen bir başarıdır.
                    }
                }
            )
            .disabled(secili == nil || vm.isSending)

            // ⚠ SESSİZ KAPI OLMAZ (`olu_tap_guard`): buton kapalıysa oyuncu
            // NEDEN kapalı olduğunu okumalı. `isSending` akışkan (kendi
            // çözülür, başlık zaten "GÖNDERİLİYOR…" diyor); asıl sessiz olan
            // `secili == nil` idi.
            if secili == nil && !vm.isSending {
                Text(AppLocale.t("gift.sheet.pick"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            if vm.sentItemId != nil {
                Text(AppLocale.t("gift.sheet.sent"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlAmberCH)
            }

            if let hata = vm.sendError {
                Text(hata)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlZararCH)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(20))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.rdlDerinlik)
        .onAppear { vm.load(userItems: userVM.userItems) }
    }
}
