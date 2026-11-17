//
//  PurchaseAscensionHost.swift
//  CryptoHighway
//
//  MONEY IN — Ryu etkisi. Her GERÇEK satın alma bir TAÇ GİYME TÖRENİ olur:
//  ekran kararır, merkezden tier renginde bir IŞIK SÜTUNU yükselir, arkasında
//  ışın burst'ü açılır, bir taç kurulur, kuşandığın doktrin davulu düşer. Para
//  güce dönüştüğü an fiziksel olarak ekranı ele geçirir. Şiddet TAAHHÜDÜN
//  BOYUTUYLA ölçeklenir (Basic = kıvılcım, Ultimate/Founder = supernova).
//
//  Düz 2.2s checkmark yerine (PurchaseSuccessBadge) — makbuz değil, taç.
//  Global host (MainTabView), .purchaseAscension ile ateşlenir. Tek-atış,
//  kendini sonlandırır (repeatForever YOK, allowsHitTesting false).
//

import SwiftUI

extension Notification.Name {
    /// Gerçek satın alma başarısında post edilir (subscription / founder / pack).
    static let purchaseAscension = Notification.Name("purchaseAscension")
    /// Tören kapanınca — ertelenen achievement sahnesi replay edilsin diye.
    static let purchaseAscensionEnded = Notification.Name("purchaseAscensionEnded")
}

struct PurchaseAscensionPayload {
    let title: String        // "PREMIUM ASCENDED"
    let subtitle: String     // "Commander's Legacy"
    let accentHex: String    // tier rengi (hex)
    let rank: Int            // 0 Basic · 1 Premium · 2 Ultimate · 3 Founder — şiddet
    /// GERÇEK harcama mı? (subscription/founder/topup/item/pack). Order-witness
    /// satırı YALNIZ gerçek spend zirvesinde görünür; ad-tribute gibi non-spend
    /// coronation'larda görünmez. `var`+default false → mevcut TÜM call-site'lar
    /// derlenir ve witness kapalı başlar (opt-in, sıfır regresyon).
    var isSpend: Bool = false
}

// MARK: - Host

struct PurchaseAscensionHost: View {
    @State private var current: PurchaseAscensionPayload? = nil
    @State private var dismissTask: Task<Void, Never>? = nil

    var body: some View {
        ZStack {
            if let p = current {
                PurchaseAscensionOverlay(payload: p) { dismiss() }
                    .transition(.opacity)
                    .id(p.title + p.subtitle)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .purchaseAscension)) { note in
            guard let p = note.object as? PurchaseAscensionPayload else { return }
            present(p)
        }
    }

