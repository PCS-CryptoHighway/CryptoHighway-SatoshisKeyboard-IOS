//
//  SKManipulationEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · MANIPULATION ekranı (I4-B)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Prototip `screens/Manipulation.tsx` (660 satır, üç sütun) telefonda TEK
//  sütun, bileşen kuralıyla: alarm şeridi · enstrüman şeridi · piyasa kartı
//  (mum grafiği + pump/dump) · bilet · pozisyonlar · defter + limit emir ·
//  şerit · günün board'u. Hepsi `sk-piyasa`dan (`SKPiyasaServisi`);
//  istemcide para matematiği YOK.
//
//  ═══ KARAR UYGULAMASI (M3-MIMARI-NOTU §5.4 · §9 D4) ═══════════════════════
//  Enstrüman = gerçek oyuncu lansmanı; "Sim KEYS/H2O/gold/Paragon" sentetik
//  kopyaları ve 12 kademeli sentetik defter YOK. Defter boşsa boş yazar,
//  balina = gerçek büyük emir, etki kaydı anonim. Short: sunucu 409
//  `SHORT_NOT_AVAILABLE` → tek satır dürüst hata (ödünç veren yok).
//
//  ═══ EV (orkestra KARARI 09-28) ═══════════════════════════════════════════
//  Ray çipi DÜNYA İÇİNDE açılır: üst çubuk + pil + ray yerinde. Bu ekran
//  kendi başlığını yalnız `itilen` iken yazar; kaydırma bağlamı KÖKTE
//  (`SKManipulationKoku` › `ScrollView`), burada değil.
//
//  ═══ TAZELEME ═════════════════════════════════════════════════════════════
//  WS `sk:manip` sinyali (S4-A bağlayınca) → `yenile()`; sinyal yokken 5 sn
//  yedek okuma. Defter/şerit okumaları `SKPiyasaNabzi`yle ≤ 4 Hz.
//

import SwiftUI

// MARK: - Model

/// Reddin sahibi tuş: MARKET ORDER · satırın CLOSE'u · PLACE LIMIT ORDER · emrin ✕'i.
enum SKManipHataKaynagi: Equatable {
    case piyasa
    case kapat(String)
    case limit
    case iptal(String)
}

@MainActor
@Observable
final class SKManipModeli {
    /// Son 30 sn'deki gerçek büyük emir alarm sayılır (prototip `ALARM_MS`).
    static let alarmSn: TimeInterval = 30
    /// 5 dk değişimi bu eşiği aşan pump/dump sahneyi tutuşturur (prototip 0,02).
    static let sahneEsigi = 0.02

    private(set) var durum: SKPiyasaDurumu = .yukleniyor
    private(set) var enstrumanlar: [SKEnstrumanDTO] = []
    private(set) var seciliId: String?
    private(set) var detay: SKLansmanDetayiDTO?
    private(set) var defter: SKDefterDTO?
    private(set) var serit: [SKSeritSatiriDTO] = []
    private(set) var balinalar: [SKBalinaDTO] = []
    private(set) var board: SKBoardDTO?
    /// Board okunamadıysa neden: 404 (bayrak) ⇒ kapalı, ağ ⇒ OFFLINE (Blok 208).
    private(set) var boardDurumu: SKPiyasaDurumu = .offline
    private(set) var benim: SKBenimDurumumDTO?
    private(set) var pozisyonlar: [SKManipPozisyonDTO] = []
    private(set) var hata: String?
    /// HATA YERİNDE: `hata`yı hangi tuş doğurdu — yalnız o tuşun üstünde çizilir.
    private(set) var hataKaynagi: SKManipHataKaynagi?
    private(set) var yukleniyor = false

    /// Kaynağın hatası (başka tuşun reddi bu tuşun üstünde görünmez).
    func hataMetni(_ k: SKManipHataKaynagi) -> String? { hataKaynagi == k ? hata : nil }

    // Bilet
    var long = true
    var teminat = 500
    static let teminatlar = [100, 500, 1000, 5000]

    // Limit emir
    var emirAlis = true
    var emirFiyat = ""
    var emirAdet = ""

    @ObservationIgnored private let nabiz = SKPiyasaNabzi()
    @ObservationIgnored private var sonSinyalAni: Date?
    /// X162: «enstruman» · «board» · «pozisyon» · «secili» yalnız EN SON çıkan
    /// okumanın yanıtıyla yazılır. `SKPiyasaNabzi` başlangıçları aralar, örtüşmeyi
    /// önlemez: WS `sk:manip` + 5 sn yedek, alım/satım sonrası `yukleSonrasi` ile
    /// üst üste biner — işlemden ÖNCE çıkmış okuma `benim`/`defter`i eziyordu.
    @ObservationIgnored private var sira = SKYanitSirasi()

