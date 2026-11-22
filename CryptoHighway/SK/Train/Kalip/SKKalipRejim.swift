//
//  SKKalipRejim.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `rejim` (P09 «Trend or Range»)
//
//  P09-PLAN §3 I-P09a · pilot `P09-T012-trend-yatay.html` kare 1 sayaç + kare 2 (canlı tur) + kare 3 (okuman ve
//  pencere); kare 4–5 karnesi I-P09b'de (`SKKalipKarnesi`). Sefer = 1 tur = MAXO okuma. Kilitten önce kutu SUNUCUNUN
//  önizlemesinden (`GET /sefer/:id/onizleme`: son 16 kapanmış 15m mumun kenarları · ATR · bar zamanları · kilit kapısı);
//  TREND / YATAY → `POST /sefer/:id/tur {rejim, kutuSonMumMs}` (görülen kutu = kilitlenen kutu, S7). 409 BOX_CHANGED
//  (KAPANIS · OTURUYOR) → tek satır + önizleme tazelenir; 400 ret (MAXO · SPACE · HAZIR_DEGIL · TUR_DOLU) → sebep satırı.
//  Kilitten sonra her şey `gorunurDurum`dan: kutu, ATR, eşikler, ölçüler, `k`/`pencereMum`, konum, sonuç, olay.
//  İstemci hesaplamaz (KARAR 61) ve uydurmaz (KARAR 97): OFFLINE'da kilit kapalı, fiyat «—».
//
//  ═══ RİTİM (§3 ders 6 · T12) ═══════════════════════════════════════════════
//  Önizleme yalnız görünür + öndeyken: açılışta, her `sonrakiKapanisMs`'de bir kez, kilitten ve BOX_CHANGED'den
//  sonra. `GET /sefer` 15 sn ritmi oynatıcının (`tazelemeRitmi`, süren tur). Arka plandan dönüş ikisini de yeniden
//  okur (anahtar `onde`). Geri sayımlar `TimelineView` ile çizilir, istek atmaz. DEBUG `-sk_p09_onizleme_gecikme <sn>`
//  kapanış tazelemesini erteler (canlı pencere C (1) KAPANIS deterministik); Release'de derlenmez.
//

import SwiftUI

