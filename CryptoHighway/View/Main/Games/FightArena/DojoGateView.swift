//
//  DojoGateView.swift
//  CryptoHighway
//
//  Faz A (DŌJŌ) — giriş kapısı: kata merdiveni (DI Challenge Rift
//  damarı — numaralı, şeffaf, sürprizsiz), günlük ödül slotları ve
//  SABİT ödül tablosu bout ÖNCESİ ekranda (FullPathCost şeffaflık
//  kalıbı; şans yok, zamanlayıcı baskısı yok). Stance Chamber girişi
//  vitrine açılır. Bout fullScreenCover'da yaşar.
//

import SwiftUI

struct DojoGateView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @ObservedObject private var vm = FightArenaViewModel.shared
    @AppStorage(FightStance.storageKey) private var stanceRaw: String = FightStance.ronin.rawValue

    private var stance: FightStance {
        FightStance(rawValue: stanceRaw) ?? .ronin
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // Duruş aksanı zeminde %4 — Activity IdentityAmbientTint dili.
            RadialGradient(
                colors: [stance.accent.opacity(0.05), .clear],
                center: .top,
                startRadius: 0,
                endRadius: normalizeHeight(380)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {

                ScrollView(showsIndicators: false) {
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    VStack(spacing: normalizeHeight(16)) {
                        stanceStrip
                        dailySlotsCard
                        kataLadder
                        rewardTableCard
                        Spacer().frame(height: normalizeHeight(40))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))
                }
            }
        }
        .navigationTitle(AppLocale.t("page.dojo"))
        .navigationBarTitleDisplayMode(.inline)
        .pageTitle(AppLocale.t("page.dojo"))
        .onAppear {
            vm.fetchIfStale()
        }
        .fullScreenCover(item: $vm.activeBout) { bout in
            FightBoutView(bout: bout)
        }
    }

    // MARK: - Duruş şeridi (Stance Chamber girişi)

    private var stanceStrip: some View {
        Button {
            hapticFeedback()
            router.pushStanceChamber()
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                FighterGlyph(accent: stance.accent, breathing: false)
                    .frame(width: normalize(30), height: normalize(44))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: normalizeWidth(6)) {
                        Text(stance.title)
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(stance.accent)
                            .tracking(2)
                        if stance.isMaster(items: userVM.userItems), let line = stance.identityLine {
                            // altın yalnız kanıtla (tur 14); Gold'la alınan 5/5 hat aksanında
                            BrandChip(line.title, accent: line.isProven(in: userVM.userItems) ? Color.brandGold : line.accent)
                        }
                    }
                    Text(stance.styleSignature)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.satir)
                }

                Spacer()

                HStack(spacing: 4) {
                    Text(AppLocale.t("fight.gate.stanceChamber"))
                        .rdlYazi(.satir)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(8), weight: .black))
                }
                .foregroundStyle(Color.rdlSolukIkincil)
            }
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlKart)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(stance.accent.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Günlük slotlar (baskısız dil: cap sonrası "antrenman akar")

    @ViewBuilder
    private var dailySlotsCard: some View {
        if let daily = vm.home?.daily {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack {
                    Text(AppLocale.t("fight.gate.rewardSlots"))
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.satir)
                    Spacer()
                    Text(slotStateLine(daily))
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(daily.nextRewardPercent > 0 ? Color.brandGold : Color.rdlMetin.opacity(0.4))
                }

                HStack(spacing: normalizeWidth(4)) {
                    ForEach(0..<(daily.fullSlots + daily.halfSlots), id: \.self) { i in
                        let used = i < daily.fullSlotsUsed
                        let isFull = i < daily.fullSlots
                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                used
                                    ? (isFull ? Color.brandGold.opacity(0.85) : Color.brandGold.opacity(0.5))
                                    : Color.rdlMetin.opacity(isFull ? 0.14 : 0.08)
                            )
                            .frame(height: normalizeHeight(isFull ? 8 : 6))
                    }
                }

                if daily.nextRewardPercent == 0 {
                    Text(AppLocale.t("fight.dojo.slotsSettled"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlKart)
            )
        }
    }

    private func slotStateLine(_ daily: FightArenaDailyDTO) -> String {
        if daily.nextRewardPercent == 100 { return AppLocale.t("fight.dojo.nextFull") }
        if daily.nextRewardPercent == 50 { return AppLocale.t("fight.dojo.nextHalf") }
        return AppLocale.t("fight.dojo.trainingMode")
    }

    // MARK: - Kata merdiveni

    @ViewBuilder
    private var kataLadder: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("fight.gate.kataLadder"))
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.satir)
                .padding(.horizontal, normalizeWidth(2))

            if let home = vm.home, !home.available {
                // Sunucu cevap verdi, FIGHTARENA_ENABLED kapalı: bağlantı var,
                // özellik yok — OFFLINE değil, boş liste değil (Blok 208).
                SKYuzeyDurumu(metin: SKM3KokDurumu.kapali.metin)
                    .padding(.horizontal, normalizeWidth(2))
                    .frame(maxWidth: .infinity, alignment: .leading)
                // KARAR 167 (2) · #231: kapalı kök çıkmaz sokak olmaz — TEK düğme, açık bir yere.
                SKKapaliYonDugmesi(kendi: .fightArena)
                    .padding(.horizontal, normalizeWidth(2))
            } else if let katas = vm.home?.katas {
                VStack(spacing: normalizeHeight(8)) {
                    ForEach(katas) { kata in
                        kataRow(kata)
                    }
                }
            } else if vm.okunamadi {
                SKYuzeyDurumu(metin: vm.hesapGerekli ? SKM3KokDurumu.hesap.metin : SKM3KokDurumu.offline.metin)
                    .padding(.horizontal, normalizeWidth(2))
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                // Home henüz yüklenmediyse sessiz iskelet (tek satır).
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlKart.opacity(0.6))
                    .frame(height: normalizeHeight(64))
            }
        }
    }

    private func kataRow(_ kata: FightArenaHomeKataDTO) -> some View {
        Button {
            guard !kata.locked, vm.startingKataId == nil else { return }
            hapticFeedback()
            vm.startBout(kataId: kata.id)
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                // Numara plakası — DI merdiven dili.
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(kata.locked ? Color.rdlMetin.opacity(0.05) : stance.accent.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .strokeBorder(
                                    kata.locked ? Color.rdlMetin.opacity(0.1) : stance.accent.opacity(0.35),
                                    lineWidth: 1
                                )
                        )
                    Text(String(format: "%02d", kata.index))
                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                        .foregroundStyle(kata.locked ? Color.rdlMetin.opacity(0.3) : stance.accent)
                }
                .frame(width: normalize(38), height: normalize(38))

                VStack(alignment: .leading, spacing: 2) {
                    Text(kata.title)
                        .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                        .foregroundStyle(kata.locked ? Color.rdlMetin.opacity(0.35) : Color.rdlMetin)
                        .tracking(1.5)
                    // 🔴 KİLİTLİ SATIR [Ç], KATA SATIRI [K] — ve ayrım F3.1'in kendisi.
                    // `kata.line` bir DOKTRİN cümlesidir: hiçbir şey AÇIKLAMAZ,
                    // İMZALAR ("The first strike is aimed at hesitation.") —
                    // `RelicLore.lines` hükmüyle aynı sınıf, çevrilmez.
                    // Kilitli satır ise betimleyici chrome ("şunu yap, şu açılır")
                    // ve HAM EN LİTERALDİ; bayrak açılınca TR ekranda İngilizce
                    // göründü. Ölçüm karesi: `karne/probe/dojo.png` (2026-08-28).
                    Text(kata.locked ? AppLocale.t("fight.kata.locked") : kata.line)
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                if kata.locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: normalize(11), weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                } else if vm.startingKataId == kata.id {
                    ProgressView()
                        .tint(stance.accent)
                        .scaleEffect(0.8)
                } else {
                    VStack(alignment: .trailing, spacing: 2) {
                        if let band = kata.bestBand {
                            Text(band)
                                .font(.monoOlcekli(normalize(14), relativeTo: .headline, weight: .black))
                                .foregroundStyle(bandColor(band))
                        } else {
                            // ZERO LAW (Doktrin 2. Kural) — henüz kuşak
                            // kazanılmadıysa "—" yokluk işareti değil, mühür
                            // dili: rekor işaretlenmedi.
                            Text(ZeroLaw.unmarked)
                                .rdlYazi(.satir)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }
                        Text(String(format: AppLocale.t("fight.dojo.kataLine"), kata.eventCount, kata.durationMs / 1000))
                            .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .tracking(0.5)
                    }
                }
            }
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlKart.opacity(kata.locked ? 0.5 : 1))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(
                                kata.locked ? Color.clear : stance.accent.opacity(0.14),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .disabled(kata.locked)
    }

    // MARK: - Ödül tablosu (önden yayınlı — FullPathCost şeffaflığı)

    /// Kuşakların OKUNUŞ sırası — sunucunun kendi sırası (`BAND_REWARD_GOLD`).
    /// Sunucu yeni bir kuşak eklerse listede yoktur ve SONA düşer: görünür,
    /// sessizce kaybolmaz.
    private static let kusakSirasi = ["S", "A", "B", "C", "D"]

    @ViewBuilder
    private var rewardTableCard: some View {
        // 🔴 YOKLUK SIFIR GİBİ GÖRÜNEMEZ (2026-09-14).
        //
        // Eski hâl kuşak listesini İSTEMCİDE elle yazıyordu
        // (`ForEach(["S","A","B","C"])`) ve değeri `table[band] ?? 0` ile
        // basıyordu. İki ayrı gerçek ekranda AYNI görünüyordu:
        //   · sunucu o kuşağı GÖNDERMEDİ   → "0g"
        //   · sunucu gerçekten 0 ÖDÜYOR    → "0g"
        // Yani *"bilmiyoruz"* ile *"sana hiç ödenmez"* ayırt edilemiyordu —
        // hem de kartın TEK işi ödemeyi önden açıklamak (FullPathCost
        // şeffaflığı) ve sayı `brandGold` ile, yani KANIT rengiyle basılıyordu.
        // Üstüne iki liste (istemcinin dördü · sunucunun beşi: S A B C **D**)
        // birbirinden habersizdi; kayarlarsa ekran "kaydık" demiyor, "0g"
        // diyordu.
        //
        // ⇒ Kuşaklar artık SUNUCUNUN KENDİ ANAHTARLARINDAN türetilir: ne
        //   dediyse o çizilir, demediği çizilmez, `?? 0` yoktur. Tablo boşsa
        //   kart HİÇ açılmaz — boş bir şeffaflık kartı, kartın yokluğundan
        //   kötüdür (vakum: aracın başarısızlığı başarısı gibi görünemez).
        let tablo = vm.home?.rewardTable ?? [:]
        let kusaklar: [(ad: String, altin: Int)] =
            Self.kusakSirasi.compactMap { ad in tablo[ad].map { (ad: ad, altin: $0) } }
            + tablo.filter { !Self.kusakSirasi.contains($0.key) }
                   .sorted { $0.key < $1.key }
                   .map { (ad: $0.key, altin: $0.value) }

        if !kusaklar.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(AppLocale.t("fight.gate.rewardTable"))
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlYazi(.satir)

                HStack(spacing: normalizeWidth(8)) {
                    ForEach(kusaklar, id: \.ad) { kusak in
                        VStack(spacing: 2) {
                            // i18n:[K] 2026-09-14 — KUŞAK HARFİ BİR KİMLİKTİR, NESİR DEĞİL.
                            // "S · A · B · C" Türkçede de "S · A · B · C"dir; oyunun
                            // her yerinde (sonuç töreni, `bandColor(_:)`) çevrilmeden
                            // basılıyor. Eski satır `Text(band)` idi — aynı içerik,
                            // yerel değişken olduğu için C14 görmüyordu. İçerik
                            // değişmedi, yalnız ifadenin ŞEKLİ değişti; borç
                            // eklemiyorum, görünür kılıyorum.
                            Text(kusak.ad)
                                .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                                .foregroundStyle(bandColor(kusak.ad))
                            Text("\(kusak.altin)g")
                                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                                .foregroundStyle(Color.rdlAltinMetin.opacity(0.8))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .fill(Color.rdlMetin.opacity(0.04))
                        )
                    }
                }

                Text(AppLocale.t("fight.dojo.slotRule"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlKart)
            )
        }
    }
}

