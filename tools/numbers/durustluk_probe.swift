// durustluk_guard fikstürü — Android dilimlerinin (A-17 · A-18 · A-20 · A-22 ·
// A-25) iOS'ta bulduğu kusurların düzeltmeleri GERÇEKTEN koşar.
//
// Nöbet saf blokları iOS kaynağından söküp bu dosyayla derler ve SUNUCU
// kaynağından türettiği fikstürü (`fikstur.json`) argüman olarak verir:
// çözülen her JSON, Server'ın o uçta yolladığı alan kümesidir — elle
// uydurulmuş bir "iyi cevap" değil.

import Foundation

// Sökülen bloklar `AppLocale` ve `formatToShortNumber`a dokunur; ikisi de
// bu iddiaların konusu değil. `formatToShortNumber` K6 · I-K6-5'ten beri
// taslak değil: nöbet `SKSayi`yi bağımlılıklarıyla (SymbolFormatting dahil)
// derler, gerçeği oradan gelir.
enum AppLocale {
    static func t(_ k: String) -> String { k }
    /// Gerçek uç `SKParaDili(kod: code)` (K6 · I-K6-9); fikstürde dil EN.
    /// `SKParaDili` ve `formatToShortNumber` gerçek ağaçtan derlenir (I-K6-5).
    static var paraDili: SKParaDili { .en }
}

private struct ClashListeZarfi: Decodable { let data: [ClashOzet] }

