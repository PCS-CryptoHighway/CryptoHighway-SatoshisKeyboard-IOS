//
//  SKDefterSunum.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · defterin SAF sunum katmanı (Blok 534-d6 S)
//
//  ═══ NEDEN ═════════════════════════════════════════════════════════════════
//  d3 → d5 üç iniş denetiminde alt dize nöbeti her turda yeni bir sınıf kaçırdı (9/12 · 9/16 · 8/17):
//  metin taraması anlamı kanıtlayamaz. Defterin tur satırını, tur başlığı rozetini, kaçırma ve neden
//  satırlarını (P01 · P02 · P05, enter/pass/missed) üreten her hesap BURADA, SwiftUI'siz, saf işlevde
//  yaşar; `SKDefter.swift`teki View'lar yalnız bu çıktıyı çizer (kendi metin/sayı/renk hesabı yok;
//  kapı `sk_train_guard` K). Davranış `sk_defter_sunum_534_guard` ile swiftc'de GERÇEKTEN koşar:
//  Server biçimli fikstür (`sk_defter_sunum_534_fikstur.json`) → beklenen parça tablosu (pilot
//  satır atfıyla elle yazılmış, EN + TR). Takas / yanlış kaynak / yanlış hane / yanlış rol / yanlış
//  dal → sınav kırmızı.
//
//  ═══ ROL (plan §0.3) ═══════════════════════════════════════════════════════
//  Parça rolü ADLA çıkar (`SKDefterRol`); View'ın tek işi rolü renge ve yazı rolüne çevirmek (tablo).
//    govde  → `.satirMetni` · `rdlMetin`     (pilot sınıfsız `<span>`)
//    etiket → `.etiket`     · `rdlSoluk`     (pilot `.lab`)
//    veri   → `.satirMetni` · `rdlVeri`      (pilot `veri` / `up`)
//    zarar  → `.satirMetni` · `rdlZarar`     (pilot `dn`)
//    vurgu  → `.satirMetni` · `rdlVurgu`     (açık tur rozeti)
//    soluk  → `.satirMetni` · `rdlSoluk`     (pilot `soluk`)
//    amber  → `.satirMetni` · `rdlAmber`     (bekleyen tur rozeti · TP seviyesi)
//  Renk/hex tablosu TEK yerde: `SKTrainRolGorunumu.swift` (Blok 539 D1). TP/SL/ENTRY rolü
//  `SKTrainRolSunum.seviyeRolu`ndan (TP amber · SL zarar · ENTRY veri; pilot P01 `vurgu`/`up`
//  ve P02 `CK.cls` TP rengini orkestra 535-a #1 bağlar).
//  Rozet biçimi `SKRozet(.cerceve)`; sayısal parça `monospacedDigit`.
//
//  ═══ PİLOT ATIFLARI ═══════════════════════════════════════════════════════
//  P05-T030: :635 kapanış kartı başı (ok · rozet GREEN/RED/LET GO/NO DECISION · `sebep(r)`), :625 `sebep`,
//  :647 `delayC` mum, :652 BREAK-EVEN MOVE, :653 AFTER YOU LET GO (`f2` işaretli), :663–664 defter sütunları
//  (GECİK. · % · STOP · ATR · NET R / bıraktın), :703 İŞARET ÖTESİ veri rengi, :355 `mmss` floor.
//  P01-T024: :666 açık bilet LOCKED/KİLİTLİ (`rozet veri`), :667 `{res} HIT` (`up`/`dn`), :694–697 defter
//  (TP/SL · R:R · ⇥ vurgu/dn · ATR veri · NET · SÜRE soluk).
//  P02-T022: :711–718 defter satırı (yön up/dn · risk % · ATR $ veri · neden `CK.cls(x.pnl)`; rozet yok).
//  Kaçırma türü rozeti (KARAR 42 d) pilotta yok, ürün kararı — eksiltme yasak, okun satırında kalır.
//
//  ⚠ Bu dosya yalnız Foundation'a bağlıdır: `swiftc` sınavı onu `SKSayi` · `SKSanalDolar` ·
//    `BuyukHarf` ve kesilen `SKHamJSON` · `SKM3Bicim` · `SKTrainTurDurumu` · `SKTrainKalip` ile derler.
//

import Foundation

// MARK: - Çıktı

/// Parçanın rolü — View'ın tek tablosu (`SKDefterRol.renk` · `.yaziRolu`, SKDefter.swift).
enum SKDefterRol: String, Equatable, Codable {
    case govde, etiket, veri, zarar, vurgu, soluk, amber
}

/// Tek parça: metin + rol (+ rozet biçimi, sayısal kasa).
struct SKDefterParca: Equatable, Codable {
    enum Bicim: String, Equatable, Codable { case yazi, rozet }

    let metin: String
    let rol: SKDefterRol
    var bicim: Bicim = .yazi
    var sayisal: Bool = false
}

/// Bir satır: ya sol/sağ sütunlu parçalar (arada esnek boşluk) ya `SKKotasyonSatiri` (etiket · değer).
enum SKDefterSatiri: Equatable {
    case sutunlar(sol: [SKDefterParca], sag: [SKDefterParca])
    case kotasyon(etiket: String, deger: String, rol: SKDefterRol)
}

// MARK: - Girdi

/// Sözlük — uygulamada `AppLocale` (+ `buyukHarf(.dil)`), sınavda `Localizable.strings` + stringsdict.
struct SKDefterSozlugu {
    let dil: SKParaDili
    /// `AppLocale.t(_:value:)` — anahtar, EN varsayılanı (katalog baytı).
    let t: (_ anahtar: String, _ varsayilan: String) -> String
    /// `AppLocale.plural(_:_:_:)` — anahtar, sayının METNİ (`SKSayi`), sayı (CLDR kuralı).
    let cogul: (_ anahtar: String, _ sayiMetni: String, _ n: Int) -> String
    /// `.buyukHarf(.dil)` — uygulama diliyle büyük harf (İngilizce kalan söz yerelsiz).
    let buyukHarf: (String) -> String
}

