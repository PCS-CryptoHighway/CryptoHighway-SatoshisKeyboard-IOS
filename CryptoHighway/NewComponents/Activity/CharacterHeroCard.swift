//
//  CharacterHeroCard.swift
//  CryptoHighway
//
//  Activity KALBİ — bağ kurulan "evim" hero'su (kullanıcı: Activity hiçbir şey
//  hissettirmiyor, baştan yarat; üçü bir arada). Üç bağ ekseni tek panelde:
//   1. KARAKTER — büyük avatar + doktrin unvanın (STILL HAND/STORMBORN/UNBROKEN)
//      + felsefe satırın. "Kendi karakterime baktım."
//   2. KOLEKSİYON — kuşandığın hattın item'ları (Ryu-skin loadout'un) sıralı;
//      sahip olduklarn parlar, eksikler silüet. "Topladıkça büyüyen kimlik."
//   3. YOLCULUK — streak günü + P1X; kimlik seti ilerlemesi (N/5).
//  Arka planda doktrin DÜNYASI (FocusChamberEnvironment) → "kendi dünyamdayım".
//
//  Kuşanılmamış oyuncuda nötr (RONIN) — davet edici, sessiz. repeatForever YOK
//  (tek-atış giriş orkestrasyonu). LFA mekaniğine/tap zone'a temassız.
//

import SwiftUI

