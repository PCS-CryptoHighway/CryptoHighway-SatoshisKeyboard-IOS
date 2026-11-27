// sk_train_p04_545_probe.swift — iOS Brif 545 (R3 I3 · KARAR 143) P04 olay geri bildirimi DAVRANIŞ sınavı.
// `sk_train_p04_545_guard.py` bunu 536-i'nin kesimiyle (`SKTrainBolgeGorunurDurumu` · durum/taraf) + `SKBolgeSunum.swift`
// ile swiftc'de derler. Server biçimli fikstürü (`sk_train_p04_545_fikstur.json`) GERÇEKTEN çözer; beklenenler aşağıda
// ELLE yazılı (pilot P04-T013 atfıyla). Satır başı yasa adı: D1 olay · D2 ses · D3 fark · D4 vuruş · D5 bant ·
// D6 taslak tarafı · D7 ölçek · D8 odak · D9 kilit. Çıkış 0 = hepsi birebir.
import Foundation

enum AppLocale {
    static var paraDili: SKParaDili { .en }
    static var code: String { "en" }
    static func t(_ k: String) -> String { k }
    /// I-P12a-1b: `katalogdan`ın çoğul dalı derlensin diye (bu probe katalogu kendi kapanışıyla verir; çağrılmaz).
    static func cogul(tablo: String?, _ k: String, _ a: [CVarArg]) -> String { k }
}

struct Fikstur: Decodable {
    let surum: Int
    let bolgeler: [SKHamJSON]
}

