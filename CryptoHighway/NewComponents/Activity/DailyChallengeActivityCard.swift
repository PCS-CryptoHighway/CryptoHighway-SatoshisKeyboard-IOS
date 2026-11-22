//
//  DailyChallengeActivityCard.swift
//  CryptoHighway
//
//  Activity sayfasındaki Daily Challenge kartı — Daily Challenge sayfasının
//  görsel kimliğiyle (HoloFrame .orange + hairline ring + central glyph +
//  monospace HUD tracker + amber/gold reward chip + UTC countdown) hizalı
//  kompakt giriş kartı. Tıklamaya cezbedecek "Operations Console" feel.
//
//  Önceki versiyon generic ActivityCard idi (cyan teal flat). Bu versiyon:
//   • Hero glyph: calendar.badge.clock + amber radial glow + 1px ring
//   • Wordmark: "DAILY OPERATION" (10pt, mono, black — ◇ seremoni katına rezerve)
//   • Title: vm.challenge.modifier.gosterilenAd (dile göre `tr`) / fallback `daily.card.title`
//   • Description: modifier.gosterilenAciklama (2 line max; TR'de `tr` yoksa "—") / fallback `daily.card.body`
//   • Ödül çipi: "×N REWARD" (yalnız çarpan ≠ 1; altın yalnız >1)
//   • Countdown pill: live UTC reset timer (kadans kalan süreye göre —
//     CountdownCadence; uzakken dakikalık, son 5 dakikada saniyelik)
//   • CTA: "ENTER →" (amber→gold gradient capsule)
//
//  Performans: HoloFrame docstring'i repeatForever animasyonların AttributeGraph
//  cycle warning'ine yol açtığını söylüyor → bu kartta hiç repeatForever yok,
//  sadece numeric text content transition (countdown tik'i kadans-uyumlu).
//

import SwiftUI

struct DailyChallengeActivityCard: View {
    // Sinyal ağı adım 1 — paylaşılan tek gerçek (defter de aynı örneği okur).
    @ObservedObject private var vm = DailyChallengeViewModel.shared
    // Sayaç tik'i countdownPill içindeki TimelineView LEAF'inde — kart gövdesi
    // sayaç yüzünden yeniden kurulmaz (Activity scroll bütçesi). Kadans artık
    // sabit 1Hz değil, kalan süreye göre (CountdownCadence).

    private let amber = Color.brandAmber
    private let gold  = Color.brandGold
    private let dark  = Color.inkOnAccent

