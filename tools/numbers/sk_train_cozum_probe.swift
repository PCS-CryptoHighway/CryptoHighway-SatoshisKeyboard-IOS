//
//  sk_train_cozum_probe.swift
//  TRAIN DTO ÇÖZÜM sınavı (`sk_train_guard` T10, TI-Y 2026-10-08) —
//  `SKTrainModelleri.swift` + kaynaktan KESİLEN `SKHamJSON` ile birlikte
//  swiftc'e verilip GERÇEKTEN koşturulur. Derlenmeyen kanıt kanıt değildir.
//
//  Server `sinyal.service.ts` › `AcikSinyalDtoSemasi` (S-train-etiket e77dfac5):
//  ders sabitleri okunamazsa `risk` ve `olcum.gereken` null; `kisiselSure`
//  5 ölçümden önce null. Null'lu cevap çözülemezse P02 kartı OFFLINE değil
//  `.decoding` düşer — oyuncu sinyali hiç göremez. Null gelince alan `nil`
//  kalır; uydurma 0 yok (KARAR 52).
//

import Foundation

@main
struct TrainCozumProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static let tur = """
    {"id":"t1","sira":1,"kalip":"sinyal-seferi","durum":"BEKLIYOR","sembol":"BTCUSDT","aralik":"15m",
     "acilisMumMs":null,"kapanisMumMs":null,"karar":{"yon":"LONG"},"sonuc":null,"netP1x":null,"ucretP1x":0,
     "oyuncuKarari":false,"kararAni":null,"kapatan":null,"sinyalId":"s1","olusturuldu":"2026-10-08T07:00:00.000Z",
     "kapandi":null,"dolumlar":[],"gorunurDurum":null}
    """
    static let sinyal = """
    {"id":"s1","dersId":"P02","sembol":"BTCUSDT","aralik":"15m","mumMs":1791529200000,"yon":"LONG",
     "pencereBitis":"2026-10-08T07:15:00.000Z","kural":{"kural":"kirilim","n":20,"atrN":14,"kanalTepe":64000.5,
     "kanalDip":62000,"seviye":64000.5,"kapanis":64100,"atr":310.2},"olusturuldu":"2026-10-08T07:00:01.000Z"}
    """

    static func acik(risk: String, gereken: String, kisiselSure: String) -> String {
        """
        [{"tur":\(tur),"sinyal":\(sinyal),"kisiselBitis":"2026-10-08T07:15:00.000Z","kalanMs":540000,
          "kesme":"close","bakiyeP1x":1000000,"canli":null,"onizleme":null,"risk":\(risk),
          "kesmeSecenekleri":[],"olcum":{"n":3,"gereken":\(gereken)},"kisiselSure":\(kisiselSure)}]
        """
    }

    static func coz<T: Decodable>(_ tip: T.Type, _ json: String) -> (T?, String) {
        do { return (try JSONDecoder().decode(tip, from: Data(json.utf8)), "") }
        catch { return (nil, "\(error)") }
    }

    static func main() {
        // ── Null'lu cevap (ders sabitleri okunamadı, < 5 ölçüm) ──
        let (bos, h1) = coz([SKTrainAcikSinyalDTO].self, acik(risk: "null", gereken: "null", kisiselSure: "null"))
        iddia(bos != nil, "null'lu /sinyaller çözülür" + (h1.isEmpty ? "" : " — \(h1.prefix(160))"))
        if let t = bos?.first {
            iddia(t.risk == nil, "risk null → nil (uydurma 0 yok)")
            iddia(t.olcum.gereken == nil, "olcum.gereken null → nil")
            iddia(t.olcum.n == 3, "olcum.n gerçek sayı kalır")
            iddia(t.kisiselSure == nil, "kisiselSure null → nil")
        }

        // ── Dolu cevap (sayılar birebir; istemci hesap yapmaz) ──
        let dolu = acik(risk: #"{"min":0.5,"max":3,"adim":0.5,"cipler":[1,2,3],"son":2}"#,
                        gereken: "5", kisiselSure: #"{"olcum":7,"ortalamaMs":41000,"medyanMs":38500}"#)
        let (d, h2) = coz([SKTrainAcikSinyalDTO].self, dolu)
        iddia(d != nil, "dolu /sinyaller çözülür" + (h2.isEmpty ? "" : " — \(h2.prefix(160))"))
        if let t = d?.first {
            iddia(t.risk?.son == 2 && t.risk?.cipler == [1, 2, 3], "risk dolu: son 2 · çipler 1/2/3")
            iddia(t.olcum.gereken == 5, "olcum.gereken 5")
            iddia(t.kisiselSure?.olcum == 7, "kisiselSure.olcum 7")
            iddia(t.kisiselSure?.ortalamaMs == 41000 && t.kisiselSure?.medyanMs == 38500, "kisiselSure ort/medyan birebir")
            iddia(t.sinyal.kural["kanalTepe"]?.sayi == 64000.5 && t.sinyal.kural["atrN"]?.sayi == 14, "kural girdileri okunur")
        }

        // ── Aynı tip iki uçta (`KisiselSureDtoSemasi` Server'da tek) ──
        let (il, h3) = coz(SKTrainIlerlemeDTO.self,
                           #"{"seferler":[],"dersler":[],"kisiselSure":{"olcum":5,"ortalamaMs":1,"medyanMs":2}}"#)
        iddia(il?.kisiselSure?.olcum == 5, "/ilerleme kisiselSure çözülür" + (h3.isEmpty ? "" : " — \(h3.prefix(160))"))
        let (il0, h4) = coz(SKTrainIlerlemeDTO.self, #"{"seferler":[],"dersler":[],"kisiselSure":null}"#)
        iddia(il0 != nil && il0?.kisiselSure == nil, "/ilerleme kisiselSure null → nil" + (h4.isEmpty ? "" : " — \(h4.prefix(160))"))

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
