//
//  SignalStreakBar.swift
//  CryptoHighway
//

import SwiftUI

struct SignalStreakBar: View {
    let progress: SignalProgress

    // #519 · #525 — seviye adı katalogdan (`signal.level.name.1…4`; KARAR 121 a: kademe adı özel ad, TR = EN).
    // Sunucu `computeLevel` 1…4 üretir (`mission.progress.service.ts:102` paidTier 4 → 4 = Ultimate).
    // Tanınmayan seviye ADSIZ kalır (çip yalnız «Lv N» der) ve nötr renge düşer — sessizce «Bronze» olmaz.
    private var levelName: String? {
        switch progress.signalLevel {
        case 4: return AppLocale.t("signal.level.name.4")
        case 3: return AppLocale.t("signal.level.name.3")
        case 2: return AppLocale.t("signal.level.name.2")
        case 1: return AppLocale.t("signal.level.name.1")
        default: return nil
        }
    }

    private var levelColor: Color {
        Color.signalSeviyeRengi(progress.signalLevel) ?? Color.rdlSoluk
    }

    /* 🗄 SÖKÜLDÜ — 316/640 EŞİK AYNASI (2026-08-21, envanter [196])
     *
     * Burada üç hesap duruyordu: `nextLevelThreshold` (L1→316, L2→640),
     * `currentLevelBase` ve `levelProgress`. Üçü de `signalLevel`in backend
     * eşiklerini (`mission.progress.service.ts` `STREAK_LEVEL_2 = 316`,
     * `STREAK_LEVEL_3 = 640`) İSTEMCİDE İKİNCİ KEZ yazıyordu.
     *
     * ⚠ ÖLÇÜM KALEMİN İDDİASINI DARALTTI. Envanter "bar oyuncuya seri
     * hedefini 316/640 diye GÖSTERİYOR" diyordu — göstermiyordu: `body`
     * yalnız `streakPill · levelBadge · xpPill` çiziyor, ilerleme barı YOK.
     * Üç hesabın da ÇAĞIRANI yoktu. Yani sayılar ekranda değil, ÖLÜ KODDA
     * yaşıyordu. Kusur "yanlış sayı göstermek" değil, iki yerde tutulan
     * ve sessizce ayrışabilecek bir eşik kopyasıydı.
     *
     * NEDEN SİLİNDİ (mühürlenmedi): [[feedback-transform-dont-delete]]
     * KAPALI BİR ÖZELLİĞİ korur — burada özellik yok, yalnız çağrısız bir
     * hesap vardı. Korunması gereken şey KOD değil BİLGİ; bilgi bu blokta.
     *
     * VE ASIL GEREKÇE — emsal repoda yazılı (`SubscriptionCompareStrip.swift`,
     * 2026-08-11): *"o eşikler signalLevel'in eşikleri ve signalLevel LFA'ya
     * HİÇ dokunmuyor — yani 'MAX' bir rozet rengi. Satılmayan bir zirveyi
     * çıpa yapmak fiyat-uydurma sınıfına girer."* Bugün de doğru: sunucunun
     * kendi yorumu (`mission.progress.service.ts`) birebir *"`signalLevel`in
     * `src/` içinde OKUYUCUSU YOK"* diyor ve grep bunu doğruluyor — değer
     * yalnız YAZILIYOR, hiçbir kapı/ödül onu okumuyor.
     *
     * `levelBadge` (Lv.N + Bronze/Silver/Gold) KALIYOR: o gerçekten
     * hesaplanan bir değeri gösteriyor ve Ultimate aboneliği onu 4'e
     * çıkarıyor. Sökülen şey, karşılığı olmayan bir zirveye ÇAPA atan
     * eşik kopyasıydı.
     */

