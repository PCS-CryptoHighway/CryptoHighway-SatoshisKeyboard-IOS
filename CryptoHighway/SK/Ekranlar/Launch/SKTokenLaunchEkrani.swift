//
//  SKTokenLaunchEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · TOKEN LAUNCH ekranı (I4-B)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Prototip `screens/Launch.tsx` (574 satır, üç sütun) telefonda tek sütun,
//  bileşen kuralıyla: canlı lansmanlar (son 90 dk + kendi lansmanların) ·
//  seçili tokenin detayı (mum grafiği, bonding curve yolu, alım, çanta,
//  kurucu ücreti, işlemler) · yeni token formu · senin tokenlerin. Hepsi
//  `sk-piyasa`dan; istemcide para matematiği YOK.
//
//  ═══ KARAR UYGULAMASI (§5.5 · §9 D5) ══════════════════════════════════════
//  Kalabalık, sniper botu, panik boşaltması YOK; akış yalnız gerçek
//  lansmanlar. Rug = gerçek olay etiketi (kurucunun satışı fiyatı %20+
//  düşürdü). 6 saat işlemsiz → EXPIRED (sunucu). Fiyat sanal $ (h.42).
//
//  ═══ EV ═══════════════════════════════════════════════════════════════════
//  Çekmece satırı → İTİLEN ekran (orkestra KARARI 09-28); başlığı kendisi
//  yazar. Kaydırma bağlamı KÖKTE (`SKTokenLaunchKoku` › `ScrollView`).
//

import SwiftUI

// MARK: - Model

/// Reddin sahibi tuş: LAUNCH · BUY · SELL %'leri · CLAIM · SELL THE LAUNCH BAG.
enum SKLaunchHataKaynagi: Equatable {
    case lansman
    case al
    case sat
    case talep
    case lansmanCantasi
}

@MainActor
@Observable
final class SKLaunchModeli {
    private(set) var durum: SKPiyasaDurumu = .yukleniyor
    private(set) var akis: [SKLansmanKartiDTO] = []
    private(set) var pencereMs: Int = 0
    private(set) var seciliId: String?
    private(set) var detay: SKLansmanDetayiDTO?
    private(set) var hata: String?
    /// HATA YERİNDE: `hata`yı hangi tuş doğurdu — yalnız o tuşun üstünde çizilir.
    private(set) var hataKaynagi: SKLaunchHataKaynagi?
    private(set) var yukleniyor = false

    /// Kaynağın hatası (bir ret iki kartta birden görünmez).
    func hataMetni(_ k: SKLaunchHataKaynagi) -> String? { hataKaynagi == k ? hata : nil }

    // Alım
    var alimTutari = 250
    static let alimTutarlari = [100, 250, 500, 1000]

    // Form
    var ad = ""
    var ticker = ""
    var devBuy = 1000
    var antiSniper = true
    var vestPct = 0
    static let devBuylar = [0, 250, 1000, 5000]
    static let vestPctler = [0, 10, 20, 50, 80]
    var rugOnayi = false

    @ObservationIgnored private let nabiz = SKPiyasaNabzi()
    @ObservationIgnored private var sonSinyalAni: Date?
    /// X162: «akis» · «detay» yalnız EN SON çıkan okumanın yanıtıyla yazılır — WS
    /// `sk:token` + yedek nabız, alım/satım/talep sonrası `yenileHemen` ile üst üste
    /// biner; işlemden ÖNCE çıkmış okuma çantayı ve akışı geri sarıyordu.
    @ObservationIgnored private var sira = SKYanitSirasi()

    var secili: SKLansmanKartiDTO? { akis.first { $0.id == seciliId } }
    var benimkiler: [SKLansmanKartiDTO] { akis.filter(\.mine) }

