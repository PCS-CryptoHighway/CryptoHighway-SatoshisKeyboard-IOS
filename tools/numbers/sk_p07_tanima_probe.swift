// sk_p07_tanima_guard D — P07 tanıma turu saf çekirdeği + DTO çözümü (I-P07a). Nöbet kesitlerle derler:
// `SKP07Saf` (P07-SAF bloğu) + `SKTrainLikidite*` (modeller) + `SKHamJSON`. Argüman: fikstür JSON yolu.
import Foundation

@main
struct P07TanimaProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool) {
        iddia += 1
        if !kosul { dusen += 1; print("✕ \(ad)") }
    }

    static func yakin(_ a: Double?, _ b: Double, _ e: Double = 1e-9) -> Bool {
        guard let a else { return false }
        return abs(a - b) <= e
    }

    static func main() {
        let M: [Double] = [0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10]

        // D1 · log-x ekseni (pilot `lx`: 0,001 % → 0, 10 % → 1, 0,1 % → 0,5; altı tabana yapışır)
        bak("D1 taban", yakin(SKP07Saf.xOrani(0.001, xMin: 0.001, xMax: 10), 0))
        bak("D1 tavan", yakin(SKP07Saf.xOrani(10, xMin: 0.001, xMax: 10), 1))
        bak("D1 orta", yakin(SKP07Saf.xOrani(0.1, xMin: 0.001, xMax: 10), 0.5))
        bak("D1 %0,01 = 0,25", yakin(SKP07Saf.xOrani(0.01, xMin: 0.001, xMax: 10), 0.25))
        bak("D1 alt yapışır", yakin(SKP07Saf.xOrani(0.00001, xMin: 0.001, xMax: 10), 0))
        bak("D1 üst yapışır", yakin(SKP07Saf.xOrani(50, xMin: 0.001, xMax: 10), 1))
        bak("D1 bozuk eksen 0", yakin(SKP07Saf.xOrani(1, xMin: 0, xMax: 10), 0))
        bak("D1 NaN 0", yakin(SKP07Saf.xOrani(.nan, xMin: 0.001, xMax: 10), 0))

        // D2 · ters dönüşüm
        bak("D2 0,5 → 0,1", yakin(SKP07Saf.yuzdeAt(0.5, xMin: 0.001, xMax: 10), 0.1, 1e-12))
        bak("D2 0 → 0,001", yakin(SKP07Saf.yuzdeAt(0, xMin: 0.001, xMax: 10), 0.001, 1e-15))
        bak("D2 1 → 10", yakin(SKP07Saf.yuzdeAt(1, xMin: 0.001, xMax: 10), 10, 1e-9))
        bak("D2 taşan yapışır", yakin(SKP07Saf.yuzdeAt(1.4, xMin: 0.001, xMax: 10), 10, 1e-9))
        bak("D2 gidiş-dönüş", yakin(SKP07Saf.yuzdeAt(SKP07Saf.xOrani(0.37, xMin: 0.001, xMax: 10), xMin: 0.001, xMax: 10), 0.37, 1e-12))
        bak("D2 bozuk eksen nil", SKP07Saf.yuzdeAt(0.5, xMin: 10, xMax: 1) == nil)

        // D3 · y ölçeği (yMax üstü tavana)
        bak("D3 yarı", yakin(SKP07Saf.yOrani(10_000, yMax: 20_000), 0.5))
        bak("D3 tavan", yakin(SKP07Saf.yOrani(35_000, yMax: 20_000), 1))
        bak("D3 sıfır", yakin(SKP07Saf.yOrani(0, yMax: 20_000), 0))

        // D4 · ızgara (uçlar hariç onluklar)
        bak("D4 0,001–10", SKP07Saf.izgara(xMin: 0.001, xMax: 10).count == 3
            && zip(SKP07Saf.izgara(xMin: 0.001, xMax: 10), [0.01, 0.1, 1]).allSatisfy { yakin($0, $1, 1e-12) })
        bak("D4 0,003–40", SKP07Saf.izgara(xMin: 0.003, xMax: 40).count == 4)
        bak("D4 bozuk boş", SKP07Saf.izgara(xMin: 1, xMax: 1).isEmpty)

        // D5 · en yakın basamak (log uzaklığı)
        bak("D5 0,13 → 0,1", SKP07Saf.enYakinBasamak(0.13, M) == 0.1)
        bak("D5 0,16 → 0,2", SKP07Saf.enYakinBasamak(0.16, M) == 0.2)
        bak("D5 0,0035 → 0,005", SKP07Saf.enYakinBasamak(0.0035, M) == 0.005)
        bak("D5 0,0025 → 0,002", SKP07Saf.enYakinBasamak(0.0025, M) == 0.002)
        bak("D5 50 → 10", SKP07Saf.enYakinBasamak(50, M) == 10)
        bak("D5 0 nil", SKP07Saf.enYakinBasamak(0, M) == nil)
        bak("D5 boş nil", SKP07Saf.enYakinBasamak(0.1, []) == nil)

        // D6 · ▲▼ adımı (orta basamak, uçta durur)
        bak("D6 ilk ▲ orta", SKP07Saf.adim(nil, yon: 1, M) == 0.1)
        bak("D6 ilk ▼ orta", SKP07Saf.adim(nil, yon: -1, M) == 0.1)
        bak("D6 0,1 ▲ 0,2", SKP07Saf.adim(0.1, yon: 1, M) == 0.2)
        bak("D6 0,1 ▼ 0,05", SKP07Saf.adim(0.1, yon: -1, M) == 0.05)
        bak("D6 10 ▲ 10", SKP07Saf.adim(10, yon: 1, M) == 10)
        bak("D6 0,001 ▼ 0,001", SKP07Saf.adim(0.001, yon: -1, M) == 0.001)
        bak("D6 basamak dışı → orta", SKP07Saf.adim(0.3, yon: 1, M) == 0.1)
        bak("D6 kısa merdiven ortası", SKP07Saf.adim(nil, yon: 1, [1, 2, 3, 4]) == 3)
        bak("D6 yön 0 nil", SKP07Saf.adim(0.1, yon: 0, M) == nil)

        // D7 · tahmin hanesi (pilot gstr)
        bak("D7 hane", SKP07Saf.tahminHanesi(0.005) == 3 && SKP07Saf.tahminHanesi(0.01) == 2
            && SKP07Saf.tahminHanesi(0.05) == 2 && SKP07Saf.tahminHanesi(0.1) == 1 && SKP07Saf.tahminHanesi(0.5) == 1
            && SKP07Saf.tahminHanesi(1) == 0 && SKP07Saf.tahminHanesi(10) == 0)

        // D8 · LOCK kapısı: OFFLINE önce (KARAR 97), eksik tahmin sonra; basamak dışı tahmin eksik sayılır
        let S = ["QUICKUSDT", "BTCUSDT", "ATOMUSDT"]
        let tam: [String: Double] = ["QUICKUSDT": 0.5, "BTCUSDT": 0.001, "ATOMUSDT": 0.05]
        let hepsi: Set<String> = Set(S)
        bak("D8 açık", SKP07Saf.bekleme(sira: S, tahminler: tam, defterVar: hepsi, merdiven: M) == nil)
        bak("D8 bir defter yok → OFFLINE", SKP07Saf.bekleme(sira: S, tahminler: tam, defterVar: ["QUICKUSDT", "ATOMUSDT"], merdiven: M) == .cevrimdisi)
        bak("D8 OFFLINE eksikten önce", SKP07Saf.bekleme(sira: S, tahminler: [:], defterVar: [], merdiven: M) == .cevrimdisi)
        bak("D8 eksik tahmin", SKP07Saf.bekleme(sira: S, tahminler: ["QUICKUSDT": 0.5, "BTCUSDT": 0.001], defterVar: hepsi, merdiven: M) == .eksikTahmin)
        bak("D8 basamak dışı eksik", SKP07Saf.bekleme(sira: S, tahminler: ["QUICKUSDT": 0.5, "BTCUSDT": 0.001, "ATOMUSDT": 0.03],
                                                      defterVar: hepsi, merdiven: M) == .eksikTahmin)
        bak("D8 boş sıra OFFLINE", SKP07Saf.bekleme(sira: [], tahminler: [:], defterVar: [], merdiven: M) == .cevrimdisi)

        // D9 · kilit gövdesi: yalnız sıradaki pariteler, yalnız basamaklar
        let g = SKP07Saf.kilitGovdesi(sira: S, tahminler: tam.merging(["ETHUSDT": 0.1]) { a, _ in a }, merdiven: M)
        bak("D9 anahtarlar = sıra", g.map { Set($0.keys) } == hepsi)
        bak("D9 değerler", g?["QUICKUSDT"] == 0.5 && g?["BTCUSDT"] == 0.001 && g?["ATOMUSDT"] == 0.05)
        bak("D9 eksik nil", SKP07Saf.kilitGovdesi(sira: S, tahminler: ["QUICKUSDT": 0.5], merdiven: M) == nil)
        bak("D9 basamak dışı nil", SKP07Saf.kilitGovdesi(sira: S, tahminler: tam.merging(["BTCUSDT": 0.003]) { _, b in b }, merdiven: M) == nil)
        bak("D9 boş nil", SKP07Saf.kilitGovdesi(sira: [], tahminler: [:], merdiven: M) == nil)

        // D10 · sayaç evresi (3 → 2 → 1 → okunuyor; 0'da donmaz)
        bak("D10 3000 → 3", SKP07Saf.sayacEvresi(kalanMs: 3_000) == .sayiyor(3))
        bak("D10 2001 → 3", SKP07Saf.sayacEvresi(kalanMs: 2_001) == .sayiyor(3))
        bak("D10 2000 → 2", SKP07Saf.sayacEvresi(kalanMs: 2_000) == .sayiyor(2))
        bak("D10 1 → 1", SKP07Saf.sayacEvresi(kalanMs: 1) == .sayiyor(1))
        bak("D10 0 → okunuyor", SKP07Saf.sayacEvresi(kalanMs: 0) == .okunuyor)
        bak("D10 eksi → okunuyor", SKP07Saf.sayacEvresi(kalanMs: -4_000) == .okunuyor)
        bak("D10 NaN → okunuyor", SKP07Saf.sayacEvresi(kalanMs: .nan) == .okunuyor)
        bak("D10 yoklama sınırı 15", SKP07Saf.dolumYoklamaSiniri == 15)

        // D11 · görünür durum çözümü (fikstür)
        guard CommandLine.arguments.count > 1,
              let veri = FileManager.default.contents(atPath: CommandLine.arguments[1]),
              let ham = try? JSONDecoder().decode([String: SKHamJSON].self, from: veri) else {
            print("✕ fikstür okunamadı")
            print("IDDIA \(iddia) DUSEN \(dusen + 1)")
            exit(1)
        }
        func nesne(_ a: String) -> [String: SKHamJSON]? {
            if case .nesne(let o) = ham[a] ?? .yok { return o }
            return nil
        }
        let t = SKTrainLikiditeGorunurDurumu(nesne("tahmin"))
        bak("D11 tahmin çözüldü", t != nil)
        bak("D11 sıra AYNEN (grup sırası değil)", t?.sira == ["QUICKUSDT", "BTCUSDT", "ATOMUSDT"])
        bak("D11 aşama tahmin", t?.asama == .tahmin)
        bak("D11 tahminde tahmin/kilit yok", t?.tahminler == nil && t?.kilitMs == nil && t?.dolumEnErkenMs == nil)
        bak("D11 merdiven 13", t?.merdiven == M)
        let d = SKTrainLikiditeGorunurDurumu(nesne("dolum"))
        bak("D11 dolum çözüldü", d?.asama == .dolumBekliyor)
        bak("D11 dolum sırası", d?.sira == ["ATOMUSDT", "QUICKUSDT", "BTCUSDT"])
        bak("D11 dolum tahminleri", d?.tahminler == ["ATOMUSDT": 0.05, "QUICKUSDT": 0.5, "BTCUSDT": 0.001])
        bak("D11 dolum anı", d?.kilitMs == 1_761_800_000_000 && d?.dolumEnErkenMs == 1_761_800_003_000)
        bak("D11 çift sembol nil", SKTrainLikiditeGorunurDurumu(nesne("bozuk_cift")) == nil)
        bak("D11 bilinmez aşama nil", SKTrainLikiditeGorunurDurumu(nesne("bozuk_asama")) == nil)
        bak("D11 merdivensiz nil", SKTrainLikiditeGorunurDurumu(nesne("bozuk_merdiven")) == nil)
        bak("D11 metin tahmin nil", SKTrainLikiditeGorunurDurumu(nesne("bozuk_tahmin")) == nil)
        bak("D11 nil girdi nil", SKTrainLikiditeGorunurDurumu(nil) == nil)
        // d1 Z3: Server gerçek cevabı anahtarı atlamaz, `null` yazar (`tahminler`/`kilitMs`/`dolumEnErkenMs`).
        let tn = SKTrainLikiditeGorunurDurumu(nesne("tahmin_null"))
        bak("D11 null tahmin çözüldü", tn?.asama == .tahmin && tn?.sira == ["BTCUSDT", "QUICKUSDT", "ATOMUSDT"])
        bak("D11 null → nil alanlar", tn?.tahminler == nil && tn?.kilitMs == nil && tn?.dolumEnErkenMs == nil)

        // D12 · önizleme çözümü: defteri olmayan parite `nil` + neden (eski defter yok)
        let o = SKTrainLikiditeOnizlemeDTO(ham["onizleme"] ?? .yok)
        bak("D12 bozuk eksen nil", SKTrainLikiditeOnizlemeDTO(.nesne(["kalip": .metin("likidite"), "pariteler": .dizi([])])) == nil)
        bak("D12 boş girdi nil", SKTrainLikiditeOnizlemeDTO(.yok) == nil)
        bak("D12 yMax yoksa nil", SKTrainLikiditeOnizlemeDTO(.nesne(["kalip": .metin("likidite"), "pariteler": .dizi([]),
            "eksen": .nesne(["xMin": .sayi(0.001), "xMax": .sayi(10)])])) == nil)
        let bozukNokta = SKHamJSON.nesne(["orta": .sayi(1), "enIyiAlis": .sayi(0.99), "enIyiSatis": .sayi(1.01), "makas": .sayi(2),
            "kademe": .sayi(9), "alindiMs": .sayi(1), "merdiven": .dizi([.nesne(["x": .sayi(0.1), "y": .sayi(50)]), .nesne(["x": .sayi(0.2)])])])
        bak("D12 bozuk nokta → defter yok (yarım merdiven yok)", SKTrainLikiditeOnizlemeDTO.Defter(bozukNokta) == nil)
        bak("D12 önizleme çözüldü", o != nil)
        bak("D12 eksen", o?.eksen == .init(xMin: 0.001, xMax: 10, yMax: 20_000))
        bak("D12 üç parite", o?.pariteler.map(\.sembol) == ["QUICKUSDT", "BTCUSDT", "ATOMUSDT"])
        bak("D12 BTC defter yok + neden", o?.pariteler[1].defter == nil && o?.pariteler[1].neden == "OFFLINE" && o?.pariteler[1].hacim24 == nil)
        bak("D12 QUICK merdiven 5 nokta", o?.pariteler[0].defter?.merdiven.count == 5)
        bak("D12 hacim", o?.pariteler[2].hacim24?.usd == 61_200_000)
        let dv = Set((o?.pariteler ?? []).filter { $0.defter != nil }.map(\.sembol))
        bak("D12 fikstürde LOCK OFFLINE bekler", SKP07Saf.bekleme(sira: t?.sira ?? [], tahminler: tam, defterVar: dv, merdiven: M) == .cevrimdisi)

        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