/// Turun sunuma giren hâli — `SKTrainTurDTO`nun okunan alanları (Server `TurDtoSemasi`).
struct SKDefterTurGirdisi {
    let sira: Int
    let sembol: String
    let aralik: String
    let durum: SKTrainTurDurumu
    let kalip: SKTrainKalip
    let netP1x: Int?
    /// X28: turun ödediği ücret (`TurDto.ucretP1x`; VOID turda girişte ödenen ücret). Yoksa `nil` → başlık «—».
    var ucretP1x: Int? = nil
    /// Oyuncunun kararı (açık P01 turunda `ders` buradadır; `sonuc` henüz yok).
    let karar: [String: SKHamJSON]
    let sonuc: [String: SKHamJSON]?
    /// Brif 549 (KARAR 145 · orkestra rol izni): sunucu turun seçimini yazmış mı (`gorunurDurum.secim` metin — bugün
    /// yalnız P03 `cagri`). BEKLIYOR + yazılmış seçim = piyasa bekleniyor → soluk. Varsayılan `false` → öteki dersler birebir.
    var secimYazili: Bool = false
    /// #546: defterde yazılan tur numarası — başlıkla AYNI sayaç (`SKDefterSunum.ogeler`: KAPANDI turlar). `nil` → `sira`.
    var numara: Int? = nil
    /// #546: gruplanmış kaçırılan turun satırı küresel `sira`yı (ör. «TUR 138») YAZMAZ — numara yalnız sayılan turlarındır.
    var numaraGizli: Bool = false
}

// MARK: - Para (gösterim) · P1X → sanal $

/// P1X tamsayısının $ karşılığı — hesap değil, birim (100 P1X = $1). SwiftUI yarısı (`metin` · `pnl` ·
/// `renk`) `SKKarne.swift`te `extension SKTrainPara`.
enum SKTrainPara {
    /// Birim çevrimi (gösterim): tamsayı P1X → sanal $, kesin `Decimal` bölümü.
    static func dolar(_ p1x: Int) -> Double {
        NSDecimalNumber(decimal: Decimal(p1x) / SKCoinPara.p1xDolar).doubleValue
    }

    /// Karne ORTALAMASI (sunucunun ondalıklı P1X'i, `p01Karne` aw/al) → sanal $; aynı kesin `Decimal` yolu.
    static func dolar(ortalama p1x: Double) -> Double {
        NSDecimalNumber(decimal: Decimal(p1x) / SKCoinPara.p1xDolar).doubleValue
    }
}

// MARK: - Zaman · mum aralığı etiketi

extension SKTrainZaman {
    /// Mum aralığı etiketi (KARAR 58 d): "15m" → EN `15M` · TR `15DK`; Server `TP_SL_IZLEME_ARALIGI` `'1s'` → `1S` / `1SN`.
    /// Tanınmayan biçim olduğu gibi kalır (uydurma çeviri yok). Dilsiz çağrı `SKTurDurumu.swift`te (uygulama dili).
    static func aralik(_ a: String, dil: SKParaDili) -> String {
        guard let birim = a.last, let sayi = Int(a.dropLast()) else { return a }
        let tr = dil == .tr
        let n = SKSayi.sayi(Double(sayi), hane: 0...0, dil: dil, gruplama: false)
        switch birim {
        case "s": return n + (tr ? "SN" : "S")
        case "m": return n + (tr ? "DK" : "M")
        case "h": return n + (tr ? "SA" : "H")
        case "d": return n + (tr ? "GÜN" : "D")
        default: return a
        }
    }
}

// MARK: - Sunum

enum SKDefterSunum {
    /// Turun bütün satırları (dolum ve funding satırları hariç — onlar `SKTrainDolumDTO` / `funding.satirlar`,
    /// KARAR 41; `SKDefter.swift`). Sıra: başlık · P01 · P05 (enter/pass) · P05 kaçırma · P02.
    /// `turSuresiMs` = ders sabiti `ROUND_MS` (pilot `mmss(ROUND_MS)`, :625 `time`), `kararSuresiMs` = `FLAG_MS`
    /// (:625 `expired`); sabit yoksa o neden çizilmez (uydurma süre yok).
    static func tur(_ g: SKDefterTurGirdisi, turSuresiMs: Double?, kararSuresiMs: Double?,
                    sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        let rozet = baslikRozeti(g, sozluk: soz)
        var satirlar: [SKDefterSatiri] = [baslik(g, rozet: rozet.parca, sozluk: soz)]
        satirlar += p01Satirlari(g.sonuc, sozluk: soz)
        satirlar += p05Satirlari(g.sonuc, turSuresiMs: turSuresiMs, sozluk: soz)
        satirlar += p05KacirmaSatirlari(g.sonuc, kararSuresiMs: kararSuresiMs, kacirma: rozet.kacirma, sozluk: soz)
        if g.kalip == .sinyalSeferi {
            satirlar += p02Satirlari(g.sonuc, sozluk: soz)
        }
        if g.kalip == .sikisma {
            satirlar += p15Satirlari(g.sonuc, sozluk: soz)
        }
        if g.kalip == .itki {
            satirlar += p16Satirlari(g.sonuc, sozluk: soz)
        }
        if g.kalip == .kabulRet {
            satirlar += p17Satirlari(g.sonuc, sozluk: soz)
        }
        return satirlar
    }

    // MARK: Başlık · `TUR n` · sembol · aralık · net · rozet

    /// Pilot kart başı: `TUR n` gövde (sayısal) · `sembol · aralık` etiket · NET $ (işaret rengi, :650/P01:697) · rozet.
    static func baslik(_ g: SKDefterTurGirdisi, rozet: SKDefterParca, sozluk soz: SKDefterSozlugu) -> SKDefterSatiri {
        var sag: [SKDefterParca] = []
        // X28 (P03 + P15, pilot P15 renderK4 :821-822): GEÇ / işlemsiz turda net «—» (tur `netP1x` 0 bakiye katkısıdır,
        // işlem değil; Server `sonuc.islem` false) · VOID turda girişte ödenen ücret `-$x` (`TurDto.ucretP1x`), yoksa «—».
        // İstemci hesaplamaz (KARAR 61): iki değer de sunucunun.
        let cagriSikisma = g.kalip == .cagri || g.kalip == .sikisma
        if cagriSikisma, g.durum == .void {
            let u = g.ucretP1x ?? 0
            sag.append(SKDefterParca(metin: u > 0 ? SKSanalDolar.pnl(-SKTrainPara.dolar(u), dil: soz.dil) : "—", rol: .soluk, sayisal: true))
        } else if cagriSikisma, g.durum == .kapandi, case .mantik(false)? = g.sonuc?["islem"] {
            sag.append(SKDefterParca(metin: "—", rol: .soluk, sayisal: true))
        } else if g.kalip.paraliMi, let net = g.netP1x {
            // I-P16b: parasız kalıpta (P16 `itki` defteri) net «$0.00» basılmaz — dolum, ücret, net yok (plan P16 §2.1).
            let usd = SKTrainPara.dolar(net)
            sag.append(SKDefterParca(metin: SKSanalDolar.pnl(usd, dil: soz.dil), rol: yonRolu(usd), sayisal: true))
        }
        sag.append(rozet)
        let sembol = SKDefterParca(metin: sembolMetni(g, dil: soz.dil), rol: .etiket)
        if g.numaraGizli { return .sutunlar(sol: [sembol], sag: sag) }
        return .sutunlar(sol: [
            SKDefterParca(metin: soz.t("sk.train.etiket.tur", "ROUND") + " " + turNumarasi(g.numara ?? g.sira), rol: .govde, sayisal: true),
            sembol,
        ], sag: sag)
    }

