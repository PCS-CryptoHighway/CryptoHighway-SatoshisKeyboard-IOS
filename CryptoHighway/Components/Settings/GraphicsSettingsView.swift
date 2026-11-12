//
//  GraphicsSettingsView.swift
//  CryptoHighway
//
//  Profesyonel grafik/performans paneli (AAA ayar ekranı dili) — Settings'ten
//  push edilir. İçerik:
//   • DISPLAY: cihaz paneli gerçek spec'i (refresh tavanı + native çözünürlük),
//     Frame Rate Limit (Native/60/30), Render Scale (100/75/50%), FPS Counter.
//   • QUALITY PRESET: 5 kart — seçili kart TAM spec dökümünü açar (intensity,
//     ambient fps, render scale, efekt matrisi, enerji göstergesi, detay satırları).
//   • EFFECTS: 7 bireysel toggle + intensity slider'ı.
//  Herhangi bir bireysel kontrol preset'ten sapınca kalite "Custom" işaretlenir
//  (preset uygulaması sırasında applyGuard zaman damgası yanlış işaretlemeyi önler).
//
//  Dürüstlük sözleşmesi: FPS limiti YALNIZ sürekli çalışan ambient katmanları
//  kapsar (dojo warp amblemi, arena sahnesi, loading canvas'ları); render scale
//  YALNIZ tam-ekran rasterize ambient canvas'ları (Matrix perdesi). Panel bunu
//  açıkça söyler — sahte ayar yok.
//

import SwiftUI

struct GraphicsSettingsView: View {
    // Preset + bireysel efektler (EffectsSettings anahtarlarına reaktif bağ).
    @AppStorage(EffectsSettings.kQuality) private var fxQuality: String = EffectQuality.max.rawValue
    @AppStorage(EffectsSettings.kPops) private var fxPops: Bool = true
    @AppStorage(EffectsSettings.kFlashes) private var fxFlashes: Bool = true
    @AppStorage(EffectsSettings.kScreenShake) private var fxShake: Bool = true
    @AppStorage(EffectsSettings.kGlow) private var fxGlow: Bool = true
    @AppStorage(EffectsSettings.kSlash) private var fxSlash: Bool = true
    @AppStorage(EffectsSettings.kAmbient) private var fxAmbient: Bool = true
    @AppStorage(EffectsSettings.kCelebrations) private var fxCelebrations: Bool = true
    /// 🔴 VARIŞ HAREKETİ (2026-09-14, Reader talebi). Sekiz efekt ailesinin
    /// hepsinin düğmesi vardı, `RDLMotion` ailesinin YOKTU.
    @AppStorage(EffectsSettings.kMotion) private var fxMotion: Bool = true
    @AppStorage(EffectsSettings.kIntensity) private var fxIntensity: Double = 1.0
    @AppStorage(EffectsSettings.kMaxFPS) private var fxMaxFPS: Int = 0
    @AppStorage(EffectsSettings.kRenderScale) private var fxRenderScale: Double = 1.0
    @AppStorage(EffectsSettings.kFPSCounter) private var fxFPSCounter: Bool = false

    /// Preset apply() toplu yazımı sırasında onChange'lerin "Custom" işaretlemesini
    /// önleyen zaman-damgalı koruma (async-sıralama varsayımı yok — sağlam).
    @State private var applyGuardUntil: Date = .distantPast
    /// Denetim fix (MEDIUM) — LAYOUT SABİTLİĞİ: kalite "Custom"a düşünce seçili
    /// kartın spec dökümü ÇÖKÜYORDU (~150pt, parmak altındaki toggle/slider
    /// kayıyordu). Son seçili preset'in dökümü custom'da da AÇIK tutulur.
    @State private var expandedPreset: String? = nil

