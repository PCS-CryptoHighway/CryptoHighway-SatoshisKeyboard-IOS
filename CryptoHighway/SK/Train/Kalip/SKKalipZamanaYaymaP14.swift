//
//  SKKalipZamanaYaymaP14.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` · P14 kipi «Valuation pace»
//
//  P14-PLAN §2 kare 2 · §3 I-P14a (K3: P14 kendi dosyasında; `SKKalipZamanaYayma` yalnız kipi dağıtır, P06 dalı
//  bayt bayt aynı). Segmentler ders sabitlerinden (`SEMBOLLER` · `TUTARLAR` · `ADIMLAR` · `ARALIKLAR` ·
//  `BASLANGICLAR`; varsayılan `CFG_*`); SEÇİM (DÜZ/HIZLI) varsayılansız, seçilmeden START kilitli (pilot :551).
//  Gösterge · düz adım tutarı · canlı fiyat · bitiş YALNIZ sunucunun önizlemesinden (S-P14-2a `p14Onizleme`, T1);
//  tur gövdesi tek kurucudan (`SKTrainP14Istek.turKarari`). Süren turun görünür durumu S-P14-2b ile gelir: o dek
//  kurulum kilitli + RUNNING (P06 sözleri). Kare 3 canlı sefer ve karne I-P14b.
//

import SwiftUI

struct SKKalipZamanaYaymaP14: View {
    let baglam: SKKalipBaglami
    let kurulum: SKP14Kurulumu

    @State private var sembol: String?
    @State private var tutar: Int?
    @State private var adim: Int?
    @State private var aralik: String?
    @State private var baslangic: String?
    @State private var secim: SKP14Plan?
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    @State private var onizleme: SKTrainP14OnizlemeDTO?
    /// Son önizleme isteği hata verdi (Server'a ulaşılamıyor / ret): kilit OFFLINE der, «gösterge yok» DEMEZ (denetim I-P14a E1).
    @State private var onizlemeHatali = false
    /// P06 d1 Z3 emsali: önizleme yalnız ekranda + öndeyken sorulur.
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active
    /// LEAVE CAMPAIGN çift dokunuş (P06 yolu, `SKKalipZamanaYayma.birakOnaySuresi`).
    @State private var birakOnay = false

    private struct OnizlemeAnahtari: Equatable {
        let sefer: String
        let plan: SKTrainP14OnizlemeDTO.Plan
        let etkin: Bool
    }

    var body: some View {
        // I-P14b kare 3: süren turun görünür durumu çözülürse canlı sefer; çözülemezse (eski Server) kilitli kurulum.
        if let t = baglam.tur, suruyor, let g = SKTrainP14GorunurDurumu(t.gorunurDurum.map { .nesne($0) }) {
            SKP14KosuYuzeyi(g: g, alimBolgesi: kurulum.alimBolgesi, ucretOrani: baglam.ders.sabitler["FEE"]?.deger.sayi,
                            okumaHatasi: baglam.okumaHatasi != nil, mesgul: mesgul, birakOnay: birakOnay,
                            kararHatasi: kararHatasi, birak: { Task { await birak(t) } })
        } else {
            kurulumGovdesi
        }
    }

    @ViewBuilder
    private var kurulumGovdesi: some View {
        let p = secilenPlan
        let o = onizleme.flatMap { $0.plan == p ? $0 : nil }
        SKTerminalBeslemeOkuyucu(sembol: p.sembol) { durum, _, _ in
            SKP14KurulumYuzeyi(kurulum: kurulum, plan: p, o: o, canli: onizleme?.canli ?? [:], onizlemeHatali: onizlemeHatali,
                               durum: durum, secim: secim,
                               suruyor: suruyor, mesgul: mesgul, kararHatasi: kararHatasi,
                               sec: { d in
                                   switch d {
                                   case .sembol(let x): sembol = x
                                   case .tutar(let x): tutar = x
                                   case .adim(let x): adim = x
                                   case .aralik(let x): aralik = x
                                   case .baslangic(let x): baslangic = x
                                   case .secim(let x): secim = x
                                   }
                               },
                               baslat: { Task { await baslat() } })
            .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, plan: p, etkin: onizlemeEtkin)) {
                await onizlemeDongusu()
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
    }

