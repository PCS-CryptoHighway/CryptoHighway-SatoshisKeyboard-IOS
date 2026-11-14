//
//  sk_p18_akis_probe.swift — `sk_p18_akis_guard` D yasası (I-P18b · P18-PLAN §3 ders 8 · d1 E2 · d1 K5)
//
//  `SKP18Parcalari.swift` › `P18-SAF:BAS…SON` (saf kapı `SKP18Kapi`) bu dosyanın önüne eklenip swiftc'de derlenir.
//  Kart durumu enum'u Server `AKIS_KART_DURUMLARI` sırasıyla burada yeniden yazılır (uygulamanın `SKTrainModelleri`
//  dosyası SwiftUI ister); nöbetin R yasası iki listeyi birebir sayar.
//

import Foundation

enum SKTrainAkisKartDurumu: String, CaseIterable {
    case PENCERE, KAYIT, CAGRI, KILITLI, SECILMEDI, VOID
    case bilinmeyen = "·bilinmeyen·"
}

/// X195: uygulamanın `SKTrainAkisSeritNoktasi`sı (Decodable, SwiftUI'siz alanlar); nöbetin R yasası alanları birebir sayar.
struct SKTrainAkisSeritNoktasi: Equatable {
    let dakikaMs: Int
    let birikimli: Double?
}

@main
enum Probe {
    static var iddia = 0
    static var kirmizi = 0

    static func dogrula(_ kosul: Bool, _ yasa: String, _ satir: String) {
        iddia += 1
        if !kosul {
            kirmizi += 1
            print("\(yasa) \(satir)")
        }
    }

