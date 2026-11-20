//
//  SKP03Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P03 parçaları (R3 I7 · Brif 549)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  P03 «Kırılım: gerçek mi, sahte mi?» dersinin izleme yüzeyi (pilot
//  `P03-T014` :17-38 CSS · :701-732 `renderK2` · :843-854 kare 5):
//   · SEMBOL SEKMELERİ — BTC · ETH · SOL; grafiğin sembolü vurgulu kenar.
//     Sekme sözü: «BREAK ↑» (karar bekleyen çağrı) · «SCORING n/5» (puanlanan) ·
//     «OUTSIDE ↑» (fiyat aralık dışında) · «↑0.12 ↓0.30» (aralığa uzaklık %).
//   · İZLEME IZGARASI — sembol başına satır: izliyor soluk + veri uzaklık ·
//     puanlanıyor amber «↑ ENTER NOW» + n/5 · dışarıda amber + veri ↑/↓.
//   · BEKLEME KARTI — «Waiting for a break» + soluk `m:ss` rozeti (karar f /
//     KARAR 145: piyasa bekleniyor SOLUK; karar bekleniyor amber ● çağrı
//     kartındadır) · ÜSTE ↑ / ALTA ↓ uzaklık satırları · ızgara.
//   · TUR SONU ÜÇLÜSÜ — BREAKS metin · HELD veri · FELL BACK zarar, büyük değer.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · KARAR 146) ═══════════════════════════════
//  Aralık, fiyat, uzaklık (yüzde + fiyat), hal, puanlanan mum, olay mumu
//  sunucunun `p03Izleme`sinden (Server 542 `kalip/cagri.ts` `p03Izleme`);
//  üçlü sunucunun karnesinden (`cagriKarnesi`: `kirilim` · `tuttu` ·
//  `geriDondu`). İstemci yalnız biçimler ve rolü seçer. `p03Izleme` null =
//  bir sembolün taze tiki yok → OFFLINE (ızgara çizilmez, tek satır).
//  Server 542 K5: pencere dolmuş ama `YOK` yazılmamış tur `hal: puanlaniyor`,
//  `puanlanan: 0` gelir → «SCORING 0/5» (puanlanıyor), sıfır puan değil.
//  Geri sayım çubuğu oranı = kalan ÷ dersin `CALL_S` sabiti (pilot `sec/CALL_S`;
//  kalan sunucunun `sonKararMs`inden, saniyeye yukarı yuvarlı — pilot `Math.ceil`).
//  Bekleme süresi: son çağrının bittiği an (sunucunun `kararAni`, yoksa
//  `sonKararMs`), çağrı yoksa seferin açılışı → şimdiye geçen (pilot `waitSince`;
//  yalnız gösterim, sayıya girmez).
//  Kural saf katmanda (`SKP03Sunum`, Foundation; `P03-SAF:BAS…SON`): nöbet
//  `sk_p03_parcalari_549_guard` bu bloğu kesip swiftc'de fikstürle sınar.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  Yok (pilotta sekme/ızgara sessiz; plan §3.3 kataloğu). Çubuk genişliği
//  `RDLMotion.state` (`SKOlcekCubugu`, Reduce Motion kapılı).
//

import SwiftUI

// P03-SAF:BAS

enum SKP03Sunum {
    /// Sunucunun `p03Izleme` satırı (Foundation aynası; `SKTrainP03IzlemeSatiri`ndan).
    struct Satir: Equatable {
        let sembol: String
        let ust: Double
        let alt: Double
        /// Sunucunun canlı fiyatı — uzaklığın hanesi bu fiyatın hanesidir (pilot `px`).
        let fiyat: Double
        let yukariYuzde: Double
        let yukariFiyat: Double
        let asagiYuzde: Double
        let asagiFiyat: Double
        /// `izliyor` · `kirilim` · `puanlaniyor` · `disarida`; bilinmeyen → izliyor sayılmaz (`nil` hal).
        let hal: String
        let disariYon: Int?
        let puanlanan: Int?
        let puanMumu: Int
        let olayMumuMs: Double?
    }

    /// Seferin bitmemiş çağrısı (sunucunun `karar.yon` · `gorunurDurum.secim` · `karar.seviye`).
    struct Tur: Equatable {
        let sembol: String
        let yon: Int?
        let secim: String?
    }

    enum Rol: String, Equatable { case soluk, amber, veri, metin, zarar }

    // MARK: Biçim

    /// «BTCUSDT» → «BTC» (pilot `base`): yalnız sondaki USDT düşer.
    static func kisa(_ sembol: String) -> String {
        sembol.hasSuffix("USDT") && sembol.count > 4 ? String(sembol.dropLast(4)) : sembol
    }