    // HeaderView avatarı (kardeş push ekranları deseni — NotificationsSettings).
    @EnvironmentObject var authVM: AuthViewModel
    // Ryu Etkisi — kuşanılan doktrin accent'i başlık hairline'larında.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    private var isCustom: Bool { fxQuality == EffectQuality.customRaw }
    private var displayMaxHz: Int { UIScreen.main.maximumFramesPerSecond }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: worn)

            VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                // Denetim fix (MEDIUM) — kardeş push ekranları gibi HeaderView:
                // .pageTitle(AppLocale.t("page.graphics")) artık görünür + geri affordance'ı var
                // (önceden başlıksız/gerisiz ekranda kullanıcı sıkışabiliyordu).
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                VStack(spacing: 0) {
                    displaySection
                    presetSection
                    effectsSection
                    footerNote
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(40))
            }
            }
        }
        .pageTitle(AppLocale.t("page.graphics"))
        .onAppear {
            // Layout sabitliği — mevcut preset'in dökümü, custom'a geçişte de
            // açık kalsın diye ANCHOR olarak kaydedilir (uzlaştırmadan ÖNCE).
            if EffectQuality(rawValue: fxQuality) != nil {
                expandedPreset = fxQuality
            }
            // Denetim fix (HIGH, build 215) — pre-212 preset seçimi göçsüz kaldı:
            // kQuality "lowPower" derken yeni fps/scale anahtarları default'ta
            // (NATIVE/%100) → seçili kart çipleri enum'dan "30 FPS · 50%" diyor,
            // üstteki canlı kontroller "NATIVE · 100%" gösteriyordu (panel kendi
            // içinde çelişiyordu). Sessiz göç YASAK (davranış değişmez) — yalnız
            // ETİKET uzlaştırılır: canlı değerler preset spec'iyle eşleşmiyorsa
            // kalite "Custom" olur; kullanıcı karta dokununca preset tam uygulanır.
            if let q = EffectQuality(rawValue: fxQuality), !liveMatches(q) {
                fxQuality = EffectQuality.customRaw
            }
        }
    }

    /// Canlı @AppStorage değerleri preset spec'iyle birebir eşleşiyor mu?
    private func liveMatches(_ q: EffectQuality) -> Bool {
        let c = q.config
        return fxPops == c.pops && fxFlashes == c.flashes && fxShake == c.screenShake
            && fxGlow == c.glow && fxSlash == c.slash && fxAmbient == c.ambient
            && fxCelebrations == c.celebrations
            && abs(fxIntensity - q.intensity) < 0.001
            && fxMaxFPS == q.maxFPS
            && abs(fxRenderScale - q.renderScale) < 0.001
    }

    // MARK: - DISPLAY (cihaz spec'i + FPS limit + render scale + FPS sayacı)

    private var displaySection: some View {
        Group {
            SettingsSectionTitle(title: AppLocale.t("settings.graphics.section.display"), accent: worn != nil ? Color.brandCyan : nil)

            Settings.SettingsSectionCard {
                // Gerçek panel spec'i — cihazdan okunur, süs değil.
                specRow(label: AppLocale.t("settings.graphics.spec.refreshCeiling"),
                        value: "\(displayMaxHz) Hz\(displayMaxHz >= 120 ? " · ProMotion" : "")")
                Settings.SettingsDivider()
                specRow(label: AppLocale.t("settings.graphics.spec.nativePanel"),
                        value: "\(Int(UIScreen.main.nativeBounds.width)) × \(Int(UIScreen.main.nativeBounds.height)) px · @\(Int(UIScreen.main.scale))x")

                Settings.SettingsDivider()

                // FRAME RATE LIMIT — ambient katman tavanı.
                optionHeader(icon: "gauge.with.dots.needle.67percent", title: AppLocale.t("settings.graphics.frameRateLimit"))
                segmented(
                    options: [(0, AppLocale.t("settings.graphics.native")), (60, "60"), (30, "30")],
                    selection: fxMaxFPS
                ) { picked in
                    fxMaxFPS = picked
                    markCustom()
                    SFXManager.shared.haptic(.selectionChange)
                }
                Text(fpsLimitDescription)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                Settings.SettingsDivider()

                // RENDER SCALE — ambient canvas iç çözünürlüğü.
                optionHeader(icon: "rectangle.compress.vertical", title: AppLocale.t("settings.graphics.renderScale"))
                segmented(
                    options: [100, 75, 50].map { ($0, SKSayi.bps(Double($0) * 100, dil: AppLocale.paraDili, hane: 0...0)) },   // EN 75% · TR %75 (KARAR 52 i)
                    selection: Int((fxRenderScale * 100).rounded())
                ) { picked in
                    fxRenderScale = Double(picked) / 100.0
                    markCustom()
                    SFXManager.shared.haptic(.selectionChange)
                }
                Text(renderScaleDescription)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                Settings.SettingsDivider()

                // FPS COUNTER — tanı HUD'u (preset'ten bağımsız tercih).
                HStack {
                    Image(systemName: "speedometer")
                        .font(.system(size: normalize(14), weight: .semibold))
                        .foregroundStyle(fxFPSCounter ? Color.rdlVurgu : Color.rdlMetin.opacity(0.4))
                        .frame(width: normalize(20))
                    Toggle(isOn: $fxFPSCounter) {
                        Text(AppLocale.t("settings.graphics.fpsCounter"))
                            .font(.inter(normalize(14), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                    .tint(Color.rdlVurgu)
                    .onChange(of: fxFPSCounter) { _, on in
                        // Sayaç ayrı UIWindow'da yaşar (build 214 kuralı) —
                        // durumu doğrudan pencere yöneticisine yansıt.
                        FPSCounterWindow.sync()
                        FrameRatePump.senkronize()
                        if on { SFXManager.shared.haptic(.light) }
                    }
                }
                Text(AppLocale.t("settings.graphics.fpsCounter.detail"))
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var fpsLimitDescription: String {
        switch fxMaxFPS {
        case 60:
            return AppLocale.t("settings.graphics.fps.60")
        case 30:
            return AppLocale.t("settings.graphics.fps.30")
        default:
            return String(format: AppLocale.t("settings.graphics.fps.native"), displayMaxHz)
        }
    }

    private var renderScaleDescription: String {
        let pct = Int((fxRenderScale * 100).rounded())
        switch pct {
        case 75:
            return AppLocale.t("settings.graphics.scale.75")
        case 50:
            return AppLocale.t("settings.graphics.scale.50")
        default:
            return AppLocale.t("settings.graphics.scale.100")
        }
    }

    // MARK: - QUALITY PRESET (5 kart, seçili kart tam spec açar)

    private var presetSection: some View {
        Group {
            SettingsSectionTitle(title: AppLocale.t("settings.graphics.section.preset"), accent: worn != nil ? Color.brandCyan : nil)
                .padding(.top, normalizeHeight(16))

            if isCustom {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(Color.brandAmberBright)
                    Text(AppLocale.t("settings.graphics.custom"))
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.brandAmberBright.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .stroke(Color.brandAmberBright.opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.bottom, normalizeHeight(8))
            }

            VStack(spacing: normalizeHeight(8)) {
                ForEach(EffectQuality.allCases) { q in
                    presetCard(q)
                }
            }
        }
    }

    private func presetCard(_ q: EffectQuality) -> some View {
        let selected = fxQuality == q.rawValue
        // Döküm görünürlüğü: seçiliyken VEYA custom'a düşülmüşken son seçilen
        // kartta — layout çökmesi yok (denetim fix, MEDIUM).
        let showSpec = selected || (isCustom && expandedPreset == q.rawValue)
        return Button {
            applyGuardUntil = Date().addingTimeInterval(0.6)
            expandedPreset = q.rawValue
            EffectsSettings.apply(q)
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        Text(q.title)
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                        Text(q.subtitle)
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    Spacer()
                    energyMeter(rank: q.energyRank)
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(selected ? Color.rdlVurgu : Color.rdlMetin.opacity(0.25))
                }

                if showSpec {
                    // Spec çipleri — preset'in sayısal omurgası.
                    HStack(spacing: normalizeWidth(6)) {
                        specChip(AppLocale.t("settings.graphics.chip.intensity"), SKSayi.bps((q.intensity * 100).rounded() * 100, dil: AppLocale.paraDili, hane: 0...0))
                        specChip(AppLocale.t("settings.graphics.chip.ambient"), q.maxFPS == 0 ? AppLocale.t("settings.graphics.native") : "\(q.maxFPS) FPS")
                        specChip(AppLocale.t("settings.graphics.chip.scale"), SKSayi.bps((q.renderScale * 100).rounded() * 100, dil: AppLocale.paraDili, hane: 0...0))
                    }

                    // Efekt matrisi — hangi kanal açık/kapalı.
                    effectMatrix(q.config)

                    // Detay satırları — tam döküm.
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        ForEach(q.detailLines, id: \.self) { line in
                            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                                Text("•")
                                    .font(.inter(normalize(11), weight: .bold))
                                    .foregroundStyle(Color.rdlVurgu.opacity(0.7))
                                Text(line)
                                    .font(.inter(normalize(11), weight: .regular))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            }
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlCukur(selected ? 0.32 : 0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(selected ? Color.rdlVurgu.opacity(0.45) : Color.rdlMetin.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .animation(.spring(duration: 0.3), value: fxQuality)
    }

    /// Enerji göstergesi — 5 nokta, dolu sayısı tüketim sırası.
    private func energyMeter(rank: Int) -> some View {
        HStack(spacing: normalizeWidth(2)) {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(i < rank ? Color.rdlVurgu.opacity(0.8) : Color.rdlMetin.opacity(0.12))
                    .frame(width: normalize(4), height: normalize(4))
            }
        }
        .padding(.trailing, normalizeWidth(8))
    }

    private func specChip(_ label: String, _ value: String) -> some View {
        VStack(spacing: normalizeHeight(0)) {
            Text(label)
                .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                .foregroundStyle(Color.rdlSoluk)
            Text(value)
                .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                .foregroundStyle(Color.rdlVurgu)
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.rdlVurgu.opacity(0.08))
        )
    }

    /// Efekt kanal matrisi — ✓/✗ mini çipler (AAA panel dili).
    private func effectMatrix(_ c: EffectsConfig) -> some View {
        let channels: [(String, Bool)] = [
            (AppLocale.t("settings.graphics.ch.pops"), c.pops),
            (AppLocale.t("settings.graphics.ch.flash"), c.flashes),
            (AppLocale.t("settings.graphics.ch.shake"), c.screenShake),
            (AppLocale.t("settings.graphics.ch.glow"), c.glow),
            (AppLocale.t("settings.graphics.ch.slash"), c.slash),
            (AppLocale.t("settings.graphics.ch.ambient"), c.ambient),
            (AppLocale.t("settings.graphics.ch.celebrate"), c.celebrations),
        ]
        return FlowChips(items: channels.map { ch in
            (label: "\(ch.1 ? "✓" : "✕") \(ch.0)", on: ch.1)
        })
    }

    // MARK: - EFFECTS (bireysel kanallar + intensity)

    private var effectsSection: some View {
        Group {
            SettingsSectionTitle(title: AppLocale.t("settings.graphics.section.effects"), accent: worn != nil ? Color.brandCyan : nil)
                .padding(.top, normalizeHeight(16))

            Settings.SettingsSectionCard {
                effectToggleRow(icon: "plus.circle.fill", title: AppLocale.t("settings.graphics.fx.pops"),
                                detail: AppLocale.t("settings.graphics.fx.pops.detail"), isOn: $fxPops)
                Settings.SettingsDivider()
                effectToggleRow(icon: "rays", title: AppLocale.t("settings.graphics.fx.flash"),
                                detail: AppLocale.t("settings.graphics.fx.flash.detail"), isOn: $fxFlashes)
                Settings.SettingsDivider()
                effectToggleRow(icon: "waveform.path.ecg", title: AppLocale.t("settings.graphics.fx.shake"),
                                detail: AppLocale.t("settings.graphics.fx.shake.detail"), isOn: $fxShake)
                Settings.SettingsDivider()
                effectToggleRow(icon: "sun.max.fill", title: AppLocale.t("settings.graphics.fx.glow"),
                                detail: AppLocale.t("settings.graphics.fx.glow.detail"), isOn: $fxGlow)
                Settings.SettingsDivider()
                effectToggleRow(icon: "scribble.variable", title: AppLocale.t("settings.graphics.fx.slash"),
                                detail: AppLocale.t("settings.graphics.fx.slash.detail"), isOn: $fxSlash)
                Settings.SettingsDivider()
                effectToggleRow(icon: "circle.hexagongrid.fill", title: AppLocale.t("settings.graphics.fx.ambient"),
                                detail: AppLocale.t("settings.graphics.fx.ambient.detail"), isOn: $fxAmbient)
                Settings.SettingsDivider()
                effectToggleRow(icon: "party.popper.fill", title: AppLocale.t("settings.graphics.fx.celebrations"),
                                detail: AppLocale.t("settings.graphics.fx.celebrations.detail"), isOn: $fxCelebrations)
                Settings.SettingsDivider()
                effectToggleRow(icon: "arrow.down.to.line", title: AppLocale.t("settings.graphics.fx.motion"),
                                detail: AppLocale.t("settings.graphics.fx.motion.detail"), isOn: $fxMotion)

                Settings.SettingsDivider()

                // INTENSITY — global şiddet çarpanı (flash peak/glow radius/shake travel).
                optionHeader(icon: "dial.high.fill", title: AppLocale.t("settings.graphics.intensity"))
                HStack(spacing: normalizeWidth(12)) {
                    Slider(value: $fxIntensity, in: 0.5...1.3, step: 0.05)
                        .tint(Color.rdlVurgu)
                        .onChange(of: fxIntensity) { _, _ in
                            markCustom()
                        }
                    Text(verbatim: SKSayi.bps((fxIntensity * 100).rounded() * 100, dil: AppLocale.paraDili, hane: 0...0))   // EN 80% · TR %80
                        .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.rdlVurgu)
                        .frame(width: normalizeWidth(48), alignment: .trailing)
                }
                Text(AppLocale.t("settings.graphics.intensity.detail"))
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var footerNote: some View {
        Text(AppLocale.t("settings.graphics.footer"))
            .font(.inter(normalize(10), weight: .regular))
            .foregroundStyle(Color.rdlSolukIkincil)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, normalizeHeight(12))
    }

    // MARK: - Ortak parçalar

    private func specRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(Color.rdlSoluk)
            Spacer()
            Text(value)
                .font(.system(size: normalize(12), weight: .bold, design: .monospaced))
                .foregroundStyle(Color.rdlMetin.opacity(0.85))
        }
    }

    private func optionHeader(icon: String, title: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: normalize(14), weight: .semibold))
                .foregroundStyle(Color.rdlVurgu)
                .frame(width: normalize(20))
            Text(title)
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
            Spacer()
        }
    }

    /// Kapsül segmented kontrol — (değer, etiket) seçenekleri.
    private func segmented(
        options: [(Int, String)],
        selection: Int,
        onPick: @escaping (Int) -> Void
    ) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(options, id: \.0) { value, label in
                let on = selection == value
                Button {
                    // B · SEÇİM — his GUARD'DAN SONRA: zaten seçili olana basınca
                    // ses çalmak, olmayan bir değişikliği onaylar.
                    guard !on else { return }
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    onPick(value)
                } label: {
                    Text(label)
                        .font(.system(size: normalize(12), weight: .bold, design: .monospaced))
                        .foregroundStyle(on ? Color.rdlVurguUstuMetin : Color.rdlMetin.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            Capsule()
                                // X127-1: seçili hap `rdlVurgu` (yazısı `rdlVurguUstuMetin`; Pro/Default'ta `.brand` ile aynı #2DD4A8).
                                .fill(on ? Color.rdlVurgu : Color.rdlMetin.opacity(0.05))
                                .overlay(
                                    Capsule().stroke(
                                        on ? Color.rdlVurgu : Color.rdlMetin.opacity(0.1),
                                        lineWidth: 1
                                    )
                                )
                        )
                        .skTekSatir()
                }
                .buttonStyle(LFAPressStyle())
            }
        }
    }

    private func effectToggleRow(icon: String, title: String, detail: String, isOn: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(isOn.wrappedValue ? Color.rdlVurgu : Color.rdlMetin.opacity(0.4))
                    .frame(width: normalize(20))
                Toggle(isOn: isOn) {
                    Text(title)
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                }
                .tint(Color.rdlVurgu)
                .onChange(of: isOn.wrappedValue) { _, on in
                    markCustom()
                    if on { SFXManager.shared.haptic(.light) }
                }
            }
            Text(detail)
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .padding(.leading, normalize(20) + normalizeWidth(8))
        }
    }

    /// Bireysel kontrol preset'ten saptı → kalite "Custom". Preset uygulaması
    /// sırasındaki toplu onChange dalgası zaman-damgası korumasıyla elenir.
    private func markCustom() {
        guard Date() >= applyGuardUntil else { return }
        if fxQuality != EffectQuality.customRaw {
            fxQuality = EffectQuality.customRaw
        }
    }
}

// MARK: - Mini akış çipleri (efekt matrisi)

/// Basit satır-sarmalı çip dizilimi — 7 kanal çipi iki satıra doğal akar.
private struct FlowChips: View {
    let items: [(label: String, on: Bool)]

    var body: some View {
        // 4+3 sabit iki satır — LazyVGrid yerine deterministik dizilim (ucuz).
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            chipRow(Array(items.prefix(4)))
            chipRow(Array(items.dropFirst(4)))
        }
    }

    private func chipRow(_ row: [(label: String, on: Bool)]) -> some View {
        HStack(spacing: normalizeWidth(4)) {
            ForEach(row, id: \.label) { chip in
                Text(chip.label)
                    .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                    .foregroundStyle(chip.on ? Color.statusOk : Color.rdlMetin.opacity(0.35))
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .background(
                        Capsule().fill(chip.on ? Color.statusOk.opacity(0.1) : Color.rdlMetin.opacity(0.04))
                    )
                    .skTekSatir()
            }
        }
    }
}
