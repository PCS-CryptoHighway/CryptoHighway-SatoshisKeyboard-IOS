//
//  SKBolgeSunum.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P04 bölge durumunun rolü (Blok 536-i)
//  + olay geri bildirimi, bant, yakınlık, odak (R3 I3 · Brif 545 · KARAR 143)
//
//  Saf (yalnız Foundation): `sk_train_bolge_536i_guard` ve `sk_train_p04_545_guard` swiftc'de
//  derler ve her kuralı elle yazılmış beklenen tabloyla karşılaştırır. Renk köprüsü `SKDefterRol.renk`;
//  ses köprüsü `SKKalipBolge.cal(_:)` (SwiftUI/SFX bu dosyaya girmez).
//

import Foundation

extension SKTrainBolgeDurumu {
    /// Durumun rolü (plan §0.3): puanlanan amber · TUTTU/KIRILDI bölge sonucu rolü · VOID turun VOID
    /// rozetiyle AYNI rol (`SKDefterSunum.durumRolu(.void)`; oyuncu hatası değil, KARAR 9b) · öteki soluk.
    var rol: SKDefterRol {
        switch self {
        case .wait, .flat, .expired: return .soluk
        case .eval: return .amber
        case .held: return SKTrainRolSunum.bolgeSonucRolu(tuttu: true)
        case .broken: return SKTrainRolSunum.bolgeSonucRolu(tuttu: false)
        case .void: return SKDefterSunum.durumRolu(.void)
        }
    }
}

// MARK: - KARAR 143 · olay geri bildirimi (toast · vuruş · ses), bant, yakınlık, odak

enum SKBolgeSunum {
    // ── Olay ─────────────────────────────────────────────────────────────

    /// Bölgenin altı olayı (pilot `toast(z)` P04-T013:557-563). Bekleyen bölgenin olayı yok.
    enum Olay: String, Equatable, CaseIterable {
        case degdi, tuttu, kirildi, tepkisiz, sinanmadi, void
    }

    static func olay(_ st: SKTrainBolgeDurumu) -> Olay? {
        switch st {
        case .wait: return nil
        case .eval: return .degdi
        case .held: return .tuttu
        case .broken: return .kirildi
        case .flat: return .tepkisiz
        case .expired: return .sinanmadi
        case .void: return .void
        }
    }

    /// Katalog sesi (plan §3.3; yeni dosya yok) — KARAR 143 eşlemesi. Haptik eşi `haptik`.
    enum Ses: String, Equatable {
        case tradeOpen, win, loss, dismiss
    }

    /// Haptik eşi — ham değer `HapticEvent` adı (`basari` = `.successPop`; ad ayrı: `successPop` Train'de yalnız
    /// `ActionSound.win` yanında yazılır, `sk_train_rol_535a` A).
    enum Haptik: String, Equatable {
        case medium, basari = "successPop", warning, light
    }

    /// değdi `tradeOpen`·`.medium` (puanlama açıldı) · tuttu `win`·`.successPop` · kırıldı `loss`·`.warning` ·
    /// tepkisiz / sınanmadı / void `dismiss`·`.light` (oyuncu hatası değil, KARAR 9b).
    static func ses(_ o: Olay) -> (ses: Ses, haptik: Haptik) {
        switch o {
        case .degdi: return (.tradeOpen, .medium)
        case .tuttu: return (.win, .basari)
        case .kirildi: return (.loss, .warning)
        case .tepkisiz, .sinanmadi, .void: return (.dismiss, .light)
        }
    }

    /// Bir okumadaki bölgenin izi — olay farkı yalnız bunlara bakar (sunucunun alanları).
    struct Iz: Equatable {
        let id: String
        let turId: String
        let st: SKTrainBolgeDurumu
        let touchT: Double?
        let resT: Double?
        /// Bölgenin turu bu okumada bitmiş mi (`SKTrainTurDurumu.bittiMi`).
        let turBitti: Bool
    }

    /// Yeni olay: hangi bölge, hangi olay; ses çalar mı.
    struct OlayAni: Equatable {
        let bolgeId: String
        let olay: Olay
        /// Turun kapanışı bu okumadaysa oynatıcının tur sesi (`gecisiSoyle`) çalar → bölge sesi çalmaz (çift yok).
        let sesCalar: Bool
    }

