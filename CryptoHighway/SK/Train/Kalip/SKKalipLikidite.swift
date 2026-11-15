//
//  SKKalipLikidite.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `likidite` (P07)
//
//  P07-PLAN §3 I-P07a (Dalga 1) · pilot `P07-A017-likidite.html` kare 2 (tanıma turu). Pariteleri SUNUCU seçer:
//  oyuncu turu açar (`POST /sefer/:id/tur`, gövde `{}`), tur BEKLIYOR gelir. Sütun sırası YALNIZ
//  `gorunurDurum.sira` (karışık gösterim sırası; grup sırası cevabı sızdırır — `TurDto.sembol` okunmaz).
//  Merdivenler sunucunun önizlemesinden (S-P07 (b), `YENILEME_TUR_MS`'de bir, yalnız ekranda + öndeyken); istemci
//  defter toplamaz, ölçek seçmez (KARAR 61 · T1). Tahmin yalnız sunucunun `merdiven` basamaklarından; üç tahmin
//  girilmeden LOCK bekler; bir paritenin defteri yoksa LOCK bekler + sebep satırı (KARAR 97). LOCK →
//  `POST /tur/:id/karar {tahminler}`; tur ACIK olur, sayaç `dolumEnErkenMs`'e SUNUCU saatiyle sayar, 0'da sonuç
//  gelmediyse «READING THE BOOK…» (§4 S5). ACIK'ta `GET /sefer` 1 sn'de bir en çok `dolumYoklamaSiniri` kez
//  (oynatıcının `yenidenSor`u). KAPANDI → kare 3 (I-P07b, `SKKalipKarnesi`); VOID → tek satır + NEXT ROUND.
//  Önizleme S-P07'nin (ölçek + merdiven çizgisi sunucuda yerleşik); defteri gelmeyen parite OFFLINE (eski defter yok).
//

import SwiftUI