    // MARK: Öğeler · sayaç + kaçırılan grup (#546)

    /// Defterin bir öğesi: tek tur (yazılacak numarayla) ya da ARDIŞIK «kaçırıldı · geçerli» turların tek grubu.
    /// `indeks`/`indeksler` çağıranın EN YENİ ÜSTTE sıralı dizisine işaret eder (hiçbir tur düşmez — eksiltme yok).
    enum Oge: Equatable {
        case tur(indeks: Int, numara: Int)
        case kacirilan(indeksler: [Int])
    }

    /// #546 (KARAR: karar ajanı 11-27 · Reader 2026-11-28 «Hepsi olur»): `sayacli` = başlığı `SKTrainRolSunum.turSirasi` ile çizen
    /// kalıplar (çağıran bilir: `SKDersOynatici`; P03 `cagri` sunucunun `turYeri`sini, `ikili` kendi sayacını kullanır → `false`).
    /// `sayacli` iken defter başlıkla AYNI sayacı yazar: numara = o tura kadar (dahil) KAPANDI sayısı (`karneTurNo` kuralı;
    /// süren · hata · VOID satırı bir sonraki sayılan tur, `+1`) ve ardışık «kaçırıldı · geçerli» (uyku/iş/çevrimdışı, hata
    /// DEĞİL; KARAR 9b · 14a) tek gruba toplanır; «kaçırıldı · hata» GRUPLANMAZ. Anahtar VERİ değil ÇAĞIRAN'dır: seferde
    /// kaçış olup olmaması numarayı değiştirmez. `false` iken numara `sira`, gruplama yok (vitrinler · P03 · P15 birebir).
    /// `siralar`: turların girdileri, en yeni üstte (`sira` azalan); öğeler de aynı sırada.
    static func ogeler(_ siralar: [SKDefterTurGirdisi], sayacli: Bool = false) -> [Oge] {
        var oge: [Oge] = []
        var grup: [Int] = []
        func grubuKapat() {
            if !grup.isEmpty { oge.append(.kacirilan(indeksler: grup)); grup = [] }
        }
        for (i, t) in siralar.enumerated() {
            if sayacli, t.durum == .kacirildiGecerli { grup.append(i); continue }
            grubuKapat()
            let numara = sayacli
                ? siralar.filter { $0.durum == .kapandi && $0.sira <= t.sira }.count + (t.durum == .kapandi ? 0 : 1)
                : t.sira
            oge.append(.tur(indeks: i, numara: numara))
        }
        grubuKapat()
        return oge
    }

    /// Başlığı `SKTrainRolSunum.turSirasi` ile çizilen kalıplar (defter aynı sayacı yazar). P03 `cagri` sunucunun `turYeri`sini,
    /// `ikili` kendi sayacını kullanır → `false`. Vitrinler ve P15 `SKDefter`i varsayılan `sayacli: false` ile çizer.
    static func sayacliMi(_ kalip: SKTrainKalip) -> Bool { kalip != .cagri && kalip != .ikili }

    /// Grup satırının sözü — `%@` biçimli sayı (`SKSayi`, uygulama dili): EN «134 missed · valid» · TR «134 kaçırıldı · geçerli».
    static func kacirilanGrupMetni(adet: Int, sozluk soz: SKDefterSozlugu) -> String {
        soz.t("sk.train.defter.kacirilanGrup", "%@ missed · valid")
            .replacingOccurrences(of: "%@", with: SKSayi.sayi(Double(adet), hane: 0...0, dil: soz.dil))
    }

    // MARK: Sayfa (#547)

    /// Bir sayfadaki tur sayısı. #547 (#365 ölçümü, P05 139 tur): defter bütün turları ilk açılışta düz `VStack`te kuruyordu
    /// (kart içinde tembel yığın yok, Blok 538); tur başına ≈ 8 erişilebilirlik düğümü → tek ağaç okuması (VoiceOver · Voice
    /// Control · UITest) ana thread'i ≈ 0,9–1,1 sn tutuyordu (Time Profiler: süre SwiftUI'ın her renkli `Text` için renk adını
    /// dil tablosundan okumasında, `Color.Resolved.accessibilityName` %54). Defter en yeni turdan başlar, sayfa sayfa açılır.
    static let sayfaBoyu = 10

    /// Açık sayfa sayısına göre çizilen tur sayısı: en az bir sayfa, en çok bütün turlar.
    static func gorunenTurSayisi(toplam: Int, acikSayfa: Int) -> Int {
        min(max(toplam, 0), max(acikSayfa, 1) * sayfaBoyu)
    }

    /// Defter başlığının etiket parçası — `etiket` (şerit sayacıyla tek kaynak); boşsa boş.
    static func sembolMetni(_ g: SKDefterTurGirdisi, dil: SKParaDili) -> String {
        etiket(kalip: g.kalip, sembol: g.sembol, aralik: g.aralik, dil: dil) ?? ""
    }