@main
enum DurustlukProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool, _ ayrinti: String = "") {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)" + (ayrinti.isEmpty ? "" : " — \(ayrinti)")) }
    }

    static func coz<T: Decodable>(_ t: T.Type, _ o: Any) -> Result<T, Error> {
        Result { try JSONDecoder().decode(T.self, from: JSONSerialization.data(withJSONObject: o)) }
    }

    static func main() {
        guard CommandLine.arguments.count > 1,
              let veri = FileManager.default.contents(atPath: CommandLine.arguments[1]),
              let f = (try? JSONSerialization.jsonObject(with: veri)) as? [String: Any] else {
            print("✕ fikstür okunamadı")
            exit(2)
        }
        d1(f); d2(f); d3(f); d4(); d5(); d6(f); d7(f); d9(); d10(); d11(f); d12()
        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }

    // D1 · `/sk/manip/instruments` durumu BÜYÜK harf → rozet + bilet kapısı küçük sözlükle.
    static func d1(_ f: [String: Any]) {
        let ens = f["enstrumanlar"] as? [String: Any] ?? [:]
        let sozluk = Set(f["rozetSozlugu"] as? [String] ?? [])
        bak("D1 Server enum'u okundu (\(ens.count) değer)", ens.count >= 4)
        var gorulen: [String: String] = [:]
        for (v, o) in ens.sorted(by: { $0.key < $1.key }) {
            switch coz(SKEnstrumanDTO.self, o) {
            case .success(let e):
                gorulen[v] = e.durum
                bak("D1 \(v) → '\(e.durum)' rozet sözlüğünde", sozluk.contains(e.durum))
            case .failure(let h):
                bak("D1 \(v) çözüldü", false, "\(h)")
            }
        }
        bak("D1 EXPIRED → expired (bilet kapısı kapanır)", gorulen["EXPIRED"] == "expired", gorulen["EXPIRED"] ?? "nil")
        bak("D1 ACTIVE → bonding (ON THE CURVE)", gorulen["ACTIVE"] == "bonding", gorulen["ACTIVE"] ?? "nil")
        bak("D1 GRADUATED → graduated", gorulen["GRADUATED"] == "graduated", gorulen["GRADUATED"] ?? "nil")
        bak("D1 RUGGED → rugged", gorulen["RUGGED"] == "rugged", gorulen["RUGGED"] ?? "nil")
    }

    // D2 · `/statistics/:userId/:title` zarfsız gelir; zarflı da okunur.
    static func d2(_ f: [String: Any]) {
        guard let ciplak = f["istatistikCiplak"] as? [String: Any] else { bak("D2 fikstür", false); return }
        switch coz(StatisticsResponse.self, ciplak) {
        case .success(let r):
            bak("D2 zarfsız cevap (Server `res.json(result)`) çözülür", true)
            bak("D2 mühür rafı dolu (sealed 1)", r.data.sealed?.count == 1)
            bak("D2 dönem satırları taşındı", r.data.daily.bestRanks.count == 1 && r.data.allTime.rank == nil)
        case .failure(let h):
            bak("D2 zarfsız cevap (Server `res.json(result)`) çözülür", false, "\(h)")
        }
        switch coz(StatisticsResponse.self, ["data": ciplak]) {
        case .success(let r): bak("D2 zarflı cevap da çözülür", r.data.sealed?.count == 1)
        case .failure(let h): bak("D2 zarflı cevap da çözülür", false, "\(h)")
        }
    }

    // D3 · `/tally` olayı `at` taşımaz.
    static func d3(_ f: [String: Any]) {
        guard let z = f["tallyZarfli"] else { bak("D3 fikstür", false); return }
        switch coz(TallyDefteriResponse.self, z) {
        case .success(let r):
            bak("D3 Server olayı (`at`sız) çözülür", !r.data.events.isEmpty)
            bak("D3 `at` yoksa nil, uydurulmaz", r.data.events.allSatisfy { $0.at == nil })
        case .failure(let h):
            bak("D3 Server olayı (`at`sız) çözülür", false, "\(h)")
        }
    }

    // D4 · Rewards: okuma düştüyse "boş" iddiası yok.
    static func d4() {
        bak("D4 hata + liste yok → hata hâli (boş durum DEĞİL)",
            RewardsHali.sec(yukleniyor: false, hata: "x", kampanyaSayisi: 0) == .hata("x"))
        bak("D4 hata yok + liste yok → boş durum",
            RewardsHali.sec(yukleniyor: false, hata: nil, kampanyaSayisi: 0) == .bos)
        bak("D4 liste varken düşen yenileme listeyi silmez",
            RewardsHali.sec(yukleniyor: false, hata: "x", kampanyaSayisi: 2) == .liste)
        bak("D4 yüklenirken yükleniyor",
            RewardsHali.sec(yukleniyor: true, hata: nil, kampanyaSayisi: 0) == .yukleniyor)
    }

    // D5 · Başarım tabanı ancak üç kaynak birden okunmuşken.
    static func d5() {
        for i in [false, true] { for e in [false, true] { for c in [false, true] {
            let beklenen = i && e && c
            bak("D5 ilerleme \(i) · envanter \(e) · cüzdan \(c) → \(beklenen)",
                AchievementVeriKapisi.hazir(ilerleme: i, envanter: e, cuzdan: c) == beklenen)
        } } }
    }

    // D6 · Sefer çarpanı Server aralığının her değerinde "n.nnx" (TR "n,nnx", KARAR 62 c);
    //      kırılım yalnız tutarlıysa.
    static func d6(_ f: [String: Any]) {
        let seriTavan = f["seriTavan"] as? Int ?? 0
        let siralama = f["siralamaDegerleri"] as? [Int] ?? []
        bak("D6 Server aralığı okundu (seri tavan \(seriTavan), sıralama \(siralama.count))", seriTavan >= 100 && siralama.count >= 3)
        let degerler = Array(stride(from: 100, through: max(100, seriTavan), by: 10)) + siralama
        let bozuk = degerler.filter { v in
            SeferCarpanMetni.carpan(v, dil: .en).range(of: #"^[1-9]\.\d\dx$"#, options: .regularExpression) == nil
                || SeferCarpanMetni.carpan(v, dil: .tr).range(of: #"^[1-9],\d\dx$"#, options: .regularExpression) == nil
        }
        bak("D6 \(degerler.count) çarpan \"n.nnx\" · TR \"n,nnx\" (sıfır yok)", bozuk.isEmpty, "\(bozuk)")
        bak("D6 170 → 1.70x · 1,70x", SeferCarpanMetni.carpan(170, dil: .en) == "1.70x"
            && SeferCarpanMetni.carpan(170, dil: .tr) == "1,70x")
        let bolen = f["yuzBolen"] as? Int ?? 0
        bak("D6 bölücü Server ile aynı (\(bolen))", SeferKirilimDogrulama.yuzBolen == bolen)
        let toplam = (12 * 8 * 150 * 170 * 200) / max(1, bolen)
        let tutarli = SeferKirilimi(temelSaatlikP1x: 12, saatSayisi: 8, kademe: "PARAGON", kademeYuz: 150,
                                    seriYuz: 170, siralamaYuz: 200, toplamP1x: toplam)
        bak("D6 Server formülüyle tutarlı kırılım basılır", SeferKirilimDogrulama.sunum(tutarli) == .kirilimla(tutarli))
        let bozukK = SeferKirilimi(temelSaatlikP1x: 12, saatSayisi: 8, kademe: "PARAGON", kademeYuz: 150,
                                   seriYuz: 170, siralamaYuz: 200, toplamP1x: toplam + 1)
        bak("D6 tutarsız kırılım yerine yalnız toplam", SeferKirilimDogrulama.sunum(bozukK) == .yalnizToplam(toplam + 1))
    }

    // D7 · `/clashes` satırı Server `select`i; "SIRA SENDE" yalnız görünümden.
    static func d7(_ f: [String: Any]) {
        guard let z = f["clashListe"] else { bak("D7 fikstür", false); return }
        switch coz(ClashListeZarfi.self, z) {
        case .success(let r):
            bak("D7 Server listesi çözülür (\(r.data.count) maç)", r.data.count == 1 && r.data.first?.id == "c1")
        case .failure(let h):
            bak("D7 Server listesi çözülür", false, "\(h)")
        }
        let gorunum: [String: Any] = [
            "id": "c1", "status": "ACTIVE", "turn": 2, "stake": 10, "youAre": "A",
            "yourHand": [String](), "yourPlays": [Any](), "opponentPlays": [Any](), "fields": [Any](),
            "youSubmitted": false, "opponentSubmitted": false, "canRaise": true,
            "yourRankPoints": 100, "yourRetreatCost": 5, "winnerId": NSNull(), "stakeAwarded": NSNull(),
        ]
        var teslim = gorunum
        teslim["youSubmitted"] = true
        guard case .success(let bekleyen) = coz(ClashView.self, gorunum),
              case .success(let teslimEtmis) = coz(ClashView.self, teslim) else {
            bak("D7 maç görünümü çözülür", false)
            return
        }
        bak("D7 görünüm okunmadıysa SIRA SENDE yok", ClashSiraSende.goster(nil) == false)
        bak("D7 youSubmitted false → SIRA SENDE", ClashSiraSende.goster(bekleyen))
        bak("D7 youSubmitted true → SIRA SENDE yok", ClashSiraSende.goster(teslimEtmis) == false)
    }

    // D9 · Kuyruk yedeği sunucunun `inQueue`suna bağlı.
    static func d9() {
        bak("D9 kuyrukta + yedek yok (ekran yeniden açıldı) → kur",
            ClashKuyrukYedegi.karar(inQueue: true, kurulu: false) == .kur)
        bak("D9 kuyrukta değil + yedek var → durdur",
            ClashKuyrukYedegi.karar(inQueue: false, kurulu: true) == .durdur)
        bak("D9 kuyrukta + yedek var → dokunma",
            ClashKuyrukYedegi.karar(inQueue: true, kurulu: true) == .dokunma)
        bak("D9 kuyrukta değil + yedek yok → dokunma",
            ClashKuyrukYedegi.karar(inQueue: false, kurulu: false) == .dokunma)
    }

    // D10 · Hata yalnız kendi kaynağının başarısıyla kalkar.
    static func d10() {
        var d = ClashHataDefteri()
        d.dustu(.kuyruk, "kuyruk düştü")
        d.basardi(.merdiven)
        bak("D10 sıralama başarısı kuyruk hatasını SİLMEZ", d.metin == "kuyruk düştü")
        d.basardi(.liste)
        bak("D10 liste başarısı kuyruk hatasını SİLMEZ", d.metin == "kuyruk düştü")
        d.basardi(.kuyruk)
        bak("D10 kuyruk başarısı kuyruk hatasını kaldırır", d.metin == nil)
        d.dustu(.mac, "hamle reddedildi")
        d.dustu(.kuyruk, "kuyruk düştü")
        bak("D10 son düşen kaynak görünür", d.metin == "kuyruk düştü")
    }

    // D12 · Rift hatası kendi kaynağıyla (H18): başka kaynağın başarısı silmez.
    static func d12() {
        var d = RiftHataDefteri()
        d.dustu(.kaz, "kaz reddedildi")
        d.basardi(.durum)
        bak("D12 durum başarısı KAZ reddini SİLMEZ", d.metin == "kaz reddedildi")
        d.basardi(.giris)
        bak("D12 giriş başarısı KAZ reddini SİLMEZ", d.metin == "kaz reddedildi")
        d.basardi(.ayril)
        bak("D12 ayrılma başarısı KAZ reddini SİLMEZ", d.metin == "kaz reddedildi" && d.kaynak == .kaz)
        d.basardi(.kaz)
        bak("D12 KAZ başarısı KAZ reddini kaldırır", d.metin == nil && d.kaynak == nil)
        d.dustu(.giris, "rift açılamadı")
        d.basardi(.durum)
        bak("D12 durum başarısı giriş kurtarma cümlesini SİLMEZ", d.metin == "rift açılamadı")
        d.dustu(.basla, "başlatılamadı")
        d.dustu(.durum, "durum okunamadı")
        bak("D12 son düşen kaynak görünür", d.metin == "durum okunamadı" && d.kaynak == .durum)
    }

    // D11 · Order Hub kapanış kartı: `settlementAt` gelince açılır, gelmezse karanlık.
    static func d11(_ f: [String: Any]) {
        guard var s = f["emirStandings"] as? [String: Any] else { bak("D11 fikstür", false); return }
        let iso = ISO8601DateFormatter()
        s["settlementAt"] = iso.string(from: Date().addingTimeInterval(6 * 3600 + 60))
        switch coz(OrderStandingsResponse.self, ["data": s]) {
        case .success(let r):
            bak("D11 settlementAt çözülür", r.data.settlementAt != nil)
            bak("D11 ≤48 sa → kart açılır (\"6H\")", r.data.settlementAt.flatMap(convergenceClosingWindow) == "6H",
                r.data.settlementAt.flatMap(convergenceClosingWindow) ?? "nil")
        case .failure(let h):
            bak("D11 settlementAt'li Server cevabı çözülür", false, "\(h)")
        }
        s["settlementAt"] = iso.string(from: Date().addingTimeInterval(72 * 3600))
        bak("D11 >48 sa → karanlık", (try? JSONDecoder().decode(OrderStandingsResponse.self,
            from: JSONSerialization.data(withJSONObject: ["data": s])))?.data.settlementAt.flatMap(convergenceClosingWindow) == nil)
        s["settlementAt"] = iso.string(from: Date().addingTimeInterval(-3600))
        bak("D11 geçmiş an → karanlık", (try? JSONDecoder().decode(OrderStandingsResponse.self,
            from: JSONSerialization.data(withJSONObject: ["data": s])))?.data.settlementAt.flatMap(convergenceClosingWindow) == nil)
        s.removeValue(forKey: "settlementAt")
        switch coz(OrderStandingsResponse.self, ["data": s]) {
        case .success(let r): bak("D11 alan yokken (bugünkü Server) çözülür + karanlık", r.data.settlementAt == nil)
        case .failure(let h): bak("D11 alan yokken (bugünkü Server) çözülür", false, "\(h)")
        }
    }
}
