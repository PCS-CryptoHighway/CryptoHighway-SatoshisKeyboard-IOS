//
//  SKSinyalSeridi.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu · P02 bekleyen sinyal şeridi (R3 I8 · DERSLER KARAR 144)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Açık bir P02 teklifi varken SK kabuğunun her dünyasında, üst çubuğun
//  (`SKUstBar` + ray) hemen altında ince bir şerit: amber rozet
//  «SIGNAL · LONG/SHORT» + `m:ss left` (kalan YUKARI yuvarlanır, pilot `mmss`
//  `Math.ceil`). Dokununca P02 oynatıcısı (mevcut yol: Train dünyası +
//  `pushSkTrainDers(id:)`, ders kartının START'ının ittiği ekranın ta kendisi).
//  Pilot P02-T022 :38-40 (`.serit` konumu) · :506-518 (`fillSerit`) · :848
//  (dokunuş → karar kartı) · kare 1/2/4/5/6; kare 3 karar kartının kendisidir
//  → o dersin oynatıcısı öndeyken şerit ÇİZİLMEZ (oynatıcının kendi teklif
//  şeridi var, `SKKalipSinyal`).
//
//  ═══ VERİ (ölçüldü, R3-PLAN (e) adım 1) ═════════════════════════════════
//  `HomeDto.nabiz.acikSinyal` (Server `train.schema.ts:344`,
//  `ilerleme.service.ts:353-393`) YALNIZ SAYIDIR: ne yön ne kalan süre taşır.
//  Bu yüzden iki okuma, ikisi de mevcut Train servisinden (yeni uç yok):
//   1. `GET /home` › `nabiz.acikSinyal` — KAPI. 0 ise ikinci okuma YAPILMAZ.
//   2. `GET /sinyaller` — yön (`sinyal.yon`) + `kalanMs` (sunucu saati;
//      cihaz saatine bağlanmaz: bitiş = okuma anı + kalanMs).
//  ⚠ "GÖRÜLDÜ" SÖZLEŞMESİ (Server `sinyal.service.ts` (2)): `/sinyaller`
//    pencere içindeki teklifi "görüldü" damgalar → pencere dolarsa
//    KACIRILDI_HATA. Sözleşme ucu "yalnız uygulama önde ve şerit/kart
//    ekrandayken" çağırmayı söyler — bu şerit TAM O şerittir: okuma yalnız
//    uygulama aktifken ve yalnız kapı > 0 iken; okunan teklif aynı anda ekrana
//    çizilir (oyuncu gerçekten görür). Oynatıcı öndeyken okuma yine olur
//    (kart zaten ekranda, damga aynı).
//
//  ═══ RİTİM (yeni yoklama döngüsü YOK) ════════════════════════════════════
//  Okuma yalnız şu olaylarda: şeridin doğuşu · öne geliş · dünya değişimi ·
//  Train yığını değişimi (oynatıcıdan dönüş) · `PulseLedger.trainNabiz`
//  değişimi (var olan 60 sn ritmi, TI-4) · açık teklifin penceresi bitince
//  BİR kez (depo bitiş anına uyur, yeniden okur; teklif yoksa uyumaz).
//  Şerit her dünyanın çubuğunda ayrı örnektir (beş dünya + itilen ekranlar);
//  okuma TEK depoda ve TEK UÇUŞTA: aynı anda gelen tetikler süren okumaya
//  katılır, ikinci GET gitmez (`SKSinyalSeridiDeposu.oku`).
//
//  ═══ SES / HAPTİK ════════════════════════════════════════════════════════
//  Ses YOK (KARAR 144: push + zil zaten var, çift uyarı yok). Dokunuşun hissi
//  TEK: başka dünyadan geliyorsa dünya geçişinin mevcut haptiği
//  (`SKKokKabuk.secim`, içeri `.medium` / dışarı `.light`); Train içindeyse
//  ray çipinin rolü `.light` (`dokunus_hissi_guard`). Şeridin belirişi sessiz.
//
//  ═══ KONUM ═══════════════════════════════════════════════════════════════
//  Dünya çubuğunun kendisinde: `SKCamCubuk` › `SKUstBar` + `SKRaySatiri`nın
//  ALTINDA (tek bağlama, `SKKabuk.swift`). Kök ve itilen ekran aynı çubuğu
//  çizdiği için şerit her dünyada ve itilen ekranda aynı yerde; çubuğun
//  camında durur ve kaydırınca çubukla birlikte kayar. Teklif yokken yüksekliği
//  0 (çubuk değişmez).
//  ⚠ KÖKTE DEĞİL (550 sim ölçümü, orkestra onayı A): `SKKokKabuk`ta TabView
//    zincirine eklenen İLK görünüm (ZStack kardeşi ya da `.overlay`) ikinci gövde
//    geçişinde `@identity changed` alıp bir daha hiç güncellenmedi (@State ·
//    @Published · router · nabız — hiçbiri); aynı yere ikinci sırada eklenen
//    birebir kopya güncellendi. Sebep ÖLÇÜLMEDİ; sıraya bağlı zemine şerit konmaz.
//
//  ═══ HESAP YOK (§3.11) ═══════════════════════════════════════════════════
//  Kalan süre sunucunun `kalanMs`'idir; istemci yalnız saniyeyi metne çevirir
//  (`SKM3Bicim.sure`, Train'in geri sayım biçimi). Saf karar
//  `SKSinyalSeridiSunum`da (SwiftUI'siz; nöbet swiftc'de keser ve sınar).
//