    private func present(_ p: PurchaseAscensionPayload) {
        dismissTask?.cancel()
        // ═══ MEKANİZMA 3(a) — BU HOST BİLEREK SORMAZ ═══════════════════════
        // (2026-08-22 denetimi. `CelebrationExclusion`in doktrin bloğu bu
        //  dosyayı ADIYLA mekanizma 3(a) emsali sayıyor — ama gerekçe BURADA
        //  yazılı değildi, o yüzden ikinci kez "kusur" diye raporlandı. Aynı
        //  blok zaten uyarıyor: 2026-08-11'de "katman temiz çıktı, ama AYRIM
        //  YAZILI DEĞİLDİ; o yüzden boşluk gibi görünüyordu". Artık burada.)
        //
        // NASIL GÖRÜNÜYOR: bu dosyada `CelebrationExclusion.` TAM İKİ kez geçer
        // ve İKİSİ DE ATAMA — okuma sıfır. Dışarıdan bakınca "yazan ama okumayan
        // host", yani build 205'te canlı hataya yol açan tek-yönlü exclusion'ın
        // ta kendisi gibi durur. Değildir: oradaki kusur BEKLEYİP KENDİNİ İLAN
        // ETMEMEKTİ; buradaki desen İLAN EDİP BEKLEMEMEK — okun yönü ters.
        //
        // NEDEN OKUMUYOR: taç töreni oyuncunun KENDİ tetiklediği SONUÇ ekranıdır.
        // Kafes tek yönlüdür ve TEPESİ burasıdır — altı okuyucu bize yol verir
        // (SEMBOL `CelebrationExclusion.purchaseAscensionActive` okuma yönünde):
        // PackRevealHost · AchievementCelebrationOverlay · DojoHandoffHost ·
        // DojoReturnCardHost · HighwayPassViewModel · VIPStatusView; ayrıca
        // `quietForAutoPresent` bayrağı merkezden sarar. Bekleyecek olan DİĞERLERİ.
        //
        // 🔴 OKUMA EKLEMEK ÖDENMİŞ AKIŞI DÜŞÜRÜR — ölçüldü, varsayılmadı:
        //  1. `PurchaseScreen` `moneySurfaceActive`i `.onAppear`da yakar ve yalnız
        //     `.onDisappear`da söndürür; `.purchaseAscension`ı EKRAN HÂLÂ AÇIKKEN
        //     post eder (SEMBOL `post(name: .purchaseAscension`). O bayrak
        //     `quietForAutoPresent`in TERİMİDİR → tören, kendi ödemesinin yüzeyi
        //     yüzünden ertelenirdi. En pahalı IAP töreni hiç inmezdi.
        //  2. Dar kapı da düşer: paket satın alma SHEET'ten gelir
        //     (`modalSheetActive`) — PackRevealHost'un kendi yorumu bunu yazıyor.
        //  3. `achievementActive` / `packRevealActive` okumak KARŞILIKLI BEKLEME
        //     kurardı: o iki host zaten `purchaseAscensionActive`i bekliyor.
        //     Bugünkü sıralı kafes ÇEVRİME dönerdi.
        //
        // Yani "ertelenir, kaybolmaz" burada geçerli DEĞİL — pratikte hiç inmez.
        // KAPI: `tools/numbers/toren_yaz_oku_guard.py` bu gerekçenin silinmesini
        // VE bize yol veren okuyucuların yok olmasını kırmızıya çevirir.
        CelebrationExclusion.purchaseAscensionActive = true
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) { current = p }
        let dwell: UInt64 = p.rank >= 2 ? 3_200_000_000 : 2_500_000_000
        dismissTask = Task { [dwell] in
            try? await Task.sleep(nanoseconds: dwell)
            // Rapid re-fire'da eski task iptal edilir; Task.sleep CancellationError'ı
            // try? yutar → guard olmazsa fall-through ile YENİ overlay'i yıkardı.
            guard !Task.isCancelled else { return }
            await MainActor.run { dismiss() }
        }
    }

    private func dismiss() {
        dismissTask?.cancel()
        CelebrationExclusion.purchaseAscensionActive = false
        // Tören bitti — ertelenmiş achievement sahnesi varsa replay edilsin.
        NotificationCenter.default.post(name: .purchaseAscensionEnded, object: nil)
        withAnimation(RDLMotion.honest(.easeIn(duration: RDLMotion.settleSuresi))) { current = nil }
    }
}

// MARK: - Overlay