    var secili: SKEnstrumanDTO? { enstrumanlar.first { $0.id == seciliId } }

    /// Son 30 sn'nin en büyük gerçek emri.
    var alarm: SKBalinaDTO? {
        let esik = Date().addingTimeInterval(-Self.alarmSn)
        return balinalar.first { (SKPiyasaBicim.tarih($0.at) ?? .distantPast) >= esik }
    }
    var alarmAnahtari: String { alarm.map { $0.at + $0.kind } ?? "" }
    var pumping: Bool { (alarm?.movePct ?? 0) > 0 && (detay?.change5m ?? 0) > Self.sahneEsigi }
    var dumping: Bool { (alarm?.movePct ?? 0) < 0 && (detay?.change5m ?? 0) < -Self.sahneEsigi }

    func yukle() async {
        // İlk hâl `.yukleniyor`; OFFLINE/KAPALI yeniden denemede satır titremez.
        let ne = sira.basla("enstruman")
        do {
            let e = try await SKPiyasaServisi.ortak.enstrumanlar()
            guard sira.yazar("enstruman", ne) else { return }
            enstrumanlar = e.instruments
            if seciliId == nil || !enstrumanlar.contains(where: { $0.id == seciliId }) {
                seciliId = enstrumanlar.first?.id
            }
            await boardOku()
            // 571: iptal edilen görev pozisyon listesini boşaltmaz (iptal edilen okuma `nil` → `[]` olurdu).
            if Task.isCancelled { return }
            let np = sira.basla("pozisyon")
            let pz = (try? await SKPiyasaServisi.ortak.pozisyonlar())?.positions ?? []
            if sira.yazar("pozisyon", np) { pozisyonlar = pz }
            durum = enstrumanlar.isEmpty ? .bos : .hazir
            await seciliyiOku()
        } catch {
            // 571 (X133 deseni): ekrandan çıkınca `.task` iptal olur — iptal OFFLINE kartı açmaz; hâle dokunmaz.
            if Task.isCancelled { return }
            guard sira.yazar("enstruman", ne) else { return }
            durum = SKPiyasaDurumu.hatadan(error)
        }
    }

    func sec(_ id: String) {
        guard id != seciliId else { return }
        seciliId = id
        detay = nil; defter = nil; serit = []; balinalar = []; benim = nil
        Task { await seciliyiOku() }
    }

    /// Seçili enstrümanın beş okuması bir arada (eğri/mum · defter · şerit · balina · benim).
    func seciliyiOku() async {
        guard let id = seciliId else { return }
        let n = sira.basla("secili")
        let s = SKPiyasaServisi.ortak
        async let d = s.lansmanDetayi(id)
        async let f = s.defter(id)
        async let t = s.serit(id)
        async let w = s.balinalar(id)
        async let m = s.benimDurumum(id)
        if let d = try? await d, d.id == seciliId, sira.yazar("secili", n) { detay = d }
        if let f = try? await f, f.instrument == seciliId, sira.yazar("secili", n) { defter = f }
        if let t = try? await t, t.instrument == seciliId, sira.yazar("secili", n) { serit = t.rows }
        if let w = try? await w, w.instrument == seciliId, sira.yazar("secili", n) { balinalar = w.whales }
        if let m = try? await m, m.instrument == seciliId, sira.yazar("secili", n) { benim = m }
    }

    /// ≤ 4 Hz kenetli tazeleme (WS sinyali ya da 5 sn yedek).
    func yenile() {
        nabiz.iste { [weak self] in
            guard let self else { return }
            let ne = sira.basla("enstruman")
            if let e = try? await SKPiyasaServisi.ortak.enstrumanlar(), sira.yazar("enstruman", ne) {
                enstrumanlar = e.instruments
                if durum == .bos, !enstrumanlar.isEmpty { durum = .hazir; seciliId = enstrumanlar.first?.id }
                if durum == .hazir, enstrumanlar.isEmpty { durum = .bos }
            }
            await seciliyiOku()
        }
    }

    func sinyalGeldi(_ s: SKPiyasaSinyali?) {
        guard let s, s.altTur == .manip, s.an != sonSinyalAni else { return }
        sonSinyalAni = s.an
        yenile()
    }

    // ── Eylemler ─────────────────────────────────────────────────────────

