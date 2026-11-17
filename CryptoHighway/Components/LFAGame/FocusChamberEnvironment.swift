//
//  FocusChamberEnvironment.swift
//  CryptoHighway
//
//  LFA KALBİ — görsel şölen (Ryu-skin doktrini). Kuşandığın doktrin, LFA oyun
//  ekranının TÜM ortamını dramatik, YAŞAYAN, YÜKSELEN bir dünyaya çevirir.
//  Combo'nu ördükçe dünya coşar (idle→active→ultimate→omegatsu): daha parlak,
//  daha hızlı, motif erupts. Dopamin merdiveni. Instagram reel'ından daha çok
//  "bir sonraki faz"a çeker.
//
//  Üç dünya (Paquito'ya Ryu kostümü gibi — renk+atmosfer+motif+hareket birden):
//   • BUSHIDŌ  → "The Still Dōjō"  (altın): ışık huzmeleri + nefes alan ensō + kor
//   • TEMPEST  → "The Storm"       (cyan):  yüklü sis + çakan şimşekler + enerji
//   • TETSU    → "The Forge"       (turuncu): örs ısısı erupts + yükselen kıvılcım
//
//  MEKANİĞE SIFIR TEMAS: tam-ekran ARKA PLAN, tap zone'un (MultiTouchTapView)
//  ALTINDA, allowsHitTesting(false). Yükselme COARSE FAZ'a bağlı (canUltimate/
//  canOmegatsu — chamber'ın zaten kullandığı desen), tap-frekansına DEĞİL.
//  Güvenlik: ağır per-frame Canvas YOK (StarfieldBackdrop donma dersi) — statik
//  index-hash seeded parçacıklar + ambient repeatForever (nefes/sürüklenme),
//  intensity faz geçişinde animate, onDisappear Transaction snap cleanup.
//

import SwiftUI
import UIKit

extension Notification.Name {
    /// LFA/Activity attack/skill — chamber logosu ring 2&3 yön çevirir + (driveEnabled)
    /// tap-hızıyla içine-giriş. LFAPlayView + InstantComboView triggerPump post eder.
    static let chwWarpPulse = Notification.Name("chwWarpPulse")
    /// Oyunun HERHANGİ bir yerine tıklama → ring 2&3 YÖN DEĞİŞTİR (GlobalTapMonitor).
    static let chwRingFlip = Notification.Name("chwRingFlip")
}

/// Oyunun HERHANGİ bir yerine tıklanınca ring 2&3 yön değiştirsin diye PENCERE
/// seviyesinde PASİF tap gözlemcisi. Dokunuşları YUTMAZ (cancelsTouchesInView=false
/// + simultaneous + no-delay) → tap-zone/butonlar/scroll birebir; yalnız .chwRingFlip post.
final class GlobalTapMonitor {
    static let shared = GlobalTapMonitor()
    private var installed = false

    private final class PassiveDelegate: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
        func gestureRecognizer(_ g: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool { true }
    }
    private let passive = PassiveDelegate()

    func install() {
        guard !installed else { return }
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else { return }
        let r = UITapGestureRecognizer(target: self, action: #selector(onTap))
        r.cancelsTouchesInView = false
        r.delaysTouchesBegan = false
        r.delaysTouchesEnded = false
        r.delegate = passive
        window.addGestureRecognizer(r)
        installed = true
    }

    @objc private func onTap() {
        NotificationCenter.default.post(name: .chwRingFlip, object: nil)
    }
}

/// LFA combo fazı — dünyanın coşku seviyesini sürer (per-tap değil, coarse).
enum ChamberPhase: Int {
    case idle, active, ultimate, omegatsu
    var level: CGFloat { [0.0, 0.42, 0.72, 1.0][rawValue] }
}

struct FocusChamberEnvironment: View {
    /// Geriye-uyumluluk için kabul edilir ama KULLANILMAZ — yaşayan dünya artık
    /// identityAmbienceLine'ı REAKTİF okur (@AppStorage). Böylece doktrin
    /// değişince/TEMİZLENİNCE Activity + LFA Play zemini ANINDA güncellenir
    /// (kullanıcı: item çıkarınca yaşayan dünya son doktrinde takılı kalıyordu —
    /// imperatif `worn` param'ı parent re-render'a kadar güncellenmiyordu).
    var worn: IdentitySet? = nil
    /// Combo fazı — dünyanın yükselişini sürer.
    var phase: ChamberPhase = .idle
    /// Boss-Phase Time Dilation — GERÇEK omegatsu do-or-die penceresi
    /// (isOmegatsuActive), "hazır bekleme"den ayrı. true iken dünya dilate olur:
    /// tünel vignette + halkalar merkeze çekilir + accent doygunlaşır.
    var bossActive: Bool = false
    /// Anticipation — pre-fire "tutulan nefes". Omegatsu BİR TAP UZAKTA (canOmegatsu)
    /// AMA boss fazına GİRMEDEN önce (!isOmegatsuActive). bossActive'in "DURING"
    /// dilasyonundan ÖNCE gelen eksik "BEFORE" beat'i: dünya kısa bir an nefesini
    /// TUTAR — accent glow/energy dimlenir + vignette hafif sıkışır (an daha parlak
    /// değil daha GERGİN olur), pencere kapanınca ya da Omegatsu ateşlenince Transaction
    /// snap ile bırakır. State-driven COARSE bayrak (tap-frekansı DEĞİL); repeatForever
    /// YOK. LFA-only sinyal; diğer call-site'larda default false.
    var anticipating: Bool = false

    /// V19 (2026-08-17) — GİRİŞ KADANSININ İLK BEAT'İ ("önce ışık").
    /// Düz `Bool`, reaktif kaynak DEĞİL — dosyanın kendi deseni (`worn`,
    /// `phase`, `bossActive`, `anticipating` hepsi düz değer). Varsayılan
    /// `true`: `ActivityView` ve `CryptoView` çağrıları BİREBİR aynı kalır,
    /// yalnız `LFAPlayView` kadansı sürer.
    var floorLit: Bool = true
    /// İçine-giriş (drive-into) YALNIZ LFA + Activity'de (attack/skill anı). Heater
    /// vb. yalnız zıt-dönen logoyu gösterir (derinlik yok). Video animasyonu bu true
    /// iken; tetik `.chwWarpPulse` notification'ı (LFAPlayView + InstantComboView post eder).
    var driveEnabled: Bool = false
    /// Kuşanmasız NÖTR yaşayan oda — true iken doktrin yokken düz colorTabBar
    /// yerine motifsiz marka-cyan chamber render edilir (dünya ilk saniyeden
    /// canlı). YALNIZ LFA Play opt-in; Activity/Terminal default false → birebir
    /// eski görünüm. Kazanılmış motif/unvan YOK — earned-only çizgisi korunur.
    var neutralWorld: Bool = false
    /// K28 · THE READER — usta bu odada YAŞASIN mı? Opt-in: yalnız SEANS
    /// yüzeyleri (DŌJŌ evi + LFA Play) açar; Terminal/Activity/Crypto
    /// varsayılan false → birebir eski görünüm. Faz yükseldikçe usta yaklaşır.
    var readerPresence: Bool = false
    /// K33 — zincir kırığı soğuması (yalnız readerPresence açıkken anlamlı).
    var readerCold: Bool = false
    /// X60-548 — amblemin merkezi (ekran koordinatı, pt). LFA Play hero
    /// karesinin merkezini verir: halkalar, ışık halesi ve sayı TEK merkezde
    /// döner. `nil` → eski arka-duvar yüksekliği (h·0,34); Activity/Terminal/
    /// Dōjō çağrıları değişmez.
    var emblemMerkezY: CGFloat? = nil
    /// X60-E (C16) — K28 ustasının kapüşon tepesi (ekran koordinatı, pt). LFA Play
    /// lentonun alt çizgisini verir: usta lentodan ASILIR, başlık bandına girmez.
    /// `nil` → özgün oran (Dōjō evi değişmez).
    var readerUstY: CGFloat? = nil

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var activeWorn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    // Denetim fix (HIGH, build 216) — panel dürüstlüğü: "Ambient World" ayarı
    // artık YAŞAYAN DÜNYAYI da kapsar (motif/parçacık/repeatForever sürücüleri).
    // Önceden yalnız amblem kapanıyordu; Low Power "ambient disabled" derken
    // doktrin dünyası native hızda animasyona devam ediyordu. Anahtar yokluğu
    // default TRUE → dokunulmamış kullanıcıda sıfır davranış değişimi.
    @AppStorage(EffectsSettings.kAmbient) private var fxAmbientOn: Bool = true

