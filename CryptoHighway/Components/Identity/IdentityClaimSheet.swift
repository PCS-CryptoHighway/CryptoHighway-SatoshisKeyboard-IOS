//
//  IdentityClaimSheet.swift
//  CryptoHighway
//
//  MİSAFİR S8 (§Adım 6) — İSİM TÖRENİ GİRİŞİ. Metin girişi ilan host'una
//  KONULAMAZ (payload kendini kapatır + tap-to-dismiss klavyeyle çarpışır);
//  doğru desen ayrı sheet. İçerik sıfırdan değil: canlı filtre +
//  Available/Taken/ağ-hatası üç durumu CreateUsername'den; ilk isim
//  BEDAVA AMA KAZANILMIŞ, sonrakiler Gold bedelli (sunucu söyler).
//
//  Töreni mühürleyen cümle The Reader'ın: "Bir tane yaptın. Şimdi kendine
//  bir isim ver."
//

import SwiftUI

struct IdentityClaimSheet: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    /// "Gold al" ilerleten aksiyonu için — arıza çıkmaz olamaz (alert sözleşmesi).
    @EnvironmentObject var router: MainFlowRouter

    @ObservedObject private var claimVM = IdentityClaimViewModel.shared
    @StateObject private var checkVM = AuthViewModel()
    @State private var username = ""
    @State private var isWorking = false
    /// Tek gövdeli "Error" alert'inin yerini alan altı-vakalı arıza sözleşmesi.
    @State private var fault: ClaimFault? = nil
    /// Mühür kartı — başarıda sessiz `dismiss()` yerine görünen kapanış.
    @State private var sealedName: String? = nil
    @FocusState private var fieldFocused: Bool

    private var isFirstNaming: Bool { claimVM.state?.hasNamed != true }
    private var renameCostText: String {
        guard let cost = claimVM.state?.renameCost, cost.amount > 0 else { return "" }
        return formattedQuantity(cost.amount, dil: AppLocale.paraDili) + " \(cost.currency)"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Eyebrow de sızıntıydı: ham dize `Text(_:)` üzerinden cümle-anahtar
            // olarak aranıyor ve tabloda karşılığı olmadığı için TR cihazda
            // İngilizce basılıyordu (F3.2 — cümle-anahtar yasağının canlı hâli).
            Text(LocalizedStringKey(isFirstNaming ? "identity.claim.eyebrow" : "identity.rename.eyebrow"))
                .foregroundStyle(Color.brandCyan.opacity(0.85))
                .rdlYazi(.eylem)
                .padding(.top, normalizeHeight(24))

            Text(LocalizedStringKey(isFirstNaming ? "identity.claim.title" : "identity.rename.title"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(24))

            if isFirstNaming {
                Text(LocalizedStringKey("identity.claim.doctrine"))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(24))
            } else if !renameCostText.isEmpty {
                // Bedel SUNUCUDAN — istemci fiyat uydurmaz.
                // Ç — ÜCRETLİ YÜZEYDE ÇEVİRİ SIZINTISI: bedel başlığı ham
                // İngilizceydi. Oyuncudan Gold istenen satırın kendi dilinde
                // olmaması, istenen şeyin ne olduğunu bulanıklaştırır.
                // Etiket(nokta-anahtar) + ayraç + değer(verbatim) grameri.
                (
                    Text(LocalizedStringKey("identity.rename.costLabel"))
                        + Text(verbatim: " · \(renameCostText)")
                )
                    .foregroundStyle(Color.brandAmber.opacity(0.9))
                    .rdlYazi(.bolum)
                    .padding(.top, normalizeHeight(8))
            }

            TextField(LocalizedStringKey("identity.claim.field.username"), text: $username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($fieldFocused)
                .multilineTextAlignment(.center)
                .font(.system(size: normalize(20), weight: .bold, design: .monospaced))
                .padding(normalize(12))
                .background(RoundedRectangle(cornerRadius: normalize(8)).fill(Color.rdlKart))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(20))
                .padding(.horizontal, normalizeWidth(24))
                .onChange(of: username) { _, _ in
                    // Bayat karar taşınmasın (D-10 dersi): her düzenleme
                    // Available/Taken kararını sıfırlar.
                    checkVM.isUsernameAvailable = nil
                    checkVM.isCheckUsernameError = nil
                }

            // CreateUsername üç-durum sözleşmesi (D-10): Available / Taken /
            // ağ-hatası ayrı cümleler — ağ hatası "alınmış" YALANI basamaz.
            Group {
                if checkVM.isUsernameAvailable == true {
                    Label {
                        Text(LocalizedStringKey("identity.claim.available"))
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.brandTunes500)
                    } icon: {
                        Image("checkGreen")
                            .resizable()
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                } else if checkVM.isUsernameAvailable == false {
                    AuthGuardLine(.fault, "identity.claim.taken")
                } else if checkVM.isCheckUsernameError != nil {
                    AuthGuardLine(.guidance, "identity.claim.registryUnreachable")
                } else if !username.isEmpty && username.count < 6 {
                    AuthGuardLine(.guidance, "identity.claim.minLength")
                }
            }
            .padding(.top, normalizeHeight(12))
            .animation(.spring(response: 0.32, dampingFraction: 0.7), value: checkVM.isUsernameAvailable)

            CustomButton(
                title: buttonTitle,
                bgColor: Color.rdlVurgu,
                textColor: Color.rdlVurguUstuCH
            ) {
                submit()
            }
            .padding(.top, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(20))
            .disabled(!canSubmit)

            if isFirstNaming {
                Text(LocalizedStringKey("identity.claim.freeNote"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(32))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlGirdi)
        .contentShape(Rectangle())
        // his:[YOK] — bir KUMANDA değil: boşluğa dokunup klavyeyi kapatma. Her kaçak dokunuş titrerdi.
        .onTapGesture { fieldFocused = false }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isWorking)
        .onAppear {
            // Focus zamanlaması CreateName deseni: sheet otururken klavye
            // yarışmasın.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                fieldFocused = true
            }
        }
        // ALERT SÖZLEŞMESİ (T0-8 dersi): her arıza (1) ne olduğunu söyler,
        // (2) ne yapılacağını söyler, (3) en az bir İLERLETEN aksiyon taşır.
        // Eski hâl: başlık ham "Error", tek buton "OK" — yani çıkmaz. Üstelik
        // altı ayrı sebep tek gövdeye düşüyordu; oyuncu ismin mi alındığını,
        // Gold'unun mu yetmediğini, kaydın mı kapalı olduğunu ayırt edemiyordu.
        .alert(
            Text(LocalizedStringKey(fault?.titleKey ?? "identity.claim.err.unknown.title")),
            isPresented: Binding(
                get: { fault != nil },
                set: { if !$0 { fault = nil } }
            ),
            presenting: fault
        ) { f in
            // İLERLETEN aksiyon — her vakanın kendi çıkışı.
            Button(LocalizedStringKey(f.actionKey)) { f.action(self) }
            Button(LocalizedStringKey("identity.common.notNow"), role: .cancel) {}
        } message: { f in
            Text(LocalizedStringKey(f.bodyKey))
        }
        // SEALED — MÜHÜR TESLİM EDİLİR (K-D). `performClaim` başarıda hiçbir
        // şey söylemeden `dismiss()` ediyordu: oyunun TEK isim-verme töreni
        // sessizce kapanıyordu. Artık mühür ekranda görünür, sonra iner.
        .overlay {
            if let sealedName {
                sealedSeal(sealedName)
            }
        }
    }

    /// Mühür kartı — tek-atış, `repeatForever` YOK, 1,8 sn sonra kendi iner.
    private func sealedSeal(_ name: String) -> some View {
        ZStack {
            Color.rdlOrtu.opacity(0.72).ignoresSafeArea()
            VStack(spacing: normalizeHeight(8)) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: normalize(40), weight: .bold))
                    .foregroundStyle(Color.brandAmber)
                Text(LocalizedStringKey("identity.claim.sealed.title"))
                    .font(.inter(normalize(20), weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                // Ad OYUNCUNUN yazdığı şey — veri taşır, verbatim (Y-04).
                Text(verbatim: name)
                    .font(.monoOlcekli(normalize(16), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(Color.brandAmber)
                Text(LocalizedStringKey("identity.claim.sealed.body"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
            }
        }
        .transition(.opacity)
    }

    private var buttonTitle: String {
        if isWorking { return AppLocale.t("identity.claim.working") }
        if checkVM.isCheckUsernameLoading { return AppLocale.t("identity.claim.checking") }
        return isFirstNaming
            ? AppLocale.t("identity.claim.cta")
            : AppLocale.t("identity.rename.cta")
    }

    private var canSubmit: Bool {
        username.count >= 6 && !isWorking && !checkVM.isCheckUsernameLoading
    }

    private func submit() {
        guard canSubmit else { return }
        // Önce kayıt defterine sor (Available sözleşmesi) — asıl kapı POST'ta,
        // yarışın savunması DB kısıtında (409 aşağıda ayrıca eşlenir).
        checkVM.isUsernameAvailable = nil
        checkVM.isCheckUsernameError = nil
        checkVM.checkUsername(username: username) {
            guard checkVM.isUsernameAvailable == true else { return }
            performClaim()
        }
    }

    private func performClaim() {
        isWorking = true
        Task { @MainActor in
            do {
                _ = try await IdentityClaimService.shared.claim(username: username)
                // Tören mührü — kimlik commit'i ağır imza taşır.
                SFXManager.shared.play(.success, haptic: .heavy)
                claimVM.fetchIfStale(force: true)
                authVM.getAuthUser(forceRefresh: true)
                isWorking = false
                // Mühür GÖRÜNÜR, sonra sheet iner (eskiden sessiz dismiss).
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.28))) { sealedName = username }
                try? await Task.sleep(nanoseconds: 1_800_000_000)
                dismiss()
            } catch {
                isWorking = false
                fault = Self.fault(for: error)
            }
        }
    }

    /// Altı vaka — her biri kendi başlığı, gövdesi ve İLERLETEN aksiyonuyla.
    /// NOT (§5/B1-8): `INSUFFICIENT_GOLD` reddinin ödeme ÖNCESİ mi sonrası mı
    /// olduğu sunucuda DOĞRULANMADI → "hiçbir şey harcanmadı" güvencesi
    /// YAZILMAZ. Söylenen tek şey doğrulanabilir olan: ismin değişmedi.
    struct ClaimFault: Identifiable {
        let id = UUID()
        let titleKey: String
        let bodyKey: String
        let actionKey: String
        let action: (IdentityClaimSheet) -> Void
    }

    private static func fault(for error: Error) -> ClaimFault {
        let message: String = {
            if let apiError = error as? APIError, case .server(_, let m) = apiError, let m { return m }
            return ""
        }()

        if message.contains("USERNAME_TAKEN") {
            return ClaimFault(titleKey: "identity.claim.err.taken.title",
                              bodyKey: "identity.claim.err.taken",
                              actionKey: "identity.claim.err.action.chooseAnother") { $0.focusField() }
        }
        if message.contains("USERNAME_NOT_ALLOWED") || message.contains("USERNAME_RESERVED") {
            return ClaimFault(titleKey: "identity.claim.err.notAllowed.title",
                              bodyKey: "identity.claim.err.notAllowed",
                              actionKey: "identity.claim.err.action.chooseAnother") { $0.focusField() }
        }
        if message.contains("INSUFFICIENT_GOLD") {
            return ClaimFault(titleKey: "identity.claim.err.gold.title",
                              bodyKey: "identity.claim.err.gold.body",
                              actionKey: "identity.claim.err.gold.action") { $0.goToGold() }
        }
        if message.contains("NOT_ELIGIBLE") {
            return ClaimFault(titleKey: "identity.claim.err.notEarned.title",
                              bodyKey: "identity.claim.err.notEarned",
                              actionKey: "dojo.return.cta") { $0.returnToDojo() }
        }
        if message.contains("NOT_AVAILABLE") {
            return ClaimFault(titleKey: "identity.claim.err.sealed.title",
                              bodyKey: "identity.claim.err.sealed.body",
                              actionKey: "dojo.return.cta") { $0.returnToDojo() }
        }
        // Bilinmeyen: mühür oturmuş OLABİLİR — oyuncuyu kayda bakmaya yollarız.
        return ClaimFault(titleKey: "identity.claim.err.unknown.title",
                          bodyKey: "identity.claim.err.unknown.body",
                          actionKey: "identity.claim.err.unknown.action") { $0.checkRegistry() }
    }

    private func focusField() {
        username = ""
        checkVM.isUsernameAvailable = nil
        fieldFocused = true
    }

    private func goToGold() {
        dismiss()
        // Sheet inerken atılan push yutulabiliyor — kapanış animasyonu
        // bitince rota işlenir (mevcut dismiss+push emsalleriyle aynı).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            router.pushPurchase(tab: .gold)
        }
    }

    private func returnToDojo() {
        dismiss()
    }

    private func checkRegistry() {
        claimVM.fetchIfStale(force: true)
        authVM.getAuthUser(forceRefresh: true)
        dismiss()
    }

}
