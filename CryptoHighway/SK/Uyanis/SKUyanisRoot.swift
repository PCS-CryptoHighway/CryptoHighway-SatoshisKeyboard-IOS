//
//  SKUyanisRoot.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C1)
//
//  ═══ KÖK CÜMLE (DURUM.md › M1-C › MİMARİ NOTU) ════════════════════════════
//  Uyanış bir ekran değil, `MainTabView`den ÖNCE kurulan ikinci bir köktür;
//  biter bitmez kendini söker ve yerine SK kabuğunu Fun › Terminal'de
//  bırakır. Classic'i açan kimse onu görmez.
//
//  ═══ KÖK DİSİPLİNİ (not §5) — DÖRDÜNCÜ KÖK ════════════════════════════════
//  `SKUyanisRoot` gövdesi İNCE: `@EnvironmentObject` YOK, `@ObservedObject`
//  YOK. Akış nesnesi coordinator'dan `let` gelir; onu yalnız yapraklar
//  gözler (sahne, şerit, fiyat satırı, disclaimer katmanı). `PriceStore`
//  (~1 yayın/sn) yalnız şerit ve fiyat satırında okunur.
//  `overlayPreferenceValue` · `anchorPreference` · `normalize` kök gövdesinde
//  YOK — `root_purity_guard` · `kok_gozlem_guard` · `kok_kabuk_normalize_guard`
//  bu kökü de tutar.
//
//  ═══ CANLI / OFFLINE (not §7) ═════════════════════════════════════════════
//  Fiyat `PriceStore.shared.tickers["BTC"]` (WS `market:price_update`).
//  LIVE = soket bağlı + bu süreçte BTC tiki geldi · OFFLINE = adres yok ya da
//  soket kopuk · CONNECTING = arada. SIM yok, replay yok. LIVE değilken fiyat
//  yerine "—" yazar: fiyat yalnız canlıdır.
//
//  ═══ RENK KÖPRÜSÜ (M0 `build/css.js`) ═════════════════════════════════════
//  prototip → rol: ink → `rdlZemin` · amber → `rdlVurgu` · amber-dim →
//  `rdlSoluk` · data → `rdlVeri` · ember → `rdlZarar` · line → `rdlCizgi` ·
//  panel → `rdlKart`. Uyanış da dokuz temayı okur; V teması prototipin kendisi.
//

import Combine
import SwiftUI

struct SKUyanisRoot: View {
    let akis: SKUyanisAkisi

    @State private var bilgiIstegi: SKBilgiIstegi?

    var body: some View {
        ZStack(alignment: .top) {
            SKUyanisSahnesi(akis: akis)
                .environment(\.skBilgiAc, { bilgiIstegi = $0 })
                // ⓘ açıkken akışın zamanlayıcıları durur (KARAR 10; SKUyanisAkisi.bilgiAcik).
                .onChange(of: bilgiIstegi) { _, yeni in akis.bilgiDurumu(acik: yeni != nil) }
            // Kutlama tuvali (M1-C4) — dokunmayı yutmaz, havuz boşken kare yok.
            // ⓘ sayfasının ALTINDA: kıvılcım sayfanın önünde uçmaz (orkestra denetimi 1).
            SKParcacikKatmani(havuz: .ortak)
            SKBilgiSayfasi(istek: $bilgiIstegi)
            // KAYNAK İZİ balon katmanı — ⓘ sayfasının da üstünde (SKKokKabuk ile aynı
            // sıra): sayfadaki kodların balonu sayfanın önünde açılır.
            SKIzBalonKatmani(sahne: SKIzBalonu.kokSahnesi)
                .environment(\.skBilgiAc, { bilgiIstegi = $0 })
        }
        // Sahne: bu kökün altındaki her `SKIzKodu` çizilir (orkestra denetimi 5:
        // uyanışta "KAYNAK İZİ" başlığı kodsuz kalıyordu — kök sahne vermiyordu).
        .environment(\.skIzSahnesi, SKIzBalonu.kokSahnesi)
        .overlay { SKUyanisDisclaimerKatmani(akis: akis) }
    }
}