    // MARK: - Durum

    private var suruyor: Bool {
        guard let t = baglam.tur else { return false }
        return t.durum == .acik || t.durum == .bekliyor
    }

    private var secilenPlan: SKTrainP14OnizlemeDTO.Plan {
        let k = kurulum
        return .init(sembol: sembol ?? k.varsayilanSembol, tutar: tutar ?? k.varsayilanTutar, adim: adim ?? k.varsayilanAdim,
                     aralik: aralik ?? k.varsayilanAralik, baslangic: baslangic ?? k.baslangiclar.first ?? "")
    }

    // MARK: - Önizleme ve tur açma

    private var onizlemeEtkin: Bool {
        baglam.sefer.durum == .acik && !suruyor && gorunur && onde
    }

    /// P06 ritmi: seçim değişince 400 ms sonra, sonra 15 sn'de bir; hata sürdükçe `IstekGeriCekilme`; kalıcı hata → biter.
    private func onizlemeDongusu() async {
        guard onizlemeEtkin, SKTrainServisi.istenebilir else { return }
        try? await Task.sleep(for: SKKalipZamanaYayma.onizlemeErtelemesi)
        var deneme = 0
        while !Task.isCancelled, onizlemeEtkin {
            do {
                let o = try await SKTrainServisi.ortak.p14Onizleme(seferId: baglam.sefer.id, plan: secilenPlan)
                if Task.isCancelled { return }
                onizleme = o
                onizlemeHatali = false
                deneme = 0
            } catch {
                if Task.isCancelled { return }
                onizleme = nil
                onizlemeHatali = true
                switch SKTrainHatasi.sinifla(error) {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                case .sinirli: deneme = 0
                default: deneme += 1
                }
            }
            let bekle = deneme == 0 ? SKKalipZamanaYayma.onizlemeAraligi : max(SKKalipZamanaYayma.onizlemeAraligi,
                IstekGeriCekilme.gecikme(deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    /// Pilot `run-birak` (P06 yolu): ilk dokunuş onay ister; süre içinde ikincisi `{eylem:'birak'}` → sunucu VOID (`BIRAKILDI`).
    private func birak(_ tur: SKTrainTurDTO) async {
        guard !mesgul else { return }
        guard birakOnay else {
            birakOnay = true
            try? await Task.sleep(for: .seconds(SKKalipZamanaYayma.birakOnaySuresi))
            birakOnay = false
            return
        }
        mesgul = true
        birakOnay = false
        kararHatasi = await baglam.kararVer(tur.id, ["eylem": .metin("birak")])
        mesgul = false
    }

    /// Gövde tek kurucudan; 409 MARKET_OFFLINE `GOSTERGE_YOK` dahil her ret `kararHatasi` (sunucunun sözü).
    private func baslat() async {
        guard !mesgul, let secim else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(SKTrainP14Istek.turKarari(secilenPlan, secim: secim.rawValue))
        mesgul = false
    }
}

/// Kare 2'nin çizimi (durumsuz): değerler çağırandan (önizleme `o` = ŞİMDİKİ seçimle eşleşen cevap, `canli` = son cevabın
/// canlı fiyatları, `durum` = besleme). Ürün `SKKalipZamanaYaymaP14`ten, 375 pt ölçümü (`SKP14GenislikOlcumu`, DEBUG) Server
/// fikstürüyle aynı yüzeyi çizer — kare ürünün kendisidir.
struct SKP14KurulumYuzeyi: View {
    enum Secim {
        case sembol(String), tutar(Int), adim(Int), aralik(String), baslangic(String), secim(SKP14Plan)
    }

    let kurulum: SKP14Kurulumu
    let plan: SKTrainP14OnizlemeDTO.Plan
    let o: SKTrainP14OnizlemeDTO?
    let canli: [String: SKTrainP14OnizlemeDTO.Canli?]
    /// Son önizleme isteği hata verdi → OFFLINE (yükleniyor ile karışmaz).
    var onizlemeHatali = false
    let durum: SKBeslemeDurumu
    let secim: SKP14Plan?
    let suruyor: Bool
    let mesgul: Bool
    let kararHatasi: SKTrainHatasi?
    let sec: (Secim) -> Void
    let baslat: () -> Void

    var body: some View {
        let k = kurulum
        let p = plan
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack {
                Text(verbatim: AppLocale.t("sk.train.yayma.kur", value: "SET UP YOUR CAMPAIGN"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: suruyor ? AppLocale.t("sk.train.yayma.suruyor", value: "RUNNING")
                                       : "\(p.adim) × \(SKKalipZamanaYayma.aralikUzun(p.aralik, dil: dil))",
                        renk: suruyor ? .rdlVeri : .rdlSoluk)
            }
            alan(AppLocale.t("sk.train.yayma.coin", value: "COIN")) {
                SKSegmentSecici(ogeler: k.semboller.map { y in
                    .init(deger: y, ad: SKTerminalBeslemeSaati.temizle(y), alt: durum == .canli ? canliFiyat(y, dil: dil) : "—")
                }, secili: p.sembol, acik: !suruyor) { sec(.sembol($0)) }
            }
            SKP14GostergeSeridi(baslik: AppLocale.t("sk.train.p14.gosterge.baslik", value: "VALUATION GAUGE · DAILY CLOSES"),
                                gosterge: o?.gosterge, alimBolgesi: k.alimBolgesi, baslangic: p.baslangic)
            alan(AppLocale.t("sk.train.p14.nakit", value: "CASH · VIRTUAL $")) {
                SKSegmentSecici(ogeler: k.tutarlar.map { .init(deger: $0, ad: SKSanalDolar.metin(Double($0), dil: dil)) },
                                secili: p.tutar, acik: !suruyor) { sec(.tutar($0)) }
            }
            HStack(alignment: .top, spacing: normalizeWidth(12)) {
                alan(AppLocale.t("sk.train.p14.adim", value: "STEPS")) {
                    SKSegmentSecici(ogeler: k.adimlar.map { .init(deger: $0, ad: "\($0)") },
                                    secili: p.adim, acik: !suruyor) { sec(.adim($0)) }
                }
                alan(AppLocale.t("sk.train.yayma.aralik", value: "EVERY")) {
                    SKSegmentSecici(ogeler: k.araliklar.map { .init(deger: $0, ad: SKTrainZaman.aralik($0)) },
                                    secili: p.aralik, acik: !suruyor) { sec(.aralik($0)) }
                }
            }
            alan(AppLocale.t("sk.train.p14.baslangic", value: "PACED START")) {
                SKSegmentSecici(ogeler: k.baslangiclar.map { .init(deger: $0, ad: SKP14Plan.baslangicAdi($0)) },
                                secili: p.baslangic, acik: !suruyor) { sec(.baslangic($0)) }
            }
            ozet(o, dil: dil)
            alan(AppLocale.t("sk.train.yayma.secim", value: "YOUR PICK · BOTH STILL GO ON")) {
                SKSegmentSecici(ogeler: SKP14Plan.allCases.map { .init(deger: $0, ad: $0.ad) },
                                secili: secim, acik: !suruyor) { sec(.secim($0)) }
            }
            let sebep = kilitSebebi(durum, o: o)
            SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.yayma.baslat", value: "START BOTH PLANS"),
                                acik: sebep == nil && !mesgul, sebep: sebep, yukleniyor: mesgul) {
                baslat()
            }
            if sebep == nil {
                // Pilot :548-558 `kur-msg`: alım sürerken «Buying at the live price…»; ret satırı P14 sözüyle (alım yapılmadı).
                SKYuzeyDurumu(metin: mesgul ? AppLocale.t("sk.train.p14.kur.aliniyor", value: "Buying at the live price…")
                              : kararHatasi.map(Self.kararSatiri)
                              ?? AppLocale.t("sk.train.yayma.bilinmez", value: "Where the price goes next is unknown. Both start now."),
                              renk: kararHatasi == nil || mesgul ? .rdlSoluk : .rdlZarar)
            }
        }
    }

    /// Kilit sırası pilotla aynı (`P14-Y032` :548-551 · denetim I-P14a E1): süren sefer → OFFLINE (besleme yok · önizleme
    /// hata verdi · eşleşen önizlemede bu coinin canlı fiyatı yok) → önizleme henüz yok (ara hâl 1, yükleniyor: «—», gösterge
    /// sözü YOK) → gösterge yok (ara hâl 2: eşleşen önizleme geldi, `gosterge` null) → seçim. `nil` = açık.
    private func kilitSebebi(_ durum: SKBeslemeDurumu, o: SKTrainP14OnizlemeDTO?) -> String? {
        // I-P14b: pilot :548-549 P14 sözleri (S-P14-2d) — P06'nın «Both plans are running.» / «START waits.» değil.
        if suruyor { return AppLocale.t("sk.train.p14.kur.aktif", value: "A campaign is live. See the next screen.") }
        // X313 P14 (X302 emsali): besleme bağlanma süresi içindeyse BAĞLANIYOR; süre dolunca okuyucu `.cevrimdisi` → OFFLINE.
        if durum == .baglaniyor && !onizlemeHatali { return AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") }
        // KARAR 169 (#136): akış canlı, sembol sessiz ve önizleme sağlamsa «son işlem»; gerçek kopmada aşağıdaki OFFLINE.
        if durum == .sonIslem, SKTerminalTazelik.kilitSonIslem(durumSonIslem: true, veriTamam: !onizlemeHatali && !(o.map { ($0.canli[plan.sembol] ?? nil) == nil } ?? false)) {
            return AppLocale.t("sk.train.p14.kur.sonIslem", value: "LAST TRADE: waiting for a fresh price, START is locked.")
        }
        if durum != .canli || onizlemeHatali || (o.map { ($0.canli[plan.sembol] ?? nil) == nil } ?? false) {
            return AppLocale.t("sk.train.p14.kur.cevrimdisi", value: "OFFLINE: no live price, START is locked.")
        }
        guard let o else { return "—" }
        if o.gosterge == nil {
            return AppLocale.t("sk.train.p14.gostergeYok", value: "No gauge yet: daily closes have not arrived. START is locked.")
        }
        if secim == nil { return AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to.") }
        return nil
    }

    /// START reddinin satırı: canlı fiyat alınamadı / gösterge yok → pilot :559-560 «… Nothing was bought.»; öteki ret sunucunun sözü.
    static func kararSatiri(_ h: SKTrainHatasi) -> String {
        switch h {
        case .fiyatYok: return AppLocale.t("sk.train.p14.kur.alimYokCanli", value: "OFFLINE: could not get a live price. Nothing was bought.")
        case .gostergeYok: return AppLocale.t("sk.train.p14.kur.alimYokGosterge", value: "No gauge: daily closes missing. Nothing was bought.")
        default: return h.metin
        }
    }

    // MARK: - Özet (pilot kare 2 `kur-ozet`; değerler sunucudan, istemci yalnız biçimler)

    /// Pilot :540-545: DÜZ (adım × adım tutarı) · HIZLI (tanım cümlesi; tutar göstergeye bağlı) · ÜCRET (oran + düz toplam
    /// `ucret.duz`, S-P14-2b) · TAKVİM · BİTİŞ. Değerler sunucunun önizlemesinden; önizleme yoksa «—».
    private func ozet(_ o: SKTrainP14OnizlemeDTO?, dil: SKParaDili) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: SKP14Plan.flat.ad, deger: o.map {
                [String($0.plan.adim), SKSanalDolar.metin($0.duzUsd, dil: dil)].joined(separator: " × ")
            } ?? "—")
            SKKotasyonSatiri(etiket: SKP14Plan.paced.ad,
                             deger: AppLocale.t("sk.train.p14.ozet.hizli", value: "share of cash left, by the gauge"))
            SKKotasyonSatiri(etiket: String(format: AppLocale.t("sk.train.p14.ozet.ucret", value: "FEE · %@"),
                                            o.map(\.ucretOrani).map { SKSayi.bps($0 * 10_000, dil: dil) } ?? "—"),
                             deger: o.map {
                                 String(format: AppLocale.t("sk.train.p14.ozet.ucretDeger", value: "per fill · flat %@ in all"),
                                        SKIkiPlanKarneSunum.eksi($0.ucret.duz, dil))
                             } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.takvim", value: "SCHEDULE"), deger: o.map {
                String(format: AppLocale.t("sk.train.yayma.ozet.takvim", value: "now, then every %@"),
                       SKKalipZamanaYayma.aralikUzun($0.plan.aralik, dil: dil))
            } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.biter", value: "CAMPAIGN ENDS"), deger: o.map {
                "≈ " + Self.an($0.bitisMs, dil: dil)
            } ?? "—")
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    /// Coin alt satırı: sunucunun önizlemedeki canlı fiyatı; yoksa «—».
    private func canliFiyat(_ s: String, dil: SKParaDili) -> String {
        guard let c = canli[s] ?? nil else { return "—" }
        return SKSanalDolar.fiyat(c.fiyat, dil: dil)
    }

    /// Sunucunun bitiş anı (ms) → cihaz saatiyle gün + saat (P06 `an` ile aynı biçim; P06 dosyası bayt bayt korunur).
    private static func an(_ ms: Int, dil: SKParaDili) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        f.setLocalizedDateFormatFromTemplate("EEEdMMMHHmm")
        return f.string(from: Date(timeIntervalSince1970: TimeInterval(ms) / 1_000))
    }

    private func alan<Icerik: View>(_ etiket: String, @ViewBuilder _ icerik: () -> Icerik) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            icerik()
        }
    }

}

