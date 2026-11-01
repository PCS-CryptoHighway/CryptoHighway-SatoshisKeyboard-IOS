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

        // D1–D5 · yerleştirme (D2 kararı: ölçek sunucunun, istemci log hesabı yapmaz — yalnız [0,1] → çizim alanı)
        let B: [(yuzde: Double, x: Double)] = [(0.001, 0), (0.002, 0.07525749891599531), (0.005, 0.1747425010840047),
            (0.01, 0.25), (0.02, 0.3252574989159953), (0.05, 0.4247425010840047), (0.1, 0.5), (0.2, 0.5752574989159953),
            (0.5, 0.6747425010840047), (1, 0.75), (2, 0.8252574989159953), (5, 0.9247425010840047), (10, 1)]
        let a = SKP07Saf.yer(x: 0, y: 0, genislik: 100, yukseklik: 74)
        bak("D1 sol alt köken", yakin(a.x, 0) && yakin(a.y, 74))
        let b = SKP07Saf.yer(x: 1, y: 1, genislik: 100, yukseklik: 74)
        bak("D1 sağ üst 4 pt pay", yakin(b.x, 100) && yakin(b.y, 4))
        let c = SKP07Saf.yer(x: 0.5, y: 0.5, genislik: 100, yukseklik: 74)
        bak("D1 orta", yakin(c.x, 50) && yakin(c.y, 39))
        let d0 = SKP07Saf.yer(x: 1.7, y: -0.3, genislik: 100, yukseklik: 74)
        bak("D2 taşan kenara yapışır", yakin(d0.x, 100) && yakin(d0.y, 74))
        let e0 = SKP07Saf.yer(x: .nan, y: .infinity, genislik: 100, yukseklik: 74)
        bak("D2 sonsuz/NaN köke", yakin(e0.x, 0) && yakin(e0.y, 74))
        bak("D2 küçük alan negatif pay yok", yakin(SKP07Saf.yer(x: 0, y: 1, genislik: 10, yukseklik: 2).y, 2))
        bak("D3 basamak x", SKP07Saf.basamakX(0.1, B) == 0.5 && SKP07Saf.basamakX(10, B) == 1)
        bak("D3 basamak dışı nil", SKP07Saf.basamakX(0.3, B) == nil)
        // D5 · en yakın basamak (sunucunun x'lerinde doğrusal fark = log fark)
        bak("D5 0,5 → 0,1", SKP07Saf.enYakinBasamak(oran: 0.5, B) == 0.1)
        bak("D5 0,53 → 0,1", SKP07Saf.enYakinBasamak(oran: 0.53, B) == 0.1)
        bak("D5 0,55 → 0,2", SKP07Saf.enYakinBasamak(oran: 0.55, B) == 0.2)
        bak("D5 0,13 → 0,005", SKP07Saf.enYakinBasamak(oran: 0.13, B) == 0.005)
        bak("D5 taşan → 10", SKP07Saf.enYakinBasamak(oran: 1.4, B) == 10)
        bak("D5 eksi → 0,001", SKP07Saf.enYakinBasamak(oran: -0.2, B) == 0.001)
        bak("D5 eşitlikte ilk", SKP07Saf.enYakinBasamak(oran: 0.5, [(1, 0.4), (2, 0.6)]) == 1)
        bak("D5 boş nil", SKP07Saf.enYakinBasamak(oran: 0.5, []) == nil)
        bak("D5 NaN nil", SKP07Saf.enYakinBasamak(oran: .nan, B) == nil)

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
        // d2 B1 · yerel kilit hedefi = kilit anı + KILIT_SN; B4 · defter durumu
        bak("D13 yerel hedef", SKP07Saf.yerelHedefMs(kilitAniMs: 1_000_000, kilitSn: 3) == 1_003_000)
        bak("D13 KILIT_SN 0 → hemen okunuyor", SKP07Saf.sayacEvresi(kalanMs: SKP07Saf.yerelHedefMs(kilitAniMs: 5, kilitSn: 0) - 5) == .okunuyor)
        bak("D14 hepsi canlı", SKP07Saf.defterCanli(defterVar: ["A", "B", "C"], sira: ["A", "B", "C"]))
        bak("D14 biri yok", !SKP07Saf.defterCanli(defterVar: ["A", "C"], sira: ["A", "B", "C"]))
        bak("D14 boş sıra", !SKP07Saf.defterCanli(defterVar: [], sira: []))
        // d3 W1 · dar merdivende iki uç etiket
        bak("D15 dar → uçlar", SKP07Saf.eksenEtiketSecimi(adet: 3, genislik: 110, esik: 160) == [0, 2])
        bak("D15 geniş → hepsi", SKP07Saf.eksenEtiketSecimi(adet: 3, genislik: 300, esik: 160) == [0, 1, 2])
        bak("D15 eşik dahil geniş", SKP07Saf.eksenEtiketSecimi(adet: 3, genislik: 160, esik: 160) == [0, 1, 2])
        bak("D15 iki etiket hep iki", SKP07Saf.eksenEtiketSecimi(adet: 2, genislik: 50, esik: 160) == [0, 1])
        bak("D15 boş", SKP07Saf.eksenEtiketSecimi(adet: 0, genislik: 50, esik: 160).isEmpty)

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

        // D12 · önizleme çözümü (Server `LikiditeOnizlemeDtoSemasi` biçimi): defteri olmayan parite `nil` + `defterYok`
        struct Kap: Decodable { let onizleme: SKTrainLikiditeOnizlemeDTO }
        struct Bozuk: Decodable { let onizleme_bozuk: SKTrainLikiditeOnizlemeDTO }
        let o = try? JSONDecoder().decode(Kap.self, from: veri).onizleme
        bak("D12 önizleme çözüldü", o != nil)
        bak("D12 ölçek", o?.olcek.tutarY == 0.5 && o?.olcek.basamaklar.count == 13 && o?.olcek.etiketler.map(\.yuzde) == [0.01, 0.1, 1])
        bak("D12 basamaklar = merdiven", o?.olcek.basamaklar.map(\.yuzde) == M)
        bak("D12 sıra = gösterim", o?.pariteler.map(\.sembol) == ["BTCUSDT", "QUICKUSDT", "ATOMUSDT"])
        bak("D12 QUICK defter yok + neden", o?.pariteler[1].defter == nil && o?.pariteler[1].defterYok == "OFFLINE")
        bak("D12 ATOM hacim yok", o?.pariteler[2].hacim == nil && o?.pariteler[2].defter != nil)
        bak("D12 BTC çizgi [0,1]", (o?.pariteler[0].defter?.cizgi ?? []).allSatisfy { (0...1).contains($0.x) && (0...1).contains($0.y) }
            && o?.pariteler[0].defter?.cizgi.count == 6)
        bak("D12 hacim", o?.pariteler[0].hacim?.hacimUsd == 1_843_000_000)
        bak("D12 tutarY yoksa çözülmez", (try? JSONDecoder().decode(Bozuk.self, from: veri)) == nil)
        let dv = Set((o?.pariteler ?? []).filter { $0.defter != nil }.map(\.sembol))
        bak("D12 fikstürde LOCK OFFLINE bekler", SKP07Saf.bekleme(sira: o?.pariteler.map(\.sembol) ?? [], tahminler: tam, defterVar: dv, merdiven: M) == .cevrimdisi)

        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