private struct PurchaseAscensionOverlay: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let payload: PurchaseAscensionPayload
    let onDone: () -> Void

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    @State private var dim: Double = 0
    @State private var pillar: CGFloat = 0        // ışık sütunu yükselişi (tek atış)
    @State private var burst: CGFloat = 0         // ışın burst'ü (tek atış)
    @State private var crownScale: CGFloat = 0.4
    @State private var crownOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var witnessOpacity: Double = 0

    private var accent: Color { Color(hex: payload.accentHex) }

    /// Core 5 — Order-TANIKLIK satırı (yalnız GERÇEK spend zirvesinde). Server-truth:
    /// worn kimlik + me.order == worn + gerçek üye sayısı; vanguard'daysa terfi eder.
    /// Uydurma sosyal-kanıt YOK; veri eksikse nil → nötr coronation birebir korunur.
    /// DÜRÜST çerçeve: TANINMA ("witness/marked among"), güç/katkı iddiası DEĞİL —
    /// satın-alma Order puanı üretmez. RENK worn.accent (payload accent DEĞİL —
    /// topup/item yollarında accentHex brandGold'dur; satın-alınan ana kazanılmış-altın
    /// dili sızamaz, kanon).
    private var witnessLine: (text: String, color: Color)? {
        guard payload.isSpend,
              let worn = IdentitySet(rawValue: wornRaw),
              let s = OrdersViewModel.shared.standings, s.available,
              let me = s.me, me.order.lowercased() == worn.rawValue else { return nil }
        if s.vanguard?.contains(where: { $0.isMe }) == true {
            return (AppLocale.t("asc.vanguardWitness"), worn.accent)
        }
        guard let members = s.orders?.first(where: { $0.order == me.order })?.members,
              members > 0 else { return nil }
        return (String(format: AppLocale.t("asc.markedAmong"), formatToShortNumber(members, dil: AppLocale.paraDili), worn.title), worn.accent)
    }
    private var rays: Int { payload.rank >= 2 ? 24 : 16 }
    private var isSupernova: Bool { payload.rank >= 2 }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // 1) Dünya kararır — sahne törene toplanır.
                Color.rdlOrtu.opacity(dim * 0.72).ignoresSafeArea()

                // 2) IŞIK SÜTUNU — merkezden tier renginde yükselir (dikey pillar).
                LinearGradient(
                    colors: [.clear, accent.opacity(0.45 * pillar), accent.opacity(0.10 * pillar), .clear],
                    startPoint: .bottom, endPoint: .top
                )
                .frame(width: w * (0.30 + 0.20 * pillar))
                .frame(maxHeight: .infinity)
                .blur(radius: normalize(18))
                .blendMode(.plusLighter)
                .ignoresSafeArea()

                // 3) Merkez bloom — patlayıp söner (plusLighter ışık).
                RadialGradient(
                    colors: [accent.opacity(0.55 * pillar), accent.opacity(0.14 * pillar), .clear],
                    center: .center, startRadius: 0,
                    endRadius: max(w, h) * (0.28 + 0.62 * pillar)
                )
                .blendMode(.plusLighter)
                .ignoresSafeArea()

                // 4) IŞIN BURST — tacın arkasında açılan ışınlar (tek atış).
                ForEach(0..<rays, id: \.self) { i in
                    Capsule()
                        .fill(accent.opacity(Double(sin(min(max(burst, 0), 1) * .pi)) * (isSupernova ? 0.8 : 0.65)))
                        .frame(width: normalize(isSupernova ? 3.5 : 2.5), height: normalize(isSupernova ? 60 : 44))
                        .offset(y: -normalize(72) - burst * normalize(isSupernova ? 64 : 46))
                        .rotationEffect(.degrees(Double(i) / Double(rays) * 360))
                }
                .position(x: w * 0.5, y: h * 0.42)

                // 5) TAÇ + ünvan — törenin kalbi.
                VStack(spacing: normalizeHeight(8)) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(isSupernova ? 54 : 42), weight: .black))
                        .foregroundStyle(accent)
                        .shadow(color: accent.opacity(0.7), radius: normalize(isSupernova ? 22 : 16))
                        .scaleEffect(crownScale)
                        .opacity(crownOpacity)

                    // F3.3 — LocalizedStringKey, NSLocalizedString DEĞİL: yalnız LSK
                    // `.environment(\.locale)` değişimine AYNI KAREDE cevap verir.
                    // Tablo dışı ham dizeler ("GENESIS", "GOLD SECURED", backend
                    // offer başlıkları) anahtar bulunamayınca AYNEN basılır → mevcut
                    // call-site'ların hiçbiri değişmez; yeni nokta-anahtarlar çevrilir.
                    Text(LocalizedStringKey(payload.title))
                        .font(.system(size: normalize(isSupernova ? 26 : 22), weight: .black, design: .monospaced))
                        .foregroundStyle(accent)
                        .tracking(3)
                        .shadow(color: accent.opacity(0.6), radius: normalize(12))
                        .multilineTextAlignment(.center)

                    Text(payload.subtitle)
                        .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .bold))
                        .foregroundStyle(Color.ensoKagit.opacity(0.9))
                        .tracking(2)

                    // Order-TANIKLIK (Core 5) — zirve-duyguda aidiyet: "yalnız değilsin,
                    // görüyorlar". Yalnız gerçek spend + worn + server-truth; worn.accent.
                    if let witness = witnessLine {
                        Text(witness.text)
                            .foregroundStyle(witness.color.opacity(0.85))
                            .rdlYazi(.satir)
                            .padding(.top, normalizeHeight(6))
                            .opacity(witnessOpacity)
                    }
                }
                .position(x: w * 0.5, y: h * 0.42)
                .opacity(textOpacity)
            }
        }
        .allowsHitTesting(false)
        .onAppear { animate() }
    }

    private func animate() {
        // Doktrin davulu — törenin vuruşu (worn yoksa güçlü .win).
        let sting = IdentitySet(rawValue: wornRaw)?.sting ?? ActionSound.win
        SFXManager.shared.playEnhanced(sting, haptic: isSupernova ? .heavy : .successPop)
        AmbienceManager.shared.duck(to: 0.08, restoreAfter: 3.0)
        // Foundations of Feel — taç giyme ekranı sarsar (üst tier = daha ağır).
        NotificationCenter.default.post(name: .screenShake,
                                        object: isSupernova ? TraumaScale.supernova
                                                            : TraumaScale.purchase)

        // Dim + pillar erupts.
        withAnimation(.easeOut(duration: 0.28)) { dim = 1 }
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.55))) { pillar = 1 }

        // Burst açılır (tek atış).
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.7))) { burst = 1 }

        // Taç kurulur — spring overshoot.
        withAnimation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.6).delay(0.1))) {
            crownScale = 1.0
            crownOpacity = 1
            textOpacity = 1
        }

        // Pillar + bloom sönümlenir (tören oturur).
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.9).delay(0.7))) { pillar = 0.22 }

        // Order-tanıklık beati — taç oturduktan SONRA (T+0.85) tek-atış fade-in:
        // önce taç (bireysel zirve), sonra tanıklık (kolektif kabul). Ek ses YOK
        // (sting zaten çaldı — çift-sting yasağı); yalnız görsel katman.
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.85)) { witnessOpacity = 1 }
    }
}
