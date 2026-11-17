//
//  SKDenemeToreni.swift
//  CryptoHighway · Satoshi's Keyboard · sunucu denemesinin İKİ SİNEMASI (Blok 269 · T5)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Yuva I4-K2'de açıldı (SK kökünün tören katmanı, `SKKokKatmani`); yeri ve
//  adı değişmedi. İki sinema, web `w-trial-221` `TrialUnlockCinematic` ve
//  `TrialEndCinematic` ile aynı içerik ve aynı söz (EN = web `fx:*`):
//    · AÇILIM — 10./20. dakika (ya da replay): kademe adı, uyanık klavye,
//      kademenin görünüm satırı, ad · kaldıraç · kalan süre (oyun saatiyle),
//      "Equip it" → `POST /sk/keyboard/equip` (`SKKlavyeKusanma`), "Later".
//    · BİTİŞ — 30. dakika (ya da replay'in 5 dakikası): klavyeler çatlar,
//      köze döner; SK·AI satırı (Standard'ın sunucudaki artısı); "Go to the
//      forge" · "Keep playing"; "Your own keyboards stay exactly as they are."
//
//  ═══ TEK KAYNAK ════════════════════════════════════════════════════════════
//  Gösterim yalnız sunucunun cevabından: `SKIlerlemeServisi.denemeGosterimi`
//  (T3 dedektörü — ilk cevapta gösterim yok). Sayı burada üretilmez; kalan
//  süre `trial.endsAt` / klavyenin `trialEndsAt`i − oyun saati.
//
//  ═══ TÖREN PROTOKOLÜ (`CelebrationExclusion` mekanizma 1) ══════════════════
//  Açılış yalnız `SKDenemeTorenKapisi.ac()`tan: ortam sessiz değilse tören 2 sn
//  arayla yeniden dener (gösterim servis kapatana dek durur, kaybolmaz).
//  Kapanış bitirişte ve `onDisappear`da `SKDenemeTorenKapisi.kapat()`.
//  Nöbet: `sk_deneme_toreni_guard` (C1–C4).
//
//  ═══ AYRI DİLİM ════════════════════════════════════════════════════════════
//  Web bitiş sinemasının QUESTS · DAILY STREAK · NOTIFICATIONS kutuları görev,
//  seri ve bildirim verisi ister; bu dilimde YOK (sahte satır yazılmaz).
//

import SwiftUI

struct SKDenemeToreni: View {
    private enum Asama: Equatable {
        case acilim(SKDenemeAcilimGosterimi)
        case bitis(SKDenemeBitisGosterimi)
    }

    @State private var gosterilen: SKDenemeGosterimi?
    @State private var asama: Asama?
    @State private var bekleyen: DispatchWorkItem?
    @State private var bilgiIstegi: SKBilgiIstegi?

    var body: some View {
        let istek = SKIlerlemeServisi.ortak.denemeGosterimi
        ZStack {
            switch asama {
            case .acilim(let a):
                SKDenemeAcilimSinemasi(gosterim: a, bitir: ilerle)
                    .transition(.opacity)
            case .bitis(let b):
                SKDenemeBitisSinemasi(gosterim: b, bitir: ilerle)
                    .transition(.opacity)
            case nil:
                EmptyView()
            }
            if asama != nil {
                SKBilgiSayfasi(istek: $bilgiIstegi)
            }
        }
        .environment(\.skBilgiAc, { bilgiIstegi = $0 })
        .allowsHitTesting(asama != nil)
        .onChange(of: istek, initial: true) { _, _ in dene() }
        .onDisappear {
            bekleyen?.cancel()
            bekleyen = nil
            if asama != nil {
                SKDenemeTorenKapisi.kapat()
                asama = nil
                gosterilen = nil
            }
        }
    }