struct CharacterHeroCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    // Mastery strand kimliği — oyuncunun İLK yerleşmiş dominant strand'ı (origin).
    // Dominant davranış zamanla kayarsa yolculuğu anlatmak için hatırlanır (birikim).
    @AppStorage("mastery.originStrand.v1") private var originStrandRaw: String = ""

    // Mastery record — statik unvanı GERÇEK biriken başarıya bağlar
    // (achievements unlocked). Leaf-local; recompute idempotent (one-shot
    // @AppStorage guard), AchievementsTeaserCard ile aynı pattern.
    @StateObject private var achVM = AchievementsViewModel()

    @State private var avatarIn: CGFloat = 0.7
    @State private var titleIn = false
    @State private var loadoutIn = false
    @State private var bloom: CGFloat = 0

    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var accent: Color { worn?.accent ?? .brandCyan }
    // 🔴 AYNI EKRAN İKİ ŞEY SÖYLÜYORDU (2026-09-13, karne/probe/activity.png).
    //    Üst şerit "DAY ONE" yazarken bu kart "🔥 1 DAY" yazıyordu — tek
    //    karede, birbirinin 60 punto altında. Sebep: şerit `DurustSeri`den
    //    geçiyordu, bu kart `currentStreak`i HAM okuyordu ve sunucu seriyi
    //    bir sonraki oyuna kadar sıfırlamadığı için sayaç BAYATTI.
    //    ⇒ Kural altıncı kez elle yazılmadı; tek yerden okunuyor.
    // 🔴 OKUNAMAYAN SAYI 0 BASILMAZ (2026-10-08): `nil` = ilerleme henüz
    //    okunmadı → pil "—" der, "DAY ONE" (sıfır sözü) değil.
    private var streak: Int? {
        guard let p = signalVM.signalProgress else { return nil }
        return DurustSeri.gosterilecek(sayac: p.currentStreak, sonAktifISO: p.lastActiveDate)
    }
    private var username: String { authVM.user?.username ?? "" }
    private var p1x: String {
        // GEREK-0864 + GEREK-0084: bakiye bir FACT'tir, kısaltılmaz, oyuncunun
        // lehine yuvarlanmaz. dalga-8 (h.34 + KARAR 52): P1X → sanal $ (÷100;
        // P1X tam sayı cent'tir, yuvarlama yok) — "$43,978,280,630.12".
        // Cüzdan okunmadıysa `dolar(String?)` "—" basar ("$0.00" uydurulmaz).
        P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: AppLocale.paraDili)
    }

    /// Kuşanılan hattın 5 item'ı — sahip olma durumuyla (Ryu-skin loadout).
    private var loadout: [(code: String, imageUrl: String?, owned: Bool)] {
        guard let worn else { return [] }
        let ownedMap = Dictionary(
            userVM.userItems.filter { $0.quantity > 0 }.map { ($0.itemCode, $0.imageUrl) },
            uniquingKeysWith: { a, _ in a }
        )
        return worn.codes.map { code in
            (code: code, imageUrl: ownedMap[code], owned: ownedMap[code] != nil)
        }
    }
    private var ownedCount: Int { loadout.filter { $0.owned }.count }
    private var title: String { worn?.title ?? "RONIN" }
    /// 5/5 set — unvan KAZANILDI (brandGold conferral; guardrail 2 kilidi).
    private var isEarned: Bool { worn != nil && ownedCount == 5 }

    /// Set-Progress Bridge — kuşandığın doktrini KAZANMAYA ne kadar YAKINSIN
    /// (yaklaşma anticipation'ı — Investiture'ın tersi: varış değil, EŞİĞE
    /// yaklaşma). GERÇEK ownedCount + worn.title; 3-4/5'te "N relics from THE X"
    /// ile investiture seremonisine ÇEKER. worn accent (KAZANILMAMIŞ → brandGold
    /// DEĞİL, compliance). 5/5 earned ya da <3/5 → mevcut discovery hint (nötr).
    private var loadoutFooter: (text: String, isBridge: Bool) {
        if let worn, ownedCount >= 3, ownedCount < 5 {
            let remain = 5 - ownedCount
            return (AppLocale.plural("relic.bridge", remain, worn.title), true)
        }
        // B0 ÖLÜ KOMUT FIX (2026-08-16): kuşanmamış oyuncuya — yani ölçüme göre
        // hesapların %92'sine — "EQUIP TO CHANGE YOUR PATH" yazıyordu. Kuşanacak
        // hiçbir şeyi olmayan birine kuşanmasını söylemek ÖLÜ KONTROL sınıfıdır
        // (basılamayan butonu işaret etme yasağı).
        //
        // Yerine MEKANİZMA UYDURULMADI (relic'lerin edinme yolu bu turda kanıtla
        // doğrulanamadı; prod'da 162 doktrin item kaydı var ama kanal kesin
        // ölçülemedi) — yalnız DURUM söylenir. Yolu, hemen altındaki davet
        // cümlesi zaten söylüyor: "Earn a doctrine — become the Still Hand…"
        if worn == nil {
            return (AppLocale.t("identity.loadout.footer.unsworn"), false)
        }
        return (AppLocale.t("identity.loadout.footer.equip"), false)
    }
    /// Rank standing: kuşanmamış → UNSWORN; kuşanmış ama eksik → ASPIRANT
    /// (mantoyu henüz kazanmadın); 5/5 → ◆ THE ◆ (dünya adını bilir).
    private var rankEyebrow: String {
        guard worn != nil else { return AppLocale.t("hero.rank.unsworn") }
        return AppLocale.t(isEarned ? "hero.rank.earned" : "hero.rank.aspirant")
    }

    // Strand kimlik epithet'leri — her strand'ın achievement DNA'sından türer
    // (chain/flame/forge/vault/relic). Jenerik sayaç değil, davranışın ADI.
    private var strandEpithet: [AchievementCategory: String] {
        [.combat: AppLocale.t("hero.epithet.combat"),
         .streak: AppLocale.t("hero.epithet.streak"),
         .forge:  AppLocale.t("hero.epithet.forge"),
         .wealth: AppLocale.t("hero.epithet.wealth"),
         .collector: AppLocale.t("hero.epithet.collector")]
    }
    // Yolculuk anlatısı için kısa strand adı (origin → now).
    private var strandShort: [AchievementCategory: String] {
        [.combat: AppLocale.t("hero.strand.combat"), .streak: AppLocale.t("hero.strand.streak"),
         .forge: AppLocale.t("hero.strand.forge"), .wealth: AppLocale.t("hero.strand.wealth"),
         .collector: AppLocale.t("hero.strand.collector")]
    }

    /// Dominant strand — oyuncunun EN ÇOK sınav geçtiği kategori (çok-sinyal:
    /// 5 strand karşılaştırılır). Tie-break sabit öncelik (combat>streak>forge>
    /// wealth>collector) ile deterministik. 0 açıksa nil.
    private var dominantStrand: (cat: AchievementCategory, count: Int)? {
        let order: [AchievementCategory] = [.combat, .streak, .forge, .wealth, .collector]
        var best: (AchievementCategory, Int)? = nil
        for cat in order {
            let c = achVM.unlockedCount(for: cat)
            if c > (best?.1 ?? 0) { best = (cat, c) }
        }
        guard let best, best.1 > 0 else { return nil }
        return (cat: best.0, count: best.1)
    }

    /// GERÇEK ustalık kimliği — jenerik sayaç DEĞİL, oyuncunun DAVRANIŞINI adlandırır.
    /// Çok-sinyal (dominant strand = 5 kategori karşılaştırması) + anlatı (davranışın
    /// epithet'i) + birikim (dominant strand İLK origin'inden kaydıysa yolculuğu
    /// hatırlar → "dünya SENİN HİKÂYENİ bilir + HATIRLAR"). Dominant strand ≥2 sınav
    /// olmadan "usta" değilsin → jenerik ilerleme (milestone hissi korunur).
    private var masteryRecord: String? {
        // Kuşanılmamışta da görünür (RONIN altında nötr accent) — "dünya NE
        // YAPTIĞINI bilir" doktrin şartına bağlı değil; veri GERÇEK achievement.
        guard achVM.totalUnlocked > 0 else { return nil }
        guard let dom = dominantStrand, dom.count >= 2,
              let epithet = strandEpithet[dom.cat] else {
            return String(format: AppLocale.t("hero.trials.passed"), achVM.totalUnlocked, achVM.totalCount)
        }
        // Origin kayıtlı ve dominant KAYDIYSA → yolculuk (dünya nereden yükseldiğini
        // hatırlar); aksi halde saf ustalık unvanı.
        if let origin = AchievementCategory(rawValue: originStrandRaw),
           origin != dom.cat,
           let from = strandShort[origin], let now = strandShort[dom.cat] {
            return String(format: AppLocale.t("chronicle.rose"), from, now)
        }
        return epithet
    }

    /// GERÇEK deeds ledger — kimliğin biriken HİKÂYESİ tek yüzeyde. Statik unvanı
    /// oyuncunun kendi yüksek-su-işaretlerine bağlar: en uzun nöbet, en derin
    /// chain, zirve efor, toplam oyun. Dördü de all-time rekor (yalnız yükselir) →
    /// "dünya SENİN HİKÂYENİ hatırlar". Her segment yalnız gerçek backend değeri
    /// >0 ise (signalProgress); veri yoksa segment yok. Çok-sinyal birikim = tek
    /// stat değil bir sicil. Backend alanları StreakHubView ile aynı kaynak.
    private var chronicle: [Deed] {
        // Kuşanılmamışta da görünür — deeds GERÇEK signalProgress rekorları;
        // anıt nötr brandCyan (accent fallback), gold yalnız 5/5 (isEarned).
        guard let sp = signalVM.signalProgress else { return [] }
        var deeds: [Deed] = []
        if sp.longestStreak > 0 {
            deeds.append(Deed(key: "watch", icon: "flame.fill",
                              value: "\(sp.longestStreak)", label: AppLocale.t("chronicle.dayWatch"), raw: sp.longestStreak))
        }
        if let c = sp.longestChainCount, c > 0 {
            deeds.append(Deed(key: "chains", icon: "link",
                              value: "\(c)", label: AppLocale.t("chronicle.chains"), raw: c))
        }
        // SENSEI MEMORY → CHRONICLE — tüm-zamanların combo zirvesi (lfaPeakCombo;
        // LFAPlayView/LFAOmegatsuResultHost yazar, burada SALT-OKUNUR — LFA-freeze
        // korunur). Erken oyuncunun İLK kırılabilir rekoru anıtta görünür olur.
        let combo = UserDefaults.standard.integer(forKey: "lfaPeakCombo")
        if combo > 0 {
            deeds.append(Deed(key: "combo", icon: "scope",
                              value: formatToShortNumber(combo, dil: AppLocale.paraDili), label: AppLocale.t("chronicle.peakCombo"), raw: combo))
        }
        if let a = sp.bestPeakAps, a > 0 {
            let ap = Int(a.rounded(.down))   // GEREK-0864 — rozetle AYNI yön
            deeds.append(Deed(key: "aps", icon: "bolt.fill",
                              value: "\(ap)", label: AppLocale.t("chronicle.peakAps"), raw: ap))
        }
        if sp.totalExecutions > 0 {
            deeds.append(Deed(key: "plays", icon: "circle.hexagongrid.fill",
                              value: formatToShortNumber(sp.totalExecutions, dil: AppLocale.paraDili), label: AppLocale.t("chronicle.plays"), raw: sp.totalExecutions))
        }
        return deeds
    }

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            // Doktrin etiketi + unvan (büyük, karakter kimliği).
            VStack(spacing: normalizeHeight(2)) {
                Text(rankEyebrow)
                    .foregroundStyle((isEarned ? Color.brandGold : accent).opacity(isEarned ? 0.85 : 0.75))
                    .rdlYazi(.satir)
                Text(title)
                    .font(.inter(normalize(32), weight: .black))
                    // 5/5'te unvan brandGold'a KONFER olur (frame zaten gilded) —
                    // "dünyanın adını bildiği an"; aksi halde nötr + accent glow.
                    .foregroundStyle(isEarned ? Color.brandGold : Color.rdlMetin)
                    .shadow(color: (isEarned ? Color.brandGold : accent).opacity(0.5), radius: normalize(14))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                // GERÇEK ustalık kaydı — "dünya NE YAPTIĞINI bilir": statik
                // unvanın altında biriken sınav sayısı (achievements unlocked).
                // brandGold yalnız 5/5 kazanılmışta; aksi halde worn accent.
                if let masteryRecord {
                    Text(masteryRecord)
                        .foregroundStyle((isEarned ? Color.brandGold : accent).opacity(0.7))
                        .rdlYazi(.satir)
                        .contentTransition(.numericText())
                }
            }
            .opacity(titleIn ? 1 : 0)
            .offset(y: titleIn ? 0 : normalizeHeight(-6))

            // Avatar — doktrin halkasında, aura ile (karakter present).
            // İŞLEV #6 — portre ölü yüzey değil: tap → Profile.
            Button {
                hapticFeedback()
                SFXManager.shared.playEnhanced(.tab, haptic: .light)
                router.pushProfile(context: .terminal)
            } label: {
                avatar
            }
            .buttonStyle(ScaleButtonStyle())

            // @username
            Text(username.isEmpty ? " " : "@\(username)")
                .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .semibold))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .tracking(1)
                .opacity(titleIn ? 1 : 0)

            // Stats — streak + P1X (yolculuk).
            HStack(spacing: normalizeWidth(20)) {
                // İŞLEV #6 — kimlik kartının kapıları: her stat kendi salonuna
                // götürür (DNA'ya dokunulmaz — yalnız gesture katmanı).
                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.tab, haptic: .light)
                    router.pushStreakHub()
                } label: {
                    // ZERO LAW (Doktrin 2. Kural) — kimlik kartının yolculuk
                    // pili yeni oyuncuda "0 DAYS" diyordu. Sayaç başlamadıysa
                    // rakam değil kelime: "DAY ONE". Aynı iki-parçalı layout
                    // (value + unit) kullanıldığı için sıçrama yok; sahte
                    // sayı da yok (streak 1 gösterilmiyor).
                    // Görsel tur 2026-08 — tekil/çoğul: "1 DAYS" hero yüzeyinde
                    // dilbilgisi kusuruydu; 1 → "DAY", n>1 → "DAYS".
                    // dil-rol 10-07: ZeroLaw sözü ve gün birimi seçili dilde
                    // (TR "İLK GÜN" / "3 GÜN"); kelime ZeroLaw'dan bölünür.
                    // Okunmadıysa (`streak == nil`) "—", birim yok, ses "soruluyor".
                    statPill(icon: "flame.fill",
                             value: streak.map { $0 > 0 ? "\($0)" : ZeroLaw.dayOneParcalari.ust } ?? ZeroLaw.unknownTight,
                             unit: streak.map { $0 > 0 ? AppLocale.plural("hero.streak.unit", $0) : ZeroLaw.dayOneParcalari.alt } ?? "")
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(streak.map { ZeroLaw.daysVoice($0) } ?? AppLocale.t("sk.m3.durum.soruluyor"))
                }
                .buttonStyle(ScaleButtonStyle())

                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.tab, haptic: .light)
                    router.pushWallet()
                } label: {
                    statPill(icon: "seal.fill", value: p1x, unit: "")
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .opacity(titleIn ? 1 : 0)

            // THE CHRONICLE — kimliğin biriken deeds sicili tek yerde: en uzun
            // nöbet · en derin chain · zirve efor · toplam oyun. Her biri all-time
            // yüksek-su-işareti; "dünya SENİN HİKÂYENİ hatırlar". >=2 gerçek deed
            // varsa dokunur (tek stat 'rekor' hissi vermez).
            if chronicle.count >= 2 {
                // İŞLEV #6 — Chronicle anıtı kayıt salonuna açılır. Button dış
                // sarmalayıcıdır; kazıma DNA'sına ve iç hit-testing'e dokunulmaz.
                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.tab, haptic: .light)
                    router.pushUserStats()
                } label: {
                    DeedsMonument(deeds: chronicle, accent: accent, isEarned: isEarned)
                }
                .buttonStyle(ScaleButtonStyle())
                .opacity(titleIn ? 1 : 0)
            }

            // Loadout — kuşandığın item'lar (Ryu-skin) + set ilerlemesi.
            // W8 (F4.2/7) — kuşanma şartı KALKTI: 5 kilitli slot silüeti nötr
            // oyuncunun merdivenidir (satırın kendisi zaten ZeroLaw + nötr
            // accent ile iki hâli de konuşuyor; slotView kilit silüeti çizili
            // duruyordu, yalnız ulaşılamazdı). Kimlik merdiveni B0 basamağı.
            loadoutRow

            // Doktrin felsefesi.
            if let line = worn?.doctrineLine {
                Text(line)
                    .font(.inter(normalize(11), weight: .medium))
                    .italic()
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(20))
                    .opacity(loadoutIn ? 1 : 0)
            } else {
                // [K] unvanlar (Still Hand/Stormborn/Unbroken) EN kalır;
                // taşıyıcı cümle anahtarlandı (F3.1 [K]/[Ç] yasası).
                Text(AppLocale.t("identity.loadout.cta.earn"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
                    .opacity(loadoutIn ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(20))
        .padding(.horizontal, normalizeWidth(16))
        .background(panel)
        // Blok 263 — ağ çağrıları ilk kuruluş turundan sonraki tura (`.task`);
        // 219/263 izinde `SignalViewModel.isProgressLoading.setter` o turda 13 ms.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            signalVM.fetchSignalProgress()
            userVM.getUserItems()
        }
        .onAppear {
            achVM.recompute(userVM: userVM, signalVM: signalVM)
            stampOriginStrandIfNeeded()
            startEntry()
        }
        // Denetim fix (HIGH, build 206) — recompute yalnız onAppear'daydı ve async
        // fetch'lerden ÖNCE koşuyordu: soğuk açılışta strand epithet / masteryRecord /
        // origin-stamp BOŞ kalıyordu. Veri gelince yeniden hesapla (recompute
        // idempotent — per-id one-shot guard kutlama tekrarını zaten engelliyor).
        .onChange(of: signalVM.signalProgress?.currentStreak ?? -1) { _, _ in
            achVM.recompute(userVM: userVM, signalVM: signalVM)
            stampOriginStrandIfNeeded()
        }
        .onChange(of: userVM.userItems.count) { _, _ in
            achVM.recompute(userVM: userVM, signalVM: signalVM)
            stampOriginStrandIfNeeded()
        }
    }

    // MARK: - Avatar (doktrin halkası + aura)

    private var avatar: some View {
        // PRESTIGE FRAME — portre çerçevesi rank'la YÜKSELİR: hairline (unsworn) →
        // doktrin ring (sworn) → gilded double-ring + 4 köşe gem (5/5 set-complete).
        // Portre bir resim değil, KAZANILMIŞ bir taht olur (MLBB/WR rank-frame dili).
        let isPrestige = ownedCount == 5          // set 5/5 — kazanılmış zirve (brandGold)
        let drawIn = Double(min(1, max(0, (avatarIn - 0.7) / 0.3)))   // giriş çizim ilerlemesi
        let strokeStyle = isPrestige
            ? LinearGradient(colors: [.brandGold, accent, .brandGold], startPoint: .top, endPoint: .bottom)
            : LinearGradient(colors: [accent, accent.opacity(0.3)], startPoint: .top, endPoint: .bottom)
        let strokeWidth: CGFloat = worn == nil ? normalize(1.5) : (isPrestige ? normalize(3) : normalize(2.5))

        return ZStack {
            // Aura bloom — AAA-ölçek: büyük, sinematik (girişte açılıp söner).
            Circle()
                .fill(RadialGradient(colors: [accent.opacity(0.45 * Double(1 - bloom)), accent.opacity(0.12 * Double(1 - bloom)), .clear], center: .center, startRadius: 0, endRadius: normalize(96)))
                .frame(width: normalize(180), height: normalize(180))
                .scaleEffect(0.6 + bloom)
                .allowsHitTesting(false)

            // Doktrin halka çemberi — kimlik çerçevesi (MLBB rank-frame ölçeği).
            Circle()
                .strokeBorder(accent.opacity(0.25), lineWidth: 1)
                .frame(width: normalize(126), height: normalize(126))
                .scaleEffect(avatarIn)

            // PRESTIGE 5/5 — gilded dış double-ring + 4 köşe gem (girişte çizilir).
            if isPrestige {
                Circle()
                    .strokeBorder(
                        LinearGradient(colors: [.brandGold, accent, .brandGold], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: normalize(1.5)
                    )
                    .frame(width: normalize(136), height: normalize(136))
                    .scaleEffect(avatarIn)
                    .shadow(color: Color.brandGold.opacity(0.5), radius: normalize(10))
                    .opacity(drawIn)

                ForEach(0..<4, id: \.self) { i in
                    FrameMogCornerGem(color: .brandGold, size: normalize(7))
                        .offset(y: -normalize(68))
                        .rotationEffect(.degrees(Double(i) * 90 + 45))
                        .scaleEffect(avatarIn)
                        .opacity(drawIn)
                        .shadow(color: Color.brandGold.opacity(0.6), radius: normalize(4))
                }
            }

            Avatar(imageName: authVM.user?.avatarUrl ?? "", frame: 104, showBadge: false)
                .overlay(
                    Circle().strokeBorder(strokeStyle, lineWidth: strokeWidth)
                        .frame(width: normalize(112), height: normalize(112))
                )
                .overlay(
                    // DALGA 4 — Activity hero nefesi (izinli 3 noktadan biri):
                    // halkanın dış aylası 4.0s periyotla ±%2 sınıfında soluk
                    // alır. Sürücü tek (kapılar içinde); kapalıyken animasyon
                    // kurulmaz — statik ayla (faz 0.5 = opaklık 0.10).
                    // X361 · KATMAN KİPİ (543-b emsali): eski `AmbientBreath { breath in
                    // Circle().strokeBorder(renk.opacity(0.10 + (breath − 0.5) × 0.10), lineWidth: 3) }`
                    // 20 fps `TimelineView` gövdesiydi — Activity boştayken ana iş parçacığının TEK kare
                    // sürücüsü (ölçüm `TF-2017-kanit/x361-activity-bosta/`). Aynı çizim, aynı uçlar
                    // (0.05 ↔ 0.15), aynı faz ve kapılar; opaklığı Core Animation sürer, kare başına
                    // SwiftUI gövdesi yok. Dokunuş almaz (eskisi gibi `allowsHitTesting(false)`).
                    AmbientNabiz(screenKey: "activity.heroRing",
                                 renk: isPrestige ? Color.brandGold : accent,
                                 bicim: .cember(cizgi: 3, dip: 0.05, tepe: 0.15),
                                 cap: normalize(120))
                        .allowsHitTesting(false)
                )
                .shadow(color: (isPrestige ? Color.brandGold : accent).opacity(0.6), radius: normalize(20))
                .scaleEffect(avatarIn)
        }
        .frame(height: normalize(128))
    }

    // MARK: - Loadout row (Ryu-skin — kuşandığın item'lar)

    private var loadoutRow: some View {
        Button {
            hapticFeedback()
            SFXManager.shared.playEnhanced(.tab, haptic: .light)
            router.pushLFACoreSettings()   // equip ekranı → doktrin buradan değişir
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                HStack {
                    Text(AppLocale.t("activity.hero.loadout"))
                        .foregroundStyle(accent.opacity(0.8))
                        .rdlYazi(.satir)
                    Spacer()
                    // Doktrin değiştirmenin keşfi — "equip → change your path".
                    // ZERO LAW — koleksiyon hiç başlamadıysa "0/5" değil kelime.
                    Text(ownedCount > 0 ? "\(ownedCount)/5" : ZeroLaw.notYet)
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                        .foregroundStyle(ownedCount == 5 ? Color.brandGold : Color.rdlSolukIkincil)
                        .accessibilityLabel(ownedCount > 0
                            ? AppLocale.plural("a11y.relics.owned", ownedCount, 5)
                            : AppLocale.t("a11y.relics.zero"))
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(8), weight: .bold))
                        .foregroundStyle(accent.opacity(0.6))
                }

                HStack(spacing: normalizeWidth(8)) {
                    ForEach(Array(loadout.enumerated()), id: \.offset) { i, slot in
                        slotView(slot)
                            .opacity(loadoutIn ? 1 : 0)
                            .scaleEffect(loadoutIn ? 1 : 0.7)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.35 + Double(i) * 0.06), value: loadoutIn)
                    }
                }

                // Yakınken investiture'a çeken anticipation; aksi halde discovery.
                Text(loadoutFooter.text)
                    .font(.system(size: normalize(7), weight: loadoutFooter.isBridge ? .black : .bold, design: .monospaced))
                    .foregroundStyle(loadoutFooter.isBridge ? accent.opacity(0.85) : Color.rdlSolukIkincil.opacity(0.7))
                    .tracking(1.5)
                    .opacity(loadoutIn ? 1 : 0)
            }
            .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
        }
        .buttonStyle(ScaleButtonStyle())
        .padding(.top, normalizeHeight(2))
    }

    @ViewBuilder
    private func slotView(_ slot: (code: String, imageUrl: String?, owned: Bool)) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(slot.owned ? accent.opacity(0.12) : Color.rdlGirdi.opacity(0.42))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(slot.owned ? accent.opacity(0.6) : Color.rdlSolukIkincil.opacity(0.2), lineWidth: 1)
                )
                .frame(width: normalize(48), height: normalize(48))
                .shadow(color: slot.owned ? accent.glowShadow() : .clear, radius: normalize(5))

            if slot.owned {
                ItemIcon(itemCode: slot.code, imageUrl: slot.imageUrl, size: normalize(34))
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: normalize(12), weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil.opacity(0.4))
            }
        }
    }

    private func statPill(icon: String, value: String, unit: String) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: icon)
                .font(.system(size: normalize(12), weight: .bold))
                .foregroundStyle(accent)
            Text(value)
                .font(.monoOlcekli(normalize(16), relativeTo: .footnote, weight: .black))
                .foregroundStyle(Color.rdlMetin)
                .contentTransition(.numericText())
                // GEREK-0084 — tam bakiye sığmazsa küçülür, kısalmaz.
                .lineLimit(1)
                .minimumScaleFactor(0.55)
            // Birimi değerin kendisinde taşıyan pill (sanal $) birim yazmaz.
            if !unit.isEmpty {
                Text(unit)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)
            }
        }
    }

    // MARK: - Panel (doktrin-çerçeveli premium kap)

    private var panel: some View {
        RoundedRectangle(cornerRadius: normalize(24), style: .continuous)
            .fill(
                LinearGradient(colors: [Color.deepNavy.opacity(0.45), Color.bgDeepEnd.opacity(0.45)], startPoint: .top, endPoint: .bottom)
            )
            .overlay(
                RoundedRectangle(cornerRadius: normalize(24), style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [accent.opacity(0.55), accent.opacity(0.05)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    )
            )
            .shadow(color: accent.opacity(0.18), radius: normalize(18), y: normalize(8))
            .shadow(color: Color.rdlGolge(0.35), radius: normalize(12), y: normalize(5))
    }

    /// Origin strand'ı tek sefer stamp'ler — dominant davranış yerleştiğinde
    /// (≥2 sınav) "nereden yükseldiğini" kaydeder. Sonradan dominant kayarsa
    /// masteryRecord yolculuğu anlatır. Idempotent (bir kez yazılır).
    private func stampOriginStrandIfNeeded() {
        guard originStrandRaw.isEmpty, let dom = dominantStrand, dom.count >= 2 else { return }
        originStrandRaw = dom.cat.rawValue
    }

    private func startEntry() {
        avatarIn = 0.7; titleIn = false; loadoutIn = false; bloom = 0
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { avatarIn = 1 }
        withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { bloom = 1 }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.12)) { titleIn = true }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.3)) { loadoutIn = true }
    }
}

