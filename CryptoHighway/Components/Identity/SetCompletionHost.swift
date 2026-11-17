//
//  SetCompletionHost.swift
//  CryptoHighway
//
//  Set-tamamlama seremonisi (Ryu Etkisi backlog → canlı): bir kimlik
//  hattının 5 parçasını da toplayan oyuncuya TEK SEFERLİK kabul töreni
//  + kalıcı unvan (BUSHIDŌ → "STILL HAND", TEMPEST → "STORMBORN").
//
//  Kurallar:
//  - Unvan kazanılır, satılamaz; sahiplikten türetilir (depolanmaz).
//  - Seremoni tüm exclusion gate'lerine tabi (omegatsu/coachmark/carousel/
//    founder/daily) ve kendi bayrağını sunumdan önce set eder.
//  - userVM observation'ı BalanceDeltaWatcher emsali (item refetch frekansı;
//    tap-frequency DEĞİL). One-shot animasyon, repeatForever yok.
//

import SwiftUI

/// Kimlik hattı set tanımları — tek kaynak (host + profil unvan çipi kullanır).
enum IdentitySet: String, CaseIterable {
    case bushido
    case tempest
    case tetsu

    var codes: [String] {
        switch self {
        case .bushido:
            return [
                "BUSHIDO_ZANSHIN_BLADE", "BUSHIDO_ENSO_BRUSH", "BUSHIDO_MUSHIN_KEYS",
                "BUSHIDO_FUDO_EMBER", "BUSHIDO_IKKEN_TAIKO",
            ]
        case .tempest:
            return [
                "TEMPEST_RAIKO_FANG", "TEMPEST_ARASHI_KEYS", "TEMPEST_KAMINARI_DRUM",
                "TEMPEST_DENKO_COIL", "TEMPEST_SUSANOO_BANNER",
            ]
        case .tetsu:
            return [
                "TETSU_ANVIL", "TETSU_HAMMER", "TETSU_CHAIN",
                "TETSU_BRAND", "TETSU_CORE",
            ]
        }
    }

    /// Bu eşya kodu bir KİMLİK PARÇASI mı — yani kozmetik mi.
    ///
    /// 🔴 İKİNCİ BİR LİSTE YAZILMADI, BİLEREK (PK-doktrin-10, 2026-09-08).
    /// Cevap `allCases`in `codes`undan TÜRETİLİR. Elle yazılan bir kopya, ilk
    /// yeni parçada sessizce ayrışır ve o parça "stat vermez" cümlesini
    /// GÖRMEDEN satılırdı — kusurun tam olarak doğduğu şekil budur.
    static func kozmetikParcaMi(_ itemCode: String) -> Bool {
        allCases.contains { $0.codes.contains(itemCode) }
    }

    /// Kazanılan unvan (kanon; brandGold dilinde sergilenir).
    var title: String {
        switch self {
        case .bushido: return "STILL HAND"
        case .tempest: return "STORMBORN"
        case .tetsu: return "UNBROKEN"
        }
    }

    // DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ: "— The Reader" imzalı doktrin satırları,
    // MantraVault ile aynı sınıf (F3.1). Set töreni ustanın sesiyle mühürlenir.
    var doctrineLine: String {
        switch self {
        case .bushido: return "Stillness is speed. — The Reader"
        case .tempest: return "Don't measure the storm. Be the storm. — The Reader"
        case .tetsu: return "It is going to hurt more. — The Reader"
        }
    }

    // 🔴 ÜÇ DEĞER İKİ KEZ ELLE TUTULUYORDU (2026-09-13, G-serisi).
    //    Altındaki yorum *"accent Color'ı ile senkron tutulmalı"* diyordu —
    //    yani senkronu bir YORUM tutuyordu. Yorum senkron tutmaz; biri
    //    değişince öteki sessizce ayrışırdı ve kimliğin rengi iki yüzeyde
    //    iki farklı şey olurdu. Üçü de RDL kanonuna alındı (`Color.swift`);
    //    ikisi de aynı sabitten okuyor, ayrışma YAPISAL OLARAK imkânsız.
    var accent: Color {
        switch self {
        case .bushido: return .setBushido
        case .tempest: return .setTempest
        case .tetsu: return .setTetsu
        }
    }