    /// X379 — üç sonsuz sürücü (nefes 3,4 sn · sürüklenme 5 sn · Tempest şimşeği 1,5 sn) artık SwiftUI `@State`
    /// animasyonu DEĞİL: başlangıç ANLARI (`CACurrentMediaTime`, `nil` = durgun, değer 0). Değeri Core Animation
    /// sürer (render sunucusu; `FCENefes`). Eskiden `withAnimation(.easeInOut(duration:).repeatForever(autoreverses: true))`
    /// her ekran karesinde ana thread'de enterpolasyon + CA commit koşturuyordu (doktrinli Activity boşta 125 ms/s).
    @State private var nefesT0: CFTimeInterval? = nil    // breath + drift (ikisi aynı anda kurulur)
    @State private var simsekT0: CFTimeInterval? = nil   // flicker (yalnız Tempest)
    /// X379 — ANİMASYONSUZ tüketicilerin gördüğü değer. Ölçüldü (SwiftUI katman dökümü, aynı süreçte iki an, üç
    /// doktrin): imza ışıması (`RadialGradient` renk + yarıçap), örs ısısı, zerre dolgu rengi ve Tempest şimşeklerinin
    /// çizgi / gölge rengi SwiftUI'de canlandırılamıyor — `withAnimation(...repeatForever) { breath = 1 }` bunları
    /// SÜRÜCÜNÜN SON DEĞERİNE (1) atlatıyor, orada sabit duruyorlardı (`breath` = 1,0000 · `flicker` = 1,0000 iki anda da);
    /// durunca (`stopAmbient`) 0. Yalnız amblem ölçeği (`scaleEffect`) ve zerre konumu (`.position`) gerçekten
    /// enterpole ediliyordu — o ikisi artık Core Animation'da (`ChwWarpEmblemView` · `ZerreGorunumu`). Görünüm aynı.
    private var breath: CGFloat { nefesT0 == nil ? 0 : 1 }
    private var flicker: CGFloat { simsekT0 == nil ? 0 : 1 }
    @State private var intensity: CGFloat = 0  // faz coşkusu (onChange animate)
    @State private var flash: CGFloat = 0      // faz-YUKARI ödül parlaması (tek atış)
    @State private var investiture: CGFloat = 0 // SAHNE GİRİŞ TÖRENİ (tek atış, .doctrineArenaIgnite)
    @State private var bossDilate: CGFloat = 0  // BOSS DİLASYONU (bossActive onChange animate)
    @State private var heldBreath: CGFloat = 0  // TUTULAN NEFES (anticipating: easeOut inhale, snap release)
    @State private var tuvalMinY: CGFloat = 0   // X60-548 — tuvalin ekran kökeni

    /// X60-548 — amblem merkezi bu tuvalin koordinatında (`nil` → V24 arka duvar).
    private var emblemY: CGFloat? { emblemMerkezY.map { $0 - tuvalMinY } }

    private var cfg: WorldConfig? {
        if let set = activeWorn { return WorldConfig(set) }
        return neutralWorld ? .neutral : nil
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                #if SK_K4_DUNYA_STRUCT
                // Blok 365 · K4 (ii) ÖLÇÜM: dünya / nötr oda ayrı struct — FocusChamber
                // gövde tipi alınmayan dalların tipini taşımaz. Release'te derlenmez;
                // struct'lar dosya sonunda, özgün `world`/`neutralChamber`ı çağırır (kopya yok).
                if let cfg { K4DunyaGovdesi(fc: self, cfg: cfg, w: w, h: h) }
                else { K4NotrOda(fc: self, w: w, h: h) }
                #else
                if let cfg { world(cfg, w: w, h: h) }
                else { neutralChamber(w: w, h: h) }
                #endif
                // K28 · THE READER — seans odalarının ustası (opt-in).
                if readerPresence {
                    ReaderPresence(
                        phase: phase,
                        accent: cfg?.accent ?? .brandCyan,
                        cold: readerCold,
                        ustY: readerUstY.map { $0 - tuvalMinY })
                }
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
        // X60-548 — tuvalin ekran kökeni (amblem merkezi ekran koordinatıyla gelir).
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { tuvalMinY = $0 }
        .allowsHitTesting(false)
        .onAppear {
            intensity = phase.level
            startAmbient()
        }
        // Ayar canlı değişirse dünya anında uyar (aç → sürücüler başlar; kapa →
        // stopAmbient snap'i temiz durdurur). COARSE, kullanıcı-eylemi frekansı.
        .onChange(of: fxAmbientOn) { _, on in
            if on { startAmbient() } else { stopAmbient() }
        }
        .onChange(of: phase) { old, new in
            // Faz geçişinde dünya coşar/durulur — COARSE, tap-frekansı değil.
            withAnimation(.easeInOut(duration: 0.7)) { intensity = new.level }
            // Faz YUKARI (ultimate/omegatsu'ya çıkış) → tek-atış ödül parlaması:
            // "dünyayı seviye atladın" dopamin vuruşu. Faz-geçişi tetikli (nadir),
            // per-tap DEĞİL. repeatForever yok.
            if new.rawValue > old.rawValue {
                flash = 1
                withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { flash = 0 }
            }
        }
        .onChange(of: bossActive) { _, active in
            // Do-or-die penceresi girer/çıkar — dünya dilate olur/gevşer. COARSE
            // (state-driven), per-tap DEĞİL. repeatForever yok; onDisappear snap.
            withAnimation(.easeInOut(duration: active ? 0.45 : 0.7)) {
                bossDilate = active ? 1 : 0
            }
        }
        .onChange(of: anticipating) { _, active in
            // BEFORE beat — Omegatsu bir tap uzakta (canOmegatsu) ama boss fazına
            // GİRMEDEN önce: dünya nefesini TUTAR. IN = kısa easeOut inhale (glow/energy
            // dimlenir + vignette sıkışır, sonra TUTULUR — repeatForever YOK, sabit
            // kalır). OUT = pencere kapanır ya da Omegatsu ateşlenir → Transaction snap
            // ile bırak (strik anında tutulan nefes kırılır, bossDilate DURING devralır).
            // COARSE state-driven, per-tap DEĞİL.
            if active {
                withAnimation(RDLMotion.honest(RDLMotion.settle)) { heldBreath = 1 }
            } else {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { heldBreath = 0 }
            }
        }
        .onChange(of: wornRaw) { _, _ in
            // Doktrin mount SONRASI kuşanılırsa (onAppear'da activeWorn nil'di →
            // startAmbient guard erken döndü) dünya STATİK kalıyordu; ayrıca
            // doktrin→doktrin geçişte tempest flicker hiç başlamıyordu. worn
            // değişince ambient'i (yeniden) başlat, çıkarılınca nötr snap ile temizle.
            // neutralWorld: çıkarınca oda yaşamaya devam eder — önce snap (tempest
            // flicker artığı sızmaz), sonra temiz restart.
            if activeWorn != nil {
                startAmbient()
            } else {
                stopAmbient()
                if neutralWorld { startAmbient() }
            }
        }
        .onDisappear { stopAmbient() }
        .onReceive(NotificationCenter.default.publisher(for: .doctrineArenaIgnite)) { _ in
            igniteInvestiture()
        }
    }

    /// Sahne giriş töreni — dünya seni karşılamak için IGNITE olur. Tek atış:
    /// accent anında peak'e sıçrar (snap), sonra dışa doğru bloom açılıp söner.
    /// repeatForever YOK; onDisappear'de snap temizlenir.
    ///
    /// K2 (2026-08-05, The Reader kararı) — kapı KAZANILMADAN da açık: nötr
    /// dünyada yaşayan (kuşanmamış) oyuncu da karşılanır. Neden: karşılama artık
    /// kazanılmışlığın bedeli değil; kazanılmışlık kapıdan İSİM törenine taşındı
    /// (kapı bedava, isim kazanılıyor). Nötr genlik daha DÜŞÜK tutuldu: oda
    /// eğilir ama kuşanılmış törenin ağırlığını taklit etmez — kazanılmışın
    /// üstünlüğü görsel olarak da korunur.
    private func igniteInvestiture() {
        guard activeWorn != nil || neutralWorld else { return }
        let peak: CGFloat = activeWorn != nil ? 1.0 : 0.55
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) { investiture = peak }
        withAnimation(.easeOut(duration: 1.6)) { investiture = 0 }
    }

    // MARK: - Dünya

