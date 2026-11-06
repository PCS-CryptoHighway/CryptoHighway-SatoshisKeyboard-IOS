//
//  sk_p09_okuma_probe.swift
//  I-P09a · P09 saf kurallar sınavı (`sk_p09_okuma_guard` S koşusu) — `SKTrainModelleri.swift` + kesilen `SKHamJSON`
//  + `SKP09Parcalari.swift`'in `P09-SAF:BAS … P09-SAF:SON` bloğu swiftc'e verilir ve KOŞAR. Girdi `sk_p09_t9_fikstur.json`
//  (Server S-P09-1 Zod'undan geçen örnekler): bant · kilit gövdesi · sebep · liste · odak · olay farkı · ses · tazeleme.
//

import Foundation

@main
struct P09OkumaProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func ham(_ x: Any) throws -> SKHamJSON {
        try JSONDecoder().decode(SKHamJSON.self, from: JSONSerialization.data(withJSONObject: x))
    }

    static func main() throws {
        let yol = CommandLine.arguments.dropFirst().first ?? ""
        let kok = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: yol))) as? [String: Any] ?? [:]
        let oniz = (kok["onizleme"] as? [[String: Any]] ?? []).reduce(into: [String: SKTrainRejimOnizlemeDTO]()) { d, o in
            if let y = o["yanit"], let v = try? JSONDecoder().decode(SKTrainRejimOnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: y)) {
                d[o["ad"] as? String ?? "?"] = v
            }
        }
        let gd = (kok["gorunurDurum"] as? [[String: Any]] ?? []).reduce(into: [String: SKTrainRejimGorunurDurumu]()) { d, o in
            if let y = o["yanit"], case .nesne(let n)? = try? ham(y), let v = SKTrainRejimGorunurDurumu(n) { d[o["ad"] as? String ?? "?"] = v }
        }
        guard let hazir = oniz["hazir"], let space = oniz["space"], let hd = oniz["hazirDegil"], let off = oniz["offline"],
              let uc = gd["uc"] else {
            iddia(false, "fikstür örnekleri çözülmedi"); print("IDDIA \(iddiaSayisi) DUSEN \(dusen)"); exit(1)
        }
        let zs = uc.okumalar

        // Kilit gövdesi: görülen kutunun son mumu (S7); kapı kapalıyken gövde yok.
        let g = SKP09Saf.kilitGovdesi(.TREND, hazir)
        iddia(g?["rejim"] == .metin("TREND") && g?["kutuSonMumMs"]?.sayi == hazir.kutu?.sonMumMs && g?.count == 2,
              "kilit gövdesi {rejim, kutuSonMumMs = önizlemenin sonMumMs}")
        iddia(SKP09Saf.kilitGovdesi(.YATAY, space) == nil && SKP09Saf.kilitGovdesi(.YATAY, nil) == nil, "kapı kapalı / önizleme yok → gövde yok")
        iddia(SKP09Saf.kilitGovdesi(.TREND, off) == nil && SKP09Saf.kilitGovdesi(.TREND, hd) == nil, "OFFLINE / kutu hazır değil → gövde yok")

        // Sebep (ara hâl 2).
        iddia(SKP09Saf.sebep(hazir, okunamadi: false) == nil, "kapı açık → sebep yok")
        iddia(SKP09Saf.sebep(space, okunamadi: false) == .kapi(.SPACE, kalanMum: 3, sonrakiKilitMs: space.sonrakiKilitMs),
              "SPACE: sunucunun kalan mumu + sonraki kilit anı")
        iddia(SKP09Saf.sebep(hd, okunamadi: false) == .kapi(.HAZIR_DEGIL, kalanMum: nil, sonrakiKilitMs: nil), "HAZIR_DEGIL")
        iddia(SKP09Saf.sebep(off, okunamadi: false) == .kapi(.OFFLINE, kalanMum: nil, sonrakiKilitMs: nil), "OFFLINE önizleme")
        iddia(SKP09Saf.sebep(nil, okunamadi: true) == .kapi(.OFFLINE, kalanMum: nil, sonrakiKilitMs: nil)
              && SKP09Saf.sebep(nil, okunamadi: false) == .bekliyor, "önizleme okunamadı → OFFLINE · ilk yükleme → bekliyor")

        // Bantlar: taslak yalnız çevrimiçi + kutu varken; başlangıç sunucunun bar zamanı (ms → sn), aralığa göre.
        let b15 = SKP09Saf.bantlar(onizleme: hazir, okumalar: zs, aralik: "15m", cevrimdisi: false)
        let b1h = SKP09Saf.bantlar(onizleme: hazir, okumalar: zs, aralik: "1h", cevrimdisi: false)
        let t = b15.first { $0.taslak }
        iddia(t?.ust == hazir.kutu?.ust && t?.alt == hazir.kutu?.alt && t?.baslangicSn == hazir.kutu.map { $0.baslangic.dk15 / 1_000 },
              "taslak bant = önizleme kutusu, 15M bar zamanı")
        iddia(b1h.first { $0.taslak }?.baslangicSn == hazir.kutu.map { $0.baslangic.sa1 / 1_000 }, "1SA bar zamanı sunucunun `1h`'si (bölme yok)")
        iddia(b15.filter { !$0.taslak }.count == zs.filter(SKP09Saf.suruyor).count, "kilitli bant yalnız süren okumada")
        iddia(SKP09Saf.bantlar(onizleme: hazir, okumalar: zs, aralik: "15m", cevrimdisi: true).allSatisfy { !$0.taslak }
              && SKP09Saf.bantlar(onizleme: hd, okumalar: [], aralik: "15m", cevrimdisi: false).isEmpty, "OFFLINE / kutu yok → taslak yok")

        // Liste + odak.
        let l = SKP09Saf.liste(zs)
        iddia(l.first.map(SKP09Saf.suruyor) == true && l.count <= 3, "liste: süren önce, en çok 3")
        iddia(SKP09Saf.odak(zs)?.st == .run, "odak: süren okuma")
        iddia(SKP09Saf.odak(zs.filter { !SKP09Saf.suruyor($0) })?.id == zs.filter { !SKP09Saf.suruyor($0) }.max { ($0.resT ?? 0) < ($1.resT ?? 0) }?.id,
              "odak: süren yoksa en son sonuçlanan")

        // Doğru/yanlış sunucunun olay anahtarından; KARARSIZ / VOID nil.
        iddia(zs.filter { $0.st == .mixed || $0.st == .void }.allSatisfy { SKP09Saf.dogru($0) == nil }, "KARARSIZ / VOID puansız (nil)")

        // Olay farkı: açılışta yok; run → sonuç yalnız bir kez.
        iddia(SKP09Saf.yeniSonuclar(eski: nil, yeni: zs).isEmpty, "açılışta eski olay çalmaz")
        let eski = Dictionary(uniqueKeysWithValues: zs.map { ($0.id, SKTrainRejimDurumu.run) })
        let yeniler = SKP09Saf.yeniSonuclar(eski: eski, yeni: zs)
        iddia(yeniler.count == zs.filter { !SKP09Saf.suruyor($0) }.count && SKP09Saf.yeniSonuclar(eski: SKP09Saf.iz(zs), yeni: zs).isEmpty,
              "run → sonuç geçişi bir kez; ikinci okumada tekrar yok")
        iddia(yeniler.allSatisfy { SKP09Saf.ses($0) == .soluk }, "KARARSIZ / VOID sesi dismiss")

        // Tazeleme: sunucunun anına, ≥ 1 sn; DEBUG gecikme eklenir.
        iddia(SKP09Saf.tazelemeBeklemesi(sonrakiKapanisMs: 10_000, simdiMs: 4_000, gecikmeSn: 0) == 6
              && SKP09Saf.tazelemeBeklemesi(sonrakiKapanisMs: 1_000, simdiMs: 4_000, gecikmeSn: 0) == 1
              && SKP09Saf.tazelemeBeklemesi(sonrakiKapanisMs: 10_000, simdiMs: 4_000, gecikmeSn: 35) == 41, "tazeleme beklemesi")

        // P10 KUYRUK K8 (P09 + P10 önizlemesi tek kaynak): 429 sınır · öteki 4xx ret · 5xx sunucu.
        iddia(SKP09Saf.sunucuHatasi(durum: 429) == .sinirli, "429 → sinirli")
        iddia([400, 403, 404, 409, 422, 499].allSatisfy { SKP09Saf.sunucuHatasi(durum: $0) == .istekReddi }, "öteki 4xx → istekReddi (internal değil)")
        iddia([500, 502, 503, 599].allSatisfy { SKP09Saf.sunucuHatasi(durum: $0) == .sunucu } && SKP09Saf.sunucuHatasi(durum: 399) == .sunucu,
              "5xx (ve 4xx dışı) → sunucu")
        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