    /// Yön oku (pilot `dirL`): 1 → ↑ · −1 → ↓ · yok → "".
    static func ok(_ yon: Int?) -> String {
        switch yon {
        case .some(1): return "↑"
        case .some(-1): return "↓"
        default: return ""
        }
    }

    /// İşaretsiz yüzde (pilot `CK.yuzde`): EN `0.12%` · TR `%0,12`.
    static func yuzde(_ p: Double, hane: Int, dil: SKParaDili) -> String {
        guard p.isFinite else { return "—" }
        return SKSayi.yuzdeIsaretsiz(p.magnitude, dil: dil, hane: hane)
    }

    /// «n/m» — puanlanan mum yoksa «—/m».
    static func sayac(_ n: Int?, _ m: Int, dil: SKParaDili) -> String {
        (n.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—") + "/" + SKSayi.sayi(Double(m), hane: 0, dil: dil)
    }

    // MARK: Sekme (pilot :702-710)

    enum Sekme: Equatable {
        /// Karar bekleyen çağrı: «BREAK ↑».
        case kirilim(ok: String)
        /// Puanlanan çağrı: «SCORING n/5».
        case puan(sayac: String)
        /// Fiyat aralık dışında: «OUTSIDE ↑».
        case disarida(ok: String)
        /// İzliyor: «↑0.12 ↓0.30» (yüzde, iki hane, işaretsiz sayı).
        case uzaklik(String)
    }

    static func sekme(_ s: Satir, tur: Tur?, dil: SKParaDili) -> Sekme {
        switch s.hal {
        case "kirilim": return .kirilim(ok: ok(tur?.yon))
        case "puanlaniyor": return .puan(sayac: sayac(s.puanlanan, s.puanMumu, dil: dil))
        case "disarida": return .disarida(ok: ok(s.disariYon))
        default:
            return .uzaklik("↑" + SKSayi.sayi(s.yukariYuzde, hane: 2, dil: dil) + " ↓" + SKSayi.sayi(s.asagiYuzde, hane: 2, dil: dil))
        }
    }

    /// Sekme sözünün rolü: karar/puan/dışarıda amber · izliyor veri.
    static func sekmeRolu(_ s: Sekme) -> Rol {
        if case .uzaklik = s { return .veri }
        return .amber
    }

    // MARK: İzleme ızgarası (pilot :724-730)

    enum Izleme: Equatable {
        case izliyor(deger: String)
        case kirilim(ok: String)
        /// «scoring ↑ ENTER NOW» + «n/5»; seçim sunucunun `secim`i (`GIR` · `BEKLE` · `GEC` · `YOK`).
        case puanlaniyor(ok: String, secim: String?, sayac: String)
        case disarida(ok: String)
    }

    static func izleme(_ s: Satir, tur: Tur?, dil: SKParaDili) -> Izleme {
        switch s.hal {
        case "kirilim": return .kirilim(ok: ok(tur?.yon))
        case "puanlaniyor": return .puanlaniyor(ok: ok(tur?.yon), secim: tur?.secim, sayac: sayac(s.puanlanan, s.puanMumu, dil: dil))
        case "disarida": return .disarida(ok: ok(s.disariYon))
        default: return .izliyor(deger: "↑" + yuzde(s.yukariYuzde, hane: 2, dil: dil) + " ↓" + yuzde(s.asagiYuzde, hane: 2, dil: dil))
        }
    }

    /// (söz, değer) rolleri — brif: izliyor soluk · puanlanıyor amber · dışarıda amber + veri ok.
    static func izlemeRolu(_ i: Izleme) -> (soz: Rol, deger: Rol) {
        switch i {
        case .izliyor: return (.soluk, .veri)
        case .kirilim: return (.amber, .amber)
        case .puanlaniyor: return (.amber, .metin)
        case .disarida: return (.amber, .veri)
        }
    }

    // MARK: Tur satırı (pilot :731 `ri.next/ROUND`)

    /// Sıradaki kırılımın turdaki yeri: (sunucunun yer verdiği çağrı sayısı mod ROUND) + 1 «n/ROUND» (pilot
    /// `next=(idx%ROUND)+1`). ROUND yoksa «—».
    static func siradaki(sayilan: Int, tur: Int?, dil: SKParaDili) -> String {
        guard let t = tur, t > 0 else { return "—" }
        return sayac((max(0, sayilan) % t) + 1, t, dil: dil)
    }

    // MARK: Uzaklık satırları (pilot :719 `uz`)

    /// Sınıra uzaklık: içerideyse «0.123% · $164.00» (veri); sınırın ötesindeyse yalnız yüzde, «outside by» sözüyle.
    /// Dolar farkının hanesi SEMBOLÜN fiyatının hanesidir (`fiyatBasamagi(referans)`, pilot `'$'+px(a)`): BTC farkı
    /// $164 → «$164.00» · TR «$164,00» (farkın kendi büyüklüğüyle 3 hane TR'de «$164,000» = 164 bin gibi okunurdu).
    static func uzaklik(yuzde p: Double, fiyat f: Double, referans: Double, dil: SKParaDili) -> (disarida: Bool, metin: String) {
        if p < 0 { return (true, yuzde(p, hane: 3, dil: dil)) }
        return (false, yuzde(p, hane: 3, dil: dil) + " · $" + SKSayi.sayi(f.magnitude, hane: SKSanalDolar.fiyatBasamagi(referans), dil: dil))
    }

    // MARK: Geri sayım çubuğu (pilot :694 `sec/CALL_S`)

    /// Kalan saniye (yukarı yuvarlı) ÷ `CALL_S`, 0…1. Bitiş ya da sabit yoksa `nil` (boş çubuk; uydurma oran yok).
    static func sayacOrani(kalanSn: Double?, cagriSn: Double?) -> Double? {
        guard let k = kalanSn, let c = cagriSn, k.isFinite, c.isFinite, c > 0 else { return nil }
        return min(1, max(0, max(0, k).rounded(.up) / c))
    }

    // MARK: Bekliyor iki renk (KARAR 145)

    /// Karar bekleniyor → amber ● · piyasa bekleniyor → soluk.
    static func bekliyorRolu(kararBekliyor: Bool) -> Rol { kararBekliyor ? .amber : .soluk }

    /// Karar bekleniyor mu: tur BEKLIYOR VE sunucu seçim yazmamış. Seçim yazılmış BEKLIYOR (BEKLE kapanışı ya da
    /// süresi dolmuş `YOK` puanlanıyor) piyasayı bekler → soluk (canlı pencere 21:50 ölçtü: amber ● basılıyordu).
    static func kararBekliyorMu(bekliyor: Bool, secim: String?) -> Bool { bekliyor && secim == nil }

    // MARK: Bekleme süresi (pilot `waitSince`)

    /// Son çağrının bitiş anı (ms): karar anı, yoksa son karar anı; hiç çağrı yoksa seferin açılışı.
    static func beklemeBasiMs(cagriBitisleri: [Double], seferAcildiMs: Double?) -> Double? {
        let adaylar = cagriBitisleri.filter(\.isFinite) + (seferAcildiMs.map { [$0] } ?? [])
        return adaylar.max()
    }

    static func beklemeMetni(basMs: Double?, simdiMs: Double) -> String? {
        guard let b = basMs, b.isFinite, simdiMs.isFinite else { return nil }
        return SKM3Bicim.gecen(max(0, simdiMs - b) / 1000)
    }

    // MARK: Grafik

    /// Grafiğin sembolü: karar bekleyen çağrı › oyuncunun seçtiği sekme › puanlanan sembol › ilk sembol.
    static func grafikSembolu(cagri: String?, secili: String?, satirlar: [Satir], semboller: [String]) -> String? {
        if let cagri { return cagri }
        if let secili, semboller.contains(secili) { return secili }
        if let p = satirlar.first(where: { $0.hal == "puanlaniyor" }) { return p.sembol }
        return semboller.first
    }

    /// Kırılan seviye ayrı çizgi mi (pilot :589 `|level−hi|>1e-9 && |level−lo|>1e-9`).
    static func seviyeAyri(_ seviye: Double?, ust: Double?, alt: Double?) -> Bool {
        guard let s = seviye, s.isFinite else { return false }
        return (ust.map { abs(s - $0) > 1e-9 } ?? true) && (alt.map { abs(s - $0) > 1e-9 } ?? true)
    }

    /// Olay mumu işareti (pilot :607-611): sunucunun `olayMumuMs`i + yön → (mum açılışı sn, yukarı mı).
    static func isaret(olayMumuMs: Double?, yon: Int?) -> (zamanSn: Double, yukari: Bool)? {
        guard let ms = olayMumuMs, ms.isFinite, let y = yon, y != 0 else { return nil }
        return (ms / 1000, y > 0)
    }

    // MARK: Tur sonu üçlüsü (pilot kare 5 `.uc`)

    struct Uclu: Equatable {
        let kirilim: String
        let tuttu: String
        let geriDondu: String
    }

    /// Sunucunun karnesi `kirilim` · `tuttu` · `geriDondu`; kırılım 0 ya da alan yoksa üçü de «—» (pilot boş hâl).
    /// X29 (pilot P03-T014 `renderK5` `real` = «5'lik tur bitti»): tur bitene dek «—» — sefer sürüyorsa ve sunucu
    /// cümleyi henüz vermediyse ara sayı gösterilmez (P15 kare 5 ile aynı kural).
    static func uclu(kirilim: Double?, tuttu: Double?, geriDondu: Double?, seferAcik: Bool, cumleVar: Bool, dil: SKParaDili) -> Uclu {
        func s(_ x: Double?) -> String { x.flatMap { $0.isFinite ? SKSayi.sayi($0, hane: 0, dil: dil) : nil } ?? "—" }
        guard !seferAcik || cumleVar, let n = kirilim, n.isFinite, n > 0 else { return Uclu(kirilim: "—", tuttu: "—", geriDondu: "—") }
        return Uclu(kirilim: s(n), tuttu: s(tuttu), geriDondu: s(geriDondu))
    }

    /// Üçlünün rolleri: BREAKS metin · HELD veri · FELL BACK zarar (brif 549 madde 3).
    static let ucluRolleri: (kirilim: Rol, tuttu: Rol, geriDondu: Rol) = (.metin, .veri, .zarar)
}

// P03-SAF:SON

extension SKP03Sunum {
    @MainActor
    static func renk(_ r: Rol) -> Color {
        switch r {
        case .soluk: return .rdlSoluk
        case .amber: return .rdlAmber
        case .veri: return .rdlVeri
        case .metin: return .rdlMetin
        case .zarar: return .rdlZarar
        }
    }