    @ViewBuilder
    private func world(_ cfg: WorldConfig, w: CGFloat, h: CGFloat) -> some View {
        // İdle'da bile canlı, peak'te dolu; GİRİŞ TÖRENİ anında SURGE eder;
        // BOSS penceresinde accent doygunluğu tavana çıkar (do-or-die).
        // heldBreath (pre-fire "tutulan nefes") accent enerjisini kısa süre DİMLER →
        // glow/motif/particles içe çekilir: an daha PARLAK değil daha GERGİN olur.
        // Base renk-derecelendirmesi (intensity-tabanlı) etkilenmez → dünya kararmaz.
        // Ateşlenince heldBreath snap 0 → boss döneminde dim sızıntısı yok.
        let energy = min(1.0, 0.35 + 0.65 * intensity + 0.5 * investiture + 0.28 * bossDilate) * (1 - 0.22 * heldBreath)

        ZStack {
            // 1) Taban renk-derecelendirmesi — coşkuyla ısınır.
            LinearGradient(
                colors: [cfg.top, cfg.mid, cfg.bottom],
                startPoint: .top, endPoint: .bottom
            )
            LinearGradient(
                colors: [cfg.accent.opacity(0.05 + 0.10 * intensity), .clear, cfg.accent.opacity(0.04 + 0.08 * intensity)],
                startPoint: .top, endPoint: .bottom
            )

            // 2) İmza glow — nefes + coşkuyla büyür/parlar.
            RadialGradient(
                colors: [
                    cfg.accent.opacity((0.10 + 0.22 * energy) * (0.7 + 0.3 * breath)),
                    cfg.accent.opacity(0.04 * energy), .clear,
                ],
                center: cfg.glowCenter,
                startRadius: 0,
                endRadius: max(w, h) * (0.5 + 0.14 * energy + 0.06 * breath)
            )

            // 2.5) ZEMİN — V18 (2026-08-17). Dört dünyanın üçü HAVADA DURUYORDU:
            // gradient → vinyet → boşluk. Ensō ışık huzmeleri "üstten" iniyordu
            // ama indikleri bir YER yoktu. TETSU'nun zemini vardı ve tek "yer"
            // gibi okunan dünya oydu.
            //
            // ⚠ `fxAmbientOn` kapısının DIŞINDA, ve bu bilinçli: zemin bir
            // AMBIENT HAREKET değil odanın YAPISIDIR — "Ambient World" kapalı
            // oyuncu da bir odada durmalıdır. R10 KABULÜ (spec'te yazılı): bu,
            // ambient-kapalı oyuncu için bir DAVRANIŞ DEĞİŞİKLİĞİDİR (3 katman
            // → 4); per-frame maliyet 0 olsa da gördüğü sahne değişir.
            //
            // Sıfır @State, sıfır animasyon, sıfır YENİ blur (tetsu'nun mevcut
            // blur 12'si korunur). `energy` YALNIZ opacity'yi ölçekler.
            floor(cfg, w: w, h: h, energy: energy)
                // V19 — varışın İLK beat'i: oda ışığı. Zemin belirmeden hero
                // gelmez; "bir yere geldim" bir SIRALAMADIR.
                .opacity(floorLit ? 1 : 0)

            // 3+4) İmza motif + ambient parçacıklar — "Ambient World" ayarına tabi
            // (panel dürüstlüğü: kapalıyken yaşayan dünya katmanları çizilmez).
            if fxAmbientOn {
                motif(cfg, w: w, h: h, energy: energy)
                particles(cfg, w: w, h: h, energy: energy)
            }

            // 5) [KALDIRILDI] convergence (peak ikinci amblem) — kullanıcı isteği +
            //    perf: peak'te 6 dönen stroke + drawingGroup offscreen pass idi.
            //    Ana ChwWarpEmblem (motif) zaten logoyu gösteriyor; fazlalık gitti.

            // 6) Kenar vinyet — odağı merkeze çeker (coşkuda hafifler). BOSS'ta
            //    tünel görüş: kenarlar kararır + iç yarıçap içe çekilir (dilasyon).
            RadialGradient(
                colors: [.clear, .clear, Color.rdlGolge(0.58 - 0.18 * intensity + 0.30 * bossDilate + 0.14 * heldBreath)],
                center: .center,
                startRadius: min(w, h) * (0.22 + 0.06 * intensity - 0.11 * bossDilate - 0.05 * heldBreath),
                endRadius: max(w, h) * (0.78 - 0.13 * bossDilate)
            )

            // 7) Faz-YUKARI ödül parlaması — tek atış (dopamin vuruşu): merkezden
            // patlayıp söner. plusLighter → ışık patlaması hissi.
            if flash > 0.01 {
                RadialGradient(
                    colors: [cfg.accent.opacity(0.55 * flash), cfg.accent.opacity(0.15 * flash), .clear],
                    center: cfg.glowCenter,
                    startRadius: 0,
                    endRadius: max(w, h) * (0.45 + 0.55 * (1 - flash))
                )
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
            }

            // 8) SAHNE GİRİŞ TÖRENİ (Doctrine Investiture) — kuşanılı girişte dünya
            // seni KARŞILAR: accent merkezden dışa doğru büyük bir bloom açılıp söner
            // (tek atış). "Arena eğilir." plusLighter → ışık açılışı. repeatForever YOK.
            if investiture > 0.01 {
                RadialGradient(
                    colors: [
                        cfg.accent.opacity(0.62 * investiture),
                        cfg.accent.opacity(0.24 * investiture),
                        .clear,
                    ],
                    center: cfg.glowCenter,
                    startRadius: 0,
                    endRadius: max(w, h) * (0.28 + 0.95 * (1 - investiture))
                )
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Nötr oda (kuşanılmamış — UNSWORN da bir dünyada yaşar)

    /// Kuşanılmamış oyuncunun odası — düz colorTabBar yerine ölçülü NÖTR
    /// CryptoHighway dünyası: derin zemin gradyanı + marka amblemi (mevcut
    /// ChwWarpEmblem — her tap ring 2&3 yön çevirir, dünya İLK dokunuştan
    /// itibaren yanıt verir) + odak vinyeti. Doktrin rengi YOK — nötr chrome
    /// brandCyan (ActivitySectionLabel emsali), parçacık YOK, repeatForever
    /// YOK. Amblem kuşanılı dünyaların zaten ödediği leaf-izole maliyet;
    /// EffectsSettings.ambientOn kapalıysa hiç render edilmez (statik
    /// katmanlar kalır). Davet edici, sessiz: RONIN nötrlüğü ama BOŞLUK değil.
    @ViewBuilder
    private func neutralChamber(w: CGFloat, h: CGFloat) -> some View {
        // M1-E K2: nötr oda temaya BAĞLI — `rdlDerinlik` (Pro'da bugünkü
        // `colorTabBar`ın kendisi). Gölge/vinyet açık temada mürekkep α'sıyla,
        // koyu temada bugünkü değerlerle (Pro dalı = bugün).
        let acik = TemaYonetici.ortak.etkinTema.acik
        ZStack {
            Color.rdlDerinlik
            // Hafif derinlik gradyanı — düz renk yerine "oda" hissi (statik).
            LinearGradient(
                colors: [Color.rdlVurgu.opacity(0.05), .clear,
                         acik ? Color.rdlMetin.opacity(0.06) : Color.deepNavy.opacity(0.4)],
                startPoint: .top, endPoint: .bottom
            )
            // K28 — UFUK IZGARASI: nefes alan retrowave zemin (Kademe 1 inişi).
            // İş GPU'da (LivingGlass.metal); ambientOn kapalı ya da Reduce
            // Motion → saat DURUR, tek statik kare kalır. Dokunuş almaz.
            LivingGlassLayer(energy: 0.5, tint: .brandCyan)
            // Marka amblemi — kuşanılı dünyalarla AYNI leaf (parity-safe), düşük enerji.
            if EffectsSettings.ambientOn {
                ChwWarpEmblem(
                    accent: .brandCyan, energy: 0.16,
                    base: w * 0.92, lineWidth: normalize(1.4),
                    driveEnabled: driveEnabled
                )
                .position(x: w * 0.5, y: emblemY ?? h * 0.34)   // X60-548: hero merkezi; yoksa V24 arka duvar
            }
            // Odak vinyeti — kuşanılı dünyaların sakin ucuyla aynı dil (statik).
            RadialGradient(
                colors: [.clear, .clear, Color.rdlGolge(acik ? 0.22 : 0.42)],
                center: .center,
                startRadius: min(w, h) * 0.28,
                endRadius: max(w, h) * 0.8
            )
        }
    }

    // MARK: - Zemin (V18)
    //
    // "Duruş"un fiziksel ön şartı: ölçü POZİSYONLA tutulur (§5b) — pozisyon
    // alacak bir YER olmalı. Her dünya kendi zeminini alır, hiçbiri hareket
    // etmez.
    @ViewBuilder
    private func floor(_ cfg: WorldConfig, w: CGFloat, h: CGFloat, energy: CGFloat) -> some View {
        switch cfg.motif {
        case .enso:
            // BUSHIDŌ — tatami dikiş hattı. İki hairline, perspektif için
            // FARKLI genişlik (uzak dikiş daha kısa okunur).
            ZStack {
                Rectangle()
                    .fill(Color.ensoKagit.opacity(0.05 * min(1, 0.6 + 0.4 * energy)))
                    .frame(width: w * 0.62, height: 0.5)
                    .position(x: w * 0.5, y: h * 0.72)
                Rectangle()
                    .fill(Color.ensoKagit.opacity(0.05 * min(1, 0.6 + 0.4 * energy)))
                    .frame(width: w * 0.86, height: 0.5)
                    .position(x: w * 0.5, y: h * 0.78)
            }

        case .storm:
            // TEMPEST — ıslak zemin yansıması: accent aşağı doğru solar.
            LinearGradient(
                colors: [.clear, cfg.accent.opacity(0.10 * energy)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: h * 0.26)
            .frame(maxHeight: .infinity, alignment: .bottom)

        case .forge:
            // TETSU — BUGÜNKÜ kor hattı, BİREBİR (gradient + h*0.22 + blur 12).
            // Tek mevcut blur; V18 yeni blur EKLEMEZ.
            LinearGradient(
                colors: [.clear, cfg.accent.opacity(0.18 * energy)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: h * 0.22)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .blur(radius: 12)

        case .chamber:
            // NÖTR ODA — tek soluk ufuk hairline. Doktrin iddiası yok, yalnız
            // "burası bir yer" bilgisi.
            Rectangle()
                .fill(Color.brandCyan.opacity(0.06))
                .frame(height: 0.5)
                .position(x: w * 0.5, y: h * 0.76)
        }
    }

    // MARK: - İmza motif

    @ViewBuilder
    private func motif(_ cfg: WorldConfig, w: CGFloat, h: CGFloat, energy: CGFloat) -> some View {
        switch cfg.motif {
        case .enso:
            ZStack {
                // Işık huzmeleri (üstten) — sıcak dōjō atmosferi.
                ForEach(0..<3, id: \.self) { i in
                    let dx = [0.32, 0.5, 0.68][i]
                    LinearGradient(
                        colors: [cfg.accent.opacity((0.05 + 0.08 * energy)), .clear],
                        startPoint: .top, endPoint: .bottom
                    )
                    .frame(width: w * 0.10, height: h * 0.55)
                    .rotationEffect(.degrees([-14, 0, 14][i]))
                    .position(x: w * dx, y: h * 0.24)
                    .blur(radius: 8)
                }
                // CryptoHighway AMBLEMİ — giriş animasyonunun (v3.mp4) BİREBİR
                // aynısı: iç core çember + dönen yörünge arkları (Logo.svg), sayıyı
                // çerçeveler + sana doğru DRIVE-genişler. (Kullanıcı: "bu çemberi
                // intro'nun aynısı yap, animasyonu dahil".)
                chwEmblem(cfg, w: w, h: h, energy: energy)
            }

        case .storm:
            ZStack {
                Bolt()
                    .stroke(cfg.accent.opacity((0.10 + 0.45 * flicker) * energy), lineWidth: normalize(2 + energy))
                    .frame(width: w * 0.5, height: h * 0.46)
                    .position(x: w * 0.26, y: h * 0.34)
                    .blur(radius: 0.6)
                    .shadow(color: cfg.accent.opacity(0.5 * flicker * energy), radius: normalize(8))
                Bolt()
                    .stroke(cfg.accent.opacity((0.08 + 0.25 * (1 - flicker)) * energy), lineWidth: normalize(1.5))
                    .frame(width: w * 0.4, height: h * 0.4)
                    .position(x: w * 0.78, y: h * 0.5)
                    .blur(radius: 0.6)
                // 3. şimşek yalnız yüksek coşkuda (ultimate+).
                if intensity > 0.6 {
                    Bolt()
                        .stroke(cfg.accent.opacity(0.35 * (1 - flicker)), lineWidth: normalize(2.5))
                        .frame(width: w * 0.44, height: h * 0.5)
                        .position(x: w * 0.5, y: h * 0.32)
                        .blur(radius: 0.5)
                        .shadow(color: cfg.accent.opacity(0.6), radius: normalize(10))
                }
                // CryptoHighway amblemi — ARKA DUVAR ARMASI (shōmen), intro birebir.
                // V24 (2026-08-17): eski yorum "sayıyı çerçeveler" diyordu ve
                // YANLIŞTI. Amblem TAM EKRAN yüksekliğinin kesrinden konumlanıyor
                // (GeometryReader + ignoresSafeArea); aura + hero sayı ise
                // `gameArea`'nın merkezinden (aspectRatio(1) akışı). İkisi FARKLI
                // koordinat sistemlerinden geliyor — hizalanmaları KAZA eseriydi ve
                // cihaz yüksekliğine göre kayıyordu. Göz bunu "kompozisyon" değil
                // "az ıskalamış hizalama" diye okur.
                chwEmblem(cfg, w: w, h: h, energy: energy)
            }

        case .forge:
            ZStack {
                // Örs ısısı — alttan güçlü radial, coşkuyla erupts.
                RadialGradient(
                    colors: [
                        cfg.accent.opacity((0.14 + 0.26 * energy) * (0.8 + 0.2 * breath)),
                        cfg.accent.opacity(0.06 * energy), .clear,
                    ],
                    center: .bottom,
                    startRadius: 0,
                    endRadius: max(w, h) * (0.42 + 0.16 * energy)
                )
                // [V18 · 2026-08-17] Kor hattı buradan `floor(...)` katmanına
                // TAŞINDI — bileşimi BİREBİR aynı (gradient + h*0.22 + blur 12).
                // Sebep: TETSU tek "yer" gibi okunan dünyaydı; zemin artık dört
                // dünyanın ORTAK yapısı ve `fxAmbientOn` kapısının DIŞINDA.
                // CryptoHighway amblemi — ARKA DUVAR ARMASI (shōmen), intro birebir.
                // V24 (2026-08-17): eski yorum "sayıyı çerçeveler" diyordu ve
                // YANLIŞTI. Amblem TAM EKRAN yüksekliğinin kesrinden konumlanıyor
                // (GeometryReader + ignoresSafeArea); aura + hero sayı ise
                // `gameArea`'nın merkezinden (aspectRatio(1) akışı). İkisi FARKLI
                // koordinat sistemlerinden geliyor — hizalanmaları KAZA eseriydi ve
                // cihaz yüksekliğine göre kayıyordu. Göz bunu "kompozisyon" değil
                // "az ıskalamış hizalama" diye okur.
                chwEmblem(cfg, w: w, h: h, energy: energy)
            }

        case .chamber:
            // Kuşanmasız NÖTR oda — kazanılmış doktrin motifi YOK (ensō/şimşek/
            // örs earned-only); yalnız herkese ait CryptoHighway amblemi ARKA
            // DUVAR ARMASI olarak durur (V24; eski yorum "sayıyı çerçeveler"
            // diyordu, yanlıştı). Dünya canlı, kimlik iddiası sıfır.
            chwEmblem(cfg, w: w, h: h, energy: energy)
        }
    }

    // MARK: - Ambient parçacıklar (statik seeded — Canvas yok)

    @ViewBuilder
    private func particles(_ cfg: WorldConfig, w: CGFloat, h: CGFloat, energy: CGFloat) -> some View {
        // X379 — zerreler Core Animation katmanında (`ZerreKatmani`): formüller aynı, `breath` / `drift` render
        // sunucusunda. Eski gövde: `Circle().fill(cfg.accent.opacity(m.alpha * (0.4 + 0.6 * energy) * (0.6 + 0.4 * breath)))
        // .frame(width: m.size * (1 + 0.3 * intensity), …).position(x: m.x * w, y: (m.y * h) - drift * normalize(24 + 26
        // * intensity) * m.speed)` — yükselen köz, coşkuda daha hızlı / uzağa.
        ZerreKatmani(motes: Mote.seed(cfg.moteCount), accent: cfg.accent, energy: energy, breath: breath,
                     intensity: intensity, w: w, h: h, nefesT0: nefesT0)
            .frame(width: w, height: h)
            // 🔴 BLUR KALDIRILDI (2026-08-24) — hitch avı, Aşama 1.
                    //
                    // Eski satır: `.blur(radius: m.size > 2.4 ? 0.6 : 0)`
                    //
                    // ÖLÇÜM: bu `ForEach` 20 (enso) / 24 (storm) mote çiziyor ve
                    // yarıya yakını `size > 2.4` ⇒ **kare başına ~10-12 AYRI
                    // offscreen render pass**. Ve bu bileşen ÜÇ ekranda birden
                    // mount: LFAPlayView · ActivityView · CryptoView(Pro).
                    //
                    // Prod hitch ölçümü (n=94, düzeltilmiş pencere telemetrisi):
                    // medyan 83,9 ms/s · eşik ≤5 · **0/94 örnek geçiyor**.
                    // `activity·uzun` (chamber mount + driveEnabled) medyan 466,7,
                    // min fps 20. Bir blur çağrısı SwiftUI'de kendi geçici
                    // yüzeyini açar; 2,4pt'lik bir daire için 0,6 yarıçap
                    // PİKSEL-ALTI bir yumuşama üretir ama bedelini her karede
                    // öder. Fiyat/performans burada açık ara kayıp
                    // ([[feedback-minimalist-perf]]: aynı görseli min şarjla).
                    //
                    // ⚠ GÖRSELE DOKUNUYOR ⇒ piksel-diff kapısı ZORUNLU:
                    // `karne/hitch/lfa-ONCE.png` ↔ `lfa-SONRA.png`.
                    // Δ>2/255 oranı >%0,1 ise bu satır GERİ GELİR.
                    //
                    // Mote'un kendi yumuşaklığı korunuyor: `Circle` zaten
                    // anti-aliased çiziliyor ve `alpha` (m.alpha × energy ×
                    // breath) kenarı zaten söndürüyor.
    }

    // MARK: - Yakınsama halkaları (peak — dünya merkeze çekilir)

    // [KALDIRILDI] convergence() — peak ikinci amblem (kullanıcı isteği + perf).

    // MARK: - CryptoHighway amblemi (ARKA DUVAR ARMASI / shōmen — intro birebir)

    /// Giriş animasyonunun (v3.mp4) BİREBİR yapısı: İÇ KATI tam çember + ÜST-SAĞ
    /// & ALT-SOL iki karşıt ÇİFT-kırık ark kümesi (intro'nun yörünge kabuğu).
    /// Arklar yavaşça döner (drift) + amblem sana doğru DRIVE-nefes alır (tunnel
    /// sin-pulse = karadelikten geçiş hissi sürer). HER doktrinde ortak; sayıyı
    /// ARKA DUVARDA durur (shōmen, V24 — "sayıyı çerçeveler" DEĞİL: farklı
    /// koordinat sistemi); coşkuyla parlar. "Too busy" 5-halka tünel DEĞİL —
    /// tek amblem.
    @ViewBuilder
    private func chwEmblem(_ cfg: WorldConfig, w: CGFloat, h: CGFloat, energy: CGFloat) -> some View {
        // X60-548 — ÇERÇEVE SABİT, NEFES ÖLÇEKTE. Eskiden `base` nefesle
        // (3,4 s repeatForever) her karede değişiyordu: UIView her karede
        // yeniden boyutlanıyor, `layoutSubviews` üç yolu yeniden kuruyor ve
        // DÖNEN katmanlara `frame` yazıyordu (dönüşü olan katmanda `frame`
        // tanımsızdır) → halkalar titriyordu. Şimdi görünüm tek boyda kalır,
        // nefes ve coşku yalnız GPU ölçeğidir; görünen büyüklük birebir aynı.
        let base = w * 0.92 * 0.97
        // X379 — nefes payı (0.05 · breath) Core Animation'da: SwiftUI yalnız durgun ölçeği (breath = 0) taşır, amblem
        // görünümü `olcek … olcek + nefesGenlik` arasını `FCENefes` eğrisiyle kendi kabında sürer. Formül aynı:
        // `(0.97 + 0.05 * breath + 0.06 * intensity) / 0.97`.
        let olcek = (0.97 + 0.06 * intensity) / 0.97
        let nefesGenlik: CGFloat = 0.05 / 0.97
        let lw = normalize(2.0 + 1.3 * energy)
        // CryptoHighway logosu (öz duruş = Logo.svg): 3 halka; ring 2&3 ZIT yönde
        // döner, her tap yön çevirir; driveEnabled ise tap-HIZINA göre İÇİNE GİRER
        // (video animasyonu). Animasyon TimelineView'de (gerçek per-frame saat).
        // Ayarlardan "Ambient World" kapalıysa emblem hiç render edilmez (perf/şarj).
        return Group {
            if EffectsSettings.ambientOn {
                ChwWarpEmblem(
                    accent: cfg.accent, energy: energy, base: base, lineWidth: lw,
                    driveEnabled: driveEnabled,
                    olcek: olcek, nefesGenlik: nefesGenlik, nefesT0: nefesT0
                )
                .position(x: w * 0.5, y: emblemY ?? h * 0.34)   // X60-548: hero merkezi; yoksa V24 arka duvar
                .shadow(color: cfg.accent.opacity(0.3 * energy), radius: normalize(8 * energy))
            }
        }
    }

    // MARK: - Ambient yaşam döngüsü (repeatForever + cleanup)

    private func startAmbient() {
        // N-02 (2026-08-11) — KAPI TAMAMLANDI. Burada yalnız
        // `EffectsSettings.ambientOn` sorulüyordu; yani **Reduce Motion** açık
        // bir erişilebilirlik kullanıcısında ve **Low Power** moddaki bir
        // telefonda üç `repeatForever` sürücüsü yine de kuruluyordu.
        // Bu dosya oyunun EN SICAK ekranını (LFA dōjō) besliyor ve gerçek
        // `repeatForever` isabetlerinin 6'sı burada — yani sızıntının en
        // pahalı yeri. Kanonik kapı `AmbientGate.legacyLoopAllowed`
        // (ambientOn + !ReduceMotion + !LowPower); emsal `LFAPlayView:596`
        // aynı dosyanın kardeş nefesi için bunu zaten kullanıyordu.
        // `stopAmbient()` AYNEN kalır: kapı kapanınca değerler
        // `disablesAnimations` ile snap eder, ara kare yoktur.
        guard AmbientGate.legacyLoopAllowed else { return }
        guard activeWorn != nil || neutralWorld else { return }
        // X379 — eski `withAnimation(...repeatForever) { breath = 1 }` değer zaten 1 iken yeniden kurulmazdı (süren
        // animasyon sürer); burada da: an yalnız durgunken (nil) yazılır, süren sürücü yeniden başlamaz.
        let simdi = CACurrentMediaTime()
        if nefesT0 == nil { nefesT0 = simdi }
        if activeWorn?.rawValue == "tempest", simsekT0 == nil { simsekT0 = simdi }
    }

    private func stopAmbient() {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) { nefesT0 = nil; simsekT0 = nil; investiture = 0; bossDilate = 0; heldBreath = 0 }
    }
}

// MARK: - X379 · ambient sürücülerin Core Animation kipi

/// X379 (TF 2017 · 2026-11-17) — doktrinli zeminin sonsuz sürücüleri SwiftUI'den Core Animation'a.
///
/// ÖLÇÜLDÜ (`TF-2017-kanit/x379-doktrin-zemin/`): doktrin kuşanmış oyuncunun Activity'si dokunulmadan beklerken ana
/// thread 125 ms/s (doktrinsiz 9 ms/s). `withAnimation(.easeInOut(duration:).repeatForever(autoreverses: true))` ile
/// sürülen `breath` / `drift` her ekran karesinde (≈ 60 / sn) SwiftUI'nin animasyon enterpolasyonunu, görüntü listesi
/// güncellemesini ve CA commit'ini ana thread'de koşturuyordu. Katman dökümü (aynı süreçte iki an): SwiftUI'nin her
/// karede gerçekten değiştirdiği iki özellik vardı — amblem kabının ölçek dönüşümü (`scaleEffect`, `breath`) ve
/// zerre katmanlarının konumu (`.position`, `drift`). Aynı iki özellik burada aynı katman türlerinde, aynı uçlar
/// arasında, aynı eğriyle render sunucusunda sürülür. Öteki tüketiciler animasyonsuzdu (bkz. `breath` / `flicker`).
///
/// EĞRİ AYNI: SwiftUI `.easeInOut(duration: d)` = kübik Bézier (0.42, 0, 0.58, 1) = `CAMediaTimingFunction(.easeInEaseOut)`;
/// `repeatForever(autoreverses: true)` = `autoreverses` + sonsuz tekrar, bacak süresi `d` (tam tur 2d). Faz: eskisi
/// `startAmbient` anında 0'dan başlıyordu; burada da o an (`t0`) kaydedilir, her kurulum aynı `t0`ı kullanır
/// (arka plan → ön ve pencereye dönüşte faz sürer; `stopAmbient` → `nil` → değer 0, yeniden başlayınca yeni `t0`).
enum FCENefes {
    static let nefesSure: Double = 3.4         // breath
    static let suruklenmeSure: Double = 5.0    // drift
    static let anahtar = "fce.nefes"

    static func animasyon(_ keyPath: String, from: Any, to: Any, sure: Double,
                          t0: CFTimeInterval, katman: CALayer) -> CABasicAnimation {
        let a = CABasicAnimation(keyPath: keyPath)
        a.fromValue = from
        a.toValue = to
        a.duration = sure
        a.autoreverses = true
        a.repeatCount = .infinity
        a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        a.beginTime = katman.convertTime(t0, from: nil)
        a.isRemovedOnCompletion = false
        return a
    }
}

/// X379 — ambient parçacıklar (eski `particles`: zerre başına `Circle().fill(accent.opacity(…)).frame(…).position(…)`).
/// SwiftUI her zerreyi düz bir `CALayer` (çapa sol üst, köşe yarıçapı boyun yarısı, arka plan rengi; çerçeve piksele
/// yaslı) olarak çiziyordu; burada aynı katman. Ölçülen (katman dökümü, iki an): SwiftUI bu katmanlarda yalnız ÇERÇEVEYİ
/// enterpole ediyordu (`.position` / `.frame` canlandırılabilir) — dolgu rengi canlandırılamaz, nefes alfası sürücünün SON
/// değerinde (`breath` = 1) sabit kalıyordu. Burada da: renk sabit (`breath` FocusChamberEnvironment'tan 0 / 1),
/// sürüklenme (`drift`) dikey konumu render sunucusunda sürer. `intensity` geçişleri (boy + yükseliş) SwiftUI'nin
/// enterpolasyonuyla gelir (`Animatable`), `energy` (renk) eskisi gibi atlar.
private struct ZerreKatmani: UIViewRepresentable, Animatable {
    let motes: [Mote]
    let accent: Color
    let energy: CGFloat
    let breath: CGFloat
    var intensity: CGFloat
    let w: CGFloat
    let h: CGFloat
    let nefesT0: CFTimeInterval?

    var animatableData: CGFloat {
        get { intensity }
        set { intensity = newValue }
    }

    /// Eski formüller AYNEN.
    static func alfa(_ m: Mote, energy: CGFloat, breath: CGFloat) -> CGFloat {
        CGFloat(m.alpha) * (0.4 + 0.6 * energy) * (0.6 + 0.4 * breath)
    }
    static func boy(_ m: Mote, intensity: CGFloat) -> CGFloat { m.size * (1 + 0.3 * intensity) }
    static func merkez(_ m: Mote, w: CGFloat, h: CGFloat, drift: CGFloat, yukselis: CGFloat) -> CGPoint {
        CGPoint(x: m.x * w, y: (m.y * h) - drift * yukselis * m.speed)
    }

    func makeUIView(context: Context) -> ZerreGorunumu { ZerreGorunumu() }

    func updateUIView(_ v: ZerreGorunumu, context: Context) {
        let renk = UIColor(accent)
        let yukselis = normalize(24 + 26 * intensity)
        v.uygula(motes.map { m in
            ZerreGorunumu.Zerre(
                boy: Self.boy(m, intensity: intensity),
                xOran: m.x,
                merkez0: Self.merkez(m, w: w, h: h, drift: 0, yukselis: yukselis),
                merkez1: Self.merkez(m, w: w, h: h, drift: 1, yukselis: yukselis),
                renk: renk.withAlphaComponent(renk.cgColor.alpha * Self.alfa(m, energy: energy, breath: breath)).cgColor)
        }, nefesT0: nefesT0)
    }
}

final class ZerreGorunumu: UIView {
    struct Zerre: Equatable {
        let boy: CGFloat
        /// `m.x` — yatay merkez tuvalin piksele yaslanmış genişliğinden (`bounds.width`) alınır: SwiftUI `.position`ı
        /// yaslanmış tuval çerçevesinde çözüyordu (katman dökümüyle 20 zerrede sınandı).
        let xOran: CGFloat
        let merkez0: CGPoint, merkez1: CGPoint
        let renk: CGColor
    }

    private var zerreler: [Zerre] = []
    private var nefesT0: CFTimeInterval?
    private var katmanlar: [CALayer] = []
    private var gozlemci: NSObjectProtocol?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        gozlemci = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in self?.kur() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) yok") }
    deinit { gozlemci.map(NotificationCenter.default.removeObserver) }

    func uygula(_ yeni: [Zerre], nefesT0: CFTimeInterval?) {
        guard yeni != zerreler || nefesT0 != self.nefesT0 else { return }
        zerreler = yeni; self.nefesT0 = nefesT0
        kur()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        kur()
    }

    private var sonGenislik: CGFloat = -1
    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width != sonGenislik else { return }
        sonGenislik = bounds.width
        kur()
    }

    /// SwiftUI'nin çerçeve yaslaması: köşe ve boy aygıt pikseline.
    private func piksel(_ v: CGFloat) -> CGFloat {
        let s = window?.screen.scale ?? UIScreen.main.scale
        return (v * s).rounded() / s
    }

    /// Model = durgun uç (drift 0); `nefesT0` varken dikey konum `drift` 0 → 1 eski eğriyle, sabit anahtarla (çift
    /// ekleme yok). Pencere yokken söker; pencereye / öne dönüşte AYNI `nefesT0` ile kurar (faz sürer).
    private func kur() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        while katmanlar.count < zerreler.count {
            let l = CALayer()
            l.anchorPoint = .zero
            l.cornerCurve = .circular
            layer.addSublayer(l); katmanlar.append(l)
        }
        while katmanlar.count > zerreler.count { katmanlar.removeLast().removeFromSuperlayer() }
        var y1: [CGFloat] = []
        for (l, z) in zip(katmanlar, zerreler) {
            // Ölçüldü (katman dökümü): SwiftUI yatay KENARLARI piksele yaslar, kare boyu o genişlikten alır.
            let sol = piksel(z.xOran * bounds.width - z.boy / 2)
            let boy = piksel(z.xOran * bounds.width + z.boy / 2) - sol
            l.bounds = CGRect(x: 0, y: 0, width: boy, height: boy)
            l.cornerRadius = boy / 2
            l.position = CGPoint(x: sol, y: piksel(z.merkez0.y - z.boy / 2))
            l.backgroundColor = z.renk
            l.removeAnimation(forKey: FCENefes.anahtar)
            y1.append(piksel(z.merkez1.y - z.boy / 2))
        }
        CATransaction.commit()
        guard let t0 = nefesT0, window != nil else { return }
        for (l, y) in zip(katmanlar, y1) {
            l.add(FCENefes.animasyon("position.y", from: l.position.y, to: y,
                                     sure: FCENefes.suruklenmeSure, t0: t0, katman: l), forKey: FCENefes.anahtar)
        }
    }
}

// MARK: - Dünya konfigürasyonu

private struct WorldConfig {
    enum Motif { case enso, storm, forge, chamber }
    let top: Color, mid: Color, bottom: Color, accent: Color
    let motif: Motif
    let glowCenter: UnitPoint
    let moteCount: Int

