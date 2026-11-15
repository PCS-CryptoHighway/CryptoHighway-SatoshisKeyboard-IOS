//
//  SKTrainRolSunum.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · rol kuralları — saf sunum (Blok 535-a, R3 §7)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Denetim `DENETIM-KAYIP-TRAIN-GORSEL-2026-10-28` §7: aynı rol Train'in
//  ekranlarında farklı çiziliyordu. Orkestra 938ef051 kararları (plan §0.3
//  «M0 taslağı kaynak» + rol kuralı) burada TEK tabloda; kalıplar yalnız
//  buradan okur:
//   1 · Fiyat seviyesi (pilot/M0 token'ı): ENTRY data · TP amber · SL loss —
//       çizgi, etiket, değer; her kalıpta.
//   2 · Geri sayım vurgusu: kalan ≤ 60 sn amber, üstü metin (her geri sayım).
//       Yuvarlama ayrı kural (`SKM3Bicim.kalan`/`sure`, kalan yukarı) — değişmez.
//   3 · Bölge sonucu TUTTU / GERİ DÖNDÜ: veri / zarar (rozet, satır, karne).
//   4 · Karar tuşu sesi: basışta tek `action`·`.light` (oynatıcı); işlem
//       AÇILDIYSA (sunucu cevabında turun dolumu arttı) ya da P04 bölge kilidi
//       kabul edildiyse `tradeOpen`·`.medium`, bir kez. Kalıp ses çalmaz.
//       Kat −/+ ve risk çipi gibi seçim tuşları yalnız `selectionChange`.
//   5 · Karar cevabının satırı tek yerde: kalıbın kartında (tuşun yanında).
//       Şerit yalnız sefer/okuma düşüşünü söyler.
//   6 · P01/P05 grafik çizgileri: P05 BIRAK hâlinde yalnız BIRAK çizgisi
//       (pilot P05-T030:493/:504 pass: GİRİŞ/TP yok).
//   7 · Tur sayacı (Blok 539 D2): seferde KARAR VERİLMİŞ turun sırası —
//       sunucunun `bitenTur`u + açık (ACIK) tur; kaçırılan / VOID / karar
//       bekleyen tur sayılmaz (pilot P05-T030:446 `mode!=='missed'`; Server
//       `bitenTur` yalnız KAPANDI'da artar; P03 `turYeri` aynı kural).
//       Sayaç hedefi aşmaz.
//  Foundation dışında import yok: `sk_train_rol_535a_guard` swiftc ile
//  derleyip fikstürle sınar (davranış; alt dize değil).
//

import Foundation

enum SKTrainRolSunum {

    // MARK: 1 · Fiyat seviyesi

    enum Seviye: String, CaseIterable {
        case giris, tp, sl
    }

    static func seviyeRolu(_ s: Seviye) -> SKDefterRol {
        switch s {
        case .giris: return .veri
        case .tp: return .amber
        case .sl: return .zarar
        }
    }

    // MARK: 2 · Geri sayım

    /// Son dakika vurgusu (sn). Train'in tek eşiği.
    static let geriSayimEsigi: TimeInterval = 60

    /// `nil` (bitiş bilinmiyor, «—») → metin.
    static func geriSayimRolu(kalan: TimeInterval?) -> SKDefterRol {
        guard let kalan, kalan <= geriSayimEsigi else { return .govde }
        return .amber
    }

    // MARK: 3 · Bölge sonucu

    static func bolgeSonucRolu(tuttu: Bool) -> SKDefterRol {
        tuttu ? .veri : .zarar
    }

    // MARK: 4 · Karar tuşu sesi

    enum KararSesi: String {
        /// Basış: `ActionSound.action` · `.light`.
        case karar
        /// İşlem açıldı: `ActionSound.tradeOpen` · `.medium`.
        case islemAcildi
    }

    /// Basışta çalan — her karar tuşunda aynı.
    static let basisSesi: KararSesi = .karar

    /// Sunucu kabul etti ve kararın turunda dolum arttıysa (`oncekiDolum` → sunucu cevabındaki
    /// `sonrakiDolum`; tazelemeye bağlı değil) işlem açılmıştır. P04 bölge kilidi işlem değildir ama
    /// oyuncunun karar anıdır: kabul edilen kilit de `tradeOpen` çalar (orkestra 535-a d1, eksiltme yok). P16 dört yol seçimi
    /// aynı rolde «tahmin kilidi»dir (P16-PLAN §4 S8): bayrak `bolge` ve `kabul-ret` (P17, I-P17a) açılışında ve `itki`
    /// kararında açık.
    /// P03 BEKLE/GEÇ, P05 BIRAK ikinci ses çalmaz.
    static func kabulSesi(kabul: Bool, oncekiDolum: Int, sonrakiDolum: Int, bolgeKilidi: Bool) -> KararSesi? {
        kabul && (bolgeKilidi || sonrakiDolum > oncekiDolum) ? .islemAcildi : nil
    }