    /// accent'in hex string karşılığı — hex bekleyen API'ler (achievement
    /// categoryColor gibi) için. Aynı sabitten okur; ayrışamaz.
    var accentHex: String {
        switch self {
        case .bushido: return KimlikRenkleri.bushido
        case .tempest: return KimlikRenkleri.tempest
        case .tetsu: return KimlikRenkleri.tetsu
        }
    }

    var sting: ActionSound {
        switch self {
        case .bushido: return .bushidoTaiko
        case .tempest: return .tempestDrum
        case .tetsu: return .tetsuAnvil
        }
    }

    /// İMZA HAPTİK DİLİ — doktrinin DOKUNUŞ parmak izi (Ryu #20).
    ///
    /// 🔴 TEK KAYNAĞA TAŞINDI (2026-08-24). Bu desen `DoctrineInvestitureHost`
    /// içinde `private func signatureHaptic` olarak YAZILIYDI ve **yalnız
    /// kuşanma anında** çalınabiliyordu — yani "imza dili" tek bir anın
    /// içine kilitliydi. Ryu #20'nin ölçümü buna *"signatureHaptic çekirdeği
    /// var, motor yok"* diyordu; ölçüm eksik olanı YANLIŞ ADLANDIRMIŞ:
    /// eksik olan bir MOTOR değil, **kapsamdı**.
    ///
    /// ⚠ `CHHapticEngine` BİLEREK KULLANILMIYOR. Kodda 0 isabet ve öyle
    /// kalıyor: motorun kendi uyanma gecikmesi var (§4.11-T8 — ilk çalmada
    /// hitch üretir) ve hitch hattı hâlâ ölçüm bekliyor. `UIFeedbackGenerator`
    /// zinciri aynı deseni bugünkü bütçeyle taşıyor. Motor, hitch kapısı
    /// yeşile döndüğünde ayrı bir dalgadır.
    ///
    /// ⚠ `SFXManager.haptic()` içinde `hapticEnabled` guard'ı var — sessiz
    /// toggle'a birebir saygılı. Yeni GÖRSEL efekt değil (EffectsSettings dışı).
    @MainActor
    func playSignatureHaptic() {
        let m = SFXManager.shared
        switch self {
        case .bushido:
            // Keskin/tek — tek net darbe (stillness is speed).
            m.haptic(.heavy)
        case .tempest:
            // Çatallı/ardışık — ana vuruş + iki hızlı dallanma (şimşek çatallanır).
            m.haptic(.heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) { m.haptic(.light) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.17) { m.haptic(.light) }
        case .tetsu:
            // Ağır — örs iki kez oturur (it is going to hurt more).
            m.haptic(.heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { m.haptic(.heavy) }
        }
    }

    /// Sahiplikten tamamlama (unvan depolanmaz — her zaman gerçeğe bakar).
    ///
    /// ══ REJECTED-BY-DESIGN (2026-08-12, denetim iddiası ÇÜRÜTÜLDÜ) ═══════
    /// Plan bu satırı 🔴 "yalan" diye işaretliyordu: "5/5 töreni SAHİPLİKTEN
    /// tetikleniyor, kuşanmadan değil → kuşanmamış oyuncu da 'tamamladın'
    /// töreni görüyor."
    ///
    /// İDDİA YANLIŞ. Sunucu unvanı DA sahiplikle veriyor:
    /// `leaderboard.service.ts:497-501` → `set.codes.every(c => owned.has(c))`
    /// ve kendi yorumu "iOS IdentitySet.isComplete aynası" diyor. Yani
    /// törenin cümlesi ("Title earned — it will stand on your profile")
    /// DOĞRUDUR: 5 parçayı TOPLAYAN oyuncunun unvanı sıralama tablosunda
    /// gerçekten görünür.
    ///
    /// İki eksen ayrıdır ve karıştırılmamalıdır:
    ///   • TOPLAMA (sahiplik) → unvan + bu tören
    ///   • KUŞANMA (equip)    → doktrin atmosferi, accent, worn yüzeyleri
    /// Kuşanmadan tören göstermek bir yalan değil; toplamanın karşılığıdır.
    ///
    /// Bir sonraki denetim bunu yeniden "bug" olarak açarsa: REJECTED,
    /// kanıt yukarıda.
    ///
    /// ⚠ 2026-08-22 — BU MÜHÜR ARTIK BİR KAPIDIR (kalem PK-doktrin-31).
    /// KUSUR: karar yalnız bu yorumda yaşıyordu; ölçüldü — `grep -rn
    /// 'SetCompletionHost' tools/` TEK alakasız isabet veriyordu. Yorum
    /// silinse ya da tetikleyici sessizce `kuşanma`ya kaysa hiçbir araç
    /// kırmızıya dönmezdi; "karar kazandı" ile "karar unutuldu" AYNI ŞEKLE
    /// sahipti. ÇÖZÜM: `tools/numbers/muhur_sozlugu_guard.py` →
    /// `REJECTED_KALEMLER` kütüğü İKİSİNİ birden ölçer:
    /// (a) yukarıdaki `REJECTED-BY-DESIGN` literalinin varlığı,
    /// (b) tetikleyicinin sahiplikten beslendiği
    /// (`isComplete(in: userVM.userItems)` + burada `quantity > 0` /
    /// `codes.allSatisfy`) ve kuşanma ekseninin sızmadığı.
    /// Aşağıdaki iki satırı değiştirmek nöbeti KIRMIZIYA çevirir — kasıtlıdır.
    func isComplete(in items: [UserItem]) -> Bool {
        let owned = Set(items.filter { $0.quantity > 0 }.map(\.itemCode))
        return codes.allSatisfy { owned.contains($0) }
    }

    /// Beşi de KAZANILMIŞ mı — unvan ALTININ tek kaynağı (tur 14, 2026-10-08).
    ///
    /// Server `leaderboard.service.ts › unvanHesapla` iki eksenlidir: unvan
    /// sahiplikle görünür (`isComplete(in:)`, yukarıdaki mühür), `earned`
    /// (altın) yalnız beşi de kazanılmışsa. Gold'la alınan 5/5 unvanı taşır
    /// ama hat aksanında. Kural yeniden yazılmaz: `IdentityLadder.kanitli`.
    /// Nöbet: `tools/numbers/unvan_altini_kanit_guard.py` K7.
    func isProven(in items: [UserItem]) -> Bool {
        IdentityLadder.kanitli(self, items: items)
    }
}

// MARK: - 5/5 KÖPRÜSÜ — `earned` için VM'siz yol (2026-08-24)

extension IdentitySet {
    /// Kuşanılan setin 5/5 olup olmadığı.
    static let setCompleteKey = "identitySetComplete"
    /// Bayrağın HANGİ doktrin için hesaplandığı — bu ikinci alan olmadan
    /// köprü hak edilmemiş altın verebilirdi (aşağıya bak).
    static let setCompleteForKey = "identitySetCompleteFor"
    /// Kuşanılan setin beşi de KAZANILMIŞ mı (`isProven(in:)`) — plakanın
    /// altını bunu okur; sahiplik bayrağı yalnız ustalık/oda şiddetini sürer.
    /// Aynı `setCompleteForKey` çivisini paylaşır (aynı yazımda yazılır).
    static let setProvenKey = "identitySetProven"