    /// Önceki okumaya göre yeni olaylar. Kural (KARAR 143 «bir kez»):
    ///  · ilk okuma (`eski == nil`, açılış/yeniden açılış) → hiç olay yok (eski olay çalmaz);
    ///  · önceki okumada olmayan bölge → olay değil (kilidin sesi `turAc`ta çaldı);
    ///  · durum aynı ve `touchT`/`resT` yeni değilse → olay yok (ikinci okuma tekrar etmez);
    ///  · yeni durumun olayı yoksa (`wait`) → olay yok.
    static func yeniOlaylar(eski: [Iz]?, yeni: [Iz]) -> [OlayAni] {
        guard let eski else { return [] }
        let once = Dictionary(eski.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var cikti: [OlayAni] = []
        for z in yeni {
            guard let o = once[z.id] else { continue }
            let degisti = o.st != z.st || (o.touchT == nil && z.touchT != nil) || (o.resT == nil && z.resT != nil)
            guard degisti, let ol = olay(z.st) else { continue }
            let turKapandi = z.turBitti && !o.turBitti
            cikti.append(OlayAni(bolgeId: z.id, olay: ol, sesCalar: !turKapandi))
        }
        return cikti
    }

    /// Okuma başına TEK ses: sesi çalan son olay (birden çok bölge aynı okumada değiştiyse sonuncusu).
    static func calinacak(_ olaylar: [OlayAni]) -> Olay? {
        olaylar.last { $0.sesCalar }?.olay
    }

    /// Toast'ın taşıyacağı olay: okumanın son olayı (ses çalmasa da gösterilir — tur sesi ayrı katman).
    static func toastOlayi(_ olaylar: [OlayAni]) -> OlayAni? {
        olaylar.last
    }

    /// #540: tost kimliği `<bölge>·<olay>` (`SKKalipBolge.olaylariSoyle`). Tost, değen bölgenin SATIRINA yerleşir
    /// (satır vuruşuyla aynı yerde, aynı anda görünür); o bölgenin satırı yoksa (önceki tur, ekrandan düşmüş) `nil` → tost
    /// grafikte kalır, sessizce yutulmaz.
    static func toastSatiri(toastKimligi: String?, satirlar: [String]) -> String? {
        guard let kimlik = toastKimligi, let ayrac = kimlik.lastIndex(of: "·") else { return nil }
        let bolge = String(kimlik[kimlik.startIndex..<ayrac])
        return satirlar.contains(bolge) ? bolge : nil
    }

    /// #540 kaydırma kapısı: değen satır yalnız oyuncu çizim yapmıyorken (taslak/istek yok), elle kaydırmıyorken ve satır
    /// zaten görünür değilken merkeze kaydırılır — çizimi ya da parmağı bölmez, görünen satırı oynatmaz.
    static func kaydirilsin(cizimde: Bool, elleKaydiriyor: Bool, satirGorunur: Bool) -> Bool {
        !cizimde && !elleKaydiriyor && !satirGorunur
    }

    /// Pilot `.toast` 4500 ms (P04-T013:565) · `.zr.vurus` 1,2 s × 2 (P04-T013:30).
    static let toastSuresi: Double = 4.5
    static let vurusSuresi: Double = 1.2
    static let vurusTekrari = 2

    /// Vuruş kipi: hareket açık → iki vuruş (pilot); oyuncunun hareket düğmesi kapalı ya da sistem Reduce Motion
    /// → tek renk geçişi (yol almayan, kısa).
    enum VurusKipi: Equatable { case ikiVurus, tekGecis }

    static func vurusKipi(hareketAcik: Bool, hareketiAzalt: Bool) -> VurusKipi {
        hareketAcik && !hareketiAzalt ? .ikiVurus : .tekGecis
    }

    /// İki vuruşun amber payı (0…1) — pilot `@keyframes vurus{0%{amber}100%{line}}` `1.2s ease-out 2`:
    /// her vuruş amberden çizgiye ease-out iner. Süre bitince `nil` (kenar çizgi rengine döner).
    static func vurusAmberi(gecen: Double) -> Double? {
        guard gecen.isFinite, gecen >= 0, gecen < vurusSuresi * Double(vurusTekrari) else { return nil }
        let p = gecen.truncatingRemainder(dividingBy: vurusSuresi) / vurusSuresi
        return (1 - p) * (1 - p)
    }

    // ── Bant (pilot `plot` P04-T013:480-500) ─────────────────────────────

    enum BantRolu: String, Equatable {
        case destek, direnc, soluk, taslak
    }

    struct Bant: Equatable {
        let id: String
        let ust: Double
        let alt: Double
        let rol: BantRolu
        /// Pilot `globalAlpha`: taslak .22 · izlenen .16 · sonuçlanmış/void .10.
        let dolgu: Double
        let kesik: Bool
    }

    static let dolguIzlenen = 0.16
    static let dolguBiten = 0.10
    static let dolguTaslak = 0.22

    /// İzlenen bölge (`wait`/`eval`) tarafının rengiyle .16; sonuçlanmış/void bölge soluk .10 — ama yalnız sonucu
    /// grafiğin penceresine düşüyorsa (pilot `z.resT >= kl[0].t`, :455). `pencereBasMs` yoksa (mum yok) biten çizilmez.
    static func bantlar(_ bolgeler: [SKTrainBolgeGorunurDurumu.Bolge], pencereBasMs: Double?) -> [Bant] {
        bolgeler.compactMap { z in
            let ust = max(z.y0, z.y1), alt = min(z.y0, z.y1)
            if z.st.aktif {
                return Bant(id: z.id, ust: ust, alt: alt, rol: z.side == .S ? .destek : .direnc, dolgu: dolguIzlenen, kesik: false)
            }
            guard let bas = pencereBasMs, let r = z.resT, r >= bas else { return nil }
            return Bant(id: z.id, ust: ust, alt: alt, rol: .soluk, dolgu: dolguBiten, kesik: false)
        }
    }

    /// Değme noktasının mumu: `touchT` (ms) değdiği mumun açılışına (UTC sn) oturur — grafik zaman ekseni mum
    /// açılışlarını tanır. Pencerenin dışındaysa (`touchT < pencereBas`, pilot `z.touchT>=t0`) ya da aralık yoksa `nil`.
    static func degmeMumu(touchTMs: Double, aralikSn: Double?, pencereBasMs: Double?) -> Double? {
        guard let a = aralikSn, a > 0, let bas = pencereBasMs, touchTMs.isFinite, touchTMs >= bas else { return nil }
        return floor(touchTMs / 1000 / a) * a
    }

    /// Grafiğin ilk mumunun açılışı (ms) — pencere = mum sayısı × aralık, şimdiden geri (gösterim, para değil).
    static func pencereBasMs(simdiMs: Double, aralikSn: Double?, mumSayisi: Int) -> Double? {
        guard let a = aralikSn, a > 0, mumSayisi > 0 else { return nil }
        return (floor(simdiMs / (a * 1000)) - Double(mumSayisi - 1)) * a * 1000
    }

    /// Taslak bandın tarafı — Server `bolgeYargisi` (`bolge.ts:300`) ile AYNI kural: bant ortası canlı fiyatın
    /// altındaysa DESTEK, değilse DİRENÇ. Grafik içinde ölçülür: fiyat↔y grafik motorunun tekdüze ölçeği (log dahil;
    /// y aşağı büyür), canlı fiyat sunucunun son taze fiyatı (`gorunurDurum.canli`) → y. Yoksa etiket yok. Kilit anı
    /// fiyatı ve MAXH kırpması sunucunun → etiket soru işaretli (pilot «SUPPORT?»).
    static func taslakTarafiY(bas: Double, son: Double, canliY: Double?) -> SKTrainBolgeTarafi? {
        guard let p = canliY, p.isFinite, bas.isFinite, son.isFinite else { return nil }
        return (bas + son) / 2 > p ? .S : .R
    }

    /// Pilot `[4,3]` kesik desen (P04-T013:487).
    static let taslakDeseni: [Double] = [4, 3]

    // ── Yakınlık ölçeği (KARAR 143; ölçek sabitleri sunucunun ders sabitleri FAR · AWAY) ──

    /// Bekleyen bölge: `1 − uzaklik.atr / FAR` (pilot `r=1-g/(FAR*atr)`, :601). Oran sunucunun ATR sayısı.
    static func yakinlik(uzaklikAtr: Double?, far: Double?) -> Double? {
        guard let u = uzaklikAtr, let f = far, u.isFinite, f > 0 else { return nil }
        return min(1, max(0, 1 - u / f))
    }

    /// Puanlanan bölge: `bestAtr / AWAY` (pilot `prog=best/(AWAY*atr)`, :605) — amber.
    static func uzaklasma(bestAtr: Double?, away: Double?) -> Double? {
        guard let b = bestAtr, let a = away, b.isFinite, a > 0 else { return nil }
        return min(1, max(0, b / a))
    }

    // ── K3 odak (pilot `focusZone` :583-587) ─────────────────────────────

    /// Puanlanan (en son değen) → bekleyende sunucunun ATR uzaklığı en küçük olan → (bekleyen yoksa) en son sonuçlanan
    /// (sınanmış: tuttu/kırıldı/tepkisiz). VOID ve SINANMADI sınanmış sayılmaz (Server `sinandiMi`). #542: bekleyen bölge
    /// varken kart bitmiş bölgede kalmaz — oyuncu henüz sonuçlanmamış olanı izler.
    static func odak(_ bolgeler: [SKTrainBolgeGorunurDurumu.Bolge]) -> SKTrainBolgeGorunurDurumu.Bolge? {
        if let e = bolgeler.filter({ $0.st == .eval }).max(by: { ($0.touchT ?? 0) < ($1.touchT ?? 0) }) { return e }
        if let w = bolgeler.filter({ $0.st == .wait && $0.uzaklik != nil })
            .min(by: { ($0.uzaklik?.atr ?? .infinity) < ($1.uzaklik?.atr ?? .infinity) }) { return w }
        return bolgeler.filter { [.held, .broken, .flat].contains($0.st) }.max(by: { ($0.resT ?? 0) < ($1.resT ?? 0) })
    }

    // ── OFFLINE çizim kilidi (pilot `gOrtu` :528-531) ────────────────────

    /// Çizim kilitli mi: sunucunun taze fiyatı yok (`canli == nil`) ya da grafik OFFLINE. Sessiz yutma yok —
    /// kilitliyken örtü + tek satır çizilir ve dokunuş istek kurmaz.
    static func cizimKilitli(canliVar: Bool, grafikCevrimdisi: Bool) -> Bool {
        !canliVar || grafikCevrimdisi
    }
}
