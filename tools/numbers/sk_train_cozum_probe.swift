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

        // ── Blok 528 · P01 önizleme: canlı/ATR yok → plan/secenekler nil (OFFLINE satırı) ──
        let kay = #""kaydirici":{"min":0.5,"max":3,"adim":0.25,"varsayilan":1.5}"#
        let (o0, h5) = coz(SKTrainP01OnizlemeDTO.self,
                           #"{"ders":"P01","sembol":"BTCUSDT","tpAtr":1.5,"slAtr":1.5,"# + kay
                           + #","canli":null,"atr":null,"plan":null,"secenekler":null}"#)
        iddia(o0 != nil && o0?.canli == nil && o0?.plan == nil && o0?.secenekler == nil,
              "P01 önizleme null'lu çözülür → nil" + (h5.isEmpty ? "" : " — \(h5.prefix(160))"))
        let (o1, h6) = coz(SKTrainP01OnizlemeDTO.self,
                           #"{"ders":"P01","sembol":"BTCUSDT","tpAtr":2,"slAtr":1,"# + kay
                           + #","canli":{"fiyat":64000.5,"zaman":"2026-10-27T10:00:00.000Z"},"#
                           + #""atr":{"deger":120.25,"aralik":"15m","mumSayisi":14,"sonMumMs":1798000000000},"#
                           + #""plan":{"giris":64000.5,"tp":64241,"sl":63880.25,"adet":0.0123,"hedefNetP1x":250,"stopNetP1x":-160,"rrBrut":2,"rrNet":1.56},"#
                           + #""secenekler":{"tp":[{"kat":2,"fiyat":64241}],"sl":[{"kat":1,"fiyat":63880.25}]}}"#)
        iddia(o1?.secenekler?.tp.first?.fiyat == 64241 && o1?.plan?.stopNetP1x == -160 && o1?.atr?.mumSayisi == 14,
              "P01 önizleme dolu birebir" + (h6.isEmpty ? "" : " — \(h6.prefix(160))"))
        // ── Blok 528 · tp-sl-tur gorunurDurum (ham ağaçtan) ──
        let (g, h7) = coz([String: SKHamJSON].self,
                          #"{"ders":"P05","faz":"isaret","sembol":"ETHUSDT","yon":"SHORT","atr":12.5,"giris":null,"girisMs":null,"#
                          + #""tp":null,"sl":null,"bitisMs":null,"pencereBitisMs":1798000900000,"baslangic":2510.5}"#)
        let gd = SKTrainTpSlGorunurDurumu(g)
        iddia(gd?.yon == .short && gd?.tp == nil && gd?.pencereBitisMs == 1798000900000 && gd?.baslangic == 2510.5,
              "gorunurDurum isaret: tp nil · pencere · başlangıç birebir" + (h7.isEmpty ? "" : " — \(h7.prefix(160))"))
        iddia(SKTrainTpSlGorunurDurumu(["ders": .metin("P01")]) == nil, "gorunurDurum eksik şekil → nil (çizgi yok)")

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
