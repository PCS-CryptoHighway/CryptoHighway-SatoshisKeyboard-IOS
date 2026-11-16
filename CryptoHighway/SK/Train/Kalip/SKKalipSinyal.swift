//
//  SKKalipSinyal.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `sinyal-seferi` (P02) — TI-3b
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  P02 "Riskini seç, 30 işleme dayan": kural sabit ve yazılı (20 mum kırılımı,
//  15m), yönü ve zamanı SUNUCU seçer; oyuncunun tek kararı stop olursa
//  bakiyesinden ne kadar gideceği (% risk). Bu dosya dört parçayı çizer:
//   · SİNYAL ŞERİDİ — açık teklif (yön · sembol · canlı fiyat · kuralın
//     girdileri `sinyal.kural`dan, KARAR 5) ya da açık işlem ya da
//     "bekliyor"; GİRİŞ SINIRI geri sayımı (`kisiselBitis`).
//   · KARAR KARTI — risk çipleri ve her çipin sayıları SUNUCUDAN
//     (`GET /sinyaller` › `onizleme[]` · `risk`); kişisel giriş sınırı
//     seçenekleri (≥ 5 ölçümden sonra) ya da ölçüm cümlesi; kişisel süre
//     (`kisiselSure`, `SKKisiselSureSatiri`); giriş tuşu.
//   · NULL (Server e77dfac5): ders sabitleri okunamazsa `risk` ve
//     `olcum.gereken` `nil` → çip yok, ölçüm cümlesi yok; `kisiselSure`
//     5 ölçümden önce `nil` → satır yok. Uydurma 0 yok (`sk_train_guard` T10).
//   · KAÇIRMA DEFTERİ — seferin `KACIRILDI_GECERLI` / `KACIRILDI_HATA`
//     turları (KARAR 14 a: uzaktayken kaçan hataya sayılmaz).
//  Tur açılmaz: P02'de teklifi sunucu kurar (`istemciTurAcamaz`); giriş
//  `POST /tur/:id/karar {riskYuzde, kesme?}` = `baglam.kararVer`.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ═══════════════════
//  Stop/hedef fiyatı, boyut, stop'ta ve hedefte net, ücret, kaldıraç katı —
//  hepsi `SKTrainP02OnizlemeDTO`dan. İstemci çip uydurmaz: çizilen çip
//  yalnız önizlemesi gelen çiptir (serbest kaydırıcı YOK — sunucu yalnız
//  çiplerin sayısını verir). Tek dönüşüm BİRİM çevirisidir: defter sayısı
//  cent (P1X) → `SKSanalDolar` $ alır (`dolar(_:)`, o dosyanın kuralı).
//
//  ═══ "GÖRÜLDÜ" SÖZLEŞMESİ (sinyal.service.ts (2)) ═════════════════════════
//  `GET /sinyaller` pencere içindeki teklifi "görüldü" damgalar; pencere
//  dolarsa tur KACIRILDI_HATA olur. Bu yüzden uç YALNIZ uygulama öndeyken
//  ve bu görünüm ekrandayken sorulur (`.task(id: gorunur && onde)` —
//  görünüm kalkınca ya da uygulama arkaya gidince döngü iptal olur).
//  ⚠ Blok 527 ölçümü: `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep
//  `.background` (öndeyken de) → eski `sahne == .active` kapısıyla döngü HİÇ
//  dönmüyordu (`GET /sinyaller` atılmıyordu). Ön plan bildirimden okunur.
//
//  ═══ BİLEREK ÇİZİLMEYEN ══════════════════════════════════════════════════
//  · "Sinyal başına push" anahtarı (plan §4 K-2: Server'da ayar deposu yok).
//  · Kapanan turun karnesi/defteri — TI-2 (`SKDefter` · `SKKarne`); KAPANDI
//    sesi (`win`/`loss`) orada çalar, burada çift çalmasın.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Giriş tuşu `action`·`.light` · işlem açıldı `tradeOpen`·`.medium` · 400
//  INVALID_DECISION `error` — üçü oynatıcının `kararVer`inde (Blok 535-a rol 4,
//  `SKTrainRolSunum`; burada çift çalmaz) · ekrandayken yeni kaçırma `dismiss`
//  (oyuncu hatası değil).
//

import SwiftUI

struct SKKalipSinyal: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .sinyalSeferi
    let baglam: SKKalipBaglami

    /// Ekranda mı + uygulama önde mi (bildirim; `\.scenePhase` burada hep `.background`).
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active
    /// `nil` = henüz sorulmadı (soruluyor).
    @State private var sinyaller: [SKTrainAcikSinyalDTO]?
    @State private var okumaHatasi: SKTrainHatasi?
    /// Son okumanın anı — geri sayım `kalanMs`ten (sunucu saati), cihaz saatine bağlanmaz.
    @State private var okunduAn = Date()
    @State private var secilenRisk: Double?
    @State private var secilenKesme: String?
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // 544 denetimi K2: grafik teklif gelip gidince YENİDEN KURULMAZ (her teklifte yeni WKWebView 22–31 ms ana iş
            // parçacığı). Sembol dersin `SYM` sabitinden sabit kalır; teklif/işlem yalnız çizgileri (veriyi) değiştirir.
            if let s = grafikSembolu {
                SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler),
                               cizgiler: kanalCizgileri + islemCizgileri)
            }
            serit
            SKP02MiniSeferKarti(sefer: baglam.sefer, toplam: SKP02Sunum.toplam(baglam.ders.sabitler))
            #if DEBUG
            if let o = SKP02Onizleme.secim { onizlemeBolumu(o) }
            #endif
            if let teklif {
                kararKarti(teklif)
            }
        }
        .task(id: gorunur && onde) { await dongu() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .onChange(of: kacanlar.map(\.id)) { eski, yeni in
            if yeni.count > eski.count { SFXManager.shared.playEnhanced(SFX.dismiss, haptic: .light) }
        }
    }

    // MARK: - Durum

    /// Bu dersin açık teklifi (tek işlem/teklif kuralı → en çok bir).
    private var teklif: SKTrainAcikSinyalDTO? {
        sinyaller?.first { $0.sinyal.dersId == baglam.ders.id }
    }

    /// Sunucunun yönettiği açık işlem (oyuncu girdi; çıkışı sunucu yapar).
    private var acikIslem: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .sinyalSeferi && $0.durum == .acik }
    }

    /// R3-PLAN (b)/(f) · Blok 544: açık teklifin kanal tepe/dip'i grafikte veri kesik
    /// (yalnız sunucunun `kural`ındaki sayılar; gelmeyen çizilmez).
    private var kanalCizgileri: [SKFiyatCizgisi] {
        #if DEBUG
        if let s = grafikSembolu, let o = SKP02Onizleme.cizgiler(s) { return o }
        #endif
        guard let k = teklif?.sinyal.kural else { return [] }
        return [("kanalTepe", "sk.train.p02.kural.kanalTepe"), ("kanalDip", "sk.train.p02.kural.kanalDip")].compactMap { alan, anahtar in
            k[alan]?.sayi.map { SKFiyatCizgisi(id: "train.p02.\(alan)", fiyat: $0, renkHex: SKTemaHex.veri, stil: .kesik, baslik: AppLocale.t(anahtar)) }
        }
    }

    /// Grafiğin sembolü: teklif → açık işlem → dersin `SYM` sabiti (teklif yokken de grafik ayakta, kimliği sabit).
    private var grafikSembolu: String? {
        if let s = teklif?.sinyal.sembol ?? acikIslem?.sembol { return s }
        if case .metin(let s) = baglam.ders.sabitler["SYM"]?.deger ?? .yok { return s }
        return nil
    }

    /// R3 I6: açık işlemde giriş veri · TP amber · SL zarar (Train'in tek seviye tablosu `SKTrainRolSunum`);
    /// fiyatlar yalnız sunucunun `gorunurDurum.giris`inden.
    private var islemCizgileri: [SKFiyatCizgisi] {
        guard let t = acikIslem, let g = SKTrainP02GorunurDurumu(t.gorunurDurum)?.giris else { return [] }
        typealias R = SKTrainRolSunum
        return [R.seviyeCizgisi(.giris, g.fiyat), R.seviyeCizgisi(.tp, g.tp), R.seviyeCizgisi(.sl, g.sl)].map(R.fiyatCizgisi)
    }

    /// Kaçırma defteri — en yeni üstte.
    private var kacanlar: [SKTrainTurDTO] {
        baglam.sefer.turlar
            .filter { $0.kalip == .sinyalSeferi && ($0.durum == .kacirildiGecerli || $0.durum == .kacirildiHata) }
            .reversed()
    }

    /// Çizilecek çip = önizlemesi gelen risk; seçilmediyse oyuncunun son riski.
    private func seciliOnizleme(_ t: SKTrainAcikSinyalDTO) -> SKTrainP02OnizlemeDTO? {
        guard let l = t.onizleme else { return nil }
        guard let hedef = secilenRisk ?? t.risk?.son else { return l.first }
        return l.first { $0.riskYuzde == hedef } ?? l.first
    }

    // MARK: - Sinyal şeridi

    private var serit: some View {
        SKYuzeyKarti(baslik: "SIGNAL", dilAnahtari: "sk.cip.signal", bilgi: "train.ders.p02", rozet: seritRozeti) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                seritGovdesi
                // Blok 535-a rol 5: karar cevabının TEK satırı (oynatıcının şeridi yazmaz). Teklif kartı 409'dan sonra
                // düşebilir → satır her zaman çizilen sinyal kartında; renk 400 zarar · 409 ailesi soluk (plan §3.3).
                if let h = kararHatasi {
                    SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
                }
                if !kacanlar.isEmpty {
                    Divider().overlay(Color.rdlCizgi)
                    kacirmaDefteri
                }
            }
        }
    }

    private var seritRozeti: SKRozet? {
        switch baglam.sefer.durum {
        case .bitti: return SKRozet(metin: AppLocale.t("sk.train.durum.bitti", value: "DONE"))
        case .iflas: return SKRozet(metin: AppLocale.t("sk.train.durum.iflas", value: "BUST"), renk: .rdlZarar)
        case .void:  return SKRozet(metin: AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA"))
        case .suresiDoldu: return SKRozet(metin: AppLocale.t(SKTrainDurumSozu.suresiDoldu, value: "—"))
        case .bilinmeyen: return nil
        case .acik:
            if acikIslem != nil { return SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true) }
            if teklif != nil { return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlAmber, nokta: true) }
            return nil
        }
    }

    @ViewBuilder
    private var seritGovdesi: some View {
        if let t = teklif {
            teklifSeridi(t)
        } else if let tur = acikIslem {
            acikIslemSeridi(tur)
        } else if let h = okumaHatasi {
            SKYuzeyDurumu(metin: h.metin)
        } else if sinyaller == nil {
            SKYuzeyDurumu(metin: SKM3KokDurumu.soruluyor.metin)
        } else if baglam.sefer.durum == .acik {
            bekliyorSeridi
        }
    }

    /// Açık teklif: yön · sembol · kişisel bitişe kalan · canlı fiyat.
    private func teklifSeridi(_ t: SKTrainAcikSinyalDTO) -> some View {
        let bitis = okunduAn.addingTimeInterval(TimeInterval(t.kalanMs) / 1000)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(t.sinyal.yon)
                Text(verbatim: SKDefterSunum.kisaAd(t.sinyal.sembol))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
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
            if let c = t.canli {
                SKKotasyonSatiri(etiket: t.sinyal.sembol, deger: SKSanalDolar.fiyat(c.fiyat, dil: AppLocale.paraDili))
            } else {
                SKYuzeyDurumu(metin: SKTrainHatasi.fiyatYok.metin, renk: .rdlZarar)
            }
            kuralSatirlari(t.sinyal.kural)
        }
    }

    /// Kural açık (KARAR 5): sinyali doğuran girdiler sunucunun `kural`ından.
    /// Gelmeyen girdi çizilmez; kuralın mum sayısı yoksa blok yok.
    @ViewBuilder
    private func kuralSatirlari(_ k: [String: SKHamJSON]) -> some View {
        if let n = k["n"]?.sayi {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.train.p02.kural", Self.tam(n)), bilgi: "train.ders.p02")
                ForEach(Self.kuralGirdileri, id: \.alan) { g in
                    if let v = k[g.alan]?.sayi {
                        SKKotasyonSatiri(etiket: AppLocale.t(g.anahtar), deger: SKSanalDolar.fiyat(v, dil: AppLocale.paraDili))
                    }
                }
                if let atrDegeri = k["atr"]?.sayi, let atrN = k["atrN"]?.sayi {
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", Self.tam(atrN)), deger: SKSayi.fark(atrDegeri, referans: Self.kuralGirdileri.lazy.compactMap { k[$0.alan]?.sayi }.first, dil: AppLocale.paraDili))
                }
            }
        }
    }

    private static let kuralGirdileri: [(alan: String, anahtar: String)] = [
        ("kanalTepe", "sk.train.p02.kural.kanalTepe"),
        ("kanalDip", "sk.train.p02.kural.kanalDip"),
        ("seviye", "sk.train.p02.kural.seviye"),
        ("kapanis", "sk.train.p02.kural.kapanis"),
    ]

    /// Açık işlem: giriş dolumu (fiyat · adet · ücret) sunucunun defterinden; Blok 534-c ·
    /// `gorunurDurum.giris` stop · hedef · süre sonu geri sayımı + son taze fiyatla CANLI SONUÇ.
    private func acikIslemSeridi(_ tur: SKTrainTurDTO) -> some View {
        let g = SKTrainP02GorunurDurumu(tur.gorunurDurum)
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                if let y = yon(tur) { yonRozeti(y) }
                Text(verbatim: SKDefterSunum.kisaAd(tur.sembol))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                // Süre sonu sunucunun `giris.bitisMs`i; istemci saat toplamaz.
                if let ms = g?.giris?.bitisMs {
                    let bitis = Date(timeIntervalSince1970: ms / 1000)
                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                        // Geri sayım bir DEĞERDİR → Train'in tek eşiği (`SKTrainRolSunum`, ≤ 60 sn amber, üstü metin).
                        Text(AppLocale.t("sk.train.p04.kalanSure", SKM3Bicim.kalan(bitis, simdi: an.date)))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))
                            .skTekSatir()
                            .accessibilityLabel(AppLocale.t("sk.train.p04.kalanSure", SKM3Bicim.kalanSesli(bitis, simdi: an.date)))   // X347: VoiceOver kısaltmasız süre
                    }
                }
            }
            if let gi = g?.giris {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),
                                 deger: SKSanalDolar.fiyat(gi.sl, dil: dil), degerRengi: SKTrainRolSunum.renk(.sl))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"),
                                 deger: SKSanalDolar.fiyat(gi.tp, dil: dil), degerRengi: SKTrainRolSunum.renk(.tp))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.risk", value: "RISK · % OF BALANCE"),
                                 deger: Self.yuzde(gi.riskYuzde) + " · " + Self.dolar(gi.riskP1x))
            }
            if let giris = tur.dolumlar.first {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                                 deger: Double(giris.fiyat).map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? giris.fiyat,
                                 degerRengi: SKTrainRolSunum.renk(.giris))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: giris.adetMetni)
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(giris.ucretP1x), degerRengi: SKUcretSatiri.renk(giris.ucretP1x))
            }
            if g?.giris != nil {
                SKTrainCanliSonucSatirlari(acik: g?.canli?.acik)
            }
        }
    }

    /// Teklif yok, işlem yok: sıradaki kapanışa kalan (sunucunun mum takvimi) + son olay kaçırmaysa
    /// «Last signal: …» (pilot P02:609-610; hata zarar, geçerli soluk — kaçırma defteriyle aynı rozet sözü).
    /// Pilot P02:600: gün sınırı dolduysa «Day done · n/n» soluk rozet (sayılar sunucunun açık karnesindeki `bugun`).
    private var bekliyorSeridi: some View {
        bekliyorGovdesi(araKarne: baglam.sefer.araKarne, turlar: baglam.sefer.turlar)
    }

    @ViewBuilder
    private func bekliyorGovdesi(araKarne: [String: SKHamJSON]?, turlar: [SKTrainTurDTO]) -> some View {
        if let gun = SKP02Sunum.gunDoldu(araKarne, dil: AppLocale.paraDili) {
            HStack(spacing: normalizeWidth(8)) {
                SKRozet(metin: AppLocale.t("sk.train.p02.gunTamam", gun), renk: .rdlSoluk)
                Spacer(minLength: 0)
            }
        } else {
            bekleyenSinyalYok(turlar)
        }
    }

    private func bekleyenSinyalYok(_ turlar: [SKTrainTurDTO]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            bekliyorSatiri
            if let son = SKP02Sunum.sonSinyal(turlar) {
                Text(AppLocale.t("sk.train.p02.sonSinyal", son == .hata
                                 ? AppLocale.t("sk.train.durum.kacirildiHata", value: "MISSED · ONLINE")
                                 : AppLocale.t("sk.train.durum.kacirildiGecerli", value: "MISSED · AWAY")))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(son == .hata ? Color.rdlZarar : Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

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

    #if DEBUG
    /// `-sk_548_p02_onizleme` (yalnız DEBUG): kabul kareleri için fikstür hâlleri — çizimler uygulamanın kendi yollarından.
    @ViewBuilder
    private func onizlemeBolumu(_ o: String) -> some View {
        SKYuzeyKarti(baslik: "548 · FIXTURE · " + o, vurgu: .rdlAmber) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                switch o {
                case "gun":
                    bekliyorGovdesi(araKarne: SKP02Onizleme.karne("gun"), turlar: [])
                case "kanal", "islem":
                    SKP02SonucDizisi(sonuclar: [true, false, false, true, false])
                default:
                    if let k = SKP02Onizleme.karne(o) {
                        SKKalipKarnesi(dersId: "P02", karne: k, toplam: SKP02Sunum.toplam(baglam.ders.sabitler))
                    }
                }
            }
        }
    }
    #endif

    // MARK: - Kaçırma defteri

    /// Düz `VStack` (Blok 538): kart içinde `LazyVStack` yüksekliği tahmin eder → kart kısa kalır (`SKDefter` ile aynı rol).
    private var kacirmaDefteri: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            ForEach(kacanlar) { tur in
                HStack(spacing: normalizeWidth(8)) {
                    if tur.durum == .kacirildiHata {
                        SKRozet(metin: AppLocale.t("sk.train.durum.kacirildiHata", value: "MISSED · ONLINE"), renk: .rdlZarar)
                    } else {
                        SKRozet(metin: AppLocale.t("sk.train.durum.kacirildiGecerli", value: "MISSED · AWAY"))
                    }
                    if let y = yon(tur) {
                        Text(yonMetni(y))
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                    }
                    Spacer(minLength: 0)
                    if let an = SKM3Istemci.an(tur.kapandi ?? tur.olusturuldu) {
                        Text(verbatim: SKPiyasaBicim.once(Date().timeIntervalSince(an)))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                    }
                }
            }
        }
    }

    // MARK: - Karar kartı

    private func kararKarti(_ t: SKTrainAcikSinyalDTO) -> some View {
        let secili = seciliOnizleme(t)
        return SKYuzeyKarti {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                // R3 I6 · pilot k3 (:650): son 5 kapanan işlemin işareti, karar anında göz önünde.
                SKP02SonucDizisi(sonuclar: SKP02Sunum.sonucDizisi(SKP02Sunum.kapananlar(baglam.sefer.turlar)))
                HStack(spacing: normalizeWidth(6)) {
                    SKYuzeyEtiketi(metin: "RISK", dilAnahtari: "sk.train.p02.risk", bilgi: "train.ders.p02")
                    Spacer(minLength: 0)
                    if let s = secili {
                        Text(verbatim: Self.dolar(s.riskP1x))
                            .rdlYazi(.satir)
                            .monospacedDigit()
                            .foregroundStyle(Color.rdlMetin)
                            .skTekSatir()
                    }
                }
                riskCipleri(t, secili: secili)
                if let s = secili {
                    onizlemeSatirlari(s)
                } else {
                    SKYuzeyDurumu(metin: SKTrainHatasi.fiyatYok.metin, renk: .rdlZarar)
                }
                kesmeSatiri(t)
                if let sure = t.kisiselSure {
                    SKKisiselSureSatiri(sure: sure)
                }
                girisTusu(t, secili: secili)
            }
        }
    }

    /// Çipler = sunucunun önizlediği riskler (canlı fiyat yoksa önizleme yok → kapalı çipler).
    private func riskCipleri(_ t: SKTrainAcikSinyalDTO, secili: SKTrainP02OnizlemeDTO?) -> some View {
        let riskler = t.onizleme?.map(\.riskYuzde) ?? t.risk?.cipler ?? []
        // Blok 535-a (ölçüm bulgu 1 sınıfı): Server CHIPS altı çip (+ oyuncunun son riski → yedi) tek sırada `.tus`
        // rolünün 15 pt'sinde 375 pt'de «%33» bile kesiliyordu → üç sütunlu ızgara (metin baytı aynı; `sk_train_rol_535a_guard` T).
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(6)), count: Self.cipSutunu),
                         spacing: normalizeHeight(8)) {
            ForEach(riskler, id: \.self) { r in
                SKAksiyonTusu(etiket: Self.yuzde(r), bicim: .tus(golge: 3), boy: .esnek(asgariYukseklik: 36),
                              acik: t.onizleme != nil && !mesgul, secili: secili?.riskYuzde == r, basisHaptigi: false) {
                    // Seçim tuşu: tek haptik `selectionChange` (kesme çipi ve P01 kat tuşuyla aynı rol; Blok 535-a d1).
                    SFXManager.shared.haptic(.selectionChange)
                    secilenRisk = r
                    kararHatasi = nil
                }
            }
        }
    }

    /// Seçili çipin sunucu sayıları: stop · hedef (fiyat + net) · stop ücreti · boyut.
    private func onizlemeSatirlari(_ s: SKTrainP02OnizlemeDTO) -> some View {
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),
                             deger: SKSanalDolar.fiyat(s.sl, dil: AppLocale.paraDili) + " · " + Self.pnl(s.stopNetP1x, dil),
                             degerRengi: SKTrainRolSunum.renk(.sl))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"),
                             deger: SKSanalDolar.fiyat(s.tp, dil: AppLocale.paraDili) + " · " + Self.pnl(s.hedefNetP1x, dil),
                             degerRengi: SKTrainRolSunum.renk(.tp))
            SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(s.stopUcretP1x), degerRengi: SKUcretSatiri.renk(s.stopUcretP1x))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil),
                             deger: SKSayi.sayi(s.adet, hane: 5, dil: dil) + " · " + Self.kat(s.kaldiracKati, dil))
        }
    }

    /// Kişisel kesme: ≥ MIN_N ölçümden sonra seçenekler (bir SONRAKİ sinyalden
    /// geçerli); öncesi bugünkü sınır + ölçüm cümlesi. Ders sabiti (`gereken`)
    /// okunamazsa cümle çizilmez (uydurma 0 yok). Açıklama ⓘ'de.
    private func kesmeSatiri(_ t: SKTrainAcikSinyalDTO) -> some View {
        let dil = AppLocale.paraDili
        let secili = secilenKesme ?? t.kesme
        let kapanis = AppLocale.t("sk.train.p02.kesme.kapanis", value: "CANDLE CLOSE")
        // Blok 539 D5: etiket kendi satırında, çipler altında — tek satırda TR «GİRİŞ SINIRI» kesiliyordu
        // (TF 2013 kabulü; 4 çipe kadar: MULTS 3 + kapanış). Çipler bir satıra sığmazsa 2 sütun.
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                SKYuzeyEtiketi(metin: "ENTRY LIMIT", dilAnahtari: "sk.train.p02.kesme", bilgi: "train.ders.p02")
                Spacer(minLength: 0)
                if t.kesmeSecenekleri.isEmpty, t.kesme == "close" {
                    SKRozet(metin: kapanis)
                }
            }
            if !t.kesmeSecenekleri.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: normalizeWidth(6)) {
                        kesmeCipleri(t, secili: secili, kapanis: kapanis, dil: dil)
                        Spacer(minLength: 0)
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(6), alignment: .leading), count: 2),
                              alignment: .leading, spacing: normalizeHeight(6)) {
                        kesmeCipleri(t, secili: secili, kapanis: kapanis, dil: dil)
                    }
                }
            }
            if t.kesmeSecenekleri.isEmpty, let gereken = t.olcum.gereken {
                SKYuzeyDurumu(metin: AppLocale.plural("sk.train.p02.olcum", TrueScale.exact(gereken, dil: AppLocale.paraDili),
                                                         TrueScale.exact(t.olcum.n, dil: AppLocale.paraDili),
                                                         TrueScale.exact(gereken, dil: AppLocale.paraDili), gereken))
            }
        }
    }

    @ViewBuilder
    private func kesmeCipleri(_ t: SKTrainAcikSinyalDTO, secili: String, kapanis: String, dil: SKParaDili) -> some View {
        ForEach(t.kesmeSecenekleri, id: \.kesme) { k in
            kesmeCipi(k.kesme, metin: SKSayi.carpan(k.carpan, dil: dil, hane: 0...1) + " · " + SKGecenSure.kisa(TimeInterval(k.dakika * 60), dil: dil),
                      secili: secili == k.kesme)
        }
        kesmeCipi("close", metin: kapanis, secili: secili == "close")
    }

    private func kesmeCipi(_ kesme: String, metin: String, secili: Bool) -> some View {
        Button {
            guard !mesgul else { return }
            SFXManager.shared.haptic(.selectionChange)
            secilenKesme = kesme
            kararHatasi = nil
        } label: {
            SKRozet(metin: metin, renk: secili ? .rdlVurgu : .rdlSoluk, bicim: secili ? .dolgu : .cerceve)
        }
        .buttonStyle(.plain)
    }

    private func girisTusu(_ t: SKTrainAcikSinyalDTO, secili: SKTrainP02OnizlemeDTO?) -> some View {
        // I-P09c d1 (D2): tanınmayan yönde etiket «—», ikon yok, renk soluk, tuş KAPALI (karşı yön sanılıp açılmaz).
        let yon = t.sinyal.yon
        return SKAksiyonTusu(etiket: {
                                 switch yon {
                                 case .long: return AppLocale.t("sk.m3.piyasa.bilet.longAc", value: "OPEN LONG")
                                 case .short: return AppLocale.t("sk.m3.piyasa.bilet.shortAc", value: "OPEN SHORT")
                                 case .bilinmeyen: return "—"
                                 }
                             }(),
                             ikon: Self.girisIkonu(yon), renk: Self.yonRengi(yon),
                             bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                             acik: yon != .bilinmeyen && secili != nil && t.canli != nil && !mesgul && baglam.sefer.durum == .acik,
                             basisHaptigi: false) {
            Task { await gir(t, secili: secili) }
        }
    }

    // MARK: - Eylem

    private func gir(_ t: SKTrainAcikSinyalDTO, secili: SKTrainP02OnizlemeDTO?) async {
        guard let secili, !mesgul else { return }
        // Blok 535-a rol 4: ses/haptik oynatıcının `kararVer`inde (basış `action`·`.light`, işlem açıldıysa
        // `tradeOpen`·`.medium`, 400 `error`) — kalıp ikinci kez çalmaz.
        mesgul = true
        var karar: [String: SKHamJSON] = ["riskYuzde": .sayi(secili.riskYuzde)]
        if let k = secilenKesme, k != t.kesme { karar["kesme"] = .metin(k) }
        let hata = await baglam.kararVer(t.tur.id, karar)
        mesgul = false
        kararHatasi = hata
        if hata == nil { secilenKesme = nil }
        await yukle()
    }

    /// Ekrandayken ve uygulama öndeyken: teklif varsa önizleme taze kalsın diye
    /// 15 sn'de (ya da pencere dolunca) bir; yoksa sıradaki kapanışta yeniden sorar.
    /// Hata sürdükçe aralık `IstekGeriCekilme` ile seyrelir (tavan 30 sn; ağ
    /// kalkanı); hesap yok / modül kapalı → döngü biter (beklemek düzeltmez).
    private func dongu() async {
        var deneme = 0
        while !Task.isCancelled, gorunur && onde {
            switch await yukle() {
            case .dolu: deneme = 0
            case .kalici: return
            case .bos, .hata, .sinirli: deneme += 1
            }
            let bekle = deneme == 0 ? bekleme() : max(bekleme(), IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    private func bekleme() -> TimeInterval {
        if let t = teklif {
            return min(15, max(1, TimeInterval(t.kalanMs) / 1000 + 1))
        }
        if let siradaki = SKM3Istemci.an(baglam.sefer.siradakiTur) {
            return min(60, max(5, siradaki.timeIntervalSinceNow + 5))
        }
        return 60
    }

    /// Boş liste de cevaptır (`.dolu`: teklif yok = gerçek hâl, hata değil).
    @discardableResult
    private func yukle() async -> IstekGeriCekilme.Sonuc {
        guard SKTrainServisi.istenebilir else {
            okumaHatasi = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
            return .kalici
        }
        do {
            let l = try await SKTrainServisi.ortak.sinyaller()
            sinyaller = l
            okunduAn = Date()
            okumaHatasi = nil
            return .dolu
        } catch {
            // X133: iptal edilen okuma (görünüm kapandı) satır yazmaz — öteki kalıp döngüleri gibi (`SKKalipTpSlTur`).
            if Task.isCancelled { return .kalici }
            let h = SKTrainHatasi.sinifla(error)
            okumaHatasi = h
            switch h {
            case .modulKapali, .hesapGerekli: return .kalici
            default: return .hata
            }
        }
    }

    // MARK: - Parçalar

    private func yonRozeti(_ y: SKTrainSinyalYonu) -> some View {
        SKRozet(metin: yonMetni(y), renk: Self.yonRengi(y), bicim: .dolgu)
    }

    private func yonMetni(_ y: SKTrainSinyalYonu) -> String {
        switch y {
        case .long: return AppLocale.t("sk.terminal.long", value: "LONG")
        case .short: return AppLocale.t("sk.terminal.short", value: "SHORT")
        case .bilinmeyen: return "—"
        }
    }

    /// I-P09c d1 (D2): giriş tuşu ikonu — tanınmayan yönde ok yok.
    static func girisIkonu(_ y: SKTrainSinyalYonu) -> SKAksiyonTusuIkonu? {
        switch y {
        case .long: return .yanda("arrow.up")
        case .short: return .yanda("arrow.down")
        case .bilinmeyen: return nil
        }
    }

    /// I-P09c d1 (D2): yön rengi üç hâl.
    static func yonRengi(_ y: SKTrainSinyalYonu) -> Color {
        switch y {
        case .long: return .rdlVeri
        case .short: return .rdlZarar
        case .bilinmeyen: return .rdlSoluk
        }
    }

    /// Turun yönü — teklif (`karar`, sunucunun kurduğu) `yon` alanından.
    private func yon(_ tur: SKTrainTurDTO) -> SKTrainSinyalYonu? {
        if case .metin(let s) = tur.karar["yon"] ?? .yok { return SKTrainSinyalYonu(rawValue: s) }
        return nil
    }

    // MARK: - Biçim (birim çevirisi; hesap yok)

    /// Defter sayısı cent'tir; `SKSanalDolar` $ alır (o dosyanın kuralı: "÷100 çağıranda").
    private static func dolar(_ sent: Int) -> String {
        SKSanalDolar.metin(Double(sent) / 100, dil: AppLocale.paraDili)
    }

    private static func pnl(_ sent: Int, _ dil: SKParaDili) -> String {
        SKSanalDolar.pnl(Double(sent) / 100, dil: dil)
    }


    /// 2 → "2" · 0,5 → "0.5" / TR "0,5".
    private static func ondalik(_ n: Double, _ dil: SKParaDili) -> String {
        SKSayi.sayi(n, hane: 0...1, dil: dil)   // K6 N3: tek biçim kapısı (sondaki sıfır düşer)
    }

    /// Risk yüzdesi — EN "2%" · TR "%2" (KARAR 52: TR'de işaret önde).
    /// Risk çipi ızgarasının sütun sayısı (tuş metni 375 pt'de kesilmesin — nöbet T bu sayıyla ölçer).
    static let cipSutunu = 3

    private static func yuzde(_ r: Double) -> String {
        SKSayi.yuzdeIsaretsiz(r, dil: AppLocale.paraDili, hane: 0...1)   // `ondalik` ile aynı hane
    }

    /// Kaldıraç katı — EN "1.2x" · TR "1,2x" (KARAR 62).
    private static func kat(_ k: Double, _ dil: SKParaDili) -> String {
        SKSayi.kaldirac(k, dil: dil)   // K6 N3 + KARAR 62: tek biçim kapısı
    }

    /// Sunucunun tamsayı sabiti (mum sayısı) — 20 → "20" (K6 N3: tek biçim kapısı).
    private static func tam(_ n: Double) -> String { SKSayi.sayi(n, hane: 0, dil: AppLocale.paraDili) }
}