// MARK: - Sahne (akışı gözleyen yaprak)

private struct SKUyanisSahnesi: View {
    /// `@Observable`: yaprak yalnız OKUDUĞU alanlara abonedir; kök hiçbirini
    /// okumaz, yani kök vuruşla yeniden değerlendirilmez.
    let akis: SKUyanisAkisi

    var body: some View {
        // Prototipte şerit `fixed` ve içerik `pt-14` (56 px) başlar; şerit
        // ~24 px olduğu için aradaki boşluk ~32 px — ritim alfabesinin
        // (`kap_dili_guard` K4) harfi. Şerit bu yüzden üstte, içerik altında.
        VStack(spacing: 0) {
            SKUyanisSeridi()
            VStack(spacing: normalize(16)) {
                // Strike'tan itibaren (compact) giriş satırları çekilir.
                if akis.vurus.sira < SKVurus.strikeLive.sira, let bas = akis.introBaslangic {
                    SKUyanisGirisSatirlari(introBaslangic: bas,
                                           introTamam: akis.introTamam,
                                           uyandi: akis.uyandi,
                                           introda: akis.vurus == .intro)
                }
                VStack(spacing: normalize(12)) {
                    // Prototipte fiyat satırı gizliyken de YER tutar
                    // (`opacity-0 -translate-y-2`): klavye yerinden oynamaz.
                    let fiyatVar = akis.vurus.sira >= SKVurus.awake.sira
                    SKUyanisFiyatSatiri(sesli: akis.vurus == .awake || akis.vurus == .strikeOffer)
                        .opacity(fiyatVar ? 1 : 0)
                        .offset(y: fiyatVar ? 0 : -normalize(8))
                        .allowsHitTesting(fiyatVar)
                        .accessibilityHidden(!fiyatVar)
                        .animation(.easeInOut(duration: 0.7), value: fiyatVar)
                    // Strike'tan itibaren deneme Paragon'u (prototip `tier`).
                    let paragon = akis.vurus.sira >= SKVurus.strikeLive.sira || akis.strikeSayisi > 0
                    SKKlavyeSanati(kademe: paragon ? .paragon : .standard,
                                   uyanik: akis.uyandi,
                                   uyanmaAni: akis.uyanmaBaslangic,
                                   koken: akis.koken,
                                   basildi: { akis.tusaBasildi($0, nokta: $1) },
                                   isi: akis.klavyeIsisi,
                                   nabizAni: akis.klavyeNabzi,
                                   disFlas: akis.klavyeFlasi)
                        .overlay(alignment: .bottomTrailing) {
                            // Kasanın İÇİNDE: daire alt çerçeve çizgisini kesmesin
                            // (orkestra denetimi 11; ölçüldü `c5g-awake`: daire çizginin üstündeydi).
                            SKBilgiDugmesi(kimlik: "landing.keyboard")
                                .padding(normalize(6))
                        }
                        .opacity(akis.klavyeGorunur ? 1 : 0)
                        .animation(.easeInOut(duration: Double(SKUyanisAkisi.klavyeBelirmeMs) / 1000),
                                   value: akis.klavyeGorunur)
                        // Strike'ın parçacıkları klavyeden doğar (küresel çerçeve).
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                            akis.klavyeCercevesi = $0
                        }
                }
                VStack(spacing: normalize(12)) {
                    if akis.vurus == .prompt {
                        SKUyanisIstemi()
                    }
                    if akis.vurus == .awake, let bas = akis.uyanikBaslangic {
                        SKUyanisAISatiri(uyanikBaslangic: bas, anahtar: akis.aiCumleAnahtari)
                    }
                    if akis.vurus == .strikeOffer {
                        SKUyanisStrikeTeklifi(akis: akis)
                    }
                    if akis.vurus == .strikeLive {
                        SKUyanisStrikeCanli(akis: akis)
                    }
                    if akis.vurus == .strikeResult || akis.vurus == .leaderboard, let s = akis.strikeSonucu {
                        SKUyanisStrikeSonucKarti(akis: akis, sonuc: s)
                            .id(s.strikeId)
                    }
                    if akis.vurus == .connect {
                        SKUyanisBaglantiKarti(akis: akis)
                    }
                    if akis.vurus == .identity {
                        SKUyanisKimlikSahnesi(akis: akis)
                    }
                    if akis.vurus == .arcadeCall {
                        SKUyanisArcadeCagrisi(akis: akis)
                    }
                    if akis.vurus == .arcadeLocked {
                        SKUyanisArcadeKilitli(akis: akis)
                    }
                    if akis.vurus == .arcadeResult {
                        SKUyanisArcadeSonucu(akis: akis)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, normalize(16))
            .padding(.top, normalize(32))
            // Vuruşa bağlı toplu animasyon YOK: prototipte istem ve AI satırı
            // vuruş değişince AYNI KAREDE gelir/gider (ölçüldü: 0,7 sn'lik
            // sönüş `waking` karesinde istemi hâlâ gösteriyordu).
        }
        .background(Color.rdlZemin.ignoresSafeArea())
        // Gold çipi (prototip `data-gold-counter`: `fixed right-3 top-10`, şeridin
        // altında sağda; yalnız gold > 0). Sunucu bakiyesi; yoksa yok.
        .overlay(alignment: .topTrailing) {
            // Şerit ~30 pt; çip 32'de başlar, içerik 30 + 32 = 62'de (ölçüldü: 40'ta fiyat kartına değiyordu).
            SKUyanisGoldSayaci(depo: .ortak)
                .padding(.top, normalize(32))
                .padding(.trailing, normalize(12))
        }
        // Uçan gold: sonuç kartındaki rozetten sağ üstteki gold çipine (M1-C5c).
        .overlay { SKUcanGold(depo: .ortak, kalkis: akis.goldRozetCercevesi) }
        // Kilitli turda ESC tuşunun üstünde alev + "Day N" (prototip `FlameOnKey`).
        .overlay {
            if akis.vurus == .arcadeLocked, let gun = akis.arcadeGiris?.streakDays {
                SKArcadeAlev(gun: gun, klavye: akis.klavyeCercevesi)
            }
        }
        // Leaderboard sağdan kayan panel (prototip `fixed bottom-3 right-3`).
        .overlay(alignment: .bottomTrailing) {
            if akis.vurus == .leaderboard, let s = akis.strikeSonucu, let alan = s.field {
                SKUyanisSiralama(sonuc: s, alan: alan)
                    .padding(normalize(12))
                    .id(s.strikeId)
            }
        }
    }
}

// MARK: - Besleme durumu

/// Canlı fiyat beslemesinin hâlleri (M0 taslağının üçlüsü + X135). Saf: girdiler
/// dışarıdan verilir, yan etki yok.
enum SKBeslemeDurumu: Equatable {
    case canli
    case cevrimdisi
    case baglaniyor
    /// X135 (564 canlı ölçümü 11-12): soket bağlı ve sunucunun fiyat akışı canlı,
    /// ama BU sembolde son işlem tazelik eşiğinden eski (SOL'de 5 sn'lik doğal
    /// sessizlik). Bağlantı kopmadı ⇒ OFFLINE DEĞİL (canlı dil, KARAR 52); fiyat da
    /// taze değil ⇒ LIVE değil, para yolu kapalı kalır (sunucu aynı 5 sn'de 409).
    /// Rozet onaylı "LAST TRADE" (`terminal.price.lastKnown`). Terminal okuması
    /// (`SKTerminalBesleme.durum`) ve KARAR 97 Ek 1 · X252 ile Train kalıbının
    /// kendi bildirimi (`SKKalipCanliDurumu`: ekrandaki fiyat tek seferlik okuma,
    /// ör. P08 pozisyon yokken `SKP08Saf.canli`) üretir; uyanış (`hesapla`) üretmez.
    case sonIslem

