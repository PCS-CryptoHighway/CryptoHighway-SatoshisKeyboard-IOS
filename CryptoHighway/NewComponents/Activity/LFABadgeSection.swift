//
//  LFABadgeSection.swift
//  CryptoHighway
//

import SwiftUI

struct LFABadgeSection: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var router: MainFlowRouter

    // glowPhase söküldü — setComplete glow artık statik (repeatForever yasağı).


    var body: some View {
        // Blok 373 — SIFIR-YÜKSEKLİKLİ ÇAPA (`TrueMindCard` emsali, 2026-08-26).
        // Eskiden `.task` bir `Group`a bağlıydı: taze oturumda `badgeStatus` nil,
        // `isBadgeLoading` false → Group BOŞ → üye yok, görev yok → `/lfa/badge`
        // hiç gitmedi, kart hiç çizilmedi (2026-04-03'ten beri; R1 `yayin_ad`
        // `isBadgeLoading` ×0). Altındaki THE WAY IN de `badgeStatus` okuduğu
        // için 3 eşyası takılı oyuncuya 0/3 KİLİTLİ dedi.
        // `Color.clear.frame(height: 0)` gerçek bir görünüm: hep var, lifecycle
        // alır, ölçüsü 0. `spacing: 0` → doluyken içerik aynen (çapa 0 pt +
        // aralık 0), boşken yükseklik 0.
        // 🔒 Nöbet: tools/perf/ilk_dokunus_guard.py Y8 (boş kalabilen Group'a
        //   ağ görevi bağlanamaz) + Y8b (bu çapa kalıbı).
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
            if let badge = lfaVM.badgeStatus {
                // Dalga 4 P5c — soğuk kart katlaması: yeni hesapta (0/3
                // equipped) tam kart yerine tek hairline satır; LFACore
                // bir kart boyu yukarı çıkar (ilk screenful ısınır).
                if badge.equippedCount == 0 {
                    coldFoldedRow
                } else {
                    badgeCard(badge)
                }
            } else if lfaVM.isBadgeLoading {
                ProgressView()
                    .tint(Color.rdlMetin)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(16))
            } else if let hal = lfaVM.badgeHali {
                // Blok 375 · KARAR 93 — istek cevapsız kaldıysa kart sessizce
                // kaybolmaz: OFFLINE · kapalı · hesap, onaylı tek satır.
                SKYuzeyDurumu(metin: hal.metin)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(8))
            }
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`),
        // `LFAEquipmentSection` ile aynı rol; davranış aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            lfaVM.fetchBadgeStatus()
        }
    }

    /// 0/3 hâli — artık gri kilitli satır değil, doktrin renginde davetkâr
    /// yolculuk adımı ("his kayboluyor" düzeltmesi): 3 boş yuva + çağrı.
    private var coldFoldedRow: some View {
        Button {
            hapticFeedback()
            SFXManager.shared.playEnhanced(ActionSound.select)
            router.pushLFACoreSettings()   // chevron'un sözü tutulur: equip ekranı
        } label: {
            coldFoldedLabel
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var coldFoldedLabel: some View {
        HStack(spacing: normalizeWidth(8)) {
            HStack(spacing: normalizeWidth(4)) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: normalize(4))
                        .strokeBorder(Color.brandCyan.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                        .frame(width: normalize(18), height: normalize(18))
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(AppLocale.t("activity.badge.setBonus"))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .rdlYazi(.satir)
                Text(AppLocale.t("activity.badge.equip3"))
                    .font(.inter(normalize(9), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: normalize(10), weight: .bold))
                .foregroundStyle(Color.brandCyan.opacity(0.5))
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.deepNavy.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.brandCyan.opacity(0.18), lineWidth: 1)
                )
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Badge Card
    private func badgeCard(_ badge: BadgeStatus) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Progress header
            HStack {
                // Tek tipografi — coldFoldedRow ile AYNI mono eyebrow grameri.
                Text(AppLocale.t("activity.badge.setBonus"))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .rdlYazi(.satir)

                Spacer()

                Text("\(badge.equippedCount)/3")
                    .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .black))
                    .foregroundStyle(badge.setComplete ? Color.brandGold : Color.rdlMetin.opacity(0.5))
            }

            // Progress bar
            progressBar(count: badge.equippedCount)

            // Set items checklist
            HStack(spacing: normalizeWidth(16)) {
                ForEach(badge.setItems) { item in
                    setItemChip(item)
                }
                Spacer()
            }

            // Badge result
            if badge.setComplete, let active = badge.activeBadge {
                activeBadgeView(active)
            } else {
                lockedBadgeView
            }
        }
        .padding(normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(
                    LinearGradient(
                        colors: [Color.bgDeepEnd.opacity(0.45), Color.deepNavy.opacity(0.45)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                // Her zaman açık base hairline — 1-2/3 durumunda kart artık
                // çerçevesiz koyu leke değil; komşu kaplarla (Equipment
                // slotları, InstantCombo rim) aynı RDL kart reçetesi.
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.brandCyan.opacity(0.2), lineWidth: 1)
                )
                // Set-complete altın katman — STATİK kazanılmış glow (QuestStrip/
                // DailyReturn claim-glow paritesi; repeatForever söküldü,
                // EffectsSettings gate — Low Power'da gerçek 0 radius).
                .overlay(
                    badge.setComplete
                        ? RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(Color.brandGold.opacity(0.4), lineWidth: 1.5)
                        : nil
                )
                .shadow(
                    color: badge.setComplete ? Color.brandGold.glowShadow() : .clear,
                    radius: (badge.setComplete && EffectsSettings.glowOn)
                        ? normalize(7) * CGFloat(EffectsSettings.intensity) : 0
                )
        )
    }

    // MARK: - Progress Bar
    private func progressBar(count: Int) -> some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let fillWidth = totalWidth * CGFloat(count) / 3.0

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: normalize(4))
                    .fill(Color.rdlMetin.opacity(0.08))

                RoundedRectangle(cornerRadius: normalize(4))
                    .fill(
                        count == 3
                            ? LinearGradient(colors: [Color.brandGold, Color.altinSicak], startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [Color.brandCyan, Color.brandCyan.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: fillWidth)
            }
        }
        .frame(height: normalizeHeight(6))
    }

    // MARK: - Set Item Chip
    private func setItemChip(_ item: BadgeStatus.SetItem) -> some View {
        HStack(spacing: normalizeWidth(4)) {
            // coldFoldedRow yuva dili — eksik parça 'hata' (xmark) değil,
            // 'henüz dövülmedi' (kesikli boş yuva): 0/3→3/3 aynı yuvalar dolar.
            if item.equipped {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: normalize(12)))
                    .foregroundStyle(Color.brandCyan)
            } else {
                RoundedRectangle(cornerRadius: normalize(2))
                    .strokeBorder(Color.brandCyan.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                    .frame(width: normalize(11), height: normalize(11))
            }

            // KARAR 105: ad sunucudan ("Omegatsu Master"); sabit tablo yok.
            // Boşluklu ad bitişikten uzun → 10 pt çipte tek satır, küçülür.
            Text(item.displayName(katalog: lfaVM.katalogAdi))
                .font(.inter(normalize(10), weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundStyle(item.equipped ? Color.rdlMetin : Color.rdlMetin.opacity(0.4))
        }
    }

    // MARK: - Active Badge (Set Complete)
    private func activeBadgeView(_ active: BadgeStatus.ActiveBadge) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                // Kazanılmış unvan madalyası — ham 🏅 emoji yerine token'lı
                // SF Symbol (brandGold kanonu; kart zaten altın glow'da).
                Image(systemName: "rosette")
                    .font(.system(size: normalize(16), weight: .semibold))
                    .foregroundStyle(Color.brandGold)

                VStack(alignment: .leading, spacing: 2) {
                    // KARAR 105 · Server 304: `passiveName` (katalog adı) ??
                    // envanter/kuşanılı sunucu adı ?? kod; kod yoksa `displayName`.
                    Text(verbatim: active.pasifAdi(katalog: lfaVM.katalogAdi))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.brandGold)

                    // KARAR 67 (D6) — pasifin kendi seviyesi + durumu.
                    if active.passiveState != nil {
                        Text(Self.durumSatiri(active))
                            .rdlYazi(.rozet)
                            .skSatirSarar()   // #469: durum satırı küçülmez; sığmazsa sözcük arasından alt satır
                            .foregroundStyle(active.uyuyor ? Color.rdlSoluk : Color.brandCyan)
                    }
                    if active.uyuyor {
                        Text(AppLocale.t("lfa.passive.asleep.line"))
                            .rdlYazi(.bilgi)
                            .foregroundStyle(Color.rdlSoluk)
                    }

                    if let desc = active.description {
                        Text(desc)
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.rdlMetin.opacity(0.5))
                    }
                }
            }

            // Passives
            if let passives = active.passives, !passives.isEmpty {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(passives) { passive in
                        HStack(spacing: normalizeWidth(6)) {
                            Circle()
                                .fill(Color.brandGold)
                                .frame(width: normalize(5), height: normalize(5))

                            Text(passive.displayLabel)
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))

                            Spacer()

                            // KARAR 66 — Gold bonusu yüzdesini ve tavanını
                            // satırın kendisinde söyler; "70x" çarpan değildi.
                            if !passive.goldBonusu {
                                Text(formatPassiveValue(passive.value))
                                    .font(.inter(normalize(12), weight: .bold))
                                    .foregroundStyle(Color.brandGold)
                            }
                        }
                    }
                }
                .padding(normalizeWidth(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.brandGold.opacity(0.06))
                )
            }
        }
    }

    // MARK: - Locked Badge
    private var lockedBadgeView: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "lock.fill")
                .font(.system(size: normalize(16)))
                .foregroundStyle(Color.rdlMetin.opacity(0.25))

            VStack(alignment: .leading, spacing: 2) {
                // RelicLore tonu — dürüst, baskısız; ödül şeffaf kalır.
                Text(AppLocale.t("activity.badge.incomplete"))
                    .font(.inter(normalize(11), weight: .medium))
                    .italic()
                    .foregroundStyle(Color.rdlMetin.opacity(0.4))
                // KARAR 67 (D9): "UNLOCKS: ULTIMATE MASTER BADGE" eski
                // blueprint sözüydü — canlı kural herhangi 3 LFA eşyası +
                // sahip olunan bir eşyanın kendi seviyesinde pasifi. Kapsam
                // yazılır (`activity.badge.unlocks` satırı tabloda KALDI).
                Text(AppLocale.t("lfa.passive.badgeRule"))
                    .foregroundStyle(Color.rdlMetin.opacity(0.45))
                    .rdlYazi(.bilgi)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, normalizeHeight(4))
    }

    // MARK: - Helpers
    static func durumSatiri(_ active: BadgeStatus.ActiveBadge) -> String {
        if active.uyuyor { return AppLocale.t("lfa.passive.state.asleep") }
        let durum = AppLocale.t("lfa.passive.state.active")
        guard let lvl = active.passiveLevel else { return durum }
        return AppLocale.t("lfa.passive.level", TrueScale.exact(lvl, dil: AppLocale.paraDili)) + " · " + durum
    }

    private func formatPassiveValue(_ value: Double) -> String {
        // KARAR 62 (I-K6-9): EN `1.5x` · TR `1,5x`; tam sayıda ondalık yok.
        SKSayi.sayi(value, hane: value == value.rounded() ? 0 : 1, dil: AppLocale.paraDili) + "x"
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        LFABadgeSection()
            .environmentObject(LFAViewModel())
            .environmentObject(MainFlowRouter())
            .padding()
    }
}
