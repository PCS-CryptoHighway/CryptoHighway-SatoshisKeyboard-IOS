//
//  SKKalipAkis.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `akis` (P18 «Delta reading») — I-P18b ← Server S-P18-2
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/akis.ts` (S-P18-2) kart durum makinesi: PENCERE → KAYIT → CAGRI → KILITLI · SECILMEDI · VOID
//  (nodata · offline). Motor turu `ACIK` tutar; kartlar `gorunurDurum.kartlar` defterinde. İki oyuncu eylemi de
//  `POST /sefer/:id/tur` (`baglam.turAc`, `SKTrainAkisIstek`): kart aç `{islem:'kart', sym}` · seç `{islem:'sec', okuma}`.
//
//  ═══ KENDİLİĞİNDEN KART (pilot H:558-570 · d1 E2) ═════════════════════════
//  Oyuncu kart açma tuşuna basmaz: ekran açık, sefer açık, etkin kart yok ve bu pencerenin kartı yokken görünüm seçili
//  sembole kartı kendisi açar. W'yi sunucu kendi saatinden seçer. Aynı pencerede 409 `PENCERE_KULLANILDI` · `KART_ACIK`
//  yinelenmez (sel yok), kartın altında tek soluk satır (ara hâl 12). 566: geçici sonuç (ağ · istemde · 429 · eşzamanlı)
//  aynı pencerede geri çekilerek en çok 4 deneme (`SKP18Kapi.kartGeriCekilme`). Kapı görevin KENDİ anahtarından okunur ve
//  istek görevden ayrı koşar: açılışta `pencere` 0 → W olurken iptal edilen görev token beklerken düşüyor, istek ağa hiç
//  çıkmadan OFFLINE yazılıyor ve pencere 15 dk kartsız kalıyordu (564 canlı ölçüm · 566 teşhis günlüğü).
//
//  ═══ ARA HÂLLER (plan §3, on üç) ══════════════════════════════════════════
//  (1) yükleniyor · (2) ÇEVRİMDIŞI · (3) seri yetersiz (nöbet ATR'siz) · (4) nöbet, kart yok · (5) pencere sürüyor ·
//  (6) KAYIT BEKLENİYOR (deneme n / 10) · (7) ÇAĞRI AÇIK (dört tuş, ≤ 60 sn amber) · (8) kilitlendi, ölçü + İSABET/ISKA ·
//  (9) SEÇİLMEDİ · (10) VOID nodata · (11) VOID offline · (12) ret · (13) sefer bitti → karne (oynatıcı).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · KARAR 146) ═════════════════════════════
//  Ölçü, okuma, isabet, deneme, bantlar sunucudan. Geri sayım `sonKararMs`ten. #433 (#432 karar A, rol kuralı): çağrı
//  sayacı ≤ 0 olunca okuma tuşları kalkar, yerlerinde «Karar penceresi kapandı.» — P03 ile TEK KAPI
//  `SKKalipCagri.pencereKapandi` (sunucunun 409 kuralı). Sunucunun 409 `WINDOW_CLOSED`ı da aynı satırı açar.
//
//  ═══ SES (535-a) ══════════════════════════════════════════════════════════
//  Kendiliğinden kart sessizdir (oyuncu basmadı; `SKDersOynatici.turAc` P18 kart gövdesinde basış ve kabul sesi
//  çalmaz). Dört okuma tuşu karar tuşudur: basış oynatıcıda, kabul edilen seçim tahmin kilidi `tradeOpen` bir kez.
//

import SwiftUI

struct SKKalipAkis: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .akis
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// Kendiliğinden kartın son cevabı (ara hâl 12) — yalnız ret ve ağ satırı.
    @State private var acmaHatasi: SKTrainHatasi?
    /// Bu ekranda kartı denenmekte ya da denemesi bitmiş pencereler (istemcinin bölüştürdüğü başlar).
    @State private var denenen: Set<Int> = []
    /// 566: pencere başına yapılmış kart denemesi (geri çekilmenin sayacı).
    @State private var denemeler: [Int: Int] = [:]
    /// 566: geri çekilme bitince açma görevini yeniden kurar (anahtarın parçası).
    @State private var yenidenDeneme = 0
    /// Sunucunun 409 `WINDOW_CLOSED` dediği kartın W'si.
    @State private var kapananW: Int?
    /// #433: çağrı sayacı ≤ 0'a inen kart (`SKKalipCagri.pencereninKapanmasiniBekle` yazar).
    @State private var sayaciBitenW: Int?
    /// Oyuncunun seçtiği sembol; `nil` = ilk sembol.
    @State private var secili: String?
    /// İstemcinin bölüştürdüğü şimdiki pencere başı (ms); pencere dönünce açma kapısı yeniden bakar.
    @State private var pencere = 0
    /// X224: canlı fiyat tiki (grafikle aynı kaynak, `RealTimeCenter`), sembol (temiz ad) başına; tik gelmeden PRICE «—».
    @State private var canliFiyatlar: [String: Double] = [:]

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
        // X210: uygulama yeniden açıldığında SIRADAKİ seçimi aynı seferin yerel kaydından döner (ilk kendiliğinden karttan önce).
        _secili = State(initialValue: kayitliSecim(seferId: baglam.sefer.id))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            baslikSatiri
            if seferAcik {
                sembolCipleri
            }
            if let s = grafikSembolu {
                // X224 (KARAR 158 b · pilot :118-124): RANGE UNIT · PRICE · WINDOW VOL.
                SKP18Uclusu(atr: izlemeSatiri(s)?.atr, fiyat: canliFiyatlar[SKTerminalBeslemeSaati.temizle(s)],
                            hacim: gecerliPencere(s)?.hacim)
                SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: "1m", bantlar: fiyatBandi,
                               dikeyler: pencereCizgisi, mumSayisi: 60)
                SKP18FarkSeridi(noktalar: seritNoktalari(s), bant: etkin?.bant.map { ($0.farkAlt, $0.farkUst) },
                                eksen: etkin.flatMap { SKP18Kapi.seritEkseni(W: $0.W, winMs: winMs) }, winMs: winMs,
                                durum: etkin?.durum == .PENCERE ? AppLocale.t("sk.train.p18.doluyor", value: "FILLING") : nil)
                if SKP18Kapi.buPencereGorunur(etkinDurum: etkin?.durum), seferAcik {
                    buPencereBolumu(s)
                }
            }
            if seferAcik {
                kipKarti
                if let h = acmaHatasi {
                    SKYuzeyDurumu(metin: h.metin, renk: .rdlSoluk)
                }
            }
            if let s = durum?.son, etkin == nil || etkin?.W != s.W {
                sonKart(s)
            }
            defter
            // N2 (DENETIM-INIS-IP18): kare 4 piyasa tablosu — sunucunun önizlemesinden (sayım; istemci okuma türetmez).
            SKP18PiyasaTablosu(seferId: baglam.sefer.id, winMs: winMs)
        }
        .task(id: baglam.sefer.id) { await pencereSaati() }
        .onReceive(RealTimeCenter.shared.service.marketPriceUpdates
            .throttle(for: .seconds(SKFiyatGrafigi.tikAraligi), scheduler: DispatchQueue.main, latest: true)) { fiyatlar in
            canliFiyatGuncelle(fiyatlar)
        }
        .task(id: acmaAnahtari) { [acmaAnahtari] in
            await kendiligindenKart(acmaAnahtari)
        }
        .onChange(of: secili) { _, yeni in
            // X210: seçim yazıldıkça bu seferin tek yuva kaydına (kendiliğinden silinmez; sefer kapanınca silinir).
            guard let yeni, seferAcik else { return }
            SKP18SecimKaydi.yaz(seferId: baglam.sefer.id, sembol: yeni)
        }
        .task(id: SecimKaydiAnahtari(sefer: baglam.sefer.id, acik: seferAcik)) {
            SKP18SecimKaydi.temizle(seferId: baglam.sefer.id, seferAcik: seferAcik)
        }
        .onChange(of: baglam.sefer.id) { _, yeni in
            mesgul = false
            kararHatasi = nil
            acmaHatasi = nil
            denenen = []
            denemeler = [:]
            kapananW = nil
            sayaciBitenW = nil
            secili = kayitliSecim(seferId: yeni)
        }
    }

    // MARK: - X224 oluşan pencere (KARAR 158)

    /// Sembolün oluşan pencere ölçüsü — yalnız şimdiki pencereninse (`SKP18Kapi.pencereGecerli`); yoksa nil → «—».
    private func gecerliPencere(_ sembol: String?) -> SKTrainAkisOlusanPenceresi? {
        guard let p = izlemeSatiri(sembol)?.pencere, SKP18Kapi.pencereGecerli(p.W, simdiW: pencere) else { return nil }
        return p
    }

    /// Çipin 2. satırı (pilot `:811`): çağrısı açık coinde CALL / ÇAĞRI (`sk.train.p18.cagri.kisa`), yoksa `dX` 0 hane, yoksa «—».
    private func cipAltSozu(_ sembol: String) -> String {
        let cagriSym = etkin?.durum == .CAGRI ? etkin?.sym : nil
        switch SKP18Kapi.cipAlti(sembol: sembol, cagriSym: cagriSym, dX: gecerliPencere(sembol)?.dX) {
        case .cagri: return AppLocale.t("sk.train.p18.cagri.kisa", value: "CALL")
        case .fark(let dX): return SKP18Kapi.farkPayi(dX, dil: AppLocale.paraDili)
        case .yok: return "—"
        }
    }

    /// «This window» (pilot bekleme kartı `:127-133`, KARAR 158 d): pilot sırasıyla FİYAT · BİRİM · FARK · PAY · ALINAN / SATILAN;
    /// pencere ölçüsü yoksa her satır «—» (uydurma sayı yok).
    private func buPencereBolumu(_ sembol: String) -> some View {
        let dil = AppLocale.paraDili
        let p = gecerliPencere(sembol)
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p18.buPencere", value: "This window"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.fiyat", value: "PRICE · UNITS"),
                             deger: SKP18Kapi.fiyatBirimi(p?.pX, dil: dil)) { EmptyView() }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.fark", value: "DELTA · SHARE"),
                             deger: p.map { SKP18Kapi.farkPayi($0.dX, dil: dil) } ?? "—") { EmptyView() }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.alinanSatilan", value: "BOUGHT / SOLD"),
                             deger: p.map { SKP18Kapi.alinanSatilan($0.alinan, $0.satilan, dil: dil) } ?? "—") { EmptyView() }
        }
    }

    private func canliFiyatGuncelle(_ fiyatlar: [String: Double]) {
        for s in semboller {
            let t = SKTerminalBeslemeSaati.temizle(s)
            if let f = fiyatlar.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == t })?.value, f > 0, canliFiyatlar[t] != f {
                canliFiyatlar[t] = f
            }
        }
    }

    // MARK: - X210 seçim kaydı

    private struct SecimKaydiAnahtari: Equatable {
        let sefer: String
        let acik: Bool
    }

    /// Bu seferin yerel kaydındaki SIRADAKİ seçimi (tek kural `SKP18Kapi.kayitliSecim`).
    private func kayitliSecim(seferId: String) -> String? {
        SKP18SecimKaydi.oku(seferId: seferId, seferAcik: seferAcik, semboller: semboller)
    }

    // MARK: - Veri

    private var seferAcik: Bool { baglam.sefer.durum == .acik }

    private var durum: SKTrainAkisGorunurDurumu? {
        baglam.tur.flatMap { SKTrainAkisGorunurDurumu($0.gorunurDurum.map(SKHamJSON.nesne)) }
    }

    private var etkin: SKTrainAkisEtkinKart? { durum?.etkinKart }

    private var kartlarW: [Int] { durum?.kartlar.map(\.W) ?? [] }

    private var izleme: [SKTrainP18IzlemeSatiri]? { baglam.sefer.p18Izleme }

    private func izlemeSatiri(_ sembol: String?) -> SKTrainP18IzlemeSatiri? {
        guard let sembol else { return nil }
        return izleme?.first { SKTerminalBeslemeSaati.temizle($0.sembol) == SKTerminalBeslemeSaati.temizle(sembol) }
    }

    /// Ders sabiti `SYMS` (sunucunun biçimi, `BTCUSDT`).
    private var semboller: [String] {
        guard case .metin(let s) = baglam.ders.sabitler["SYMS"]?.deger ?? .yok else { return [] }
        return s.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
    }

    private func sayiSabiti(_ ad: String) -> Double? { baglam.ders.sabitler[ad]?.deger.sayi }

    private var winMs: Int? { sayiSabiti("WIN_MS").map { Int($0) } }

    /// Etkin kart varken grafik onun sembolündedir; yoksa oyuncunun seçtiği (X200, tek kural `SKP18Kapi.grafikSembolu`).
    private var grafikSembolu: String? {
        SKP18Kapi.grafikSembolu(etkinSym: etkin?.sym, secili: secili, ilk: semboller.first)
    }

    /// Kendiliğinden kartın sembolü (oyuncunun seçimi; yoksa ilk sembol) — X200 `SKP18Kapi.acmaSembolu`.
    private var acmaSembolu: String? { SKP18Kapi.acmaSembolu(secili: secili, ilk: semboller.first) }

    /// Şerit (X195, tek kural `SKP18Kapi.seritNoktalari`): kartın serisi; kart PENCERE'deyken kartın sembolünün nöbet
    /// şeridi pencereye süzülür; kart yokken nöbetin seçili sembol şeridi + oluşan dakika.
    private func seritNoktalari(_ sembol: String) -> [SKTrainAkisSeritNoktasi] {
        let s = izlemeSatiri(sembol)
        return SKP18Kapi.seritNoktalari(kart: etkin.map { ($0.W, $0.durum, $0.seri) }, winMs: winMs,
                                        serit: s?.serit ?? [], olusan: s?.olusan)
    }

    /// Fiyat yatay bandı (kilitten önce, sunucunun `bant.fiyatAlt/Ust`).
    private var fiyatBandi: [SKTrainBandi] {
        guard let b = etkin?.bant else { return [] }
        return [SKTrainBandi(id: "train.p18.fiyatBandi", ust: max(b.fiyatAlt, b.fiyatUst), alt: min(b.fiyatAlt, b.fiyatUst),
                             renkHex: SKTemaHex.soluk, dolguOpakligi: 0.10)]
    }

    /// Kartın penceresinin başı ve sonu (dikey, soluk).
    private var pencereCizgisi: [SKTrainDikeyi] {
        guard let k = etkin, let winMs else { return [] }
        return [SKTrainDikeyi(id: "train.p18.pencereBasi", zamanSn: Double(k.W) / 1000, aralikSn: 60, rol: .soluk),
                SKTrainDikeyi(id: "train.p18.pencereSonu", zamanSn: Double(k.W + winMs) / 1000, aralikSn: 60, rol: .soluk)]
    }

    /// Sayılan pencere (KİLİTLİ kart) sayısı — sunucunun defterinden sayım, hesap değil.
    private var sayilan: Int { durum?.kartlar.filter { $0.durum == .KILITLI }.count ?? 0 }

    // MARK: - Kendiliğinden kart

    private struct AcmaAnahtari: Equatable {
        let sefer: String
        let acik: Bool
        let okumaDustu: Bool
        let etkinVar: Bool
        let kartlarW: [Int]
        let pencere: Int
        let sembol: String?
        let yeniden: Int
    }

    private var acmaAnahtari: AcmaAnahtari {
        AcmaAnahtari(sefer: baglam.sefer.id, acik: seferAcik, okumaDustu: baglam.okumaHatasi != nil, etkinVar: etkin != nil,
                     kartlarW: kartlarW, pencere: pencere, sembol: acmaSembolu, yeniden: yenidenDeneme)
    }

    /// Pencere dönünce `pencere`yi günceller (bir sonraki pencere başına uyur; en çok 60 sn).
    private func pencereSaati() async {
        while !Task.isCancelled {
            let simdi = Int(SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000)
            guard let winMs, winMs > 0 else { return }
            pencere = SKP18Kapi.pencereBasi(simdiMs: simdi, winMs: winMs)
            let kalan = Double(pencere + winMs - simdi) / 1000 + 0.5
            try? await Task.sleep(for: .seconds(min(60, max(1, kalan))))
        }
    }

    /// Kapı görevin kurulduğu anahtardan (`a`) okunur, canlı durumdan değil: iptal edilmiş eski görev (ör. `pencere` 0 iken
    /// kurulan) geç koşup yeni pencereyi denemez. İstek ayrı görevde koşar — anahtar değişip bu görev iptal edilse de istek
    /// yarıda kesilmez, cevabı yazılır.
    private func kendiligindenKart(_ a: AcmaAnahtari) async {
        guard let sym = a.sembol,
              SKP18Kapi.kartAcilir(seferAcik: a.acik, okumaDustu: a.okumaDustu, etkinVar: a.etkinVar,
                                    kartlarW: a.kartlarW, pencere: a.pencere, denenen: denenen),
              !mesgul, let govde = SKTrainAkisIstek.kart(sym) else { return }
        let w = a.pencere
        denenen.insert(w)
        mesgul = true
        let h = await Task { await baglam.turAc(govde) }.value
        mesgul = false
        acmaHatasi = h
        if h == .seferKapali { baglam.yenidenSor() }
        let n = (denemeler[w] ?? 0) + 1
        denemeler[w] = n
        guard let bekle = SKP18Kapi.kartGeriCekilme(yinelenir: h?.yinelenir ?? false, deneme: n) else { return }
        try? await Task.sleep(for: .seconds(bekle))
        denenen.remove(w)
        yenidenDeneme += 1
    }

    // MARK: - Başlık

    private var baslikSatiri: some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(AppLocale.t("sk.train.p18.nobet", value: "DELTA WATCH"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            Text(verbatim: AppLocale.plural("sk.train.p18.sayac", SKSayi.sayi(Double(sayilan), hane: 0, dil: AppLocale.paraDili), sayilan))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    /// Sembol çipleri (BTC/ETH/SOL) — X200 (KARAR 155): her an dokunulur; dokunuş bir sonraki kendiliğinden kartın sembolünü
    /// yazar. Etkin kart varken kartın sembolü dolu, oyuncunun farklı seçimi çerçeve + NEXT; grafik kartın sembolünde kalır.
    private var sembolCipleri: some View {
        HStack(spacing: normalizeWidth(8)) {
            ForEach(semboller, id: \.self) { s in
                let hal = SKP18Kapi.cipHali(sembol: s, etkinSym: etkin?.sym, secili: secili, ilk: semboller.first)
                SKSecimCipi(metin: SKP18Sunum.kisa(s), secili: hal == .secili,
                            siradaki: hal == .siradaki ? AppLocale.t("sk.train.p18.siradaki", value: "NEXT") : nil,
                            altSatir: cipAltSozu(s)) {
                    secili = SKP18Kapi.cipDokunusu(dokunulan: s)
                }
            }
        }
        .padding(.top, normalizeHeight(16)) // SIRADAKİ rozetinin yeri; sabit (dokununca yerleşim zıplamaz)
    }

    // MARK: - Kip kartı

    @ViewBuilder
    private var kipKarti: some View {
        if baglam.okumaHatasi != nil {
            // (2) Sebep satırı şeritte (535-a rol 5); kart yalnız dersin ÇEVRİMDIŞI sözünü taşır.
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id),
                         rozet: SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlVurgu)) {
                govdeMetni(AppLocale.t("sk.train.p18.cevrimdisi",
                                       value: "No live trades, so no reading calls. The watch resumes when data returns; missed trades fill from the exchange record."),
                           renk: .rdlMetin)
            }
        } else if let k = etkin {
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet(k),
                         vurgu: k.durum == .CAGRI ? .rdlAmber : nil) {
                etkinGovde(k)
            }
        } else if izleme == nil {
            // (1) yükleniyor.
            SKYuzeyKarti(baslik: AppLocale.t("sk.train.p18.yukleniyor", value: "Loading this window's trades"),
                         bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id)) {
                govdeMetni(AppLocale.t("sk.train.p18.farkNotu",
                                       value: "Delta comes only from real trades: every buy and sell since the window opened."),
                           renk: .rdlSoluk)
            }
        } else if izlemeSatiri(grafikSembolu)?.atr == nil {
            // (3) seri yetersiz: ATR okunamadı.
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p18.pencereYok", value: "No full window seen yet."), renk: .rdlSoluk)
        } else if durum?.son == nil {
            // (4) nöbet, kart yok (kendiliğinden açılacak).
            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p18.cagriYok",
                                             value: "No reading call yet. When a window closes, the call opens here."),
                          renk: .rdlSoluk)
        }
    }

    private func rozet(_ k: SKTrainAkisEtkinKart) -> SKRozet? {
        guard let r = SKP18Sunum.rozetSozu(k.durum, cagriKapandi: cagriKapandi(k)) else { return nil }
        return SKRozet(metin: r.metin, renk: SKP18Sunum.renk(r.rol), nokta: r.nokta)
    }

    /// #435 rol kuralı (KARAR 10 · #432 karar A): rozet ve defter satırı, tuş kapısıyla AYNI kararı izler — 409 (`kapananW`)
    /// ∨ sayaç bitti (`sayaciBitenW`) ∨ tek kapı `SKKalipCagri.pencereKapandi` (sayaç `k.sonKararMs`). Kart «pencere
    /// kapandı» derken üstte «ÇAĞRI AÇIK» kalmaz; sunucu kartı SEÇİLMEDİ / VOID yazana dek soluk WAITING.
    private func cagriKapandi(_ k: SKTrainAkisEtkinKart) -> Bool {
        k.durum == .CAGRI
            && (kapananW == k.W || sayaciBitenW == k.W
                || SKKalipCagri.pencereKapandi(bitis: k.sonKararMs.map { Date(timeIntervalSince1970: Double($0) / 1000) },
                                               simdi: SKTrainZaman.simdi(Date())))
    }

    private func govdeMetni(_ s: String, renk: Color) -> some View {
        Text(verbatim: s)
            .rdlYazi(.satirMetni)
            .foregroundStyle(renk)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// (5) pencere sürüyor · (6) kayıt bekleniyor · (7) çağrı açık.
    private func etkinGovde(_ k: SKTrainAkisEtkinKart) -> some View {
        let bitis: Date? = {
            switch k.durum {
            case .PENCERE: return winMs.map { Date(timeIntervalSince1970: Double(k.W + $0) / 1000) }
            case .CAGRI: return k.sonKararMs.map { Date(timeIntervalSince1970: Double($0) / 1000) }
            default: return nil
            }
        }()
        // X347b (denetim tur 9 delta 7): sayaç ve süre çubuğu KENDİ geri sayım takviminde (yaprak). Eskiden bütün kart bu
        // takvimin kapanışındaydı: KAYIT hâlinde (sayaç yok) bitişsiz takvim = koşulsuz 1 Hz; çağrıda tuşlar + metinler her
        // tikte yeniden kuruluyordu. Sayaçsız hâlde takvim yok.
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: k.durum == .CAGRI ? AppLocale.t("sk.train.p18.cagri.baslik", value: "READING CALL")
                                                 : SKP18Sunum.pencereSozu(W: k.W, sym: k.sym))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                if let bitis {
                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                        let simdi = SKTrainZaman.simdi(an.date)
                        let kalan = bitis.timeIntervalSince(simdi)
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: simdi))
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))
                            .skTekSatir()
                            .accessibilityLabel(SKM3Bicim.kalanSesli(bitis, simdi: simdi))   // X347: VoiceOver kısaltmasız süre
                    }
                }
            }
            switch k.durum {
            case .PENCERE:
                govdeMetni(AppLocale.t("sk.train.p18.olcuNotu", value: "Measured on the forming window; the call opens when it closes."),
                           renk: .rdlSoluk)
            case .KAYIT:
                // Başlık pencereyi zaten söyler (X60 · 375 karesi: aynı satır iki kez yazılıyordu); gövde yalnız deneme.
                if let d = k.deneme {
                    let dil = AppLocale.paraDili
                    govdeMetni(AppLocale.t("sk.train.p18.deneme", SKSayi.sayi(Double(d.n), hane: 0, dil: dil),
                                           SKSayi.sayi(Double(d.tavan), hane: 0, dil: dil)), renk: .rdlSoluk)
                }
            case .CAGRI:
                cagriGovdesi(k, bitis: bitis)
            default:
                EmptyView()
            }
        }
        // #433: çağrı sayacı 0'a indiği an gövde yeniden kurulur (PENCERE / KAYIT hâlinde bekleyici yok).
        .task(id: "\(k.W)|\(k.durum)|\(bitis?.timeIntervalSince1970 ?? -1)") {
            if k.durum == .CAGRI, await SKKalipCagri.pencereninKapanmasiniBekle(bitis) { sayaciBitenW = k.W }
        }
    }

    @ViewBuilder
    private func cagriGovdesi(_ k: SKTrainAkisEtkinKart, bitis: Date?) -> some View {
        govdeMetni(SKP18Sunum.pencereSozu(W: k.W, sym: k.sym), renk: .rdlMetin)
        if let bitis {
            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                SKOlcekCubugu(oran: SKP16Sunum.sayacOrani(kalanSn: bitis.timeIntervalSince(SKTrainZaman.simdi(an.date)), cagriSn: sayiSabiti("CALL_S")),
                              rol: .amber, boyut: .ince)
            }
        } else {
            SKOlcekCubugu(oran: SKP16Sunum.sayacOrani(kalanSn: nil, cagriSn: sayiSabiti("CALL_S")), rol: .amber, boyut: .ince)
        }
        govdeMetni(AppLocale.t("sk.train.p18.cagriSoru",
                               value: "The window closed. Price on top, cumulative delta below, one step a minute. What do you read?"),
                   renk: .rdlMetin)
        if let b = SKP18Sunum.bantSozu(pFlat: sayiSabiti("P_FLAT"), dFlat: sayiSabiti("D_FLAT"), dil: AppLocale.paraDili) {
            govdeMetni(b, renk: .rdlSoluk)
        }
        if kapananW == k.W || sayaciBitenW == k.W || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date())) {
            SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk)
        } else {
            if let h = kararHatasi, h != .pencereKapali {
                SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
            }
            okumaTuslari(k)
            // #437 (KARAR 10 · karar A eşi): seçim yönergesi yalnız pencere açıkken — kapalıda «seç» denmez.
            govdeMetni(AppLocale.t("sk.train.p18.secTalimat", value: "Pick one. Numbers open after you lock; no positions, no fees."),
                       renk: .rdlSoluk)
        }
    }

    /// Dört okuma, alt alta tam genişlik (535-a T · pilot dört tuş), varsayılansız.
    private func okumaTuslari(_ k: SKTrainAkisEtkinKart) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            ForEach(SKTrainAkisOkuma.allCases, id: \.self) { o in
                SKAksiyonTusu(etiket: SKP18Sunum.okumaAdi(o), renk: .rdlVurgu, bicim: .tus(golge: 4),
                              boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                    Task { await sec(k, o) }
                }
            }
        }
    }

    private func sec(_ k: SKTrainAkisEtkinKart, _ o: SKTrainAkisOkuma) async {
        guard !mesgul, let govde = SKTrainAkisIstek.sec(o) else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(govde)
        if kararHatasi == .pencereKapali { kapananW = k.W }
        if kararHatasi == .seferKapali { baglam.yenidenSor() }
        mesgul = false
    }

    // MARK: - (8) Son kilitli kart

    private func sonKart(_ s: SKTrainAkisGorunurDurumu.Son) -> some View {
        let dil = AppLocale.paraDili
        let o = SKP18Sunum.olcuSatirlari(s.ol, dil: dil)
        let isabet = s.isabet
        return SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id),
                            rozet: SKRozet(metin: isabet ? AppLocale.t("sk.train.p10.isabet", value: "HIT") : AppLocale.t("sk.train.p10.iska", value: "MISS"),
                                           renk: isabet ? .rdlKazanc : .rdlZarar, bicim: .dolgu)) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(verbatim: SKP18Sunum.pencereSozu(W: s.W, sym: s.sym))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.defter.okuma", value: "Your reads"), deger: SKP18Sunum.okumaAdi(s.secim)) { EmptyView() }
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.tablo.okuma", value: "READING"), deger: SKP18Sunum.okumaAdi(s.ol.okuma)) { EmptyView() }
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.fiyat", value: "PRICE · UNITS"), deger: o.fiyat) { EmptyView() }
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.fark", value: "DELTA · SHARE"), deger: o.fark) { EmptyView() }
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.alinanSatilan", value: "BOUGHT / SOLD"), deger: o.alinanSatilan) { EmptyView() }
                // ATR(14) — P17 ile aynı söz (ATR_N 14), değer sunucunun `ol.atr`ı.
                govdeMetni(AppLocale.t("sk.train.p17.atrBaslik", o.atr), renk: .rdlSoluk)
            }
        }
    }

    // MARK: - Defter (son pencereler)

    @ViewBuilder
    private var defter: some View {
        let kartlar = Array((durum?.kartlar ?? []).sorted { $0.W > $1.W }.prefix(6))
        if !kartlar.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(AppLocale.t("sk.train.p18.sonPencereler", value: "LAST WINDOWS"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                // #445: «PENCERE 18:00 · ETH» tek okuma birimi; liste TEK dizilişte (hepsi yan yana ya da hepsi iki satır).
                SKBirimListesi(satirlar: kartlar.map { k in
                    let s = SKP18Sunum.defterSozu(k, cagriKapandi: etkin.map { $0.W == k.W && cagriKapandi($0) } ?? false)
                    return SKBirimListesi.Satir(id: "\(k.W)", etiket: SKP18Sunum.pencereSozu(W: k.W, sym: k.sym),
                                                   deger: s.metin, renk: SKP18Sunum.renk(s.rol))
                })
                ForEach(Array(Set(kartlar.filter { $0.durum == .VOID }.map { $0.voidNeden?.rawValue ?? "" })).sorted(), id: \.self) { n in
                    govdeMetni(SKP18Sunum.voidDipnotu(SKTrainAkisVoidNedeni(rawValue: n)), renk: .rdlSoluk)
                }
            }
        }
    }
}