    /// Turun etiketi `sembol · aralık` — defter başlığı ve şerit sayacının yanı (`SKTurDurumu`) TEK kaynak. X133-b (564 canlı:
    /// «ROUND 1 / 1 BTCUSDT · –»): sembol kısa adla (`BTC`, uygulamanın geri kalanı gibi), aralık yalnız okunabiliyorsa
    /// (sunucunun yer tutucusu `-` düşer). I-P07b: likidite turunun sembolü üç paritenin birleşimidir (gösterim sırası,
    /// `BTCUSDT,QUICKUSDT,ATOMUSDT`) ve aralığı yoktur → kısa adlar `BTC · QUICK · ATOM`, aralıksız. I-P17b: P17 turunun
    /// `aralik`ı kayıt aralığıdır (`1m`), okunan seri değil (TF 2015) → yalnız sembol. Hiçbir parça yoksa `nil`.
    static func etiket(kalip: SKTrainKalip, sembol: String, aralik: String, dil: SKParaDili) -> String? {
        let adlar = sembol.split(separator: ",").map { kisaAd(String($0)) }.filter { !$0.isEmpty }
        if kalip == .likidite { return adlar.isEmpty ? nil : adlar.joined(separator: " · ") }
        let parcalar = [adlar.first, kalip == .kabulRet ? nil : okunurAralik(aralik, dil: dil)].compactMap { $0 }
        return parcalar.isEmpty ? nil : parcalar.joined(separator: " · ")
    }

    /// «BTCUSDT» → «BTC»: yalnız sondaki USDT düşer (pilot `base`).
    static func kisaAd(_ sembol: String) -> String {
        sembol.hasSuffix("USDT") && sembol.count > 4 ? String(sembol.dropLast(4)) : sembol
    }

    /// Aralık sözü yalnız `<sayı><s|m|h|d>` okunabiliyorsa (`15m` → `15M` · `15DK`); yer tutucu (`-`, boş) `nil`.
    static func okunurAralik(_ a: String, dil: SKParaDili) -> String? {
        guard let b = a.last, "smhd".contains(b), Int(a.dropLast()) != nil else { return nil }
        return SKTrainZaman.aralik(a, dil: dil)
    }

    /// Tur sırası — tamsayı, gruplamasız (`TUR 12`).
    static func turNumarasi(_ sira: Int) -> String {
        SKSayi.sayi(Double(sira), hane: 0...0, dil: .en, gruplama: false)
    }

    // MARK: Tur başlığı rozeti — her ders KENDİ pilotunun tur başına sonuç rozeti baytı (Blok 534-d5 Z)

