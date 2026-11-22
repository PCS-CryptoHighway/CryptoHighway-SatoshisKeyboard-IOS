//
//  SKKalipTasfiye.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `tasfiye` (P08)
//
//  P08-PLAN §3 I-P08a (Dalga 1) · pilot `P08-T004-tasfiye.html` kare 1–3 (P08 bir Train dersidir; pilotun Fun ›
//  Terminal satırı ders oynatıcısının içinde çizilir — plan §0 «Yüzey»).
//    · Pozisyon yokken YENİ POZİSYON kutusu: yön · teminat · kaldıraç yalnız ders sabitlerinden (`TEMINATLAR` ·
//      `KALDIRAC_MIN/MAX/ADIM` · varsayılan `KALDIRAC_VARSAYILAN` / `TEMINAT_VARSAYILAN`; liste koda gömülmez).
//      BÜYÜKLÜK · LIQ · ÜCRET sunucunun önizleme ucundan (S-P08 (b) açılış dalı), yalnız seçim değişince (P06
//      `onizlemeErtelemesi` emsali). OPEN kapısı: önizleme → canlı (KARAR 97) → saat başı 409 → bakiye.
//      OPEN → `POST /sefer/:id/tur` gövdesi `{yon, kaldirac, teminat}` (Server `P08IstemciAcisSemasi`).
//    · Pozisyon açıkken satır yalnız `gorunurDurum`dan (S-P08 (a)): K/Z · mesafe · bant · ücret · ATR (kesikse
//      söylenir) · FONLAMA + geri sayım (sunucu saati). `GET /sefer` 1 sn'de bir (ekranda + öndeyken).
//      Kaydırıcı: sürüklerken kaldıraç önizlemesi en çok 4/sn (kısıldı · RED), bırakınca `{islem:'kaldirac'}`;
//      RED'de karar gitmez. CLOSE tek dokunuş `{islem:'kapat'}`.
//    · Ara hâller (§3 ders 4) baştan: «LIQUIDATING…» (`tasfiyeBekliyor`) · funding kaydı bekleniyor · saat başı
//      409 (OPEN birkaç saniye bekler + satır) · tuş meşgul.
//    · Grafik: 1h mum (KARAR 142) PERP MARK kaynağı (§4 S3, `/market/mark-klines`); canlı nokta `markFiyat`
//      (spot WS değil). ENTRY veri düz + LIQ zarar kesik (KARAR 145); kutuda LIQ önizlemesi noktalı.
//  Kare 5 (kapanış dökümü + cümle) I-P08b'nin (`SKKalipKarnesi` case "P08").
//

import SwiftUI