    func yukle() async {
        // İlk hâl `.yukleniyor`; OFFLINE/KAPALI yeniden denemede satır titremez.
        let na = sira.basla("akis")
        do {
            let a = try await SKPiyasaServisi.ortak.lansmanAkisi()
            guard sira.yazar("akis", na) else { return }
            akis = a.launches
            pencereMs = a.windowMs
            if seciliId == nil || !akis.contains(where: { $0.id == seciliId }) { seciliId = akis.first?.id }
            durum = akis.isEmpty ? .bos : .hazir
            await detayOku()
        } catch {
            // 571 (X133 deseni): ekrandan çıkınca `.task` iptal olur — iptal OFFLINE kartı açmaz; hâle dokunmaz.
            if Task.isCancelled { return }
            guard sira.yazar("akis", na) else { return }
            durum = SKPiyasaDurumu.hatadan(error)
        }
    }

    func sec(_ id: String) {
        guard id != seciliId else { return }
        seciliId = id
        detay = nil
        rugOnayi = false
        Task { await detayOku() }
    }

    func detayOku() async {
        guard let id = seciliId else { return }
        let n = sira.basla("detay")
        if let d = try? await SKPiyasaServisi.ortak.lansmanDetayi(id), d.id == seciliId, sira.yazar("detay", n) { detay = d }
    }

    func yenile() {
        nabiz.iste { [weak self] in
            guard let self else { return }
            let na = sira.basla("akis")
            if let a = try? await SKPiyasaServisi.ortak.lansmanAkisi(), sira.yazar("akis", na) {
                akis = a.launches
                if durum == .bos, !akis.isEmpty { durum = .hazir; seciliId = akis.first?.id }
                if durum == .hazir, akis.isEmpty { durum = .bos }
            }
            await detayOku()
        }
    }

    func sinyalGeldi(_ s: SKPiyasaSinyali?) {
        guard let s, s.altTur == .token, s.an != sonSinyalAni else { return }
        sonSinyalAni = s.an
        yenile()
    }

    // ── Eylemler ─────────────────────────────────────────────────────────

    var formGecerli: Bool {
        let a = ad.trimmingCharacters(in: .whitespaces)
        return (2...24).contains(a.count) && (2...8).contains(ticker.count)
    }

    /// 201 → yeni lansman seçilir; sonuç `true` tören içindir.
    func lansmanAc() async -> Bool {
        guard !yukleniyor, formGecerli else { return false }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            let d = try await SKPiyasaServisi.ortak.lansmanAc(ad: ad.trimmingCharacters(in: .whitespaces), ticker: ticker,
                                                            devBuy: devBuy, antiSniper: antiSniper, vestPct: vestPct)
            hata = nil; hataKaynagi = nil
            ad = ""; ticker = ""
            seciliId = d.id
            sira.basla("detay")   // X162: POST cevabı önceki detay okumalarından yenidir
            detay = d
            let na = sira.basla("akis")
            if let a = try? await SKPiyasaServisi.ortak.lansmanAkisi(), sira.yazar("akis", na) { akis = a.launches }
            durum = .hazir
            return true
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .lansman
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
            return false
        }
    }

    func al() async -> Bool {
        guard let id = seciliId, !yukleniyor else { return false }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            _ = try await SKPiyasaServisi.ortak.islem(id, al: true, miktar: Double(alimTutari))
            hata = nil; hataKaynagi = nil
            await yenileHemen()
            return true
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .al
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
            return false
        }
    }

    /// Çantanın bir oranını satar; sonuç sunucunun gerçekleşen kâr/zararı (renk için).
    func sat(oran: Double, dev: Bool = false) async -> Double? {
        guard let id = seciliId, let d = detay, let canta = d.bag, !yukleniyor else { return nil }
        let adet = (dev ? canta.devAmount : canta.amount - canta.devAmount) * oran
        guard adet > 0 else { return nil }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            let s = try await SKPiyasaServisi.ortak.islem(id, al: false, miktar: adet, dev: dev)
            hata = nil; hataKaynagi = nil
            rugOnayi = false
            await yenileHemen()
            return s.quoteUsd
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = dev ? SKLaunchHataKaynagi.lansmanCantasi : .sat
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
            return nil
        }
    }

    func ucretTalepEt() async -> Double? {
        guard let id = seciliId, !yukleniyor else { return nil }
        yukleniyor = true; defer { yukleniyor = false }
        do {
            let t = try await SKPiyasaServisi.ortak.ucretTalepEt(id)
            hata = nil; hataKaynagi = nil
            await yenileHemen()
            return t.amountUsd
        } catch {
            hata = SKPiyasaHatasi.sinifla(error).metin; hataKaynagi = .talep
            return nil
        }
    }

    private func yenileHemen() async {
        let na = sira.basla("akis")
        if let a = try? await SKPiyasaServisi.ortak.lansmanAkisi(), sira.yazar("akis", na) { akis = a.launches }
        await detayOku()
    }
}