    /// Ders kapısı tablosu:
    ///  · P05 kapanış kartı başı (P05-T030:635): `enter` → net ≥ 0 GREEN/YEŞİL (`up`) · net < 0 RED/KIRMIZI (`dn`);
    ///    `pass` → LET GO/BIRAKTIN (soluk, büyük harf rolün işi); `missed` → NO DECISION/KARAR YOK (soluk) + kaçırma
    ///    türü (KARAR 42 d) ikinci rozet olarak okun satırına. Net = sunucunun `netP1x`i (pilot `r.pnl` = `h.net`, :348).
    ///  · P01 tur bileti (P01-T024:666-667): açık tur LOCKED/KİLİTLİ (`rozet veri`; `ders` kararda); kapanan tur
    ///    `{res} HIT`/`{res} GELDİ`, TP `up` · SL `dn` (`res` sunucunun; SURE kapanışında bilet rozeti yok → durum rozeti).
    ///  · P08 likidasyon (I-P08b d1): `sonuc.kapanis == "tasfiye"` → LIQUIDATED/LİKİDE EDİLDİ (zarar); oyuncu kapanışı durum rozeti.
    ///  · P02 ve öbür dersler: pilotta tur başına sonuç rozeti yok (P02-T022:711-718) → durum rozeti.
    ///  · Bekleyen/VOID tur her derste durum rozeti (pilot :635 yalnız biten turu çizer).
    static func baslikRozeti(_ g: SKDefterTurGirdisi, sozluk soz: SKDefterSozlugu) -> (parca: SKDefterParca, kacirma: SKDefterParca?) {
        func rozet(_ metin: String, _ rol: SKDefterRol) -> SKDefterParca { SKDefterParca(metin: metin, rol: rol, bicim: .rozet) }
        let durumRozeti = rozet(soz.t(g.durum.metinAnahtari.0, g.durum.metinAnahtari.1), durumRolu(g.durum, secimYazili: g.secimYazili))
        let ders = g.sonuc?["ders"]?.metinDegeri
        if ders == "P05", let mode = g.sonuc?["mode"]?.metinDegeri {
            if mode == "enter", g.durum == .kapandi, let net = g.netP1x {
                // X198: GREEN/RED basılan net'in yönünden (sente sıfır «$0.00» GREEN — pilot `net >= 0`; ham −1 P1X RED değil).
                return (SKSanalDolar.yon(SKTrainPara.dolar(net)) >= 0 ? rozet(soz.t("sk.train.p05.yesil", "GREEN"), .veri)
                                 : rozet(soz.t("sk.train.p05.kirmizi", "RED"), .zarar), nil)
            }
            if mode == "pass", g.durum == .kapandi {
                return (rozet(soz.buyukHarf(soz.t("sk.train.p05.biraktin", "let go")), .soluk), nil)
            }
            if mode == "missed", g.durum == .kacirildiHata || g.durum == .kacirildiGecerli {
                return (rozet(soz.t("sk.train.p05.kararYok", "NO DECISION"), .soluk), durumRozeti)
            }
        }
        if ders == "P01", g.durum == .kapandi, let res = g.sonuc?["res"]?.metinDegeri, res == "TP" || res == "SL" {
            return (rozet(soz.t("sk.train.p01.vurdu", "%@ HIT").replacingOccurrences(of: "%@", with: res),
                          seviyeRolu(cikis: res) ?? .zarar), nil)
        }
        if g.karar["ders"]?.metinDegeri == "P01", g.durum == .acik {
            return (rozet(soz.t("sk.train.p01.kilitli", "LOCKED"), .veri), nil)
        }
        // I-P08b d1 (iniş denetimi D1 · plan §3 «CLOSE/LIQ»): borsanın likide ettiği P08 pozisyonu oyuncu kapanışından
        // ayrılır — kart rozetiyle tek söz (`pozisyon.likide`, KARAR 57 «likide»), zarar. Oyuncu kapanışı durum rozeti kalır.
        if g.kalip == .tasfiye, g.durum == .kapandi, g.sonuc?["kapanis"]?.metinDegeri == "tasfiye" {
            return (rozet(soz.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED"), .zarar), nil)
        }
        return (durumRozeti, nil)
    }

    /// Durum rozeti rolü — TEK tablo (Blok 534-d7 N3: `SKTrainTurDurumu.renk` artık bundan türer, kopya yok):
    /// açık vurgu · bekleyen amber · biten soluk (kaçırma ve VOID oyuncu hatası DEĞİLDİR, KARAR 9b).
    /// Brif 549 · KARAR 145 «bekliyor iki renk»: BEKLIYOR ama sunucu seçimi YAZMIŞ (P03 BEKLE kapanışı / süresi dolmuş
    /// YOK puanlanıyor) → karar değil piyasa bekleniyor → soluk. Şerit (`SKTurDurumu`) ve defter bu tek tablodan okur.
    static func durumRolu(_ d: SKTrainTurDurumu, secimYazili: Bool = false) -> SKDefterRol {
        switch d {
        case .acik: return .vurgu
        case .bekliyor: return secimYazili ? .soluk : .amber
        case .kapandi, .kacirildiGecerli, .kacirildiHata, .void, .suresiDoldu, .bilinmeyen: return .soluk
        }
    }

    /// Sunucu turun seçimini yazmış mı — `gorunurDurum.secim` metin (null / alan yok → `false`).
    static func secimYazili(_ gorunur: [String: SKHamJSON]?) -> Bool {
        if case .metin = gorunur?["secim"] ?? .yok { return true }
        return false
    }

    /// Çıkış seviyesinin adı («TP» / «SL») → Train'in fiyat seviyesi rolü (`SKTrainRolSunum.seviyeRolu`: TP amber ·
    /// SL zarar; orkestra 535-a #1 · Blok 539 D1 — defter, rozet, sütun, P02 nedeni dahil, tek tablo). Başka çıkış
    /// (SÜRE, SIGNAL CLOSE …) seviye değil → `nil`, çağıran kendi rolünü seçer.
    static func seviyeRolu(cikis: String) -> SKDefterRol? {
        switch cikis {
        case "TP": return SKTrainRolSunum.seviyeRolu(.tp)
        case "SL": return SKTrainRolSunum.seviyeRolu(.sl)
        default: return nil
        }
    }

    /// İşaretli $ yön rolü (`skParaYonRengi` ile aynı kural, `SKSanalDolar.yon`): kâr veri, zarar zarar, cent'e
    /// yuvarlanınca sıfır soluk.
    static func yonRolu(_ usd: Double) -> SKDefterRol {
        switch SKSanalDolar.yon(usd) {
        case 1: return .veri
        case -1: return .zarar
        default: return .soluk
        }
    }

    // MARK: P01 · kapanan turun pilot defter sütunları (P01-T024:694–697)

    /// TP/SL katları · R:R · TP/SL (`seviyeRolu`: amber/zarar) · ATR $ (veri, `CK.fmt(r.atr,0)`) · SÜRE (soluk, `mmss(r.t1-r.t0)` →
    /// Server `sureS`; alanı olmayan eski tur «—»). Hepsi sunucunun `sonuc`u (`a b rrG res atr sureS`).
    static func p01Satirlari(_ sonuc: [String: SKHamJSON]?, sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P01",
              let a = s["a"]?.sayi, let b = s["b"]?.sayi, let rrG = s["rrG"]?.sayi,
              let res = s["res"]?.metinDegeri, let atr = s["atr"]?.sayi else { return [] }
        let sureS = s["sureS"]?.sayi
        let dil = soz.dil
        return [.sutunlar(sol: [
            SKDefterParca(metin: "TP/SL " + SKSayi.sayi(a, hane: 2, dil: dil) + "/" + SKSayi.sayi(b, hane: 2, dil: dil), rol: .govde, sayisal: true),
            SKDefterParca(metin: "R:R " + SKSayi.sayi(rrG, hane: 2, dil: dil), rol: .govde, sayisal: true),
            SKDefterParca(metin: res, rol: seviyeRolu(cikis: res) ?? .zarar),
        ], sag: [
            SKDefterParca(metin: "ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),
            SKDefterParca(metin: soz.t("sk.train.p01.sure", "TIME") + " " + (sureS.map(SKM3Bicim.gecen) ?? "—"), rol: .soluk, sayisal: true),
        ])]
    }

    // MARK: P05 · kapanan turun pilot defter sütunları (P05-T030:663–664) + kart (:635 · :647 · :652 · :653 · :703)

    /// Yön oku · GECİK. (`mmss(delayS)` floor) · mum (`delayC`, one/other) · % (`Math.round(pct)`, veri; null «—») ·
    /// STOP (`f1` 1 hane, x) · ATR $ (`atrUsd`: ≥ 100 → 0 hane, yoksa 2; veri) · enter: NET R (`f2`, işaret rengi;
    /// Server `R` null → «—») / pass: bıraktın (soluk). Altında neden (:625 `sebep`), İŞARET ÖTESİ (`pastATR`, karne ile aynı
    /// veri rengi; dersin ölçüsü, D3′ istisnası), enter: BAŞA BAŞ HAREKETİ (:652), pass: BIRAKTIKTAN SONRA en çok · son (:653,
    /// `f2(r.after)` · `CK.kx(f2(r.endATR))`: iki hane, İŞARETLİ — sıfıra yuvarlanan işaretsiz; Blok 534-d7 N2).
    static func p05Satirlari(_ sonuc: [String: SKHamJSON]?, turSuresiMs: Double?, sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P05", let mode = s["mode"]?.metinDegeri,
              mode == "enter" || mode == "pass",
              let delayS = s["delayS"]?.sayi, let delayC = s["delayC"]?.sayi, let stopATR = s["stopATR"]?.sayi,
              let pastATR = s["pastATR"]?.sayi, let atr = s["atr"]?.sayi, let dir = s["dir"]?.sayi else { return [] }
        let dil = soz.dil
        let mum = Int(delayC)
        let sol: [SKDefterParca] = [
            SKDefterParca(metin: ok(dir), rol: .govde),
            SKDefterParca(metin: soz.t("sk.train.p05.gecikmeKisa", "DELAY") + " " + SKM3Bicim.gecen(delayS), rol: .govde, sayisal: true),
            SKDefterParca(metin: soz.cogul("sk.train.p05.mum", SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum), rol: .govde, sayisal: true),
            SKDefterParca(metin: s["pct"]?.sayi.map { yuzde(SKSayi.sayi($0, hane: 0, dil: dil), dil: dil) } ?? "—", rol: .veri, sayisal: true),
            SKDefterParca(metin: "STOP " + SKSayi.carpan(stopATR, dil: dil, hane: 1...1), rol: .govde, sayisal: true),
            SKDefterParca(metin: "ATR $" + SKSayi.sayi(atr, hane: atr >= 100 ? 0 : 2, dil: dil), rol: .veri, sayisal: true),
        ]
        var sag: [SKDefterParca] = []
        if mode == "pass" {
            sag.append(SKDefterParca(metin: soz.t("sk.train.p05.biraktin", "let go"), rol: .soluk))
        } else {
            let R = s["R"]?.sayi
            sag.append(SKDefterParca(metin: R.map { SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true) + "R" } ?? "—",
                                     rol: R.map(yonRolu) ?? .soluk, sayisal: true))
        }
        var satirlar: [SKDefterSatiri] = [.sutunlar(sol: sol, sag: sag)]
        if let neden = nedenMetni(s["reason"]?.metinDegeri, turSuresiMs: turSuresiMs, kararSuresiMs: nil, sozluk: soz) {
            satirlar.append(nedenSatiri(neden))
        }
        satirlar.append(.kotasyon(etiket: soz.t("sk.train.p05.isaretOtesi", "PAST FLAG"),
                                  deger: SKSayi.carpan(pastATR, dil: dil, hane: 1...1) + " ATR", rol: .veri))
        if mode == "enter", let bd = s["basaBas"]?["d"].sayi, let bp = s["basaBas"]?["p"].sayi {
            satirlar.append(.kotasyon(etiket: soz.buyukHarf(soz.t("sk.terminal.karne.basaBas", "Break-even move")),
                                      deger: basaBasMetni((bd, bp, s["basaBas"]?["x"].sayi), dil: dil), rol: .veri))
        }
        if mode == "pass", let after = s["after"]?.sayi, let endATR = s["endATR"]?.sayi {
            satirlar.append(.kotasyon(etiket: soz.t("sk.train.p05.birakSonrasi", "AFTER YOU LET GO"),
                                      deger: soz.t("sk.train.p05.enCok", "max") + " " + SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)
                                          + " · " + soz.t("sk.train.p05.son", "end") + " " + SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true) + "x ATR",
                                      rol: .govde))
        }
        return satirlar
    }