    /// Model satırı → saf satır (sembol grafiğin/terminalin biçiminde: «BTCUSDT» → «BTC»).
    static func satir(_ s: SKTrainP03IzlemeSatiri) -> Satir {
        Satir(sembol: SKTerminalBeslemeSaati.temizle(s.sembol), ust: s.ust, alt: s.alt, fiyat: s.fiyat, yukariYuzde: s.yukariUzaklik.yuzde, yukariFiyat: s.yukariUzaklik.fiyat,
              asagiYuzde: s.asagiUzaklik.yuzde, asagiFiyat: s.asagiUzaklik.fiyat, hal: s.hal.rawValue, disariYon: s.disariYon,
              puanlanan: s.puanlanan, puanMumu: s.puanMumu, olayMumuMs: s.olayMumuMs.map(Double.init))
    }

    /// Seçim kodunun sözü (Server `CAGRI_SECIMLERI` + `YOK`).
    static func secimSozu(_ s: String?) -> String? {
        switch s {
        case "GIR": return AppLocale.t("sk.train.p03.gir", value: "ENTER NOW")
        case "BEKLE": return AppLocale.t("sk.train.p03.bekle", value: "WAIT")
        case "GEC": return AppLocale.t("sk.train.p03.gec", value: "PASS")
        case "YOK": return AppLocale.t("sk.train.p03.secilmedi", value: "NO CHOICE")
        default: return nil
        }
    }