// MARK: - Ekran

struct SKTokenLaunchEkrani: View {
    var itilen: Bool = true
    @State private var model = SKLaunchModeli()
    private let servis = SKPiyasaServisi.ortak

    var body: some View {
        govde
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
            .task { await model.yukle() }
            .task { await yedekOkuma() }
            .onChange(of: servis.sonSinyal) { _, yeni in model.sinyalGeldi(yeni) }
            .overlay { SKParcacikKatmani(havuz: .ortak) }
            .modifier(SKPiyasaBaslik(itilen: itilen, dilAnahtari: "sk.cekmece.token.launch", baslik: "TOKEN LAUNCH"))
    }

    @ViewBuilder
    private var govde: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            switch model.durum {
            case .hazir, .bos:
                SKLaunchAkisiKarti(model: model)
                if model.durum == .hazir, let k = model.secili {
                    SKLaunchDetayi(model: model, kart: k)
                }
                SKLaunchFormu(model: model)
                SKLaunchBenimkilerKarti(model: model)
            default:
                SKYuzeyKarti(baslik: "TOKEN LAUNCH", dilAnahtari: "sk.cekmece.token.launch", bilgi: "launch.page") {
                    SKYuzeyDurumu(metin: model.durum.satir ?? "")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func yedekOkuma() async {
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: SKPiyasaServisi.yedekOkumaSn * 1_000_000_000)
            guard !Task.isCancelled else { break }
            // OFFLINE / KAPALI da yeniden denenir: bağlantı ya da oturum sonradan
            // gelirse ekran kendiliğinden açılır (uyanıştaki 500 ms yoklama değil, 5 sn).
            if model.durum == .hazir || model.durum == .bos { model.yenile() } else { await model.yukle() }
        }
    }
}

// MARK: - Canlı lansmanlar

struct SKLaunchAkisiKarti: View {
    @Bindable var model: SKLaunchModeli

    var body: some View {
        SKYuzeyKarti(baslik: "LIVE LAUNCHES", dilAnahtari: "sk.m3.piyasa.akis", bilgi: "launch.feed",
                     rozet: SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.akis.pencere", "LAST 90 MIN"), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                if model.akis.isEmpty {
                    SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.akis.bos", "EMPTY · NO LAUNCH IN THE LAST 90 MIN · BE THE FIRST"))
                }
                ForEach(model.akis) { k in
                    SKLaunchAkisSatiri(k: k, secili: k.id == model.seciliId) { model.sec(k.id) }
                }
            }
        }
    }
}