    // MARK: P05 · kaçırılan tur (`mode == "missed"`, Blok 534-d4 K2-1 · 534-d5 C1 · 534-d6 C1′)

    /// Pilot defteri bu turu süzer (:660); kapanış kartı başı ise ok + NO DECISION + neden çizer (:635 · :625 `back` /
    /// `expired`). iOS: ok (sunucunun `dir`i; C1′ — `dir`siz eski kayıtta ok çizilmez, gerisi çizilir) · kaçırma türü rozeti
    /// (KARAR 42 d) · neden sağda (etiket ailesi). Hepsi yoksa satır yok.
    static func p05KacirmaSatirlari(_ sonuc: [String: SKHamJSON]?, kararSuresiMs: Double?, kacirma: SKDefterParca?,
                                    sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        guard let s = sonuc, s["ders"]?.metinDegeri == "P05", s["mode"]?.metinDegeri == "missed" else { return [] }
        var sol: [SKDefterParca] = []
        if let dir = s["dir"]?.sayi {
            sol.append(SKDefterParca(metin: ok(dir), rol: .govde))
        }
        if let kacirma {
            sol.append(kacirma)
        }
        var sag: [SKDefterParca] = []
        if let neden = nedenMetni(s["reason"]?.metinDegeri, turSuresiMs: nil, kararSuresiMs: kararSuresiMs, sozluk: soz) {
            sag.append(SKDefterParca(metin: neden, rol: .etiket))
        }
        return sol.isEmpty && sag.isEmpty ? [] : [.sutunlar(sol: sol, sag: sag)]
    }

    // MARK: P02 · kapanan işlemin pilot defter satırı (P02-T022:711–718)

    /// Yön (LONG veri / SHORT zarar) · risk % (gövde, `p1` 1 hane) · ATR $ (veri, `CK.fmt(x.atr,0)`) · neden (TP/SL seviye
    /// rolü, Blok 539 D1; başka neden pilot gibi K/Z işaretinden, `CK.cls(x.pnl)` :716) + BAŞA BAŞ HAREKETİ ($ · % · ATR). Hepsi sunucunun `sonuc`u
    /// (`yon riskYuzde atr neden netP1x basaBas{hareket,yuzde,atrKati}`).
    static func p02Satirlari(_ sonuc: [String: SKHamJSON]?, sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        guard let s = sonuc, let yon = s["yon"]?.metinDegeri, let riskYuzde = s["riskYuzde"]?.sayi,
              let atr = s["atr"]?.sayi, let neden = s["neden"]?.metinDegeri, let netP1x = s["netP1x"]?.sayi,
              let hareket = s["basaBas"]?["hareket"].sayi, let yuzde = s["basaBas"]?["yuzde"].sayi else { return [] }
        let dil = soz.dil
        let long = yon == "LONG"
        return [
            .sutunlar(sol: [
                SKDefterParca(metin: long ? soz.t("sk.terminal.long", "LONG") : soz.t("sk.terminal.short", "SHORT"), rol: long ? .veri : .zarar),
                SKDefterParca(metin: Self.yuzde(SKSayi.sayi(riskYuzde, hane: 1, dil: dil), dil: dil), rol: .govde, sayisal: true),
                SKDefterParca(metin: "ATR $" + SKSayi.sayi(atr, hane: 0, dil: dil), rol: .veri, sayisal: true),
            ], sag: [
                SKDefterParca(metin: neden, rol: seviyeRolu(cikis: neden) ?? yonRolu(SKTrainPara.dolar(Int(netP1x)))),
            ]),
            .kotasyon(etiket: soz.buyukHarf(soz.t("sk.terminal.karne.basaBas", "Break-even move")),
                      deger: basaBasMetni((hareket, yuzde, s["basaBas"]?["atrKati"].sayi), dil: dil), rol: .veri),
        ]
    }

    // MARK: P15 · «Last breaks» olay satırı (I-P15b)