    func pozisyonAc() async {
        guard let id = seciliId, !yukleniyor else { return }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            _ = try await SKPiyasaServisi.ortak.pozisyonAc(id, long: long, teminat: teminat)
            hata = nil; hataKaynagi = nil
            SKSesCalar.ortak.cal(.thock, kazanc: 0.8)
            await yukleSonrasi()
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .piyasa
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
        }
    }

    func pozisyonKapat(_ pid: String) async {
        guard !yukleniyor else { return }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            let p = try await SKPiyasaServisi.ortak.pozisyonKapat(pid)
            hata = nil; hataKaynagi = nil
            SKSesCalar.ortak.cal((p.pnlUsd ?? 0) >= 0 ? .chime : .hiss, kazanc: 0.45)
            await yukleSonrasi()
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .kapat(pid)
        }
    }

    func emirVer() async {
        guard let id = seciliId, !yukleniyor,
              // X401 · 33-delta ŞD2 + ŞD3: iki ayraç, belirsiz → istek yok (`SKTutarGirdisi`, tek kural).
              let fiyat = SKTutarGirdisi.sayi(emirFiyat), let adet = SKTutarGirdisi.sayi(emirAdet), fiyat > 0, adet > 0 else { return }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            _ = try await SKPiyasaServisi.ortak.emirVer(id, alis: emirAlis, fiyat: fiyat, adet: adet)
            hata = nil; hataKaynagi = nil
            emirFiyat = ""; emirAdet = ""
            SKSesCalar.ortak.cal(.click)
            await yukleSonrasi()
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .limit
        }
    }

    func emirIptal(_ eid: String) async {
        guard !yukleniyor else { return }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            _ = try await SKPiyasaServisi.ortak.emirIptal(eid)
            hata = nil; hataKaynagi = nil
            await yukleSonrasi()
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .iptal(eid)
        }
    }

    /// Board düşüşü oyuncuya söylenir; 404 OFFLINE'a çevrilmez (Blok 208).
    private func boardOku() async {
        let n = sira.basla("board")
        do {
            let b = try await SKPiyasaServisi.ortak.board()
            guard sira.yazar("board", n) else { return }
            board = b
            boardDurumu = .hazir
        } catch {
            // 571 (X133 deseni): iptal edilen okuma board kartını OFFLINE'a çevirmez; son board kalır.
            if Task.isCancelled { return }
            guard sira.yazar("board", n) else { return }
            board = nil
            boardDurumu = SKPiyasaDurumu.hatadan(error)
        }
    }

    private func yukleSonrasi() async {
        await boardOku()
        let np = sira.basla("pozisyon")
        let pz = (try? await SKPiyasaServisi.ortak.pozisyonlar())?.positions ?? []
        if sira.yazar("pozisyon", np) { pozisyonlar = pz }
        let ne = sira.basla("enstruman")
        if let e = try? await SKPiyasaServisi.ortak.enstrumanlar(), sira.yazar("enstruman", ne) { enstrumanlar = e.instruments }
        await seciliyiOku()
    }
}

// MARK: - Ekran

struct SKManipulationEkrani: View {
    /// Çekmeceden/ray'dan itilen ekran başlığını kendisi yazar; dünya içinde yazmaz.
    var itilen: Bool = true
    @State private var model = SKManipModeli()
    @State private var grafikCercevesi: CGRect = .zero
    @EnvironmentObject private var router: MainFlowRouter

    private let servis = SKPiyasaServisi.ortak

    var body: some View {
        govde
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
            .task { await model.yukle() }
            .task { await yedekOkuma() }
            .onChange(of: servis.sonSinyal) { _, yeni in model.sinyalGeldi(yeni) }
            .onChange(of: model.alarmAnahtari) { _, yeni in alarmSahnesi(yeni) }
            .overlay { SKParcacikKatmani(havuz: .ortak) }
            .modifier(SKPiyasaBaslik(itilen: itilen, dilAnahtari: "sk.cip.manipulation", baslik: "MANIPULATION"))
    }