    /// ═══ NEDEN VAR ════════════════════════════════════════════════════════
    /// `IdentityTitleNameplate` "brandGold YALNIZ 5/5" diye vaat ediyor ama
    /// `earned` girdisi `userVM.userItems` istiyor — ve unvanın görünmesi
    /// gereken üst-bar yüzeylerinde o VM YOK (ölçüldü 2026-08-24:
    /// `HeaderView`in kendi env'inde userVM yok, iki alt-struct'ta var;
    /// `TopNavigatorBar`da hiç yok). `earned`sız koymak daha kötü olurdu:
    /// aynı unvan bir ekranda altın, diğerinde accent çıkar ve `brandGold`un
    /// "yalnız kazanılmış" kanonu bulanıklaşır.
    ///
    /// Çözüm ICAT DEĞİL: `identityAmbienceLine` da tam olarak böyle bir
    /// köprüdür — bir VM yazar, ~30 yüzey `@AppStorage` ile okur.
    ///
    /// ═══ İKİ ALAN, ÇÜNKÜ BAYAT VERİ ALTIN YARATMAMALI ════════════════════
    /// Tek `Bool` şu yarışı açık bırakırdı: oyuncu 5/5 BUSHIDO iken bayrak
    /// `true` olur; TEMPEST'e geçer (worn değişir) ama `userItems` henüz
    /// tazelenmemişse bayrak `true` KALIR ⇒ hak edilmemiş altın. İkinci alan
    /// bayrağı hesaplandığı doktrine ÇİVİLER; okuyucu eşleşmeyi şart koşar
    /// ⇒ bayat veri altın vermez, accent'e düşer (güvenli taraf).
    ///
    /// ⚠ TAZELİK SINIRI (dürüst kayıt): bayrak `userItems` her güncellendiğinde
    /// yazılır. Fetch olmadan geçen sürede sahiplik değişmişse bayrak eskir —
    /// ama çivileme sayesinde eskime yalnız "altını GEÇ göstermek" yönünde
    /// olabilir, "hak edilmemiş altın" yönünde DEĞİL.
    static func refreshSetCompleteBridge(items: [UserItem]) {
        let wornRaw = UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
        guard let worn = IdentitySet(rawValue: wornRaw) else {
            UserDefaults.standard.set(false, forKey: setCompleteKey)
            UserDefaults.standard.set(false, forKey: setProvenKey)
            UserDefaults.standard.set("", forKey: setCompleteForKey)
            return
        }
        UserDefaults.standard.set(worn.isComplete(in: items), forKey: setCompleteKey)
        UserDefaults.standard.set(worn.isProven(in: items), forKey: setProvenKey)
        UserDefaults.standard.set(wornRaw, forKey: setCompleteForKey)
    }
}

struct SetCompletionHost: View {
    @EnvironmentObject var userVM: UserViewModel
    @AppStorage("setCeremonyShown.bushido") private var bushidoShown = false
    @AppStorage("setCeremonyShown.tempest") private var tempestShown = false
    // 2026-07-19 fix — TETSU'nun kendi bayrağı yoktu: shown(.tetsu)
    // tempestShown okuyordu → tempest töreni görülmüşse tetsu töreni
    // ASLA oynamazdı (ya da tersi, tetsu tempest'in bayrağını yakardı).
    @AppStorage("setCeremonyShown.tetsu") private var tetsuShown = false
    @State private var presented: IdentitySet?