import SwiftUI

// MARK: - Saf sunum (yalnız Foundation; `sk_sinyal_seridi_550_guard` bu bloğu keser)

enum SKSinyalSeridiSunum {
    /// Şeridin okuduğu üç alan (`SKTrainAcikSinyalDTO` › `sinyal.dersId` · `sinyal.yon` · `kalanMs`).
    struct Teklif: Equatable {
        let dersId: String
        let yon: SKTrainSinyalYonu
        let kalanMs: Int
    }

    struct Metin: Equatable {
        let rozet: String
        let kalan: String
    }

    /// Şeridin en küçük dokunma yüksekliği — HIG 44 pt, ölçeklenmez (SK kuralı `minHeight: 44`; normalize 402 pt simde 40 verdi, 550 ölçümü).
    static let dokunmaHedefi: Double = 44

    /// `GET /sinyaller` sorulur mu — nabız 0 ise SORULMAZ (görüldü damgası yalnız gerçek teklifte).
    static func sorulur(acikSinyal: Int) -> Bool {
        acikSinyal > 0
    }

    /// Şeridin teklifi: penceresi açık olanlardan İLK BİTEN; eşitlikte sunucu sırası (`olusturuldu` artan) kazanır.
    static func secilen(_ teklifler: [Teklif]) -> Teklif? {
        var secilen: Teklif?
        for t in teklifler where t.kalanMs > 0 {
            if let s = secilen, s.kalanMs <= t.kalanMs { continue }
            secilen = t
        }
        return secilen
    }

    /// Kalan süre metni — yukarı yuvarlanır (0,4 sn → "0:01"); biten pencere `nil` (şerit kalkar, "0:00" çizilmez).
    static func kalan(_ saniye: TimeInterval) -> String? {
        saniye > 0 ? SKM3Bicim.sure(saniye) : nil
    }

    /// Şerit çizilir mi: teklif var · pencere açık · o dersin oynatıcısı önde DEĞİL (pilot kare 3).
    static func gorunur(_ t: Teklif?, kalan saniye: TimeInterval, ondekiDers: String?) -> Bool {
        guard let t, saniye > 0 else { return false }
        return ondekiDers != t.dersId
    }

    /// Rozet + kalan metni. `t`: (anahtar, varsayılan) → katalog metni (uygulamada `AppLocale.t`).
    static func metin(_ teklif: Teklif, kalan saniye: TimeInterval, t: (String, String) -> String) -> Metin? {
        guard let k = kalan(saniye) else { return nil }
        let yon = teklif.yon == .long ? t("sk.terminal.long", "LONG") : t("sk.terminal.short", "SHORT")
        return Metin(rozet: String(format: t("sk.train.p02.serit.rozet", "SIGNAL · %@"), yon),
                     kalan: String(format: t("sk.train.p02.serit.kalan", "%@ left"), k))
    }
}

// MARK: - Şerit

/// `SKCamCubuk`un tek bağlaması. Dünya ve sekme seçimi kökün TabView'a verdiği ORTAMDAN okunur
/// (`skSeciliDunya` · `skSekmeSec` — kapsülün okuduğu aynı iki değer). Teklif `SKSinyalSeridiDeposu.ortak`ta.
struct SKSinyalSeridi: View {
    @Environment(\.skSeciliDunya) private var dunya
    @Environment(\.skSekmeSec) private var sekmeSec
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var depo = SKSinyalSeridiDeposu.ortak
    /// Var olan Train nabzı ritmi (TI-4, 60 sn) — değişimi bir okuma tetikler.
    @ObservedObject private var nabiz = PulseLedger.shared

    /// Öne geliş sayacı (bildirim; `\.scenePhase` bu uygulamada hep `.background`, Blok 527 ölçümü) — her
    /// öne geliş bir okuma. Ön plan DURUMU burada tutulmaz; okuma anında `applicationState`ten okunur.
    @State private var oneGelis = 0

    /// Train yığınının tepesindeki ders oynatıcısı (yalnız Train dünyasındayken).
    private var ondekiDers: String? {
        guard dunya == .train, case .skTrainDers(let id)? = router.streakPath.last else { return nil }
        return id
    }

    private var tetik: Tetik {
        Tetik(oneGelis: oneGelis, dunya: dunya, yigin: router.streakPath.count, nabiz: nabiz.trainNabiz)
    }