/// Prototip `FeedCard`: glif · ticker · ad · YOURS · durum · mcap · holders ·
/// 5 dk · mezuniyet çubuğu · etiketler.
private struct SKLaunchAkisSatiri: View {
    let k: SKLansmanKartiDTO
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
        Button {
            SFXManager.shared.haptic(.selectionChange)
            sec()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(spacing: normalizeWidth(8)) {
                    SKTokenGlifi(ticker: k.ticker, glyph: k.glyph)
                    VStack(alignment: .leading, spacing: normalize(2)) {
                        HStack(spacing: normalizeWidth(6)) {
                            Text(verbatim: SKPiyasaBicim.ticker(k.ticker)).rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
                            Text(verbatim: k.name).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            if k.mine { SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.senin", "YOURS"), renk: .rdlVurgu, bicim: .dolgu) }
                        }
                        Text(verbatim: SKPiyasaBicim.once(Date().timeIntervalSince(SKPiyasaBicim.tarih(k.launchedAt) ?? Date()))
                             + " " + SKPiyasaMetin.t("sk.m3.piyasa.once", "AGO"))
                            .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                    Spacer(minLength: 0)
                    SKTokenDurumRozeti(durum: k.status)
                }
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: SKPiyasaMetin.t("sk.m3.piyasa.mcap", "MCAP") + " " + SKStrikeBicim.dolar(k.marketCapUsd, dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                    Text(verbatim: SKSayi.sayi(Double(k.holders), hane: 0, dil: AppLocale.paraDili) + " " + SKPiyasaMetin.t("sk.m3.piyasa.holders", "HOLDERS"))
                        .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    Text(verbatim: SKPiyasaBicim.oranYuzde(k.change5m, dil: AppLocale.paraDili) + " " + SKPiyasaMetin.t("sk.m3.piyasa.grafik.5dk", "5M"))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(skPiyasaOranRengi(k.change5m)).skTekSatir()
                }
                SKMezuniyetCubugu(oran: k.graduation, durum: k.status)
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: k.status == "graduated"
                         ? SKPiyasaMetin.t("sk.m3.piyasa.mezun.havuz", "ON THE POOL")
                         : SKSayi.bps(k.graduation * 10_000, dil: AppLocale.paraDili, hane: 0...0) + " " + SKPiyasaMetin.t("sk.m3.piyasa.mezun.egri", "OF THE CURVE"))
                        .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    if k.antiSniper { SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.antiSniper", "ANTI-SNIPER"), renk: .rdlSoluk, bicim: .ciplak) }
                    if k.vestPct > 0 { SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.vested", "VESTED") + " " + SKSayi.bps(Double(k.vestPct) * 100, dil: AppLocale.paraDili, hane: 0...0), renk: .rdlSoluk, bicim: .ciplak) }
                }
            }
            .padding(normalize(8))
            .background(secili ? Color.rdlVurgu.opacity(0.08) : Color.clear, in: kose)
            .overlay(kose.stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: secili ? 2 : 1))
            .contentShape(kose)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: k.ticker + " " + k.name))
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}

/// Mezuniyet çubuğu: dolu kısım eğrinin oranı; mezun kâr rengi, rug zarar rengi.
struct SKMezuniyetCubugu: View {
    let oran: Double
    let durum: String

    var body: some View {
        let renk: Color = durum == "graduated" ? .rdlVeri : (durum == "rugged" ? .rdlZarar : .rdlVurgu)
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.rdlGirdi)
                Capsule().fill(renk).frame(width: max(3, g.size.width * CGFloat(min(1, max(0, oran)))))
            }
        }
        .frame(height: normalize(6))
        .accessibilityHidden(true)
    }
}

// MARK: - Senin tokenlerin

struct SKLaunchBenimkilerKarti: View {
    @Bindable var model: SKLaunchModeli

    var body: some View {
        SKYuzeyKarti(baslik: "YOUR TOKENS", dilAnahtari: "sk.m3.piyasa.benimkiler", bilgi: "launch.bags") {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                if model.benimkiler.isEmpty {
                    SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.benimkiler.bos", "EMPTY · YOUR LAUNCHES SHOW UP HERE"))
                }
                ForEach(model.benimkiler) { k in
                    Button {
                        SFXManager.shared.haptic(.selectionChange)
                        model.sec(k.id)
                    } label: {
                        HStack(spacing: normalizeWidth(6)) {
                            Text(verbatim: SKPiyasaBicim.ticker(k.ticker)).rdlYazi(.satirMetni).fontWeight(.bold).foregroundStyle(Color.rdlMetin).skTekSatir()
                            SKTokenDurumRozeti(durum: k.status)
                            Spacer(minLength: 0)
                            Text(verbatim: SKStrikeBicim.dolar(k.marketCapUsd, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