    /// `sonMesajYasiMs`: son BTC mesajından bu yana geçen süre (`nil` = bu
    /// oturumda akıştan hiç mesaj gelmedi). Bayat akış OFFLINE'dır
    /// (`SKBeslemeTazeligi`, prototip `STALE_MS`); SIM yok.
    static func hesapla(adresVar: Bool, soket: RealTimeService.State, btcGeldi: Bool,
                        sonMesajYasiMs: Int?) -> SKBeslemeDurumu {
        guard adresVar else { return .cevrimdisi }
        switch soket {
        case .connected:
            guard btcGeldi, let yas = sonMesajYasiMs else { return .baglaniyor }
            return SKBeslemeTazeligi.bayat(yasMs: yas) ? .cevrimdisi : .canli
        case .connecting: return .baglaniyor
        case .disconnected, .closing, .failed: return .cevrimdisi
        }
    }

    /// Beslemenin ŞU ANKİ hâli — `SKBeslemeOkuyucu`nun okuduğu aynı üç girdi,
    /// tek seferlik (akış `awake`e girerken SK·AI cümlesini bununla seçer).
    @MainActor
    static func simdiki() -> SKBeslemeDurumu {
        let f = PriceStore.shared
        let btc = f.tickers["BTC"] ?? f.tickers["BTCUSDT"]
        return hesapla(adresVar: APIConfig.adres != nil,
                       soket: RealTimeCenter.shared.service.statePublisher.value,
                       btcGeldi: btc != nil,
                       sonMesajYasiMs: SKBeslemeSaati.ortak.yasMs(simdi: CACurrentMediaTime()))
    }