    init(_ set: IdentitySet) {
        self.accent = set.accent
        switch set {
        case .bushido: // The Still Dōjō — sıcak altın
            top = Color.doktrinBushidoUst; mid = Color.odaBushidoOrta; bottom = Color.doktrinBushidoAlt
            motif = .enso; glowCenter = UnitPoint(x: 0.5, y: 0.4); moteCount = 20
        case .tempest: // The Storm — yüklü cyan
            top = Color.odaTempestUst; mid = Color.odaTempestOrta; bottom = Color.odaTempestAlt
            motif = .storm; glowCenter = UnitPoint(x: 0.5, y: 0.42); moteCount = 24
        case .tetsu: // The Forge — molten turuncu
            top = Color.doktrinTetsuUst; mid = Color.odaTetsuOrta; bottom = Color.odaTetsuAlt
            motif = .forge; glowCenter = UnitPoint(x: 0.5, y: 0.82); moteCount = 26
        }
    }

    /// Kuşanmasız NÖTR oda — derin lacivert chamber + marka-cyan (LFA idle
    /// chamberAccent diliyle aynı kaynak). Motif .chamber = doktrin iddiası yok.
    private init(top: Color, mid: Color, bottom: Color, accent: Color,
                 motif: Motif, glowCenter: UnitPoint, moteCount: Int) {
        self.top = top; self.mid = mid; self.bottom = bottom
        self.accent = accent; self.motif = motif
        self.glowCenter = glowCenter; self.moteCount = moteCount
    }