@main
struct Probe {
    static func main() {
        let a = CommandLine.arguments
        guard a.count >= 2, let veri = FileManager.default.contents(atPath: a[1]),
              let f = try? JSONDecoder().decode(Fikstur.self, from: veri) else {
            print("D0 fikstür okunamadı"); exit(2)
        }
        var hata = 0
        var vaka = 0
        func bak(_ kosul: Bool, _ s: @autoclosure () -> String) {
            vaka += 1
            if !kosul { print(s()); hata += 1 }
        }
        let z = f.bolgeler.compactMap(SKTrainBolgeGorunurDurumu.Bolge.init)
        bak(z.map(\.id) == ["w1", "w2", "e1", "e2", "h1", "b1", "v1", "x1"], "D0 fikstür bölgeleri düştü: \(z.map(\.id))")
        let ad = Dictionary(uniqueKeysWithValues: z.map { ($0.id, $0) })

        // D1 · durum → olay (pilot `toast(z)` P04-T013:557-563: eval held broken flat expired void; bekleyen yok).
        let olayTablosu: [(SKTrainBolgeDurumu, String?)] = [
            (.wait, nil), (.eval, "degdi"), (.held, "tuttu"), (.broken, "kirildi"),
            (.flat, "tepkisiz"), (.expired, "sinanmadi"), (.void, "void"),
        ]
        for (st, b) in olayTablosu {
            bak(SKBolgeSunum.olay(st)?.rawValue == b, "D1 \(st.rawValue) olayı \(SKBolgeSunum.olay(st)?.rawValue ?? "nil") ≠ \(b ?? "nil")")
        }

        // D2 · ses eşlemesi (KARAR 143): değdi tradeOpen·medium · tuttu win·successPop · kırıldı loss·warning · öteki dismiss·light.
        let sesTablosu: [(String, String, String)] = [
            ("degdi", "tradeOpen", "medium"), ("tuttu", "win", "successPop"), ("kirildi", "loss", "warning"),
            ("tepkisiz", "dismiss", "light"), ("sinanmadi", "dismiss", "light"), ("void", "dismiss", "light"),
        ]
        bak(SKBolgeSunum.Olay.allCases.count == sesTablosu.count, "D2 olay sayısı \(SKBolgeSunum.Olay.allCases.count) ≠ 6")
        for (o, s, h) in sesTablosu {
            guard let ol = SKBolgeSunum.Olay(rawValue: o) else { bak(false, "D2 olay yok: \(o)"); continue }
            let r = SKBolgeSunum.ses(ol)
            bak(r.ses.rawValue == s && r.haptik.rawValue == h, "D2 \(o) → \(r.ses.rawValue)·\(r.haptik.rawValue) ≠ \(s)·\(h)")
        }

        // D3 · olay farkı (bir kez).
        func iz(_ id: String, _ st: SKTrainBolgeDurumu, touchT: Double? = nil, resT: Double? = nil, bitti: Bool = false) -> SKBolgeSunum.Iz {
            SKBolgeSunum.Iz(id: id, turId: "t1", st: st, touchT: touchT, resT: resT, turBitti: bitti)
        }
        let o1 = [iz("A", .wait), iz("B", .eval, touchT: 1)]
        bak(SKBolgeSunum.yeniOlaylar(eski: nil, yeni: o1).isEmpty, "D3 ilk okuma (açılış) olay üretti — eski olay çalar")
        bak(SKBolgeSunum.yeniOlaylar(eski: o1, yeni: o1).isEmpty, "D3 aynı okuma ikinci kez olay üretti (tekrar)")
        let yeniBolge = SKBolgeSunum.yeniOlaylar(eski: [iz("A", .wait)], yeni: [iz("A", .wait), iz("C", .eval, touchT: 7)])
        bak(yeniBolge.isEmpty, "D3 yeni kilitlenen bölge olay sayıldı: \(yeniBolge)")
        let degdi = SKBolgeSunum.yeniOlaylar(eski: o1, yeni: [iz("A", .eval, touchT: 5), iz("B", .eval, touchT: 1)])
        bak(degdi == [SKBolgeSunum.OlayAni(bolgeId: "A", olay: .degdi, sesCalar: true)], "D3 wait→eval: \(degdi)")
        let kapanis = SKBolgeSunum.yeniOlaylar(eski: [iz("B", .eval, touchT: 1)], yeni: [iz("B", .held, touchT: 1, resT: 9, bitti: true)])
        bak(kapanis == [SKBolgeSunum.OlayAni(bolgeId: "B", olay: .tuttu, sesCalar: false)],
            "D3 turu kapatan okumada bölge sesi çalıyor (oynatıcının tur sesiyle çift): \(kapanis)")
        let surenKapanis = SKBolgeSunum.yeniOlaylar(eski: [iz("B", .eval, touchT: 1, bitti: true)], yeni: [iz("B", .held, touchT: 1, resT: 9, bitti: true)])
        bak(surenKapanis.first?.sesCalar == true, "D3 tur önceden bitmişken (kapanış bu okumada değil) ses susturuldu")
        let resYeni = SKBolgeSunum.yeniOlaylar(eski: [iz("V", .void)], yeni: [iz("V", .void, resT: 3)])
        bak(resYeni == [SKBolgeSunum.OlayAni(bolgeId: "V", olay: .void, sesCalar: true)], "D3 yeni resT (durum aynı) olay sayılmadı: \(resYeni)")
        let geriWait = SKBolgeSunum.yeniOlaylar(eski: [iz("A", .eval, touchT: 1)], yeni: [iz("A", .wait, touchT: 1)])
        bak(geriWait.isEmpty, "D3 wait'e dönüş olay üretti: \(geriWait)")
        let ikili = SKBolgeSunum.yeniOlaylar(eski: [iz("A", .wait), iz("B", .eval, touchT: 1)],
                                             yeni: [iz("A", .eval, touchT: 4), iz("B", .broken, touchT: 1, resT: 8)])
        bak(ikili.map(\.olay) == [.degdi, .kirildi], "D3 iki olay sırası: \(ikili.map(\.olay))")
        bak(SKBolgeSunum.calinacak(ikili) == .kirildi, "D3 okuma başına tek ses: son olay değil (\(String(describing: SKBolgeSunum.calinacak(ikili))))")
        let sessizSon = [SKBolgeSunum.OlayAni(bolgeId: "A", olay: .degdi, sesCalar: true),
                         SKBolgeSunum.OlayAni(bolgeId: "B", olay: .tuttu, sesCalar: false)]
        bak(SKBolgeSunum.calinacak(sessizSon) == .degdi, "D3 sesi susturulmuş son olay yine çaldı")
        bak(SKBolgeSunum.toastOlayi(sessizSon)?.bolgeId == "B", "D3 tost son olayı taşımıyor (ses susturulsa da görünür)")
        bak(SKBolgeSunum.calinacak([]) == nil && SKBolgeSunum.toastOlayi([]) == nil, "D3 olaysız okumada ses/tost")

        // D4 · vuruş (pilot `.zr.vurus{animation:vurus 1.2s ease-out 2}` · tost 4500 ms).
        bak(SKBolgeSunum.vurusSuresi == 1.2 && SKBolgeSunum.vurusTekrari == 2 && SKBolgeSunum.toastSuresi == 4.5,
            "D4 süreler pilotun değil: \(SKBolgeSunum.vurusSuresi)×\(SKBolgeSunum.vurusTekrari) · tost \(SKBolgeSunum.toastSuresi)")
        bak(SKBolgeSunum.vurusKipi(hareketAcik: true, hareketiAzalt: false) == .ikiVurus, "D4 hareket açık → iki vuruş değil")
        bak(SKBolgeSunum.vurusKipi(hareketAcik: true, hareketiAzalt: true) == .tekGecis, "D4 Reduce Motion → tek geçiş değil")
        bak(SKBolgeSunum.vurusKipi(hareketAcik: false, hareketiAzalt: false) == .tekGecis, "D4 hareket düğmesi kapalı → tek geçiş değil")
        let amber: [(Double, Double?)] = [(0, 1), (0.6, 0.25), (1.2, 1), (1.8, 0.25), (2.4, nil), (-0.1, nil), (.nan, nil)]
        for (t, b) in amber {
            let r = SKBolgeSunum.vurusAmberi(gecen: t)
            let ok = (r == nil && b == nil) || (r != nil && b != nil && abs(r! - b!) < 1e-9)
            bak(ok, "D4 vuruş amberi t=\(t): \(String(describing: r)) ≠ \(String(describing: b))")
        }

        // D5 · bant (pilot `plot` :482-487: izlenen .16 taraf rengi · biten .10 soluk; `resT >= kl[0].t`).
        let bas = SKBolgeSunum.pencereBasMs(simdiMs: 1_761_801_000_000, aralikSn: 300, mumSayisi: 40)
        bak(bas == 1_761_789_300_000, "D5 pencere başı \(String(describing: bas)) ≠ 1761789300000")
        bak(SKBolgeSunum.pencereBasMs(simdiMs: 1, aralikSn: nil, mumSayisi: 40) == nil, "D5 aralıksız pencere uyduruldu")
        let bantlar = SKBolgeSunum.bantlar(z, pencereBasMs: bas)
        let beklenenBant: [(String, String, Double)] = [
            ("w1", "destek", 0.16), ("w2", "direnc", 0.16), ("e1", "direnc", 0.16), ("e2", "destek", 0.16),
            ("h1", "soluk", 0.10), ("v1", "soluk", 0.10), ("x1", "soluk", 0.10),
        ]
        bak(bantlar.map(\.id) == beklenenBant.map(\.0), "D5 bant kümesi \(bantlar.map(\.id)) ≠ \(beklenenBant.map(\.0)) (b1 pencere dışı)")
        for (b, e) in zip(bantlar, beklenenBant) {
            bak(b.rol.rawValue == e.1 && b.dolgu == e.2 && !b.kesik, "D5 \(b.id) \(b.rol.rawValue)·\(b.dolgu) ≠ \(e.1)·\(e.2)")
            if let k = ad[b.id] { bak(b.ust == max(k.y0, k.y1) && b.alt == min(k.y0, k.y1), "D5 \(b.id) kenarları sunucunun y0/y1'i değil") }
        }
        let mumsuz = SKBolgeSunum.bantlar(z, pencereBasMs: nil).map(\.id)
        bak(mumsuz == ["w1", "w2", "e1", "e2"], "D5 mum yokken biten bant çizildi: \(mumsuz)")
        bak(SKBolgeSunum.dolguTaslak == 0.22 && SKBolgeSunum.taslakDeseni == [4, 3], "D5 taslak .22 / [4,3] değil")

        // D6 · taslak tarafı (Server `bolgeYargisi` :300 — ortası fiyatın ALTINDA → S; y aşağı büyür).
        let taraf: [(Double, Double, Double?, SKTrainBolgeTarafi?)] = [
            (200, 240, 100, .S), (20, 60, 100, .R), (80, 120, 100, .R), (60, 160, 100, .S), (10, 10, nil, nil), (.nan, 1, 5, nil),
        ]
        for (b0, s0, c, e) in taraf {
            let r = SKBolgeSunum.taslakTarafiY(bas: b0, son: s0, canliY: c)
            bak(r == e, "D6 taslak (\(b0),\(s0)) canlı y \(String(describing: c)) → \(String(describing: r)) ≠ \(String(describing: e))")
        }

        // D7 · ölçek (pilot :601 `1-g/(FAR*atr)` · :605 `best/(AWAY*atr)`; FAR/AWAY dersin sabiti, oran sunucunun ATR'si).
        let olcek: [(Double?, Double?, Double?)] = [(3, 4, 0.25), (0, 4, 1), (5, 4, 0), (nil, 4, nil), (1, nil, nil), (1, 0, nil)]
        for (u, far, e) in olcek {
            bak(SKBolgeSunum.yakinlik(uzaklikAtr: u, far: far) == e, "D7 yakınlık \(String(describing: u))/\(String(describing: far)) ≠ \(String(describing: e))")
        }
        let uzak: [(Double?, Double?, Double?)] = [(0.25, 1, 0.25), (1.5, 1, 1), (0.5, 2, 0.25), (nil, 1, nil), (0.3, nil, nil)]
        for (b, aw, e) in uzak {
            bak(SKBolgeSunum.uzaklasma(bestAtr: b, away: aw) == e, "D7 uzaklaşma \(String(describing: b))/\(String(describing: aw)) ≠ \(String(describing: e))")
        }

        // D8 · K3 odak (pilot `focusZone` :583-587).
        bak(SKBolgeSunum.odak(z)?.id == "e2", "D8 odak en son değen puanlanan değil: \(SKBolgeSunum.odak(z)?.id ?? "nil")")
        let degmesiz = z.filter { $0.st != .eval }
        bak(SKBolgeSunum.odak(degmesiz)?.id == "w2", "D8 puanlanan yokken bekleyen varsa en yakın bekleyen değil (#542): \(SKBolgeSunum.odak(degmesiz)?.id ?? "nil")")
        let sonuclu = z.filter { [.held, .broken, .flat, .void, .expired].contains($0.st) }
        bak(SKBolgeSunum.odak(sonuclu)?.id == "h1", "D8 bekleyen yokken en son sınanan değil: \(SKBolgeSunum.odak(sonuclu)?.id ?? "nil")")
        let bekleyen = z.filter { $0.st == .wait || $0.st == .void || $0.st == .expired }
        bak(SKBolgeSunum.odak(bekleyen)?.id == "w2", "D8 bekleyende en yakın (ATR) değil — VOID/SINANMADI sınanmış sayıldı: \(SKBolgeSunum.odak(bekleyen)?.id ?? "nil")")
        bak(SKBolgeSunum.odak([]) == nil, "D8 bölgesizken odak uyduruldu")

        // D9 · OFFLINE çizim kilidi (pilot `canDraw` / `gOrtu`).
        let kilit: [(Bool, Bool, Bool)] = [(true, false, false), (false, false, true), (true, true, true), (false, true, true)]
        for (c, o, e) in kilit {
            bak(SKBolgeSunum.cizimKilitli(canliVar: c, grafikCevrimdisi: o) == e, "D9 kilit canlı=\(c) offline=\(o) ≠ \(e)")
        }

        // D6b · Server'ın verdiği taraf = istemcinin hesapladığı taraf (orkestra 3): fikstürün her bölgesi Server'ın
        // `side`'ını kilit anı fiyatıyla (`lockP` = `fiyatAn`) taşır. Bant uçları ve fiyat grafiğin LOG ölçeğiyle
        // (TradingChart `.logarithmic`) y'ye çevrilir — iki farklı ölçek (dar/geniş) — ve istemci kuralı Server'ın
        // `side`'ını vermek zorunda.
        for (yuk, lo, hi) in [(240.0, 59000.0, 67000.0), (480.0, 50000.0, 80000.0)] {
            func yKoord(_ fiyat: Double) -> Double { yuk - (log(fiyat) - log(lo)) / (log(hi) - log(lo)) * yuk }
            for b in z {
                let r = SKBolgeSunum.taslakTarafiY(bas: yKoord(b.y0), son: yKoord(b.y1), canliY: yKoord(b.lockP))
                bak(r == b.side, "D6b \(b.id): istemci \(String(describing: r)) ≠ Server \(b.side.rawValue) (ölçek \(lo)–\(hi))")
            }
        }

        // D10 · değme mumu (pilot `z.touchT>=t0`; 5m mum açılışı UTC sn).
        let dm: [(Double, Double?, Double?, Double?)] = [
            (1_761_800_300_000, 300, 1_761_789_300_000, 1_761_800_100), (1_761_800_299_999, 300, 1_761_789_300_000, 1_761_800_100),
            (1_761_789_000_000, 300, 1_761_789_300_000, nil), (1_761_800_300_000, nil, 1_761_789_300_000, nil),
            (1_761_800_300_000, 300, nil, nil),
        ]
        for (t, a, b, e) in dm {
            let r = SKBolgeSunum.degmeMumu(touchTMs: t, aralikSn: a, pencereBasMs: b)
            bak(r == e, "D10 değme mumu \(t) → \(String(describing: r)) ≠ \(String(describing: e))")
        }

        // D11 · K1 toplu ölçüm: doğrusal ölçekte (X255) iki uçtan ara değer = motorun kendi y'si (fikstür ölçeğinde birebir).
        let (lo, hi, yLo, yHi) = (60000.0, 66000.0, 230.0, 12.0)
        func motor(_ f: Double) -> Double { yLo + (f - lo) / (hi - lo) * (yHi - yLo) }
        for f in [60000.0, 61234.5, 63000, 65999.99, 66000, 58000, 70000] {
            let r = SKTrainGrafikSunum.dogrusalAra(f, lo: lo, yLo: yLo, hi: hi, yHi: yHi)
            bak(r != nil && abs(r! - motor(f)) < 1e-9, "D11 dogrusalAra \(f) → \(String(describing: r)) ≠ \(motor(f))")
        }
        bak(SKTrainGrafikSunum.dogrusalAra(100, lo: 100, yLo: 5, hi: 100, yHi: 5) == 5, "D11 tek uç (lo = hi) y'si değil")
        bak(SKTrainGrafikSunum.dogrusalAra(0, lo: lo, yLo: yLo, hi: hi, yHi: yHi) == nil, "D11 sıfır fiyat ara değer aldı")
        bak(SKTrainGrafikSunum.dogrusalAra(61000, lo: lo, yLo: yLo, hi: hi, yHi: yHi)! > SKTrainGrafikSunum.dogrusalAra(65000, lo: lo, yLo: yLo, hi: hi, yHi: yHi)!,
            "D11 yüksek fiyat aşağıda (y yönü ters)")
        // D12 · ekran dışı yön (pilot `up=bot<pad` · `dn=top>H-pad`).
        let ed: [(Double, Double, SKTrainGrafikSunum.Yon?)] = [(-30, 20, .ust), (-30, 30, .ust), (-30, 31, nil), (240, 10, .alt), (239, 10, nil), (100, 10, nil)]
        for (y, h, e) in ed {
            let r = SKTrainGrafikSunum.ekranDisi(SKTrainGrafikSunum.Konum(y: y, yukseklik: h), yukseklik: 240)
            bak(r == e, "D12 ekran dışı y \(y) h \(h) → \(String(describing: r)) ≠ \(String(describing: e))")
        }

        if hata == 0 { print("PROBE ✅ vaka \(vaka) · bölge \(z.count) · olay \(olayTablosu.count) · ses \(sesTablosu.count)") }
        exit(hata == 0 ? 0 : 1)
    }
}