/// Band harf rengi — tek kaynak (gate + bout töreni kullanır).
func bandColor(_ band: String) -> Color {
    switch band {
    case "S": return Color.brandGold
    case "A": return Color.brandCyan
    case "B": return Color.bandYesili
    case "C": return Color.celikNotr
    default: return IdentitySet.tetsu.accent
    }
}

// MARK: - Dövüşçü glifi (duruş aksanlı minimal siluet — tek kaynak)

/// Minimal RDL duelist: dikey kılıç-kapsül + omuz çizgisi. `breathing`
/// açıkken TimelineView sahnesinde nefes sinüsü DIŞARIDAN scale ile
/// verilir — glif kendisi tamamen statik (repeatForever YOK).
struct FighterGlyph: View {
    let accent: Color
    var breathing: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Gövde — kılıç kapsülü
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.9), accent.opacity(0.45)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: w * 0.28, height: h * 0.78)

                // Omuz çizgisi
                Capsule()
                    .fill(accent.opacity(0.6))
                    .frame(width: w * 0.9, height: h * 0.07)
                    .offset(y: -h * 0.22)

                // Baş noktası
                Circle()
                    .fill(accent)
                    .frame(width: w * 0.34, height: w * 0.34)
                    .offset(y: -h * 0.42)
            }
            .frame(width: w, height: h)
        }
    }
}