    /// Pilot P15-T099 `renderK4` olay satırı (:813-816): yön oku · SEÇİM · AKIŞ sınıfı · TUTTU / GERİ DÖNDÜ (tur başı
    /// saat/sembol/net başlıkta). Seçimsiz (`YOK`) satır gri (pilot `disari`, sınıf ve sonuç soluk; dipnot
    /// `p15.griSatir` karnede). Puanlanmamış çağrı (sonuç yok) ve VOID satır üretmez — durum rozeti başlıktadır.
    /// Akış rolü: pilot `flCls` on vurgu · part veri; defterde `.vurgu` yalnız açık tur rozetinindir (539 R rol tekliği)
    /// → on `veri` · off `soluk` · part `govde` (karnede aynı eşleme, `SKP15KarneSunum.akisRolu`).
    /// Sayıların hepsi sunucunun `sonuc`u (`SikismaSonucSemasi`); çözülemezse satır yok (uydurma yok).
    static func p15Satirlari(_ sonuc: [String: SKHamJSON]?, sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        // Ham okuma (P02 dalı emsali): defter çekirdeği model dosyası olmadan derlenir (534 sınavı + karne nöbetleri).
        guard let s = sonuc, let yon = s["yon"]?.sayi, let secim = s["secim"]?.metinDegeri,
              case .mantik(let tuttu)? = s["tuttu"] else { return [] }
        let gri = secim == "YOK"
        let akisAdi: String
        let akisRol: SKDefterRol
        switch s["akis"]?["sinif"].metinDegeri ?? "part" {
        case "on": akisAdi = soz.t("sk.train.p15.akisKisa.on", "FLOW"); akisRol = .veri
        case "off": akisAdi = soz.t("sk.train.p15.akisKisa.off", "NO FLOW"); akisRol = .soluk
        default: akisAdi = soz.t("sk.train.p15.akisKisa.part", "PART"); akisRol = .govde
        }
        let secimMetni: String
        switch secim {
        case "GIT": secimMetni = soz.t("sk.train.p15.secimKisa.GIT", "RIDE")
        case "TERS": secimMetni = soz.t("sk.train.p15.secimKisa.TERS", "FADE")
        case "GEC": secimMetni = soz.t("sk.train.p03.gec", "PASS")
        case "YOK": secimMetni = soz.t("sk.train.p03.secilmedi", "NO CHOICE")
        default: secimMetni = "—"
        }
        let sonucAdi = tuttu ? soz.t("sk.train.p03.tuttu", "HELD") : soz.t("sk.train.p03.geriDondu", "FELL BACK")
        return [.sutunlar(sol: [
            SKDefterParca(metin: ok(yon), rol: gri ? .soluk : .govde),
            SKDefterParca(metin: secimMetni, rol: gri ? .soluk : .govde),
            SKDefterParca(metin: akisAdi, rol: gri ? .soluk : akisRol),
            SKDefterParca(metin: sonucAdi, rol: gri ? .soluk : (tuttu ? .veri : .zarar)),
        ], sag: [])]
    }

    // MARK: P16 · «Last impulses» olay satırı (I-P16b)

    /// Pilot P16-T106 `renderK4` olay satırı (:784-786): yön oku · SEÇİM · piyasanın yolu · İSABET / ISKA · karar mumu `j`
    /// (tur başı saat/sembol başlıkta). Seçimsiz (`YOK`) satır gri (pilot `disari`; dipnot `p15.griSatir` karnede).
    /// KARARSIZ yolda isabet ve `j` yok (pilot `path==='U' ? '—'`). Puanlanmamış çağrı (sonuç yok) ve VOID satır üretmez —
    /// durum rozeti başlıktadır (P15 emsali). Yol adları pilot `PL`: dört yol `p16.yolKisa.<yol>` · KARARSIZ
    /// `p09.durum.mixed` · YOK `p03.secilmedi` (ortak rol sözü). Sayılar sunucunun `sonuc`u (`ItkiSonucSemasi`).
    static func p16Satirlari(_ sonuc: [String: SKHamJSON]?, sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        guard let s = sonuc, let yon = s["yon"]?.sayi, let secim = s["secim"]?.metinDegeri, let yol = s["yol"]?.metinDegeri
        else { return [] }
        let gri = secim == "YOK"
        func ad(_ y: String) -> String {
            switch y {
            case "DOGRUDAN": return soz.t("sk.train.p16.yolKisa.DOGRUDAN", "STRAIGHT ON")
            case "GERI_TEST": return soz.t("sk.train.p16.yolKisa.GERI_TEST", "RETEST, GO")
            case "DINLENME": return soz.t("sk.train.p16.yolKisa.DINLENME", "REST, GO")
            case "BASARISIZ": return soz.t("sk.train.p16.yolKisa.BASARISIZ", "FAILS")
            case "KARARSIZ": return soz.t("sk.train.p09.durum.mixed", "UNDECIDED")
            case "YOK": return soz.t("sk.train.p03.secilmedi", "NO CHOICE")
            default: return "—"
            }
        }
        let sonucParca: SKDefterParca
        switch s["isabet"] {
        case .mantik(true)?: sonucParca = SKDefterParca(metin: soz.t("sk.train.p10.isabet", "HIT"), rol: gri ? .soluk : .veri)
        case .mantik(false)?: sonucParca = SKDefterParca(metin: soz.t("sk.train.p10.iska", "MISS"), rol: gri ? .soluk : .zarar)
        default: sonucParca = SKDefterParca(metin: "—", rol: .soluk)
        }
        let mum: String
        if yol != "KARARSIZ", let j = s["j"]?.sayi, j.isFinite, j >= 1 {
            mum = SKSayi.sayi(j, hane: 0, dil: soz.dil)  // pilot :785 `String(e.j)` — yalın sayı
        } else {
            mum = "—"
        }
        return [.sutunlar(sol: [
            SKDefterParca(metin: ok(yon), rol: gri ? .soluk : .govde),
            SKDefterParca(metin: ad(secim), rol: gri ? .soluk : .govde),
            SKDefterParca(metin: ad(yol), rol: gri || yol == "KARARSIZ" ? .soluk : .govde),
            sonucParca,
        ], sag: [SKDefterParca(metin: mum, rol: .soluk)])]
    }

    // MARK: P17 · bölge satırı (I-P17b)