    /// SK·AI satırının bu hâldeki cümlesi — şeritle AYNI iddia (canlı ·
    /// çevrimdışı · bağlanıyor); "Connecting" yazan şeridin yanında AI
    /// "offline" demez (orkestra denetimi 8).
    var aiCumleAnahtari: String {
        switch self {
        // `.sonIslem` uyanışta doğmaz (`hesapla` üretmez); bağlantı canlıdır.
        case .canli, .sonIslem: return "uyanis.ai"
        case .cevrimdisi: return "uyanis.ai.cevrimdisi"
        case .baglaniyor: return "uyanis.ai.baglaniyor"
        }
    }
}

/// Akıştan gelen son BTC mesajının anı — uyanışın TÜM yaprakları aynı saati
/// okur (şerit ile fiyat satırı aynı anda LIVE/OFFLINE olur). Mesaj başına
/// yayın ÜRETMEZ: okuma 2 sn'lik denetimde yapılır (prototip `staleTimer`).
/// `PriceStore`a dokunmaz (Classic'in ortak deposu).
@MainActor
private final class SKBeslemeSaati {
    static let ortak = SKBeslemeSaati()
    private(set) var sonBtcMesaji: CFTimeInterval?
    private var abonelik: AnyCancellable?

    private init() {
        abonelik = RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] fiyatlar in
                let btcVar = fiyatlar.contains { sembol, fiyat in
                    fiyat > 0 && sembol.buyukHarf(.kod)
                        .replacingOccurrences(of: "USDT", with: "")
                        .replacingOccurrences(of: "USD", with: "") == "BTC"
                }
                guard btcVar else { return }
                MainActor.assumeIsolated { self?.sonBtcMesaji = CACurrentMediaTime() }
            }
    }

    func yasMs(simdi: CFTimeInterval) -> Int? {
        sonBtcMesaji.map { Int(((simdi - $0) * 1000).rounded()) }
    }
}

/// Beslemeyi gözleyen yaprakların ortak okuması.
struct SKBeslemeOkuyucu<Icerik: View>: View {
    @ObservedObject private var fiyatlar = PriceStore.shared
    @State private var soket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value
    let icerik: (SKBeslemeDurumu, TickerData?) -> Icerik