    /// M1-E K2: donuk `static let` canlı okumaya döndü (harita §6.6 — tema
    /// açılışta seçildiği için değer aynıydı, canlı geçişte eski temada
    /// kalırdı). Pro dalı bugünkü boşluk lacivertleri; öteki temalar derinlik ↔ zemin.
    static var neutral: WorldConfig {
        let pro = TemaYonetici.ortak.etkinTema == .pro
        return WorldConfig(
            top: pro ? Color.zeminBosluk : Color.rdlDerinlik,
            mid: pro ? Color.zeminBoslukOrta : Color.rdlZemin,
            bottom: pro ? Color.zeminBosluk : Color.rdlDerinlik,
            accent: Color.rdlVurgu, motif: .chamber,
            glowCenter: UnitPoint(x: 0.5, y: 0.4), moteCount: 12
        )
    }
}

// MARK: - Parçacık (index-hash seeded — deterministik, Canvas yok)

private struct Mote {
    let x: CGFloat, y: CGFloat, size: CGFloat, alpha: Double, speed: CGFloat

    static func seed(_ count: Int) -> [Mote] {
        var out: [Mote] = []
        out.reserveCapacity(count)
        for i in 0..<count {
            let a = frac(sin(Double(i) * 12.9898) * 43758.5453)
            let b = frac(sin(Double(i) * 78.233) * 12345.6789)
            let c = frac(sin(Double(i) * 39.425) * 24634.1234)
            let d = frac(sin(Double(i) * 51.017) * 98765.4321)
            out.append(Mote(
                x: CGFloat(a),
                y: CGFloat(0.12 + b * 0.82),
                size: CGFloat(1.4 + c * 2.6),
                alpha: 0.28 + d * 0.5,
                speed: CGFloat(0.6 + c * 1.3)
            ))
        }
        return out
    }
    private static func frac(_ v: Double) -> Double { v - v.rounded(.down) }
}

// MARK: - Şimşek şekli (TEMPEST)

private struct Bolt: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w * 0.55, y: 0))
        p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.42))
        p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.46))
        p.addLine(to: CGPoint(x: w * 0.22, y: h))
        p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.46))
        p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.04))
        return p
    }
}