    var body: some View {
        ZStack {
            if let set = presented {
                SetCompletionCeremonyView(set: set) { dismiss() }
                    .transition(.opacity.combined(with: .scale(scale: 1.05)))
                    .zIndex(1)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: presented != nil)
        .onChange(of: userVM.userItems.count) { _, _ in
            tryPresent()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { tryPresent() }
        }
    }

    private func shown(_ set: IdentitySet) -> Bool {
        switch set {
        case .bushido: return bushidoShown
        case .tempest: return tempestShown
        case .tetsu: return tetsuShown
        }
    }

    private func markShown(_ set: IdentitySet) {
        switch set {
        case .bushido: bushidoShown = true
        case .tempest: tempestShown = true
        case .tetsu: tetsuShown = true
        }
    }

    private func tryPresent() {
        guard presented == nil,
              CelebrationExclusion.quietForAutoPresent,
              !DailyReturnViewModel.shared.isScenePresented
        else { return }

        for set in IdentitySet.allCases where !shown(set) && set.isComplete(in: userVM.userItems) {
            markShown(set)
            CelebrationExclusion.setCeremonyActive = true
            presented = set
            AnalyticsManager.shared.track("identity_set_complete", props: ["set": set.rawValue])
            SFXManager.shared.playEnhanced(set.sting, haptic: .heavy)
            // Dalga 7 fix — timer'lar set kimliğine bağlı: önceki törenin
            // bayat timer'ı sonraki ömürde-bir töreni kesemez/sesleyemez.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                guard presented == set else { return }
                // 🔴 İKİNCİ VURUŞ ARTIK İMZA (2026-08-24) — ve bu dosyanın
                // KENDİ ironisiydi: `playSignatureHaptic` burada TANIMLI ama
                // buranın töreni onu çağırmıyordu. Ses kimlikliydi
                // (`set.sting`), dokunuş jenerik `.successPop` kalıyordu —
                // PnL zirvesinde bu turda kapatılan ayrışmanın BİREBİR ikizi
                // ([[feedback-ikiz-ekran]]: tek yerde kapatılan kusur
                // ikizinde yaşar).
                //
                // ⚠ Ses (`.win`) ve zamanlama (0.45s) DEĞİŞMEDİ — yalnız
                // haptiğin kaynağı jenerikten imzaya döndü.
                // ⚠ Kuşanılan değil TAMAMLANAN setin imzası: tören onun.
                //   (Oyuncu BUSHIDO tamamlayıp TETSU kuşanıyor olabilir;
                //   `set.sting` de zaten aynı seçimi yapıyor.)
                SFXManager.shared.playEnhanced(ActionSound.win)
                set.playSignatureHaptic()
            }
            // Otomatik kapanış — tören kısa ve kesin (4s), tap ile de kapanır.
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                if presented == set { dismiss() }
            }
            break
        }
    }