/// P14'ün iki planı (pilot FLAT/DÜZ · PACED/HIZLI; ham değer P14 karar gövdesi `secim`).
enum SKP14Plan: String, CaseIterable, Hashable {
    case flat, paced

    var ad: String {
        switch self {
        case .flat: return AppLocale.t("sk.train.p14.plan.duz", value: "FLAT")
        case .paced: return AppLocale.t("sk.train.p14.plan.hizli", value: "PACED")
        }
    }

    /// Plan rolü (§4 S3, P06 ile aynı iki rol): DÜZ karşılaştırma planı, HIZLI dersin planı.
    var renk: Color {
        switch self {
        case .flat: return SKIkiPlan.karsilastirmaRengi
        case .paced: return .rdlVeri
        }
    }

    /// Kare 3/4 tablosunun sütun başlıkları (sütun 1 DÜZ, sütun 2 HIZLI — `SKP14Tablo.satirlar` sırası).
    static var tabloBasliklari: [SKIkiPlanTablosu.Baslik] { allCases.map { .init(ad: $0.ad, renk: $0.renk) } }

    /// Başlangıç ham değeri (`BASLANGICLAR`: `gentle` · `catch`) → rol sözü (Onay 132: GENTLE/YUMUŞAK · CATCH-UP/YETİŞ).
    static func baslangicAdi(_ ham: String) -> String {
        switch ham {
        case "gentle": return AppLocale.t("sk.train.p14.baslangic.yumusak", value: "GENTLE")
        case "catch": return AppLocale.t("sk.train.p14.baslangic.yetis", value: "CATCH-UP")
        default: return "—"
        }
    }
}