// MARK: - CryptoHighway logosu (Logo.svg birebir — 3 halka, ayrı döndürülebilir)

/// Ring 1 — iç KATI tam çember (r≈7.88). Sabit; amblemin ÇEKİRDEĞİ
/// (V24: hero sayıyı çerçevelemez — amblem arka duvarda durur).
private struct CHLogoInner: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 32.0
        func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
        var p = Path()
        p.move(to: P(16.0107, 23.8652))
        p.addCurve(to: P(23.876, 16),        control1: P(20.3546, 23.8652), control2: P(23.876, 20.3438))
        p.addCurve(to: P(16.0107, 8.13477),  control1: P(23.876, 11.6562),  control2: P(20.3546, 8.13477))
        p.addCurve(to: P(8.14551, 16),       control1: P(11.6669, 8.13477), control2: P(8.14551, 11.6562))
        p.addCurve(to: P(16.0107, 23.8652),  control1: P(8.14551, 20.3438), control2: P(11.6669, 23.8652))
        p.closeSubpath()
        return p
    }
}

/// Ring 2 — orta yörünge arkları (r≈11.4, 3 segment). Bir yönde döner.
private struct CHLogoMid: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 32.0
        func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
        var p = Path()
        p.move(to: P(13.5397, 4.87125))
        p.addCurve(to: P(7.03929, 8.97698),  control1: P(10.9626, 5.44521), control2: P(8.66486, 6.89649))
        p.addCurve(to: P(4.62763, 16.2774),  control1: P(5.41372, 11.0575), control2: P(4.56126, 13.638))
        p.move(to: P(18.5303, 27.0986))
        p.addCurve(to: P(24.9904, 23.0014),  control1: P(21.0914, 26.518),  control2: P(23.3734, 25.0707))
        p.addCurve(to: P(27.404, 15.7423),   control1: P(26.6073, 20.9321), control2: P(27.4599, 18.3679))
        p.move(to: P(18.9666, 4.99772))
        p.addCurve(to: P(14.5301, 4.70327),  control1: P(17.5215, 4.60917), control2: P(16.0139, 4.50911))
        p.addCurve(to: P(10.3187, 6.1293),   control1: P(13.0463, 4.89742), control2: P(11.6153, 5.382))
        p.addCurve(to: P(6.97386, 9.05864),  control1: P(9.02223, 6.87661), control2: P(7.88562, 7.872))
        p.addCurve(to: P(5.00488, 13.0452),  control1: P(6.0621, 10.2453),  control2: P(5.39303, 11.5999))
        return p
    }
}

