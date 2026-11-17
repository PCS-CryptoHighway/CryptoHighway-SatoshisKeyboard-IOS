//
//  GameModulesCard.swift
//  CryptoHighway
//
//  Faz A — Activity > GAME MODULES giriş kartı. Self-gating: hiçbir
//  oyun modülü available değilken EmptyView (SIFIR iz — dark-launch).
//  LFA kalp statüsü korunur: kart LFA kartının ALTINDA yaşar, LFA'dan
//  daha sessiz bir dilde (tek satır + çip; hero yarışı yok).
//

import SwiftUI

struct GameModulesCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var arenaVM = FightArenaViewModel.shared

    var body: some View {
        if arenaVM.isAvailable {
            Button {
                hapticFeedback()
                router.pushGamesHub()
            } label: {
                HStack(spacing: normalizeWidth(12)) {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.brandCyan.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .strokeBorder(Color.brandCyan.opacity(0.3), lineWidth: 1)
                            )
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: normalize(14), weight: .bold))
                            .foregroundStyle(Color.brandCyan)
                    }
                    .frame(width: normalize(36), height: normalize(36))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppLocale.t("activity.gameModules"))
                            .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                            .foregroundStyle(Color.brandCyan)
                            .tracking(1)

                        Text(AppLocale.t("activity.gameModules.sub"))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .lineLimit(1)
                    }

                    Spacer()

                    // iOS Blok 163: çip tablodan (DŌJŌ özel ad; LIVE → CANLI). Önce sabit EN.
                    BrandChip(AppLocale.t("activity.gameModules.live"), accent: Color.brandCyan)
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(Color.deepNavy.opacity(0.45))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .strokeBorder(Color.brandCyan.opacity(0.18), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(LFAPressStyle())
            // 🔴 HUB ANATOMİSİNE KATILDI (2026-09-15 · hub_anatomisi_guard)
            //    Bölümün KENDİ sözleşmesi 2026-05-03'te yazılmıştı:
            //    *"Üçü de aynı HUD anatomisinde (HoloFrame + hero glyph +
            //    monospace tracker + gradient CTA), accent'ler farklı."*
            //    Bu kart o tarihten SONRA hub'a girdi ve hiçbir kapı
            //    aynı dili konuşup konuşmadığını sormadı — yorum kural
            //    değildir. Yeni görsel dil İCAT EDİLMEDİ: oyunun kendi
            //    `holoFrame`i (köşe ayracı + aksan) yüzeye taşındı.
            //    Kimlik rengi kartın KENDİ aksanı; geometri değişmedi.
            .holoFrame(accent: .cyan)
            .padding(.horizontal, normalizeWidth(16))
            // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
            .task {
                #if DEBUG || SK_K4_ABLATION
                await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                #endif
                arenaVM.fetchIfStale()
            }
        } else {
            // Karanlık — yalnız fetch dener, layout'ta iz bırakmaz.
            Color.clear
                .frame(height: 0)
                .task {
                    #if DEBUG || SK_K4_ABLATION
                    await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                    #endif
                    arenaVM.fetchIfStale()
                }
        }
    }
}