    /// Bekleyen gösterim varsa ve ortam sessizse açar; değilse sıraya girer.
    private func dene() {
        bekleyen?.cancel()
        bekleyen = nil
        #if DEBUG
        // X127-4 vitrin (`-sk_deneme_bitis_vitrini`): bitiş sinemasını GERÇEK bileşenle açar — gerçek an sunucudaki deneme
        // bitişini ister, simde tetiklenemez. Uydurma sayı yok: `tiers` boş, Standard artısı gerçek okumadan gelir. Release'te yok.
        if asama == nil, ProcessInfo.processInfo.arguments.contains("-sk_deneme_bitis_vitrini") {
            asama = .bitis(SKDenemeBitisGosterimi(tiers: [], replay: false))
            return
        }
        #endif
        guard asama == nil, let g = SKIlerlemeServisi.ortak.denemeGosterimi else { return }
        guard SKDenemeTorenKapisi.ac() else {
            let is_ = DispatchWorkItem { dene() }
            bekleyen = is_
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: is_)
            return
        }
        gosterilen = g
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
            asama = g.acilim.map(Asama.acilim) ?? g.bitis.map(Asama.bitis)
        }
    }

    /// Açılımın ardından aynı cevabın bitişi varsa o; yoksa tören kapanır.
    private func ilerle() {
        if case .acilim = asama, let b = gosterilen?.bitis {
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { asama = .bitis(b) }
            return
        }
        SKDenemeTorenKapisi.kapat()
        // Arada yeni bir gösterim geldiyse o söndürülmez; sırası gelir.
        if SKIlerlemeServisi.ortak.denemeGosterimi == gosterilen {
            SKIlerlemeServisi.ortak.denemeGosteriminiKapat()
        }
        withAnimation(RDLMotion.honest(RDLMotion.state)) { asama = nil }
        gosterilen = nil
        bilgiIstegi = nil
        dene()
    }
}

// MARK: - Deneme saati metni (X347)

/// Saf dosyanın (`SKDenemeGorunumu.swift`, yalnız Foundation; nöbet tek başına derler) DIŞINDA: bu işlevler kadans
/// takvimini (`CountdownCadence`) ve uzak biçimi (`TimeWindow.uzak`) okur. Üst çubuk çipi ve açılım sineması okur.
extension SKDenemeKurali {
    /// CANLI deneme saati — kadansın çözünürlüğünde, tek kapıdan (`TimeWindow.sayac`). Takvim saniyelikken (kalan
    /// ≤ 5 dk) `saatMetni` («4:59»); öncesinde dakika çözünürlüklü uzak biçim («24 dk» · «24m»): çip 10 sn'de bir
    /// tazelenirken saniye hanesi onar onar atlıyordu (ilk 25 dakika). Yuvarlama `saatMetni` ile aynı (yukarı).
    static func sayacMetni(_ kalanMs: Int64) -> String {
        TimeWindow.sayac(sayacSaniyesi(kalanMs)) { _ in saatMetni(kalanMs) }
    }

    /// `sayacMetni`nin VoiceOver karşılığı: aynı saniye, kısaltmasız («24 dakika»).
    static func sayacSesli(_ kalanMs: Int64) -> String {
        TimeWindow.sesli(sayacSaniyesi(kalanMs))
    }

    /// Üst çubuk çipinin YUVA metinleri (X347 · Onay 291 NOT-4): çip, İKİ biçimin geniş olanında durur — saatin `m:ss`
    /// hâli («24:59») ve uzak biçim («24 dk» · «24m»). Mono temada ikisi eşit; Inter temasında uzak biçim 0,9 pt geniş:
    /// yalnız `m:ss` yuvası metni bir basamak küçültürdü (rozet rolü kardeş çiplerden küçük). İkisi her saniye ölçülür
    /// (son 5 dakikada da): 5 dk eşiğinde yuva oynamaz. Yalnız ölçü için; ekrana basılmaz.
    static func sayacYuvasi(_ kalanMs: Int64) -> String {
        saatMetni(kalanMs)
    }

    static func sayacUzakYuvasi(_ kalanMs: Int64) -> String {
        TimeWindow.uzak(sayacSaniyesi(kalanMs))
    }