    // MARK: 5 · Hata satırının yeri

    enum HataKaynagi: String {
        /// START / sefer aç.
        case sefer
        /// Okuma (tazeleme) düşüşü — OFFLINE.
        case okuma
        /// Karar tuşunun cevabı (`turAc` · `kararVer`).
        case karar
    }

    /// Şeritte mi (değilse kalıbın kartında).
    static func seritte(_ k: HataKaynagi) -> Bool {
        k != .karar
    }

    // MARK: 7 · Tur sayacı

    /// `TUR n / hedef`in n'i: oyuncunun İÇİNDE olduğu tur. X275 · orkestra b194c933 11-15: süren tur sayılır
    /// (AÇIK ya da BEKLİYOR fark etmez; P07 tahmin turu ve P05 işaret turu BEKLİYOR açılır), üst sınır toplam.
    /// Kaçırılan / VOID sayılmaz (Server `bitenTur` yalnız KAPANDI'da artar); hedef aşılmaz (539 D2 «TUR 6 / 5»).
    static func turSirasi(bitenTur: Int, sureVar: Bool, hedefTur: Int?) -> Int {
        let n = max(0, bitenTur) + (sureVar ? 1 : 0)
        guard let hedefTur else { return n }
        return min(n, hedefTur)
    }

    /// X275: kapanan turun karne numarası şeritle AYNI kuraldan (`turSirasi`): o tura kadar (dahil) KAPANDI tur sayısı.
    /// `tur.sira` DEĞİL — Server `sira = max + 1`, VOID de sıra harcar (P11 emsali `SKP11Karnesi.swift`).
    static func karneTurNo(kapananSiralar: [Int], sira: Int, hedefTur: Int?) -> Int {
        turSirasi(bitenTur: kapananSiralar.filter { $0 <= sira }.count, sureVar: false, hedefTur: hedefTur)
    }

    // MARK: 6 · tp-sl-tur çizgileri

    enum CizgiStili: String { case duz, kesik, noktali }
    enum CizgiBasligi: String { case giris, tp, sl, birak, isaretKapanisi }

    struct Cizgi: Equatable {
        let id: String
        let fiyat: Double
        let rol: SKDefterRol
        let stil: CizgiStili
        let baslik: CizgiBasligi
    }

    /// Sunucunun görünür durumundan (`gorunurDurum`) çizgiler — yalnız sunucunun fiyatları.
    /// `birak` = karar anının fiyatı (`iz.decP`); `baslangic` = girince SL'nin konacağı yer.
    static func tpSlCizgileri(faz: String?, giris: Double?, tp: Double?, sl: Double?,
                              birak: Double?, isaret: Double?, baslangic: Double?) -> [Cizgi] {
        if faz == "birak" {
            guard let birak else { return [] }
            return [Cizgi(id: "train.birak", fiyat: birak, rol: .soluk, stil: .noktali, baslik: .birak)]
        }
        var c: [Cizgi] = []
        if let giris { c.append(seviyeCizgisi(.giris, giris)) }
        if let tp { c.append(seviyeCizgisi(.tp, tp)) }
        if let sl { c.append(seviyeCizgisi(.sl, sl)) }
        if faz == "isaret" {
            if let isaret {
                c.append(Cizgi(id: "train.flag", fiyat: isaret, rol: .amber, stil: .kesik, baslik: .isaretKapanisi))
            }
            if let baslangic {
                c.append(Cizgi(id: "train.baslangic", fiyat: baslangic, rol: seviyeRolu(.sl), stil: .noktali, baslik: .sl))
            }
        }
        return c
    }

    /// Seviye çizgisi: ENTRY düz · TP kesik · SL noktalı (terminalin stili), renk `seviyeRolu`.
    static func seviyeCizgisi(_ s: Seviye, _ fiyat: Double) -> Cizgi {
        switch s {
        case .giris: return Cizgi(id: "train.entry", fiyat: fiyat, rol: seviyeRolu(.giris), stil: .duz, baslik: .giris)
        case .tp: return Cizgi(id: "train.tp", fiyat: fiyat, rol: seviyeRolu(.tp), stil: .kesik, baslik: .tp)
        case .sl: return Cizgi(id: "train.sl", fiyat: fiyat, rol: seviyeRolu(.sl), stil: .noktali, baslik: .sl)
        }
    }
}
