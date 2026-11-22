//
//  LFAActivityCard.swift
//  CryptoHighway
//
//  Activity sayfasının ana feature CTA kartı — Laser Focus Again gameplay'e
//  push eden HUD-stil component. Daily Challenge (.orange) ve Crypto Market
//  (.cyan) kartlarının üçüncü kardeşi: HoloFrame .purple ("ultimate flow"
//  accent) — meditative/focus tonu, "enter the loop" davetiyesi.
//
//  Anatomy aynı 3 kartta korunur:
//   • Hero glyph (hairline ring + radial glow + central icon)
//   • Wordmark monospace tracker (süssüz mono-caps — ◇ seremoni katına rezerve)
//   • Title (DM Sans bold) + 2-line description
//   • Status pill (sol footer)
//   • Gradient CTA capsule (sağ footer)
//
//  Compliance: LFA gameplay simulated focus training; gerçek değer yok.
//  "GAMEPLAY ONLY" chip eklenmedi çünkü LFA pure-game (trading sim değil),
//  ek uyarı false-flag olur. Memory feedback_language_tone — fraud/
//  saldırgan dil kullanma; "training" çerçevesi tercih edildi.
//
//  Performans: HoloFrame uyarısı uyarınca repeatForever yok; sadece status
//  badge'in subtle opacity nefesi (no animation eklemedim — pure static).
//

import SwiftUI

struct LFAActivityCard: View {
    private let purple = Color.brandPurple
    private let dark = Color.inkOnAccent

    var onEnter: () -> Void

    /// 2026-07-19 dalga 3 kademelendirme — Activity'nin alt yarısı üç özdeş
    /// HUD kartı art arda tekrarlıyordu ("aynı ekranı üç kez görüyorum"
    /// yorgunluğu). LFA zaten ekranın üstünde LFACore olarak yaşıyor; nav
    /// kartı kompakt satıra iner. Daily tam kart kalır (günün önceliği);
    /// Market kartı compliance yükü taşıdığından DOKUNULMAZ.
    var compact: Bool = false

    var body: some View {
        if compact {
            compactRow
        } else {
            fullCard
        }
    }

    private var fullCard: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            topRow
            footerRow
        }
        .padding(normalize(12))
        .holoFrame(accent: .purple, label: AppLocale.t("activity.card.focusLoop"))
        .contentShape(Rectangle())
        .onTapGesture {
            hapticFeedback()
            onEnter()
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    // MARK: - Kompakt satır (kademelendirme varyantı)

    private var compactRow: some View {
        HStack(spacing: normalizeWidth(12)) {
            ZStack {
                Circle()
                    .stroke(purple.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(38), height: normalize(38))
                Image(systemName: "target")
                    .font(.system(size: normalize(16), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.brandLavanta, Color.brandPurple],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("activity.lfa.protocol"))
                    .foregroundStyle(purple)
                    .rdlYazi(.satir)
                Text(AppLocale.t("lfa.name"))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
            }

            Spacer(minLength: 0)

            HStack(spacing: normalizeWidth(4)) {
                Text(AppLocale.t("etiket.enter"))
                    .foregroundStyle(purple)
                    .rdlYazi(.bolum)
                Image(systemName: "arrow.right")
                    .font(.system(size: normalize(10), weight: .black))
                    .foregroundStyle(purple)
            }
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(purple.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(purple.opacity(0.25), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            hapticFeedback()
            onEnter()
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    // MARK: - Top: hero + content + ready badge

    private var topRow: some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            heroGlyph

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t("activity.lfa.protocol"))
                    .foregroundStyle(purple)
                    .rdlYazi(.satir)

                Text(AppLocale.t("lfa.name"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar()   // #470: başlık küçülmez, sığmazsa sözcük arasından sarar

                Text(AppLocale.t("activity.lfa.desc"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.65))
                    .skSatirSarar()   // #470: açıklama iki satırda kesilmez, gerektiği kadar sarar
                // LFA anlatısı ⓘ'de (Server `ch.activity.lfa`, iki katman §4).
                SKBilgiDugmesi(kimlik: "ch.activity.lfa")
            }

            Spacer(minLength: 0)

            readyBadge
        }
    }

    // MARK: - Footer: status pill + ENTER LFA CTA

    private var footerRow: some View {
        // #470: ortak alt satır (Piyasa Operasyonları ile aynı rol) — yan yana sığmazsa çip üstte, eylem altında.
        ActivityKartAltSatiri { statusPill } eylem: { enterCTA }
    }

    // MARK: - Hero glyph (Daily/Crypto mirror, purple accent + target icon)

    private var heroGlyph: some View {
        ZStack {
            Circle()
                .stroke(purple.opacity(0.45), lineWidth: 1)
                .frame(width: normalize(54), height: normalize(54))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.brandPurple.opacity(0.30), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(24)
                    )
                )
                .frame(width: normalize(46), height: normalize(46))

            Image(systemName: "target")
                .font(.system(size: normalize(20), weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandLavanta, Color.brandPurple],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: purple.opacity(0.6), radius: 6)
        }
        .frame(width: normalize(58), height: normalize(58))
    }

    // MARK: - "READY NOW" badge (top-right)

    private var readyBadge: some View {
        HStack(spacing: normalizeWidth(4)) {
            Circle()
                .fill(Color.brandCyan)
                .frame(width: normalize(6), height: normalize(6))
                .shadow(color: Color.brandCyan.opacity(0.6), radius: 3)
            Text(AppLocale.t("etiket.ready"))
                .foregroundStyle(Color.brandCyan)
                .rdlYazi(.satir)
                .skSatirSarar(dogalEn: true)   // #470: rozet doğal eninde, sözcük bölünmez
        }
        .padding(.horizontal, normalizeWidth(6))
        .padding(.vertical, normalizeHeight(4))
        .brandChipBackground(accent: Color.brandCyan)
    }

    // MARK: - Status pill (left footer)

    private var statusPill: some View {
        // Üç isimli süs pili (FOCUS • DROP • CHAIN) tek anlamlı etikete
        // indirildi — kardeş kartlar (Daily countdown / READY) footer'da
        // tek sinyal taşıyor; bu da öyle. Kavramlar kartın açıklamasında.
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "scope")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(purple)
            Text(AppLocale.t("activity.lfa.focusLoop"))
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
                .rdlYazi(.satir)
                .skSatirSarar()   // #470: çip yazısı sözcük ortasından bölünmez
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .brandChipBackground(accent: purple)
    }

    // MARK: - ENTER LFA CTA

    private var enterCTA: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(AppLocale.t("activity.lfa.enter"))
                .foregroundStyle(dark)
                .rdlYazi(.eylem)
            Image(systemName: "arrow.right")
                .font(.system(size: normalize(11), weight: .black))
                .foregroundStyle(dark)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.brandLavanta, Color.brandPurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .shadow(color: purple.opacity(0.4), radius: 6)
    }
}
