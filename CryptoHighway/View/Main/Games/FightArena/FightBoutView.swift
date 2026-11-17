//
//  FightBoutView.swift
//  CryptoHighway
//
//  Faz A (DŌJŌ) — bout sahnesi. Punch-Out damarı: kata-botu telegraf
//  eder, oyuncu üç fiille cevap verir (PARRY sol pad / ART orta pad /
//  STRIKE sağ pad). Her dokunuş input-tape'e yazılır; KANONİK skor
//  sunucu re-sim'idir — yereldeki yargı yalnız sahne geri bildirimi.
//
//  120Hz sözleşmesi: TimelineView(.animation) + Canvas; TÜM hareket
//  frame tarihinden türetilir (Canvas stateless kuralı) — @State yalnız
//  GİRDİ olaylarıyla değişir. repeatForever YOK.
//
//  Tören: band reveal + Gold makbuzu; yenilgi "IT HURTS MORE — ATTACK
//  AGAIN" + BEDAVA rematch (antrenman çerçevesi, asla aşağılama).
//

import SwiftUI

struct FightBoutView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let bout: FightArenaStartData

    @ObservedObject private var vm = FightArenaViewModel.shared
    @AppStorage(FightStance.storageKey) private var stanceRaw: String = FightStance.ronin.rawValue

    /// Bout zaman çizgisinin sıfır noktası (görünüşte bir kez kurulur).
    @State private var boutStart: Date = .distantFuture
    @State private var tape: [TapeInputDTO] = []
    @State private var judge: FightLocalJudge
    @State private var matched: Set<Int> = []
    @State private var lastJudgment: (judgment: FightJudgment, at: Date)? = nil
    @State private var combo: Int = 0
    @State private var bestCombo: Int = 0
    @State private var submitted = false

    private let countdownSec: Double = 2.4

    private var stance: FightStance { FightStance(rawValue: stanceRaw) ?? .ronin }

    init(bout: FightArenaStartData) {
        self.bout = bout
        _judge = State(initialValue: FightLocalJudge(events: bout.kata.events))
    }

    var body: some View {
        ZStack {
            Color.rdlDerinlik.ignoresSafeArea()

            if let result = vm.finishResult {
                ceremony(result)
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            } else {
                stage
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: vm.finishResult != nil)
        .onAppear {
            CelebrationExclusion.modalSheetActive = true
            boutStart = Date().addingTimeInterval(countdownSec)
        }
        .onDisappear {
            CelebrationExclusion.modalSheetActive = false
        }
        .task {
            // Otomatik kapanış: geri sayım + bout süresi + kuyruk payı.
            // View kapanırsa Task otomatik iptal olur — bayat submit yok.
            let total = countdownSec + Double(bout.kata.durationMs) / 1000 + 0.4
            try? await Task.sleep(nanoseconds: UInt64(total * 1_000_000_000))
            guard !Task.isCancelled else { return }
            endBout()
        }
    }

    // MARK: - Sahne

    // Graphics ayarı — ambient FPS tavanı (0 = native); arena per-frame sahnesi
    // sürekli çalışan katman sınıfında (Frame Rate Limit kapsamı).
    @AppStorage(EffectsSettings.kMaxFPS) private var fxMaxFPS: Int = 0

    private var stage: some View {
        TimelineView(.animation(minimumInterval: EffectsSettings.ambientMinInterval(maxFPS: fxMaxFPS))) { timeline in
            let nowMs = Int(timeline.date.timeIntervalSince(boutStart) * 1000)

            ZStack {
                VStack(spacing: 0) {
                    stageHeader(nowMs: nowMs)

                    Spacer()

                    arena(nowMs: nowMs, date: timeline.date)

                    lane(nowMs: nowMs)
                        .frame(height: normalizeHeight(74))
                        .padding(.horizontal, normalizeWidth(12))

                    pads
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(24))
                }

                // Geri sayım perdesi
                if nowMs < 0 {
                    countdownVeil(nowMs: nowMs)
                }

                // Gönderim perdesi
                if submitted {
                    submitVeil
                }
            }
        }
    }

    private func stageHeader(nowMs: Int) -> some View {
        HStack {
            // his:[YOK]
            Button {
                vm.clearBout()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: normalize(13), weight: .black))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(width: normalize(34), height: normalize(34))
                    .background(Circle().fill(Color.rdlKart))
            }

            Spacer()

            VStack(spacing: 2) {
                Text(bout.kata.title)
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(2)
                // ZERO LAW (Doktrin 2. Kural) — bout başında "0/N" değil,
                // hedefe bakan sıkı biçim; ilk vuruşta sayıya döner.
                Text(matched.count > 0
                     ? "\(matched.count)/\(bout.kata.events.count)"
                     : ZeroLaw.toTarget(bout.kata.events.count))
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(stance.accent.opacity(0.8))
            }

            Spacer()

            // Kalan süre — mono, baskısız (ilerleme bilgisi, geri sayım draması değil).
            Text(remainingLabel(nowMs: nowMs))
                .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                .foregroundStyle(Color.rdlSoluk)
                .frame(width: normalize(44), alignment: .trailing)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
    }

    private func remainingLabel(nowMs: Int) -> String {
        let left = max(0, bout.kata.durationMs - nowMs) / 1000
        return String(format: "0:%02d", left)
    }

    // MARK: - Arena (dövüşçüler + yargı + kombo bandı)

    private func arena(nowMs: Int, date: Date) -> some View {
        ZStack {
            // Nefes sinüsü — frame tarihinden türetilir (stateless).
            let breath = 1.0 + 0.015 * sin(date.timeIntervalSinceReferenceDate * 1.6)

            // Bot telegrafı: yaklaşan PARRY olayı varsa bot öne eğilir —
            // telegraf CHART'tan türetilir, sahne yalan söylemez.
            let incoming = bout.kata.events.contains {
                $0.verb == .parry && $0.atMs - nowMs > 0 && $0.atMs - nowMs < 650 && !matched.contains(bout.kata.events.firstIndex(of: $0) ?? -1)
            }

            // Oyuncu hamlesi: son yargıdan bu yana sönen ileri atılım.
            let sinceHit = lastJudgment.map { date.timeIntervalSince($0.at) } ?? 10
            let lunge = sinceHit < 0.22 ? (1 - sinceHit / 0.22) * normalizeWidth(14) : 0

            HStack {
                FighterGlyph(accent: stance.accent)
                    .frame(width: normalize(56), height: normalize(96))
                    .scaleEffect(breath, anchor: .bottom)
                    .offset(x: lunge)

                Spacer()

                FighterGlyph(accent: Color.celikKoyu)
                    .frame(width: normalize(56), height: normalize(96))
                    .scaleEffect(x: -1) // aynalı — rakip sola bakar
                    .scaleEffect(breath, anchor: .bottom)
                    .offset(x: incoming ? -normalizeWidth(10) : 0)
                    .animation(RDLMotion.honest(RDLMotion.reveal), value: incoming)
            }
            .padding(.horizontal, normalizeWidth(40))

            // Yargı bandı — tek etiket, frame-türevi sönüş.
            if let last = lastJudgment {
                let age = date.timeIntervalSince(last.at)
                if age < 0.6 {
                    judgmentLabel(last.judgment)
                        .opacity(1 - age / 0.6)
                        .scaleEffect(1 + age * 0.25)
                        .offset(y: -normalizeHeight(64))
                }
            }

            // Kombo eskalasyonu — MLBB kill-banner damarı (görsel, sessiz).
            if combo >= 5 {
                RDLCarpanliMetin(comboBanner)   // "ZANSHIN 5x": kasa x'i büyütmez
                    .foregroundStyle(stance.accent)
                    .rdlYazi(.bolum)
                    .offset(y: normalizeHeight(70))
            }
        }
        .frame(height: normalizeHeight(190))
    }

    private var comboBanner: String {
        // KARAR 62 c: kombo sonda küçük x (`5x`), tek biçimleyici `SKSayi.carpan`.
        let kat = SKSayi.carpan(Double(combo), dil: AppLocale.paraDili)
        if combo >= 20 { return "ŌMEGATSU " + kat }
        if combo >= 12 { return "STORMBREAK " + kat }
        return "ZANSHIN " + kat
    }

    private func judgmentLabel(_ judgment: FightJudgment) -> some View {
        Group {
            switch judgment {
            case .perfect:
                Text(AppLocale.t("etiket.perfect"))
                    .foregroundStyle(Color.rdlAltinMetin)
            case .hit:
                Text(AppLocale.t("etiket.hit"))
                    .foregroundStyle(Color.brandCyan)
            case .whiff:
                Text(AppLocale.t("etiket.whiff"))
                    .foregroundStyle(IdentitySet.tetsu.accent.opacity(0.8))
            }
        }
        .font(.system(size: normalize(16), weight: .black, design: .monospaced))
        .tracking(3)
    }

    // MARK: - Şerit (olaylar sağdan hit-line'a akar — Canvas stateless)

    private func lane(nowMs: Int) -> some View {
        Canvas { context, size in
            let hitX = normalizeWidth(52)
            let laneY = size.height / 2
            let lookaheadMs = 2200.0

            // Hit-line
            context.stroke(
                Path { p in
                    p.move(to: CGPoint(x: hitX, y: laneY - 24))
                    p.addLine(to: CGPoint(x: hitX, y: laneY + 24))
                },
                with: .color(Color.rdlMetin.opacity(0.35)),
                lineWidth: 2
            )

            // Ghost izleri — kendi en iyi koşun (varsa) hit-line üstünde
            // kısa parlama olarak akar (stateless: tape sabit, zaman frame'den).
            if let ghost = bout.bestTape {
                for input in ghost {
                    let age = Double(nowMs - input.tMs)
                    if age > 0 && age < 260 {
                        let alpha = 0.35 * (1 - age / 260)
                        let rect = CGRect(x: hitX - 3, y: laneY - 34, width: 6, height: 5)
                        context.fill(
                            Path(roundedRect: rect, cornerRadius: 2),
                            with: .color(Color.rdlMetin.opacity(alpha))
                        )
                    }
                }
            }

            // Olay işaretçileri
            for (i, event) in bout.kata.events.enumerated() {
                if matched.contains(i) { continue }
                let dt = Double(event.atMs - nowMs)
                if dt < -300 || dt > lookaheadMs { continue }

                let x = hitX + CGFloat(dt / lookaheadMs) * (size.width - hitX - 8)
                let radius: CGFloat = event.verb == .art ? 11 : 8
                let color = verbColor(event.verb)
                // Kaçan olay: hit-line gerisinde sönerek düşer.
                let alpha = dt < 0 ? max(0, 1 + dt / 300) * 0.4 : 1.0

                let rect = CGRect(x: x - radius, y: laneY - radius, width: radius * 2, height: radius * 2)
                if event.verb == .art {
                    // ART — elmas (yukarı fiilin işareti)
                    var diamond = Path()
                    diamond.move(to: CGPoint(x: x, y: laneY - radius))
                    diamond.addLine(to: CGPoint(x: x + radius, y: laneY))
                    diamond.addLine(to: CGPoint(x: x, y: laneY + radius))
                    diamond.addLine(to: CGPoint(x: x - radius, y: laneY))
                    diamond.closeSubpath()
                    context.fill(diamond, with: .color(color.opacity(alpha)))
                } else {
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(alpha * 0.9)))
                    if event.verb == .parry {
                        context.stroke(
                            Path(ellipseIn: rect.insetBy(dx: -3, dy: -3)),
                            with: .color(color.opacity(alpha * 0.5)),
                            lineWidth: 1
                        )
                    }
                }
            }
        }
    }

    private func verbColor(_ verb: FightVerb) -> Color {
        switch verb {
        case .strike: return Color.brandCyan
        case .parry: return Color.brandGold
        case .art: return Color.fiilMenekse
        }
    }

    // MARK: - Pad'ler (touch-down kaydı — ritim hassasiyeti)

    private var pads: some View {
        HStack(spacing: normalizeWidth(8)) {
            // i18n:[K] — PARRY · ART · STRIKE hamle adı, çevrilmez (TR clash.card.parry/strike EN ile aynı; iOS Blok 171)
            FightPad(label: "PARRY", accent: verbColor(.parry)) {
                registerInput(.parry)
            }
            FightPad(label: "ART", accent: verbColor(.art), compact: true) {
                registerInput(.art)
            }
            FightPad(label: "STRIKE", accent: verbColor(.strike)) {
                registerInput(.strike)
            }
        }
    }

    private func registerInput(_ verb: FightVerb) {
        let tMs = Int(Date().timeIntervalSince(boutStart) * 1000)
        guard tMs >= 0, tMs <= bout.kata.durationMs + 2000, !submitted else { return }

        tape.append(TapeInputDTO(tMs: tMs, verb: verb))
        let (judgment, eventIdx) = judge.judge(verb: verb, tMs: tMs)
        if let eventIdx { matched.insert(eventIdx) }
        lastJudgment = (judgment, Date())

        switch judgment {
        case .perfect:
            combo += 1
            bestCombo = max(bestCombo, combo)
            hapticFeedback(style: .medium)
        case .hit:
            combo += 1
            bestCombo = max(bestCombo, combo)
            hapticFeedback(style: .light)
        case .whiff:
            combo = 0
            hapticFeedback(style: .soft)
        }
    }

    private func endBout() {
        guard !submitted, vm.finishResult == nil else { return }
        submitted = true
        vm.submitTape(runId: bout.runId, tape: tape)
    }

    // MARK: - Perdeler

    /// Perde katmanı (M1-E E1-7). Koyu temalarda bugünkü derinlik α (Pro
    /// piksel 0). Açık temada derinlik = zemin (E1-4 kararı: M0 Simple/Focus'ta
    /// ikinci zemin yok) → beyaz α perde beyaz sahnede GÖRÜNMEZDİ, üç perde
    /// (sahne · geri sayım · hüküm) tek düzleme iniyordu. Açık temada perde
    /// `rdlKart` katmanı (M0 panel #F4F4F5) taşır: sahne örtülür, yazı koyu.
    /// Kare yok (`bout` verisi ister) — türetme: #F4F4F5 üstünde `rdlMetin`
    /// #111111 ≈ 15:1, `rdlSoluk` #6A6A6A ≈ 4,9:1 (X127-3; önce #707070 = 4,5:1).
    private func perde(_ alfa: Double) -> some View {
        ZStack {
            Color.rdlDerinlik.opacity(alfa)
            if TemaYonetici.ortak.etkinTema.acik { Color.rdlKart }
        }
        .ignoresSafeArea()
    }

    private func countdownVeil(nowMs: Int) -> some View {
        let step = Int(ceil(Double(-nowMs) / 800.0)) // 3 → 2 → 1
        return ZStack {
            perde(0.72)
            VStack(spacing: normalizeHeight(12)) {
                Text(bout.kata.title)
                    .font(.monoOlcekli(normalize(14), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(3)
                Text(bout.kata.line)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(48))
                Text("\(max(step, 1))")
                    .font(.monoOlcekli(normalize(40), relativeTo: .largeTitle, weight: .black))
                    .foregroundStyle(stance.accent)
                    .padding(.top, normalizeHeight(8))
            }
        }
        .allowsHitTesting(false)
    }

    private var submitVeil: some View {
        ZStack {
            perde(0.82)
            VStack(spacing: normalizeHeight(12)) {
                if vm.submitError {
                    Text(AppLocale.t("fight.bout.signalLost"))
                        .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                        .foregroundStyle(IdentitySet.tetsu.accent)
                        .tracking(2)
                    // A · SONUÇLU — kaydı sunucuya yeniden gönderir.
                    Button {
                        SFXManager.shared.playEnhanced(.action, haptic: .medium)
                        vm.submitTape(runId: bout.runId, tape: tape)
                    } label: {
                        Text(AppLocale.t("fight.bout.resendTape"))
                            .rdlYazi(.bolum)
                            .foregroundStyle(Color.inkOnAccent)
                            .padding(.horizontal, normalizeWidth(20))
                            .padding(.vertical, normalizeHeight(8))
                            .background(Capsule().fill(Color.brandCyan))
                            .skTekSatir()
                    }
                    .buttonStyle(PrimaryCTAStyle())
                } else {
                    ProgressView()
                        .tint(stance.accent)
                    Text(AppLocale.t("fight.bout.judging"))
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.bolum)
                }
            }
        }
    }

    // MARK: - Tören

    private func ceremony(_ result: FightArenaFinishData) -> some View {
        VStack(spacing: 0) {
            Spacer()

            if result.defeated {
                defeatCeremony(result)
            } else {
                clearCeremony(result)
            }

            Spacer()

            ceremonyActions(result)
                .padding(.bottom, normalizeHeight(40))
        }
        .padding(.horizontal, normalizeWidth(24))
        .onAppear {
            if result.defeated {
                hapticFeedback(style: .rigid)
            } else if result.band == "S", let line = stance.identityLine {
                SFXManager.shared.playEnhanced(line.sting, haptic: .successPop)
            } else {
                SFXManager.shared.playEnhanced(.success, haptic: .successPop)
            }
        }
    }

    private func clearCeremony(_ result: FightArenaFinishData) -> some View {
        VStack(spacing: normalizeHeight(16)) {
            Text(result.band)
                .font(.monoOlcekli(normalize(80), relativeTo: .largeTitle, weight: .black))
                .foregroundStyle(bandColor(result.band))
                .shadow(color: bandColor(result.band).opacity(0.4), radius: 28)

            HStack(spacing: normalizeWidth(8)) {
                if result.firstClear {
                    BrandChip(AppLocale.t("fight.bout.firstClear"), accent: Color.brandGold)
                }
                if result.newBest {
                    BrandChip(AppLocale.t("fight.bout.newBest"), accent: Color.brandCyan)
                }
            }

            // Stat üçlüsü
            HStack(spacing: normalizeWidth(16)) {
                ceremonyStat(AppLocale.t("etiket.perfect"), "\(result.perfects)", Color.brandGold)
                ceremonyStat(AppLocale.t("etiket.hit"), "\(result.hits)", Color.brandCyan)
                ceremonyStat(AppLocale.t("etiket.whiff"), "\(result.misses)", Color.celikNotr)
            }
            .padding(.top, normalizeHeight(4))

            // Gold makbuzu — kazanılanın dili
            if result.rewardGold > 0 {
                VStack(spacing: 4) {
                    // i18n:[K] — "+N GOLD" kanonik birim etiketi, nesir değil.
                    Text("+\(result.rewardGold) GOLD")
                        .font(.monoOlcekli(normalize(20), relativeTo: .title2, weight: .black))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .tracking(1.5)
                    if result.rewardPercent < 100, let slot = result.rewardSlot {
                        Text(String(format: AppLocale.t("fight.bout.slotYield"), slot, result.rewardPercent))
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.satir)
                    }
                }
                .padding(.top, normalizeHeight(8))
            } else {
                Text(AppLocale.t("fight.bout.trainingYield"))
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlYazi(.mantra)
                    .padding(.top, normalizeHeight(8))
            }
        }
    }

    private func defeatCeremony(_ result: FightArenaFinishData) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            Text(AppLocale.t("fight.bout.firstRule"))
                .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                .foregroundStyle(IdentitySet.tetsu.accent)
                .tracking(3)

            // Gelişim satırı — antrenman çerçevesi, asla aşağılama.
            Text(AppLocale.plural("fight.bout.answered", result.perfects + result.hits, bout.kata.events.count))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)

            if bestCombo >= 5 {
                RDLCarpanliMetin(String(format: AppLocale.t("fight.bout.bestChain"), bestCombo))   // "— 7x"
                    .foregroundStyle(stance.accent.opacity(0.8))
                    .rdlYazi(.satir)
            }
        }
    }

    private func ceremonyStat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.monoOlcekli(normalize(16), relativeTo: .footnote, weight: .black))
                .foregroundStyle(color)
            Text(label)
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)
        }
    }

    /// MERDİVEN YASASI — birincil tuş `FightCeremonyCTA.decide` ile SORULUR,
    /// burada yeniden yazılmaz (yasa tek yerde durur, nöbet orayı koşturur).
    private func ceremonyActions(_ result: FightArenaFinishData) -> some View {
        let cta = FightCeremonyCTA.decide(defeated: result.defeated, unlocked: result.unlockedKata)
        return VStack(spacing: normalizeHeight(8)) {
            switch cta {
            case let .openGate(kataId, gateText):
                // KAZANILAN KAPI birinciledir: adıyla görünür ve DOĞRUDAN açar.
                Button {
                    hapticFeedback()
                    vm.advance(to: kataId)
                } label: {
                    Text(gateText)
                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                        .skHarfAraligi(2)
                        .foregroundStyle(Color.inkOnGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                        .background(Capsule().fill(Color.brandGold))
                        .skTekSatir()
                }
                .buttonStyle(PrimaryCTAStyle())

                // Tekrar antrenman hakkı KAYBOLMAZ — yalnız ikincil satıra iner.
                Button {
                    hapticFeedback()
                    vm.rematch()
                } label: {
                    // i18n:[K-BLOK] 2026-09-10 — dövüş töreni damgası: TME'nin
                    // "bir kez daha" çağrısı. Doktrin metni EN-KANONİK kalır;
                    // çevrilirse töreni TAŞIYAN cümle değil, TARİFİ olur.
                    // ⚠ `[K]` değil `[K-BLOK]`: C8/C9 yalnız blok mührünü okur
                    // (`c8_full` döngüsü `bloklu_K`ya bakar, `kasitli_K`ya değil).
                    Text(AppLocale.t("fight.cta.oneMore"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(stance.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                        .background(
                            Capsule().strokeBorder(stance.accent.opacity(0.45), lineWidth: 1)
                        )
                        .skTekSatir()
                }
                .buttonStyle(PrimaryCTAStyle())

            case .oneMoreBout, .attackAgain:
                Button {
                    hapticFeedback()
                    vm.rematch()
                } label: {
                    // i18n:[K] 2026-09-10 — dövüş töreni damgası — TME'nin 'bir kez daha' çağrısı. Doktrin metni EN-kanonik
                    // kalır; çevrilirse töreni taşıyan cümle değil, tarifi olur.
                    Text(AppLocale.t(cta == .attackAgain ? "fight.cta.attackAgain" : "fight.cta.oneMore"))
                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                        .skHarfAraligi(2)
                        .foregroundStyle(Color.inkOnGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                        .background(
                            Capsule().fill(cta == .attackAgain ? IdentitySet.tetsu.accent : stance.accent)
                        )
                        .skTekSatir()
                }
                .buttonStyle(PrimaryCTAStyle())
            }

            // B · KÖPRÜ — kapıya dönüş CTA'sı (bir `xmark` değil, adlandırılmış yol).
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                vm.clearBout()
            } label: {
                // 🔴 MERDİVENİN ÜÇÜNCÜ BASAMAĞI (2026-09-15 · hüküm 21.234)
                //    Üstteki CTA `PrimaryCTAStyle` taşıyor, bu köprü hiçbir
                //    basamağa ait değildi. `.bolum` bir BAŞLIK tipografisidir;
                //    bu bir EYLEM. `ucuncul` ayrıca 44pt getiriyor.
                Text(AppLocale.t("fight.bout.returnGate"))
                    .rdlTus(.ucuncul)
            }
        }
    }
}

// MARK: - Dokunuş pad'i (touch-down anında kayıt — ritim hassasiyeti)

private struct FightPad: View {
    let label: String
    let accent: Color
    var compact: Bool = false
    let onDown: () -> Void

    @State private var isDown = false

    var body: some View {
        VStack(spacing: normalizeHeight(4)) {
            Text(label)
                .font(.system(size: normalize(compact ? 9 : 11), weight: .black, design: .monospaced))
                .foregroundStyle(isDown ? Color.inkOnGold : accent)
                .tracking(1.5)
        }
        .frame(maxWidth: compact ? normalizeWidth(86) : .infinity)
        .frame(height: normalizeHeight(64))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(isDown ? accent : accent.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(accent.opacity(isDown ? 0 : 0.4), lineWidth: 1)
                )
        )
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isDown {
                        isDown = true
                        onDown()
                    }
                }
                .onEnded { _ in isDown = false }
        )
    }
}