struct SKKalipLikidite: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .likidite
    let baglam: SKKalipBaglami

    @State private var tahminler: [String: Double] = [:]
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    @State private var onizleme: SKTrainLikiditeOnizlemeDTO?
    /// d2 B1: kilit isteğinin başladığı an (sunucu saati, ms); istek bitince `nil`. Sunucu kilidi + `KILIT_SN` + dolumu
    /// tek istekte yapar — ekran bu bekleyişi sayaçla gösterir, önizleme durur, defter silinmez.
    @State private var kilitAniMs: Double?
    /// d2 B4: önizlemenin defter durumu → oynatıcının üst canlı rozeti (`SKKalipCanliDurumu`); ilk cevaptan önce `nil`.
    @State private var defterDurumu: SKBeslemeDurumu?
    /// d1 Z3 (P01/P06 emsali): önizleme ve dolum yoklaması yalnız ekranda + öndeyken.
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active

    private struct OnizlemeAnahtari: Equatable {
        let tur: String
        let etkin: Bool
    }

    private struct DolumAnahtari: Equatable {
        let tur: String
        let etkin: Bool
        let hata: Bool
    }

    var body: some View {
        Group {
            if let k = SKLikiditeKurulumu(baglam.ders.sabitler) {
                icerik(k)
            } else {
                SKKalipIskeleti()
            }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .preference(key: SKKalipCanliDurumu.self, value: rozetDurumu)
    }

    /// KARAR 97 Ek 1 · X252: rozet EKRANDAKİ defterin hâlini söyler. Önizleme yalnız tahmin aşamasında akar
    /// (`YENILEME_TUR_MS`) → defterin kendi canlı / çevrimdışı hâli; ilk cevaptan önce «bağlanıyor». Kilit isteği
    /// başlayınca ve sonrasında (dolum bekleniyor) defter ekranda bilerek DONAR (d2 B1, silinmez) → «SON İŞLEM»
    /// (nabızsız), «CANLI» değil. Defter ekranda yoksa (tur başı · NEXT ROUND · VOID) kalıp söz söylemez: önceki turun
    /// «CANLI»sı taşınmaz, rozet beslemenin bağlantı hâlini okur (ekranda fiyat yok).
    private var rozetDurumu: SKBeslemeDurumu? {
        guard let t = baglam.tur, t.durum == .bekliyor || t.durum == .acik,
              let g = SKTrainLikiditeGorunurDurumu(t.gorunurDurum) else { return nil }
        if t.durum == .bekliyor && g.asama == .tahmin && kilitAniMs == nil { return defterDurumu ?? .baglaniyor }
        return defterDurumu == .canli && onizleme != nil ? .sonIslem : defterDurumu
    }

    @ViewBuilder
    private func icerik(_ k: SKLikiditeKurulumu) -> some View {
        if let t = baglam.tur, t.durum == .bekliyor || t.durum == .acik, let g = SKTrainLikiditeGorunurDurumu(t.gorunurDurum) {
            tanima(k, tur: t, g: g)
        } else {
            turBasi(k)
        }
    }

    // MARK: - Tur yok / bitti · PLAY ROUND · NEXT ROUND

    private func turBasi(_ k: SKLikiditeKurulumu) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            baslik(k)
            if let t = baglam.tur, t.durum == .void {
                SKYuzeyDurumu(metin: AppLocale.t("sk.train.p07.void", value: "OFFLINE at the fill · round not scored"),
                              renk: .rdlAmber)
            }
            if baglam.sefer.durum == .acik {
                // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
                if let h = kararHatasi {
                    SKYuzeyDurumu(metin: h.metin, renk: .rdlZarar)
                }
                SKPiyasaBirincilTus(metin: baglam.tur == nil ? AppLocale.t("sk.train.p07.oyna", value: "PLAY ROUND")
                                                             : AppLocale.t("sk.train.p07.sonraki", value: "NEXT ROUND"),
                                    acik: !mesgul, yukleniyor: mesgul) {
                    Task { await turAc() }
                }
            }
        }
    }

    private func baslik(_ k: SKLikiditeKurulumu) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: String(format: AppLocale.t("sk.train.p07.baslik", value: "Sell %@ in each"),
                                  SKSayi.sayi(k.tutar, hane: 0, dil: AppLocale.paraDili)))
                .rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
            Text(verbatim: AppLocale.t("sk.train.p07.alt", value: "Read the books. Guess the slippage."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
        }
    }

    // MARK: - Kare 2 · tanıma turu

    private func tanima(_ k: SKLikiditeKurulumu, tur: SKTrainTurDTO, g: SKTrainLikiditeGorunurDurumu) -> some View {
        let tahminAsamasi = tur.durum == .bekliyor && g.asama == .tahmin
        // Kilit sonrası tahminler SUNUCUNUN (`gorunurDurum.tahminler`); öncesi oyuncunun yerel seçimi.
        let gosterilen = tahminAsamasi ? tahminler : (g.tahminler ?? [:])
        let defterVar = Set((onizleme?.pariteler ?? []).filter { $0.defter != nil }.map(\.sembol))
        // X302: önizlemenin ilk cevabı gelene dek (ya da `onizlemeDongusu`nun bağlanma sınırı dolana dek) defter
        // «henüz gelmedi» — sütunlar ve sebep satırı BAĞLANIYOR der, OFFLINE değil (plan § 0.3 · KARAR 97).
        let baglaniyor = tahminAsamasi && onizleme == nil && defterDurumu == nil
        let bekleme = SKP07Saf.bekleme(sira: g.sira, tahminler: gosterilen, defterVar: defterVar, merdiven: g.merdiven,
                                       baglaniyor: baglaniyor)
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            baslik(k)
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                ForEach(g.sira, id: \.self) { s in
                    SKTahminSutunu(sembol: s, parite: onizleme?.pariteler.first { $0.sembol == s },
                                   olcek: onizleme?.olcek, merdiven: g.merdiven,
                                   tahmin: gosterilen[s], acik: tahminAsamasi && !mesgul, baglaniyor: baglaniyor) { b in
                        tahminler[s] = b
                        SKP07TahminHafizasi.yaz(tur: tur.id, tahminler)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            Text(verbatim: String(format: AppLocale.t("sk.train.p07.merdivenNotu", value: "Stair: bids below mid · dashed: %@"),
                                  SKSayi.sayi(k.tutar, hane: 0, dil: dil)))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            Text(verbatim: AppLocale.t("sk.train.p07.ipucu", value: "Tap a chart or use ▲▼ to set a guess."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
            if let h = kararHatasi {
                SKYuzeyDurumu(metin: h.metin, renk: .rdlZarar)
            }
            if tahminAsamasi && kilitAniMs == nil {
                SKPiyasaBirincilTus(metin: bekleme == .eksikTahmin
                                        ? AppLocale.plural("sk.train.p07.tahminGir", String(g.sira.count), g.sira.count)
                                        : AppLocale.t("sk.train.p07.kilitle", value: "LOCK & SELL"),
                                    acik: bekleme == nil && !mesgul,
                                    sebep: bekleme == .cevrimdisi
                                        ? AppLocale.t("sk.train.p07.cevrimdisi", value: "OFFLINE: no live book, LOCK & SELL waits.")
                                        : bekleme == .baglaniyor ? AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") : nil,
                                    yukleniyor: mesgul) {
                    Task { await kilitle(tur, g: g) }
                }
            } else {
                SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.p07.satiliyor", value: "SELLING…"), acik: false,
                                    sebep: nil, yukleniyor: true) {}
            }
        }
        .overlay {
            if let a = kilitAniMs {
                SKP07SayacOrtusu(hedefMs: SKP07Saf.yerelHedefMs(kilitAniMs: a, kilitSn: k.kilitSn))
            } else if !tahminAsamasi, let hedef = g.dolumEnErkenMs {
                SKP07SayacOrtusu(hedefMs: hedef)
            }
        }
        .task(id: OnizlemeAnahtari(tur: tur.id, etkin: tahminAsamasi && gorunur && onde && kilitAniMs == nil)) {
            await onizlemeDongusu(k, tur: tur, etkin: tahminAsamasi && gorunur && onde && kilitAniMs == nil)
        }
        .task(id: DolumAnahtari(tur: tur.id, etkin: !tahminAsamasi && gorunur && onde, hata: baglam.okumaHatasi != nil)) {
            await dolumYoklamasi(etkin: !tahminAsamasi && gorunur && onde && baglam.okumaHatasi == nil)
        }
        .onAppear {
            // d1 Z1: KAPANDI → NEXT ROUND'da görünüm yeniden doğar (`onChange` ateşlenmez) — önceki turun defteri
            // yeni turun OFFLINE kapısını açık saymasın.
            tahminler = SKP07TahminHafizasi.oku(tur: tur.id)
            onizleme = nil
            defterDurumu = nil  // X252: yeni turun defteri gelene dek eski turun hâli rozette kalmaz
        }
        .onChange(of: tur.id) { _, yeni in
            tahminler = SKP07TahminHafizasi.oku(tur: yeni)
            onizleme = nil
            defterDurumu = nil
            kararHatasi = nil
        }
    }

    // MARK: - Eylemler

    private func turAc() async {
        guard !mesgul else { return }
        mesgul = true
        kararHatasi = await baglam.turAc([:])
        mesgul = false
    }

    private func kilitle(_ tur: SKTrainTurDTO, g: SKTrainLikiditeGorunurDurumu) async {
        guard !mesgul, let govde = SKP07Saf.kilitGovdesi(sira: g.sira, tahminler: tahminler, merdiven: g.merdiven) else { return }
        mesgul = true
        kilitAniMs = SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000
        kararHatasi = await baglam.kararVer(tur.id, ["tahminler": .nesne(govde.mapValues { .sayi($0) })])
        kilitAniMs = nil
        mesgul = false
        if kararHatasi == nil { SKP07TahminHafizasi.sil(tur: tur.id) }
    }

    // MARK: - Ritimler

    /// Tahmin önizlemesi: `YENILEME_TUR_MS`'de bir; hata sürdükçe `IstekGeriCekilme` ile seyrelir (429 tek tik bekler);
    /// kalıcı hata (sefer kapalı · modül kapalı · hesap yok · önizleme yok) → biter. Kilitte durur (anahtar değişir).
    private func onizlemeDongusu(_ k: SKLikiditeKurulumu, tur: SKTrainTurDTO, etkin: Bool) async {
        guard etkin else { return }
        // X302: istek hiç atılamıyorsa defter BAĞLANIYOR'da asılı kalmaz — dürüstçe OFFLINE.
        guard baglam.sefer.durum == .acik, SKTrainServisi.istenebilir else {
            if defterDurumu == nil { defterDurumu = .cevrimdisi }
            return
        }
        // X302: ilk cevap PİYASALAR'ın bağlanma sınırı (`SKTerminalTazelik.baglanmaMs`) içinde gelmezse OFFLINE.
        let baglanmaSiniri = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(SKTerminalTazelik.baglanmaMs))
            if !Task.isCancelled, defterDurumu == nil { defterDurumu = .cevrimdisi }
        }
        defer { baglanmaSiniri.cancel() }
        var deneme = 0
        while !Task.isCancelled {
            do {
                let o = try await Self.onizlemeAl(seferId: baglam.sefer.id)
                if Task.isCancelled { return }
                onizleme = o
                defterDurumu = SKP07Saf.defterCanli(defterVar: Set(o.pariteler.filter { $0.defter != nil }.map(\.sembol)),
                                                    sira: o.pariteler.map(\.sembol)) ? .canli : .cevrimdisi
                deneme = 0
            } catch {
                if Task.isCancelled { return }
                let hata = SKTrainHatasi.sinifla(error)
                // d2 B1: 409 WINDOW_CLOSED = tur kilitlendi (satış sürüyor) — defter silinmez, OFFLINE denmez.
                if hata == .pencereKapali { return }
                onizleme = nil
                defterDurumu = .cevrimdisi
                switch hata {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                case .sinirli: deneme = 0
                default: deneme += 1
                }
            }
            let bekle = deneme == 0 ? k.yenilemeSn : max(k.yenilemeSn, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    /// S-P07 (b) önizlemesi: `GET /sefer/:id/onizleme` (sorgusuz). Tahmin aşaması değilse sunucu 409 WINDOW_CLOSED
    /// → döngü biter.
    private static func onizlemeAl(seferId: String) async throws -> SKTrainLikiditeOnizlemeDTO {
        try await SKTrainServisi.ortak.likiditeOnizleme(seferId: seferId)
    }

    /// Kilitten sonra dolum ≈ 3–5 sn: oynatıcıdan `GET /sefer` 1 sn'de bir, en çok `dolumYoklamaSiniri` kez; sonra
    /// oynatıcının kendi ritmi. Okuma hatası gelince durur (anahtar `hata`); ekrandan çıkınca/arka planda durur.
    private func dolumYoklamasi(etkin: Bool) async {
        guard etkin else { return }
        var n = 0
        while !Task.isCancelled, n < SKP07Saf.dolumYoklamaSiniri {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            n += 1
            baglam.yenidenSor()
        }
    }
}

/// Kilitten önce ekrandan çıkıp dönen oyuncunun tahminleri yerinde kalır (P07-PLAN canlı pencere C(3)); yalnız
/// bellekte, tur kimliğiyle; kilitte silinir.
@MainActor
enum SKP07TahminHafizasi {
    private static var turlar: [String: [String: Double]] = [:]

    static func oku(tur: String) -> [String: Double] { turlar[tur] ?? [:] }
    static func yaz(tur: String, _ t: [String: Double]) { turlar = [tur: t] }
    static func sil(tur: String) { turlar[tur] = nil }
}

/// Ders sabitlerinden okuma (hesap değil). Biri okunamazsa `nil` — uydurma yok.
struct SKLikiditeKurulumu: Equatable {
    /// `TUTAR` — her satışın VIRTUAL $ tutarı (kesik çizgi + başlık).
    let tutar: Double
    /// `YENILEME_TUR_MS` — tahmin önizlemesi aralığı (sn).
    let yenilemeSn: TimeInterval
    /// `KILIT_SN` — kilitten dolum defterine bekleme (d2 B1 sayacı; sunucu da bu sabitle bekler).
    let kilitSn: Double

    init?(_ sabitler: [String: SKTrainDersSabitiDTO]) {
        guard let t = sabitler["TUTAR"]?.deger.sayi, t > 0,
              let ms = sabitler["YENILEME_TUR_MS"]?.deger.sayi, ms > 0,
              let sn = sabitler["KILIT_SN"]?.deger.sayi, sn >= 0 else { return nil }
        tutar = t
        yenilemeSn = ms / 1_000
        kilitSn = sn
    }
}