/// Ring 3 — dış yörünge arkları (r≈14.7, 2 karşıt). Ring 2'nin ZIT yönünde döner.
private struct CHLogoOuter: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 32.0
        func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
        var p = Path()
        p.move(to: P(1.32202, 15.4441))
        p.addCurve(to: P(5.22964, 25.9916),  control1: P(1.17485, 19.3389), control2: P(2.58039, 23.1328))
        p.addCurve(to: P(15.4497, 30.6895),  control1: P(7.87888, 28.8505), control2: P(11.555, 30.5402))
        p.move(to: P(30.6999, 16.5559))
        p.addCurve(to: P(26.7898, 6.00718),  control1: P(30.8468, 12.6603), control2: P(29.4403, 8.86591))
        p.addCurve(to: P(16.5664, 1.31175),  control1: P(24.1394, 3.14844), control2: P(20.462, 1.45948))
        return p
    }
}

// MARK: - Warp amblemi — zıt-dönen halkalar + tap-hızıyla İÇİNE GİRİŞ (video)

/// CryptoHighway logosu — GERÇEK per-frame animasyon, ama artık CORE
/// ANIMATION'da (iOS Item Terminal perf onarımı, 2026-10-02):
///  • Ring 2 (orta) & Ring 3 (dış) ZIT yönde sürekli döner (82°/s, aynen).
///  • Her tap (tapPulse) yönü çevirir — ikisi yine zıt kalır; açı sürekli,
///    jump yok (presentation layer'ın açısından devam eder).
///  • driveEnabled iken tap-HIZI derinlik besler: hızlı tap → opaklık
///    yükselir (İÇİNE girersin), yavaşlayınca exp-decay (τ 0,22 s) ile
///    geri gelir. Formül aynen: `op = 0.14 + 0.24·energy + 0.34·depth`.
///
/// ÖLÇÜM (Time Profiler + `sample`, Item Terminal OFFERS, sim): eski
/// `TimelineView(.animation)` her ekran karesinde SwiftUI görünüm grafiğini
/// uyandırıyor, kök yerleşimi + display list yeniden kuruluyordu — ana
/// thread'in ~%53'ü. Halka dönüşü bir CA animasyonudur: render server
/// koşar, ana thread 0. Frame Rate Limit bağı korunur (`preferredFrameRateRange`).
/// Canvas YOK; yalnız shape layer + GPU transform. Görsel eksiltme YOK.
private struct ChwWarpEmblem: View {
    let accent: Color
    let energy: CGFloat
    let base: CGFloat
    let lineWidth: CGFloat
    let driveEnabled: Bool
    /// X379 — eski `.scaleEffect(olcek)` (merkez çapalı). Durgun ölçek SwiftUI'den (geçişlerde SwiftUI enterpolasyonu,
    /// `Animatable`), nefes payı `nefesT0`dan Core Animation'da. Nötr oda ölçeksiz (1 · 0 · nil).
    var olcek: CGFloat = 1
    var nefesGenlik: CGFloat = 0
    var nefesT0: CFTimeInterval? = nil

    // Graphics ayarı — ambient FPS tavanı (0 = native). Sürekli dönen amblem
    // Frame Rate Limit'in birincil dojo hedefi; reaktif bağ (ayar değişince
    // animasyonun kare aralığı yeniden kurulur).
    @AppStorage(EffectsSettings.kMaxFPS) private var fxMaxFPS: Int = 0

    var body: some View {
        ChwWarpEmblemKoprusu(
            accent: accent, energy: energy, lineWidth: lineWidth,
            driveEnabled: driveEnabled, maxFPS: fxMaxFPS,
            olcek: olcek, nefesGenlik: nefesGenlik, nefesT0: nefesT0
        )
        .frame(width: base, height: base)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { GlobalTapMonitor.shared.install() }
    }
}

/// SwiftUI → `ChwWarpEmblemView` köprüsü. Parametreler COARSE (faz/ayar
/// frekansı); tap sinyalleri görünümün kendi gözlemcisine gider, SwiftUI
/// gövdesi tap başına yeniden değerlendirilmez.
private struct ChwWarpEmblemKoprusu: UIViewRepresentable, Animatable {
    let accent: Color
    let energy: CGFloat
    let lineWidth: CGFloat
    let driveEnabled: Bool
    let maxFPS: Int
    /// X379 — yalnız ölçek enterpole edilir (eski `.scaleEffect` gibi); `energy` / `lineWidth` eskisi gibi atlar.
    var olcek: CGFloat
    let nefesGenlik: CGFloat
    let nefesT0: CFTimeInterval?

    var animatableData: CGFloat {
        get { olcek }
        set { olcek = newValue }
    }

    func makeUIView(context: Context) -> ChwWarpEmblemView {
        let v = ChwWarpEmblemView(frame: .zero)
        v.uygula(accent: UIColor(accent), energy: energy, lineWidth: lineWidth,
                 driveEnabled: driveEnabled, maxFPS: maxFPS)
        v.olcekUygula(olcek: olcek, nefesGenlik: nefesGenlik, nefesT0: nefesT0)
        return v
    }

    func updateUIView(_ v: ChwWarpEmblemView, context: Context) {
        v.uygula(accent: UIColor(accent), energy: energy, lineWidth: lineWidth,
                 driveEnabled: driveEnabled, maxFPS: maxFPS)
        v.olcekUygula(olcek: olcek, nefesGenlik: nefesGenlik, nefesT0: nefesT0)
    }
}

/// Üç halka = üç `CAShapeLayer`; yollar `CHLogoInner/Mid/Outer` ile AYNI
/// (`Shape.path(in:)` → `cgPath`), çizgi ucu/birleşimi aynen.
private final class ChwWarpEmblemView: UIView {
    private let inner = CAShapeLayer()
    private let mid = CAShapeLayer()
    private let outer = CAShapeLayer()
    /// X379 — eski `.scaleEffect(olcek)`in katmanı: üç halka bu kabın içinde, ölçek merkez çapalı (kabın konumu
    /// görünümün ortası). Nefes payı `FCENefes` eğrisiyle render sunucusunda.
    private let kap = CALayer()
    private var olcek: CGFloat = 1
    private var nefesGenlik: CGFloat = 0
    private var nefesT0: CFTimeInterval?

    private var accent: UIColor = .cyan
    private var energy: CGFloat = 0
    private var lineWidth: CGFloat = 1
    private var driveEnabled = false
    private var maxFPS = 0

    /// Dönüş durumu — eski `@State`lerin karşılığı.
    private var spinDir: Double = 1
    private var rotBase: Double = 0          // radyan; son flip anındaki açı
    private var lastFlip: CFTimeInterval = CACurrentMediaTime()
    private var lastFlipStamp: CFTimeInterval = -1   // çift-sinyal dedup (50 ms)
    private var momentum: CGFloat = 0
    private var lastTap: CFTimeInterval = CACurrentMediaTime()

    private let spinSpeed: Double = 82      // °/s (halka dönüş hızı) — aynen
    private let decayTau: Double = 0.22     // s (içine-giriş hızlı sönüm) — aynen
    private var spinSpeedRad: Double { spinSpeed * .pi / 180 }

    private var observers: [NSObjectProtocol] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear
        layer.addSublayer(kap)
        for l in [inner, mid, outer] {
            l.fillColor = nil
            l.lineCap = .round
            l.contentsScale = UIScreen.main.scale
            kap.addSublayer(l)
        }
        // SwiftUI: inner `StrokeStyle(lineWidth:lineCap:)` (lineJoin varsayılan
        // miter), mid/outer `lineJoin: .round` — birebir.
        inner.lineJoin = .miter
        mid.lineJoin = .round
        outer.lineJoin = .round

