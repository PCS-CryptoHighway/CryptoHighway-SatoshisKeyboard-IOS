//
//  LFAEquipmentSection.swift → Activity Equipment Slots
//  CryptoHighway
//
//  Activity sayfasındaki 3 equipment slot'u (premium görsel dil):
//  Slot 1 (LFA)      → tıkla → LFA core settings
//  Slot 2 (TERMINAL) → varış yüzeyi YOK: SEALED (rozet 2026-08'de
//  'Soon'dan çevrildi — 'soon' zımni vaattir, SideMenu hüküm 5 ile aynı sınıf)
//  Slot 3 (PRO)      → tıkla → Crypto/Pro equipment sayfası
//

import SwiftUI

struct LFAEquipmentSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var router: MainFlowRouter
    #if DEBUG || SK_K4_ABLATION
    // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`): kimlik başına doğum/ölüm. Yayını yok;
    // anahtar yoksa kayıt yok. Release'te derlenmez.
    @StateObject private var k4Ornek = SKK4Ornek("lfaequip")
    #endif

    // 2026-07-21 — Renk authentic app paletinde (brandCyan; Terminal/Pro tutarlı).
    // Doktrin kimliği yapısal chrome'a değil, kimlik-özel yerlere (hero/dünya/
    // lazer) ait — kullanıcı: "Terminal/Pro ile authentic renkler daha iyi."

    // 2026-07-20 — Premium yüzey artık SAKİN (repeatForever kaldırıldı).
    // Hemen üstteki StreakHeroCard bilinçle "sustained motion YOK" diye
    // sadeleştirilmişken 3 slotun kesintisiz soluması restless yüzey
    // yaratıyordu (RDL repeatForever-yasağı). Değerler statik orta
    // noktaya sabitlendi; premium his hairline + gradient + glow ile korunur.

    var body: some View {
        // Blok 375 · KARAR 93 — `/v3/badges` cevapsızsa yuvalar "0/3" demez
        // (veri yok ≠ eşya yok); altında onaylı tek satır hâl.
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(12)) {
                // Slot 1: LFA equipment — LFA core settings'e gider.
                premiumSlotCard(
                    name: "LFA",
                    icon: "scope",
                    badgeSlot: lfaVM.badgeSlot(forSlot: 1),
                    onTap: { router.pushLFACoreSettings() }
                )

                // Slot 2: TERMINAL equipment — Item Terminal (swap) için.
                // Varış yüzeyi henüz YOK → SEALED rozeti (zımni vaat taşımayan
                // dil); yuva SİLİNMEZ, işlev korunur ([[feedback-transform-dont-delete]]).
                premiumSlotCard(
                    name: "TERMINAL",
                    icon: "arrow.left.arrow.right",
                    badgeSlot: lfaVM.badgeSlot(forSlot: 2),
                    onTap: nil
                )

                // Slot 3: PRO equipment — Crypto Market loadout'una gider.
                premiumSlotCard(
                    name: "PRO",
                    icon: "chart.line.uptrend.xyaxis",
                    badgeSlot: lfaVM.badgeSlot(forSlot: 3),
                    onTap: { router.pushCryptoEquipment() }
                )
            }
            if lfaVM.badgeSlots.isEmpty, let hal = lfaVM.badgeSlotsHali {
                SKYuzeyDurumu(metin: hal.metin)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        // Blok 263 (ölçüldü, 219 izi): `.onAppear` ilk kuruluş turunun İÇİNDE
        // koşar; `fetchAllBadgeSlots` → `@Published` setter o turda 71 ms
        // (Activity'ye ilk dokunuşun 422–431 ms takılmasının parçası). `.task`
        // aynı görünme olayına bağlıdır ama bir SONRAKİ turda koşar: çağrı
        // sayısı, sırası ve sonucu aynen — yalnız ilk kare önce çizilir.
        // 🔒 Nöbet: tools/perf/ilk_dokunus_guard.py (Y1: lfaVM fetch onAppear'da olamaz).
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik("lfaequip")   // Blok 365 K4 (v) + Blok 371 `kimlik` etiketi; varsayılan kapalı
            #endif
            lfaVM.fetchAllBadgeSlots()
        }
    }

    // MARK: - Premium Slot Card — LFALaser görsel dili

    /// Premium equipment slot — deep navy gradient bg + cyan laser stroke
    /// gradient + pulsing accent glow + concentric ring around icon. Frame
    /// 80×variable, 10pt vertical padding, icon→name→count akışı korunur.
    /// `onTap == nil` ise disabled state + SEALED rozeti gösterilir (fonksiyon
    /// korunur, görsel premium kalır).
    @ViewBuilder
    private func premiumSlotCard(
        name: String,
        icon: String,
        badgeSlot: BadgeSlot?,
        onTap: (() -> Void)?
    ) -> some View {
        let isComplete = badgeSlot?.setComplete ?? false
        let paragon = badgeSlot?.paragon ?? 0
        let equippedCount = badgeSlot?.equippedItems.count ?? 0
        // Blok 375: sunucu cevap vermediyse sayı BİLİNMİYOR — "0/3" yazılmaz.
        let sayiBilinmiyor = badgeSlot == nil && lfaVM.badgeSlotsHali != nil
        let frameColor = badgeSlot?.frameColor ?? Color.dropBasicGriHex
        let isDisabled = onTap == nil
        let accent = Color.brandCyan   // authentic app rengi (Terminal/Pro tutarlı)

        Button {
            if let onTap {
                hapticFeedback()
                onTap()
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                // Premium icon block — concentric ring + glow halo + icon.
                ZStack {
                    // Outer ring — statik premium hairline (orta değer).
                    Circle()
                        .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                        .frame(width: normalizeWidth(48), height: normalizeWidth(48))

                    // Inner steady ring (premium hairline).
                    Circle()
                        .strokeBorder(accent.opacity(0.35), lineWidth: 0.5)
                        .frame(width: normalizeWidth(42), height: normalizeWidth(42))

                    // Icon plate — accent gradient fill (laser-source feel).
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.brandCyan.opacity(0.22),
                                    Color.brandCyan.opacity(0.08),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .stroke(accent.opacity(0.5), lineWidth: 0.8)
                        )

                    // Icon with cyan glow shadow.
                    Image(systemName: icon)
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(accent)
                        .shadow(color: accent.opacity(0.7), radius: 3)

                    // Sealed badge for disabled slots (post-launch).
                    // 'Soon' TR'ye 'Yakında' çevriliyordu (EN yüzeyde tek TR kelime)
                    // + zımni vaatti — SideMenu hüküm 5 ile aynı sınıf: SEALED.
                    if isDisabled {
                        Text("SEALED")
                            .font(.inter(normalize(7), weight: .black))
                            .foregroundStyle(Color.rdlZemin)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, 0)
                            .background(
                                Capsule().fill(accent.opacity(0.85))
                            )
                            .skHarfAraligi(0.5)
                            .offset(x: normalizeWidth(18), y: -normalizeHeight(18))
                            .skTekSatir()
                    }
                }

                // Name — bright (no muted fade for premium slot).
                Text(name)
                    .foregroundStyle(Color.rdlMetin)
                    .rdlYazi(.bolum)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                // Paragon or count — completion uses gold (frameColor),
                // active uses accent cyan (premium hierarchy).
                // ZERO LAW (Doktrin 2. Kural) — kuşanmamış oyuncuda üç slot
                // kartı da "0/3" basıyordu; paragon'suz tam sette "P.0".
                // Sıfır glifi yerine ileri bakan hedef / durum kelimesi.
                if isComplete {
                    Text(paragon > 0 ? "P.\(paragon)" : AppLocale.t("lfa.equipment.complete"))
                        .font(.inter(normalize(paragon > 0 ? 9 : 8), weight: .bold))
                        .foregroundStyle(Color(hex: frameColor))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    Text(sayiBilinmiyor ? "—" : (equippedCount > 0 ? "\(equippedCount)/3" : ZeroLaw.toTarget(3)))
                        .font(.inter(normalize(9), weight: .bold))
                        .foregroundStyle(accent.opacity(0.7))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(width: normalizeWidth(80))
            .padding(.vertical, normalizeHeight(8))
            .background {
                // Deep navy gradient — LFALaser bgDeep palette.
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(
                        LinearGradient(
                            colors: [Color.deepNavy.opacity(0.45), Color.bgDeepEnd.opacity(0.45)],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .overlay(
                // Cyan laser stroke — statik gradient (üst parlak, alt sönük).
                RoundedRectangle(cornerRadius: normalize(12))
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.brandCyan.opacity(0.4),
                                Color.brandCyan.opacity(0.15),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            // Outer cyan glow — statik derinlik (sabit).
            .shadow(color: accent.opacity(0.2), radius: 8)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.55 : 1)
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        LFAEquipmentSection()
            .environmentObject(LFAViewModel())
            .environmentObject(MainFlowRouter())
            .padding()
    }
}
