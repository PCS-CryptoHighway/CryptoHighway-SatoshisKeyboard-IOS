//
//  SKTrainKoku.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · Lessons kökü (TI-1)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Train dünyasının LESSONS pil tarafının KÖKÜ (`SKDunyaKoku` `(.train,
//  "lessons")`; rayın ilk çipi TRAIN `.kok`). Bölümler M0'ın sırasıyla
//  (`M0/build/frags.js:64-72`, plan `IOS-TRAIN-ISTEMCI-PLAN-2026-10-07.md`
//  §1 E1): başlık · TODAY'S LESSON · PATHS · üçlü sayaç · TRUE MIND ·
//  PRACTICE · MASTERCLASS · HELP. Her sayı `GET /home`un DTO'sundan; istemci
//  hesap yapmaz (T1). Her metin katalogdan; ham oyuncu dizesi yok (T5).
//
//  ═══ DÜRÜSTLÜK ════════════════════════════════════════════════════════════
//  Cevap gelene dek CONNECTING…, ulaşılamazsa OFFLINE, bayrak kapalıysa
//  CLOSED RIGHT NOW (KARAR 167), yayında ders yoksa "No lesson is open to play."
//  — hepsi ilk kartın tek satırında, aynı hâl sınıflaması (`SKM3KokDurumu
//  (trainHatasi:)`). Hata gelince eski cevap SİLİNİR: bayat veri çizilmez.
//  Veriye bağlı olmayan köprüler (PRACTICE · HELP) her hâlde çizilir —
//  hedefleri gerçek ekranlardır.
//
//  ═══ KÖPRÜLER (tek mekanizma) ═════════════════════════════════════════════
//  Çip hedefleri çekmecenin kuralıyla açılır (`SKKabukDurumu.raydaAc`:
//  rayda içeride açılan çip dünya içinde seçilir, ötekisi itilir). TODAY'S
//  LESSON'un tuşu LESSONS çipine gider (M0 `CONTINUE` → `train-lessons`;
//  oynatıcı itmesi TI-2'nin kartında doğar). PRACTICE › DŌJŌ pil geçişidir
//  (plan §4 K-5: yeni kapı yok). CRYPTOTERMINAL Fun köküne iner (M0
//  `fun-terminal`; Ranked H2O ister). ARCADE Terminal rayının çipidir.
//
//  ═══ 120 Hz ═══════════════════════════════════════════════════════════════
//  `LazyVStack`, gölge yok, blur yok, `TimelineView` yok, `GeometryReader`
//  yok; ilerleme çubuğu `scaleEffect` ile tek dikdörtgen.
//

import SwiftUI
import UIKit

// MARK: - Durum

/// Kökün gerçek durumu + cevabı. Açılışta, öne gelişte ve dünya tuşunun
/// tekrar basışında sorulur; döngü yok.
@MainActor
@Observable
final class SKTrainKokDurumu {
    private(set) var durum: SKM3KokDurumu = .soruluyor
    private(set) var home: SKTrainHomeDTO?

    func yokla() async {
        guard SKTrainServisi.istenebilir else { home = nil; durum = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        // Y5: ilk cevap bağlanma sınırında gelmezse OFFLINE (`SKTrainBaglanmaSiniri`) — kök BAĞLANIYOR'da asılı kalmaz.
        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.durum == .soruluyor }, { [weak self] in self?.durum = .offline })
        do {
            let h = try await SKTrainServisi.ortak.home()
            home = h
            durum = (h.bugununDersi != nil || !h.yollar.isEmpty) ? .acik : .bos
        } catch {
            // X133: iptal edilen görev bir düşüş değil — hâle ve son cevaba dokunmaz (görünüm dönünce yeniden sorar); sınır SÜRER.
            if Task.isCancelled { return }
            // Hata yutulmaz, tipli hâle iner; bayat cevap kalmaz.
            home = nil
            durum = .init(trainHatasi: error)
        }
        if durum != .soruluyor { sinir.cancel() }
    }
}

// MARK: - Kök