struct SKKalipTasfiye: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .tasfiye
    let baglam: SKKalipBaglami

    @State private var yon: SKTrainTasfiyeYonu?
    @State private var kaldirac: Int?
    @State private var teminat: Int?
    @State private var onizleme: SKTrainTasfiyeOnizlemesi.Acilis?
    @State private var onizlemeHatasi: SKTrainHatasi?
    @State private var kaldiracOnizleme: SKTrainTasfiyeOnizlemesi.Kaldirac?
    /// Açık pozisyonda sürüklenen kaldıraç (bırakılıp karar dönene dek); `nil` = sunucunun kaldıracı.
    @State private var kaldiracTaslak: Int?
    @State private var surukleniyor = false
    /// Bırakıştan sonra not satırı (pilot `S.note`): RED ya da kısıldı, sonraki sürüklemeye dek.
    @State private var sonNot: SKP08Saf.KaldiracNotu?
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// Saat başı 409 (`saatOturuyor`): OPEN `SKP08Saf.saatOturmaSn` bekler, satır görünür.
    @State private var saatOturuyor = false
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active

    /// P06 d1 Z2 emsali: seçim dokunuşları peş peşe gelirse tek istek (son seçim).
    static let onizlemeErtelemesi: Duration = .milliseconds(400)

    private struct AcilisAnahtari: Equatable {
        let sefer: String
        let yon: SKTrainTasfiyeYonu
        let kaldirac: Int
        let teminat: Int
        let etkin: Bool
    }

    private struct TazelemeAnahtari: Equatable {
        let tur: String
        let etkin: Bool
    }

    private struct KaydiriciAnahtari: Equatable {
        let tur: String
        let surukleniyor: Bool
    }

    private var acikTur: SKTrainTurDTO? {
        guard let t = baglam.tur, t.durum == .acik || t.durum == .bekliyor else { return nil }
        return t
    }

    private var pozisyon: SKTrainTasfiyeGorunurDurumu? {
        acikTur.flatMap { SKTrainTasfiyeGorunurDurumu($0.gorunurDurum) }
    }

    var body: some View {
        Group {
            if let k = SKTasfiyeKurulumu(baglam.ders.sabitler) {
                icerik(k)
            } else {
                SKKalipIskeleti()
            }
        }
        .onAppear {
            gorunur = true
            #if DEBUG
            if let h = Self.kararOnizleme { kararHatasi = h }
            #endif
        }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).
            baglam.yenidenSor()
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            onde = true
            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).
            baglam.yenidenSor()
        }
        // KARAR 97 Ek 1 · X252: rozet şeritteki sayının hâli (eşleşen önizleme = şeridin okuduğu aynı kaynak).
        .preference(key: SKKalipCanliDurumu.self,
                    value: SKP08Saf.canli(pozisyon: pozisyon, okumaDustu: baglam.okumaHatasi != nil,
                                          eslesen: SKTasfiyeKurulumu(baglam.ders.sabitler).flatMap { eslesenOnizleme($0) },
                                          onizlemeOkunamadi: onizlemeHatasi != nil, istenebilir: SKTrainServisi.istenebilir))
    }

    @ViewBuilder
    private func icerik(_ k: SKTasfiyeKurulumu) -> some View {
        let g = pozisyon
        // 554 (pencere 09:09): CLOSE'un 409 cevabı kartın ALTINA düşüyor, sekme çubuğunun arkasında kalıyordu → satır tuşun
        // ÜSTÜNDE, kartın içinde (Blok 535-a rol 5; aynı rol P01 · P03 · P05 · P06 · P07'de de tuşun üstünde). Satır/kutu
        // çizilmiyorsa (iskelet · sefer bitti) kalıbın dibinde.
        let karar = kararHatasi.map { (metin: Self.hataMetni($0), renk: Self.hataRengi($0)) }
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            serit(k, g: g, eslesen: eslesenOnizleme(k))
            SKTrainGrafigi(sembol: k.taban, aralik: SKTrainGrafikSunum.aralik(k.atrAraligi), cizgiler: cizgiler(g),
                           kaynak: .perpMark(canli: g?.markFiyat))
            if let t = acikTur {
                if let g {
                    pozisyonSatiri(k, tur: t, g: g, karar: karar)
                } else {
                    // İniş d1 Z1: açık tur var ama görünür durum çözülemedi (sözleşme kayması) → YENİ POZİSYON kutusu
                    // çizilmez (OPEN 400 «already open» verirdi); iskelet. Okuma sebebini oynatıcı zaten yazar (535a H).
                    SKKalipIskeleti()
                    if let karar {
                        SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)
                    }
                }
            } else if baglam.sefer.durum == .acik {
                kutu(k, karar: karar)
            } else if let karar {
                SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)
            }
        }
    }

    /// Şimdiki seçimle eşleşen açılış önizlemesi (yoksa `nil`); kutu ve şerit aynı kaynaktan okur.
    private func eslesenOnizleme(_ k: SKTasfiyeKurulumu) -> SKTrainTasfiyeOnizlemesi.Acilis? {
        let y = yon ?? .long, l = kaldirac ?? k.kaldiracVarsayilan, m = teminat ?? k.teminatVarsayilan
        return onizleme.flatMap { SKP08Saf.eslesir($0, yon: y, kaldirac: l, teminat: m) ? $0 : nil }
    }

    #if DEBUG
    /// 554 kanıt karesi (yalnız DEBUG, `-sk_554_karar_onizleme fiyatYok|saatOturuyor`, Brif 543 `SKOlcekOnizleme` emsali):
    /// karar cevabı satırının YERİNİ kareye almak için — Server 0424917d MARK_MUMU_YOK'u kapattıktan sonra 409 canlıda
    /// üretilemiyor. Oyuncuya görünmez; Release'te derlenmez.
    private static var kararOnizleme: SKTrainHatasi? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_554_karar_onizleme"), i + 1 < a.count else { return nil }
        switch a[i + 1] {
        case "fiyatYok": return .fiyatYok
        case "saatOturuyor": return .saatOturuyor
        default: return nil
        }
    }
    #endif

    /// İniş d1 Z3: P08'de 409 MARKET_OFFLINE (`CANLI_BAYAT` · `PERP_EKSIK`) genel «no round opens» değil, dersin kendi
    /// OFFLINE satırı (kapatırken / kaldıraçta «tur açılmaz» yanlış rol).
    static func hataMetni(_ h: SKTrainHatasi) -> String {
        h == .fiyatYok ? AppLocale.t("sk.train.p08.akisYok", value: "Price feed offline. Distance paused.") : h.metin
    }

    // MARK: - Üst şerit (pilot `strip`): SON İŞLEM + ATR 14 · 1H

    /// İniş d1 D1 (KARAR 97): açık pozisyonda değer 1 sn tazelenen `gorunurDurum`dan, canlıysa veri renginde. Pozisyon
    /// yokken yalnız ŞİMDİKİ seçimle eşleşen önizlemeden (seçim anındaki anlık görüntü) ve SOLUK — canlı gibi basılmaz.
    private func serit(_ k: SKTasfiyeKurulumu, g: SKTrainTasfiyeGorunurDurumu?,
                       eslesen: SKTrainTasfiyeOnizlemesi.Acilis?) -> some View {
        let dil = AppLocale.paraDili
        // X252: okuma düştüyse son değer canlı renkte basılmaz (satır ve rozetle aynı kapı).
        let canliSon = g.flatMap { $0.canliVar && baglam.okumaHatasi == nil ? $0.sonIslem : nil }
        let son = g == nil ? eslesen?.canli?.sonIslem : canliSon
        let atr = g?.atr.deger ?? eslesen?.atr
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack {
                Text(verbatim: String(format: AppLocale.t("sk.train.p08.son", value: "%@ · LAST"), SKDefterSunum.kisaAd(k.sembol)))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: son.map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—")
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(canliSon == nil ? Color.rdlSoluk : Color.rdlVeri).skTekSatir()
            }
            HStack {
                Text(verbatim: String(format: AppLocale.t("sk.train.p08.atr", value: "ATR %1$@ · %2$@"),
                                      String(k.atrN), SKTrainZaman.aralik(k.atrAraligi, dil: dil)))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: atr.map { SKSanalDolar.metin($0, dil: dil) } ?? "—")
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            if g?.atr.kesik == true {
                SKYuzeyDurumu(metin: AppLocale.t("sk.train.p08.atrKesik", value: "ATR paused: an hourly candle is missing."),
                              renk: .rdlAmber)
            }
        }
    }

    /// Grafik çizgileri — yalnız sunucunun fiyatları: açıkken ENTRY (veri düz) + LIQ (zarar kesik); kutuda eşleşen
    /// önizlemenin LIQ'i (zarar noktalı). Çizgi 0 (1x LONG) çizilmez.
    @MainActor
    private func cizgiler(_ g: SKTrainTasfiyeGorunurDurumu?) -> [SKFiyatCizgisi] {
        let liq = AppLocale.t("sk.train.p08.liq", value: "LIQ")
        if let g {
            var c = [SKTrainRolSunum.fiyatCizgisi(SKTrainRolSunum.seviyeCizgisi(.giris, g.giris))]
            if g.tasfiyeFiyati > 0 {
                c.append(SKFiyatCizgisi(id: "train.liq", fiyat: g.tasfiyeFiyati, renkHex: SKDefterRol.zarar.hex, stil: .kesik, baslik: liq))
            }
            return c
        }
        guard let o = onizleme, let f = o.tasfiyeFiyati, f > 0 else { return [] }
        return [SKFiyatCizgisi(id: "train.liq.onizleme", fiyat: f, renkHex: SKDefterRol.zarar.hex, stil: .noktali, baslik: liq)]
    }

    // MARK: - Kare 1 · YENİ POZİSYON

    private func kutu(_ k: SKTasfiyeKurulumu, karar: (metin: String, renk: Color)?) -> some View {
        let y = yon ?? .long, l = kaldirac ?? k.kaldiracVarsayilan, m = teminat ?? k.teminatVarsayilan
        let o = onizleme.flatMap { SKP08Saf.eslesir($0, yon: y, kaldirac: l, teminat: m) ? $0 : nil }
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            SKP08PozisyonKutusu(taban: k.taban, teminatlar: k.teminatlar,
                                kaldiracAraligi: (k.kaldiracMin, k.kaldiracMax, k.kaldiracAdim),
                                ucretEtiketi: k.ucretEtiketi, yon: y, kaldirac: l, teminat: m, onizleme: o,
                                bekleme: SKP08Saf.acilisBeklemesi(o, saatOturuyor: saatOturuyor), mesgul: mesgul,
                                onizlemeNotu: onizlemeHatasi?.metin, karar: karar,
                                bilgiCanli: o.map { SKP08Sunum.ikinciKatman(acilis: $0, mmr: k.mmr, fee: k.fee,
                                                                            ucretEtiketi: k.ucretEtiketi, dil: AppLocale.paraDili) } ?? [],
                                yonSec: { yon = $0 }, teminatSec: { teminat = $0 },
                                kaldiracDegisiyor: { kaldirac = $0 }, kaldiracBirakildi: { kaldirac = $0 }) {
                Task { await ac(y, l, m) }
            }
        }
        .task(id: AcilisAnahtari(sefer: baglam.sefer.id, yon: y, kaldirac: l, teminat: m,
                                 etkin: baglam.sefer.durum == .acik && gorunur && onde)) {
            await acilisOnizlemesi(y, l, m, etkin: baglam.sefer.durum == .acik && gorunur && onde)
        }
        .task(id: saatOturuyor) {
            guard saatOturuyor else { return }
            try? await Task.sleep(for: .seconds(SKP08Saf.saatOturmaSn))
            saatOturuyor = false
        }
    }

    // MARK: - Kare 1–3 · açık pozisyon

    private func pozisyonSatiri(_ k: SKTasfiyeKurulumu, tur: SKTrainTurDTO, g: SKTrainTasfiyeGorunurDurumu,
                                karar: (metin: String, renk: Color)?) -> some View {
        let canliVar = g.canliVar && baglam.okumaHatasi == nil
        let not = surukleniyor ? SKP08Saf.kaldiracNotu(kaldiracOnizleme, taslak: kaldiracTaslak) : sonNot
        let cizgi = surukleniyor ? kaldiracOnizleme.flatMap { $0.istenen == kaldiracTaslak ? $0.tasfiyeFiyati : nil } : nil
        return SKP08PozisyonSatiri(sembol: k.sembol, g: g, ucretEtiketi: k.ucretEtiketi,
                                   kaldiracAraligi: (k.kaldiracMin, k.kaldiracMax, k.kaldiracAdim),
                                   onizlemeCizgi: cizgi, canliVar: canliVar, kaldiracTaslak: kaldiracTaslak,
                                   not: not, mesgul: mesgul, karar: karar,
                                   bilgiCanli: SKP08Sunum.ikinciKatman(pozisyon: g, canliVar: canliVar, mmr: k.mmr,
                                                                      ucretEtiketi: k.ucretEtiketi, dil: AppLocale.paraDili),
                                   kaldiracDegisiyor: { l in
                                       if !surukleniyor { sonNot = nil }
                                       surukleniyor = true
                                       kaldiracTaslak = l
                                   },
                                   kaldiracBirakildi: { l in Task { await kaldiracBirak(tur, g: g, l) } },
                                   kapat: { Task { await kapat(tur) } })
            // 554 K1 (ölçüldü): saniyelik `sefer` tazelemesi oynatıcının reveal animasyonuyla geliyor → satırda her saniye 0,22 sn
            // animasyon (DisplayLink 15–20 ms/s). Reveal tur kapanışı → karne içindir; satırın veri tazelemesi animasyonsuz.
            .transaction { t in t.animation = nil }
            .task(id: TazelemeAnahtari(tur: tur.id, etkin: gorunur && onde && baglam.okumaHatasi == nil)) {
                await pozisyonTazelemesi(etkin: gorunur && onde && baglam.okumaHatasi == nil)
            }
            .task(id: KaydiriciAnahtari(tur: tur.id, surukleniyor: surukleniyor)) {
                await kaydiriciOnizlemesi(etkin: surukleniyor)
            }
            .onChange(of: tur.id) { _, _ in
                kaldiracTaslak = nil
                kaldiracOnizleme = nil
                sonNot = nil
                kararHatasi = nil
            }
    }

    // MARK: - Eylemler

    private func ac(_ y: SKTrainTasfiyeYonu, _ l: Int, _ m: Int) async {
        guard !mesgul else { return }
        mesgul = true
        let h = await baglam.turAc(SKP08Saf.acilisGovdesi(yon: y, kaldirac: l, teminat: m))
        mesgul = false
        // §3 ders 4: saat başı 409 → OPEN birkaç saniye bekler + satır (sebep satırı kutunun içinde).
        if h == .saatOturuyor {
            saatOturuyor = true
            kararHatasi = nil
        } else {
            kararHatasi = h
        }
    }

    private func kapat(_ tur: SKTrainTurDTO) async {
        guard !mesgul else { return }
        mesgul = true
        kararHatasi = await baglam.kararVer(tur.id, SKP08Saf.kapatGovdesi)
        mesgul = false
    }

    /// Bırakınca tek karar (§4 S4); önizleme o değer için RED dediyse karar gitmez, pozisyon değişmez, not kalır.
    private func kaldiracBirak(_ tur: SKTrainTurDTO, g: SKTrainTasfiyeGorunurDurumu, _ l: Int) async {
        surukleniyor = false
        sonNot = SKP08Saf.kaldiracNotu(kaldiracOnizleme, taslak: l)
        guard !mesgul, SKP08Saf.kaldiracGonderilir(kaldiracOnizleme, hedef: l, simdiki: g.kaldirac) else {
            kaldiracTaslak = nil
            return
        }
        mesgul = true
        kararHatasi = await baglam.kararVer(tur.id, SKP08Saf.kaldiracGovdesi(l))
        mesgul = false
        kaldiracTaslak = nil
    }

    // MARK: - Ritimler

    /// Açılış önizlemesi: seçim değişince (ertelemeyle) bir kez; öne dönünce anahtar değişir → yeniden.
    private func acilisOnizlemesi(_ y: SKTrainTasfiyeYonu, _ l: Int, _ m: Int, etkin: Bool) async {
        guard etkin, SKTrainServisi.istenebilir else { return }
        try? await Task.sleep(for: Self.onizlemeErtelemesi)
        if Task.isCancelled { return }
        do {
            let o = try await SKTrainServisi.ortak.tasfiyeAcilisOnizleme(seferId: baglam.sefer.id, yon: y, kaldirac: l, teminat: m)
            if Task.isCancelled { return }
            if case .acilis(let a) = o { onizleme = a } else { onizleme = nil }
            onizlemeHatasi = nil
        } catch {
            if Task.isCancelled { return }
            onizleme = nil
            onizlemeHatasi = SKTrainHatasi.sinifla(error)
        }
    }

    /// §3 ders 5: pozisyon açıkken `GET /sefer` `pozisyonTazelemeSn`de bir (oynatıcının `yenidenSor`u). Okuma hatası
    /// gelince durur (anahtar `etkin`); ekrandan çıkınca / arka planda durur.
    private func pozisyonTazelemesi(etkin: Bool) async {
        guard etkin else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(SKP08Saf.pozisyonTazelemeSn))
            if Task.isCancelled { return }
            baglam.yenidenSor()
        }
    }

    /// §4 S4: sürüklerken kaldıraç önizlemesi en çok 4/sn — yalnız taslak değiştiyse sorar; bırakınca biter.
    /// Hata seyrelmesi: hata sürdükçe `IstekGeriCekilme` ile bekler (429 tek tik).
    private func kaydiriciOnizlemesi(etkin: Bool) async {
        guard etkin, SKTrainServisi.istenebilir else { return }
        var sorulan: Int?
        var deneme = 0
        while !Task.isCancelled {
            if let l = kaldiracTaslak, l != sorulan {
                do {
                    let o = try await SKTrainServisi.ortak.tasfiyeKaldiracOnizleme(seferId: baglam.sefer.id, kaldirac: l)
                    if Task.isCancelled { return }
                    if case .kaldirac(let k) = o { kaldiracOnizleme = k }
                    sorulan = l
                    deneme = 0
                } catch {
                    if Task.isCancelled { return }
                    kaldiracOnizleme = nil
                    switch SKTrainHatasi.sinifla(error) {
                    case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                    case .sinirli: deneme = 0
                    default: deneme += 1
                    }
                }
            }
            let bekle = deneme == 0 ? SKP08Saf.kaydiriciOnizlemeSn : max(SKP08Saf.kaydiriciOnizlemeSn, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    /// Oyuncunun kararı reddedildi (400) kırmızı; ara hâller (saat başı · funding kaydı) amber; öbür 409 soluk.
    static func hataRengi(_ h: SKTrainHatasi) -> Color {
        if h.kararReddi { return .rdlZarar }
        switch h {
        case .saatOturuyor, .fundingBekliyor: return .rdlAmber
        default: return .rdlSoluk
        }
    }
}

/// Ders sabitlerinden okuma (hesap değil). Biri okunamazsa ya da varsayılan aralık dışındaysa `nil` — uydurma yok.
struct SKTasfiyeKurulumu: Equatable {
    /// `SYM` (BTCUSDT) ve tabanı (BTC: grafik ucu ve adet birimi).
    let sembol: String
    let taban: String
    let kaldiracMin: Int
    let kaldiracMax: Int
    let kaldiracAdim: Int
    let kaldiracVarsayilan: Int
    let teminatlar: [Int]
    let teminatVarsayilan: Int
    let atrN: Int
    let atrAraligi: String
    /// Pilot `FEE · 0.1%` etiketi (`FEE` sabitinden).
    let ucretEtiketi: String
    /// I-P08c ⓘ «HESABI GÖSTER»: `FEE` oranı (ücret formülü) ve `MMR` (m; okunamazsa formül satırı yok, kurulum düşmez).
    let fee: Double
    let mmr: Double?

    init?(_ sabitler: [String: SKTrainDersSabitiDTO]) {
        func metin(_ a: String) -> String? {
            if case .metin(let s) = sabitler[a]?.deger ?? .yok { return s }
            return nil
        }
        func tam(_ a: String) -> Int? { sabitler[a]?.deger.sayi.flatMap { Int(exactly: $0) } }
        guard let sym = metin("SYM"), let lmin = tam("KALDIRAC_MIN"), let lmax = tam("KALDIRAC_MAX"),
              let adim = tam("KALDIRAC_ADIM"), adim > 0, let lv = tam("KALDIRAC_VARSAYILAN"), lmin <= lv, lv <= lmax,
              let tl = metin("TEMINATLAR").flatMap(SKP08Saf.teminatlar), let tv = tam("TEMINAT_VARSAYILAN"), tl.contains(tv),
              let n = tam("ATR_N"), let ai = metin("ATR_ARALIK"), let fee = sabitler["FEE"]?.deger.sayi else { return nil }
        sembol = sym
        taban = SKTerminalBeslemeSaati.temizle(sym)
        kaldiracMin = lmin; kaldiracMax = lmax; kaldiracAdim = adim; kaldiracVarsayilan = lv
        teminatlar = tl; teminatVarsayilan = tv
        atrN = n; atrAraligi = ai
        self.fee = fee
        mmr = sabitler["MMR"]?.deger.sayi.flatMap { $0 > 0 && $0 < 1 ? $0 : nil }
        ucretEtiketi = String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"),
                              SKSayi.bps(fee * 10_000, dil: AppLocale.paraDili))
    }
}
