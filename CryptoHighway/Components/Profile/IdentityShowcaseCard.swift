//
//  IdentityShowcaseCard.swift
//  CryptoHighway
//
//  B5 sergi sahnesi — profil seyircisi "oyuncunun gelecekteki benliği".
//  Sahip olunan kimlik hatları (Bushidō/Tempest) + KAZANILMIŞ mantralar.
//  Kanon ayrımı: kazanılan dil brandGold, satın alınan hat rozetleri nötr
//  (sinyal dürüstlüğü — statü parayla sahtelenemez).
//
//  Self-gating: hiç kimlik item'ı ve kazanılmış mantra yoksa EmptyView
//  (yeni oyuncunun profilinde sıfır gürültü).
//

import SwiftUI

struct IdentityShowcaseCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    /// Ryu Etkisi — kuşanılan doktrinin FELSEFESİ profilde kalıcı yaşar.
    /// Kullanıcının Ryu'ya aşkının çekirdeği "hafif monk felsefesi"; bu satır
    /// kimliği bir kutlamadan KİŞİLİĞE çevirir. equip frekansında yazılan
    /// @AppStorage (tap frekansı değil); kuşanma yoksa satır render olmaz.
    @AppStorage("identityAmbienceLine") private var standingLineRaw: String = ""
    private var standingLine: IdentitySet? { IdentitySet(rawValue: standingLineRaw) }

    private var identityItems: [UserItem] {
        userVM.userItems.filter {
            ($0.itemCode.hasPrefix("BUSHIDO_") || $0.itemCode.hasPrefix("TEMPEST_")
                || $0.itemCode.hasPrefix("TETSU_"))
                && $0.quantity > 0
        }
    }

    private var bushidoCount: Int {
        Set(identityItems.filter { $0.itemCode.hasPrefix("BUSHIDO_") }.map(\.itemCode)).count
    }
    private var tempestCount: Int {
        Set(identityItems.filter { $0.itemCode.hasPrefix("TEMPEST_") }.map(\.itemCode)).count
    }
    private var tetsuCount: Int {
        Set(identityItems.filter { $0.itemCode.hasPrefix("TETSU_") }.map(\.itemCode)).count
    }
    private var earnedMantraCount: Int { MantraVault.earnedTexts().count }

    /// En yüksek seviyeli kimlik item'ı — serginin kahramanı.
    private var heroItem: UserItem? {
        identityItems.max { $0.level < $1.level }
    }

    /// Kahraman item'ın ait olduğu hat (devre çizgisi + süpürme için).
    private var heroSet: IdentitySet? {
        guard let code = heroItem?.itemCode else { return nil }
        if code.hasPrefix("BUSHIDO_") { return .bushido }
        if code.hasPrefix("TEMPEST_") { return .tempest }
        if code.hasPrefix("TETSU_") { return .tetsu }
        return nil
    }

    private var anySetComplete: Bool {
        IdentitySet.allCases.contains { $0.isComplete(in: userVM.userItems) }
    }

    // 2026-07-19 görsel sentez P5-lite — veteran specular süpürme: YALNIZ
    // set tamamlamış kartlarda, görünüme girişte TEK ışık geçişi (MLBB
    // Legend kart çerçevesi dili). Diğerleri statik — kıyas hissi bu
    // asimetriden doğar. One-shot, repeatForever yok.
    @State private var specularX: CGFloat = -0.5

    // Dalga 4 P5-tam — kimlik reveal ritüeli (MLBB skin-preview grameri:
    // karart → duruşa otur → sting ile damga). Kahraman relic'e dokunuş
    // kartın İÇİNDE 3 vuruşluk one-shot sahne oynatır; kartın kalanı
    // Inventory'ye götürmeye devam eder. ~1.8s, kendi kendine kapanır,
    // tap'le de kapanır. repeatForever yok.
    @State private var revealActive = false
    @State private var revealScale: CGFloat = 1.12
    // Dalga 7 fix — jenerasyon token'ı: hızlı kapat+yeniden aç'ta önceki
    // ritüelin 1.8s timer'ı ikinci ritüeli erken kesemez.
    @State private var revealGeneration = 0

    var body: some View {
        if !identityItems.isEmpty || earnedMantraCount > 0 {
            Button {
                hapticFeedback()
                // 🏯 2026-08-25 — KARTIN ADI NEREYE GİDİYORSA KAPI ORAYA AÇILIR.
                // Bu kartın başlığı `profile.identity.dojoTitle` = "IDENTITY —
                // THE DŌJŌ". Yani kart aylardır **DŌJŌ** diyor ve **envantere**
                // açılıyordu — bir ayrışma, ve kimliğin gidilecek bir yeri
                // olmadığı için kimsenin fark etmediği bir ayrışma.
                //
                // ⚠ HİÇBİR YOL EKSİLMEDİ (ölçüldü, "eksiltme yasak" kuralı):
                // Profile ekranında envantere giden **üç** kapı vardı
                // (`Profile.swift` satır aksiyonu · bu kart · `ProfileItem`
                // envanter bölümü). Bu değişiklikten sonra **iki** kalıyor,
                // ve üçüncüsü kaybolmuyor — Dōjō'nun İÇİNE taşınıyor
                // (`dojo.home.bridge.*`). Zincir doktrini tam olarak bunu
                // istiyor: envantere kimliğin İÇİNDEN varılır, yanından değil.
                //
                // ⚠ HERO-TAP RİTÜELİ KORUNDU: aşağıdaki iç Button (1.8s
                // reveal, jenerasyon token'lı) DEĞİŞMEDİ — dış tap'in varışı
                // değişti, kartın kendi töreni değil.
                router.pushDojoHome()
            } label: {
                HStack(spacing: normalizeWidth(12)) {
                    // Kahraman ikon — tier'ıyla (forge merdiveni görünür statü).
                    // P5-tam: ikonun kendisi ayrı dokunma hedefi — reveal ritüeli.
                    if let hero = heroItem {
                        // B · KÖPRÜ — kimlik açılış töreni.
                        Button {
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            startReveal()
                        } label: {
                            TierFrameView(
                                tier: hero.tierInfo.tier,
                                size: .small,
                                motif: TierFrameMotif.forItemCode(hero.itemCode)
                            ) {
                                ItemIcon(
                                    itemCode: hero.itemCode,
                                    imageUrl: nil,
                                    tier: hero.tierInfo.tier,
                                    // Ryu Etkisi — 5/5 tamamlama, server gild
                                    // flag'inden BAĞIMSIZ deterministik altın cila
                                    // (rail'le tutarlı: tamamlama = kalıcı altın).
                                    // Tur 14: cila KANITTAN (`isProven`) — Gold'la
                                    // alınan 5/5 cila almaz (Dōjō şeridiyle aynı).
                                    gilded: hero.isGilded || (heroSet?.isProven(in: userVM.userItems) ?? false)
                                )
                            }
                        }
                        .buttonStyle(ScaleButtonStyle())
                    } else {
                        Image(systemName: "text.quote")
                            .font(.system(size: normalize(20), weight: .black))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .frame(width: normalize(44), height: normalize(44))
                    }

                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        HStack(spacing: normalizeWidth(6)) {
                            Text(AppLocale.t("profile.identity.dojoTitle"))
                                .foregroundStyle(Color.rdlMetin.opacity(0.85))
                                .rdlYazi(.bolum)

                            // Unvanlar (set 5/5) — altın yalnız kanıtla (`isProven`, tur 14).
                            ForEach(IdentitySet.allCases, id: \.rawValue) { set in
                                if set.isComplete(in: userVM.userItems) {
                                    let kanitli = set.isProven(in: userVM.userItems)
                                    Text(set.title)
                                        .rdlYazi(.satir)
                                        .foregroundStyle(kanitli ? Color.inkOnGold : set.accent)
                                        .padding(.horizontal, normalizeWidth(4))
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(kanitli ? Color.brandGold : set.accent.opacity(0.12)))
                                        .skTekSatir()
                                }
                            }
                        }

                        HStack(spacing: normalizeWidth(8)) {
                            if bushidoCount > 0 {
                                HStack(spacing: 2) {
                                    Circle()
                                        .trim(from: 0.06, to: 0.96)
                                        .stroke(Color.ensoKagit.opacity(0.8), lineWidth: 1.4)
                                        .rotationEffect(.degrees(-60))
                                        .frame(width: normalize(9), height: normalize(9))
                                    Text("BUSHIDŌ \(bushidoCount)/5")
                                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                        .foregroundStyle(Color.ensoKagit.opacity(0.8))
                                }
                            }
                            if tempestCount > 0 {
                                HStack(spacing: 2) {
                                    TempestBoltShape()
                                        .stroke(IdentitySet.tempest.accent.opacity(0.85), lineWidth: 1.4)
                                        .frame(width: normalize(7), height: normalize(9))
                                    // i18n:[K] — doktrin adı + sayaç; nesir yok.
                                        Text("TEMPEST \(tempestCount)/5")
                                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                        .foregroundStyle(IdentitySet.tempest.accent.opacity(0.85))
                                }
                            }
                            if tetsuCount > 0 {
                                HStack(spacing: 2) {
                                    Circle()
                                        .fill(IdentitySet.tetsu.accent)
                                        .frame(width: normalize(7), height: normalize(7))
                                    // i18n:[K] — doktrin adı + sayaç; nesir yok.
                                        Text("TETSU \(tetsuCount)/5")
                                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                        .foregroundStyle(IdentitySet.tetsu.accent.opacity(0.9))
                                }
                            }
                        }

                        // KAZANILAN dil — brandGold kanon (parayla alınamaz).
                        // ZERO LAW (Doktrin 2. Kural) — "MANTRAS EARNED 0/N"
                        // yerine hedefe bakan biçim; kazanım sayacı sıfır
                        // basmaz, hedef görünür kalır.
                        Text("MANTRAS EARNED \(earnedMantraCount > 0 ? "\(earnedMantraCount)/\(MantraVault.earnable.count)" : ZeroLaw.toTarget(MantraVault.earnable.count))")
                            .foregroundStyle(Color.rdlAltinMetin)
                            .rdlYazi(.mantra)

                        // Ryu Etkisi — kuşanılan doktrinin kalıcı felsefe sesi
                        // (Ryu'nun monk felsefesi damarı). Kuşanma yoksa satır yok.
                        if let sl = standingLine {
                            Text(sl.doctrineLine)
                                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .medium))
                                .foregroundStyle(sl.accent.opacity(0.7))
                                .lineLimit(1)
                        }

                        // P6 "devre" durumu — tamamlanmış sette kesintisiz
                        // hat çizgisi (%25), tamamlanmamışta kesikli (%12):
                        // kapanmamış gestalt yalnız DURUM bilgisidir, baskı yok.
                        if let hs = heroSet {
                            IdentityCircuitLine()
                                .stroke(
                                    hs.isComplete(in: userVM.userItems)
                                        ? hs.accent.opacity(0.25)
                                        : Color.rdlMetin.opacity(0.12),
                                    style: StrokeStyle(
                                        lineWidth: 1,
                                        dash: hs.isComplete(in: userVM.userItems) ? [] : [2, 3]
                                    )
                                )
                                .frame(height: 1)
                                .padding(.top, normalizeHeight(2))
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.rdlMetin.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .strokeBorder(Color.brandGold.opacity(0.2), lineWidth: 1)
                        )
                )
                .overlay(
                    // P5-lite — veteran specular süpürme (yalnız set-complete).
                    Group {
                        if anySetComplete {
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(
                                    LinearGradient(
                                        colors: [.clear, .white.opacity(0.15), .clear],
                                        startPoint: UnitPoint(x: specularX - 0.2, y: 0.3),
                                        endPoint: UnitPoint(x: specularX + 0.2, y: 0.7)
                                    )
                                )
                                .allowsHitTesting(false)
                        }
                    }
                )
                .overlay {
                    // P5-tam — reveal ritüeli sahnesi: kart karartılır, relic
                    // duruşa oturur, doktrin damgalanır. Tap'le erken kapanır.
                    if revealActive, let hero = heroItem, let hs = heroSet {
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlCukur(0.85))
                            .overlay(
                                VStack(spacing: normalizeHeight(8)) {
                                    ItemIcon(
                                        itemCode: hero.itemCode,
                                        imageUrl: nil,
                                        size: normalize(52)
                                    )
                                    Text(hs.doctrineLine)
                                        .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                                        .foregroundStyle(hs.accent)
                                        .multilineTextAlignment(.center)
                                        .lineSpacing(2)
                                        .padding(.horizontal, normalizeWidth(16))
                                }
                                .scaleEffect(revealScale)
                            )
                            .transition(.opacity)
                            // his:[YOK]
                        .onTapGesture { endReveal() }
                        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    }
                }
            }
            .buttonStyle(ScaleButtonStyle())
            .onAppear {
                if userVM.userItems.isEmpty {
                    userVM.getUserItems(forceRefresh: false)
                }
                if anySetComplete {
                    specularX = -0.5
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.8).delay(0.4))) {
                        specularX = 1.5
                    }
                }
            }
        }
    }

    // MARK: - P5-tam reveal ritüeli

    private func startReveal() {
        guard !revealActive, let hero = heroItem, let hs = heroSet else { return }
        AnalyticsManager.shared.track(
            "identity_showcase_reveal",
            props: ["code": hero.itemCode]
        )
        revealGeneration += 1
        let gen = revealGeneration
        revealScale = 1.12
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) { revealActive = true }
        // Duruşa oturma — MLBB preview'ın "otur" vuruşu (+ dokunsal karşılık;
        // ikinci SES eklenmez — sting T+0.25'te zaten konuşuyor).
        withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.7).delay(0.15))) {
            revealScale = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            guard revealGeneration == gen, revealActive else { return }
            SFXManager.shared.haptic(.medium)
        }
        // Sting damgası — kimlik önce kulakla tanışır.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            guard revealGeneration == gen, revealActive else { return }
            SFXManager.shared.playEnhanced(hs.sting)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            guard revealGeneration == gen else { return }
            endReveal()
        }
    }

    private func endReveal() {
        guard revealActive else { return }
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) { revealActive = false }
    }
}

/// P6 — yatay devre çizgisi (dashed/solid StrokeStyle alabilen tek Shape).
/// Dalga 4'te internal yapıldı — Inventory CODEX bölümü de kullanır.
struct IdentityCircuitLine: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}
