//
//  DailyReturnActivityCard.swift
//  CryptoHighway
//
//  FAZ-2 — Activity ekranı Daily Return giriş kartı. Self-gating:
//  server available:false iken EmptyView (SIFIR iz — dark-launch).
//  Timer YOK (Activity scroll bütçesi); sıfırlama bilgisi statik.
//  Tap → sahne (auto-shown durumundan bağımsız, manuel her zaman açılır).
//

import SwiftUI

struct DailyReturnActivityCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @ObservedObject private var vm = DailyReturnViewModel.shared

    /// Dalga 6 (CR sandık döngüsü şeffaflığı) — yarının track girdisi:
    /// cycleDay+1 (döngü sonunda başa sarar). Track yüklü değilse nil →
    /// önizleme hiç render olmaz (self-gating).
    private var tomorrowEntry: DailyReturnTrackEntry? {
        guard let home = vm.home, let track = home.track, !track.isEmpty,
              let today = home.today else { return nil }
        let nextDay = (today.cycleDay % track.count) + 1
        return track.first { $0.day == nextDay }
    }

    /// Ryu — claim-hazır çekim glow rengi: kuşanılan doktrin aksanı; kuşanma
    /// yoksa nötr amber (brandGold DEĞİL — guardrail 2). Kimlik bağı: claim anı.
    private var claimGlow: Color {
        (IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent
            ?? Color.brandAmber).glowShadow()
    }

    /// Z-15 — sunucu reset ISO'sunu OYUNCUNUN yerel saatine çevirir.
    /// Çözülemezse dürüst geri düşüş: "00:00 UTC" (uydurma saat basılmaz).
    private static func localReopenTime(_ iso: String?) -> String {
        guard let iso else { return "00:00 UTC" }
        let f1 = ISO8601DateFormatter()
        f1.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let f2 = ISO8601DateFormatter()
        f2.formatOptions = [.withInternetDateTime]
        guard let d = f1.date(from: iso) ?? f2.date(from: iso) else { return "00:00 UTC" }
        let out = DateFormatter()
        out.timeStyle = .short
        out.dateStyle = .none
        return out.string(from: d)
    }

    var body: some View {
        if let home = vm.home, home.available, let today = home.today {
            Button {
                hapticFeedback()
                // Sahne her hesaba açılır (takvim + seri görünür); KARAR 53 (d)
                // "Topla" yerine bağlama yolunu sahnenin CTA'sı çizer.
                vm.requestPresentation(source: "activity_card")
            } label: {
                HStack(spacing: normalizeWidth(12)) {
                    // W8 (F4.2) — streak 0'da kazanılmamış rozet basılmaz;
                    // yer tutucu hizayı korur (StreakHub/TopNavigatorBar emsali).
                    if (home.streak?.current ?? 0) > 0 {
                        StreakBadgeView(
                            streak: home.streak?.current ?? 0,
                            size: normalize(34)
                        )
                    } else {
                        Color.clear.frame(width: normalize(34), height: normalize(34))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppLocale.t("activity.dailyReturn.title"))
                            .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                            .foregroundStyle(Color.brandGold)
                            .tracking(1)

                        // Z-15 — kart "00:00 UTC" derken sahne göreli saat
                        // söylüyordu (iç tutarsızlık) ve UTC oyuncunun saati
                        // değil. Kapı YEREL saatle söylenir; gün aidiyeti
                        // ikinci satırda kalır.
                        Text(
                            today.baglamaGerekli
                                // KARAR 53 (e): ödül duvarının tek metni.
                                ? AppLocale.t("sk.terminal.hata.hesapBagla")
                                : today.claimable
                                ? AppLocale.t("activity.dailyReturn.ready", today.cycleDay)
                                : AppLocale.t("activity.dailyReturn.sealed",
                                              Self.localReopenTime(today.nextClaimAt))
                        )
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        if !today.claimable {
                            Text(AppLocale.t("activity.dailyReturn.dayYours", today.cycleDay))
                                .foregroundStyle(Color.brandGold.opacity(0.7))
                                .rdlYazi(.mantra)
                        }
                    }

                    Spacer()

                    if today.baglamaGerekli {
                        // Reddedilecek "READY" çizilmez; ödül duvarının işareti.
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .font(.body.weight(.bold))
                            .foregroundStyle(Color.brandAmber)
                    } else if today.toplanabilir {
                        Text(AppLocale.t("etiket.ready"))
                            .rdlYazi(.bolum)
                            .foregroundStyle(Color.inkOnAccent)
                            .padding(.horizontal, normalizeWidth(8))
                            .padding(.vertical, normalizeHeight(4))
                            .background(Capsule().fill(Color.brandGold))
                            .skTekSatir()
                    } else {
                        // Dalga 6 — claim edilince kart ölmez: yarının ödülü
                        // soluk önizleme (CR sandık şeffaflığı; timer/baskı yok).
                        VStack(spacing: 2) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: normalize(16), weight: .bold))
                                .foregroundStyle(Color.brandCyan.opacity(0.8))

                            if let next = tomorrowEntry {
                                HStack(spacing: normalizeWidth(2)) {
                                    Text(AppLocale.t("etiket.tomorrow"))
                                        .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                                        .tracking(1)
                                        .foregroundStyle(Color.rdlSolukIkincil)
                                    if let item = next.items.first {
                                        ItemIcon(itemCode: item.itemCode, imageUrl: nil, size: normalize(13))
                                            .opacity(0.45)
                                    } else if next.gold > 0 {
                                        Text("+\(next.gold)g")
                                            .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                                            .foregroundStyle(Color.brandGold.opacity(0.5))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.deepNavy.opacity(0.45))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .strokeBorder(
                                    Color.brandGold.opacity(today.toplanabilir ? 0.4 : 0.15),
                                    lineWidth: 1
                                )
                        )
                        // Ryu — "ödülün hazır, gel al" claim-hazır çekimi: kart
                        // kuşanılan doktrin aksanıyla yanar (QuestStrip dili ile
                        // parite). repeatForever YOK (statik), EffectsSettings.glowOn
                        // gate + intensity (guardrail 8); Low Power'da gerçek 0 radius.
                        .shadow(
                            color: today.toplanabilir ? claimGlow : .clear,
                            radius: (today.toplanabilir && EffectsSettings.glowOn)
                                ? normalize(7) * CGFloat(EffectsSettings.intensity) : 0
                        )
                )
            }
            .buttonStyle(ScaleButtonStyle())
            // 🔴 HUB ANATOMİSİNE KATILDI (2026-09-15 · hub_anatomisi_guard)
            //    Bölümün KENDİ sözleşmesi 2026-05-03'te yazılmıştı:
            //    *"Üçü de aynı HUD anatomisinde (HoloFrame + hero glyph +
            //    monospace tracker + gradient CTA), accent'ler farklı."*
            //    Bu kart o tarihten SONRA hub'a girdi ve hiçbir kapı
            //    aynı dili konuşup konuşmadığını sormadı — yorum kural
            //    değildir. Yeni görsel dil İCAT EDİLMEDİ: oyunun kendi
            //    `holoFrame`i (köşe ayracı + aksan) yüzeye taşındı.
            //    Kimlik rengi kartın KENDİ aksanı; geometri değişmedi.
            .holoFrame(accent: .orange)
            .padding(.horizontal, normalizeWidth(16))
            // Hayalet-boşluk fix: üst padding call-site'tan (ActivityView) buraya
            // taşındı — karanlık/else dalında padding de render olmaz (sıfır iz).
            .padding(.top, normalizeHeight(20))
            // İŞLEV #8 — kartın kendi fetch nabzı (QuestStripView paritesi):
            // tek sessiz fetch düşüşü giriş yüzeyini kalıcı yok edemez.
            // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
            .task {
                #if DEBUG || SK_K4_ABLATION
                await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                #endif
                vm.fetchIfStale()
            }
        } else {
            // Karanlık/boş — yalnız fetch dener, iz bırakmaz (self-gating korunur).
            Color.clear
                .frame(height: 0)
                .task {
                    #if DEBUG || SK_K4_ABLATION
                    await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                    #endif
                    vm.fetchIfStale()
                }
        }
    }
}