    static func main() {
        let win = 900_000
        let W = 1_762_000_200_000 / win * win
        let kapanis = W + win

        // Ritim (d1 K5): kapanışa dek kapanış anına (1…15 sn), kapanıştan sonraki 30 sn 2 sn, sonra oynatıcının ritmi.
        for d in [SKTrainAkisKartDurumu.PENCERE, .KAYIT] {
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis - 600_000) == 15, "D2",
                    "ritim \(d): kapanıştan 10 dk önce 15 sn olmalı")
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis - 4_000) == 4, "D2",
                    "ritim \(d): kapanıştan 4 sn önce 4 sn (kapanışa uyan) olmalı")
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis - 200) == 1, "D2",
                    "ritim \(d): kapanışa < 1 sn kala en az 1 sn olmalı")
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis) == 2, "D2",
                    "ritim \(d): kapanış anında 2 sn olmalı")
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis + 30_000) == 2, "D2",
                    "ritim \(d): kapanış + 30 sn (sınır dahil) 2 sn olmalı")
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis + 30_001) == nil, "D2",
                    "ritim \(d): kapanış + 30 sn sonrası kısa ritim bitmeli (nil)")
        }
        for d in [SKTrainAkisKartDurumu.CAGRI, .KILITLI, .SECILMEDI, .VOID, .bilinmeyen] {
            dogrula(SKP18Kapi.ritim(durum: d, W: W, winMs: win, simdiMs: kapanis + 1_000) == nil, "D2",
                    "ritim \(d): yalnız PENCERE/KAYIT kısa ritim alır")
        }
        dogrula(SKP18Kapi.ritim(durum: nil, W: W, winMs: win, simdiMs: kapanis) == nil, "D2", "ritim: etkin kart yokken nil")
        dogrula(SKP18Kapi.ritim(durum: .PENCERE, W: nil, winMs: win, simdiMs: kapanis) == nil, "D2", "ritim: W yokken nil")
        dogrula(SKP18Kapi.ritim(durum: .PENCERE, W: W, winMs: nil, simdiMs: kapanis) == nil, "D2", "ritim: WIN_MS yokken nil")
        dogrula(SKP18Kapi.ritim(durum: .PENCERE, W: W, winMs: 0, simdiMs: kapanis) == nil, "D2", "ritim: WIN_MS 0 iken nil")

        // Pencere başı.
        dogrula(SKP18Kapi.pencereBasi(simdiMs: W + 123_456, winMs: win) == W, "D2", "pencereBasi: pencere içi an W'ye iner")
        dogrula(SKP18Kapi.pencereBasi(simdiMs: kapanis, winMs: win) == kapanis, "D2", "pencereBasi: sınır anı yeni pencere")

        // Kendiliğinden kart kapısı (d1 E2): her koşul tek başına kapatır.
        func ac(_ acik: Bool = true, _ dus: Bool = false, _ etkin: Bool = false, _ w: [Int] = [], _ p: Int = W, _ d: Set<Int> = []) -> Bool {
            SKP18Kapi.kartAcilir(seferAcik: acik, okumaDustu: dus, etkinVar: etkin, kartlarW: w, pencere: p, denenen: d)
        }
        dogrula(ac(), "D2", "kartAcilir: açık sefer · kartsız pencere açılmalı")
        dogrula(!ac(false), "D2", "kartAcilir: kapalı seferde açılmaz")
        dogrula(!ac(true, true), "D2", "kartAcilir: okuma düşmüşken (ÇEVRİMDIŞI) açılmaz")
        dogrula(!ac(true, false, true), "D2", "kartAcilir: etkin kart varken açılmaz (KART_ACIK)")
        dogrula(!ac(true, false, false, [W - win, W]), "D2", "kartAcilir: bu pencerenin kartı varken açılmaz (PENCERE_KULLANILDI)")
        dogrula(ac(true, false, false, [W - win]), "D2", "kartAcilir: önceki pencerenin kartı açmayı engellemez")
        dogrula(!ac(true, false, false, [], W, [W]), "D2", "kartAcilir: aynı pencere yeniden denenmez (sel yok)")
        dogrula(!ac(true, false, false, [], 0), "D2", "kartAcilir: saat kurulmadan (pencere 0) açılmaz")

        // N1 idem kapsamı (DENETIM-INIS-IP18): kart ve seçim ayrı; kapsam eylemin kartıyla değişir.
        let K = SKP18Kapi.idemKapsami
        dogrula(K("kart", W, W) != K("sec", W, W), "D2", "idemKapsami: kart ve seçim aynı kapsamda (düşen kartın anahtarı seçimi yutar)")
        dogrula(K("kart", nil, W - win) == K("kart", nil, W - win), "D2", "idemKapsami: aynı kartın yinelemesi aynı kapsam olmalı")
        dogrula(K("kart", nil, W - win) != K("kart", nil, W), "D2", "idemKapsami: inen kart sonraki pencerenin kapsamını değiştirmeli")
        dogrula(K("kart", nil, nil) != K("kart", nil, W), "D2", "idemKapsami: ilk kart inince kapsam değişmeli")
        dogrula(K("sec", W, W) == K("sec", W, W), "D2", "idemKapsami: aynı çağrıda seçimin yinelemesi aynı kapsam olmalı")
        dogrula(K("sec", W, W) != K("sec", W + win, W + win), "D2", "idemKapsami: sonraki kartın seçimi yeni kapsam almalı")
        dogrula(K("sec", W, W - win) == K("sec", W, W), "D2", "idemKapsami: seçimin kapsamı yalnız çağrıdaki kartın W'si")
        dogrula(K(nil, W, W) == "" && K("ac", W, W) == "ac", "D2", "idemKapsami: öteki kalıplarda kapsam yalnız islem")

        // Şerit ekseni: W … W + WIN_MS − 1 dk.
        dogrula(SKP18Kapi.seritEkseni(W: W, winMs: win) == W...(W + 840_000), "D2", "seritEkseni: 15 dakikalık eksen")
        dogrula(SKP18Kapi.seritEkseni(W: W, winMs: nil) == nil, "D2", "seritEkseni: WIN_MS yokken nil")

        // 566: açılışta iptal edilen kart isteği OFFLINE değil, ayrı sınıf; geçici sonuç aynı pencerede geri çekilerek yinelenir.
        dogrula(SKTrainIstem.cikmadi(CancellationError()), "D2", "istem: görev iptali (CancellationError) istemde sayılmalı")
        dogrula(SKTrainIstem.cikmadi(URLError(.cancelled)), "D2", "istem: URLError.cancelled istemde sayılmalı")
        dogrula(!SKTrainIstem.cikmadi(URLError(.notConnectedToInternet)), "D2", "istem: bağlantı yok ağ hatasıdır, istemde değil")
        dogrula(!SKTrainIstem.cikmadi(URLError(.timedOut)), "D2", "istem: zaman aşımı ağ hatasıdır, istemde değil")
        dogrula(!SKTrainIstem.cikmadi(URLError(.cannotParseResponse)), "D2", "istem: çözülemeyen cevap gizlenmez (istemde değil)")
        dogrula(!SKTrainIstem.cikmadi(NSError(domain: "x", code: 1)), "D2", "istem: bilinmeyen hata istemde değil")
        dogrula(SKTrainIstem.oturumYok(NSError(domain: "FirebaseAuthService", code: 401)), "D2", "istem: oturumsuz jeton hesap gerekli sayılmalı")
        dogrula(!SKTrainIstem.oturumYok(NSError(domain: "FirebaseAuthService", code: 500)), "D2", "istem: jetonun öteki hatası oturumsuzluk değil")
        dogrula(!SKTrainIstem.oturumYok(URLError(.notConnectedToInternet)), "D2", "istem: jeton yenilemenin ağ hatası oturumsuzluk değil")
        dogrula(!SKTrainIstem.oturumYok(NSError(domain: "FIRAuthErrorDomain", code: 401)), "D2", "istem: yalnız istemcinin oturumsuz hatası")
        let G = SKP18Kapi.kartGeriCekilme
        dogrula(G(true, 1) == 2 && G(true, 2) == 4 && G(true, 3) == 8, "D2", "kartGeriCekilme: geçici sonuçta 2 · 4 · 8 sn")
        dogrula(G(true, SKP18Kapi.kartDenemeTavani) == nil, "D2", "kartGeriCekilme: tavanda pencere bırakılmalı (sel yok)")
        dogrula(SKP18Kapi.kartDenemeTavani == 4, "D2", "kartGeriCekilme: pencere başına en çok 4 deneme")
        dogrula(G(false, 1) == nil, "D2", "kartGeriCekilme: kalıcı sonuç (kabul · 409) yinelenmez")
        dogrula(G(true, 0) == nil, "D2", "kartGeriCekilme: deneme yapılmadan bekleme yok")

        // X195: kart PENCERE'deyken şerit kartın sembolünün nöbet şeridinden, kartın penceresine süzülür; kapanışta sıçrama yok.
        let N = { (m: Int, v: Double?) in SKTrainAkisSeritNoktasi(dakikaMs: W + m * 60_000, birikimli: v) }
        let onceki = [SKTrainAkisSeritNoktasi(dakikaMs: W - 120_000, birikimli: 40), SKTrainAkisSeritNoktasi(dakikaMs: W - 60_000, birikimli: 55)]
        let pencere = [N(0, 3), N(1, -2.5), N(2, 7)]
        let olusan = N(3, 9)
        let S = SKP18Kapi.seritNoktalari
        dogrula(S(nil, win, onceki + pencere, olusan) == onceki + pencere + [olusan], "D2", "seritNoktalari: kart yokken nöbetin bütün şeridi + oluşan")
        dogrula(S((W, .PENCERE, []), win, onceki + pencere, olusan) == pencere + [olusan], "D2",
                "seritNoktalari: PENCERE kartında seri boşken nöbet şeridi pencereye süzülmeli (önceki pencere düşer)")
        dogrula(!S((W, .PENCERE, []), win, onceki + pencere, olusan).isEmpty, "D2", "seritNoktalari: PENCERE kartında şerit boş kalmamalı")
        dogrula(S((W, .PENCERE, []), win, onceki + pencere + [N(15, 1)], nil) == pencere, "D2",
                "seritNoktalari: pencere sonu (W + WIN_MS) dışarıda")
        dogrula(S((W, .PENCERE, []), nil, onceki + pencere, nil) == pencere, "D2", "seritNoktalari: WIN_MS yokken W'den sonrası")
        let tamPencere = (0..<15).map { N($0, Double($0) - 4) }
        dogrula(S((W, .PENCERE, []), win, onceki + tamPencere, nil) == S((W, .KAYIT, tamPencere), win, onceki + tamPencere, nil), "D2",
                "seritNoktalari: kapanışta kartın kendi serisine sıçramasız (aynı noktalar)")
        dogrula(S((W, .KAYIT, tamPencere), win, onceki, olusan) == tamPencere, "D2", "seritNoktalari: kaydedilen kart kendi serisini çizer")
        dogrula(S((W, .KILITLI, []), win, onceki + pencere, olusan).isEmpty, "D2", "seritNoktalari: yalnız PENCERE nöbetten beslenir")
        dogrula(S((W, .PENCERE, [N(0, 1)]), win, onceki + pencere, olusan) == [N(0, 1)], "D2", "seritNoktalari: kartın serisi geldiyse o")
        dogrula(SKP18Kapi.buPencereGorunur(etkinDurum: nil) && SKP18Kapi.buPencereGorunur(etkinDurum: .PENCERE), "D2",
                "buPencereGorunur: kart yokken ve PENCERE iken «This window» görünür")
        dogrula(!SKTrainAkisKartDurumu.allCases.filter { $0 != .PENCERE }.contains { SKP18Kapi.buPencereGorunur(etkinDurum: $0) }, "D2",
                "buPencereGorunur: kayıt/çağrı/kilitte gizli")

        // X200 (KARAR 155): çip her an dokunulur; seçim sıradaki kartın sembolü; grafik etkin kartta kalır; çağrıda seçim kalır.
        let (B, E, Sl) = ("BTCUSDT", "ETHUSDT", "SOLUSDT")
        let C = SKP18Kapi.cipHali
        let secim = SKP18Kapi.cipDokunusu(dokunulan: E)
        dogrula(secim == E, "D2", "cip: kart açıkken dokunuş sıradaki sembolü yazmalı")
        dogrula(SKP18Kapi.grafikSembolu(etkinSym: B, secili: secim, ilk: B) == B, "D2", "cip: kart açıkken dokunuş grafik sembolünü değiştirmemeli")
        dogrula(SKP18Kapi.acmaSembolu(secili: secim, ilk: B) == E, "D2", "cip: sıradaki kendiliğinden kart seçili sembolde açılmalı")
        dogrula(SKP18Kapi.acmaSembolu(secili: nil, ilk: B) == B, "D2", "cip: seçim yokken ilk sembol")
        dogrula(SKP18Kapi.grafikSembolu(etkinSym: nil, secili: secim, ilk: B) == E, "D2", "cip: kart yokken grafik seçili sembolde")
        dogrula(SKP18Kapi.grafikSembolu(etkinSym: nil, secili: nil, ilk: B) == B, "D2", "cip: kart ve seçim yokken ilk sembol")
        dogrula(C(B, B, E, B) == .secili && C(E, B, E, B) == .siradaki && C(Sl, B, E, B) == .bos, "D2",
                "cip: kart açıkken kartın sembolü dolu, farklı seçim SIRADAKİ, öteki boş")
        dogrula(C(B, B, B, B) == .secili && C(E, B, B, B) == .bos && C(Sl, B, B, B) == .bos, "D2",
                "cip: seçim kartın sembolüyse SIRADAKİ yok")
        dogrula(C(E, nil, E, B) == .secili && C(B, nil, E, B) == .bos, "D2", "cip: kart yokken seçili görünüm bugünkü gibi")
        dogrula(C(B, nil, nil, B) == .secili && C(E, nil, nil, B) == .bos, "D2", "cip: kart ve seçim yokken ilk sembol seçili")
        dogrula(![B, E, Sl].contains { C($0, B, nil, B) == .siradaki }, "D2", "cip: seçim yokken SIRADAKİ yok")
        // Çağrı (CAGRI) açılınca seçim kartın sembolüne çekilmez (KARAR 155 b): kapı durum almaz, seçim aynen kalır.
        dogrula(SKP18Kapi.acmaSembolu(secili: E, ilk: B) == E && C(E, B, E, B) == .siradaki, "D2", "cip: çağrı açılınca seçim değişmemeli")

        // X211: DELTA · SHARE sabit hane (pilot P18-T095 `pcS(dX*100,0)`): aynı satırda «−13%» ile «−10.6%» yan yana gelmez.
        let F = SKP18Kapi.farkPayi
        for (dX, en, tr) in [(-0.13, "-13%", "-%13"), (-0.106, "-11%", "-%11"), (0.1049, "+10%", "+%10"), (0.142, "+14%", "+%14"),
                             (0.5189, "+52%", "+%52"), (1.0, "+100%", "+%100"), (0.004, "0%", "%0"), (-0.004, "0%", "%0")] {
            dogrula(F(dX, .en) == en && F(dX, .tr) == tr, "D2", "farkPayi(\(dX)): EN \(en) · TR \(tr) olmalı (\(F(dX, .en)) · \(F(dX, .tr)))")
        }
        let ornek = stride(from: -1.0, through: 1.0, by: 0.0037).map { F($0, .en) + F($0, .tr) }
        dogrula(!ornek.contains { $0.contains(".") || $0.contains(",") }, "D2", "farkPayi: hiçbir değer ondalık taşımamalı (sabit 0 hane)")
        dogrula(SKP18Kapi.farkHanesi == 0, "D2", "farkHanesi: pilotun hanesi 0")

        // X224 (KARAR 158 a): adet kısa biçimi — tek sayı ve çift (hane çiftin büyüğünden), aşağı yuvarlama; TR harfi U+00A0 ile.
        let nb = "\u{00A0}"
        for (n, en, tr) in [(44.68, "44.68", "44,68"), (99.999, "99.99", "99,99"), (412.9, "412", "412"), (999.99, "999", "999"),
                            (51_234.56, "51.2K", "51,2\(nb)B"), (1_250.0, "1.2K", "1,2\(nb)B"), (999_999.0, "999.9K", "999,9\(nb)B"),
                            (3_456_789.0, "3.45M", "3,45\(nb)Mn"), (1.2e9, "1.20B", "1,20\(nb)Mr"), (0.0, "0.00", "0,00")] {
            dogrula(SKSayi.kisaAdet(n, dil: .en) == en && SKSayi.kisaAdet(n, dil: .tr) == tr, "D2",
                    "kisaAdet(\(n)): EN \(en) · TR \(tr) olmalı (\(SKSayi.kisaAdet(n, dil: .en)) · \(SKSayi.kisaAdet(n, dil: .tr)))")
        }
        for (a, b, en, tr) in [(25.61, 19.07, "25.61 / 19.07", "25,61 / 19,07"), (412.9, 99.1, "412 / 99", "412 / 99"),
                               (51_234.56, 48_000.12, "51.2K / 48.0K", "51,2\(nb)B / 48,0\(nb)B"), (1_500.0, 800.0, "1.5K / 0.8K", "1,5\(nb)B / 0,8\(nb)B"),
                               (0.0, 0.0, "0.00 / 0.00", "0,00 / 0,00")] {
            dogrula(SKP18Kapi.alinanSatilan(a, b, dil: .en) == en && SKP18Kapi.alinanSatilan(a, b, dil: .tr) == tr, "D2",
                    "alinanSatilan(\(a), \(b)): EN \(en) · TR \(tr) olmalı (\(SKP18Kapi.alinanSatilan(a, b, dil: .en)))")
        }
        dogrula(SKSayi.kisaAdet(.nan, dil: .en) == "—" && SKSayi.kisaAdetCifti(1, .infinity, dil: .en) == ("—", "—"), "D2",
                "kisaAdet: sonlu olmayan «—»")
        // X224: pencere ölçüsü yalnız şimdiki pencereninse; FİYAT · BİRİM sabit 2 hane; çip 2. satırı.
        dogrula(SKP18Kapi.pencereGecerli(W, simdiW: W) && !SKP18Kapi.pencereGecerli(W - win, simdiW: W)
                && !SKP18Kapi.pencereGecerli(nil, simdiW: W) && !SKP18Kapi.pencereGecerli(W, simdiW: 0), "D2",
                "pencereGecerli: yalnız şimdiki pencere (eski pencere · ölçü yok · saat kurulmamış → «—»)")
        for (px, en, tr) in [(0.16 as Double?, "+0.16", "+0,16"), (-0.5, "-0.50", "-0,50"), (0.0, "0.00", "0,00"), (nil, "—", "—")] {
            dogrula(SKP18Kapi.fiyatBirimi(px, dil: .en) == en && SKP18Kapi.fiyatBirimi(px, dil: .tr) == tr, "D2",
                    "fiyatBirimi(\(String(describing: px))): EN \(en) · TR \(tr) olmalı")
        }
        dogrula(SKP18Kapi.cipAlti(sembol: B, cagriSym: B, dX: 0.15) == .cagri, "D2", "cipAlti: çağrısı açık coinde CALL (dX olsa da)")
        dogrula(SKP18Kapi.cipAlti(sembol: E, cagriSym: B, dX: 0.21) == .fark(0.21), "D2", "cipAlti: öteki coin kendi dX'i")
        dogrula(SKP18Kapi.cipAlti(sembol: Sl, cagriSym: nil, dX: nil) == .yok, "D2", "cipAlti: ölçü yoksa «—»")

        // X210 (KARAR 155 b ruhu): SIRADAKİ seçimi sefer sürdükçe yeniden açılışta korunur; sefer kapanınca silinir.
        let SY = ["BTCUSDT", "ETHUSDT", "SOLUSDT"]
        let kayit = SKP18Kapi.secimKaydi(seferId: "sf-1", sembol: "ETHUSDT")
        let KS = SKP18Kapi.kayitliSecim, KSil = SKP18Kapi.secimKaydiSilinir
        dogrula(KS(kayit, "sf-1", true, SY) == "ETHUSDT", "D2", "secimKaydi: aynı açık seferde yeniden açılışta seçim dönmeli")
        dogrula(KS(nil, "sf-1", true, SY) == nil, "D2", "secimKaydi: kayıt yoksa bugünkü davranış (nil)")
        dogrula(KS(kayit, "sf-2", true, SY) == nil, "D2", "secimKaydi: başka seferin kaydı bu sefere taşınmamalı")
        dogrula(KS(kayit, "sf-1", false, SY) == nil, "D2", "secimKaydi: kapanmış seferde seçim dönmemeli")
        dogrula(KS(kayit, "sf-1", true, ["BTCUSDT", "SOLUSDT"]) == nil, "D2", "secimKaydi: dersin sembollerinde olmayan seçim dönmemeli")
        dogrula(KS(kayit, "sf-1", true, []) == nil, "D2", "secimKaydi: semboller bilinmeden seçim dönmemeli")
        dogrula(KS("bozuk", "sf-1", true, SY) == nil && KS("sf-1|", "sf-1", true, SY) == nil && KS("|ETHUSDT", "", true, SY) == nil, "D2",
                "secimKaydi: okunamayan kayıt seçim vermemeli")
        let kayit2 = SKP18Kapi.secimKaydi(seferId: "a|b", sembol: "SOLUSDT")
        dogrula(KS(kayit2, "a|b", true, SY) == "SOLUSDT", "D2", "secimKaydi: sefer kimliğinde ayraç olsa da sembol sondan ayrılmalı")
        dogrula(KSil(kayit, "sf-1", false), "D2", "secimKaydiSilinir: bu sefer kapanınca kayıt silinmeli")
        dogrula(!KSil(kayit, "sf-1", true), "D2", "secimKaydiSilinir: sefer sürerken kayıt kendiliğinden silinmemeli")
        dogrula(!KSil(kayit, "sf-2", false) && !KSil(kayit, "sf-2", true), "D2", "secimKaydiSilinir: başka seferin kaydına dokunulmamalı")
        dogrula(!KSil(nil, "sf-1", false), "D2", "secimKaydiSilinir: kayıt yokken silinecek bir şey yok")
        dogrula(KSil("bozuk", "sf-1", true), "D2", "secimKaydiSilinir: okunamayan kayıt temizlenmeli")
        dogrula(SKP18Kapi.secimAnahtari == "SKKalipAkis.siradakiSecim", "D2", "secimAnahtari: kayıt anahtarı sabit")

        print("PROBE \(kirmizi == 0 ? "✅" : "🔴") \(iddia) iddia")
        exit(kirmizi == 0 ? 0 : 1)
    }
}
