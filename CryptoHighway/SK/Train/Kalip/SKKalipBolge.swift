//
//  SKKalipBolge.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `bolge` (P04) — TI-3d (Blok 531)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/bolge.ts` (pilot `P04-T013-destek-direnc.html`): oyuncu canlı
//  BTC grafiğinde bir destek/direnç bölgesi çizer — yukarı ya da aşağı
//  sürükler (iki uç) ya da tek dokunur (sunucu TAPH ATR'lik bölge kurar).
//  Tek istek `POST /sefer/:id/tur {kalip: "bolge", karar: {cizim: {a, b,
//  dokunus}}}`; bölgeyi sunucu kilitler (kapanmış 5m mumla ATR, dönüş sayısı,
//  taraf), 24 saat izler ve gerçek mumla puanlar: BEKLİYOR · PUANLANIYOR ·
//  TUTTU · KIRILDI · TEPKİSİZ · SINANMADI · VOID (KARAR 140: bir dakikanın fiyat
//  kaydı yoksa yalnız o dakikaya uzanan bölge; puan yok). Tur = 3 bölge; turu
//  sunucu seçer.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1 · T16) ═════════════
//  İstemcinin ürettiği tek şey çizimin iki fiyatıdır: dokunuşun dikey konumu
//  grafik motorunun KENDİ ölçeğiyle fiyata çevrilir (`SKGrafikCevirici`, LWC
//  `coordinateToPrice`). Bant y0–y1, taraf, durum, dönüş sayısı, puanlanan
//  kapanış, geri sayım (`bitisMs`), karne — hepsi sunucunun
//  (`gorunurDurum.bolgeler` · `sonuc.bolgeler`). Ret nedeni `details.neden`
//  (`SKTrainHatasi.bolgeReddi`) → `p04.ret.*`. Alan yoksa satır çizilmez.
//
//  ═══ İSTEK YOK ════════════════════════════════════════════════════════════
//  Bu görünüm sunucuya kendisi sormaz; tek eylemi `baglam.turAc`. Bölgelerin
//  durumunu oynatıcının sefer ritmi getirir (`SKDersOynatici.tazelemeRitmi`,
//  yalnız ekran görünür + uygulama öndeyken — T12; süren tur varken 15 sn).
//  Geri sayım `TimelineView` gösterimidir, istek atmaz.
//
//  ═══ OTURUM ═══════════════════════════════════════════════════════════════
//  Yerel durum (meşgul, gönderilen bant, ret satırı) sefer kimliğine bağlıdır;
//  sürükleme taslağı `@GestureState` — hareket bitince/iptalde kendisi düşer.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Çizim basışı `action`·`.light` · kabul edilen kilit `tradeOpen`·`.medium`
//  (işlem değil ama karar anı; Blok 535-a d1, `SKTrainRolSunum.kabulSesi`) · ret
//  `error` — üçü oynatıcının `turAc`ında çalar (burada çift çalmaz). Okuma hatası
//  şeritte (dokununca yeniden sorar). Yeni ses dosyası yok.
//
//  ═══ OLAY GERİ BİLDİRİMİ (R3 I3 · Brif 545 · KARAR 143) ═══════════════════
//  Önceki okumaya göre yeni durum/`touchT`/`resT` (`SKBolgeSunum.yeniOlaylar`):
//  tost (`SKTrainToast`, sunucunun `olay` cümlesi, 4,5 sn) + bölge satırında
//  vuruş (1,2 s × 2; hareket kapalı/Reduce Motion → tek renk geçişi) + katalog
//  sesi (değdi `tradeOpen`·`.medium` · tuttu `win`·`.successPop` · kırıldı
//  `loss`·`.warning` · tepkisiz/sınanmadı/void `dismiss`·`.light`). Bir kez:
//  açılışta eski olay çalmaz, ikinci okuma tekrar etmez, turu kapatan okumada
//  ses oynatıcının tur sesine bırakılır (çift yok). Bant (izlenen .16 · biten
//  .10), taslak (kesik [4,3] + «DESTEK?»), OFFLINE çizim kilidi örtüsü,
//  yakınlık çubuğu (`uzaklik.atr`/FAR · `bestAtr`/AWAY), K3 odak kartı, boş
//  liste, K4 BOY/ARA tablosu — kurallar `SKBolgeSunum`'da (saf, nöbetli).
//

