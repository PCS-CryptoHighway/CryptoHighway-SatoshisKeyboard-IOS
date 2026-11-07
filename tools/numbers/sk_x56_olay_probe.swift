//
//  sk_x56_olay_probe.swift — X56 olay probu (nöbet değil; `sk_x56_olay_guard` derler ve koşar)
//
//  Girdi argv[1]: `sk_x56_olay_uret.ts` çıktısı (Server'ın X15 açık turu + Server `tpSlKapanisCumlesi` cümleleri, hepsi Server
//  `TpSlGorunurDurumSemasi`ndan geçmiş). Sınanan: `SKTrainTurDTO` → `SKTrainTpSlGorunurDurumu.olay` Server cümlesini birebir
//  taşır (anahtar · katalog anahtarı · sıralı değerler) · açık turda ve P05'te `nil` · `SKTpSlOlay.tazeOlay` KARAR 143 kuralı
//  (ilk okuma sessiz · yalnız yeni kapanan · aynı olay iki kez değil · son tur) · tost kimliği. Son satır `IDDIA n DUSEN m`.
//

import Foundation

@main
struct X56OlayProbu {
    static var iddia = 0
    static var dusen = 0

    static func sina(_ kosul: Bool, _ ad: String) {
        iddia += 1
        if !kosul { dusen += 1; print("  ✕ \(ad)") }
    }

    static func turCoz(_ o: Any) -> SKTrainTurDTO? {
        guard let d = try? JSONSerialization.data(withJSONObject: o) else { return nil }
        return try? JSONDecoder().decode(SKTrainTurDTO.self, from: d)
    }

    static func main() {
        guard let veri = FileManager.default.contents(atPath: CommandLine.arguments[1]),
              let kok = try? JSONSerialization.jsonObject(with: veri) as? [String: Any],
              let acikHam = kok["acik"], let vakalar = kok["vakalar"] as? [[String: Any]] else {
            print("girdi okunamadı"); print("IDDIA 0 DUSEN 1"); exit(1)
        }
        guard let acik = turCoz(acikHam) else { print("açık tur çözülmedi"); print("IDDIA 0 DUSEN 1"); exit(1) }
        sina(acik.kalip == .tpSlTur, "açık tur kalıbı tp-sl-tur")
        sina(SKTrainTpSlGorunurDurumu(acik.gorunurDurum) != nil, "açık tur görünür durumu çözülür (olay alanı eklenince bozulmadı)")
        sina(SKTrainTpSlGorunurDurumu(acik.gorunurDurum)?.olay == nil, "açık tur: olay null → nil")

        var kapananlar: [String: SKTrainTurDTO] = [:]
        for v in vakalar {
            guard let ad = v["ad"] as? String, let t = v["tur"].flatMap(turCoz) else { sina(false, "vaka çözülmedi"); continue }
            kapananlar[ad] = t
            let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum)
            sina(g != nil, "\(ad): görünür durum çözülür")
            guard let b = v["beklenen"] as? [String: Any] else {
                sina(g?.olay == nil, "\(ad): Server cümlesi null → olay nil")
                continue
            }
            let anahtar = b["anahtar"] as? String ?? ""
            let degerler = b["degerler"] as? [String: [String: Any]] ?? [:]
            sina(g?.olay?.anahtar == anahtar, "\(ad): anahtar birebir (\(anahtar))")
            sina(g?.olay?.katalogAnahtari == "sk.train." + anahtar.dropFirst("train:".count),
                 "\(ad): katalog anahtarı sk.train.* (ayna)")
            let sirali = g?.olay?.siraliDegerler
            sina(sirali?.count == degerler.count, "\(ad): sıralı değer sayısı \(degerler.count)")
            for i in 0..<degerler.count {
                let ham = degerler["p\(i + 1)"]
                let d = sirali.flatMap { i < $0.count ? $0[i] : nil }
                sina(d?.tur == ham?["tur"] as? String, "\(ad): p\(i + 1) türü")
                sina(d?.deger.sayi == (ham?["deger"] as? NSNumber)?.doubleValue, "\(ad): p\(i + 1) değeri birebir")
                sina(d?.ondalik == (ham?["ondalik"] as? NSNumber)?.intValue, "\(ad): p\(i + 1) ondalığı")
            }
        }