    var body: some View {
        // Kap HER ZAMAN var (teklif yokken 0 pt): boş `Group`a takılan `.task` hiç koşmaz (550 sim ölçümü).
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
            if let t = depo.teklif, let b = depo.bitis {
                TimelineView(CountdownSchedule(deadline: b)) { an in
                    let kalan = b.timeIntervalSince(an.date)
                    if SKSinyalSeridiSunum.gorunur(t, kalan: kalan, ondekiDers: ondekiDers),
                       let m = SKSinyalSeridiSunum.metin(t, kalan: kalan, t: { AppLocale.t($0, value: $1) }) {
                        serit(t, m, kalan: kalan)
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalize(6))
                            .transition(.opacity)
                    }
                }
            }
        }
        .animation(RDLMotion.honest(RDLMotion.reveal, travel: false), value: depo.teklif)
        .task(id: tetik) { await depo.oku() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            oneGelis += 1
        }
    }

    /// Dokunuş: Train dünyası + o dersin oynatıcısı — ders kartının START'ının ittiği ekranın ta kendisi
    /// (`pushSkTrainDers(id:)`). Dünya değişimi kapsülün yolundan (`skSekmeSec` → kökün `secim`i; haptiği
    /// o çalar, şerit ses çalmaz). Oynatıcı zaten yığının tepesindeyse ikinci kez itilmez.
    private func ac(_ dersId: String) {
        if dunya != .train { sekmeSec(.train) }
        if case .skTrainDers(let id)? = router.streakPath.last, id == dersId { return }
        router.pushSkTrainDers(id: dersId)
    }

    private func serit(_ t: SKSinyalSeridiSunum.Teklif, _ m: SKSinyalSeridiSunum.Metin, kalan: TimeInterval) -> some View {
        Button {
            // TEK his (rol: ray çipi `.light`): Train dışından gelince dünya geçişinin haptiği çalar
            // (`skSekmeSec` → `secim`), Train içinde itme sessiz kalmasın diye burada `.light`.
            if dunya == .train { hapticFeedback(style: .light) }
            ac(t.dersId)
        } label: {
            SKYuzeyKarti(yogun: true) {
                HStack(spacing: normalizeWidth(8)) {
                    SKRozet(metin: m.rozet, renk: .rdlAmber)
                    Spacer(minLength: normalizeWidth(8))
                    // Geri sayım bir DEĞERDİR → Train'in tek eşiği (`SKTrainRolSunum`, ≤ 60 sn amber).
                    Text(verbatim: m.kalan)
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))
                        .skTekSatir()
                }
            }
            .frame(minHeight: SKSinyalSeridiSunum.dokunmaHedefi)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private struct Tetik: Equatable {
        let oneGelis: Int
        let dunya: SKDunya
        let yigin: Int
        let nabiz: Int
    }
}

// MARK: - Depo

/// Şeridin tek teklif durumu + okuması. Kabuk boyunca yaşar; her çubuktaki şerit aynı depoyu gözler.
@MainActor
final class SKSinyalSeridiDeposu: ObservableObject {
    static let ortak = SKSinyalSeridiDeposu()

    @Published private(set) var teklif: SKSinyalSeridiSunum.Teklif?
    /// Son okumanın anı — bitiş = okundu + kalanMs (sunucu saati).
    @Published private(set) var okundu = Date()

    var bitis: Date? {
        teklif.map { okundu.addingTimeInterval(TimeInterval($0.kalanMs) / 1000) }
    }

    /// Süren okuma — aynı anda gelen tetikler buna katılır (tek uçuş: beş dünya + itilen ekran, tek GET).
    private var ucus: Task<Void, Never>?
    /// Açık teklifin pencere sonu okuması (bir tane; her yeni okumada yeniden kurulur).
    private var pencereSonu: Task<Void, Never>?

    private init() {}

    /// Tetik: süren okuma varsa ona katılır, yoksa bir okuma başlatır.
    func oku() async {
        if let u = ucus {
            await u.value
            return
        }
        let u = Task { await birOkuma() }
        ucus = u
        await u.value
        ucus = nil
    }

    /// Bir okuma: kapı (`/home` nabzı) → `/sinyaller` → teklif. Açık teklif varsa penceresi bitince BİR kez yeniden.
    private func birOkuma() async {
        // Arkadayken okuma yok (görüldü damgası yalnız ekrandayken); öne geliş şeridin tetiğidir.
        guard UIApplication.shared.applicationState == .active else { return }
        guard FeatureGate.trainSurfaceEnabled, SKTrainServisi.istenebilir else {
            teklif = nil
            return
        }
        guard let home = try? await SKTrainServisi.ortak.home() else { return }
        guard SKSinyalSeridiSunum.sorulur(acikSinyal: home.nabiz.acikSinyal) else {
            teklif = nil
            return
        }
        guard let liste = try? await SKTrainServisi.ortak.sinyaller() else { return }
        let an = Date()
        let secilen = SKSinyalSeridiSunum.secilen(liste.map {
            SKSinyalSeridiSunum.Teklif(dersId: $0.sinyal.dersId, yon: $0.sinyal.yon, kalanMs: $0.kalanMs)
        })
        okundu = an
        teklif = secilen
        pencereSonu?.cancel()
        guard let s = secilen else { return }
        // Pencere bitince bir kez: yeni teklif (sonraki kapanış) ya da şeridin kalkışı sunucudan.
        pencereSonu = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(s.kalanMs + 500))
            guard !Task.isCancelled else { return }
            await self?.oku()
        }
    }
}
