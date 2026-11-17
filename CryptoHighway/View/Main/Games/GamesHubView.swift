//
//  GamesHubView.swift
//  CryptoHighway
//
//  Faz A — GAME MODULES vitrini. Üç modül kartı: aktif olan canlı
//  (DŌJŌ), olmayanlar "IN FORGING" sessiz placeholder — tarih vaadi
//  YOK, sahte yakında-baskısı YOK (guardrail). RDL vitrin dili
//  (IdentityLinesRail kalıbı: koyu kart + accent hairline + mono eyebrow).
//

import SwiftUI

struct GamesHubView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @ObservedObject private var arenaVM = FightArenaViewModel.shared
    /// 19.7 · Clash/Rift kartları sunucu bayrağına bağlı — bayrak yenilenince yeniden çizilsin.
    @ObservedObject private var remoteFlags = RemoteConfigManager.shared

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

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
                    VStack(spacing: normalizeHeight(12)) {
                        // Vitrin girişi — modüllerin tek cümlelik felsefesi.
                        VStack(spacing: normalizeHeight(4)) {
                            Text(AppLocale.t("games.hub.title"))
                                .foregroundStyle(Color.rdlSoluk)
                                .rdlYazi(.bolum)
                            Text(AppLocale.t("games.hub.subtitle"))
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.bottom, normalizeHeight(6))

                        if arenaVM.isAvailable {
                            dojoCard
                        }

                        // 🔴 CLASH BU LİSTEDE YOKTU — ve ölçüm karesi gösterdi
                        // (`karne/probe/gameshub.png`, 2026-08-28). Ekranın adı
                        // "OYUN MODÜLLERİ"; Clash bir oyun modülü ve tek girişi
                        // yan menüdeydi. Oyun arayan oyuncu buraya gelir ve
                        // olmayan bir şeyi aramaya devam eder.
                        if FeatureGate.clashSurfaceEnabled {
                            clashCard
                        }

                        // Onay 288 G22: kart BTC Fall'u açar → ad modülün kendi tablosundan
                        // («BTC FALL», iki dilde aynı; MergeFall yalnız kod adı).
                        SKBtcFallHubKarti(
                            title: SKBtcFallMetin.t("btcfall.play.title"),
                            subtitle: AppLocale.t("games.mergefall.subtitle"),
                            icon: "square.stack.3d.down.forward"
                        )
                        // 🔴 MINERIFT ARTIK "DÖVÜLÜYOR" DEĞİL — mod tamamlandı
                        // (sunucu + bu istemci). Ama bayrak kapalıyken kart
                        // ESKİ hâlinde kalır: *açılmamış sistem yüzey olamaz*,
                        // ve "dövülüyor" o hâlin DÜRÜST cümlesidir.
                        if FeatureGate.riftSurfaceEnabled {
                            riftCard
                        } else {
                            forgingCard(
                                title: "MINERIFT",
                                subtitle: AppLocale.t("games.minerift.subtitle"),
                                icon: "diamond"
                            )
                        }

                        Spacer().frame(height: normalizeHeight(40))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
            }
        }
        .navigationTitle("Game Modules")
        .navigationBarTitleDisplayMode(.inline)
        .pageTitle(AppLocale.t("page.games"))
        .onAppear { arenaVM.fetchIfStale() }
    }

    // MARK: - DŌJŌ (canlı modül)

    /// MINERIFT kartı — `dojoCard`/`clashCard` grameri AYNEN.
    private var riftCard: some View {
        Button {
            hapticFeedback()
            router.pushRift()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack {
                    Text(AppLocale.t("games.hub.rift"))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .rdlYazi(.bolum)
                    Spacer()
                    BrandChip(AppLocale.t("LIVE"), accent: Color.brandCyan)
                }
                Text(AppLocale.t("etiket.minerift"))
                    .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(3)
                Text(AppLocale.t("rift.subtitle"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Spacer()
                    Text(AppLocale.t("etiket.enter"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(Color.brandCyan)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(9), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.rdlKart))
            .overlay(
                RoundedRectangle(cornerRadius: normalizeWidth(12))
                    .stroke(Color.brandCyan.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    /// CLASH kartı — `dojoCard`ın grameri AYNEN; yeni bir kart dili icat
    /// edilmedi (RDL: *"tek yerden ayarlanamayan arayüz tek yerden
    /// iyileştirilemez"*).
    private var clashCard: some View {
        Button {
            hapticFeedback()
            router.pushClashLobby()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack {
                    Text(AppLocale.t("games.hub.clash"))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .rdlYazi(.bolum)
                    Spacer()
                    BrandChip(AppLocale.t("LIVE"), accent: Color.brandCyan)
                }
                Text(AppLocale.t("etiket.clash"))
                    .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(3)
                Text(AppLocale.t("clash.lobby.subtitle"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Spacer()
                    Text(AppLocale.t("etiket.enter"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(Color.brandCyan)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(9), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalizeWidth(12))
                    .fill(Color.rdlKart)
            )
            .overlay(
                RoundedRectangle(cornerRadius: normalizeWidth(12))
                    .stroke(Color.brandCyan.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    private var dojoCard: some View {
        Button {
            hapticFeedback()
            router.pushFightArenaGate()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack {
                    Text(AppLocale.t("games.hub.fightArena"))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .rdlYazi(.bolum)
                    Spacer()
                    BrandChip(AppLocale.t("LIVE"), accent: Color.brandCyan)
                }

                Text("DŌJŌ")
                    .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(3)

                Text(AppLocale.t("gamesHub.sub"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: normalizeWidth(8)) {
                    if let daily = arenaVM.home?.daily {
                        // ZERO LAW (Doktrin 2. Kural) — "TODAY 0/3" yerine
                        // durumun kendisi: hepsi açık. Sayı uydurulmaz,
                        // yalnız sıfır glifi kalkar.
                        let used = min(daily.fullSlotsUsed, daily.fullSlots)
                        Text(used > 0
                             ? String(format: AppLocale.t("games.bouts.used"), "\(used)", "\(daily.fullSlots)")
                             : String(format: AppLocale.t("games.bouts.allOpen"), "\(daily.fullSlots)"))
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.satir)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Text(AppLocale.t("etiket.enter"))
                            .rdlYazi(.bolum)
                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(9), weight: .black))
                    }
                    .foregroundStyle(Color.brandCyan)
                }
            }
            .padding(normalize(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlKart)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(Color.brandCyan.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - IN FORGING (sessiz placeholder — vaat yok, baskı yok)

    private func forgingCard(title: String, subtitle: String, icon: String) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            // X311 · G22 (`tur2/66`): kilitli modül kartı TEK rol — MERGEFALL'ın
            // kartı (`SKBtcFallHubKarti.dovuluyor`) rolden çizer, bu kart sabit
            // puntoyla (13 mono · 11 Inter) çiziyordu; iki kart başlığı iki boyda
            // görünüyordu. Yazı rolden: ad `.satir`, alt satır `.bilgi`, glif `.callout`.
            Image(systemName: icon)
                .font(.callout.weight(.medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .frame(width: normalize(36), height: normalize(36))

            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: title)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .skTekSatir()
                Text(verbatim: subtitle)
                    .rdlYazi(.bilgi)
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            Spacer()

            Text(AppLocale.t("games.hub.inForging"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                // Kilitli modül de bir KART: malzeme tam, kenar temanın hairline'ı
                // (`rdlCizgi` = M0 `--line`). Kart α0,6 + beyaz α0,06 kenar Simple'da
                // görünmez oluyordu (E1-4 karesi); sönüklük yazının α'sında kalır.
                .fill(Color.rdlKart)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(Color.rdlCizgi, lineWidth: 1)
                )
        )
    }
}