    var body: some View {
        TimelineView(.periodic(from: .now, by: Double(SKBeslemeTazeligi.denetimMs) / 1000)) { _ in
            let btc = fiyatlar.tickers["BTC"] ?? fiyatlar.tickers["BTCUSDT"]
            let durum = SKBeslemeDurumu.hesapla(
                adresVar: APIConfig.adres != nil, soket: soket, btcGeldi: btc != nil,
                sonMesajYasiMs: SKBeslemeSaati.ortak.yasMs(simdi: CACurrentMediaTime()))
            icerik(durum, btc)
        }
            .onReceive(RealTimeCenter.shared.service.statePublisher
                .removeDuplicates()
                .receive(on: DispatchQueue.main)) { soket = $0 }
    }
}

// MARK: - Şerit ("● Live data · Virtual $")

private struct SKUyanisSeridi: View {
    var body: some View {
        SKBeslemeOkuyucu { durum, _ in
            HStack(spacing: normalize(8)) {
                HStack(spacing: normalize(6)) {
                    Circle()
                        .fill(durum == .cevrimdisi ? Color.rdlSoluk : Color.rdlVeri)
                        .opacity(durum == .baglaniyor ? 0.3 : (durum == .cevrimdisi ? 0.6 : 1))
                        .frame(width: normalize(6), height: normalize(6))
                    Text(SKUyanisMetin.t(durum.seritAnahtari))
                }
                Text(verbatim: "·")
                Text(SKUyanisMetin.t("uyanis.serit.sanal"))
                SKBilgiDugmesi(kimlik: "landing.prototype")   // 44'lük dokunma alanı taşar, satır ince kalır
            }
            .rdlYazi(.etiket)
            .skTekSatir()
            .foregroundStyle(Color.rdlSoluk)
            .padding(.horizontal, normalize(12))
            .padding(.vertical, normalize(6))
            .frame(maxWidth: .infinity)
            .background(Color.rdlZemin.opacity(0.85))
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            }
            .accessibilityElement(children: .combine)
        }
    }
}

// MARK: - Fiyat satırı (awake'ten itibaren)

/// Fiyat tıkı (`Landing.tsx`): yükselişte perde 1,12, düşüşte 0,88, kazanç
/// 0,08; iki tık arası en az 280 ms (canlı akış saniyede birkaç kez gelir).
@MainActor
enum SKUyanisFiyatSesi {
    static let aralikMs = 280
    private static var son: Date = .distantPast

    static func degisti(_ eski: Double?, _ yeni: Double?) {
        guard let eski, let yeni, eski != yeni else { return }
        let an = Date()
        guard an.timeIntervalSince(son) * 1000 > Double(aralikMs) else { return }
        son = an
        SKSesCalar.ortak.cal(.tick, kazanc: 0.08, perde: yeni > eski ? 1.12 : 0.88)
    }
}


private struct SKUyanisFiyatSatiri: View {
    /// Oyuncu fiyatı izlerken (awake · strike-offer) her değişimde yumuşak tık.
    let sesli: Bool

    var body: some View {
        SKBeslemeOkuyucu { durum, btc in
            HStack(spacing: normalize(12)) {
                Text(SKUyanisMetin.t("uyanis.fiyat.parite"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Spacer(minLength: 0)
                Text(verbatim: durum == .canli ? SKUyanisFiyat.metin(btc?.price, dil: AppLocale.paraDili) : "—")
                    .rdlYazi(.buyukDeger)
                    .skTekSatir()
                    .monospacedDigit()
                    .foregroundStyle(btc?.direction == .down && durum == .canli ? Color.rdlZarar : Color.rdlVeri)
                    .contentTransition(.numericText())
                Spacer(minLength: 0)
                HStack(spacing: normalize(8)) {
                    SKUyanisRozeti(durum: durum)
                    SKBilgiDugmesi(kimlik: "landing.price")   // 44'lük dokunma alanı taşar, satır ince kalır
                }
            }
            .skTekSatir()
            .padding(.horizontal, normalize(16))
            .padding(.vertical, normalize(8))
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(6)))
            .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlCizgi, lineWidth: 1))
            .onChange(of: btc?.price) { eski, yeni in
                guard sesli, durum == .canli else { return }
                SKUyanisFiyatSesi.degisti(eski, yeni)
            }
        }
    }
}

