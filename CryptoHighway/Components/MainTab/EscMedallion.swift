//
//  EscMedallion.swift
//  CryptoHighway
//
//  MÜHÜR 2026-08-29 — A.2: TEK TUŞ (ESC KURALI).
//
//  NİYE TEK TUŞ:
//    Eski alt çubukta ÜÇ EŞİT SEKME vardı (LFA · Terminal · Pro) ve her biri
//    kendini kök ilan ediyordu — oyuncu nerede olduğunu tuşlardan öğrenemezdi.
//    Yeni anatomide tek kök (EV) ve tek tuş var. Tuş HER EKRANDA aynı yerde
//    durur ve İŞLEVİ ASLA DEĞİŞMEZ: sabit yıldız + kas hafızası.
//
//  SÖZLEŞME (Reader kararı v2 — plan "TEK TUŞ JEST HARİTASI"):
//    · BAS         → her ekrandan EV'e döner.
//    · EV'DEYKEN   → VİTRİN'e çevirir (iki kök yüzey, tek jest).
//    · AYNI YÜZEY  → başa kaydır / yenile (yığın zaten kökteyse).
//    · BASILI TUT  → DŌJŌ KİLİDİ: odaya kapanırsın, gezinme kilitlenir; tekrar
//                    basılı tut → çıkar. Kaza önlemi DEĞİL, İRADE TAAHHÜDÜ.
//    · ÇİFT-TIK ve KAYDIRMA REDDEDİLDİ (300ms gecikme / home-indicator çakışması).
//      Gizli jest bütçesi basılı-tut ile DOLDU; başka gizli jest yoktur.
//
//  ETİKET NİYE VAR: tuvalin ilk oyuncu testinde yalnız ikon değişimi Reader'ı
//  YANILTTI ("neye basınca ne oluyor?"). Madalyonun altındaki mini etiket
//  HEDEFİ yazar — tuş ne yapacağını hep söyler, tahmin ettirmez.
//
//  120Hz: `repeatForever` YOK. Flip tek atışlık `RDLMotion.state`; sönme tek
//  atışlık `RDLMotion.reveal`. Sürekli dönen hiçbir katman yok.
//

import SwiftUI

struct EscMedallion: View {
    /// Şu an EV'de miyiz? Hedef bundan türer: EV'deysek hedef VİTRİN, değilsek EV.
    let isOnEV: Bool
    /// DŌJŌ KİLİDİ açık mı? Açıkken tuş kilit ikonuna döner, gezinme durur.
    let isLocked: Bool
    /// Zincir yüzeyinde miyiz? (tap-frekans sayfası) — tuş kendiliğinden söner.
    let dimmed: Bool

    let onTap: () -> Void
    let onHold: () -> Void

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    /// Hedef VİTRİN mi? (EV'deysek evet.) Kilitliyken hedef yoktur.
    private var targetIsVitrin: Bool { isOnEV }

    private var iconName: String {
        if isLocked { return "lock.fill" }
        return targetIsVitrin ? "square.grid.2x2.fill" : "house.fill"
    }

    private var labelKey: String {
        if isLocked { return "nav.esc.dojo" }
        return targetIsVitrin ? "nav.esc.vitrin" : "nav.esc.ev"
    }

    /// Sönük hâl: zincir yüzeyinde kaza basışını caydırır ama TUŞ ÇALIŞMAYA
    /// DEVAM EDER — görünmez olmak işlevi kaldırmak değildir (ESC sabittir).
    private var shellOpacity: Double { dimmed ? 0.32 : 1.0 }

    var body: some View {
        VStack(spacing: normalizeHeight(3)) {
            Button {
                // ÜÇ DUYU BURADA, TEK YERDE: göz (ScaleButtonStyle basılı hâli) ·
                // kulak · ten. Kök (`MainTabView`) yalnız GEZİNMEyi tutar.
                //
                // NİYE `tab` DEĞİL: sekme geçiş sesinin MÜHÜRLÜ bir haptiksizlik
                // kararı var ("şerit titremez"). Onu burada ikinci kez çağırmak o
                // kararı bulanıklaştırır. ESC sekme değil, ESC'tir: `step` —
                // "yumuşak kapama kliki", yani arkanda kapanan kapı.
                //
                // KİLİTLİ REDDEDİŞ SESSİZ OLAMAZ: sessizce hiçbir şey yapmayan
                // tuş oyuncuya "bozuldu" dedirtir. Kilit KONUŞUR (hata + uyarı).
                if isLocked {
                    SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                } else {
                    SFXManager.shared.playEnhanced(ActionSound.step, haptic: .light)
                }
                onTap()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.deepNavy.opacity(0.92))
                        .frame(width: normalize(46), height: normalize(46))

                    Circle()
                        .stroke(
                            isLocked ? Color.brandRed.opacity(0.75) : accent.opacity(0.55),
                            lineWidth: normalize(1.2)
                        )
                        .frame(width: normalize(46), height: normalize(46))

                    Image(systemName: iconName)
                        .font(.interOlcekli(normalize(17), relativeTo: .body, weight: .semibold))
                        .foregroundStyle(isLocked ? Color.brandRed : accent)
                }
                // MADALYON ÇEVİRMESİ — ikon anlamı değişince madalyon döner.
                // Tek atış: `value` değişince bir kez koşar, sürekli dönmez.
                .rotation3DEffect(
                    .degrees(targetIsVitrin ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0)
                )
                .animation(RDLMotion.honest(RDLMotion.state), value: targetIsVitrin)
            }
            .buttonStyle(ScaleButtonStyle())
            // ÖLÇÜM ÇIPASI — tek tuşun gerçekten BASILABİLİR olduğunu ve
            // çevirdiğini makine kanıtlasın (ekran karesi bunu kanıtlayamaz).
            .accessibilityIdentifier("esc.medallion")
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.55)
                    .onEnded { _ in
                        // Kilit KAPANIRKEN ağır (bir şey kapandı: `equip`),
                        // AÇILIRKEN hafif (`unequip`). Basılı-tut tek gizli
                        // jesttir; bu yüzden karşılığı ten üzerinde NET olmalı.
                        SFXManager.shared.playEnhanced(
                            isLocked ? ActionSound.unequip : ActionSound.equip,
                            haptic: isLocked ? .light : .heavy
                        )
                        onHold()
                    }
            )
            .accessibilityLabel(Text(LocalizedStringKey(labelKey)))
            .accessibilityHint(Text(LocalizedStringKey("a11y.esc.hint")))

            Text(LocalizedStringKey(labelKey))
                .font(.interOlcekli(normalize(8), relativeTo: .caption2, weight: .heavy))
                .tracking(2)
                .foregroundStyle(
                    (isLocked ? Color.brandRed : accent).opacity(0.85)
                )
                .accessibilityHidden(true)
        }
        .opacity(shellOpacity)
        .animation(RDLMotion.honest(RDLMotion.reveal, travel: false), value: dimmed)
    }
}

#Preview {
    ZStack {
        Color.deepNavy.ignoresSafeArea()
        VStack(spacing: 40) {
            EscMedallion(isOnEV: false, isLocked: false, dimmed: false, onTap: {}, onHold: {})
            EscMedallion(isOnEV: true, isLocked: false, dimmed: false, onTap: {}, onHold: {})
            EscMedallion(isOnEV: true, isLocked: true, dimmed: false, onTap: {}, onHold: {})
            EscMedallion(isOnEV: false, isLocked: false, dimmed: true, onTap: {}, onHold: {})
        }
    }
}
