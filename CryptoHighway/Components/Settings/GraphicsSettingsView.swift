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
            // Denetim fix (MEDIUM) — kardeş push ekranları gibi HeaderView:
            // .pageTitle("Graphics") artık görünür + geri affordance'ı var
            // (önceden başlıksız/gerisiz ekranda kullanıcı sıkışabiliyordu).
            HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

            ScrollView(showsIndicators: false) {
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
        .preference(key: TabBarHiddenKey.self, value: true)
        .pageTitle("Graphics")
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
            SettingsSectionTitle(title: "Display", accent: worn != nil ? Color.brandCyan : nil)

            Settings.SettingsSectionCard {
                // Gerçek panel spec'i — cihazdan okunur, süs değil.
                specRow(label: "REFRESH CEILING",
                        value: "\(displayMaxHz) Hz\(displayMaxHz >= 120 ? " · ProMotion" : "")")
                Settings.SettingsDivider()
                specRow(label: "NATIVE PANEL",
                        value: "\(Int(UIScreen.main.nativeBounds.width)) × \(Int(UIScreen.main.nativeBounds.height)) px · @\(Int(UIScreen.main.scale))x")

                Settings.SettingsDivider()

                // FRAME RATE LIMIT — ambient katman tavanı.
                optionHeader(icon: "gauge.with.dots.needle.67percent", title: "Frame Rate Limit")
                segmented(
                    options: [(0, "NATIVE"), (60, "60"), (30, "30")],
                    selection: fxMaxFPS
                ) { picked in
                    fxMaxFPS = picked
                    markCustom()
                    SFXManager.shared.haptic(.selectionChange)
                }
                Text(fpsLimitDescription)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                Settings.SettingsDivider()

                // RENDER SCALE — ambient canvas iç çözünürlüğü.
                // %25 + %10 eklendi (build 232, kullanıcı direktifi): merdiven
                // aşağı uzadı — %10 = aşırı pil koruması (pikselin %1'i).
                optionHeader(icon: "rectangle.compress.vertical", title: "Render Scale")
                segmented(
                    options: [(100, "100%"), (75, "75%"), (50, "50%"), (25, "25%"), (10, "10%")],
                    selection: Int((fxRenderScale * 100).rounded())
                ) { picked in
                    fxRenderScale = Double(picked) / 100.0
                    markCustom()
                    SFXManager.shared.haptic(.selectionChange)
                }
                Text(renderScaleDescription)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                Settings.SettingsDivider()

                // FPS COUNTER — tanı HUD'u (preset'ten bağımsız tercih).
                HStack {
                    Image(systemName: "speedometer")
                        .font(.system(size: normalize(15), weight: .semibold))
                        .foregroundStyle(fxFPSCounter ? .brand : .colorTextDark.opacity(0.4))
                        .frame(width: normalize(20))
                    Toggle(isOn: $fxFPSCounter) {
                        Text("FPS Counter")
                            .font(.inter(normalize(15), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                    }
                    .tint(.brand)
                    .onChange(of: fxFPSCounter) { _, on in
                        // Sayaç ayrı UIWindow'da yaşar (build 214 kuralı) —
                        // durumu doğrudan pencere yöneticisine yansıt.
                        FPSCounterWindow.sync()
                        if on { SFXManager.shared.haptic(.light) }
                    }
                }
                Text("Live frame rate and frame time, top right of the screen. Green = locked to the panel ceiling, amber = 55+ fps, red = over budget. The counter samples twice a second — it costs nothing itself.")
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var fpsLimitDescription: String {
        switch fxMaxFPS {
        case 60:
            return "Continuously-running ambient layers (dojo warp emblem, arena stage, loading canvases) update at most 60 times per second. UI transitions and gestures always follow the system. Solid battery saving on ProMotion panels."
        case 30:
            return "Ambient layers capped at 30 fps — maximum battery preservation. One-shot celebration effects and UI transitions are not affected."
        default:
            return "Ambient layers run at the display's native ceiling — up to \(displayMaxHz) Hz on this panel. The richest motion, the highest energy draw."
        }
    }

    private var renderScaleDescription: String {
        let pct = Int((fxRenderScale * 100).rounded())
        switch pct {
        case 75:
            return "Full-screen ambient canvases (the Matrix curtain) rasterize at 75% internal resolution — about 56% of the pixels — then scale up. Slightly softer glyphs, meaningfully less GPU work."
        case 50:
            return "Ambient canvases rasterize at 50% internal resolution — about 25% of the pixels. Visibly softer, lightest possible GPU load."
        case 25:
            return "Ambient canvases rasterize at 25% internal resolution — about 6% of the pixels. Heavily softened; for long sessions on a tight battery."
        case 10:
            return "Ambient canvases rasterize at 10% internal resolution — about 1% of the pixels. Glyphs become a blur of light; near-zero GPU cost. UI and text are never affected."
        default:
            return "Ambient canvases rasterize at the panel's full native resolution. Sharpest possible glyph rendering."
        }
    }

    // MARK: - QUALITY PRESET (5 kart, seçili kart tam spec açar)

    private var presetSection: some View {
        Group {
            SettingsSectionTitle(title: "Quality Preset", accent: worn != nil ? Color.brandCyan : nil)
                .padding(.top, normalizeHeight(16))

            if isCustom {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(Color(hex: "FBBF24"))
                    Text("CUSTOM — manual overrides active. Pick a preset to reset every control to a tuned profile.")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .fill(Color(hex: "FBBF24").opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(14))
                                .stroke(Color(hex: "FBBF24").opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.bottom, normalizeHeight(8))
            }

            VStack(spacing: normalizeHeight(10)) {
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
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        Text(q.title)
                            .font(.inter(normalize(15), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Text(q.subtitle)
                            .font(.inter(normalize(11), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.55))
                    }
                    Spacer()
                    energyMeter(rank: q.energyRank)
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: normalize(18), weight: .semibold))
                        .foregroundStyle(selected ? .brand : .colorTextDark.opacity(0.25))
                }

                if showSpec {
                    // Spec çipleri — preset'in sayısal omurgası.
                    HStack(spacing: normalizeWidth(6)) {
                        specChip("INTENSITY", "\(Int((q.intensity * 100).rounded()))%")
                        specChip("AMBIENT", q.maxFPS == 0 ? "NATIVE" : "\(q.maxFPS) FPS")
                        specChip("SCALE", "\(Int((q.renderScale * 100).rounded()))%")
                    }

                    // Efekt matrisi — hangi kanal açık/kapalı.
                    effectMatrix(q.config)

                    // Detay satırları — tam döküm.
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        ForEach(q.detailLines, id: \.self) { line in
                            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                                Text("•")
                                    .font(.inter(normalize(11), weight: .bold))
                                    .foregroundStyle(.brand.opacity(0.7))
                                Text(line)
                                    .font(.inter(normalize(11), weight: .regular))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            }
            .padding(normalize(14))
            .background(
                RoundedRectangle(cornerRadius: normalize(18))
                    .fill(.colorBlack.opacity(selected ? 0.32 : 0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(18))
                            .stroke(selected ? Color.brand.opacity(0.45) : Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .animation(.spring(duration: 0.3), value: fxQuality)
    }

    /// Enerji göstergesi — 5 nokta, dolu sayısı tüketim sırası.
    private func energyMeter(rank: Int) -> some View {
        HStack(spacing: normalizeWidth(2.5)) {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(i < rank ? Color.brand.opacity(0.8) : Color.white.opacity(0.12))
                    .frame(width: normalize(4), height: normalize(4))
            }
        }
        .padding(.trailing, normalizeWidth(8))
    }

    private func specChip(_ label: String, _ value: String) -> some View {
        VStack(spacing: normalizeHeight(1)) {
            Text(label)
                .font(.system(size: normalize(7), weight: .heavy, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.45))
            Text(value)
                .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                .foregroundStyle(.brand)
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.brand.opacity(0.08))
        )
    }

    /// Efekt kanal matrisi — ✓/✗ mini çipler (AAA panel dili).
    private func effectMatrix(_ c: EffectsConfig) -> some View {
        let channels: [(String, Bool)] = [
            ("POPS", c.pops), ("FLASH", c.flashes), ("SHAKE", c.screenShake),
            ("GLOW", c.glow), ("SLASH", c.slash), ("AMBIENT", c.ambient),
            ("CELEBRATE", c.celebrations),
        ]
        return FlowChips(items: channels.map { ch in
            (label: "\(ch.1 ? "✓" : "✕") \(ch.0)", on: ch.1)
        })
    }

    // MARK: - EFFECTS (bireysel kanallar + intensity)

    private var effectsSection: some View {
        Group {
            SettingsSectionTitle(title: "Effects", accent: worn != nil ? Color.brandCyan : nil)
                .padding(.top, normalizeHeight(16))

            Settings.SettingsSectionCard {
                effectToggleRow(icon: "plus.circle.fill", title: "Realize Pops",
                                detail: "Center reward pops — the canonical +N feedback", isOn: $fxPops)
                Settings.SettingsDivider()
                effectToggleRow(icon: "rays", title: "Full-screen Flash",
                                detail: "Brief white flash on big realizes", isOn: $fxFlashes)
                Settings.SettingsDivider()
                effectToggleRow(icon: "waveform.path.ecg", title: "Screen Shake",
                                detail: "World shake on massive wins and liquidations", isOn: $fxShake)
                Settings.SettingsDivider()
                effectToggleRow(icon: "sun.max.fill", title: "Glow",
                                detail: "Accent glow around combo tiers and cards", isOn: $fxGlow)
                Settings.SettingsDivider()
                effectToggleRow(icon: "scribble.variable", title: "Slash FX",
                                detail: "Strike slashes on LFA hits", isOn: $fxSlash)
                Settings.SettingsDivider()
                effectToggleRow(icon: "circle.hexagongrid.fill", title: "Ambient World",
                                detail: "Continuously animated background layers", isOn: $fxAmbient)
                Settings.SettingsDivider()
                effectToggleRow(icon: "party.popper.fill", title: "Celebrations",
                                detail: "Milestone ceremonies and achievement bursts", isOn: $fxCelebrations)

                Settings.SettingsDivider()

                // INTENSITY — global şiddet çarpanı (flash peak/glow radius/shake travel).
                optionHeader(icon: "dial.high.fill", title: "Effect Intensity")
                HStack(spacing: normalizeWidth(12)) {
                    Slider(value: $fxIntensity, in: 0.5...1.3, step: 0.05)
                        .tint(.brand)
                        .onChange(of: fxIntensity) { _, _ in
                            markCustom()
                        }
                    Text("\(Int((fxIntensity * 100).rounded()))%")
                        .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                        .foregroundStyle(.brand)
                        .frame(width: normalizeWidth(48), alignment: .trailing)
                }
                Text("Master multiplier for flash peaks, glow radii, shake travel and slash weight. 100% is the tuned baseline; 130% is the Ultra boost.")
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var footerNote: some View {
        Text("Frame rate limit and render scale govern continuously-running ambient layers. One-shot celebrations, UI transitions and gestures are scheduled by the system and always stay responsive.")
            .font(.inter(normalize(10), weight: .regular))
            .foregroundStyle(.colorTextDark.opacity(0.35))
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, normalizeHeight(14))
    }

    // MARK: - Ortak parçalar

    private func specRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: normalize(9), weight: .heavy, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.45))
            Spacer()
            Text(value)
                .font(.system(size: normalize(12), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.85))
        }
    }

    private func optionHeader(icon: String, title: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: normalize(15), weight: .semibold))
                .foregroundStyle(.brand)
                .frame(width: normalize(20))
            Text(title)
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.colorTextDark)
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
                    guard !on else { return }
                    onPick(value)
                } label: {
                    Text(label)
                        .font(.system(size: normalize(12), weight: .bold, design: .monospaced))
                        .foregroundStyle(on ? Color.black : .colorTextDark.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            Capsule()
                                .fill(on ? Color.brand : Color.white.opacity(0.05))
                                .overlay(
                                    Capsule().stroke(
                                        on ? Color.brand : Color.white.opacity(0.1),
                                        lineWidth: 1
                                    )
                                )
                        )
                }
                .buttonStyle(LFAPressStyle())
            }
        }
    }

    private func effectToggleRow(icon: String, title: String, detail: String, isOn: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(3)) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: normalize(15), weight: .semibold))
                    .foregroundStyle(isOn.wrappedValue ? .brand : .colorTextDark.opacity(0.4))
                    .frame(width: normalize(20))
                Toggle(isOn: isOn) {
                    Text(title)
                        .font(.inter(normalize(15), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                }
                .tint(.brand)
                .onChange(of: isOn.wrappedValue) { _, on in
                    markCustom()
                    if on { SFXManager.shared.haptic(.light) }
                }
            }
            Text(detail)
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.4))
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
        VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            chipRow(Array(items.prefix(4)))
            chipRow(Array(items.dropFirst(4)))
        }
    }

    private func chipRow(_ row: [(label: String, on: Bool)]) -> some View {
        HStack(spacing: normalizeWidth(5)) {
            ForEach(row, id: \.label) { chip in
                Text(chip.label)
                    .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                    .foregroundStyle(chip.on ? Color(hex: "34D399") : .colorTextDark.opacity(0.35))
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(3))
                    .background(
                        Capsule().fill(chip.on ? Color(hex: "34D399").opacity(0.1) : Color.white.opacity(0.04))
                    )
            }
        }
    }
}