        let nc = NotificationCenter.default
        // HERHANGİ bir yere tıklama → ring 2&3 yön değiştirir (global gözlemci).
        observers.append(nc.addObserver(forName: .chwRingFlip, object: nil, queue: .main) { [weak self] _ in
            self?.flip(CACurrentMediaTime())
        })
        // LFA/Activity attack/skill → yön değiştir (dedup) + içine-giriş kick.
        observers.append(nc.addObserver(forName: .chwWarpPulse, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            let now = CACurrentMediaTime()
            self.flip(now)
            guard self.driveEnabled else { return }
            let cur = self.momentum * CGFloat(exp(-(now - self.lastTap) / self.decayTau))
            self.momentum = min(1.0, cur + 0.42)
            self.lastTap = now
            self.derinlikAnimasyonu(now)
        })
        // Arka plana inince CA animasyonları düşer; öne gelince açı korunarak
        // yeniden kurulur (jump yok).
        observers.append(nc.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.donusuKur(from: self?.anlikAci() ?? 0)
            self?.nefesiKur()
        })
        // X60-548 — Reduce Motion / Low Power anında değişirse dönüş durur
        // ya da kaldığı açıdan sürer (sıçrama yok).
        for ad in [UIAccessibility.reduceMotionStatusDidChangeNotification,
                   Notification.Name.NSProcessInfoPowerStateDidChange] {
            observers.append(nc.addObserver(forName: ad, object: nil, queue: .main) { [weak self] _ in
                self?.donusuKur(from: self?.anlikAci() ?? 0)
            })
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    deinit { observers.forEach { NotificationCenter.default.removeObserver($0) } }

    func uygula(accent: UIColor, energy: CGFloat, lineWidth: CGFloat, driveEnabled: Bool, maxFPS: Int) {
        let fpsChanged = maxFPS != self.maxFPS
        self.accent = accent; self.energy = energy; self.lineWidth = lineWidth
        self.driveEnabled = driveEnabled; self.maxFPS = maxFPS
        CATransaction.begin(); CATransaction.setDisableActions(true)
        inner.strokeColor = accent.withAlphaComponent(0.9 * accent.cgColor.alpha).cgColor
        mid.strokeColor = accent.cgColor
        outer.strokeColor = accent.cgColor
        for l in [inner, mid, outer] { l.lineWidth = lineWidth }
        layer.opacity = Float(tabanOpaklik)
        CATransaction.commit()
        if fpsChanged { donusuKur(from: anlikAci()) }
    }

    /// `op = 0.14 + 0.24·energy` (+ 0.34·depth tap anında, animasyonla söner).
    private var tabanOpaklik: CGFloat { 0.14 + 0.24 * energy }

    override func layoutSubviews() {
        super.layoutSubviews()
        let r = bounds
        CATransaction.begin(); CATransaction.setDisableActions(true)
        // X379 — ölçek kabı: ölçeği olan katmanda da `frame` tanımsızdır; boyut `bounds`, yer `position`.
        kap.bounds = CGRect(origin: .zero, size: r.size)
        kap.position = CGPoint(x: r.midX, y: r.midY)
        // X60-548 — dönüşü olan katmanda `frame` tanımsızdır (Core Animation);
        // boyut `bounds`, yer `position` ile verilir, dönüş korunur.
        for l in [inner, mid, outer] {
            l.bounds = CGRect(origin: .zero, size: r.size)
            l.position = CGPoint(x: r.midX, y: r.midY)
        }
        inner.path = CHLogoInner().path(in: r).cgPath
        mid.path = CHLogoMid().path(in: r).cgPath
        outer.path = CHLogoOuter().path(in: r).cgPath
        CATransaction.commit()
        if mid.animation(forKey: "spin") == nil { donusuKur(from: anlikAci()) }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { donusuKur(from: anlikAci()) }
        nefesiKur()
    }

    // MARK: Nefes ölçeği (X379 — render sunucusunda; ana thread 0)

    func olcekUygula(olcek: CGFloat, nefesGenlik: CGFloat, nefesT0: CFTimeInterval?) {
        guard olcek != self.olcek || nefesGenlik != self.nefesGenlik || nefesT0 != self.nefesT0 else { return }
        self.olcek = olcek; self.nefesGenlik = nefesGenlik; self.nefesT0 = nefesT0
        nefesiKur()
    }

    /// Model = durgun ölçek (breath 0); `nefesT0` varken `olcek → olcek + nefesGenlik` eski nefes eğrisiyle, aynı
    /// anahtarla (çift ekleme yok). Pencere yokken söker; pencereye / öne dönüşte AYNI `nefesT0` ile kurar (faz korunur).
    private func nefesiKur() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        kap.transform = CATransform3DMakeScale(olcek, olcek, 1)
        CATransaction.commit()
        kap.removeAnimation(forKey: FCENefes.anahtar)
        guard let t0 = nefesT0, nefesGenlik != 0, window != nil else { return }
        kap.add(FCENefes.animasyon("transform.scale", from: olcek, to: olcek + nefesGenlik,
                                   sure: FCENefes.nefesSure, t0: t0, katman: kap),
                forKey: FCENefes.anahtar)
    }

    // MARK: Dönüş (render server'da; ana thread 0)

    /// Ring 2'nin ŞU ANKİ açısı (radyan): presentation layer'dan, yoksa modelden.
    private func anlikAci() -> Double {
        let now = CACurrentMediaTime()
        if mid.animation(forKey: "spin") != nil {
            return rotBase + spinDir * spinSpeedRad * (now - lastFlip)
        }
        return rotBase
    }

    /// Sonsuz doğrusal dönüş: mid +dir, outer −dir; `from` açısından başlar.
    private func donusuKur(from aci: Double) {
        let now = CACurrentMediaTime()
        rotBase = aci; lastFlip = now
        CATransaction.begin(); CATransaction.setDisableActions(true)
        mid.removeAnimation(forKey: "spin"); outer.removeAnimation(forKey: "spin")
        mid.transform = CATransform3DMakeRotation(CGFloat(aci), 0, 0, 1)
        outer.transform = CATransform3DMakeRotation(CGFloat(-aci), 0, 0, 1)
        CATransaction.commit()
        guard window != nil, bounds.width > 0 else { return }
        // X60-548 — SÜREKLİ DÖNÜŞ BİR YOL ALMADIR: Reduce Motion, Low Power ya
        // da "Ambient World" kapalıyken halkalar o anki açıda DURUR (logo
        // görünür kalır). Kanonik kapı `AmbientGate.legacyLoopAllowed`; aynı
        // dosyadaki nefes/sürüklenme zaten ondan geçiyordu, amblem geçmiyordu.
        guard AmbientGate.legacyLoopAllowed else { return }
        let tur = 2 * Double.pi / spinSpeedRad   // bir tam tur süresi (4,39 s)
        for (l, yon) in [(mid, spinDir), (outer, -spinDir)] {
            let a = CABasicAnimation(keyPath: "transform.rotation.z")
            a.byValue = yon * 2 * Double.pi
            a.duration = tur
            a.repeatCount = .infinity
            a.timingFunction = CAMediaTimingFunction(name: .linear)
            a.isRemovedOnCompletion = false
            a.beginTime = l.convertTime(now, from: nil)
            if maxFPS > 0 {
                a.preferredFrameRateRange = CAFrameRateRange(
                    minimum: Float(maxFPS), maximum: Float(maxFPS), preferred: Float(maxFPS))
            }
            l.add(a, forKey: "spin")
        }
    }

    /// RING 2&3 YÖN DEĞİŞTİR — mevcut açıyı sabitle (jump yok), sonra spinDir ters.
    /// 50ms dedup: global tap + warp pulse aynı tap için çift ateşlerse tek flip olur.
    private func flip(_ now: CFTimeInterval) {
        guard now - lastFlipStamp > 0.05 else { return }
        lastFlipStamp = now
        let aci = anlikAci()
        spinDir = -spinDir
        donusuKur(from: aci)
    }

    // MARK: İçine giriş (tek atış opaklık sönümü)

    /// `0.34·momentum·exp(−t/τ)` eğrisi — 1,2 s'de %0,5'e iner; keyframe'lerle
    /// aynı eğri (TimelineView'ın per-frame hesabının CA karşılığı).
    private func derinlikAnimasyonu(_ now: CFTimeInterval) {
        let taban = tabanOpaklik
        let n = 24
        let sure = 1.2
        let degerler: [Float] = (0...n).map { k in
            let t = Double(k) / Double(n) * sure
            return Float(taban + 0.34 * momentum * CGFloat(exp(-t / decayTau)))
        }
        let a = CAKeyframeAnimation(keyPath: "opacity")
        a.values = degerler
        a.duration = sure
        a.calculationMode = .linear
        layer.removeAnimation(forKey: "depth")
        layer.add(a, forKey: "depth")
    }
}

#if SK_K4_DUNYA_STRUCT
// MARK: - Blok 365 · K4 (ii) ÖLÇÜM YAPISI — ÜRÜN KODU DEĞİLDİR
//
// `world()` ve `neutralChamber()` ayrı `View` struct'larının gövdesinden çağrılır:
// FocusChamberEnvironment'ın gövde tipi yalnız iki sabit struct tipini taşır, dünyanın
// `ModifiedContent/_ConditionalContent` zinciri yalnız alınan dalda örneklenir. Metin
// kopyası yok — struct, özgün fonksiyonu aynı değerle (`fc` = aynı görünüm, aynı
// `@State` deposu) çağırır. Yalnız `SK_K4_DUNYA_STRUCT` derleme bayrağıyla var olur;
// nöbet `tools/perf/k4_ablation_guard.py` Y6.
extension FocusChamberEnvironment {
    fileprivate func k4Dunya(_ cfg: WorldConfig, w: CGFloat, h: CGFloat) -> some View { world(cfg, w: w, h: h) }
    fileprivate func k4Notr(w: CGFloat, h: CGFloat) -> some View { neutralChamber(w: w, h: h) }
}

/// K4 (ii): kuşanılı dünya — ayrı gövde tipi.
private struct K4DunyaGovdesi: View {
    let fc: FocusChamberEnvironment
    let cfg: WorldConfig
    let w: CGFloat
    let h: CGFloat
    var body: some View { fc.k4Dunya(cfg, w: w, h: h) }
}

/// K4 (ii): nötr oda — ayrı gövde tipi.
private struct K4NotrOda: View {
    let fc: FocusChamberEnvironment
    let w: CGFloat
    let h: CGFloat
    var body: some View { fc.k4Notr(w: w, h: h) }
}
#endif