    /// Kapanan P17 turunun bölgeleri (`sonuc.bolgeKayitlari`, bölge başına satır): ad · okuma · sonuç · DOĞRU/YANLIŞ. Parasız:
    /// başlıkta net yok (`baslik`). Söz ve rol `SKP17Sunum` ile aynı anahtar (bu dosya Foundation; ikisi probe'da eşit sınanır).
    /// Şekli tutmayan kayıt düşer; açık turda `sonuc` yok, satır üretmez (bölgeler ekranda).
    static func p17Satirlari(_ sonuc: [String: SKHamJSON]?, sozluk soz: SKDefterSozlugu) -> [SKDefterSatiri] {
        guard let bolgeler = sonuc?["bolgeKayitlari"]?.dizi else { return [] }
        return bolgeler.compactMap { z in
            guard let n = z["n"].sayi, n.isFinite, let side = z["side"].metinDegeri, let st = z["st"].metinDegeri else { return nil }
            let okuma: String
            switch z["okuma"].metinDegeri {
            case "KABUL": okuma = soz.t("sk.train.p17.okuma.KABUL", "ACCEPTED")
            case "RET": okuma = soz.t("sk.train.p17.okuma.RET", "REJECTED")
            default: okuma = "—"
            }
            let durum: SKDefterParca
            switch st {
            case "wait": durum = SKDefterParca(metin: soz.t("sk.train.durum.bekliyor", "WAITING"), rol: .soluk)
            case "eval": durum = SKDefterParca(metin: soz.t("sk.train.p04.durum.eval", "SCORING"), rol: .amber)
            case "held": durum = SKDefterParca(metin: soz.t("sk.train.p17.durum.held", "TURNED"), rol: .veri)
            case "broken": durum = SKDefterParca(metin: soz.t("sk.train.p17.durum.broken", "THROUGH"), rol: .zarar)
            case "flat": durum = SKDefterParca(metin: soz.t("sk.train.p04.durum.flat", "NO REACTION"), rol: .soluk)
            case "expired": durum = SKDefterParca(metin: soz.t("sk.train.p04.durum.expired", "NOT TESTED"), rol: .soluk)
            default: durum = SKDefterParca(metin: soz.t("sk.train.p04.durum.void", "VOID · NO DATA"), rol: .soluk)
            }
            let isaret: SKDefterParca
            switch z["dogru"] {
            case .mantik(true): isaret = SKDefterParca(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .veri)
            case .mantik(false): isaret = SKDefterParca(metin: soz.t("sk.train.p09.yanlis", "WRONG"), rol: .zarar)
            default: isaret = SKDefterParca(metin: "—", rol: .soluk)
            }
            return .sutunlar(sol: [
                SKDefterParca(metin: side + turNumarasi(Int(n)), rol: side == "S" ? .veri : .zarar),
                SKDefterParca(metin: okuma, rol: .soluk),
                durum,
            ], sag: [isaret])
        }
    }

    // MARK: Ortak biçimler

    /// Pilot `oklar(r.dir)` (:358): sunucunun `dir` 1 / −1.
    static func ok(_ dir: Double) -> String { dir > 0 ? "▲" : "▼" }

    /// Yüzde işareti dilin yerinde: EN `41%` · TR `%41` (sayı metni `SKSayi`den gelir, burada yalnız işaret).
    static func yuzde(_ sayiMetni: String, dil: SKParaDili) -> String {
        SKSayi.yuzdeYeri(sayiMetni, dil: dil)
    }

    /// Neden satırı — pilot kart başı `.lab` (büyük harf, soluk, sağa yaslı; :635 `margin-left:auto`).
    static func nedenSatiri(_ metin: String) -> SKDefterSatiri {
        .sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .etiket)])
    }

    /// Pilot `sebep(r)` (P05-T030:625) — sunucunun `reason`ı; `time` süresi ders sabiti ROUND_MS, `expired` süresi FLAG_MS
    /// (ms → sn, pilot `mmss` floor; yoksa satır yok). Kümesi: kapanan tur `'target' | 'stop' | 'time'` (`tp-sl-tur.ts`
    /// `reason =`), kaçırılan tur `'back' | 'expired'` (`kacirildi(alt)`); ham değer ekrana basılmaz. `value:` yedekleri
    /// katalog baytı (EN, küçük); büyütme rolün işi (pilot `.lab` uppercase).
    enum Neden: String { case target, stop, time, back, expired }

    static func nedenMetni(_ reason: String?, turSuresiMs: Double?, kararSuresiMs: Double?, sozluk soz: SKDefterSozlugu) -> String? {
        switch reason.flatMap(Neden.init(rawValue:)) {
        case .target: return soz.buyukHarf(soz.t("sk.train.p05.sebep.target", "target 1:1"))
        case .stop: return soz.buyukHarf(soz.t("sk.train.p05.sebep.stop", "stop · back at start"))
        case .time:
            guard let ms = turSuresiMs else { return nil }
            return soz.buyukHarf(soz.t("sk.train.p05.sebep.time", "time %@").replacingOccurrences(of: "%@", with: SKM3Bicim.gecen(ms / 1000)))
        case .back: return soz.buyukHarf(soz.t("sk.train.p05.sebep.back", "back at start"))
        case .expired:
            guard let ms = kararSuresiMs else { return nil }
            return soz.buyukHarf(soz.t("sk.train.p05.sebep.expired", "no decision in %@").replacingOccurrences(of: "%@", with: SKM3Bicim.gecen(ms / 1000)))
        case nil: return nil
        }
    }

    /// Pilot P05-T030:652 `+$d · p% · x ATR` (ATR yoksa iki parça); P02 aynı biçim (`basaBas{hareket,yuzde,atrKati}`).
    static func basaBasMetni(_ b: (d: Double, p: Double, x: Double?), dil: SKParaDili) -> String {
        // Yüzde PnL yüzdesi değil, başa baş HAREKETİNİN yüzdesi (pilot :652 `p%`) — `sk_pnl_renk` R4b: tutarla ayrı satırda.
        let g = yuzde(SKSayi.sayi(b.p, hane: 2, dil: dil), dil: dil)
        var parca = [SKSanalDolar.pnl(b.d, dil: dil), g]
        if let x = b.x { parca.append(SKSayi.carpan(x, dil: dil) + " ATR") }
        return parca.joined(separator: " · ")
    }
}