    private static func sayacSaniyesi(_ kalanMs: Int64) -> Int {
        Int(max(0, (kalanMs + 999) / 1000))
    }
}

// MARK: - Ortak

@MainActor
private enum SKDenemeSinemaMetni {
    static func gorunum(_ tier: String) -> String {
        AppLocale.t("sk.deneme.gorunum." + tier)
    }

    static var oyunSimdiMs: Int64 {
        SKDenemeKurali.oyunSimdiMs(cihazEpochMs: SKOyunSaati.ortak.kaynak.cihazEpochMs,
                                   sunucuFarkiMs: SKOyunSaati.ortak.saat.sunucuFarkiMs)
    }
}

/// Birincil (dolu vurgu) ve ikincil (çizgili) düğme — SK düğme rolü (`.dugme`, köşe 6).
private struct SKDenemeDugmesi: View {
    let metin: String
    let birincil: Bool
    let bas: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.dugmeKosesi))
        Button {
            SFXManager.shared.haptic(birincil ? .medium : .light)
            bas()
        } label: {
            Text(verbatim: metin)
                .rdlYazi(.dugme)
                .skTekSatir()
                .foregroundStyle(birincil ? Color.rdlVurguUstu : Color.rdlVurgu)
                .rdlTusIcBoslugu(.dugme, birincil ? 20 : 16)
                .frame(minHeight: 44)
                .background(birincil ? Color.rdlVurgu : Color.clear, in: kose)
                .overlay(kose.stroke(birincil ? Color.clear : Color.rdlCizgi, lineWidth: 1))
                .contentShape(kose)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Açılım (web TrialUnlockCinematic)

private struct SKDenemeAcilimSinemasi: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let gosterim: SKDenemeAcilimGosterimi
    let bitir: () -> Void

    @State private var kusanma: SKKusanmaHali = .hazir
    @State private var girdi = false
    @State private var nabizAni: Date?
    @State private var havuz = SKParcacikHavuzu()
    @State private var sanatCercevesi: CGRect = .zero

    private var trial: SKDenemeDurumuDTO? { SKIlerlemeServisi.ortak.yol.veri?.trial }
    private var kademe: SKKlavyeKademesi { SKKlavyeKademesi(rawValue: gosterim.tier) ?? .standard }

    /// Açılım dakikası sunucunun satırından (`unlocked[].atMs`).
    private var dakika: Int {
        let at = trial?.unlocked.first { $0.tier == gosterim.tier }?.atMs ?? 0
        return Int((Double(at) / 60_000).rounded())
    }

    /// Replay'in kendi beş dakikası; ilk 30 dakika kendi sonundan sayar (web aynı). Oyun saati (ms).
    private var bitisMs: Int64? {
        guard let t = trial else { return nil }
        let kb = gosterim.klavyeId.flatMap { id in t.keyboards.first { $0.id == id } }
        return SKDenemeKurali.ms(kb?.trialEndsAt ?? t.endsAt)
    }

    private var kalanMs: Int64 {
        guard let bitisMs else { return 0 }
        return max(0, bitisMs - SKDenemeSinemaMetni.oyunSimdiMs)
    }

    /// Bitiş anı cihaz ekseninde (takvim için; sunucu farkı düşülür — üst çubuk çipinin kuralı).
    private var bitisAni: Date? {
        bitisMs.map { Date(timeIntervalSince1970: Double($0 - (SKOyunSaati.ortak.saat.sunucuFarkiMs ?? 0)) / 1000) }
    }

    private var adSatiri: (ad: String, kaldirac: String)? {
        guard let k = SKOrsKademe.coz(gosterim.tier) else { return nil }
        return (SKKlavyeMerdiveni.klavyeAdi(k, gosterim.plus),
                SKKlavyeMerdiveni.kaldiracYazisi(SKKlavyeMerdiveni.kaldirac(k, gosterim.plus), dil: AppLocale.paraDili))
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            VStack(spacing: 0) {
                Text(gosterim.replay
                     ? AppLocale.t("sk.deneme.acilim.replay")
                     : String(format: AppLocale.t("sk.deneme.acilim.dakika"), dakika))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Text(SKOrsMetin.kademeAdi(gosterim.tier))
                    .font(.rdlBaslik(normalize(36), relativeTo: .largeTitle, weight: .bold))
                    .skHarfAraligi(normalize(3.6))
                    .skTekSatir()
                    .foregroundStyle(Color.rdlVurgu)
                    .scaleEffect(girdi ? 1 : 1.5)
                    .opacity(girdi ? 1 : 0)
                    .animation(RDLMotion.honest(RDLMotion.panel.delay(0.55)), value: girdi)
                    .padding(.top, normalize(4))
                SKKlavyeSanati(kademe: kademe, uyanik: true, uyanmaAni: nil, koken: nil,
                               basildi: { _, _ in }, nabizAni: nabizAni)
                    .frame(maxWidth: normalize(440))
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { sanatCercevesi = $0 }
                    .offset(y: girdi ? 0 : normalize(28))
                    .opacity(girdi ? 1 : 0)
                    .animation(RDLMotion.honest(RDLMotion.arrive.delay(0.15)), value: girdi)
                    .padding(.top, normalize(16))
                Text(SKDenemeSinemaMetni.gorunum(gosterim.tier))
                    .rdlYazi(.satirMetni)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.rdlVurgu.opacity(0.9))
                    .padding(.top, normalize(12))
                if let a = adSatiri {
                    HStack(spacing: normalize(8)) {
                        Text(verbatim: a.ad).foregroundStyle(Color.rdlSoluk)
                        Text(verbatim: a.kaldirac).fontWeight(.bold).foregroundStyle(Color.rdlVurgu)
                    }
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .padding(.top, normalize(4))
                }
                HStack(spacing: normalize(6)) {
                    // X347: satır durağan bir okumaydı (sinema açık kaldıkça saniyesi donuyordu). Kalan süre artık
                    // takvimle akar ve kadansın çözünürlüğünü basar (`SKDenemeKurali.sayacMetni`): uzakken dakika,
                    // son 5 dakikada (replay'in tamamı) saniye.
                    SKSayacTakvimi(.countdown(deadline: bitisAni)) { _ in
                        let kalan = kalanMs
                        Text(String(format: AppLocale.t("sk.deneme.acilim.kalan"), SKDenemeKurali.sayacMetni(kalan)))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(Color.rdlSoluk)
                            .accessibilityLabel(String(format: AppLocale.t("sk.deneme.acilim.kalan"), SKDenemeKurali.sayacSesli(kalan)))
                    }
                    SKBilgiDugmesi(kimlik: "trial.unlock")
                }
                .padding(.top, normalize(2))
                dugmeler.padding(.top, normalize(20))
            }
            .frame(maxWidth: normalize(540))
            .padding(.horizontal, 16)
        }
        .overlay { SKParcacikKatmani(havuz: havuz) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(format: AppLocale.t("sk.deneme.acilim.aria"), SKOrsMetin.kademeAdi(gosterim.tier)))
        .task {
            girdi = true
            SKSesCalar.ortak.cal(.wake, kazanc: 0.8)
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            SKSesCalar.ortak.cal(.clang, kazanc: 0.5, perde: 1.1)
            nabizAni = Date()
            if sanatCercevesi.width > 0 {
                havuz.yay(.spark, nokta: CGPoint(x: sanatCercevesi.midX, y: sanatCercevesi.midY), sayi: 54, guc: 1.4)
            }
        }
    }

    @ViewBuilder
    private var dugmeler: some View {
        VStack(spacing: normalize(8)) {
            if let satir = SKKlavyeKusanma.satir(kusanma) {
                Text(satirMetni(satir))
                    .rdlYazi(.satirMetni)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.rdlKor)
            }
            HStack(spacing: normalize(8)) {
                if let id = gosterim.klavyeId, SKKlavyeKusanma.dugmeVar(kusanma) {
                    SKDenemeDugmesi(metin: AppLocale.t("sk.deneme.acilim.kusan"), birincil: true) { kusan(id) }
                        .opacity(kusanma == .gidiyor ? 0.6 : 1)
                }
                SKDenemeDugmesi(metin: AppLocale.t("sk.deneme.acilim.sonra"), birincil: false, bas: bitir)
            }
        }
    }

    private func satirMetni(_ s: SKKusanmaSatiri) -> String {
        switch s {
        case .sunucu(let x): return x
        case .kapali: return AppLocale.t("sk.deneme.kusan.kapali")
        case .ulasilamadi: return AppLocale.t("errors.auth.network")
        }
    }

    /// Sunucu kuşanır; ret kendi satırıdır, burada hiçbir şey değişmez.
    private func kusan(_ id: String) {
        guard SKKlavyeKusanma.basilabilir(kusanma) else { return }
        kusanma = .gidiyor
        Task { @MainActor in
            let sonuc = await SKKlavyeKusanma.kus(id: id)
            switch sonuc {
            case .kusandi:
                SKSesCalar.ortak.cal(.thock, kazanc: 0.8)
                Task { await SKIlerlemeServisi.ortak.yenile() }
                bitir()
            default:
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { kusanma = .sonuc(sonuc) }
            }
        }
    }
}