        // ── KARAR 143 · taze olay (P04 emsali) ──
        guard let tp = kapananlar["p01-tp"], let sl = kapananlar["p01-sl"], let p05 = kapananlar["p05-sl"] else {
            sina(false, "taze olay vakaları eksik"); print("IDDIA \(iddia) DUSEN \(dusen)"); exit(1)
        }
        let acikIz = SKTpSlOlay.Iz(turId: tp.id, olay: nil)
        let tpIz = SKTpSlOlay.izler([tp])
        sina(tpIz.count == 1 && tpIz.first?.olay != nil, "izler: kapanan turun olayı izde")
        sina(SKTpSlOlay.tazeOlay(eski: nil, yeni: tpIz) == nil, "ilk okuma / arka plandan dönüş: tost yok")
        sina(SKTpSlOlay.tazeOlay(eski: [acikIz], yeni: tpIz)?.turId == tp.id, "açık → kapandı: taze olay")
        sina(SKTpSlOlay.tazeOlay(eski: [], yeni: tpIz)?.turId == tp.id, "önceki izde olmayan tur kapalı geldi: taze olay")
        sina(SKTpSlOlay.tazeOlay(eski: tpIz, yeni: tpIz) == nil, "aynı olay ikinci okumada tost değil")
        let ikiIz = SKTpSlOlay.izler([tp, sl])
        sina(SKTpSlOlay.tazeOlay(eski: tpIz + [SKTpSlOlay.Iz(turId: sl.id, olay: nil)], yeni: ikiIz)?.turId == sl.id,
             "eski tur zaten söylendi, yeni kapanan söylenir")
        sina(SKTpSlOlay.tazeOlay(eski: [acikIz, SKTpSlOlay.Iz(turId: sl.id, olay: nil)], yeni: ikiIz)?.turId == sl.id,
             "iki tur aynı okumada kapandı: SON tur (tek tost)")
        let p05Iz = SKTpSlOlay.izler([p05])
        sina(SKTpSlOlay.tazeOlay(eski: [SKTpSlOlay.Iz(turId: p05.id, olay: nil)], yeni: p05Iz) == nil, "P05: olay nil → tost yok")
        sina(SKTpSlOlay.izler([acik]).first?.olay == nil, "açık tur izi olaysız")
        // Kalıp süzgeci: aynı tur başka kalıpla (P04 `bolge`) gelirse iz dışı — tp-sl görünür durumu başka kalıpta okunmaz.
        if var bolgeHam = vakalar.first?["tur"] as? [String: Any] {
            bolgeHam["kalip"] = "bolge"
            let b = turCoz(bolgeHam)
            sina(b?.kalip == .bolge, "bolge kalıplı tur çözülür")
            sina(b.map { SKTpSlOlay.izler([$0]).isEmpty } == true, "izler yalnız tp-sl-tur turlarını alır")
            sina(b.map { SKTpSlOlay.izler([tp, $0]).map(\.turId) } == [tp.id], "karışık seferde yalnız tp-sl izi")
        } else {
            sina(false, "kalıp süzgeci vakası kurulamadı")
        }
        sina(SKTpSlOlay.tostKimligi(tpIz[0]) != SKTpSlOlay.tostKimligi(SKTpSlOlay.izler([sl])[0]), "tost kimliği tur + anahtar")
        sina(SKTpSlOlay.tostKimligi(tpIz[0]).hasSuffix("train:p01.olay.tpVurdu"), "tost kimliği anahtarı taşır")
        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
