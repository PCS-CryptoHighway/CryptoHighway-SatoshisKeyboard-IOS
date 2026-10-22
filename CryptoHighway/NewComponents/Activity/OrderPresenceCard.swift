//
//  OrderPresenceCard.swift
//  CryptoHighway
//
//  Community — Doctrine Orders Activity presence kartı. Aidiyetin HER GÜN
//  görünürlüğü ("presence" bağı): kendi Order'ın + Convergence pozisyonun +
//  canlı feed teaser'ı. Tap → Order Hub. Self-gating: available:false ya da
//  Order yoksa SIFIR iz (belonger'lara özel). OrderHubView diliyle tutarlı.
//

import SwiftUI

struct OrderPresenceCard: View {
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var vm = OrdersViewModel.shared

    private func set(_ order: String) -> IdentitySet? { IdentitySet(rawValue: order.lowercased()) }
    private func accent(_ order: String) -> Color { set(order)?.accent ?? .brandCyan }
    /// Halk adı TABLODAN (iOS Blok 163) — OrderHub'ın okuduğu aynı anahtar
    /// (`purchase.orders.people.*`); kart başlığında baş harf büyür (OrderHub
    /// `peopleTitle` kalıbı). EN bayt bayt eski söz ("The Still Hand"); TR'de
    /// "the" taşınmaz ("Still Hand"). Önce kodda sabit EN'di → TR oyuncu EN görüyordu.
    private func people(_ order: String) -> String {
        let p: String
        switch set(order) {
        case .bushido: p = AppLocale.t("purchase.orders.people.bushido")
        case .tempest: p = AppLocale.t("purchase.orders.people.tempest")
        case .tetsu: p = AppLocale.t("purchase.orders.people.tetsu")
        case .none: p = AppLocale.t("purchase.orders.people.none")
        }
        return p.prefix(1).buyukHarf(.kod) + p.dropFirst()
    }

    var body: some View {
        Group {
            if let s = vm.standings, s.available, let me = s.me,
               let orders = s.orders, orders.contains(where: { $0.order == me.order }) {
                card(me: me, orders: orders, feed: s.feed ?? [])
            } else {
                Color.clear.frame(height: 0)
            }
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            vm.fetchIfStale()
        }
    }

    private func card(me: OrderMeDTO, orders: [OrderStandingDTO], feed: [OrderFeedItemDTO]) -> some View {
        let acc = accent(me.order)
        let rank = (orders.firstIndex { $0.order == me.order } ?? 0) + 1
        let members = orders.first(where: { $0.order == me.order })?.members ?? 0
        let teaser = feed.first
        return Button {
            hapticFeedback()
            SFXManager.shared.playEnhanced(ActionSound.select)
            router.pushOrderHub()
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                ZStack {
                    Circle().fill(acc.opacity(0.16)).frame(width: normalize(40), height: normalize(40))
                    Image(systemName: "flame.fill")
                        .font(.system(size: normalize(16), weight: .bold))
                        .foregroundStyle(acc)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: normalizeWidth(4)) {
                        Text(String(format: AppLocale.t("orders.youAre"), people(me.order)))
                            .foregroundStyle(acc)
                            .rdlYazi(.bolum)
                            .lineLimit(1)
                    }
                    // Dürüstlük fix (denetim, MEDIUM): `rank` ORDER'ın Convergence
                    // sıralaması — oyuncunun kişisel sırası DEĞİL. "you #1" her
                    // üyeye kendini birinci sanma yanılgısı veriyordu.
                    // ZERO LAW (Doktrin 2. Kural) — haftalık reset sonrası satır
                    // "your 0" basıyordu. Katkı sayacı kımıldamadıysa rakam
                    // değil ileri bakan eşik cümlesi; sahte puan uydurulmaz.
                    // iOS Blok 163: satır TABLODAN (`orders.presence.*`); önce kodda
                    // sabit EN'di. Sayı biçimi aynı (oyuncunun para dili, kısa).
                    let mine = me.points > 0
                        ? AppLocale.t("orders.presence.mine", formatToShortNumber(me.points, dil: AppLocale.paraDili))
                        : AppLocale.t("orders.presence.mine.zero")
                    Text(members > 0
                         ? AppLocale.t("orders.presence.line",
                                       formatToShortNumber(members, dil: AppLocale.paraDili), rank, mine)
                         : AppLocale.t("orders.presence.line.solo", rank, mine))
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    if let teaser {
                        HStack(spacing: 4) {
                            Image(systemName: teaser.kind == "JOIN" ? "person.badge.plus" : (teaser.kind == "DROP" ? "sparkles" : "bolt.fill"))
                                .font(.system(size: normalize(8), weight: .bold))
                            Text("\(teaser.username) · \(teaser.label)")
                                .font(.system(size: normalize(8), weight: .medium, design: .monospaced))
                                .lineLimit(1)
                        }
                        .foregroundStyle(acc.opacity(0.75))
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12), weight: .bold))
                    .foregroundStyle(acc.opacity(0.6))
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.deepNavy.opacity(0.45))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(acc.opacity(0.3), lineWidth: 1)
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
        .holoFrame(accent: .cyan)
        .padding(.horizontal, normalizeWidth(16))
    }
}