    static func sekmeSozu(_ s: Sekme) -> String {
        switch s {
        case .kirilim(let ok): return AppLocale.t("sk.train.p03.sekme.kirilim", ok)
        case .puan(let sayac): return AppLocale.t("sk.train.p03.sekme.puan", sayac)
        case .disarida(let ok): return AppLocale.t("sk.train.p03.sekme.disarida", ok)
        case .uzaklik(let m): return m
        }
    }
}

// MARK: - Sembol sekmeleri

/// Pilot `.sym-tabs` (P03-T014:17-20): üç eşit sütun, 6 pt köşe, çizgi kenar; grafiğin sembolü vurgu kenarı.
struct SKP03SembolSekmeleri: View {
    let satirlar: [SKP03Sunum.Satir]
    let turlar: [SKP03Sunum.Tur]
    /// Grafikte gösterilen sembol (vurgulu sekme).
    let gosterilen: String?
    let sec: (String) -> Void

    var body: some View {
        let dil = AppLocale.paraDili
        HStack(spacing: normalizeWidth(6)) {
            ForEach(satirlar, id: \.sembol) { s in
                let sekme = SKP03Sunum.sekme(s, tur: turlar.first { $0.sembol == s.sembol }, dil: dil)
                let on = s.sembol == gosterilen
                // his:[YOK] — sekme yalnız grafiğin sembolünü değiştirir; pilot sekmesi sessiz (P03-T014:702), plan §3.3
                // kataloğunda sekme sesi yok.
                Button { sec(s.sembol) } label: {
                    VStack(spacing: normalizeHeight(2)) {
                        Text(verbatim: SKP03Sunum.kisa(s.sembol))
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                        Text(verbatim: SKP03Sunum.sekmeSozu(sekme))
                            .rdlYazi(.satir)
                            .monospacedDigit()
                            .foregroundStyle(SKP03Sunum.renk(SKP03Sunum.sekmeRolu(sekme)))
                            .skTekSatir()
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, normalizeWidth(4))
                    .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(on ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

// MARK: - İzleme ızgarası

/// Pilot `.izle` (P03-T014:36-37): sembol · söz · değer (sağa dayalı).
struct SKP03IzlemeIzgarasi: View {
    let satirlar: [SKP03Sunum.Satir]
    let turlar: [SKP03Sunum.Tur]
    /// Pilot :731 «ROUND · next break · n/5» — sunucunun yer verdiği çağrı sayısı + dersin `ROUND` sabiti.
    var sayilan = 0
    var turBoyu: Int? = nil

    var body: some View {
        let dil = AppLocale.paraDili
        // #443 (TF 2017 son tarama 7 AX1 EN «RO…»): etiket sütunu sabit 36 pt idi; AX1'de «ROUND» 0,76'da da sığmayıp
        // kesiliyordu. X417 `KeyNetworkSerit` kalıbı: satırlar tek `Grid`; etiket sütunu etiketlerin EN GENİŞİ kadar (en az
        // bugünkü 36 pt → L'de aynı), etiket kendi doğal eninde tek satır, küçülmez; söz kalanı alıp SARAR, değer doğal
        // eninde tek satır. Aynı ızgarada hiçbir yazı küçülmez → tek rol, tek punto.
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: RDLOlcu.yogunKartIcBosluk, verticalSpacing: normalizeHeight(4)) { // pilot `.izle` gap 10 = RDL ritminin 10'u
            ForEach(satirlar, id: \.sembol) { s in
                let i = SKP03Sunum.izleme(s, tur: turlar.first { $0.sembol == s.sembol }, dil: dil)
                let rol = SKP03Sunum.izlemeRolu(i)
                let (soz, deger) = Self.metin(i)
                Self.satir(etiket: Text(verbatim: SKP03Sunum.kisa(s.sembol)),
                           soz: Text(verbatim: soz), sozRengi: SKP03Sunum.renk(rol.soz),
                           deger: deger, degerRengi: SKP03Sunum.renk(rol.deger))
            }
            // Pilot :731: etiket · soluk «next break» · n/ROUND.
            Self.satir(etiket: Text(AppLocale.t("sk.train.etiket.tur", value: "ROUND")),
                       soz: Text(AppLocale.t("sk.train.p03.izle.siradaki", value: "next break")), sozRengi: Color.rdlSoluk,
                       deger: SKP03Sunum.siradaki(sayilan: sayilan, tur: turBoyu, dil: dil), degerRengi: Color.rdlMetin)
        }
    }

    // P03-IZGARA-SATIRI:BAS
    private static func satir(etiket: Text, soz: Text, sozRengi: Color, deger: String, degerRengi: Color) -> some View {
        GridRow(alignment: .firstTextBaseline) {
            etiket
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
                .fixedSize()   // doğal en: sütun etiketin kendisi kadar, ölçek tabanına hiç inmez
                .frame(minWidth: normalizeWidth(36), alignment: .leading)
            // Söz + değer TEK hücrede (sağa dayalı değer, pilot `.izle`): söz kendi satırının değerine kadar sarar.
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                soz
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(sozRengi)
                    .skSatirSarar()
                    .layoutPriority(1)
                Spacer(minLength: normalizeWidth(6))
                Text(verbatim: deger)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(degerRengi)
                    .lineLimit(1)
                    .fixedSize()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    // P03-IZGARA-SATIRI:SON

    private static func metin(_ i: SKP03Sunum.Izleme) -> (String, String) {
        switch i {
        case .izliyor(let d):
            return (AppLocale.t("sk.train.p03.izle.izliyor", value: "watching"), d)
        case .kirilim(let ok):
            return (AppLocale.t("sk.train.p03.sekme.kirilim", ok), "")
        case .puanlaniyor(let ok, let secim, let sayac):
            // Pilot :625 `chL = c ? CH[c] : '—'`: sunucunun `YOK`u (pilot `none`) «NO CHOICE/SEÇİLMEDİ» (:622); seçim alanı
            // boşken (542 K5: pencere doldu, YOK henüz yazılmadı) «—» (orkestra 549 · Onay 185 notu).
            let ne = [ok, SKP03Sunum.secimSozu(secim) ?? "—"].filter { !$0.isEmpty }.joined(separator: " ")
            return (AppLocale.t("sk.train.p03.izle.puanlaniyor", ne), sayac)
        case .disarida(let ok):
            return (AppLocale.t("sk.train.p03.izle.disarida", value: "outside · next exit counts"), ok)
        }
    }
}

// MARK: - Bekleme kartının gövdesi

/// Pilot `data-mod="waiting"` (P03-T014:96-104): başlık + soluk süre rozeti · ÜSTE ↑ / ALTA ↓ · ızgara.
/// `p03Izleme` null → OFFLINE tek satır (pilot `data-mod="offline"`; söz katalogdaki MARKET_OFFLINE).
struct SKP03BeklemeGovdesi: View {
    let satirlar: [SKP03Sunum.Satir]?
    let turlar: [SKP03Sunum.Tur]
    let gosterilen: String?
    let beklemeBasiMs: Double?
    var sayilan = 0
    var turBoyu: Int? = nil

    var body: some View {
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p03.bekleniyor", value: "Waiting for a break"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                // Geçen süre: bitişi yok → `CountdownSchedule(deadline: nil, saniyelik: true)` (bilerek saniyelik).
                SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
                    if let m = SKP03Sunum.beklemeMetni(basMs: beklemeBasiMs,
                                                       simdiMs: SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1000) {
                        SKRozet(metin: m, renk: SKP03Sunum.renk(SKP03Sunum.bekliyorRolu(kararBekliyor: false)))
                    }
                }
            }
            if let satirlar {
                if let s = satirlar.first(where: { $0.sembol == gosterilen }) {
                    uzaklikSatiri(AppLocale.t("sk.train.p03.uste", value: "TO HIGH ↑"), s.yukariYuzde, s.yukariFiyat, s.fiyat, dil)
                    uzaklikSatiri(AppLocale.t("sk.train.p03.alta", value: "TO LOW ↓"), s.asagiYuzde, s.asagiFiyat, s.fiyat, dil)
                }
                SKP03IzlemeIzgarasi(satirlar: satirlar, turlar: turlar, sayilan: sayilan, turBoyu: turBoyu)
            } else {
                SKYuzeyDurumu(metin: AppLocale.t("sk.train.hata.MARKET_OFFLINE", value: "OFFLINE · no live price, no round opens."),
                              renk: .rdlSoluk)
            }
        }
    }

    private func uzaklikSatiri(_ etiket: String, _ yuzde: Double, _ fiyat: Double, _ referans: Double, _ dil: SKParaDili) -> some View {
        let u = SKP03Sunum.uzaklik(yuzde: yuzde, fiyat: fiyat, referans: referans, dil: dil)
        return SKKotasyonSatiri(etiket: etiket,
                                deger: u.disarida ? AppLocale.t("sk.train.p03.disaridaFark", u.metin) : u.metin,
                                degerRengi: u.disarida ? .rdlAmber : .rdlVeri)
    }
}

// MARK: - Aralık · fiyat üçlüsü + hacim satırı (pilot kare 2 :118-124)

/// Pilot `.uc`: RANGE HIGH (veri) · PRICE · RANGE LOW (veri), büyük değer — grafiğin sembolünün sunucu satırından;
/// satır yoksa «—». Altında grafik; grafiğin altında «VOLUME · AVG 20 = x BTC» (ortalama sunucunun `karar.ortHacim`i —
/// `p03Izleme` taşımaz, o sembolde süren çağrı yoksa «—»).
struct SKP03FiyatUclusu: View {
    let satir: SKP03Sunum.Satir?

    // P03-UCLU:BAS
    /// #446 (TF 2017 son tarama 8 AX1 TR «ARALIK TEP…»): üç sütun yalnız DOĞAL eninde sığarsa (etiket + değer tam,
    /// sütun arası 12 pt — EN «RANGE HIGH PRICE» bitişik okunmasın); sığmazsa ÜÇÜ BİRDEN etiket solda / değer sağda
    /// satırlara iner. Hiçbir yazı kesilmez, küçülmez (tek punto).
    var body: some View {
        let dil = AppLocale.paraDili
        let ucu: [(String, String?, Color)] = [
            (AppLocale.t("sk.train.p03.aralikTepe", value: "RANGE HIGH"), satir.map { SKSanalDolar.fiyat($0.ust, dil: dil) }, .rdlVeri),
            (AppLocale.t("PRICE", value: "PRICE"), satir.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) }, .rdlMetin),
            (AppLocale.t("sk.train.p03.aralikDip", value: "RANGE LOW"), satir.map { SKSanalDolar.fiyat($0.alt, dil: dil) }, .rdlVeri),
        ]
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: normalizeWidth(12)) {
                ForEach(0..<3, id: \.self) { i in
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        Self.etiket(ucu[i].0).fixedSize()
                        Self.deger(ucu[i].1, ucu[i].2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                ForEach(0..<3, id: \.self) { i in
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                        Self.etiket(ucu[i].0).layoutPriority(1)
                        Spacer(minLength: normalizeWidth(8))
                        Self.deger(ucu[i].1, ucu[i].2)
                    }
                }
            }
        }
    }

    private static func etiket(_ s: String) -> some View {
        Text(verbatim: s)
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skSatirSarar()   // yan yana dalda dıştan `fixedSize()` → doğal en, tek satır
    }

    private static func deger(_ deger: String?, _ renk: Color) -> some View {
        Text(verbatim: deger ?? "—")
            .rdlYazi(.buyukDeger)
            .monospacedDigit()
            .foregroundStyle(deger == nil ? Color.rdlSoluk : renk)
            .skTekSatir()
            .fixedSize()   // değer doğal eninde: ölçek tabanına hiç inmez, kesilmez
    }
    // P03-UCLU:SON
}

/// Pilot :124 «VOLUME ……… AVG 20 = 4,419.06 SOL».
struct SKP03HacimSatiri: View {
    let sembol: String
    let ortHacim: Double?
    let mumSayisi: Int?