struct SKTrainKoku: View {
    static let dilAnahtari = "sk.cip.train"
    /// K-6: PROGRESS'in kök çıpası — üçlü sayaç satırı.
    static let ilerlemeCipasi = "trainKokIlerleme"

    @State private var kok = SKTrainKokDurumu()
    /// TRUE MIND özeti mevcut VM'den okunur; ikinci istek yazılmaz.
    @ObservedObject private var dogruAkil = TrueMindViewModel.shared
    @EnvironmentObject private var router: MainFlowRouter
    @Environment(\.skTekrarBasis) private var tekrarBasis
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        if kabukIcinde {
            icerik
        } else {
            icerik.pageTitle(AppLocale.t(Self.dilAnahtari))
        }
    }

    private var icerik: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslik
                bugununDersi
                if let h = kok.home {
                    yollar(h.yollar)
                    sayaclar(h.sayaclar)
                }
                trueMind
                pratik
                if let u = kok.home?.ustalik { ustalik(u) }
                yardim
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .skM3KokZemini()
        .task {
            await kok.yokla()
            // 429: bir dakika sonra TEK yeniden sorma (görevle iptal olur; öne geliş arada sorduysa sorulmaz).
            await SKSinirliYenidenSorma.birKez({ kok.durum == .sinirli }) { await kok.yokla() }
        }
        .onChange(of: tekrarBasis) { _, _ in Task { await kok.yokla() } }
        // Öne geliş: WS olayı yok, istemci GET ile tazeler (plan §0).
        // `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada çalışmaz (SKBtcFallEkrani).
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            Task { await kok.yokla() }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            Task { await kok.yokla() }
        }
        .onAppear { dogruAkil.fetchIfStale() }
    }

    // MARK: Başlık — M0 `TRAIN · EDUCATION` + ⓘ; nesir ⓘ'de, adı SK chrome taşır

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                SKYuzeyEtiketi(metin: "TRAIN", dilAnahtari: Self.dilAnahtari, bilgi: "train.page")
                Spacer(minLength: 0)
                SKSanalDolarRozeti()
            }
            SKYuzeyDurumu(metin: "Education · VIRTUAL $ · not investment advice", dilAnahtari: "sk.train.kok.apple")
        }
    }

    // MARK: TODAY'S LESSON

    private var bugununDersi: some View {
        SKYuzeyKarti(baslik: "TODAY'S LESSON", dilAnahtari: "sk.train.bolum.bugun", bilgi: "train.lesson", aksan: .rdlAmber) {
            if let h = kok.home {
                if let d = h.bugununDersi {
                    dersKarti(d)
                } else {
                    SKYuzeyDurumu(metin: "No lesson is open to play.", dilAnahtari: "sk.train.kok.kapali")
                }
            } else {
                SKYuzeyDurumu(metin: kok.durum.metin)
                if kok.durum == .kapali { SKKapaliYonDugmesi(kendi: nil) }   // KARAR 167 (2) · #231
            }
        }
    }

    private func dersKarti(_ d: SKTrainDersKartiDTO) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // Sunucu dilli metin (`Accept-Language`); çevrilmez.
            // #443 (TF 2017 son tarama 7 AX1 EN «Price leaves the range. You have 60 secon…»): ders başlığı ve vaat CÜMLEDİR
            // → sarar, küçülmez (Dersler kartı + oynatıcı kartıyla aynı rol, `skSatirSarar`).
            Text(verbatim: d.baslik)
                .rdlYazi(.kartBasligi)
                .foregroundStyle(Color.rdlAmber)
                .skSatirSarar()
            SKYuzeyDurumu(metin: d.vaat, sarar: true)
            HStack(spacing: normalizeWidth(8)) {
                SKRozet(metin: Self.turAdi(d.tur), renk: .rdlAmber)
                Spacer(minLength: 0)
                if let durum = d.oyuncuDurumu.durumSozu {
                    Text(durum)
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
            }
            // I-P09b K2-1 (rol: ders kartı süre satırı): rozet/durumla aynı satırda kesiliyordu → kendi satırı, tam genişlik
            // (oynatıcı kartı + `SKDersKarti` emsali); metin kısalmaz, tek satır sözleşmesi aynen.
            if let s = SKDersKarti.sureMetni(d) {
                Text(verbatim: s)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()   // #446 meta satırı sarar; ders kartı + oynatıcı ile tek görünüm
            }
            // Kilit koşulu sunucunun dilli tek cümlesi (KARAR 61 "Not yet:"); "LOCKED" yok.
            if let k = d.kosul {
                SKYuzeyDurumu(metin: k, sarar: true)
            }
            // I-P09c d1 (D1): tanınmayan kalıpta derse götüren tuş yok.
            // I-P09c d2: tanınmayan kalıpta tuş görünür ama KAPALI, sözü «uygulamayı güncelle» (Onay 217).
            if d.oyuncuDurumu != .kilitli {
                SKAksiyonTusu(etiket: d.kalip.oynanirMi ? d.oyuncuDurumu.girisTusu : SKTrainDurumSozu.guncelle,
                              renk: .rdlAmber, bicim: .birincil,
                              boy: .esnek(asgariYukseklik: normalizeHeight(44)), acik: d.kalip.oynanirMi) {
                    // X296: liste bu derse kayar (`SKDersListesi.devamDersi`, tek atış).
                    SKDersListesi.devamDersi = d.id
                    cipeGit(.trainDersler)
                }
            }
        }
    }

    /// Tür rozeti — üç anahtar düz yazılı (anahtar inşa edilmez).
    private static func turAdi(_ t: SKTrainDersTuru) -> String {
        switch t {
        case .karar: return AppLocale.t("sk.train.kart.tur.KARAR", value: "DECISION")
        case .algi:  return AppLocale.t("sk.train.kart.tur.ALGI", value: "PERCEPTION")
        case .bilgi: return AppLocale.t("sk.train.kart.tur.BILGI", value: "KNOWLEDGE")
        case .bilinmeyen: return "—"
        }
    }

    // TF 2015 T6: durum sözü ve giriş tuşu ders kartıyla TEK kaynak (`SKTrainOyuncuDurumu.durumSozu` · `.girisTusu`).

    // MARK: PATHS

    @ViewBuilder
    private func yollar(_ yollar: [SKTrainYolDTO]) -> some View {
        if !yollar.isEmpty {
            SKYuzeyKarti(baslik: "PATHS", dilAnahtari: "sk.train.bolum.yollar", bilgi: "train.paths", aksan: .rdlAmber) {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(yollar) { y in
                        Button { cipeGit(.trainYollar) } label: { yolSatiri(y) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func yolSatiri(_ y: SKTrainYolDTO) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: y.ad)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(y.kilitli ? Color.rdlSoluk : Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: "\(TrueScale.exact(y.biten, dil: AppLocale.paraDili))/\(TrueScale.exact(y.yayindaki, dil: AppLocale.paraDili))")
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
            }
            // M0 `bar`: oran yalnız çubuğun geometrisi (biten / yayındaki).
            // İz = girdi zemini (M0 `bg-panel-2` = `--in`; B29 · X289): çizgi
            // rengiyle 0/3 dolu gibi okunuyordu. Emsal `SKStreakKoku` ilerleme izi.
            // KARAR 164 (c): kilitli yolda dolgu gerçek sayıyla kalır, rengi adın kilit rengine iner.
            Rectangle()
                .fill(Color.rdlGirdi)
                .frame(height: normalizeHeight(3))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(y.kilitli ? Color.rdlSoluk : Color.rdlAmber)
                        .scaleEffect(x: y.yayindaki > 0 ? CGFloat(y.biten) / CGFloat(y.yayindaki) : 0, y: 1, anchor: .leading)
                }
                .clipped()
            if y.kilitli, let k = y.kosul {
                SKYuzeyDurumu(metin: k, sarar: true)
            }
        }
        .contentShape(Rectangle())
    }

    // MARK: Üçlü sayaç — LESSONS · SCORECARD AVG · Daily Streak (KARAR 60)

    // SAYAC-DIZILIM:BAS
    /// X417 (TF 2017 son tarama 3 ✗6, `son-tarama-bb93d7ef/tr/w5-AX1-train.png`): AX1'de üç sayaç etiketi kesikti
    /// («KARNE OR…», «DAILY ST…», «SCORECAR…»), «DERSLER» tam — aynı rolde iki görünüm. Üç kart yan yana kardeş kutudur:
    /// Onay 292 kalem 5 kalıbı (X412 / X414 emsali `SKSigmaMerdiveni`): yan yana eşit üçte bir (`SKEsitIkiliDuzen`, ideal =
    /// 3 × en geniş kart + aralık) ORTAK oranla 1 · 0,92 · 0,84 · 0,76; tabanda da sığmazsa alt alta (tam genişlik, aynı
    /// sıra). Tetik ölçümdür (`ViewThatFits` ideal en), boy adı değil. Eksiltme yok.
    private func sayaclar(_ s: SKTrainHomeDTO.Sayaclar) -> some View {
        SKSigmaMerdiveni {
            SKEsitIkiliDuzen(aralik: normalizeWidth(8)) { sayacUclusu(s) }
        } tasarsa: {
            VStack(spacing: normalizeWidth(8)) { sayacUclusu(s) }
        }
        .id(Self.ilerlemeCipasi)
    }
    // SAYAC-DIZILIM:SON

    @ViewBuilder
    private func sayacUclusu(_ s: SKTrainHomeDTO.Sayaclar) -> some View {
            sayac("LESSONS", "sk.train.bolum.dersler", TrueScale.exact(s.bitenDers, dil: AppLocale.paraDili))
            sayac("SCORECARD AVG", "sk.train.etiket.karneOrtalama", Self.karnePuani(s.karneOrtalamasi))
            // 0'da sayı değil ZeroLaw sözü — üst çubuğun seri çipiyle aynı rol (K10).
            sayac("Daily Streak", "sk.train.etiket.seri", s.dailyStreak > 0 ? TrueScale.exact(s.dailyStreak, dil: AppLocale.paraDili) : ZeroLaw.dayOne)
    }

    private func sayac(_ etiket: String, _ anahtar: String, _ deger: String) -> some View {
        SKYuzeyKarti(yogun: true, aksan: .rdlAmber) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                SKYuzeyEtiketi(metin: etiket, dilAnahtari: anahtar)
                SKYuzeyDegeri(metin: deger, renk: .rdlAmber)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Karne puanı 0–100 (Server `tur.service`); hiç puan yoksa `nil` → "—".
    private static func karnePuani(_ p: Double?) -> String {
        guard let p else { return "—" }
        return TrueScale.exact(Int(p.rounded()), dil: AppLocale.paraDili)
    }

    // MARK: TRUE MIND — mevcut VM; karanlık sistemin yüzeyi olmaz (`TrueMindCard` kuralı)

    @ViewBuilder
    private var trueMind: some View {
        if let h = dogruAkil.home, h.available {
            SKYuzeyKarti(baslik: "TRUE MIND", dilAnahtari: "sk.cip.true.mind", bilgi: "train.truemind",
                         rozet: SKRozet(metin: h.league.name.buyukHarf(.kod),
                                        renk: h.league.slipping ? .rdlAmber : .rdlSoluk, bicim: .ciplak)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    SKYuzeyDegeri(metin: TrueMind.floor1(h.state.mindScore))
                    kalanMetni(h)
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    Spacer(minLength: 0)
                    Button { cipeGit(.trueMind) } label: {
                        Text(verbatim: AppLocale.t("sk.cip.true.mind", value: "TRUE MIND") + " ›")
                            .rdlYazi(.eylem)
                            .foregroundStyle(Color.rdlVurgu)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    /// Günün işi KALAN olarak — `TrueMindCard.kalanSatiri` ile aynı iki söz.
    private func kalanMetni(_ h: TmeHome) -> Text {
        TrueMind.showsCount(h.today.remaining)
            ? Text(verbatim: "\(TrueScale.exact(h.today.remaining, dil: AppLocale.paraDili)) ") + Text("tme.day.toGo")
            : Text("tme.day.open")
    }

    // MARK: PRACTICE — DŌJŌ · TERMINAL · ARCADE

    private var pratik: some View {
        SKYuzeyKarti(baslik: "PRACTICE", dilAnahtari: "sk.train.bolum.pratik", bilgi: "train.practice", aksan: .rdlAmber) {
            HStack(spacing: normalizeWidth(8)) {
                pratikTusu("lfa_circle", "DŌJŌ", "sk.pil.dojo") {
                    // K-5: pil geçişi — yeni kapı yok, ölü düğme yok.
                    SKKabukDurumu.ortak.sec(.train, "dojo")
                }
                pratikTusu("item-keyboard", "TERMINAL", "sk.cekmece.terminal") {
                    SKKabukDurumu.ortak.dunyaKokuneGit(.terminal, pil: "fun", router: router)
                }
                pratikTusu("cryptogames", "ARCADE", "sk.cip.arcade") {
                    SKKabukDurumu.ortak.raydaAc(.arcade, dunya: .terminal, pil: "fun", router: router)
                }
            }
        }
    }

    private func pratikTusu(_ gorsel: String, _ ad: String, _ anahtar: String, _ bas: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback(style: .light)
            bas()
        } label: {
            VStack(spacing: normalizeHeight(4)) {
                Image(gorsel)
                    .resizable()
                    .scaledToFit()
                    .frame(width: normalize(24), height: normalize(24))
                    // Hedef alanı: glif 24, dokunma yuvası ≥ 44 (`hedef_alani_guard`).
                    .frame(width: normalize(44), height: normalize(44))
                Text(AppLocale.t(anahtar, value: ad))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(8))
            .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)).stroke(Color.rdlCizgi, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: MASTERCLASS — yayında ders 0 iken ÇİZİLMEZ (D10)

    @ViewBuilder
    private func ustalik(_ u: SKTrainUstalikDTO) -> some View {
        if u.yayindakiDers > 0 {
            SKYuzeyKarti(baslik: "MASTERCLASS", dilAnahtari: "sk.train.bolum.ustalik", bilgi: "train.masterclass", aksan: .rdlAmber) {
                Button { cipeGit(.trainUstalik) } label: {
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        HStack(spacing: normalizeWidth(8)) {
                            SKYuzeyDegeri(metin: TrueScale.exact(u.yayindakiDers, dil: AppLocale.paraDili), renk: .rdlAmber)
                            Spacer(minLength: 0)
                            Text(verbatim: "›").rdlYazi(.eylem).foregroundStyle(Color.rdlSoluk)
                        }
                        if !u.acik, let k = u.kosul {
                            SKYuzeyDurumu(metin: k, sarar: true)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: HELP — M0 `TUTORIALS · HELP`; satırlar gerçek ekranlara (CH Tutorials · LFA)

    private var yardim: some View {
        SKYuzeyKarti(baslik: "HELP", dilAnahtari: "HELP", aksan: .rdlAmber) {
            VStack(alignment: .leading, spacing: 0) {
                yardimSatiri("TUTORIALS", "sk.cip.tutorials") { cipeGit(.tutorials) }
                Divider().overlay(Color.rdlCizgi)
                yardimSatiri("LFA", "sk.cip.lfa") {
                    SKKabukDurumu.ortak.raydaAc(.lfa, dunya: .train, pil: "dojo", router: router)
                }
            }
        }
    }

    private func yardimSatiri(_ ad: String, _ anahtar: String, _ bas: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback(style: .light)
            bas()
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t(anahtar, value: ad))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: "›").rdlYazi(.eylem).foregroundStyle(Color.rdlSoluk)
            }
            .padding(.vertical, normalizeHeight(8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Köprü — Train rayının çipi, çekmecenin tek kuralıyla

    private func cipeGit(_ yol: SKYol) {
        hapticFeedback(style: .light)
        SKKabukDurumu.ortak.raydaAc(yol, dunya: .train, pil: "lessons", router: router)
    }
}