import SwiftUI

struct SKKalipBolge: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .bolge
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var cizimHatasi: SKTrainHatasi?
    /// Sürüklenen taslak — grafik içi dikey konumlar (pt); sunucuya giden fiyat değil.
    /// `@GestureState`: parmak kalkınca ya da hareket iptal olunca (sistem, kaydırma)
    /// kendiliğinden düşer — amber taslak asılı kalmaz.
    @GestureState private var taslak: Taslak?
    /// Bırakılan çizim — istek sürerken gösterilen bant; istek bitince düşer.
    @State private var gonderilen: Taslak?
    @State private var cevirici = SKGrafikCevirici()
    /// Olay farkının önceki okuması (bu görünümün; açılışta `nil` → eski olay çalmaz).
    @State private var oncekiIz: [SKBolgeSunum.Iz]?
    @State private var toast: SKTrainToastIcerigi?
    /// Vuruşu süren bölge + başlangıç anı.
    @State private var vurus: (id: String, an: Date)?
    /// Taslak tarafı için canlı fiyatın grafikteki y'si (sürükleme başında bir kez sorulur).
    @State private var canliY: CGFloat?
    @State private var soket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value
    @Environment(\.accessibilityReduceMotion) private var hareketiAzalt

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if let s = sembol {
                SKTrainGrafigi(sembol: s, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler), cizgiler: cizgiler,
                               bantlar: bantlar, cevirici: cevirici)
                    .overlay { cizimKatmani }
                    .overlay(alignment: .top) { SKTrainToast(icerik: $toast).padding(.top, normalizeHeight(12)) }
            }
            if let z = SKBolgeSunum.odak(acikBolgeler) {
                odakKarti(z)
            }
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    durumSatiri
                    if acikBolgeler.isEmpty, baglam.sefer.durum == .acik {
                        bosListe
                    }
                    ForEach(acikBolgeler) { z in
                        bolgeSatirlari(z)
                            .padding(.vertical, normalizeHeight(7))
                            .padding(.horizontal, normalizeWidth(10))
                            .overlay(vurusKenari(z.id))
                    }
                    bekleyenKarakter
                    ipucuSatirlari
                    hataSatiri
                }
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            mesgul = false
            cizimHatasi = nil
            gonderilen = nil
            oncekiIz = nil
            toast = nil
            vurus = nil
        }
        .onAppear { oncekiIz = izler }
        .onChange(of: izler) { _, yeni in olaylariSoyle(yeni) }
        .onReceive(RealTimeCenter.shared.service.statePublisher.removeDuplicates().receive(on: DispatchQueue.main)) { soket = $0 }
    }

    // MARK: - Sunucunun bölgeleri

    /// Ders sabiti `SYM` (sunucunun izlediği tek sembol); yoksa grafik çizilmez.
    private var sembol: String? {
        guard case .metin(let s) = baglam.ders.sabitler["SYM"]?.deger ?? .yok else { return nil }
        return SKTerminalBeslemeSaati.temizle(s)
    }

    /// Süren P04 turu (3 bölgesi dolmamış ya da puanlanıyor).
    private var surenTur: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .bolge && !$0.durum.bittiMi }
    }

    /// Süren turun görünür durumu (bölgeler + son taze fiyat `canli`).
    private var gorunur: SKTrainBolgeGorunurDurumu? {
        surenTur.flatMap { SKTrainBolgeGorunurDurumu($0.gorunurDurum) }
    }

    /// Süren turun bölgeleri — sunucunun `n` sırasıyla.
    private var acikBolgeler: [SKTrainBolgeGorunurDurumu.Bolge] {
        gorunur?.bolgeler ?? []
    }

    /// Bantların bölge listesi: süren turun bölgeleri + önceki P04 turlarının (sonucu grafik penceresinde kalanlar).
    private var tumBolgeler: [SKTrainBolgeGorunurDurumu.Bolge] {
        baglam.sefer.turlar.filter { $0.kalip == .bolge }
            .flatMap { SKTrainBolgeGorunurDurumu($0.gorunurDurum)?.bolgeler ?? [] }
    }

    /// Grafikteki bantlar (pilot `plot` :480-500): izlenen taraf rengi .16 · sonuçlanmış/void soluk .10.
    private var bantlarSunum: [SKBolgeSunum.Bant] {
        let sn = SKTrainGrafikSunum.aralik(baglam.ders.sabitler).flatMap(SKTrainGrafikSunum.aralikSaniye)
        let bas = SKBolgeSunum.pencereBasMs(simdiMs: SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000,
                                            aralikSn: sn, mumSayisi: SKTrainGrafigi.mumSayisi)
        return SKBolgeSunum.bantlar(tumBolgeler, pencereBasMs: bas)
    }

    private var bantlar: [SKTrainBandi] {
        bantlarSunum.map { SKTrainBandi(id: $0.id, ust: $0.ust, alt: $0.alt, renkHex: Self.bantHex($0.rol), dolguOpakligi: $0.dolgu) }
    }

    /// Bantların kenarı (pilot düz kenar, .8) + puanlanan bölgenin tutma eşiği (pilot veri kesik [2,3]).
    private var cizgiler: [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        let adlar = Dictionary(tumBolgeler.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        for b in bantlarSunum {
            let renk = Self.bantHex(b.rol)
            let ad = adlar[b.id].map(Self.ad) ?? ""
            c.append(SKFiyatCizgisi(id: "train.bolge.\(b.id).ust", fiyat: b.ust, renkHex: renk, stil: .duz, baslik: ad))
            c.append(SKFiyatCizgisi(id: "train.bolge.\(b.id).alt", fiyat: b.alt, renkHex: renk, stil: .duz, baslik: ""))
        }
        for z in acikBolgeler where z.st == .eval {
            c.append(SKFiyatCizgisi(id: "train.bolge.\(z.id).esik", fiyat: z.tutmaEsigi, renkHex: SKTemaHex.veri, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p04.tutmaEsigi", value: "HELD IF IT REACHES")))
        }
        return c
    }

    private static func bantHex(_ r: SKBolgeSunum.BantRolu) -> String {
        switch r {
        case .destek: return SKTemaHex.veri
        case .direnc: return SKTemaHex.zarar
        case .soluk: return SKTemaHex.soluk
        case .taslak: return SKTemaHex.amber
        }
    }

    // MARK: - Olay geri bildirimi (KARAR 143)

    /// Seferin bütün P04 bölgelerinin izi — tur kapanışı da farka girer (çift ses kuralı).
    private var izler: [SKBolgeSunum.Iz] {
        baglam.sefer.turlar.filter { $0.kalip == .bolge }.flatMap { t in
            (SKTrainBolgeGorunurDurumu(t.gorunurDurum)?.bolgeler ?? []).map {
                SKBolgeSunum.Iz(id: $0.id, turId: t.id, st: $0.st, touchT: $0.touchT, resT: $0.resT, turBitti: t.durum.bittiMi)
            }
        }
    }

    private func olaylariSoyle(_ yeni: [SKBolgeSunum.Iz]) {
        let olaylar = SKBolgeSunum.yeniOlaylar(eski: oncekiIz, yeni: yeni)
        oncekiIz = yeni
        guard let son = SKBolgeSunum.toastOlayi(olaylar) else { return }
        if let z = tumBolgeler.first(where: { $0.id == son.bolgeId }),
           let metin = z.olay?.metin(baglam.ders.sonucCumleleri) {
            RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: z.id + "·" + son.olay.rawValue, metin: metin) }
        }
        vurus = (son.bolgeId, Date())
        if let o = SKBolgeSunum.calinacak(olaylar) { Self.cal(o) }
    }

    /// Olay sesinin TEK noktası (katalog; yeni dosya yok).
    @MainActor static func cal(_ o: SKBolgeSunum.Olay) {
        let s = SKBolgeSunum.ses(o)
        let h: HapticEvent
        switch s.haptik {
        case .medium: h = .medium
        case .successPop: h = .successPop
        case .warning: h = .warning
        case .light: h = .light
        }
        switch s.ses {
        case .tradeOpen: SFXManager.shared.playEnhanced(ActionSound.tradeOpen, haptic: h)
        case .win: SFXManager.shared.playEnhanced(ActionSound.win, haptic: h)
        case .loss: SFXManager.shared.playEnhanced(ActionSound.loss, haptic: h)
        case .dismiss: SFXManager.shared.play(.dismiss, haptic: h)
        }
    }

    /// Pilot `.zr` kenarı (çizgi, köşe 8) — olay anında amber vuruş.
    @ViewBuilder
    private func vurusKenari(_ id: String) -> some View {
        let sekil = RoundedRectangle(cornerRadius: normalize(8))
        if let v = vurus, v.id == id {
            switch SKBolgeSunum.vurusKipi(hareketAcik: EffectsSettings.motionOn, hareketiAzalt: hareketiAzalt) {
            case .ikiVurus:
                TimelineView(.animation(paused: false)) { an in
                    let p = SKBolgeSunum.vurusAmberi(gecen: an.date.timeIntervalSince(v.an)) ?? 0
                    sekil.stroke(Color.rdlCizgi, lineWidth: 1)
                        .overlay(sekil.stroke(Color.rdlAmber.opacity(p), lineWidth: 1))
                }
                .task(id: v.an) { await vurusuBitir(v.an) }
            case .tekGecis:
                sekil.stroke(Color.rdlAmber, lineWidth: 1)
                    .task(id: v.an) { await vurusuBitir(v.an) }
            }
        } else {
            sekil.stroke(Color.rdlCizgi, lineWidth: 1)
        }
    }

    /// Vuruşun süresi dolunca kenar çizgiye döner (tek geçiş `RDLMotion.state`, renk — yol almaz).
    private func vurusuBitir(_ an: Date) async {
        try? await Task.sleep(for: .seconds(SKBolgeSunum.vurusSuresi * Double(SKBolgeSunum.vurusTekrari)))
        guard !Task.isCancelled, vurus?.an == an else { return }
        withAnimation(RDLMotion.honest(RDLMotion.state, travel: false)) { vurus = nil }
    }

    // MARK: - Çizim (sürükle · dokun)

    /// Grafiğin üstünde dokunuş yüzeyi: sürüklerken taslak bant, bırakınca tek istek.
    private var cizimKatmani: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
            if let t = taslak ?? gonderilen {
                let kenar = StrokeStyle(lineWidth: 1, dash: SKBolgeSunum.taslakDeseni.map { CGFloat($0) })
                Rectangle()
                    .fill(Color.rdlAmber.opacity(SKBolgeSunum.dolguTaslak))
                    .overlay(alignment: .top) { YatayCizgi().stroke(Color.rdlAmber, style: kenar).frame(height: 1) }
                    .overlay(alignment: .bottom) { YatayCizgi().stroke(Color.rdlAmber, style: kenar).frame(height: 1) }
                    .frame(maxWidth: .infinity)
                    .frame(height: max(2, abs(t.son - t.bas)))
                    .offset(y: min(t.bas, t.son))
                    .allowsHitTesting(false)
                if let taraf = SKBolgeSunum.taslakTarafiY(bas: Double(t.bas), son: Double(t.son), canliY: canliY.map(Double.init)) {
                    Text(verbatim: Self.tarafMetni(taraf) + "?")
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlAmber)
                        .skTekSatir()
                        .padding(.leading, normalizeWidth(4))
                        .offset(y: max(0, min(t.bas, t.son) - normalizeHeight(14)))
                        .allowsHitTesting(false)
                }
            }
            if kilitli {
                kilitOrtusu
            }
        }
        // `highPriorityGesture`: oynatıcı `ScrollView` içinde — düz `.gesture` dikey
        // sürüklemeyi kaydırmaya kaptırır, `onEnded` gelmez (emsal SKKokKatmani tost).
        .highPriorityGesture(
            DragGesture(minimumDistance: 0)
                .updating($taslak) { d, durum, _ in
                    guard !mesgul, !kilitli else { return }
                    durum = Taslak(bas: d.startLocation.y, son: d.location.y)
                }
                .onEnded { d in
                    guard !mesgul, !kilitli else { return }
                    let t = Taslak(bas: d.startLocation.y, son: d.location.y)
                    gonderilen = t
                    Task { await ciz(t) }
                }
        )
        .onChange(of: taslak == nil) { _, bos in
            guard !bos else { return }
            Task {
                if let f = canliFiyat { canliY = await cevirici.y(f) } else { canliY = nil }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(kilitli ? Self.kilitMetni
                                 : AppLocale.t("sk.train.p04.ciz", value: "Drag up or down on the chart to draw a zone.")))
    }

    /// Sunucunun son taze fiyatı (süren turun `canli`'si).
    private var canliFiyat: Double? { gorunur?.canli?.fiyat }

    /// Pilot `canDraw` / `gOrtu`: canlı veri yokken çizim kilitli — süren turda sunucunun taze fiyatı yoksa ya da
    /// canlı akış bağlı değilse. Sefer açık değilse kilit örtüsü yok (çizim zaten kapalı, satır şeritte).
    private var kilitli: Bool {
        guard baglam.sefer.durum == .acik else { return false }
        return SKBolgeSunum.cizimKilitli(canliVar: surenTur == nil || canliFiyat != nil, grafikCevrimdisi: soket != .connected)
    }

    static var kilitMetni: String {
        AppLocale.t("sk.train.p04.kilit", value: "OFFLINE. Drawing is locked until live data returns.")
    }

    /// Pilot `.tel .perde` + `gOrtuT` (P04-T013:528-531): yarı saydam örtü + tek satır.
    private var kilitOrtusu: some View {
        ZStack {
            Color.black.opacity(0.5)
            Text(verbatim: Self.kilitMetni)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(16))
        }
        .allowsHitTesting(false)
    }

    /// Taslağın iki ucu → grafik ölçeğinden fiyat → `POST /sefer/:id/tur`. Çeviri
    /// olmazsa (grafik henüz çizilmedi, OFFLINE) istek atılmaz.
    private func ciz(_ t: Taslak) async {
        guard !mesgul else { return }
        mesgul = true
        defer {
            mesgul = false
            gonderilen = nil
        }
        let dokunus = abs(t.son - t.bas) < Self.dokunusPayi
        guard !kilitli else { return }
        guard let a = await cevirici.fiyat(t.bas), a > 0 else { return }
        var b = a
        if !dokunus {
            guard let son = await cevirici.fiyat(t.son), son > 0 else { return }
            b = son
        }
        cizimHatasi = await baglam.turAc(["cizim": .nesne(["a": .sayi(a), "b": .sayi(b), "dokunus": .mantik(dokunus)])])
    }

    // MARK: - Kart satırları

    /// Sunucu bölge izliyorsa «izleniyor»; okuma hatasında (ritim durdu) denmez — sebebin tek satırı
    /// şerittedir, dokununca yeniden sorar (Blok 535-a rol 5, kartta ikinci kopya yok).
    @ViewBuilder
    private var durumSatiri: some View {
        if baglam.okumaHatasi == nil, acikBolgeler.contains(where: { $0.st.aktif }) {
            Text(AppLocale.t("sk.train.p04.izliyor", value: "WATCHING YOUR ZONES"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    /// Bir bölge: ad · durum rozeti · taraf + bant · önceki dönüş · geri sayım ya da puanlama.
    private func bolgeSatirlari(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> some View {
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                SKRozet(metin: Self.ad(z), renk: Self.tarafRengi(z.side), bicim: .dolgu)
                Text(verbatim: Self.tarafMetni(z.side))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                SKRozet(metin: Self.durumMetni(z.st), renk: Self.durumRengi(z.st), nokta: z.st.aktif)
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.bolge", Self.ad(z)),
                             deger: SKSanalDolar.fiyat(z.y0, dil: dil) + " – " + SKSanalDolar.fiyat(z.y1, dil: dil),
                             degerRengi: Self.tarafRengi(z.side))
            Text(AppLocale.t("sk.train.p04.donus", SKSayi.sayi(Double(z.turns), hane: 0, dil: dil)))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            canliSatirlari(z)
            // Blok 534-d1 · D2: bölgenin cümlesi (Server `olay` = `bolgeOlayCumlesi`, pilot `toast(z)`
            // P04-T013:560-567); sonuçlanan bölgede şablon dersin `sonucCumleleri`nde, puanlanan/VOID bölgede
            // (Blok 536-i · KARAR 140) `train:` i18n kataloğunda; değer sunucunun. Yoksa satır yok.
            if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {
                Text(verbatim: olay)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if z.st == .wait {
                kalanSure(Self.an(z.bitisMs))
            } else if z.st == .eval, let n = z.closes, let k = baglam.ders.sabitler["K"]?.deger.sayi {
                Text(AppLocale.t("sk.train.p03.puan", SKSayi.sayi(Double(n), hane: 0, dil: dil), SKSayi.sayi(k, hane: 0, dil: dil)))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

    /// Blok 534-c · pilot P04-T013:595–615: bekleyen bölgede İLK DEĞMEYE UZAKLIK (taze fiyat
    /// yoksa OFFLINE); puanlanan bölgede DEĞDİ + KENARDAN UZAKLAŞMA (sunucunun `bestAtr`ı / `AWAY`);
    /// izlenen bölgede TUTMA EŞİĞİ · KIRILMA KAPANIŞI — hepsi sunucunun fiyatı, istemci eklemez.
    @ViewBuilder
    private func canliSatirlari(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> some View {
        let dil = AppLocale.paraDili
        if z.st == .wait {
            if let u = z.uzaklik {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.uzaklik", value: "DISTANCE TO FIRST TOUCH"),
                                 deger: SKSanalDolar.fiyat(u.fiyat, dil: dil) + " · " + SKSayi.carpan(u.atr, dil: dil) + " ATR",
                                 degerRengi: .rdlVeri)
                SKOlcekCubugu(oran: SKBolgeSunum.yakinlik(uzaklikAtr: u.atr, far: sabit("FAR")), rol: .veri, boyut: .orta)
            } else if gorunur?.canli == nil {
                SKTrainCanliYok()
            }
        }
        if z.st == .eval {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.degdi", value: "TOUCHED"),
                             deger: z.touchP.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—")
            if let away = baglam.ders.sabitler["AWAY"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.uzaklasma", value: "MOVE AWAY FROM THE EDGE"),
                                 deger: (z.bestAtr.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—")
                                     + " / " + SKSayi.sayi(away, hane: 2, dil: dil) + " ATR",
                                 degerRengi: .rdlAmber)
                SKOlcekCubugu(oran: SKBolgeSunum.uzaklasma(bestAtr: z.bestAtr, away: away), rol: .amber, boyut: .orta)
            }
        }
        if z.st.aktif {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.tutmaEsigi", value: "HELD IF IT REACHES"),
                             deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.kirilmaKapanisi", value: "BROKEN IF A CLOSE PASSES"),
                             deger: SKSanalDolar.fiyat(z.kirilmaKapanisi, dil: dil))
        }
    }

    private func sabit(_ k: String) -> Double? { baglam.ders.sabitler[k]?.deger.sayi }

    /// K3 odak kartı (pilot `renderF3` :589-612): puanlanan → son sonuçlanan → en yakın bekleyen; büyük değer +
    /// büyük ölçek çubuğu. Sayılar sunucunun (`uzaklik` · `bestAtr`); ölçek sabitleri dersin FAR · AWAY'i.
    private func odakKarti(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> some View {
        let dil = AppLocale.paraDili
        return SKYuzeyKarti(baslik: Self.ad(z) + " · " + Self.tarafMetni(z.side),
                            rozet: SKRozet(metin: Self.durumMetni(z.st), renk: Self.durumRengi(z.st), nokta: z.st.aktif)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                if z.st == .wait {
                    Text(AppLocale.t("sk.train.p04.uzaklik", value: "DISTANCE TO FIRST TOUCH"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: z.uzaklik.map { SKSayi.sayi($0.atr, hane: 2, dil: dil) + " ATR · " + SKSanalDolar.fiyat($0.fiyat, dil: dil) } ?? "—")
                        .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlVeri).skTekSatir()
                    SKOlcekCubugu(oran: SKBolgeSunum.yakinlik(uzaklikAtr: z.uzaklik?.atr, far: sabit("FAR")), rol: .veri, boyut: .buyuk)
                } else {
                    Text(AppLocale.t("sk.train.p04.uzaklasma", value: "MOVE AWAY FROM THE EDGE"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: (z.bestAtr.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—") + " / "
                         + (sabit("AWAY").map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—") + " ATR")
                        .rdlYazi(.buyukDeger).monospacedDigit()
                        .foregroundStyle(z.st == .held ? Color.rdlKazanc : Color.rdlAmber).skTekSatir()
                    SKOlcekCubugu(oran: SKBolgeSunum.uzaklasma(bestAtr: z.bestAtr, away: sabit("AWAY")),
                                  rol: z.st == .held ? .kazanc : .amber, boyut: .buyuk)
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.degdi", value: "TOUCHED"),
                                     deger: z.touchP.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—")
                }
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.tutmaEsigi", value: "HELD IF IT REACHES"),
                                 deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.kirilmaKapanisi", value: "BROKEN IF A CLOSE PASSES"),
                                 deger: SKSanalDolar.fiyat(z.kirilmaKapanisi, dil: dil))
            }
        }
    }

    /// Pilot `.bos` (P04-T013:39, :552): kesikli çerçeve, başlık + tek satır.
    private var bosListe: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("sk.train.p04.bos.baslik", value: "NO ZONES YET"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(AppLocale.t("sk.train.p04.bos.metin", value: "Your locked zones and their distance to price show here."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(18))
        .padding(.horizontal, normalizeWidth(12))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
    }

    /// Orkestra eki 543 K2 · KARAR 141: cümle gelene dek bekleyen karakter satırı (pilot P04-T013:689) — tek bileşen
    /// `SKKarakterSatiri`. Sayı sınanmış bölge SAYIMI (sunucunun durumları); cümle gelince satır düşer.
    @ViewBuilder
    private var bekleyenKarakter: some View {
        let cumle = (baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi ?? []
        if baglam.sefer.durum == .acik, cumle.isEmpty {
            let sinanan = tumBolgeler.filter { [.held, .broken, .flat].contains($0.st) }.count
            SKKarakterSatiri(metin: AppLocale.t("sk.train.p04.karakter.bekliyor",
                                                SKSayi.sayi(Double(sinanan), hane: 0, dil: AppLocale.paraDili)))
        }
    }

    /// SINANMADI'ya geri sayım — sunucunun `bitisMs`i (istemci saat toplamaz); yalnız gösterim.
    private func kalanSure(_ bitis: Date?) -> some View {
        TimelineView(CountdownSchedule(deadline: bitis)) { an in
            // Blok 535-a: geri sayım bir DEĞERDİR (P02'deki aynı anahtar gibi `.satirMetni`); rengi Train'in tek eşiği.
            Text(AppLocale.t("sk.train.p04.kalanSure", SKM3Bicim.kalan(bitis, simdi: SKTrainZaman.simdi(an.date))))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis?.timeIntervalSince(SKTrainZaman.simdi(an.date))))
                .skTekSatir()
        }
    }

    /// Nasıl çizilir — pilotun iki sözü; dokunuş boyu ders sabiti `TAPH` (ATR katı).
    @ViewBuilder
    private var ipucuSatirlari: some View {
        if baglam.sefer.durum == .acik {
            Text(AppLocale.t("sk.train.p04.ciz", value: "Drag up or down on the chart to draw a zone."))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
            if let taph = baglam.ders.sabitler["TAPH"]?.deger.sayi {
                Text(AppLocale.t("sk.train.p04.dokun", SKSayi.sayi(taph, hane: 0...2, dil: AppLocale.paraDili)))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
            }
        }
    }

    @ViewBuilder
    private var hataSatiri: some View {
        if let h = cizimHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    private var rozet: SKRozet? {
        guard baglam.sefer.durum == .acik else { return nil }
        guard surenTur != nil else {
            return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlSoluk)
        }
        return SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    // MARK: - Parçalar (karne de kullanır)

    /// Dokunuş ile sürükleme arasındaki eşik (pt) — dokunuş yüzeyinin payı, fiyat değil.
    private static let dokunusPayi: CGFloat = 6

    /// Pilot `zname`: taraf + seferdeki sıra (R2) — sunucunun iki alanı yan yana.
    static func ad(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> String {
        z.side.rawValue + "\(z.n)"
    }

    static func tarafMetni(_ t: SKTrainBolgeTarafi) -> String {
        switch t {
        case .S: return AppLocale.t("sk.train.p04.taraf.S", value: "SUPPORT")
        case .R: return AppLocale.t("sk.train.p04.taraf.R", value: "RESISTANCE")
        }
    }

    static func tarafRengi(_ t: SKTrainBolgeTarafi) -> Color {
        t == .S ? .rdlVeri : .rdlZarar
    }

    /// Söz ve rol tek tabloda (`SKTrainBolgeDurumu.metinAnahtari` · `.rol`; Blok 536-i VOID dahil).
    static func durumMetni(_ d: SKTrainBolgeDurumu) -> String {
        AppLocale.t(d.metinAnahtari.0, value: d.metinAnahtari.1)
    }

    static func durumRengi(_ d: SKTrainBolgeDurumu) -> Color {
        d.rol.renk
    }

    /// Sunucunun ms anı → `Date` (birim çevirisi; toplama yok).
    private static func an(_ ms: Double?) -> Date? {
        ms.map { Date(timeIntervalSince1970: $0 / 1000) }
    }
}

/// Sürüklemenin iki dikey ucu (grafik içi pt).
private struct Taslak: Equatable {
    let bas: CGFloat
    let son: CGFloat
}

/// Taslağın kesik kenarı — yatay tek çizgi (pilot `setLineDash([4,3])`).
private struct YatayCizgi: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.midY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        return p
    }
}

// MARK: - Kapanan tur karnesi (P04)

/// Kapanan P04 turunun bölgeleri — sunucunun `sonuc.bolgeler`i (`bolgeTurKarnesi`): pilot K4 tablosu
/// (P04-T013:653-656) BÖLGE · BOY · ARA · DÖN. · SONUÇ; boy/ara kilitteki ATR katı (`wAtr`/`dAtr`, sunucunun).
/// `SKKarne`nin tur bölümünde, brüt/ücret/net sırasının üstünde.
struct SKBolgeKarnesi: View {
    let tur: SKTrainTurDTO

    var body: some View {
        let satirlar = (tur.sonuc?["bolgeler"]?.dizi ?? []).compactMap(Satir.init)
        if !satirlar.isEmpty {
            let dil = AppLocale.paraDili
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Grid(alignment: .leading, horizontalSpacing: normalizeWidth(6), verticalSpacing: normalizeHeight(6)) {
                    GridRow {
                        baslik("sk.train.p04.tablo.bolge", "ZONE")
                        baslik("sk.train.p04.tablo.boy", "TALL")
                        baslik("sk.train.p04.tablo.ara", "GAP")
                        baslik("sk.train.p04.tablo.donus", "TURNS").gridColumnAlignment(.trailing)
                        baslik("sk.train.p04.tablo.sonuc", "RESULT").gridColumnAlignment(.trailing)
                    }
                    ForEach(satirlar) { s in
                        GridRow {
                            SKRozet(metin: s.ad, renk: SKKalipBolge.tarafRengi(s.side), bicim: .dolgu)
                            hucre(s.wAtr.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—")
                            hucre(s.dAtr.map { SKSayi.sayi($0, hane: 1, dil: dil) } ?? "—")
                            hucre(SKSayi.sayi(Double(s.turns), hane: 0, dil: dil))
                            Text(verbatim: SKKalipBolge.durumMetni(s.st))
                                .rdlYazi(.etiket)
                                .foregroundStyle(SKKalipBolge.durumRengi(s.st))
                                .skTekSatir()
                        }
                    }
                }
                Text(AppLocale.t("sk.train.p04.tablo.not", value: "TALL · GAP IN ATR AT LOCK"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

    private func baslik(_ anahtar: String, _ en: String) -> some View {
        Text(AppLocale.t(anahtar, value: en)).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
    }

    private func hucre(_ m: String) -> some View {
        Text(verbatim: m).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
    }

    /// `bolgeTurKarnesi.bolgeler[]` satırı — şekli tutmazsa atlanır; boy/ara yoksa «—».
    private struct Satir: Identifiable {
        let ad: String
        let side: SKTrainBolgeTarafi
        let st: SKTrainBolgeDurumu
        let turns: Int
        let wAtr: Double?
        let dAtr: Double?
        var id: String { ad }

        init?(_ h: SKHamJSON) {
            guard case .metin(let ad) = h["ad"], case .metin(let s) = h["side"], let side = SKTrainBolgeTarafi(rawValue: s),
                  case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d), let turns = h["turns"].sayi else { return nil }
            self.ad = ad
            self.side = side
            self.st = st
            self.turns = Int(turns)
            wAtr = h["wAtr"].sayi
            dAtr = h["dAtr"].sayi
        }
    }
}