    @ViewBuilder
    private var govde: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            switch model.durum {
            case .hazir:
                SKManipAlarmSeridi(alarm: model.alarm, ticker: model.secili?.ticker ?? "")
                SKManipEnstrumanSeridi(enstrumanlar: model.enstrumanlar, seciliId: model.seciliId) { model.sec($0) }
                if let e = model.secili {
                    SKManipPiyasaKarti(enstruman: e, detay: model.detay, pozisyon: model.benim?.position,
                                       alarm: model.alarm, pumping: model.pumping, dumping: model.dumping,
                                       cerceve: $grafikCercevesi)
                    SKManipBileti(model: model, enstruman: e)
                    SKManipPozisyonlarKarti(model: model)
                    SKManipDefterKarti(model: model, enstruman: e)
                    SKManipSeritKarti(rows: model.serit)
                }
                SKManipBoardKarti(board: model.board, durum: model.boardDurumu)
            case .bos:
                SKYuzeyKarti(baslik: "MANIPULATION", dilAnahtari: "sk.cip.manipulation", bilgi: "manip.page") {
                    VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.manip.bos", "EMPTY · NO TOKEN ON THE MARKET YET"))
                        // Boş piyasanın tek çıkışı: bir token çıkar (çekmece › TOKEN LAUNCH).
                        SKPiyasaIkincilTus(metin: SKPiyasaMetin.t("sk.m3.piyasa.manip.lansmanaGit", "LAUNCH A TOKEN")) {
                            SKYol.tokenLaunch.yurut(router)
                        }
                    }
                }
                SKManipBoardKarti(board: model.board, durum: model.boardDurumu)
            default:
                SKYuzeyKarti(baslik: "MANIPULATION", dilAnahtari: "sk.cip.manipulation", bilgi: "manip.page") {
                    SKYuzeyDurumu(metin: model.durum.satir ?? "")
                    if case .kapali = model.durum { SKKapaliYonDugmesi(kendi: .manipulation) }   // KARAR 167 (2) · #231
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Sinyal yokken 5 sn'de bir okuma; ekran kapanınca görev iptal olur.
    private func yedekOkuma() async {
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: SKPiyasaServisi.yedekOkumaSn * 1_000_000_000)
            guard !Task.isCancelled else { break }
            // OFFLINE / KAPALI da yeniden denenir: bağlantı ya da oturum sonradan
            // gelirse ekran kendiliğinden açılır (uyanıştaki 500 ms yoklama değil, 5 sn).
            if model.durum == .hazir || model.durum == .bos { model.yenile() } else { await model.yukle() }
        }
    }

    /// Yeni gerçek büyük emir: ses + parçacık (prototip: balina clang, pump
    /// fire + köz, dump hiss + buhar). İlk yüklemede sahne kurulmaz.
    private func alarmSahnesi(_ anahtar: String) {
        guard !anahtar.isEmpty, let a = model.alarm, grafikCercevesi != .zero else { return }
        let taban = CGPoint(x: grafikCercevesi.midX, y: grafikCercevesi.maxY - normalize(8))
        if model.pumping {
            SKSesCalar.ortak.cal(.fire, kazanc: 0.55)
            SKParcacikHavuzu.ortak.yay(.ember, nokta: taban, sayi: 36, guc: 1.2)
        } else if model.dumping {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.45)
            SKParcacikHavuzu.ortak.yay(.steam, nokta: taban, sayi: 20, guc: 1)
        } else {
            SKSesCalar.ortak.cal(.clang, kazanc: 0.45, perde: 0.55)
            SKParcacikHavuzu.ortak.yay(.spark, nokta: CGPoint(x: grafikCercevesi.midX, y: grafikCercevesi.midY), sayi: 18, guc: 0.9)
        }
        _ = a
    }
}

/// İtilen ekran başlığını yazar; dünya içinde (ray çipi seçili) yazmaz —
/// başlığı SK üst çubuğu taşır (`SKM3KokIskeleti.itilen` ile aynı kural).
struct SKPiyasaBaslik: ViewModifier {
    let itilen: Bool
    let dilAnahtari: String
    let baslik: String
    /// Dünya İÇİNDE açılan ray çipi (M3 · I4-A `SKRayKoku`): kök bayrağı
    /// açıksa ekran itilmemiştir, başlığı ray taşır — `itilen` ne derse desin.
    @Environment(\.skKabukIcinde) private var kabukIcinde

    func body(content: Content) -> some View {
        if itilen && !kabukIcinde {
            content.pageTitle(AppLocale.t(dilAnahtari, value: baslik))
        } else {
            content
        }
    }
}

// MARK: - Alarm şeridi