private struct SKUyanisRozeti: View {
    let durum: SKBeslemeDurumu

    var body: some View {
        // Rozet rolünün tek geometrisi `SKRozet` (M1-E, #10): boy, pay ve
        // çerçeve orada; burada yalnız metin, renk, biçim.
        switch durum {
        case .canli, .sonIslem:   // `.sonIslem` uyanışta doğmaz (`hesapla`)
            SKRozet(metin: SKUyanisMetin.t("uyanis.rozet.canli"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
        case .cevrimdisi:
            SKRozet(metin: SKUyanisMetin.t("uyanis.rozet.cevrimdisi"), renk: .rdlSoluk, bicim: .ciplak)
        case .baglaniyor:
            SKRozet(metin: "…", renk: .rdlSoluk, bicim: .ciplak)
        }
    }
}

extension SKBeslemeDurumu {
    fileprivate var seritAnahtari: String {
        switch self {
        case .canli, .sonIslem: return "uyanis.serit.canli"
        case .cevrimdisi: return "uyanis.serit.cevrimdisi"
        case .baglaniyor: return "uyanis.serit.baglaniyor"
        }
    }
}

/// Prototipin `fmtPrice`i: `$` + binlik ayraç + iki ondalık (en_US, dilden
/// bağımsız — fiyat bir sayıdır, cümle değil).
enum SKUyanisFiyat {
    private static let bicim: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return f
    }()

    /// Uyanış fiyatı: EN `$84,409.83` · TR `$84.409,83` · `-$5.000` — hane
    /// `fiyatBasamagi` (sabit 2 kalktı, KARAR 52 i), eksi `$`dan önce. Tek
    /// biçimleyici `SKSayi.fiyat` (K6 · I-K6-1). Değer yoksa `—`.
    static func metin(_ fiyat: Double?, dil: SKParaDili) -> String {
        guard let fiyat else { return "—" }
        return SKSayi.fiyat(fiyat, dil: dil)
    }

    /// Dilsiz eski uyanış fiyatı (sabit 2 hane, `$-5.00`) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    static func metin(_ fiyat: Double?) -> String {
        guard let fiyat, let s = bicim.string(from: NSNumber(value: fiyat)) else { return "—" }
        return "$" + s
    }
}

// MARK: - Disclaimer katmanı

/// Classic'in ve SK kökünün AYNI yolu: `.overlay { if }` (sheet/cover YOK —
/// `disclaimer_kapanmaz_guard`). Kabul edilmeden intro saati BAŞLAMAZ.
private struct SKUyanisDisclaimerKatmani: View {
    @EnvironmentObject private var disclaimerVM: DisclaimerViewModel
    let akis: SKUyanisAkisi

    var body: some View {
        ZStack {
            // ⚠ BOŞ ZStack'in `onAppear`i ATEŞLENMEZ (ölçüldü 2026-09-24: modal
            //   yokken saat hiç başlamadı, intro boş kaldı). Görünmez ve
            //   dokunulmaz bir zemin yaprağın var olmasını garanti eder.
            Color.clear.allowsHitTesting(false)
            if disclaimerVM.showFirstLaunchModal {
                DisclaimerModal()
                    .transition(.opacity)
            }
        }
        .onAppear {
            if !disclaimerVM.showFirstLaunchModal { akis.saatiBaslat() }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, acik in
            if !acik { akis.saatiBaslat() }
        }
    }
}