// MARK: - Bitiş (web TrialEndCinematic)

private struct SKDenemeBitisSinemasi: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let gosterim: SKDenemeBitisGosterimi
    let bitir: () -> Void

    private enum Faz: Int { case catlak, yanma, ai, sonraki }
    private struct YaziAni: Equatable { let faz: Int; let arti: Int? }

    @EnvironmentObject private var router: MainFlowRouter
    @State private var faz: Faz = .catlak
    @State private var titreme = 0
    @State private var yazilan = 0
    /// Standard'ın sunucudaki artısı; nil = okunamadı (satır çizilmez).
    @State private var standardArti: Int?
    @State private var havuz = SKParcacikHavuzu()
    @State private var ikonlar: [Int: CGRect] = [:]

    private static let catlakMs = 1_000
    private static let aiMs = 2_700
    private static let sonrakiMs = 4_300

    private var aiSatiri: String? {
        guard let arti = standardArti else { return nil }
        return arti >= 1 ? String(format: AppLocale.t("sk.deneme.bitis.aiarti"), arti)
                         : AppLocale.t("sk.deneme.bitis.aisifir")
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.rdlOrtu.opacity(0.4), Color.rdlOrtu.opacity(0.92), Color.rdlOrtu],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    Text(gosterim.replay ? AppLocale.t("sk.deneme.bitis.besdakika") : AppLocale.t("sk.deneme.bitis.dakika30"))
                        .rdlYazi(.etiket)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                    Text(AppLocale.t("sk.deneme.bitis.baslik"))
                        .font(.rdlBaslik(normalize(36), relativeTo: .largeTitle, weight: .bold))
                        .tracking(normalize(3.6))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.rdlVurgu)
                        .padding(.top, normalize(4))
                    klavyeler.padding(.top, normalize(24))
                    if faz.rawValue >= Faz.ai.rawValue, let ai = aiSatiri {
                        (Text(verbatim: "SK·AI  ").foregroundStyle(Color.rdlSoluk)
                            + Text(verbatim: String(ai.prefix(yazilan))).foregroundStyle(Color.rdlVeri))
                            .rdlYazi(.satirMetni)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, normalize(12))
                            .padding(.vertical, normalize(8))
                            .background(Color.rdlKart.opacity(0.8), in: RoundedRectangle(cornerRadius: normalize(6)))
                            .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlVeri.opacity(0.4), lineWidth: 1))
                            .padding(.top, normalize(24))
                    }
                    if faz == .sonraki {
                        HStack(spacing: normalize(8)) {
                            SKDenemeDugmesi(metin: AppLocale.t("sk.deneme.bitis.orsagit"), birincil: true) {
                                bitir()
                                router.pushQuantumForge()
                            }
                            SKDenemeDugmesi(metin: AppLocale.t("sk.deneme.bitis.devam"), birincil: false, bas: bitir)
                        }
                        .padding(.top, normalize(20))
                        .transition(.opacity.combined(with: .offset(y: normalize(12))))
                    }
                    HStack(spacing: normalize(6)) {
                        Text(AppLocale.t("sk.deneme.bitis.kendin"))
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSoluk)
                        SKBilgiDugmesi(kimlik: "trial.end")
                    }
                    .padding(.top, normalize(16))
                }
                .frame(maxWidth: normalize(600))
                .padding(.horizontal, 16)
                .padding(.top, normalize(64))
                .padding(.bottom, normalize(32))
                .frame(maxWidth: .infinity)
            }
        }
        .overlay { SKParcacikKatmani(havuz: havuz) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(AppLocale.t("sk.deneme.bitis.baslik"))
        .task {
            if case .arti(let n) = await SKKlavyeKusanma.standardArtisi() { standardArti = n }
        }
        .task { await akis() }
        .task(id: YaziAni(faz: faz.rawValue, arti: standardArti)) { await yaz() }
    }

    private var klavyeler: some View {
        HStack(alignment: .bottom, spacing: normalize(24)) {
            ForEach(Array(gosterim.tiers.enumerated()), id: \.offset) { i, tier in
                VStack(spacing: normalize(4)) {
                    SKKlavyeSanati(kademe: SKKlavyeKademesi(rawValue: tier) ?? .standard, uyanik: true,
                                   uyanmaAni: nil, koken: nil, basildi: { _, _ in })
                        .frame(width: normalize(88))
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { ikonlar[i] = $0 }
                    Text(SKOrsMetin.kademeAdi(tier).buyukHarf(.kod))
                        .rdlYazi(.etiket)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                }
                .phaseAnimator([0.0, -3, 3, -2, 2, 0], trigger: titreme) { v, x in
                    v.offset(x: x)
                } animation: { _ in RDLMotion.honest(RDLMotion.tapIn) }
                .opacity(faz == .catlak ? 1 : 0)
                .scaleEffect(faz == .catlak ? 1 : 0.6)
                .blur(radius: faz == .catlak ? 0 : 3)
                .animation(RDLMotion.honest(RDLMotion.ceremony.delay(Double(i) * 0.12)), value: faz)
            }
        }
    }

    /// Çatlak (kalp atışı, iki titreme) → yanma (ateş + köz) → SK·AI → sonraki adımlar.
    private func akis() async {
        SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.8)
        titreme += 1
        try? await Task.sleep(for: .milliseconds(500))
        guard !Task.isCancelled else { return }
        titreme += 1
        try? await Task.sleep(for: .milliseconds(Self.catlakMs - 500))
        guard !Task.isCancelled else { return }
        faz = .yanma
        SKSesCalar.ortak.cal(.fire, kazanc: 0.7)
        SKSesCalar.ortak.cal(.whoosh, kazanc: 0.5)
        for r in ikonlar.values where r.width > 0 {
            havuz.yay(.ember, nokta: CGPoint(x: r.midX, y: r.midY), sayi: 14, guc: 1.2)
        }
        try? await Task.sleep(for: .milliseconds(Self.aiMs - Self.catlakMs))
        guard !Task.isCancelled else { return }
        faz = .ai
        try? await Task.sleep(for: .milliseconds(Self.sonrakiMs - Self.aiMs))
        guard !Task.isCancelled else { return }
        withAnimation(RDLMotion.honest(RDLMotion.settle)) { faz = .sonraki }
        SKSesCalar.ortak.cal(.chime, kazanc: 0.5)
    }

    /// SK·AI satırı daktilo (26 ms/harf, web aynı).
    private func yaz() async {
        guard faz.rawValue >= Faz.ai.rawValue else { return }
        while !Task.isCancelled, let ai = aiSatiri, yazilan < ai.count {
            try? await Task.sleep(for: .milliseconds(26))
            yazilan += 1
        }
    }
}