/// Son 30 sn: gerçek büyük emir varsa çip, yoksa "sakin defter" tek satırı.
struct SKManipAlarmSeridi: View {
    let alarm: SKBalinaDTO?
    let ticker: String

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            if let a = alarm {
                let yukari = a.movePct >= 0
                SKRozet(metin: (yukari ? SKPiyasaMetin.t("sk.m3.piyasa.alarm.alim", "WHALE BUY")
                                       : SKPiyasaMetin.t("sk.m3.piyasa.alarm.satim", "WHALE SELL"))
                        + " " + ticker + " " + SKPiyasaBicim.oranYuzde(a.movePct, dil: AppLocale.paraDili),
                        renk: yukari ? .rdlAmber : .rdlZarar, bicim: .cerceve, nokta: true)
                Text(verbatim: SKPiyasaBicim.once(Date().timeIntervalSince(SKPiyasaBicim.tarih(a.at) ?? Date())))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            } else {
                Text(SKPiyasaMetin.t("sk.m3.piyasa.alarm.sakin", "QUIET BOOK · NO WHALE, PUMP OR DUMP IN 30 S"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            Spacer(minLength: 0)
            SKBilgiDugmesi(kimlik: "manip.whale")
        }
    }
}

// MARK: - Enstrüman şeridi

/// Gerçek enstrümanlar yatay çip şeridi: ticker · 1 sa değişim · status.
struct SKManipEnstrumanSeridi: View {
    let enstrumanlar: [SKEnstrumanDTO]
    let seciliId: String?
    let sec: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            SKYuzeyEtiketi(metin: "INSTRUMENTS", dilAnahtari: "sk.m3.piyasa.enstrumanlar", bilgi: "manip.copies")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(enstrumanlar) { e in
                        SKManipEnstrumanCipi(e: e, secili: e.id == seciliId) { sec(e.id) }
                    }
                }
            }
        }
    }
}

private struct SKManipEnstrumanCipi: View {
    let e: SKEnstrumanDTO
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
        Button {
            SFXManager.shared.haptic(.selectionChange)
            sec()
        } label: {
            VStack(alignment: .leading, spacing: normalize(2)) {
                HStack(spacing: normalizeWidth(4)) {
                    Text(verbatim: SKPiyasaBicim.ticker(e.ticker))
                        .rdlYazi(.dugme).foregroundStyle(secili ? Color.rdlVurgu : Color.rdlMetin).skTekSatir()
                    if e.myPosition {
                        Image(systemName: "circle.fill").font(.system(.caption2)).foregroundStyle(Color.rdlVurgu)
                            .accessibilityHidden(true)
                    }
                }
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: SKPiyasaBicim.dolarFiyat(e.priceUsd, dil: AppLocale.paraDili))
                        .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: SKPiyasaBicim.oranYuzde(e.change1h, dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(skPiyasaOranRengi(e.change1h)).skTekSatir()
                }
            }
            .padding(.horizontal, normalizeWidth(12))
            .frame(minHeight: 44)
            .background(secili ? Color.rdlVurgu.opacity(0.15) : Color.rdlGirdi, in: kose)
            .overlay(kose.stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: secili ? 2 : 1))
            .contentShape(kose)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: e.ticker + " " + e.name))
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}

// MARK: - Board

/// Günün gerçekleşen kâr/zararı — adlar sunucudan, sıralama sunucudan.
struct SKManipBoardKarti: View {
    let board: SKBoardDTO?
    var durum: SKPiyasaDurumu = .offline

    var body: some View {
        SKYuzeyKarti(baslik: "TODAY'S MANIPULATION BOARD", dilAnahtari: "sk.m3.piyasa.board", bilgi: "manip.board") {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                if let b = board {
                    if let ben = b.me {
                        SKPiyasaSatiri(etiket: SKPiyasaMetin.t("sk.m3.piyasa.board.sen", "YOU"),
                                       deger: "#\(ben.rank) · " + SKStrikeBicim.isaretliDolar(ben.pnlUsd, dil: AppLocale.paraDili),
                                       renk: skPiyasaRengi(ben.pnlUsd))
                    } else {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.board.siralanmadi", "NOT RANKED YET · CLOSE A POSITION TO ENTER"))
                    }
                    if b.rows.isEmpty {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.board.bos", "EMPTY · NO REALIZED TRADES TODAY"))
                    } else {
                        ForEach(b.rows.prefix(5)) { r in
                            HStack(spacing: normalizeWidth(6)) {
                                Text(verbatim: "#\(r.rank)").rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                                Text(verbatim: r.username).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                                Spacer(minLength: normalizeWidth(6))
                                RDLCarpanliMetin(SKSayi.carpan(Double(r.trades), dil: AppLocale.paraDili, hane: 0...0)).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                                Text(verbatim: SKStrikeBicim.isaretliDolar(r.pnlUsd, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit()
                                    .foregroundStyle(skPiyasaRengi(r.pnlUsd)).skTekSatir()
                            }
                        }
                    }
                } else {
                    SKYuzeyDurumu(metin: durum.satir ?? SKM3KokDurumu.offline.metin)
                }
            }
        }
    }
}