    var body: some View {
        // Authenticity D1 (yasa 1,5) — kardeş kartların (DailyReturn/Quest/
        // Order/GameModules) self-gating deseni: vm.challenge nil iken
        // (fetch yavaş/başarısız) kart render OLMAZ — 'Today's Mission' +
        // jenerik açıklama + '—' countdown sahte görev gibi görünüyordu.
        // Fetch tetikleyicisi sıfır-boyut görünmez leaf'te yaşar.
        if vm.challenge != nil {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                topRow
                footerRow
            }
            .padding(normalize(12))
            .holoFrame(accent: .orange, label: AppLocale.t("daily.op.short"))
            .contentShape(Rectangle())
            // Mevcut davranış korunur: her görünüşte tazele (gün dönümü).
            // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
            .task {
                #if DEBUG || SK_K4_ABLATION
                await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                #endif
                vm.fetchToday()
            }
        } else {
            Color.clear
                .frame(width: 0, height: 0)
                .task {
                    #if DEBUG || SK_K4_ABLATION
                    await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                    #endif
                    vm.fetchToday()
                }
        }
    }

    // MARK: - Top row: hero + content + bonus chip

    private var topRow: some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            heroGlyph

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t("daily.op.title"))
                    .foregroundStyle(amber)
                    .rdlYazi(.bolum)

                // İÇ-B4 (2026-09-04) — ham EN fallback anahtara alındı; TR
                // oyuncu İngilizce başlık görmesin. Gövdesi de yalan söylüyordu
                // ("unlock the bonus drop"): kese P1X öder, drop yok
                // (sunucu daily-challenge.config.ts ölçümü). Nöbet:
                // tools/numbers/daily_metin_durustlugu_guard.py
                Text(verbatim: vm.challenge?.modifier.gosterilenAd ?? AppLocale.t("daily.card.title"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar()   // #470: başlık küçülmez, sığmazsa sözcük arasından sarar

                Text(verbatim: vm.challenge?.modifier.gosterilenAciklama
                     ?? AppLocale.t("daily.card.body"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.65))
                    .skSatirSarar()   // #470: açıklama iki satırda kesilmez, gerektiği kadar sarar
            }

            Spacer(minLength: 0)

            // 🔴 İKİZ EKRAN — AYNI KUSUR BURADA DA VARDI (2026-08-22).
            // `DailyChallengeView`deki "+%d%% BONUS" rozeti düzeltildiğinde bu
            // kart ATLANMIŞTI; nöbet (`carpan_yuzde_guard`) yakaladı.
            // `bonusMultiplier` EK-YÜZDE değil ÇARPAN:
            //     rewardP1x = round(DAILY_REWARD_BASE_P1X × bonusMultiplier)
            // Yani 0.5 "+%50 bonus" değil, taban ödülün YARISI. Yedi
            // modifier'ın beşi tabanın altında ya da eşit.
            //
            // ZERO LAW (Doktrin 2. Kural) — nötr çarpan (×1) bir rozet
            // değildir; ödülü değiştirmeyen modifier çip basmaz.
            if let m = vm.challenge?.modifier, m.bonusMultiplier != 1.0, m.bonusMultiplier > 0 {
                odulCarpaniCipi(m.bonusMultiplier)
            }
        }
    }

    // MARK: - Footer: countdown pill + ENTER CTA

    private var footerRow: some View {
        // #470: ortak alt satır (Piyasa Operasyonları ile aynı rol) — yan yana sığmazsa çip üstte, eylem altında.
        ActivityKartAltSatiri { countdownPill } eylem: { enterCTA }
    }

    // MARK: - Hero glyph (Daily Challenge sayfasının ring+glyph mirror'ı)

    private var heroGlyph: some View {
        ZStack {
            Circle()
                .stroke(amber.opacity(0.45), lineWidth: 1)
                .frame(width: normalize(54), height: normalize(54))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.brandAmber.opacity(0.30), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(24)
                    )
                )
                .frame(width: normalize(46), height: normalize(46))

            Image(systemName: "calendar.badge.clock")
                .font(.system(size: normalize(20), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandGold, Color.tierAncient],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: amber.opacity(0.6), radius: 6)
        }
        .frame(width: normalize(58), height: normalize(58))
    }

    // MARK: - Bonus chip

    /// Ödül çarpanı çipi. Altın YALNIZ gerçek bonusa (>1) — tabanın
    /// altındaki bir çarpan ödül vaadi değildir, o rengi hak etmez.
    private func odulCarpaniCipi(_ carpan: Double) -> some View {
        // KARAR 62 c: çarpan sonda küçük x, dilin ayracıyla (`1,5x`) — tek
        // biçimleyici `SKSayi.carpan`; `.bolum` kasası x'i büyütmesin diye
        // metin `RDLCarpanliMetin` (K6 · I-K6-7).
        let metin = SKSayi.carpan(carpan, dil: AppLocale.paraDili)
        let bonusMu = carpan > 1.0
        return RDLCarpanliMetin(String(format: AppLocale.t("daily.ch.rewardScale"), metin))
            .foregroundStyle(bonusMu ? gold : Color.rdlMetin.opacity(0.65))
            .rdlYazi(.bolum)
            .skSatirSarar(dogalEn: true)   // #470: çarpan çipi doğal eninde, sözcük bölünmez
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
            .brandChipBackground(accent: bonusMu ? gold : Color.rdlMetin.opacity(0.35))
    }

    // MARK: - Countdown pill

    /// Kadans kaynağı — GÖSTERİLEN metnin ta kendisinin kaynağı. `vm.resetCountdown`
    /// de bu ISO'dan türüyor (DailyChallengeViewModel), yani ayrı bir "saat"
    /// icat edilmedi; ikinci bir gerçek doğmuyor. Çözülemezse nil → saniyelik.
    private var resetDeadline: Date? {
        vm.challenge.flatMap { TimeWindow.parse($0.resetsAt) }
    }

    private var countdownPill: some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "timer")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(amber)
            // KADANS (PK-teknik-21): reset 20 saat ötedeyken saniyede bir uyanmak
            // hiçbir fark üretmiyordu — "19:23:45"→"19:23:44" için saatte 3.600
            // render. Artık uzakken dakikalık, 5dk–1sa arası 10sn, son 5 dakikada
            // saniyelik. Metin ve tören AYNEN; değişen yalnız uyanma sıklığı.
            SKSayacTakvimi(.countdown(deadline: resetDeadline)) { _ in
                // ZERO LAW — "—" bir yokluk işareti; saat henüz çözülmediyse
                // durumu söyle. (Bu bir efor sayacı değil, yükleme hâlidir.)
                Text(vm.resetCountdown ?? AppLocale.t("daily.card.syncing"))   // iOS Blok 163: önce sabit EN
                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.rdlMetin)
                    .contentTransition(.numericText())
                    .skKendiKatmani()   // X347 (X256 emsali): yuvarlanan sayaç rakamı kendi katmanında
                    .skSatirSarar(dogalEn: true)   // X347: «23 sa 59 dk» iki satıra kırılmaz · #470: küçülmez de
                    .accessibilityLabel(vm.resetCountdownSesli ?? AppLocale.t("daily.card.syncing"))   // X347: VoiceOver kısaltmasız süre
            }
            Text("UTC")
                .foregroundStyle(Color.rdlMetin.opacity(0.4))
                .rdlYazi(.satir)
                .skSatirSarar(dogalEn: true)
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .brandChipBackground(accent: amber)
    }

    // MARK: - ENTER CTA

    private var enterCTA: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(AppLocale.t("etiket.enter"))
                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                .foregroundStyle(dark)
                .tracking(1.5)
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
                        colors: [Color.brandAmber, Color.brandGold],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .shadow(color: amber.opacity(0.4), radius: 6)
    }
}