    var body: some View {
        // X412 (canlı AX1 karesi `TF-2017-kanit/x412-son-tarama-b/sonra-en-4-signals-AX1-canli.png`): üç çip yan yana
        // sığmayınca seviye çipi «Lv… B…» kesiliyordu. Onay 292 kalem 5 kalıbı (yan yana kardeşler ORTAK oranla, var
        // olan şerit merdiveniyle küçülür, sığmazsa alt alta): `SKSigmaMerdiveni` (1 · 0,92 · 0,84 · 0,76) → tabanda
        // da sığmazsa aynı sırayla alt alta, tam boy. `layoutPriority` (merdiven `Spacer`la eni bölüşmesin; emsal başlık).
        HStack(spacing: normalizeWidth(12)) {
            SKSigmaMerdiveni {
                HStack(spacing: normalizeWidth(12)) {
                    streakPill   // Streak flame
                    levelBadge   // Level badge
                    xpPill       // XP
                }
            } tasarsa: {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    streakPill
                    levelBadge
                    xpPill
                }
            }
            .layoutPriority(1)

            Spacer()
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlKart)
        )
    }

    // MARK: - Subviews
    private var streakPill: some View {
        // ZERO LAW (Doktrin 2. Kural) — "0 day" yerine "DAY ONE"; aynı
        // iki-parçalı kapsül düzeni korunur, sahte gün uydurulmaz.
        // 🔴 KIRIK SERİ SAYI GÖSTERMEZ — kural tek yerde (`DurustSeri`).
        //    Ham `currentStreak` bayattır: sunucu seriyi bir sonraki oyuna
        //    kadar sıfırlamaz, yani seri fiilen ölmüşken kapsül "1 day" der.
        let s = DurustSeri.gosterilecek(sayac: progress.currentStreak,
                                        sonAktifISO: progress.lastActiveDate)
        return HStack(spacing: normalizeWidth(4)) {
            Text(s > 0 ? SKSayi.sayi(Double(s), hane: 0, dil: AppLocale.paraDili) : ZeroLaw.dayOneParcalari.ust)
                .rdlYazi(.satirMetni).bold()
                .foregroundStyle(Color.rdlMetin)
                .contentTransition(.numericText())
            Text(s > 0 ? AppLocale.t("signal.streak.day") : ZeroLaw.dayOneParcalari.alt)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ZeroLaw.daysVoice(s))
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .foregroundStyle(Color.rdlMetin.opacity(0.08))
        )
    }

    private var levelBadge: some View {
        HStack(spacing: normalizeWidth(4)) {
            Circle()
                .fill(levelColor)
                .frame(width: normalizeWidth(8), height: normalizeWidth(8))
            // Onay 294 · 1.i: çip tek satır (SE XL'de «Lv.1 BRONZE» kırılıyordu); tek satır sözleşmesi.
            Text(AppLocale.t("lfa.passive.level", SKSayi.sayi(Double(progress.signalLevel), hane: 0, dil: AppLocale.paraDili)))
                .rdlYazi(.satirMetni).bold().skTekSatir()
                .foregroundStyle(levelColor)
                .contentTransition(.numericText())
            if let levelName {
                Text(levelName)
                    .rdlYazi(.etiket).skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
            }
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .brandChipBackground(accent: levelColor)
    }

    private var xpPill: some View {
        HStack(spacing: normalizeWidth(4)) {
            Image(systemName: "bolt.fill")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(Color.brandAmber.opacity(0.9))
            // ZERO LAW — birikim sayacı "0 XP" basmaz. Sıfırda EN "NOT YET XP",
            // TR "XP · HENÜZ DEĞİL" (Onay 293 kalem 3b; sıra tabloda, `signal.xp.none`).
            Text(progress.signalXp > 0 ? "\(SKSayi.sayi(Double(progress.signalXp), hane: 0, dil: AppLocale.paraDili)) XP" : AppLocale.t("signal.xp.none", ZeroLaw.notYet))
                .rdlYazi(.satirMetni).bold()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
                .contentTransition(.numericText())
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .foregroundStyle(Color.rdlMetin.opacity(0.08))
        )
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        SignalStreakBar(
            progress: SignalProgress(
                currentStreak: 7,
                longestStreak: 42,
                totalExecutions: 156,
                signalLevel: 2,
                signalXp: 1560,
                paidTier: 0,
                lastActiveDate: nil
            )
        )
        .padding()
    }
}