    private func dismiss() {
        guard presented != nil else { return }
        presented = nil
        CelebrationExclusion.setCeremonyActive = false
    }
}

// MARK: - Tören sahnesi (one-shot; repeatForever yok)

private struct SetCompletionCeremonyView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let set: IdentitySet
    let onDismiss: () -> Void

    @State private var revealed = false

    // 2026-07-19 görsel sentez P6 — "devre yakma" (Diablo set tamamlama
    // dili): relic'ler arasından hat aksanında 1pt devre çizgisi soldan
    // sağa çizilir; çizim bitince tüm relic'ler TEK ortak nabız atar —
    // parçalar tek kimliğe kaynar. One-shot, repeatForever yok.
    @State private var circuitTrim: CGFloat = 0
    @State private var relicPulse: Double = 1.0

    var body: some View {
        ZStack {
            Color.rdlOrtu.opacity(0.7)
                .ignoresSafeArea()
                // his:[YOK] — tören arka planına dokunup kapatma.
                .onTapGesture { onDismiss() }

            VStack(spacing: normalizeHeight(12)) {
                Text(AppLocale.t("identity.setComplete.title"))
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(set.accent)
                    .tracking(3)

                // 5 parça — yay dizilimi hissi (statik ofsetler)
                HStack(spacing: normalizeWidth(8)) {
                    let lift: [CGFloat] = [8, 2, -6, 2, 8]
                    ForEach(Array(set.codes.enumerated()), id: \.offset) { i, code in
                        ItemIcon(itemCode: code, imageUrl: nil, size: normalize(i == 2 ? 52 : 40))
                            .offset(y: normalizeHeight(lift[i]))
                            .opacity(revealed ? 1 : 0)
                            .scaleEffect(revealed ? 1 : 0.7)
                            .animation(
                                .spring(response: 0.45, dampingFraction: 0.7)
                                    .delay(Double(i) * 0.08),
                                value: revealed
                            )
                    }
                }
                .opacity(relicPulse)
                .background(
                    // P6 devre çizgisi — relic sırasının arkasında, hat
                    // aksanında, soldan sağa trim.
                    Rectangle()
                        .fill(set.accent.opacity(0.6))
                        .frame(height: 1)
                        .scaleEffect(x: circuitTrim, y: 1, anchor: .leading)
                )
                .padding(.vertical, normalizeHeight(6))

                // KAZANILAN unvan — brandGold kanon dili.
                Text(set.title)
                    .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                    .foregroundStyle(Color.rdlAltinMetin)
                    .tracking(3)
                    .opacity(revealed ? 1 : 0)
                    .scaleEffect(revealed ? 1 : 1.25)
                    .animation(.spring(response: 0.5, dampingFraction: 0.72).delay(0.45), value: revealed)

                Text(AppLocale.t("identity.setComplete.body"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))

                Text(set.doctrineLine)
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .bold))
                    .foregroundStyle(set.accent.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(32))

                Text(AppLocale.t("identity.setComplete.tapToContinue"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(6))
            }
            .allowsHitTesting(false)
            // 🔴 OPAK ZEMİN — D-3 / SEÇ-3 (2026-08-17).
            //
            // ÖLÇÜLEN KUSUR (`karne/probe/activity.png` + satın alma karesi):
            // bu tören metni ALTINDAKİ ekranın kart metniyle aynı düzlemde
            // okunuyordu — "ACHIEVEMENT UNLOCKED" ile "@decision", tören
            // satırlarıyla istatistik satırları üst üste bindi. Sebep: perde
            // yetersizliği DEĞİL, KARTIN OLMAMASI — içerik doğrudan 0.7'lik
            // perdenin üstünde yüzüyordu.
            //
            // NİYE PERDEYİ KOYULTMADIM: koyu arayüzde karartma parlaklığı
            // düşürür ama GÖRELİ kontrastı KORUR — 0.7'nin ardından tier kartı
            // yine okunuyordu (ölçüldü). Perde bu sorunu çözemez.
            // NİYE BLUR DEĞİL: §4.11-T4 — "ağır efekt yalnız küçük öğeye";
            // tam ekran material bir offscreen pass'tir. SEÇ-3 bedeli KART
            // ölçeğine hapseder ve dünyayı arkada BIRAKIR (bu oyunun estetiği).
            //
            // ⚠ REÇETE İCAT EDİLMEDİ — `IdentityRevealHost:251-266` ve
            // `LFAOmegatsuResultHost:815` ile BİREBİR aynı: RoundedRectangle
            // + `Color.deepNavy` (opak) + accent gradyan stroke. İki tören
            // zaten böyle; bu ikisinde eksikti.
            //
            // ⚠ VE `maxWidth` BİLEREK KONMADI: emsal 320pt sınır taşıyor ama
            // buradaki `set.doctrineLine` kendi `.padding(.horizontal, 32)`
            // ile sarıyor — sınır koymak satırı YENİDEN SARARDI ve "tören
            // ölçeği AYNEN" korumasının ihlali olurdu. Zemin eklendi,
            // yerleşim DEĞİŞMEDİ; zamanlama/spring/ses'e dokunulmadı.
            .padding(.horizontal, normalizeWidth(20))
            .padding(.vertical, normalizeHeight(20))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlDerinlik)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(
                                LinearGradient(
                                    colors: [set.accent.opacity(0.55), set.accent.opacity(0.08)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.7
                            )
                    )
                    .allowsHitTesting(false)
            )
            .padding(.horizontal, normalizeWidth(24))
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { onDismiss() }
        .onAppear {
            revealed = true
            // P6 devre yakma: relic yayı otururken çizgi çizilir (0.5s
            // gecikme + 0.8s easeOut), bitince tek ortak nabız.
            withAnimation(RDLMotion.honest(RDLMotion.ceremony)?.delay(0.5)) {
                circuitTrim = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { relicPulse = 0.85 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) { relicPulse = 1.0 }
                }
            }
        }
    }
}