struct SKKalipRejim: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .rejim
    let baglam: SKKalipBaglami

    @State private var onizleme: SKTrainRejimOnizlemeDTO?
    @State private var onizlemeOkunamadi = false
    /// d1 Z3: önizleme isteğine sunucu cevap verdi ama okunamadı (429 · 5xx) — OFFLINE değil, kendi satırı.
    @State private var onizlemeSunucuHatasi: SKP09Saf.SunucuHatasi?
    /// Tazelemeyi baştan kurar (kilit · BOX_CHANGED · oyuncunun dokunuşu).
    @State private var onizlemeTiki = 0
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    @State private var aralik = "15m"
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active
    /// Olay farkının önceki izi (açılışta `nil` → eski olay çalmaz; arka plandan dönüş = yeniden açılış, KARAR 143).
    @State private var oncekiIz: [String: SKTrainRejimDurumu]?
    @State private var toast: SKTrainToastIcerigi?

    private struct OnizlemeAnahtari: Equatable {
        let sefer: String
        let etkin: Bool
        let tik: Int
    }

    private var dil: SKParaDili { AppLocale.paraDili }
    /// Ders sabiti `SYM` («BTCUSDT») → piyasa sembolü («BTC», `temizle`; P04 emsali). Ham gönderim Server `/market/klines`
    /// `z.enum(ILAN_EDILEN_COINLER)`de 400'dü (P09 penceresi, 555 ölçtü: 75/75). `sk_train_sembol_guard`.
    private var sembol: String? {
        if case .metin(let s) = baglam.ders.sabitler["SYM"]?.deger ?? .yok { return SKTerminalBeslemeSaati.temizle(s) }
        return nil
    }
    private var maxo: Int? { baglam.ders.sabitler["MAXO"]?.deger.sayi.flatMap { Int(exactly: $0) } }
    private var durum: SKTrainRejimGorunurDurumu? { baglam.tur.flatMap { SKTrainRejimGorunurDurumu($0.gorunurDurum) } }
    private var seferAcik: Bool { baglam.sefer.durum == .acik }
    private var onizlemeEtkin: Bool { seferAcik && gorunur && onde }

    var body: some View {
        Group {
            if let s = sembol {
                icerik(s)
            } else {
                SKKalipIskeleti()
            }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false; oncekiIz = nil }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
            oncekiIz = nil
            toast = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .preference(key: SKKalipCanliDurumu.self, value: canliDurum)
    }

    /// Üst canlı rozet (KARAR 97): önizleme OFFLINE dediyse ya da okunamadıysa ÇEVRİMDIŞI; yoksa beslemenin sözü.
    private var canliDurum: SKBeslemeDurumu? {
        if onizlemeOkunamadi || onizleme?.neden == .OFFLINE { return .cevrimdisi }
        return nil
    }

    private func icerik(_ s: String) -> some View {
        let g = durum
        let zs = g?.okumalar ?? []
        let cevrimdisi = onizlemeOkunamadi || onizleme?.neden == .OFFLINE
        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // d1 Z5: sefer ACIK ama tur yok (ilk kilitten önce) → sıfır okuma dürüst sayıdır (pilot 0/3); sefer yoksa «—».
            SKP09Sayac(sayac: g?.sayac ?? (seferAcik && baglam.tur == nil ? .init(acik: 0, puanlanan: 0, dogru: 0) : nil), maxo: maxo, dil: dil)
            SKSegmentSecici(ogeler: [.init(deger: "15m", ad: AppLocale.t("sk.train.p09.segment.15m", value: "15M")),
                                     .init(deger: "1h", ad: AppLocale.t("sk.train.p09.segment.1h", value: "1H"))],
                            secili: aralik) { aralik = $0 }
            SKTrainGrafigi(sembol: s, aralik: SKTrainGrafikSunum.aralik(aralik),
                           cizgiler: cizgiler(SKP09Saf.odak(zs)),
                           bantlar: SKP09Saf.bantlar(onizleme: onizleme, okumalar: zs, aralik: aralik, cevrimdisi: cevrimdisi).map(Self.bant))
                .overlay(alignment: .top) { SKTrainToast(icerik: $toast).padding(.top, normalizeHeight(12)) }
            if seferAcik { kilitPaneli(g, cevrimdisi: cevrimdisi) }
            okumaListesi(g)
            if let o = SKP09Saf.odak(zs) {
                SKP09OkumaAyrintisi(okuma: o, bekliyor: g?.bekliyor, dil: dil)
            } else {
                Text(verbatim: AppLocale.t("sk.train.p09.ipucu", value: "Read TREND or RANGE on the live chart. The box is measured when you lock."))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
            Text(verbatim: AppLocale.t("sk.train.p09.kuralOzet", value: "After 16 candles: a close inside the box is RANGE, a close 1 ATR or more outside is TREND, anything in between is UNDECIDED and gives no score."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
        }
        .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: onizlemeEtkin, tik: onizlemeTiki)) {
            await onizlemeDongusu(etkin: onizlemeEtkin)
        }
        .onChange(of: g.map { SKP09Saf.iz($0.okumalar) }) { _, yeni in olaylariSoyle(yeni, g?.okumalar ?? []) }
        // d1 Z6: açılışta iz kurulur (eski olay çalmaz); ilk tazelemenin getirdiği taze sonuç yutulmaz.
        .onAppear { if oncekiIz == nil { oncekiIz = g.map { SKP09Saf.iz($0.okumalar) } } }
    }

    // MARK: - Kare 2 · kilit paneli

    @ViewBuilder
    private func kilitPaneli(_ g: SKTrainRejimGorunurDurumu?, cevrimdisi: Bool) -> some View {
        let sebep = onizlemeSunucuHatasi == nil ? SKP09Saf.sebep(onizleme, okunamadi: onizlemeOkunamadi) : .bekliyor
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if g?.bekliyor == .KAYIT_BEKLENIYOR {
                SKYuzeyDurumu(metin: AppLocale.t("sk.train.p09.kayitBekleniyor", value: "Missed stretch is being filled from the candle record. Reads wait."),
                              renk: .rdlAmber)
            }
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p09.kutu", value: "BOX")).rdlYazi(.rozet).foregroundStyle(Color.rdlVeri).skSatirSarar(dogalEn: true)
                Text(verbatim: onizleme?.kutu.map { SKP09Sunum.kutu(ust: $0.ust, alt: $0.alt, dil: dil) } ?? "—")
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                if let m = maxo, let s = g?.sayac.serbest {
                    Text(verbatim: String(format: AppLocale.t("sk.train.p09.yuva", value: "%1$@ OF %2$@ FREE"),
                                          SKSayi.sayi(Double(s), hane: 0, dil: dil), SKSayi.sayi(Double(m), hane: 0, dil: dil)))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
            }
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p09.kutuEtiketi", value: "LAST 4H")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: "ATR " + (onizleme?.atr.map { SKSayi.fiyat($0, dil: dil, hane: 0) } ?? "—"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            if let s = onizlemeSunucuHatasi {
                Text(verbatim: s.metin).rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber)
            } else if case .kapi(.OFFLINE, _, _)? = sebep, g?.okumalar.contains(where: SKP09Saf.suruyor) == true {
                // d1 Z9: kilitli okuma varken OFFLINE — okuma puanını korur (katalogun kendi satırı).
                Text(verbatim: AppLocale.t("sk.train.p09.kilit.offlineKorunur"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber)
            } else {
                sebepSatiri(sebep)
            }
            SKP09KuralAnahtari()
            // 554 · rol 5: karar cevabı tuşların ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
            if let h = kararHatasi {
                SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
            }
            HStack(spacing: normalizeWidth(8)) {
                ForEach(SKTrainRejimKarari.allCases, id: \.self) { r in
                    SKPiyasaBirincilTus(metin: mesgul ? AppLocale.t("sk.train.p09.kilitleniyor", value: "LOCKING…") : SKP09Sunum.karar(r),
                                        acik: sebep == nil && !mesgul && !cevrimdisi, yukleniyor: mesgul) {
                        Task { await kilitle(r) }
                    }
                }
            }
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    /// Ara hâl 2: kilit kapalı + sebep (SPACE'te sunucunun `sonrakiKilitMs`'ine geri sayım); kapı açıksa soru satırı.
    @ViewBuilder
    private func sebepSatiri(_ s: SKP09Saf.Sebep?) -> some View {
        if let s {
            if let m = SKP09Sunum.sebep(s) {
                Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber)
            }
            if case .kapi(.SPACE, _, let hedef?) = s {
                // X341: `.periodic(by:)` kadansı kurulumda BİR KEZ okunuyordu — 20 dk kala kurulan sayaç son 5 dakikada da
                // 10 sn'de bir tiklar, son saniyeleri atlardı (`CountdownCadence` başlığındaki «by: DONDURUR» dersi). Takvim
                // her tikte kalan süreden yeniden hesaplar: uzakken seyrek, sonda saniyelik.
                SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: hedef / 1_000))) { t in
                    Text(verbatim: SKP09Sunum.kalan(hedef, simdi: SKTrainZaman.simdi(t.date)))
                        .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlAmber).skTekSatir()
                        .accessibilityLabel(SKP09Sunum.kalanSesli(hedef, simdi: SKTrainZaman.simdi(t.date)))   // X347: VoiceOver kısaltmasız süre
                }
            }
        } else {
            Text(verbatim: AppLocale.t("sk.train.p09.soru", value: "Next 4 hours: will price leave this box or stay in it?"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
        }
    }

    // MARK: - Okuma listesi

    @ViewBuilder
    private func okumaListesi(_ g: SKTrainRejimGorunurDurumu?) -> some View {
        let zs = SKP09Saf.liste(g?.okumalar ?? [])
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: AppLocale.t("sk.train.p09.okumalarin", value: "Your reads")).rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
            if zs.isEmpty {
                bosListe
            } else {
                ForEach(zs) { z in
                    SKP09OkumaSatiri(okuma: z, kayitBekleniyor: g?.bekliyor == .KAYIT_BEKLENIYOR, dil: dil)
                }
            }
        }
    }

    /// Pilot `.bos` (P09-T012 `renderList`, P04 `bosListe` emsali): kesikli çerçeve, başlık + tek satır («henüz yok»).
    private var bosListe: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(verbatim: AppLocale.t("sk.train.p09.henuzYok", value: "NO READS YET"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: AppLocale.t("sk.train.p09.bos", value: "Your reads and their 4-hour windows show here."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(12))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
    }

    // MARK: - Grafik

    private static func bant(_ b: SKP09Saf.Bant) -> SKTrainBandi {
        SKTrainBandi(id: b.id, ust: b.ust, alt: b.alt, renkHex: SKTemaHex.veri, dolguOpakligi: b.taslak ? 0.09 : 0.16,
                     etiket: b.taslak ? AppLocale.t("sk.train.p09.kutuEtiketi", value: "LAST 4H") : nil, baslangicSn: b.baslangicSn)
    }

    /// Odak okumanın eşikleri (ÜSTTE / ALTTA TREND, sunucunun fiyatı) yalnız süren okumada.
    private func cizgiler(_ o: SKTrainRejimGorunurDurumu.Okuma?) -> [SKFiyatCizgisi] {
        guard let o, SKP09Saf.suruyor(o) else { return [] }
        return [SKFiyatCizgisi(id: "train.p09.trendUst", fiyat: o.trendUst, renkHex: SKTemaHex.soluk, stil: .kesik,
                               baslik: AppLocale.t("sk.train.p09.trendUst", value: "TREND ABOVE")),
                SKFiyatCizgisi(id: "train.p09.trendAlt", fiyat: o.trendAlt, renkHex: SKTemaHex.soluk, stil: .kesik,
                               baslik: AppLocale.t("sk.train.p09.trendAlt", value: "TREND BELOW"))]
    }

    // MARK: - Eylemler

    private func kilitle(_ r: SKTrainRejimKarari) async {
        guard !mesgul, let govde = SKP09Saf.kilitGovdesi(r, onizleme) else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(govde)
        mesgul = false
        // Kilitten ve BOX_CHANGED'den sonra kapı/kutu yeniden okunur (SPACE · MAXO · yeni kutu).
        onizlemeTiki += 1
    }

    // MARK: - Olay (KARAR 143 emsali)

    private func olaylariSoyle(_ yeni: [String: SKTrainRejimDurumu]?, _ zs: [SKTrainRejimGorunurDurumu.Okuma]) {
        defer { oncekiIz = yeni }
        guard gorunur, onde, let son = SKP09Saf.yeniSonuclar(eski: oncekiIz, yeni: zs).max(by: { ($0.resT ?? 0) < ($1.resT ?? 0) }) else { return }
        if let m = son.olay?.metin(baglam.ders.sonucCumleleri) {
            RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: son.id + "·" + son.st.rawValue, metin: m) }
        }
        // Turu kapatan sonuçta ses oynatıcının tur sesine bırakılır (çift ses yok, P04 kuralı).
        guard baglam.tur?.durum.bittiMi != true else { return }
        switch SKP09Saf.ses(son) {
        case .kazanc: SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)
        case .kayip: SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .warning)
        case .soluk: SFXManager.shared.play(.dismiss, haptic: .light)
        }
    }

    // MARK: - Önizleme ritmi

    private func onizlemeDongusu(etkin: Bool) async {
        guard etkin, SKTrainServisi.istenebilir else { return }
        var deneme = 0
        while !Task.isCancelled {
            var bekle: TimeInterval
            do {
                let o = try await SKTrainServisi.ortak.rejimOnizleme(seferId: baglam.sefer.id)
                if Task.isCancelled { return }
                onizleme = o
                onizlemeOkunamadi = false
                onizlemeSunucuHatasi = nil
                deneme = 0
                bekle = SKP09Saf.tazelemeBeklemesi(sonrakiKapanisMs: o.sonrakiKapanisMs,
                                                   simdiMs: SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000,
                                                   gecikmeSn: Self.onizlemeGecikmesi)
            } catch {
                if Task.isCancelled { return }
                let h = SKTrainHatasi.sinifla(error)
                switch h {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                default: break
                }
                onizleme = nil
                // d1 Z3 (KARAR 97 · Blok 210 emsali): sunucu cevap verdiyse (429 · 5xx) OFFLINE değil — kilit kapalı,
                // sebep satırı sunucu satırı; rozet dokunulmaz. Yalnız ağa ulaşılamadıysa OFFLINE.
                if case .server(let st, _)? = error as? APIError {
                    onizlemeOkunamadi = false
                    onizlemeSunucuHatasi = SKP09Saf.sunucuHatasi(durum: st)
                } else {
                    onizlemeOkunamadi = true
                    onizlemeSunucuHatasi = nil
                }
                deneme += 1
                bekle = IstekGeriCekilme.gecikme(deneme: deneme, sinirli: h == .sinirli, rastgele: Double.random(in: 0...1))
            }
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    /// DEBUG `-sk_p09_onizleme_gecikme <sn>` (P09-PLAN canlı pencere O5 · C (1)): kapanış tazelemesini erteler.
    private static var onizlemeGecikmesi: Double {
        #if DEBUG
        // Başlatma argümanı (depoya yazılmaz; `-sk_545_kopru_olcum` emsali): `-sk_p09_onizleme_gecikme 35`.
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_p09_onizleme_gecikme"), i + 1 < a.count else { return 0 }
        return Double(a[i + 1]) ?? 0
        #else
        return 0
        #endif
    }
}
