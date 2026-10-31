//
//  sk_543_t9_sefer_probe.swift
//  543-T9 · SEFER ÇÖZÜM sınavı (`sk_train_guard` T10 ek koşusu) — `SKTrainModelleri.swift`
//  + kesilen `SKHamJSON` ile swiftc'e verilir ve GERÇEKTEN koşar. Girdi: yerel API'nin
//  (Server 542 kodu) `GET /sk/train/sefer/:id` yanıtlarından alınmış fikstür
//  (`sk_543_t9_sefer_fikstur.json`, argv[1]). Her örnek `SKTrainSeferDTO` olarak çözülür;
//  `p05Olcer` / `p03Izleme` beklenen dolu/null hâliyle ve ilk satırın alanlarıyla karşılaştırılır.
//  Server-536 biçimi (iki anahtar hiç yok) da çözülmeli: opsiyonel ayna.
//

import Foundation

@main
struct T9SeferProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func main() throws {
        let yol = CommandLine.arguments.dropFirst().first ?? ""
        let kok = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: yol))) as? [String: Any] ?? [:]
        let ornekler = kok["ornekler"] as? [[String: Any]] ?? []
        iddia(ornekler.count >= 3, "fikstür ≥ 3 örnek (\(ornekler.count))")
        for o in ornekler {
            let ad = o["ad"] as? String ?? "?"
            guard let yanit = o["yanit"] else { iddia(false, "\(ad): yanıt yok"); continue }
            let veri = try JSONSerialization.data(withJSONObject: yanit)
            let dto: SKTrainSeferDTO
            do { dto = try JSONDecoder().decode(SKTrainSeferDTO.self, from: veri) } catch {
                iddia(false, "\(ad): çözülmedi — \(error)"); continue
            }
            iddia(true, "\(ad): SKTrainSeferDTO çözüldü (\(dto.dersId) · \(dto.durum.rawValue))")
            let ham = yanit as? [String: Any] ?? [:]
            // Açık tipli opsiyonel ara değişken: alan zorunluya dönerse (mutasyon M7) probe yine DERLENİR ve null/anahtarsız
            // yanıt ÇÖZÜMDE düşer — sınanan davranış çözümdür, derleme hatası değil (Fable D3).
            let p05: [SKTrainP05OlcerSatiri]? = dto.p05Olcer
            let p03: [SKTrainP03IzlemeSatiri]? = dto.p03Izleme
            for (anahtar, swiftSayi) in [("p05Olcer", p05?.count), ("p03Izleme", p03?.count)] {
                let hamSayi = (ham[anahtar] as? [Any])?.count
                iddia(hamSayi == swiftSayi, "\(ad): \(anahtar) satır sayısı ham \(hamSayi.map(String.init) ?? "nil") = Swift \(swiftSayi.map(String.init) ?? "nil")")
            }
            if let s = p05?.first, let h = (ham["p05Olcer"] as? [[String: Any]])?.first {
                iddia(s.sembol == h["sembol"] as? String && s.hareketAtr == (h["hareketAtr"] as? NSNumber)?.doubleValue
                      && s.oran == (h["oran"] as? NSNumber)?.doubleValue && s.yon.rawValue == h["yon"] as? String
                      && s.esikteMi == h["esikteMi"] as? Bool && s.ust == h["ust"] as? Bool,
                      "\(ad): p05Olcer[0] alan alan ham ile aynı (\(s.sembol))")
            }
            if let s = p03?.first, let h = (ham["p03Izleme"] as? [[String: Any]])?.first {
                let yu = h["yukariUzaklik"] as? [String: Any], au = h["asagiUzaklik"] as? [String: Any]
                iddia(s.sembol == h["sembol"] as? String && s.ust == (h["ust"] as? NSNumber)?.doubleValue
                      && s.alt == (h["alt"] as? NSNumber)?.doubleValue && s.fiyat == (h["fiyat"] as? NSNumber)?.doubleValue
                      && s.yukariUzaklik.yuzde == (yu?["yuzde"] as? NSNumber)?.doubleValue
                      && s.asagiUzaklik.fiyat == (au?["fiyat"] as? NSNumber)?.doubleValue
                      && s.hal.rawValue == h["hal"] as? String && s.disariYon == (h["disariYon"] as? NSNumber)?.intValue
                      && s.puanlanan == (h["puanlanan"] as? NSNumber)?.intValue && s.puanMumu == (h["puanMumu"] as? NSNumber)?.intValue
                      && s.olayMumuMs == (h["olayMumuMs"] as? NSNumber)?.intValue,
                      "\(ad): p03Izleme[0] alan alan ham ile aynı (\(s.sembol) · \(s.hal.rawValue))")
            }
        }
        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
