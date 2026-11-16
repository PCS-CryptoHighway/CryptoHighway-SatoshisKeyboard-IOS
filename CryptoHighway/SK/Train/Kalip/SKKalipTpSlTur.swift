//
//  SKKalipTpSlTur.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `tp-sl-tur` (P01 · P05 · P11 · P12) — TI-3a · I-P11a · I-P12a
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/tp-sl-tur.ts` üç dersi tek kalıpta yürütür; görünüm dersi
//  sabitlerinden tanır (ders adı koda gömülmez — P11/P12 aynı kalıbı alınca
//  sabitleri neyse o kip çizilir):
//   · P01 (sabit `TP_SL_MIN/MAX/ADIM/VARSAYILAN`) — oyuncu turu AÇAR:
//     TP ve SL mesafesini ATR katı olarak seçer (kaydırıcının ızgarası
//     sunucunun sabiti), `POST /sefer/:id/tur {tpAtr, slAtr}`. ATR'yi istemci
//     GÖNDEREMEZ (sunucu kapanmış 15m mumdan ölçer, §3.11). Tur içinde karar
//     yok (bilet kilitli); TP/SL/çıkışı sunucu yazar.
//   · P11 (sabit `STOP_MIN/MAX/ADIM/VARSAYILAN` + `IVLER` + `TP_KAT`; P11-PLAN §3) — oyuncu turu AÇAR:
//     mumu (`IVLER`, varsayılan `IV`) ve stop mesafesini (ATR katı, ızgara `STOP_*`) seçer; TP = `TP_KAT` × stop
//     sunucuda, istemci TP göndermez (`SKTrainP11Istek` `{iv, slAtr}`). Ad `TP_SL_*` DEĞİL: eski build P11'i P01
//     kipiyle çizmesin (KARAR 149, nöbet `sk_tpsl_kip_yok_p11`). Bekleme satırı ve tur defteri bu kipte YOK (I-P11b).
//   · P12 (sabit `SL_ATR` > 0 ∧ `TP_KAT` > 0 ∧ `ELLE_KAPANIS` == 1 ve öteki kiplerin AYIRT EDİCİ adları YOK; P12-PLAN §3
//     «iOS kip koşulu», d1 E4) — oyuncu turu AÇAR, seçim yok (`{}`; stop 1 ATR, TP 2R sunucuda). Açık turda tek karar
//     ŞİMDİ KAPAT (`POST /tur/:id/karar {islem:'kapat'}`; Server kendi saatiyle `kapatIstegiMs` yazar, dolum istekten sonraki
//     ilk işlemden ≈ 6 sn) ya da TUT (istek YOK; aynı bileşen, aynı kilit — pilot D5-b). Parçalar `SKP12Parcalari`; defter ve
//     ayna I-P12b'nin (`SKP12Karnesi`). 409 ROUND_CLOSED = yenileme sinyali (satır yok), 409 MARKET_OFFLINE = ara hâl 3.
//   · P05 (sabit `FLAG_MS`) — turu SUNUCU açar (canlı işaret, BEKLIYOR);
//     oyuncunun tek kararı pencere içinde `{secim: "gir" | "birak"}`
//     (`POST /tur/:id/karar`). Pencere sonu = `gorunurDurum.pencereBitisMs`
//     (Server 528; istemci işaret anına süre eklemez).
//  Her kipte grafik: `SKFiyatGrafigi` (terminalin tek örneği, ≤ 4 Hz,
//  ekranda + öndeyken ister), turun sembolü.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1 · T14) ═════════════
//  TP/SL FİYATI, boyut, ücret, net — istemci hesaplamaz. Çizgiler (Server
//  528; renk Blok 535-a rol tablosu `SKTrainRolSunum`: ENTRY düz veri · TP kesik amber · SL noktalı zarar):
//   · P01 tur yokken: `GET /sefer/:id/onizleme` — ENTRY `canli.fiyat`, TP/SL
//     seçili katın `secenekler` fiyatı (kat eşitliğiyle SEÇİLİR, hesaplanmaz).
//     −/+ basışı istek ATMAZ; çizgi o an `secenekler`den değişir. Stop/hedef
//     net satırı (`plan`) yalnız cevabın `tpAtr/slAtr`ı seçimle aynıysa
//     çizilir (değilse sonraki tikte gelir). `canli`/`atr` null → OFFLINE
//     satırı, çizgi yok. Önizleme her istekte Server'da Binance'ten mum
//     çeker → yalnız ekran görünür + uygulama öndeyken, 5 sn'de bir. Uç
//     oyuncu başına 20/dk sınırlı (528-d1): 429 → tek satır, sıradaki tik.
//   · Süren turda: `TurDto.gorunurDurum` (`giris` · `tp` · `sl`; P05
//     işarette `baslangic` = girince SL'nin konacağı yer + işaret fiyatı).
//     Geri sayım `pencereBitisMs` (işaret) / `bitisMs` (P05 pozisyon) —
//     sunucunun anı; istemci saat toplamaz.
//   · P11: önizleme (`SKTrainP11OnizlemeDTO`) plan · eşik · «aynı ücret» satırlarını taşır; ÜCRET ÷ R oranı
//     sunucudan, % `oranMetni` (bps). Kart parçaları `static` (`p11MumSatiri` · `p11OnizlemeSatirlari` ·
//     `p11AyniUcret` · `p11Bileti`): 375 pt ölçümü (`SKP11GenislikOlcumu`) aynı bileşeni fikstürle çizer.
//   · Süren turun CANLI SONUÇ'u (P01 · P11): `tpSlCanliSonuc` — sunucunun `canli`sı yoksa istemcinin beslemesi
//     ayırır (canlı → «kayıttan okunuyor», değil → OFFLINE + «tur bekler»); P05 kendi yolunda.
//  Kapanan turun brüt/ücret/net'i karnede (`SKKarne`, `sonuc`).
//
//  ═══ GÖRÜLDÜ (KARAR 42 d) ═════════════════════════════════════════════════
//  P05 penceresinde `GET /sefer/:id` işareti "görüldü" damgalar; kaçırılırsa
//  tur KACIRILDI_HATA olur. Bu görünümün istekleri önizlemelerdir — P01 `GET /sefer/:id/onizleme`, P11
//  `GET /sefer/:id/onizleme?iv=&slAtr=` (kipler ayrık: aynı anda biri döner; ikisi de 5 sn, ekranda + önde); sefer okuması
//  oynatıcının ritmidir ve o ritim yalnız ekran görünür + uygulama öndeyken
//  döner (`SKDersOynatici.tazelemeRitmi`).
//
//  ═══ OTURUM ═══════════════════════════════════════════════════════════════
//  Yerel seçim (P01 katları, hata satırı) sefer kimliğine bağlıdır: başka
//  sefer (başka hesap, yeni sefer) gelince düşer — eski hesabın seçimi kalmaz.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Kat seçimi `selectionChange` haptiği · tur aç / gir / bırak tuşu `action`
//  · işlem açıldıysa `tradeOpen` · 400 `error` — üçü oynatıcının `turAc`/`kararVer`inde
//  (Blok 535-a rol 4: tek profil `SKTrainRolSunum`)
//  çalar (burada çift çalmaz). KAPANDI `win`/`loss`, VOID/kaçırma `dismiss`
//  oynatıcının geçiş sesidir.
//

import SwiftUI

struct SKKalipTpSlTur: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .tpSlTur
    let baglam: SKKalipBaglami

    /// P01 seçimi (ızgaradaki SIRA, değer değil) — `nil` = sunucunun varsayılanı.
    @State private var tpSira: Int?
    @State private var slSira: Int?
    /// P11 seçimi: mum (`IVLER` öğesi) ve stop ızgarasındaki SIRA — `nil` = sunucunun varsayılanı (`IV` · `STOP_VARSAYILAN`).
    @State private var p11Iv: String?
    @State private var p11StopSira: Int?
    /// P11 önizlemesi (S-P11-2) — `nil` = henüz gelmedi ya da düştü. Hata `onizlemeHatasi`nda (iki kip aynı anda yok).
    @State private var p11Onizleme: SKTrainP11OnizlemeDTO?
    /// P12 önizlemesi (S-P12-2) — `nil` = henüz gelmedi ya da düştü. Hata `onizlemeHatasi`nda (kipler ayrık).
    @State private var p12Onizleme: SKTrainP12OnizlemeDTO?
    /// Son ŞİMDİ KAPAT'a 409 MARKET_OFFLINE geldi; sunucudan YENİ canlı fiyat gelene dek ara hâl 3 (`SKP12Sunum.acikHal`).
    @State private var p12OfflineCevap = false
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// P01 önizlemesi (Server 528) — `nil` = henüz gelmedi ya da düştü.
    @State private var onizleme: SKTrainP01OnizlemeDTO?
    @State private var onizlemeHatasi: SKTrainHatasi?
    /// Ekranda mı + uygulama önde mi (bildirim; `\.scenePhase` bu uygulamada hep `.background`).
    @State private var gorunur = false
    /// X56 · tur olayı tostu (P04 emsali): önceki iz + gösterilen tost. İz `nil` = ilk okuma / arka plandan dönüş.
    @State private var oncekiOlayIzi: [SKTpSlOlay.Iz]?
    @State private var toast: SKTrainToastIcerigi?
    @State private var onde = UIApplication.shared.applicationState == .active

    /// Önizleme yoklama aralığı (her istek Server'da 500 mum çeker; sel yok).
    static let onizlemeAraligi: TimeInterval = 5

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if case .p01? = kip {
                p01CanliFiyat
            }
            // P12 kare 2 `px2`: aynı büyük fiyat (tek bileşen; kaynak süren tur ya da kipin önizlemesi — kipler ayrık).
            if case .p12? = kip {
                p01CanliFiyat
            }
            if let s = grafikSembolu {
                SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: grafikAraligi, cizgiler: cizgiler,
                               dikeyler: p05Dikeyleri)
                    .overlay(alignment: .top) { SKTrainToast(icerik: $toast).padding(.top, normalizeHeight(12)) }
            }
            switch kip {
            case .p01(let izgara):
                // Brif 547: fikstür önizlemesi kartın YERİNE (ekranda tek P01 izi).
                #if DEBUG
                if SKP01Onizleme.acik { SKP01Onizleme() } else { p01Karti(izgara) }
                #else
                p01Karti(izgara)
                #endif
            case .p11(let kurulum):
                p11Karti(kurulum)
            case .p12:
                p12Karti
            case .p05:
                #if DEBUG
                if SKP05Onizleme.acik { SKP05Onizleme() } else { p05Karti }
                #else
                p05Karti
                #endif
            case nil: SKTpSlKipYok()
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            tpSira = nil
            slSira = nil
            p11Iv = nil
            p11StopSira = nil
            p11Onizleme = nil
            p12Onizleme = nil
            p12OfflineCevap = false
            kararHatasi = nil
            onizleme = nil
            onizlemeHatasi = nil
            oncekiOlayIzi = nil
            toast = nil
        }
        // X56 · KARAR 143 «yalnız taze olay» (P04 emsali): ilk görünüşte iz kurulur; arka plana geçince iz düşer,
        // dönüşteki ilk okuma yalnız izi kurar (arada kapanan tur tost çıkarmaz).
        .onAppear { oncekiOlayIzi = olayIzi }
        .onChange(of: olayIzi) { _, yeni in olayiSoyle(yeni) }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            oncekiOlayIzi = nil
        }
        .onChange(of: p12CanliAni) { _, _ in p12OfflineCevap = false }
        .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: p12OnizlemeEtkin)) { await p12OnizlemeDongusu() }
        .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: onizlemeEtkin)) { await onizlemeDongusu() }
        .task(id: P11OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: p11OnizlemeEtkin, iv: p11Secim?.iv, slAtr: p11Secim?.slAtr)) {
            await p11OnizlemeDongusu()
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
    }

    // MARK: - X56 · tur olayı tostu (P04 `SKKalipBolge` emsali)

    /// Seferin tp-sl turlarının olay izi (Server `gorunurDurum.olay`).
    private var olayIzi: [SKTpSlOlay.Iz] { SKTpSlOlay.izler(baglam.sefer.turlar) }

    /// Taze olay → tost (metin sunucunun cümlesinden; katalogda yoksa tost yok). Ses oynatıcının tur sesinde
    /// (`gecisiSoyle`) — burada çalınmaz: tek olay, tek ses.
    private func olayiSoyle(_ yeni: [SKTpSlOlay.Iz]) {
        let taze = SKTpSlOlay.tazeOlay(eski: oncekiOlayIzi, yeni: yeni)
        oncekiOlayIzi = yeni
        guard let taze, let metin = taze.olay?.metin(baglam.ders.sonucCumleleri) else { return }
        RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: SKTpSlOlay.tostKimligi(taze), metin: metin) }
    }

    // MARK: - P01 önizleme (Server 528)

    /// Önizleme sorulabilir mi: P01 · süren tur yok · sefer açık · ekranda · önde.
    private var onizlemeEtkin: Bool {
        guard case .p01? = kip, surenTur == nil, baglam.sefer.durum == .acik else { return false }
        return gorunur && onde
    }

    /// Kapı açıkken 5 sn'de bir (Server sınırı 20/dk'nın altında); 429'da tek satır +
    /// sıradaki tik; öteki hata sürdükçe `IstekGeriCekilme` ile seyrelir;
    /// hesap yok / modül kapalı / önizleme yok / sefer kapalı → biter.
    private func onizlemeDongusu() async {
        var deneme = 0
        while !Task.isCancelled, onizlemeEtkin {
            guard case .p01(let izgara)? = kip else { return }
            switch await onizlemeYukle(izgara) {
            case .dolu: deneme = 0
            case .kalici: return
            // 429 (20/dk): satır yazıldı; seyrelme döngüsü YOK — sıradaki fiyat tikinde (5 sn) bir kez.
            case .sinirli: deneme = 0
            case .bos, .hata: deneme += 1
            }
            let bekle = deneme == 0 ? Self.onizlemeAraligi : max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    private func onizlemeYukle(_ izgara: Izgara) async -> IstekGeriCekilme.Sonuc {
        guard SKTrainServisi.istenebilir else {
            onizleme = nil
            onizlemeHatasi = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
            return .kalici
        }
        do {
            let o = try await SKTrainServisi.ortak.onizleme(seferId: baglam.sefer.id,
                                                             tpAtr: izgara.degerler[tpSira ?? izgara.varsayilan],
                                                             slAtr: izgara.degerler[slSira ?? izgara.varsayilan])
            if Task.isCancelled { return .kalici }
            onizleme = o
            onizlemeHatasi = nil
            return .dolu
        } catch {
            if Task.isCancelled { return .kalici }
            // Düşen önizlemenin eski fiyatı ekranda kalmaz (bayat çizgi yok).
            onizleme = nil
            let h = SKTrainHatasi.sinifla(error)
            onizlemeHatasi = h
            switch h {
            case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return .kalici
            case .sinirli: return .sinirli
            default: return .hata
            }
        }
    }

    /// İki kat aynı ızgara adımı mı (sunucunun yankısıyla seçim karşılaştırması; fiyat hesabı değil).
    private static func ayniKat(_ a: Double, _ b: Double, adim: Double) -> Bool {
        abs(a - b) < adim / 1000
    }

    // MARK: - Kip (ders sabitlerinden)

    private enum Kip {
        /// Kaydırıcının ızgarası (sunucu sabiti MIN…MAX, ADIM) + varsayılanın sırası.
        case p01(Izgara)
        /// P11: stop ızgarası (`STOP_*`) + mum listesi (`IVLER`) + varsayılan mum (`IV`) + TP katı (`TP_KAT`, yalnız etiket).
        case p11(P11Kurulum)
        /// P12: seçim yok (stop `SL_ATR`, TP `TP_KAT` sunucuda); kip yalnız işaret.
        case p12
        case p05
    }

    struct P11Kurulum: Equatable {
        let stop: Izgara
        let araliklar: [String]
        let varsayilanIv: String
        let tpKat: Double
    }

    struct Izgara: Equatable {
        let degerler: [Double]
        let varsayilan: Int
        /// Sunucu sabiti `TP_SL_ADIM` (kat eşitliğinin toleransı için).
        let adim: Double
    }

    private var kip: Kip? {
        let s = baglam.ders.sabitler
        if let enAz = s["TP_SL_MIN"]?.deger.sayi, let enCok = s["TP_SL_MAX"]?.deger.sayi,
           let adim = s["TP_SL_ADIM"]?.deger.sayi, adim > 0, enCok >= enAz {
            let d = Array(stride(from: enAz, through: enCok + adim / 1000, by: adim))
            let v = s["TP_SL_VARSAYILAN"]?.deger.sayi
            let i = v.flatMap { v in d.firstIndex { abs($0 - v) < adim / 1000 } } ?? 0
            return d.isEmpty ? nil : .p01(Izgara(degerler: d, varsayilan: i, adim: adim))
        }
        if let enAz = s["STOP_MIN"]?.deger.sayi, let enCok = s["STOP_MAX"]?.deger.sayi,
           let adim = s["STOP_ADIM"]?.deger.sayi, adim > 0, enCok >= enAz,
           let tpKat = s["TP_KAT"]?.deger.sayi, case .metin(let ivler) = s["IVLER"]?.deger ?? .yok {
            let d = Array(stride(from: enAz, through: enCok + adim / 1000, by: adim))
            let v = s["STOP_VARSAYILAN"]?.deger.sayi
            let i = v.flatMap { v in d.firstIndex { abs($0 - v) < adim / 1000 } } ?? 0
            // Mum listesi yalnız sunucunun dizesinden ("1m,15m"; gömülü liste yok); grafiğin tanıdığı aralıklar kalır.
            let a = ivler.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { SKTrainGrafikSunum.aralik($0) != nil }
            let iv: String? = { if case .metin(let x) = s["IV"]?.deger ?? .yok, a.contains(x) { return x }; return a.first }()
            guard !d.isEmpty, let iv else { return nil }
            return .p11(P11Kurulum(stop: Izgara(degerler: d, varsayilan: i, adim: adim), araliklar: a, varsayilanIv: iv, tpKat: tpKat))
        }
        if Self.p12Kipi(s) { return .p12 }
        if s["FLAG_MS"]?.deger.sayi != nil { return .p05 }
        return nil
    }

    /// Grafiğin mum aralığı: P11'de süren turun `iv`'si → oyuncunun seçtiği mum → `IV`; P01/P05 dersin `IV` sabiti (birebir).
    private var grafikAraligi: String? {
        guard case .p11(let k)? = kip else { return SKTrainGrafikSunum.aralik(baglam.ders.sabitler) }
        if let t = surenTur, let iv = SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iv { return SKTrainGrafikSunum.aralik(iv) }
        return SKTrainGrafikSunum.aralik(p11Iv ?? k.varsayilanIv)
    }

    // MARK: - Tur

    /// Sunucuda süren tur (BEKLIYOR · ACIK) — en çok bir.
    private var surenTur: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .tpSlTur && !$0.durum.bittiMi }
    }

    /// Grafik sembolü: süren turun sembolü; P01'de tur yokken dersin sembolü.
    private var grafikSembolu: String? {
        if let t = surenTur { return t.sembol }
        if case .metin(let s) = baglam.ders.sabitler["SEMBOL"]?.deger ?? .yok { return s }
        return nil
    }

    /// Yalnız sunucunun yazdığı fiyatlar (T14: `fiyat:` hep bir DTO alanı, işlem yok).
    /// Süren tur → `gorunurDurum`; yoksa (eski sunucu) dolum + işaret fiyatı.
    /// P01 tur yokken → önizlemenin canlı fiyatı + seçili katın `secenekler` fiyatı.
    private var cizgiler: [SKFiyatCizgisi] {
        typealias R = SKTrainRolSunum
        var c: [R.Cizgi] = []
        if let t = surenTur {
            let flag = isaret(t)?["flagP"].sayi
            if let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum) {
                // Blok 535-a: rol tablosu + P05 BIRAK hâli saf katmanda (`SKTrainRolSunum.tpSlCizgileri`).
                c = R.tpSlCizgileri(faz: g.faz, giris: g.giris, tp: g.tp, sl: g.sl,
                                    birak: g.iz?.decP, isaret: flag, baslangic: g.baslangic)
            } else if let d = t.dolumlar.first, let f = Double(d.fiyat) {
                c.append(R.seviyeCizgisi(.giris, f))
            } else if let f = flag {
                c = R.tpSlCizgileri(faz: "isaret", giris: nil, tp: nil, sl: nil, birak: nil, isaret: f, baslangic: nil)
            }
            return c.map(R.fiyatCizgisi)
        }
        if case .p12? = kip {
            // P12 tur öncesi: önizlemenin canlı fiyatı + planın TP/SL'si (sunucunun sayıları; seçim yok).
            guard let o = p12Onizleme else { return [] }
            if let f = o.canli?.fiyat { c.append(R.seviyeCizgisi(.giris, f)) }
            if let p = o.plan {
                c.append(R.seviyeCizgisi(.tp, p.tp))
                c.append(R.seviyeCizgisi(.sl, p.sl))
            }
            return c.map(R.fiyatCizgisi)
        }
        guard case .p01(let izgara)? = kip, let o = onizleme else { return [] }
        if let f = o.canli?.fiyat {
            c.append(R.seviyeCizgisi(.giris, f))
        }
        let adim = izgara.adim
        let tpKat = izgara.degerler[tpSira ?? izgara.varsayilan]
        let slKat = izgara.degerler[slSira ?? izgara.varsayilan]
        if let f = o.secenekler?.tp.first(where: { Self.ayniKat($0.kat, tpKat, adim: adim) })?.fiyat {
            c.append(R.seviyeCizgisi(.tp, f))
        }
        if let f = o.secenekler?.sl.first(where: { Self.ayniKat($0.kat, slKat, adim: adim) })?.fiyat {
            c.append(R.seviyeCizgisi(.sl, f))
        }
        return c.map(R.fiyatCizgisi)
    }

    // MARK: - P01 · TP/SL ATR seçimi

    @ViewBuilder
    private func p01Karti(_ izgara: Izgara) -> some View {
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                // Brif 547 · 1.1: sefer izi (sunucunun hedefTur'u kadar daire).
                turIziSatiri
                if let t = surenTur {
                    acikTurSatirlari(t)
                    if let b = p01Bileti { SKP01BiletCubugu(bilet: b) }
                } else {
                    katSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), renk: SKTrainRolSunum.renk(.tp),
                              izgara: izgara, sira: tpSira ?? izgara.varsayilan) { tpSira = $0 }
                    katSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), renk: SKTrainRolSunum.renk(.sl),
                              izgara: izgara, sira: slSira ?? izgara.varsayilan) { slSira = $0 }
                    onizlemeSatirlari(izgara)
                    if let b = p01Bileti { SKP01BiletCubugu(bilet: b) }
                }
                // Brif 547 · 1.5: tuş metni saf tablodan (START ROUND n · ROUND n OPEN · m:ss · CAMPAIGN DONE · OFFLINE/CONNECTING).
                // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
                hataSatiri
                SKP01Tusu(tus: p01Tus, mesgul: mesgul) {
                    Task { await p01Ac(izgara) }
                }
            }
        }
        p01KarakterSatiri
    }

    // MARK: - P01 · görsel çekirdek (Brif 547 · `SKP01Parcalari`)

    /// Sefer izi — ekranın TEK kurulumu (547 iniş D1: tek nabız); P01 ve P12 kartı bunu çağırır (kipler ayrık).
    @ViewBuilder
    private var turIziSatiri: some View {
        if !p01Izi.isEmpty {
            SKP01TurIzi(izler: p01Izi)
        }
    }

    /// 1.1 · kapanan turların sunucu netleri sırayla (yalnız KAPANDI; VOID izde yok) + süren tur.
    private var p01Izi: [SKP01Sunum.Iz] {
        guard let n = baglam.sefer.hedefTur else { return [] }
        let netler = baglam.sefer.turlar
            .filter { $0.kalip == .tpSlTur && $0.durum == .kapandi }
            .sorted { $0.sira < $1.sira }
            .compactMap(\.netP1x)
        return SKP01Sunum.turIzi(n: n, kapananNetler: netler, acikVar: surenTur != nil)
    }

    /// 1.6 · süren tur → `gorunurDurum` + canlı fiyat · tur öncesi → önizlemenin canlı fiyatı + seçili katın
    /// `secenekler`i (işaret yok) · yoksa son kapanan tur → `sonuc` + çıkış fiyatı.
    private var p01Bileti: SKP01Sunum.Bilet? {
        if let t = surenTur {
            let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum)
            return SKP01Sunum.bilet(giris: g?.giris, tp: g?.tp, sl: g?.sl, fiyat: g?.canli?.fiyat)
        }
        if baglam.sefer.durum == .acik, case .p01(let izgara)? = kip, let o = onizleme {
            let tpKat = izgara.degerler[tpSira ?? izgara.varsayilan]
            let slKat = izgara.degerler[slSira ?? izgara.varsayilan]
            return SKP01Sunum.bilet(giris: o.canli?.fiyat,
                                    tp: o.secenekler?.tp.first(where: { Self.ayniKat($0.kat, tpKat, adim: izgara.adim) })?.fiyat,
                                    sl: o.secenekler?.sl.first(where: { Self.ayniKat($0.kat, slKat, adim: izgara.adim) })?.fiyat,
                                    fiyat: nil)
        }
        guard let s = baglam.sefer.turlar.last(where: { $0.kalip == .tpSlTur && $0.durum == .kapandi })?.sonuc else { return nil }
        return SKP01Sunum.bilet(giris: s["entry"]?.sayi, tp: s["tp"]?.sayi, sl: s["sl"]?.sayi, fiyat: s["cikis"]?.sayi)
    }

    /// 1.5 · önizlemenin hâli → saf tablonun girdisi.
    private var p01Onizleme: SKP01Sunum.Onizleme {
        if let o = onizleme { return o.canli == nil || o.atr == nil ? .fiyatYok : .canli }
        return onizlemeHataHali
    }

    /// Cevap yokken hatanın hâli (P01 · P11 tek tablo): hiç cevap yok → bekleniyor · 429 ayrı · kalıcı · ulaşılamadı.
    private var onizlemeHataHali: SKP01Sunum.Onizleme {
        switch onizlemeHatasi {
        case nil: return .bekleniyor
        case .sinirli?: return .sinirli
        case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?, .istekReddi?: return .kalici
        default: return .ulasilamadi
        }
    }

    private var p01Tus: SKP01Sunum.Tus { tpSlTus(p01Onizleme) }

    /// P01 ve P11'in tek tuş kurucusu (aynı kalıp, aynı söz; saf tablo `SKP01Sunum.tus`).
    private func tpSlTus(_ onizleme: SKP01Sunum.Onizleme) -> SKP01Sunum.Tus {
        let t = surenTur
        return SKP01Sunum.tus(seferAcik: baglam.sefer.durum == .acik, bitenTur: baglam.sefer.bitenTur,
                              hedefTur: baglam.sefer.hedefTur, acikTur: t != nil,
                              girisMs: t.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.girisMs },
                              onizleme: onizleme)
    }

    /// 1.4 · büyük canlı fiyat (pilot `.big.ekran` :85): süren turda sunucunun `canli.fiyat`ı; tur yokken grafiğin son
    /// değer etiketiyle AYNI tik (KARAR 161 f · X287 · B113: pilotta tek `S.price`; önizleme 5 sn'de bir, etiket 0,25 sn'de
    /// bir okunuyordu, fark $0,01–$8,77). Canlı tik yokken (ilk tike dek / akış kesikken) önizlemenin `canli.fiyat`ı.
    /// GİRİŞ çizgisi ve önizlemenin öteki alanları sunucunun (hangi fiyatın giriş olduğuna sunucu karar verir).
    /// Taze fiyat yoksa «—» soluk (OFFLINE uydurma sayı yok).
    private var p01CanliFiyat: some View {
        let sunucu = surenTur.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.canli?.fiyat }
            ?? (surenTur == nil ? onizleme?.canli?.fiyat ?? p12Onizleme?.canli?.fiyat : nil)
        return SKTrainEtiketOkuyucu(sembol: grafikSembolu.map(SKTerminalBeslemeSaati.temizle), acik: surenTur == nil) { etiket in
            let f = SKTrainGrafikSunum.baslikFiyati(etiket: etiket, sunucu: sunucu)
            Text(verbatim: f.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—")
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(f == nil ? Color.rdlSoluk : Color.rdlMetin)
                .skTekSatir()
        }
    }

    /// Orkestra eki (543 K2) · pilot P01-T024:188-189 · :721-722: cümle gelmeden önce bekleyen `.karakter` satırı
    /// (KARAR 141 tek bileşen). Sefer açık ve sunucunun ara karnesinde cümle yokken; cümle gelince `SKKarne` çizer.
    @ViewBuilder
    private var p01KarakterSatiri: some View {
        if baglam.sefer.durum == .acik, (baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi.isEmpty ?? true,
           let n = baglam.sefer.hedefTur {
            let dil = AppLocale.paraDili
            SKKarakterSatiri(metin: AppLocale.t("sk.train.p01.karakter.bekliyor", SKSayi.sayi(Double(n), hane: 0, dil: dil))
                             + "\n" + AppLocale.t(n == 1 ? "sk.train.p01.karakter.sayacBir" : "sk.train.p01.karakter.sayac", SKSayi.sayi(Double(baglam.sefer.bitenTur), hane: 0, dil: dil),
                                                  SKSayi.sayi(Double(n), hane: 0, dil: dil)))
        }
    }

    /// TP ya da SL katı: − · değer · + (ızgaranın komşu değeri; uç değerde tuş kapalı).
    /// Etiket soluk (etiket rolü); TP/SL rengi değerde.
    private func katSatiri(etiket: String, renk: Color, izgara: Izgara, sira: Int, kilitli: Bool = false,
                           sec: @escaping (Int) -> Void) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            katTusu("minus", acik: sira > 0 && !mesgul && !kilitli) { sec(sira - 1) }
            Text(verbatim: Self.katMetni(izgara.degerler[sira]))
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(renk)
                .frame(minWidth: normalizeWidth(88))
                .skTekSatir()
            katTusu("plus", acik: sira < izgara.degerler.count - 1 && !mesgul && !kilitli) { sec(sira + 1) }
        }
    }

    private func katTusu(_ glif: String, acik: Bool, eylem: @escaping () -> Void) -> some View {
        // Blok 535-a d1: seçim tuşunun tek haptiği `selectionChange` — bileşenin basış haptiği kapalı (çift titreşim yok).
        SKAksiyonTusu(etiket: "", ikon: .yanda(glif), bicim: .tus(golge: 3), boy: .sabit(genislik: 44, yukseklik: 44), acik: acik,
                      basisHaptigi: false) {
            SFXManager.shared.haptic(.selectionChange)
            kararHatasi = nil
            eylem()
        }
    }

    /// Önizlemenin sunucu sayıları: stop · hedef (fiyat + net) · ATR. Plan yalnız
    /// cevabın katları seçimle aynıysa (−/+ sonrası sonraki tikte gelir).
    /// `canli`/`atr` null → tek OFFLINE satırı (uydurma sayı yok).
    @ViewBuilder
    private func onizlemeSatirlari(_ izgara: Izgara) -> some View {
        let dil = AppLocale.paraDili
        let adim = izgara.adim
        if let o = onizleme {
            if let p = o.plan {
                if Self.ayniKat(o.tpAtr, izgara.degerler[tpSira ?? izgara.varsayilan], adim: adim),
                   Self.ayniKat(o.slAtr, izgara.degerler[slSira ?? izgara.varsayilan], adim: adim) {
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),
                                         deger: SKSanalDolar.fiyat(p.sl, dil: dil) + " · " + Self.pnl(p.stopNetP1x, dil),
                                         degerRengi: SKTrainRolSunum.renk(.sl))
                        SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"),
                                         deger: SKSanalDolar.fiyat(p.tp, dil: dil) + " · " + Self.pnl(p.hedefNetP1x, dil),
                                         degerRengi: SKTrainRolSunum.renk(.tp))
                        // Blok 534-c · iki olası çıkışın ücreti (giriş + çıkış dolumu, sunucunun) + plan.
                        // X313 G27: tutar DEĞER sütununda (X261 S18 `SKUcretSatiri`), etikette yalnız «ÜCRET · <çıkış>».
                        SKKotasyonSatiri(etiket: SKUcretSatiri.etiket() + " · " + AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),
                                         deger: SKUcretSatiri.deger(p.ucretSlP1x), degerRengi: SKUcretSatiri.renk(p.ucretSlP1x))
                        SKKotasyonSatiri(etiket: SKUcretSatiri.etiket() + " · " + AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"),
                                         deger: SKUcretSatiri.deger(p.ucretTpP1x), degerRengi: SKUcretSatiri.renk(p.ucretTpP1x))
                        SKTrainPlanSatirlari(rrBrut: p.rrBrut, rrNet: p.rrNet,
                                             basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x))
                    }
                }
            } else {
                SKYuzeyDurumu(metin: SKTrainHatasi.fiyatYok.metin, renk: .rdlZarar)
            }
            if let a = o.atr, let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSayi.fark(a.deger, referans: o.canli?.fiyat ?? o.plan?.giris, dil: dil))
            }
        } else if let h = onizlemeHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: .rdlSoluk)
        }
    }

    private func p01Ac(_ izgara: Izgara) async {
        guard !mesgul else { return }
        mesgul = true
        let karar: [String: SKHamJSON] = [
            "tpAtr": .sayi(izgara.degerler[tpSira ?? izgara.varsayilan]),
            "slAtr": .sayi(izgara.degerler[slSira ?? izgara.varsayilan]),
        ]
        kararHatasi = await baglam.turAc(karar)
        mesgul = false
    }

    // MARK: - P11 · mum + stop seçimi (I-P11a iskeleti; önizleme S-P11-2 ile)

    /// Kare 2 + 3 (P11-PLAN §2): mum seçici (`IVLER`) · TP = 2R · stop satırı (`STOP_*`) · ÜCRET ÷ R + yük çubuğu · TP/SL
    /// gelirse NET · ücret · NET TP İÇİN STOP ≥ · «Aynı ücret, başka stop mesafeleri» · START. Sayıların hepsi önizlemeden
    /// (S-P11-2; KARAR 61), yoksa «—». Açık turda seçiciler kilitli, bilet donar (ara hâl 4). BREAK-EVEN MOVE çizilmez
    /// (orkestra Y1). Bekleme satırı ve tur defteri ÇİZİLMEZ (I-P11b, `SKP11Karnesi`).
    @ViewBuilder
    private func p11Karti(_ k: P11Kurulum) -> some View {
        let t = surenTur
        let kilitli = t != nil || mesgul
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                Self.p11MumSatiri(k.araliklar, secili: p11Secim?.iv ?? k.varsayilanIv, acik: !kilitli) {
                    p11Iv = $0
                    kararHatasi = nil
                }
                if let t {
                    Self.p11Bileti(t)
                } else {
                    katSatiri(etiket: AppLocale.t("sk.train.p11.stopMesafesi", value: "STOP DISTANCE"),
                              renk: SKTrainRolSunum.renk(.sl), izgara: k.stop, sira: p11StopSira ?? k.stop.varsayilan,
                              kilitli: kilitli) { p11StopSira = $0 }
                    Self.p11OnizlemeSatirlari(p11Gecerli, ham: p11Onizleme, hata: onizlemeHatasi)
                    p11VoidSatiri
                }
                Self.p11AyniUcret((surenTur == nil ? p11Gecerli : p11Onizleme)?.ayniUcret)
                hataSatiri
                SKP01Tusu(tus: p11Tus, mesgul: mesgul,
                          bekleniyorMetni: AppLocale.t("sk.train.p11.yukleniyor", value: "LOADING")) {
                    Task { await p11Ac(k) }
                }
            }
        }
    }

    /// Mum seçici satırı (kare 2): CANDLE · `IVLER` düğmeleri · TP = 2R. `static` → 375 pt ölçümü aynı bileşeni çizer.
    static func p11MumSatiri(_ araliklar: [String], secili: String, acik: Bool, sec: @escaping (String) -> Void) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: AppLocale.t("sk.train.p11.mum", value: "CANDLE"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            SKSegmentSecici(ogeler: araliklar.map { .init(deger: $0, ad: Self.p11MumAdi($0)) },
                            secili: secili, acik: acik, sec: sec)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text(verbatim: AppLocale.t("sk.train.p11.mum", value: "CANDLE")))
            Spacer(minLength: 0)
            Text(verbatim: AppLocale.t("sk.train.p11.tp2r", value: "TP = 2R"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    /// Önizlemenin seçimle aynı olanı (mum + stop; cevap gelene dek eski seçimin sayısı çizilmez).
    private var p11Gecerli: SKTrainP11OnizlemeDTO? {
        guard let o = p11Onizleme, let s = p11Secim, o.iv == s.iv,
              case .p11(let k)? = kip, Self.ayniKat(o.slAtr, s.slAtr, adim: k.stop.adim) else { return nil }
        return o
    }

    /// Tur öncesi satırlar (ara hâl 1–3): plan varsa sayılar, yoksa «—»; canlı fiyat yoksa tek OFFLINE satırı.
    /// `o` = seçimle aynı önizleme (`p11Gecerli`), `ham` = son cevap; `static` → 375 pt ölçümü (`SKP11GenislikOlcumu`)
    /// aynı bileşeni fikstürle çizer.
    @ViewBuilder
    static func p11OnizlemeSatirlari(_ o: SKTrainP11OnizlemeDTO?, ham: SKTrainP11OnizlemeDTO?, hata: SKTrainHatasi?) -> some View {
        let dil = AppLocale.paraDili
        let p = o?.plan
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            p11UcretR(p?.ucretOrani)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.tpGelirse", value: "IF TP HITS · NET"),
                             deger: p.map { SKSanalDolar.fiyat($0.tp, dil: dil) + " · " + Self.pnl($0.hedefNetP1x, dil) } ?? "—",
                             degerRengi: p.map { SKTrainPara.renk($0.hedefNetP1x) } ?? .rdlSoluk)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.slGelirse", value: "IF SL HITS · NET"),
                             deger: p.map { SKSanalDolar.fiyat($0.sl, dil: dil) + " · " + Self.pnl($0.stopNetP1x, dil) } ?? "—",
                             degerRengi: p.map { SKTrainPara.renk($0.stopNetP1x) } ?? .rdlSoluk)
            if let p {
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(p.ucretSlP1x), degerRengi: SKUcretSatiri.renk(p.ucretSlP1x))
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.esik", value: "NET TP NEEDS STOP ≥"),
                             deger: o?.esik.map { e in
                                 // Eşik bir FİYAT değil, stop MESAFESİ ($ tutarı): pilot «$80,57» — 2 hane para biçimi.
                                 SKSanalDolar.metin(e.d, dil: dil) + (e.x.map { " · " + Self.katMetni($0) } ?? "")
                             } ?? "—")
        }
        if let o = ham, o.canli == nil {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p11.cevrimdisi", value: "OFFLINE: no live price, START waits."), renk: .rdlZarar)
        } else if ham == nil, let h = hata {
            SKYuzeyDurumu(metin: h.metin, renk: .rdlSoluk)
        }
    }

    /// ÜCRET ÷ R değeri + R'nin ücrete giden payı çubuğu (TP rolü, pilot D5). Genişlik sunucunun oranıdır (gösterim).
    @ViewBuilder
    static func p11UcretR(_ oran: Double?) -> some View {
        SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.ucretR", value: "FEE ÷ R"),
                         deger: oran.map { Self.oranMetni($0) } ?? "—", degerRengi: SKTrainRolSunum.renk(.tp))
        SKOlcekCubugu(oran: oran, rol: .amber, boyut: .orta)
    }

    /// Tur bileti (kare 3): sunucunun `gorunurDurum`u + kararı (`kararGorunur {iv, slAtr}`); bilet donar. BREAK-EVEN yok (Y1).
    @ViewBuilder
    static func p11Bileti(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p11.bilet", value: "Round ticket"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.mumStop", value: "CANDLE · STOP"),
                             deger: [g?.iv.map(Self.p11MumAdi), t.karar["slAtr"]?.sayi.map(Self.katMetni)]
                                 .map { $0 ?? "—" }.joined(separator: " · "))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.girisLong", value: "ENTRY · LONG"),
                             deger: g?.giris.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—", degerRengi: SKTrainRolSunum.renk(.giris))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.karAl", value: "TAKE PROFIT · 2R"),
                             deger: g?.tp.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—", degerRengi: SKTrainRolSunum.renk(.tp))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.zararDurdur", value: "STOP LOSS"),
                             deger: g?.sl.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—", degerRengi: SKTrainRolSunum.renk(.sl))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.buyukluk", value: "SIZE"), deger: t.dolumlar.first?.adetMetni ?? "—")
            p11UcretR(g?.ucretOrani)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.odulTp", value: "REWARD AT TP · NET"),
                             deger: g?.plan.map { Self.pnl($0.hedefNetP1x, dil) } ?? "—",
                             degerRengi: g?.plan.map { SKTrainPara.renk($0.hedefNetP1x) } ?? .rdlSoluk)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.riskSl", value: "RISK AT SL · NET"),
                             deger: g?.plan.map { Self.pnl($0.stopNetP1x, dil) } ?? "—",
                             degerRengi: g?.plan.map { SKTrainPara.renk($0.stopNetP1x) } ?? .rdlSoluk)
            if let d = t.dolumlar.first {
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(d.ucretP1x), degerRengi: SKUcretSatiri.renk(d.ucretP1x))
            }
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p11.kilitli"),
                          renk: .rdlSoluk)
            if let g { tpSlCanliSonuc(g, sembol: t.sembol) }
        }
    }

    /// «Aynı ücret, başka stop mesafeleri» (kare 2–3): `AYNI_UCRET` satırları sunucudan; yoksa başlık + «—» (pilot D-F).
    @ViewBuilder
    static func p11AyniUcret(_ satirlar: [SKTrainP11OnizlemeDTO.AyniUcret]?) -> some View {
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p11.ayniUcret", value: "Same fee, other stops"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    ForEach(Array([AppLocale.t("sk.train.p11.mum", value: "CANDLE"), AppLocale.t("sk.train.p11.sutun.stop", value: "STOP"),
                                   AppLocale.t("sk.train.p11.ucretRKisa", value: "F÷R"), AppLocale.t("sk.train.p11.sutun.tpNet", value: "TP · NET")]
                                    .enumerated()), id: \.offset) { i, b in
                        Text(verbatim: b).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir().p11AyniUcretSutunu(i)
                    }
                }
                if let satirlar {
                    ForEach(Array(satirlar.enumerated()), id: \.offset) { _, a in
                        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                            Text(verbatim: Self.p11MumAdi(a.iv) + " · " + Self.katMetni(a.slAtr)).skTekSatir().p11AyniUcretSutunu(0)
                            Text(verbatim: SKSayi.yuzdeIsaretsiz(a.stopYuzde, dil: dil, hane: 2)).skTekSatir().p11AyniUcretSutunu(1)
                            Text(verbatim: Self.oranMetni(a.ucretOrani)).foregroundStyle(SKTrainRolSunum.renk(.tp)).skTekSatir().p11AyniUcretSutunu(2)
                            Text(verbatim: Self.pnl(a.hedefNetP1x, dil)).foregroundStyle(SKTrainPara.renk(a.hedefNetP1x)).skTekSatir().p11AyniUcretSutunu(3)
                        }
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        // Satır tek VoiceOver öğesi (defter `SKP11DefterSatiri` emsali).
                        .accessibilityElement(children: .combine)
                    }
                } else {
                    Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                }
            }
        }
    }

    /// Ara hâl 6: son biten P11 turu VOID ise tek satır (Onay 128 baytı); defter dipnotu I-P11b'nin.
    @ViewBuilder
    private var p11VoidSatiri: some View {
        if let son = baglam.sefer.turlar.filter({ $0.kalip == .tpSlTur && $0.durum.bittiMi }).max(by: { $0.sira < $1.sira }),
           son.durum == .void {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p11.turVoid", SKSayi.sayi(Double(son.sira), hane: 0, dil: AppLocale.paraDili)),
                          renk: .rdlSoluk)
        }
    }

    /// P11'in şu anki seçimi: süren turda turun kararı (`kararGorunur {iv, slAtr}`), yoksa oyuncunun seçimi → sabitlerin varsayılanı.
    private var p11Secim: (iv: String, slAtr: Double)? {
        guard case .p11(let k)? = kip else { return nil }
        if let t = surenTur, let sl = t.karar["slAtr"]?.sayi {
            return (SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iv ?? k.varsayilanIv, sl)
        }
        return (p11Iv ?? k.varsayilanIv, k.stop.degerler[p11StopSira ?? k.stop.varsayilan])
    }

    /// Önizleme sorulabilir mi: P11 · sefer açık · ekranda · önde (açık turda da: «aynı ücret» tablosu canlı, bilet donuk).
    private var p11OnizlemeEtkin: Bool {
        guard case .p11? = kip, baglam.sefer.durum == .acik else { return false }
        return gorunur && onde
    }

    /// P01 ritmi aynen (5 sn; 429 tek satır; hata seyrelir; kalıcı hatada biter). Mum ya da stop değişince görev yeniden
    /// kurulur → hemen bir istek (P11-PLAN §3 ders 8).
    private func p11OnizlemeDongusu() async {
        var deneme = 0
        while !Task.isCancelled, p11OnizlemeEtkin, let s = p11Secim {
            guard SKTrainServisi.istenebilir else {
                p11Onizleme = nil
                onizlemeHatasi = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
                return
            }
            do {
                let o = try await SKTrainServisi.ortak.p11Onizleme(seferId: baglam.sefer.id, iv: s.iv, slAtr: s.slAtr)
                if Task.isCancelled { return }
                p11Onizleme = o
                onizlemeHatasi = nil
                deneme = 0
            } catch {
                if Task.isCancelled { return }
                let h = SKTrainHatasi.sinifla(error)
                onizlemeHatasi = h
                switch h {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali:
                    p11Onizleme = nil
                    return
                // 429 (20/dk): son cevap ekranda kalır (sayılar aynı turun), sıradaki tikte bir kez.
                case .sinirli: deneme = 0
                default:
                    p11Onizleme = nil
                    deneme += 1
                }
            }
            let bekle = deneme == 0 ? Self.onizlemeAraligi : max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    /// Önizlemenin hâli → P01 tuş tablosunun girdisi: canlı yok → OFFLINE (ara hâl 3) · ATR yok → LOADING (ara hâl 2).
    private var p11OnizlemeHali: SKP01Sunum.Onizleme {
        if let o = p11Gecerli { return o.canli == nil ? .fiyatYok : (o.atr == nil || o.plan == nil ? .bekleniyor : .canli) }
        if p11Onizleme?.canli == nil, p11Onizleme != nil { return .fiyatYok }
        return onizlemeHataHali
    }

    /// P01 tuş tablosu aynen (aynı kalıp, aynı söz); START yalnız seçimle aynı, planı dolu önizlemede açık.
    private var p11Tus: SKP01Sunum.Tus { tpSlTus(p11OnizlemeHali) }

    private func p11Ac(_ k: P11Kurulum) async {
        guard !mesgul, surenTur == nil, let s = p11Secim else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(SKTrainP11Istek.turKarari(iv: s.iv, slAtr: s.slAtr))
        mesgul = false
    }

    // MARK: - P12 · elle kapatma (I-P12a · kare 2–3)

    /// d1 E4 · `.p12` = `SL_ATR > 0 ∧ TP_KAT > 0 ∧ ELLE_KAPANIS == 1` ve öteki kiplerin AYIRT EDİCİ adlarından hiçbiri yok
    /// (`TP_KAT` ortak, listeye girmez). P01/P11/P05 dalları bu koşula dokunmaz; sıra p01 → p11 → p12 → p05 → nil.
    static let p12YasakAdlar = ["TP_SL_MIN", "TP_SL_MAX", "TP_SL_ADIM", "TP_SL_VARSAYILAN", "FLAG_MS",
                                "STOP_MIN", "STOP_MAX", "STOP_ADIM", "STOP_VARSAYILAN", "IVLER"]

    static func p12Kipi(_ s: [String: SKTrainDersSabitiDTO]) -> Bool {
        guard let sl = s["SL_ATR"]?.deger.sayi, sl > 0, let tp = s["TP_KAT"]?.deger.sayi, tp > 0,
              s["ELLE_KAPANIS"]?.deger.sayi == 1 else { return false }
        return !p12YasakAdlar.contains { s[$0] != nil }
    }

    /// Kare 2 + 3 (P12-PLAN §2): sefer izi · tur öncesi TP/SL kartı (önizleme) ya da açık turun bileti + CANLI SONUÇ ·
    /// son tur satırı · START · ŞİMDİ KAPAT / TUT · «Son tur, sonrası». Defter ve ayna ÇİZİLMEZ (tek sahip I-P12b).
    @ViewBuilder
    private var p12Karti: some View {
        let t = surenTur
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: p12Rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                turIziSatiri
                if let t {
                    let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum)
                    p12AcikHalOkuyucu(t, g) { hal in
                        SKP12Bileti(gorunur: g, dolum: t.dolumlar.first, hal: hal)
                        hataSatiri
                        SKP01Tusu(tus: p12Tus, mesgul: mesgul) {}
                        SKP12KararCifti(acik: SKP12Sunum.ciftAcik(acikTur: true, hal: hal, mesgul: mesgul),
                                        kapat: { Task { await p12Kapat(t) } },
                                        tut: { SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi) })
                    }
                } else {
                    SKP12OnizlemeSatirlari(onizleme: p12Onizleme, fee: baglam.ders.sabitler["FEE"]?.deger.sayi,
                                           atrN: baglam.ders.sabitler["ATRN"]?.deger.sayi)
                    p12OnizlemeDurumu
                    p12SonucSatiri
                    hataSatiri
                    SKP01Tusu(tus: p12Tus, mesgul: mesgul,
                              bekleniyorMetni: AppLocale.t("sk.train.p12.yukleniyor", value: "LOADING")) {
                        Task { await p12Ac() }
                    }
                }
            }
        }
        SKYuzeyKarti {
            SKP12SonTurKarti(son: p12SonTur)
        }
    }

    /// Açık turun hâli: sunucunun canlısı varsa doğrudan; yoksa istemcinin beslemesi ayırır (P11 d2 Koşul 2 — ara hâl 5 / 3).
    @ViewBuilder
    private func p12AcikHalOkuyucu<I: View>(_ t: SKTrainTurDTO, _ g: SKTrainTpSlGorunurDurumu?,
                                           @ViewBuilder _ icerik: @escaping (SKP12Sunum.AcikHal) -> I) -> some View {
        if g?.canli != nil || p12OfflineCevap {
            icerik(SKP12Sunum.acikHal(kapatIstegiMs: g?.kapatIstegiMs, canliVar: g?.canli != nil, beslemeCanli: false,
                                      offlineCevap: p12OfflineCevap))
        } else {
            SKTerminalBeslemeOkuyucu(sembol: SKTerminalBeslemeSaati.temizle(t.sembol)) { d, _, _ in
                icerik(SKP12Sunum.acikHal(kapatIstegiMs: g?.kapatIstegiMs, canliVar: false, beslemeCanli: d == .canli,
                                          offlineCevap: false))
            }
        }
    }

    /// Rozet: açık tur AÇIK (veri) · istek gönderildi KAPANIYOR (amber; pilot yol satırı).
    private var p12Rozet: SKRozet? {
        guard baglam.sefer.durum == .acik, let t = surenTur else { return nil }
        return SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.kapatIstegiMs != nil
            ? SKRozet(metin: AppLocale.t("sk.train.p12.yol.kapaniyor", value: "CLOSING"), renk: .rdlAmber, nokta: true)
            : SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    /// Süren turun son canlı anı — değişince 409 MARKET_OFFLINE'ın ara hâl 3'ü kalkar (yeni taze fiyat geldi).
    private var p12CanliAni: Double? {
        surenTur.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.canli?.zamanMs }
    }

    /// Tur öncesi dürüst durum satırı: canlı yok → OFFLINE (ara hâl 3) · ATR yok → yükleniyor (ara hâl 2; tuş LOADING) ·
    /// plan var → «BAŞLAT turu canlı fiyattan açar.» · cevap yok → hata satırı (P01 tablosu).
    @ViewBuilder
    private var p12OnizlemeDurumu: some View {
        if let o = p12Onizleme {
            if o.canli == nil {
                SKYuzeyDurumu(metin: SKTrainHatasi.fiyatYok.metin, renk: .rdlZarar)
            } else if o.plan != nil {
                SKYuzeyDurumu(metin: AppLocale.t("sk.train.p12.baslatNotu", value: "START opens the round at the live price."))
            }
        } else if let h = onizlemeHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: .rdlSoluk)
        }
    }

    /// Son biten tur (pilot `son2` + kare 3 `tk = S.last`): VOID → Onay 128 baytı (ara hâl 7; sıra = kapanan + 1, VOID sıra
    /// harcamaz, pilot `i`) · KAPANDI → son turun bileti (`SKP12KapananBilet`: yol · TUTMA · NET · «… fiyatından kapandı»; pilotun
    /// `son2` satırının bütün alanları biletin içinde) · sefer doldu → «Defterin doldu…».
    @ViewBuilder
    private var p12SonucSatiri: some View {
        let biten = baglam.sefer.turlar.filter { $0.kalip == .tpSlTur && $0.durum.bittiMi }.sorted { $0.sira < $1.sira }
        let kapanan = biten.filter { $0.durum == .kapandi }
        if let son = biten.last, son.durum == .void {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p12.turVoid", SKP12Bicim.sira(kapanan.count + 1)), renk: .rdlVurgu)
        } else if let son = kapanan.last, let s = son.sonuc, let net = son.netP1x {
            SKP12KapananBilet(sonuc: s, netP1x: net, dolum: son.dolumlar.first)
        }
        if let h = baglam.sefer.hedefTur, baglam.sefer.bitenTur >= h {
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p12.defterDolu", value: "Your ledger is full. Read it before the next campaign."))
        }
    }

    /// «Son tur, sonrası»: karnenin `sonTur`u (son elle kapanan tur; I-P12b'nin karnesi tek kaynak) + o turun `sonuc.t1`i.
    private var p12SonTur: SKP12Sunum.SonTur {
        let k = (baglam.sefer.karne ?? baglam.sefer.araKarne)?["sonTur"]
        let t1 = baglam.sefer.turlar
            .filter { $0.kalip == .tpSlTur && $0.durum == .kapandi && $0.sonuc?["res"]?.metinDegeri == "HAND" }
            .max { $0.sira < $1.sira }?.sonuc?["t1"]?.sayi
        return SKP12Sunum.sonTur(i: k?["i"].sayi, res: k?["res"].metinDegeri, cikis: k?["cikis"].sayi, tp: k?["tp"].sayi,
                                 sl: k?["sl"].sayi, sonra: k?["sonra"].metinDegeri, sonraMs: k?["sonraMs"].sayi, t1Ms: t1)
    }

    /// Önizlemenin hâli → P01 tuş tablosu: canlı yok → OFFLINE (ara hâl 3) · ATR/plan yok → LOADING (ara hâl 2).
    private var p12OnizlemeHali: SKP01Sunum.Onizleme {
        if let o = p12Onizleme { return o.canli == nil ? .fiyatYok : (o.atr == nil || o.plan == nil ? .bekleniyor : .canli) }
        return onizlemeHataHali
    }

    private var p12Tus: SKP01Sunum.Tus { tpSlTus(p12OnizlemeHali) }

    /// Önizleme sorulabilir mi: P12 · süren tur yok · sefer açık · ekranda · önde (açık turda sayılar `gorunurDurum`dan).
    private var p12OnizlemeEtkin: Bool {
        guard case .p12? = kip, surenTur == nil, baglam.sefer.durum == .acik else { return false }
        return gorunur && onde
    }

    /// P01 ritmi aynen (5 sn; 429 tek satır; hata seyrelir; kalıcı hatada biter) — yeni ritim yok (§3 ders 8).
    private func p12OnizlemeDongusu() async {
        var deneme = 0
        while !Task.isCancelled, p12OnizlemeEtkin {
            guard SKTrainServisi.istenebilir else {
                p12Onizleme = nil
                onizlemeHatasi = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
                return
            }
            do {
                let o = try await SKTrainServisi.ortak.p12Onizleme(seferId: baglam.sefer.id)
                if Task.isCancelled { return }
                p12Onizleme = o
                onizlemeHatasi = nil
                deneme = 0
            } catch {
                if Task.isCancelled { return }
                let h = SKTrainHatasi.sinifla(error)
                onizlemeHatasi = h
                switch h {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali:
                    p12Onizleme = nil
                    return
                case .sinirli: deneme = 0
                default:
                    // Düşen önizlemenin eski fiyatı ekranda kalmaz (bayat çizgi yok).
                    p12Onizleme = nil
                    deneme += 1
                }
            }
            let bekle = deneme == 0 ? Self.onizlemeAraligi : max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    private func p12Ac() async {
        guard !mesgul, surenTur == nil else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(SKTrainP12Istek.turKarari)
        mesgul = false
    }

    /// ŞİMDİ KAPAT: tek dokunuşa tek istek (meşgulken çift kilitli). Cevap: kabul → ara hâl 6 (oynatıcı seferi yeniden okur) ·
    /// 409 ROUND_CLOSED → satır YOK, yenileme sinyali (d1 K10) · 409 MARKET_OFFLINE → ara hâl 3 · öteki → hata satırı.
    private func p12Kapat(_ t: SKTrainTurDTO) async {
        guard !mesgul else { return }
        mesgul = true
        let h = await baglam.kararVer(t.id, SKTrainP12Istek.kapatKarari)
        switch SKP12Sunum.kararCevabi(turKapali: h == .turKapali, fiyatYok: h == .fiyatYok, hataVar: h != nil) {
        case .kabul, .yenile: kararHatasi = nil
        case .cevrimdisi:
            kararHatasi = nil
            p12OfflineCevap = true
        case .hata: kararHatasi = h
        }
        mesgul = false
    }

    // MARK: - P05 · işaret penceresi

    /// Brif 546 · P05 kipinin durumu (saf tablo `SKP05Sunum`): faz · OFFLINE · rozet · kilitli tuş.
    private struct P05Hali {
        let faz: SKP05Sunum.Faz?
        let gorunur: SKTrainTpSlGorunurDurumu?
        let cevrimdisi: Bool
        let rozet: SKP05Sunum.Rozet
        let tus: SKP05Sunum.Tus?
    }

    private var p05Hali: P05Hali {
        let t = surenTur
        let g = t.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum) }
        // Eski sunucu fazı yazmıyorsa turun durumu söyler (BEKLIYOR = işaret penceresi).
        let faz: SKP05Sunum.Faz? = t.map { SKP05Sunum.faz(g?.faz) ?? ($0.durum == .bekliyor ? .isaret : .pozisyon) }
        let cd = SKP05Sunum.cevrimdisi(faz: faz, olcerVar: baglam.sefer.p05Olcer != nil, canliVar: g?.canli != nil)
        let acik = baglam.sefer.durum == .acik
        // I-P09c d1 (D2): tanınmayan yön «long» sayılmaz — işaretin yönüne düşer.
        let long = g.flatMap { $0.yon == .bilinmeyen ? nil : $0.yon == .long } ?? t.flatMap(isaret).map { ($0["dir"].sayi ?? 0) > 0 } ?? true
        return P05Hali(faz: faz, gorunur: g, cevrimdisi: cd,
                       rozet: SKP05Sunum.rozet(seferAcik: acik, faz: faz, cevrimdisi: cd, long: long, sembol: t?.sembol ?? ""),
                       tus: SKP05Sunum.tus(seferAcik: acik, faz: faz, cevrimdisi: cd, bitisMs: g?.bitisMs))
    }

    @ViewBuilder
    private var p05Karti: some View {
        let h = p05Hali
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: h.rozet.gorunum) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                if let t = surenTur, t.durum == .bekliyor, let i = isaret(t) {
                    isaretSatirlari(t, i, kilitli: h.cevrimdisi)
                } else if let t = surenTur {
                    acikTurSatirlari(t)
                } else {
                    bekliyorSatiri
                    SKP05Olcerleri(olcerler: olcerler, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler))
                }
                if let iz = canliIz(h.gorunur) {
                    SKP05Izi(iz: iz)
                }
                // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
                hataSatiri
                if let tus = h.tus, tus != .karar {
                    SKP05KilitliTus(tus: tus)
                }
            }
        }
        p05KarakterSatiri
        if let son = sonKapananP05 {
            SKP05Tekrar(tur: son, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler))
        } else if baglam.sefer.durum == .acik {
            SKP05TekrarBos()
        }
    }

    /// 5.1 · sunucunun ölçeri, dersin `SYMS` sırasıyla (null = OFFLINE, satırlar «—»).
    private var olcerler: [SKP05Sunum.Olcer] {
        let semboller: [String]
        if case .metin(let s) = baglam.ders.sabitler["SYMS"]?.deger ?? .yok {
            semboller = s.split(separator: ",").map { SKTerminalBeslemeSaati.temizle(String($0)) }
        } else {
            semboller = (baglam.sefer.p05Olcer ?? []).map { SKTerminalBeslemeSaati.temizle($0.sembol) }
        }
        return SKP05Sunum.olcerler(semboller: semboller, satirlar: baglam.sefer.p05Olcer?.map {
            (sembol: SKTerminalBeslemeSaati.temizle($0.sembol), hareketAtr: $0.hareketAtr, oran: $0.oran,
             esikteMi: $0.esikteMi, ust: $0.ust)
        })
    }

    /// 5.4 · süren turun izi: sunucunun `iz` noktaları + canlı fiyat; ATR etiketleri `simdiGirersen`den.
    private func canliIz(_ g: SKTrainTpSlGorunurDurumu?) -> SKP05Sunum.Iz? {
        // I-P09c d1 (D2): tanınmayan yönde iz çizilmez (yön tahmin edilmez).
        guard let g, let iz = g.iz, g.yon != .bilinmeyen else { return nil }
        return SKP05Sunum.canliIz(long: g.yon == .long, origin: iz.origin, flagP: iz.flagP, simdi: g.canli?.fiyat,
                                  decP: iz.decP, enIyiP: iz.enIyiP, isaretteAtr: g.canli?.simdiGirersen?.stopIsaretteAtr,
                                  simdiAtr: g.canli?.simdiGirersen?.stopATR)
    }

    /// 5.3 · süren P05 turunda işaret ve karar anları (`SKP05Parcalari` › `SKTrainDikeyi.p05`); P01'de yok.
    private var p05Dikeyleri: [SKTrainDikeyi] {
        guard case .p05? = kip, let t = surenTur else { return [] }
        return SKTrainDikeyi.p05(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iz,
                                 aralikSn: SKTrainGrafikSunum.aralik(baglam.ders.sabitler).flatMap(SKTrainGrafikSunum.aralikSaniye))
    }

    /// 5.7 · K4: son kapanan P05 turu (tekrar + statik iz).
    private var sonKapananP05: SKTrainTurDTO? {
        baglam.sefer.turlar.last {
            $0.kalip == .tpSlTur && $0.durum.bittiMi && $0.sonuc?["ders"]?.metinDegeri == "P05"
                && $0.sonuc?["originT"]?.sayi != nil && $0.sonuc?["exitT"]?.sayi != nil
        }
    }

    /// Orkestra eki (543 K2) · pilot P05-T030:693: cümle gelmeden önce bekleyen `.karakter` satırı (KARAR 141
    /// tek bileşen). Sefer açık ve sunucunun ara karnesinde cümle yokken; cümle gelince `SKKarne` çizer.
    @ViewBuilder
    private var p05KarakterSatiri: some View {
        if baglam.sefer.durum == .acik, ((baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi ?? []).isEmpty,
           let n = baglam.ders.sabitler["NEED"]?.deger.sayi {
            SKKarakterSatiri(metin: AppLocale.t(n == 1 ? "sk.train.p05.karakter.bekliyorBir" : "sk.train.p05.karakter.bekliyor",
                                                SKSayi.sayi(n, hane: 0, dil: AppLocale.paraDili)))
        }
    }

    private func isaretSatirlari(_ t: SKTrainTurDTO, _ i: SKHamJSON, kilitli: Bool) -> some View {
        let long = (i["dir"].sayi ?? 0) > 0
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(long: long)
                Text(verbatim: SKDefterSunum.kisaAd(t.sembol))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                if let bitis = Self.an(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.pencereBitisMs) {
                    Text(AppLocale.t("sk.train.p02.kesme", value: "ENTRY LIMIT"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: an.date))
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))
                            .skTekSatir()
                            .accessibilityLabel(SKM3Bicim.kalanSesli(bitis, simdi: an.date))   // X347: VoiceOver kısaltmasız süre
                    }
                }
            }
            if let f = i["flagP"].sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.kapanis", value: "SIGNAL CLOSE"),
                                 deger: SKSanalDolar.fiyat(f, dil: dil))
            }
            if let olcu = i["atr"].sayi, let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSayi.fark(olcu, referans: i["flagP"].sayi, dil: dil))
            }
            // Blok 534-c · şimdi girersen (sunucunun ölçüsü); taze fiyat yoksa OFFLINE.
            if let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum), g.canli == nil || g.canli?.simdiGirersen != nil {
                SKTrainGirisGecikmesiSatirlari(simdi: g.canli?.simdiGirersen)
            }
            // Brif 546 · 5.6: taze fiyat yoksa karar tuşları yerine kilitli «OFFLINE · PAUSED» (pilot `kilitHTML`).
            if !kilitli {
            HStack(spacing: normalizeWidth(8)) {
                SKAksiyonTusu(etiket: long ? AppLocale.t("sk.m3.piyasa.bilet.longAc", value: "OPEN LONG")
                                           : AppLocale.t("sk.m3.piyasa.bilet.shortAc", value: "OPEN SHORT"),
                              ikon: .yanda(long ? "arrow.up" : "arrow.down"), renk: long ? .rdlVeri : .rdlZarar,
                              bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                    Task { await p05Karar(t, Self.gir) }
                }
                SKAksiyonTusu(etiket: AppLocale.t("common.skip", value: "Skip").buyukHarf(.dil),
                              renk: .rdlSoluk, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                    Task { await p05Karar(t, Self.birak) }
                }
            }
            }
        }
    }

    private func p05Karar(_ t: SKTrainTurDTO, _ secim: String) async {
        guard !mesgul else { return }
        mesgul = true
        kararHatasi = await baglam.kararVer(t.id, ["secim": .metin(secim)])
        mesgul = false
    }

    /// İşaret yokken: sıradaki 15m kapanışa kalan (sunucunun mum takvimi).
    private var bekliyorSatiri: some View {
        HStack(spacing: normalizeWidth(8)) {
            SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"))
            Spacer(minLength: 0)
            if let siradaki = SKM3Istemci.an(baglam.sefer.siradakiTur) {
                SKSayacTakvimi(CountdownSchedule(deadline: siradaki)) { an in
                    Text(verbatim: SKM3Bicim.kalan(siradaki, simdi: an.date))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: siradaki.timeIntervalSince(an.date)))
                        .skTekSatir()
                        .accessibilityLabel(SKM3Bicim.kalanSesli(siradaki, simdi: an.date))   // X347: VoiceOver kısaltmasız süre
                }
            }
        }
    }

    // MARK: - Ortak: açık tur

    /// Açık tur: yön · sembol · seçilen katlar (`karar`) · giriş dolumu
    /// (fiyat · adet · ücret) — hepsi sunucunun yazdığı sayı.
    private func acikTurSatirlari(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let long = isaret(t).map { ($0["dir"].sayi ?? 0) > 0 } ?? true
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(long: long)
                Text(verbatim: SKDefterSunum.kisaAd(t.sembol))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                // P05 pozisyon/bırak: süre sonu sunucunun `bitisMs`i (P01'de null → yok).
                if let bitis = Self.an(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.bitisMs) {
                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: an.date))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))
                            .skTekSatir()
                            .accessibilityLabel(SKM3Bicim.kalanSesli(bitis, simdi: an.date))   // X347: VoiceOver kısaltmasız süre
                    }
                }
            }
            if let k = t.karar["tpAtr"]?.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), deger: Self.katMetni(k),
                                 degerRengi: SKTrainRolSunum.renk(.tp))
            }
            if let k = t.karar["slAtr"]?.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), deger: Self.katMetni(k),
                                 degerRengi: SKTrainRolSunum.renk(.sl))
            }
            if let olcu = (t.karar["atr"]?.sayi ?? isaret(t)?["atr"].sayi),
               let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSayi.fark(olcu, referans: t.dolumlar.first.flatMap { Double($0.fiyat) } ?? isaret(t)?["flagP"].sayi, dil: dil))
            }
            if let giris = t.dolumlar.first {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                                 deger: Double(giris.fiyat).map { SKSanalDolar.fiyat($0, dil: dil) } ?? giris.fiyat,
                                 degerRengi: SKTrainRolSunum.renk(.giris))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: giris.adetMetni)
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(giris.ucretP1x), degerRengi: SKUcretSatiri.renk(giris.ucretP1x))
            }
            // Blok 534-c · kilitli plan + son taze fiyatla CANLI SONUÇ (taze fiyat yoksa OFFLINE).
            if let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum) {
                if let p = g.plan {
                    SKTrainPlanSatirlari(rrBrut: p.rrBrut, rrNet: p.rrNet, basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x))
                }
                if g.ders == "P05" {
                    if g.canli == nil || g.canli?.acik != nil {
                        SKTrainCanliSonucSatirlari(acik: g.canli?.acik)
                    }
                } else {
                    Self.tpSlCanliSonuc(g, sembol: t.sembol)
                }
                // Blok 534-d1 · D2: bırakınca karar fiyatından lehte hareket, ATR katı (Server `canli.birakSonrasiAtr`,
                // pilot P05-T030:652 «AFTER YOU LET GO»); grafikteki BIRAK çizgisinin sözü. Taze fiyat yoksa üstte OFFLINE.
                if g.faz == "birak", let a = g.canli?.birakSonrasiAtr {
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.birakSonrasi", value: "AFTER YOU LET GO"),
                                     deger: SKSayi.carpan(a, dil: dil, hane: 2...2) + " ATR", degerRengi: skParaYonRengi(a))
                }
            }
        }
    }

    /// Açık turun CANLI SONUÇ'u (P01 · P11; P11-PLAN §6 Koşul 2 «bir rol bir söz»): sunucunun `canli`sı varsa K/Z; yoksa
    /// sinyal istemcinin kendi beslemesi (`SKTerminalBesleme.durum`, P02/P07 rozetinin okuduğu): besleme canlı → ara hâl 5
    /// «Kaçan işlemler kayıttan okunuyor.» (sayısız); besleme canlı değil → OFFLINE + «tur bekler» (ara hâl 3).
    @ViewBuilder
    static func tpSlCanliSonuc(_ g: SKTrainTpSlGorunurDurumu, sembol: String) -> some View {
        if g.canli != nil {
            if g.canli?.acik != nil { SKTrainCanliSonucSatirlari(acik: g.canli?.acik) }
        } else {
            SKTerminalBeslemeOkuyucu(sembol: SKTerminalBeslemeSaati.temizle(sembol)) { d, _, _ in
                if d == .canli {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.train.p11.kayitOkunuyor", value: "Missed trades are being read from the record."),
                                  renk: .rdlSoluk)
                } else {
                    SKTrainCanliSonucSatirlari(acik: g.canli?.acik)
                    SKYuzeyDurumu(metin: AppLocale.t("sk.train.p11.turBekler", value: "No data. The round waits; missed trades are read when data returns."),
                                  renk: .rdlSoluk)
                }
            }
        }
    }

    // MARK: - Parçalar

    private var rozet: SKRozet? {
        guard baglam.sefer.durum == .acik, let t = surenTur else { return nil }
        return t.durum == .bekliyor
            ? SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlAmber, nokta: true)
            : SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    @ViewBuilder
    private var hataSatiri: some View {
        if let h = kararHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    private func yonRozeti(long: Bool) -> some View {
        SKRozet(metin: long ? AppLocale.t("sk.terminal.long", value: "LONG") : AppLocale.t("sk.terminal.short", value: "SHORT"),
                renk: long ? .rdlVeri : .rdlZarar, bicim: .dolgu)
    }

    /// P05 işareti — sunucunun kurduğu karar (`karar.isaret`).
    private func isaret(_ t: SKTrainTurDTO) -> SKHamJSON? {
        guard let i = t.karar["isaret"], case .nesne = i else { return nil }
        return i
    }

    /// Sunucunun ms anı → `Date` (birim çevirisi; toplama yok).
    private static func an(_ ms: Double?) -> Date? {
        ms.map { Date(timeIntervalSince1970: $0 / 1000) }
    }

    /// P05 karar değerleri (Server `P05OyuncuKarariSemasi`).
    private static let gir = "gir"
    private static let birak = "birak"

    // MARK: - Biçim (birim çevirisi; hesap yok)

    /// P11 mum düğmesinin adı — Server kataloğu `train:p11.mum.<iv>` (TR «1DK · 15DK», KARAR 58 d). Listenin kendisi
    /// sunucunun `IVLER`inden; adı katalogda olmayan aralık «—» (KARAR 149 güvenlik ağı, uydurma ad yok).
    static func p11MumAdi(_ iv: String) -> String {
        switch iv {
        case "1m": return AppLocale.t("sk.train.p11.mum.1m", value: "1M")
        case "15m": return AppLocale.t("sk.train.p11.mum.15m", value: "15M")
        default: return "—"
        }
    }

    /// Sunucunun 0…1 oranı → yüzde (0.42 → EN `42%` · TR `%42`); birim çevirisi, hesap değil (P08 `oran` emsali, bps yolu).
    private static func oranMetni(_ o: Double) -> String {
        SKSayi.bps(o * 10_000, dil: AppLocale.paraDili, hane: 0...0)
    }

    /// ATR katı — EN "1.25x ATR" · TR "1,25x ATR" (KARAR 62 kat biçimi).
    private static func katMetni(_ k: Double) -> String {
        SKSayi.carpan(k, dil: AppLocale.paraDili) + " ATR"
    }

    private static func pnl(_ sent: Int, _ dil: SKParaDili) -> String {
        SKSanalDolar.pnl(Double(sent) / 100, dil: dil)
    }

}

/// «Aynı ücret» tablosunun sütunu — pilot `.kar` `grid-template-columns: 1fr 52px 80px 72px`, sayı sütunları sağa dayalı
/// (`.r`); pilot gap 10/3 ritim alfabesine 8/2 (`kap_dili` K4). Sabit genişlik (defter `SKP11DefterSatiri` emsali): `Grid`'in deneme önerileri tek satır ölçerini
/// sahte «kesik»le doldurmaz, sütunlar satırdan satıra hizalı kalır.
private extension View {
    func p11AyniUcretSutunu(_ i: Int) -> some View {
        let w: CGFloat? = [nil, 52, 80, 72][i]
        let hiza: Alignment = i == 0 ? .leading : .trailing
        return frame(width: w.map(normalizeWidth), alignment: hiza)
            .frame(maxWidth: w == nil ? .infinity : nil, alignment: hiza)
    }
}

/// Önizleme görevinin kimliği: sefer değişince ya da kapı açılıp kapanınca yeniden kurulur.
private struct OnizlemeAnahtari: Equatable {
    let sefer: String
    let etkin: Bool
}

/// P11 önizleme görevinin kimliği: + mum ve stop (seçim değişince hemen bir istek, P11-PLAN §3 ders 8).
private struct P11OnizlemeAnahtari: Equatable {
    let sefer: String
    let etkin: Bool
    let iv: String?
    let slAtr: Double?
}

/// Ders sabitleri kalıbın iki kipinden birini söylemiyorsa: tek dürüst satır.
private struct SKTpSlKipYok: View {
    var body: some View {
        SKYuzeyDurumu(metin: "No lesson is open to play.", dilAnahtari: "sk.train.kok.kapali")
    }
}