    var body: some View {
        let dil = AppLocale.paraDili
        HStack(spacing: normalizeWidth(8)) {
            Text(AppLocale.t("sk.train.p03.hacim", value: "VOLUME"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: deger(dil))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    private func deger(_ dil: SKParaDili) -> String {
        guard let h = ortHacim, let n = mumSayisi else { return "—" }
        return AppLocale.t("sk.train.p03.ortHacimDeger", SKSayi.sayi(Double(n), hane: 0, dil: dil),
                           SKSayi.sayi(h, hane: 0...2, dil: dil) + " " + SKP03Sunum.kisa(sembol))
    }
}

// MARK: - Tur sonu üçlüsü

/// Pilot kare 5 `.uc` (P03-T014:166-170): BREAKS · HELD · FELL BACK, büyük değer.
struct SKP03Uclusu: View {
    let uclu: SKP03Sunum.Uclu

    var body: some View {
        let r = SKP03Sunum.ucluRolleri
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            kolon(AppLocale.t("sk.train.p03.uclu.kirilim", value: "BREAKS"), uclu.kirilim, r.kirilim)
            kolon(AppLocale.t("sk.train.p03.tuttu", value: "HELD"), uclu.tuttu, r.tuttu)
            kolon(AppLocale.t("sk.train.p03.geriDondu", value: "FELL BACK"), uclu.geriDondu, r.geriDondu)
        }
    }

    private func kolon(_ etiket: String, _ deger: String, _ rol: SKP03Sunum.Rol) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Text(verbatim: deger)
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(deger == "—" ? Color.rdlSoluk : SKP03Sunum.renk(rol))
                .skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
// MARK: - Fikstür önizlemesi (yalnız DEBUG · `-sk_549_p03_onizleme <izleme|cagri|karne|offline>`)

/// Brif 549 kabulü «izleme (üç sembol) · çağrı anı · seçim sonrası · tur sonu üçlüsü» karelerini canlı kırılım
/// gelmeden de alabilmek için (543/545/548 emsali). Satırlar ve turlar grafiğin GERÇEK son mumları etrafında kurulur
/// (fiyat = son kapanış, ortalama hacim = son 20 kapanmış mumun hacmi); karne nöbet fikstürünün Server `cagriKarnesi`
/// çıktısıdır (`sk_p03_parcalari_549_fikstur.json` › `bes`). Yalnız kare için; Release'te yok, oyuncu görmez.
enum SKP03Onizleme {
    static var hal: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_549_p03_onizleme"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    struct Piyasa: Equatable { let fiyat: Double; let ortHacim: Double }

    /// Açılış anı (çağrı penceresi bundan 42 sn sonra kapanır; kare sırasında sabit).
    static let baslangic = Date()

    @MainActor static func piyasalar(_ semboller: [String]) async -> [String: Piyasa] {
        var p: [String: Piyasa] = [:]
        for s in semboller {
            guard let m = try? await SKPiyasaServisi.ortak.klines(sembol: s, aralik: "15m", limit: 21), let son = m.last else { continue }
            let hacim = m.dropLast().map(\.volume)
            p[s] = Piyasa(fiyat: son.close, ortHacim: hacim.isEmpty ? 0 : hacim.reduce(0, +) / Double(hacim.count))
        }
        return p
    }

    private static var mumMs: Double { (baslangic.timeIntervalSince1970 / 900).rounded(.down) * 900_000 }

    /// (üst, alt, hal, dışarı yönü, puanlanan)
    private static func kurgu(_ s: String, _ p: Double) -> (Double, Double, String, Int?, Int?) {
        switch (hal, s) {
        case ("cagri"?, "BTC"): return (p * 0.9992, p * 0.992, "kirilim", nil, nil)
        case ("cagri"?, _): return (p * 1.004, p * 0.994, "izliyor", nil, nil)
        case (_, "ETH"): return (p * 1.003, p * 0.995, "puanlaniyor", nil, 3)
        case (_, "SOL"): return (p * 1.006, p * 1.0008, "disarida", -1, nil)
        default: return (p * 1.004, p * 0.994, "izliyor", nil, nil)
        }
    }

    static func satirlar(_ pz: [String: Piyasa]) -> [SKP03Sunum.Satir]? {
        guard hal != "offline" else { return nil }
        return ["BTC", "ETH", "SOL"].compactMap { s in
            guard let p = pz[s]?.fiyat else { return nil }
            let (u, a, h, y, n) = kurgu(s, p)
            let olay: Double? = h == "kirilim" ? mumMs : (h == "puanlaniyor" ? mumMs - 3 * 900_000 : nil)
            return SKP03Sunum.Satir(sembol: s, ust: u, alt: a, fiyat: p, yukariYuzde: (u - p) / p * 100, yukariFiyat: u - p,
                                   asagiYuzde: (p - a) / p * 100, asagiFiyat: p - a, hal: h, disariYon: y,
                                   puanlanan: n, puanMumu: 5, olayMumuMs: olay)
        }
    }

    /// Süren çağrılar: `cagri` → BTC karar bekliyor · öteki hâllerde ETH «HEMEN GİR» puanlanıyor (dolumlu, LVL ayrı).
    static func turlar(_ pz: [String: Piyasa]) -> [SKTrainTurDTO] {
        let iso = ISO8601DateFormatter()
        func tur(_ id: String, _ s: String, durum: String, karar: [String: Any], gorunur: [String: Any], dolum: [[String: Any]]) -> SKTrainTurDTO? {
            let j: [String: Any] = ["id": id, "sira": 1, "kalip": "cagri", "durum": durum, "sembol": s + "USDT", "aralik": "15m",
                                    "karar": karar, "ucretP1x": 0, "oyuncuKarari": false, "olusturuldu": iso.string(from: baslangic),
                                    "dolumlar": dolum, "gorunurDurum": gorunur]
            guard let d = try? JSONSerialization.data(withJSONObject: j) else { return nil }
            return try? JSONDecoder().decode(SKTrainTurDTO.self, from: d)
        }
        if hal == "cagri", let b = pz["BTC"] {
            let (u, a, _, _, _) = kurgu("BTC", b.fiyat)
            return [tur("onizleme.btc", "BTC", durum: "BEKLIYOR",
                        karar: ["yon": 1, "ust": u, "alt": a, "seviye": u, "ortHacim": b.ortHacim],
                        gorunur: ["sonKararMs": (baslangic.timeIntervalSince1970 + 42) * 1000, "puanlanan": 0, "puanMumu": 5],
                        dolum: [])].compactMap { $0 }
        }
        guard hal != "offline", let e = pz["ETH"] else { return [] }
        let p = e.fiyat
        return [tur("onizleme.eth", "ETH", durum: "ACIK",
                    karar: ["yon": 1, "ust": p * 0.9985, "alt": p * 0.990, "seviye": p * 0.9985, "ortHacim": e.ortHacim],
                    gorunur: ["secim": "GIR", "sonKararMs": baslangic.timeIntervalSince1970 * 1000 - 2_700_000, "puanlanan": 3,
                              "puanMumu": 5, "turYeri": ["turNo": 1, "yer": 2]],
                    dolum: [["zaman": iso.string(from: baslangic), "fiyat": String(p * 0.9990), "adet": String(1000 / (p * 0.9990)),
                             "yon": "BUY", "ucretP1x": 100, "kaynak": "CANLI"]])].compactMap { $0 }
    }

    /// Server `cagriKarnesi` › nöbet fikstürü `bes` (5 kırılım · 2 tuttu · 3 döndü).
    static var karne: [String: SKHamJSON]? {
        try? JSONDecoder().decode([String: SKHamJSON].self, from: Data(karneJSON.utf8))
    }

    private static let karneJSON = #"{"secimler":{"GIR":{"n":3,"tuttu":1,"geriDondu":2,"islem":3,"brutP1x":17,"netP1x":-583,"ucretP1x":600},"BEKLE":{"n":1,"tuttu":0,"geriDondu":1,"islem":0,"brutP1x":null,"netP1x":null,"ucretP1x":0},"GEC":{"n":1,"tuttu":1,"geriDondu":0,"islem":0,"brutP1x":null,"netP1x":null,"ucretP1x":0},"YOK":{"n":0,"tuttu":0,"geriDondu":0,"islem":0,"brutP1x":null,"netP1x":null,"ucretP1x":0}},"kirilim":5,"tuttu":2,"geriDondu":3,"brutP1x":17,"ucretP1x":600,"netP1x":-583,"bekleEngel":{"n":0,"geriDondu":0},"birakilan":{"n":1,"tuttu":1,"karsiOlguNetP1x":260},"void":{"n":0,"ucretP1x":0}}"#
}
#endif