/// Tek kazıma nişanı — GERÇEK all-time yüksek-su-işaretinden türer
/// (signalProgress). Satın-alınan hiçbir şey nişan eklemez. raw = snapshot
/// diff için tam sayı (yeni rekor tespiti).
private struct Deed {
    let key: String    // kalıcı snapshot anahtarı (watch/chains/aps/plays)
    let icon: String   // rune (SF Symbol)
    let value: String  // taşa oyulan değer
    let label: String  // nişan adı
    let raw: Int       // snapshot diff için tam sayı yüksek-su değeri
}

/// THE CHRONICLE — statik metin string'i yerine büyüyen bir DEEDS ANITI. Her
/// all-time yüksek-su-işareti (en uzun nöbet · en derin chain · zirve efor ·
/// toplam oyun) taş kaide üstünde kazınmış bir nişan olur; deed sayısı arttıkça
/// anıt fiziksel olarak BÜYÜR (daha çok kazıma bandı = daha uzun panel + daha
/// geniş kaide). Yeni bir rekor kırıldığında (UserDefaults per-deed snapshot
/// diff — ThroneReignLedger disiplini) ilgili nişan tek-atış 'çizilme' + accent
/// parıltısıyla oturur (EffectsSettings.glowOn gate; repeatForever YOK →
/// onDisappear snap). 5/5 kuşanılmışta (isEarned) anıt brandGold gild olur;
/// aksi halde worn accent (satın-alınana ASLA gold). İlk ziyaret yalnız tabanı
/// tohumlar (sahte 'yeni rekor' patlaması yok). Leaf-izole, tap-zone'a temassız.
private struct DeedsMonument: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let deeds: [Deed]
    let accent: Color
    let isEarned: Bool

    // Yeni yüksek-su-işaretinde tek-atış çizilme — hangi deed yükseldi + parıltı.
    @State private var carveKey: String?
    @State private var carveGlow: CGFloat = 0
    @State private var appeared = false

    private let kPrefix = "chronicle.hw."   // per-deed all-time snapshot tabanı
    private var monumentColor: Color { isEarned ? .brandGold : accent }

    var body: some View {
        VStack(spacing: normalizeHeight(6)) {
            Text(AppLocale.t("activity.hero.chronicle"))
                .foregroundStyle(monumentColor.opacity(0.7))
                .rdlYazi(.satir)

            VStack(spacing: 0) {
                // Kazıma bantları — taş panelde yükselen sütun (deed = kazınmış nişan).
                VStack(spacing: 0) {
                    ForEach(Array(deeds.enumerated()), id: \.element.key) { i, deed in
                        if i > 0 {
                            IdentityCircuitLine()
                                .stroke(monumentColor.opacity(0.16),
                                        style: StrokeStyle(lineWidth: 1, dash: isEarned ? [] : [2, 3]))
                                .frame(height: 1)
                                .padding(.horizontal, normalizeWidth(8))
                        }
                        band(deed)
                    }
                }
                .padding(.vertical, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.deepNavy.opacity(0.5), monumentColor.opacity(isEarned ? 0.12 : 0.06)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                                .strokeBorder(monumentColor.opacity(isEarned ? 0.5 : 0.28), lineWidth: 1)
                        )
                )
                // Anıt altın yanar (yalnız 5/5 kazanımda — statik glow, repeatForever YOK).
                .shadow(color: monumentColor.opacity(isEarned ? 0.28 : 0), radius: normalize(10))

                // Taş kaide — anıtın oturduğu temel; deed sayısıyla GENİŞLER
                // (nişan biriktikçe anıt fiziksel olarak büyür). ThronePlinth DNA.
                ThronePlinth()
                    .fill(
                        LinearGradient(
                            colors: [Color.deepNavy.opacity(0.9), monumentColor.opacity(isEarned ? 0.2 : 0.12)],
                            startPoint: .bottom, endPoint: .top
                        )
                    )
                    .overlay(ThronePlinth().stroke(monumentColor.opacity(isEarned ? 0.45 : 0.24), lineWidth: 1))
                    .frame(width: normalize(72 + CGFloat(deeds.count) * 20), height: normalize(9))
                    .offset(y: -normalize(1))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .onAppear(perform: detectNewCarveOnce)
        .onDisappear {
            // Ekran dışında tek-atış parıltı takılı kalmasın (snap).
            var t = Transaction(); t.disablesAnimations = true
            withTransaction(t) { carveGlow = 0; carveKey = nil }
        }
    }

    // Tek kazıma bandı — rune + taşa oyulmuş değer + nişan adı. Yeni rekorsa
    // accent çizilme parıltısıyla oturur (tek-atış).
    private func band(_ deed: Deed) -> some View {
        let lit = deed.key == carveKey
        return HStack(spacing: normalizeWidth(8)) {
            Image(systemName: deed.icon)
                .font(.system(size: normalize(9), weight: .black))
                .foregroundStyle(monumentColor.opacity(lit ? 0.95 : 0.6))
                .frame(width: normalize(14))
            // Taşa oyulmuş değer — alt-ofset gölge + üst katman (VIP engravedText DNA).
            ZStack {
                Text(deed.value).foregroundStyle(Color.rdlKazima(0.5)).offset(y: 1)
                Text(deed.value).foregroundStyle(Color.rdlMetin.opacity(0.92))
            }
            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
            Text(deed.label)
                .foregroundStyle(Color.rdlSolukIkincil.opacity(0.85))
                .rdlYazi(.satir)
            // FIRST MARKS izi — bu nişanın rekoru son 72 saatte kutlandıysa
            // "▲ NEW" mühürü (statik, animasyonsuz; kırılma ANI zaten tek-atış
            // carve glow + achievement-host seremonisinde yaşandı).
            if RecordsLedger.isFresh(deed.key) {
                Text(AppLocale.t("etiket.new"))
                    .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .black))
                    .foregroundStyle(monumentColor.opacity(0.9))
                    .skHarfAraligi(1)
                    .padding(.horizontal, normalizeWidth(4))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Capsule().fill(monumentColor.opacity(0.12)))
                    .allowsHitTesting(false)
                    .skTekSatir()
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, normalizeHeight(4))
        .padding(.horizontal, normalizeWidth(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(6))
                .fill(monumentColor.opacity(0.22 * Double(carveGlow)))
                .opacity(lit ? 1 : 0)
                .allowsHitTesting(false)
        )
        .shadow(color: lit ? monumentColor.opacity(0.45 * Double(carveGlow)) : .clear, radius: normalize(5))
    }

    /// Snapshot diff — her deed için kayıtlı all-time tabana karşı büyüme varsa
    /// yeni yüksek-su-işareti demektir → tek-atış çizilme (yalnız ilk yükseleni
    /// yakarız: sakin, minimalist). Sonra tabanı all-time'a tazele. İlk ziyaret
    /// yalnız tohumlar (sahte 'rekor' yok). EffectsSettings.glowOn kapalıysa
    /// animasyon yok — değer yine dürüstçe görünür. Tek kez.
    private func detectNewCarveOnce() {
        guard !appeared else { return }
        appeared = true
        let d = UserDefaults.standard
        var risen: String?
        for deed in deeds {
            let key = kPrefix + deed.key
            let prev = d.object(forKey: key) as? Int
            if let prev, deed.raw > prev, risen == nil { risen = deed.key }
            d.set(deed.raw, forKey: key)   // tabanı all-time'a çek
        }
        guard let risen, EffectsSettings.glowOn else { return }
        carveKey = risen
        carveGlow = 1
        withAnimation(RDLMotion.honest(.easeOut(duration: 1.1))) { carveGlow = 0 }
    }
}
