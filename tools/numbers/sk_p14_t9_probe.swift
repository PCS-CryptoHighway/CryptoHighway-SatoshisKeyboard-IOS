//
//  sk_p14_t9_probe.swift
//  I-P14a · P14 ÇÖZÜM + SÖZLEŞME sınavı (`sk_p14_gosterge_guard` G9) — `SKTrainModelleri.swift` + kesilen `SKHamJSON`
//  swiftc'e verilir ve GERÇEKTEN koşar. argv[1] = Server'ın gerçek `p14Onizlemesi` cevapları (`sk_p14_sozlesme_zod.ts
//  uret`), argv[2] = iOS'un kurduğu isteklerin yazılacağı dosya (aynı betiğin `sina` kipi Server Zod'undan geçirir).
//  Sınanan: önizleme dolu / gösterge yok (`nil`) / ETH OFFLINE (`canli` değeri `nil`) alan alan · istek kurucu
//  `SKTrainP14Istek` (sembol × tutar × adım × aralık × başlangıç ızgarası; gövdede SEÇİM, `gunler` yok).
//

import Foundation

@main
struct P14Probe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func main() {
        let arg = CommandLine.arguments
        guard arg.count >= 3, let veri = FileManager.default.contents(atPath: arg[1]),
              let kok = try? JSONSerialization.jsonObject(with: veri) as? [String: Any],
              let liste = kok["onizleme"] as? [[String: Any]] else {
            print("  ✕ fikstür okunamadı"); print("IDDIA 0 DUSEN 1"); exit(1)
        }
        var vaka: [String: SKTrainP14OnizlemeDTO] = [:]
        for o in liste {
            guard let ad = o["ad"] as? String, let y = o["yanit"],
                  let d = try? JSONSerialization.data(withJSONObject: y) else { continue }
            do { vaka[ad] = try JSONDecoder().decode(SKTrainP14OnizlemeDTO.self, from: d) } catch {
                iddia(false, "\(ad) çözülemedi: \(error)")
            }
        }
        iddia(vaka.count == 5, "beş Server cevabı çözüldü (\(vaka.count))")
        if let o = vaka["dolu-varsayilan"] {
            iddia(o.kalip == "zamana-yayma" && o.kip == "p14", "kalıp + kip ayırıcı")
            iddia(o.plan == o.varsayilan && o.plan.baslangic == "gentle", "varsayılan plan = CFG_* + ilk başlangıç")
            iddia(o.gosterge != nil && (0...100).contains(o.gosterge!.puan), "gösterge dolu, puan 0–100")
            iddia(["cheap", "mid", "exp"].contains(o.gosterge?.bolge ?? ""), "bölge ham değeri plan kümesinde")
            iddia((o.gosterge?.gun ?? 0) >= 60, "gün ≥ GOSTERGE_PENCERE min")
            iddia(o.secenekler.adimlar == [7, 14, 30, 60] && o.secenekler.baslangiclar == ["gentle", "catch"], "seçenekler sabitlerden")
            iddia(abs(o.duzUsd - 5000.0 / 30.0) < 1e-9, "düz adım tutarı sunucudan (nakit ÷ adım)")
            iddia(o.ucret.duz > 0 && o.ucret.duz < 5000 * 0.01, "S-P14-2b düz toplam ücreti sunucudan (`ucret.duz`)")
            iddia((o.canli["BTCUSDT"] ?? nil) != nil, "BTC canlı fiyatı var")
        } else { iddia(false, "dolu-varsayilan yok") }
        if let o = vaka["dolu-14-catch"] {
            iddia(o.plan.adim == 14 && o.plan.baslangic == "catch", "sorgudaki adım + başlangıç plana yansır")
        } else { iddia(false, "dolu-14-catch yok") }
        if let o = vaka["dolu-sol-1h"] {
            iddia(o.plan.sembol == "SOLUSDT" && o.plan.tutar == 10000 && o.plan.aralik == "1h", "sembol · tutar · aralık plana yansır")
        } else { iddia(false, "dolu-sol-1h yok") }
        if let o = vaka["gosterge-yok"] {
            iddia(o.gosterge == nil, "günler yok → gösterge nil (ara hâl 2)")
        } else { iddia(false, "gosterge-yok yok") }
        if let o = vaka["eth-offline"] {
            iddia(o.canli.keys.contains("ETHUSDT") && (o.canli["ETHUSDT"] ?? nil) == nil, "ETH anahtarı var, değeri nil (OFFLINE)")
        } else { iddia(false, "eth-offline yok") }

        // I-P14b-0 · kare 3/4 sözleşmesi: argv[3] = Server'ın gerçek P14 motoru (`sk_p14_sozlesme_zod.ts durum`) — görünür durum
        // (yarı yolda, canlı + canlısız) ve karne (bitişte). İki yol: doğrudan DTO + ürünün ham `SKHamJSON` yolu (`init?(_:)`).
        if arg.count >= 4, let dv = FileManager.default.contents(atPath: arg[3]),
           let dk = try? JSONSerialization.jsonObject(with: dv) as? [String: Any],
           let gl = dk["gorunur"] as? [[String: Any]], let kl = dk["karne"] as? [[String: Any]] {
            var gSay = 0, canlisizNil = 0, notlu = 0, voidKarne = 0, cumleli = 0, kayitli = 0, kayitsiz = 0, anli = 0, uretimKayitli = 0, kayittanKarne = 0
            for o in gl {
                guard let ad = o["ad"] as? String, let y = o["yanit"], let d = try? JSONSerialization.data(withJSONObject: y) else { continue }
                do {
                    let g = try JSONDecoder().decode(SKTrainP14GorunurDurumu.self, from: d)
                    let h = try JSONDecoder().decode(SKHamJSON.self, from: d)
                    iddia(SKTrainP14GorunurDurumu(h) == g, "\(ad) ham yol = doğrudan DTO")
                    if case .nesne(var o) = h {
                        o["kip"] = .metin("p06")
                        iddia(SKTrainP14GorunurDurumu(.nesne(o)) == nil, "\(ad) kip p06 iken P14 görünür durumu sayılmaz")
                    }
                    iddia(g.kip == "p14" && g.toplamAdim == g.plan.adim && g.adim <= g.toplamAdim, "\(ad) kip + adım sayaçları")
                    iddia(g.adimlar.allSatisfy { (0...100).contains($0.pay) }, "\(ad) defter payı YÜZDE (0–100)")
                    if g.canli == nil { canlisizNil += (g.planlar.flat.deger == nil && g.fark == nil && g.gosterge == nil) ? 1 : 0 }
                    notlu += g.adimlar.filter { $0.not != nil }.count
                    // X35 (KARAR 61): üç alan sunucudan birebir — satır `kayit` · `defterSayaci` · `cevrimdisiSatirMs`.
                    let yh = y as? [String: Any] ?? [:]
                    let ds = yh["defterSayaci"] as? [String: Any] ?? [:]
                    let ha = (yh["adimlar"] as? [[String: Any]] ?? []).map { $0["kayit"] as? Bool }
                    iddia(g.adimlar.map { Optional($0.kayit) } == ha && ha.allSatisfy { $0 != nil }, "\(ad) defter `kayit` bayrağı birebir")
                    iddia(g.defterSayaci.adim == ds["adim"] as? Int && g.defterSayaci.void == ds["void"] as? Int, "\(ad) defter sayacı birebir")
                    iddia(g.cevrimdisiSatirMs == yh["cevrimdisiSatirMs"] as? Int && (g.turBitisMs == nil) == (g.cevrimdisiSatirMs != nil),
                          "\(ad) OFFLINE anı birebir · yalnız süren turda")
                    kayitli += g.adimlar.filter(\.kayit).count
                    // X44: üretim biçimli kaynak (`gecmis-aggTrades:<a>`, Server `tp-sl-tur.ts › kaynakAdi`) çözülür ve `kayit` true gelir.
                    uretimKayitli += g.adimlar.filter { $0.kaynak.hasPrefix("gecmis-aggTrades:") && $0.kayit }.count
                    iddia(!g.adimlar.contains { $0.kaynak.hasPrefix("gecmis-aggTrades:") && !$0.kayit }, "\(ad) üretim biçimli satır kayıt sayılmalı")
                    kayitsiz += g.adimlar.filter { !$0.kayit }.count
                    anli += g.cevrimdisiSatirMs == nil ? 0 : 1
                    gSay += 1
                } catch { iddia(false, "\(ad) görünür durum çözülemedi: \(error)") }
            }
            iddia(gSay == gl.count && gSay >= 10, "görünür durum \(gSay)/\(gl.count) çözüldü")
            iddia(canlisizNil * 2 == gSay, "canlısız durumda değer · fark · gösterge nil (\(canlisizNil))")
            iddia(notlu > 0, "defterde notlu satır var (\(notlu))")
            iddia(kayitli > 0 && kayitsiz > 0 && anli > 0, "X35 kapsamı: kayıtlı \(kayitli) · kayıtsız \(kayitsiz) satır · OFFLINE anlı \(anli) durum")
            iddia(uretimKayitli > 0, "X44 kapsamı: üretim biçimli (`gecmis-aggTrades:`) kayıt satırı \(uretimKayitli)")
            for o in kl {
                guard let ad = o["ad"] as? String, let y = o["yanit"], let d = try? JSONSerialization.data(withJSONObject: y) else { continue }
                do {
                    let k = try JSONDecoder().decode(SKTrainP14KarnesiDTO.self, from: d)
                    let h = try JSONDecoder().decode(SKHamJSON.self, from: d)
                    iddia(SKTrainP14KarnesiDTO(h) == k, "\(ad) karne ham yol = doğrudan DTO")
                    if case .nesne(var o) = h, case .nesne(var pl)? = o["plan"] {
                        pl["kip"] = .metin("p06")
                        o["plan"] = .nesne(pl)
                        iddia(SKTrainP14KarnesiDTO(.nesne(o)) == nil, "\(ad) plan.kip p06 iken P14 karnesi sayılmaz")
                    }
                    iddia(k.plan.kip == "p14" && k.ucuzAdim + k.voidAdim <= k.plan.adimSayisi, "\(ad) karne sayaçları")
                    iddia(k.cumleSatirlari.count == k.cumle.count, "\(ad) cümle satırları çözüldü")
                    iddia(["flat", "paced"].contains(k.defterFarki.onde ?? "flat"), "\(ad) defterFarki.onde plan kümesinde")
                    voidKarne += k.voidAdim > 0 ? 1 : 0
                    if ad == "uretim-kayittan" { kayittanKarne = k.plan.kayittanAdim }
                    cumleli += k.cumle.isEmpty ? 0 : 1
                } catch { iddia(false, "\(ad) karne çözülemedi: \(error)") }
            }
            iddia(voidKarne > 0 && cumleli == kl.count && kl.count >= 5, "karne: VOID'li \(voidKarne) · cümleli \(cumleli)/\(kl.count)")
            iddia(kayittanKarne > 0, "X44 kapsamı: `uretim-kayittan` karnesinde kayıttan adım \(kayittanKarne)")
            iddia(SKTrainP14GorunurDurumu(.nesne(["kip": .metin("p06")])) == nil, "P06 görünür durumu P14 sayılmaz")
        } else if arg.count >= 4 {
            iddia(false, "kare 3/4 fikstürü okunamadı")
        }

        // İstek ızgarası — iOS'un TEK kurucusu.
        var sorgular: [[String: String]] = []
        var govdeler: [[String: Any]] = []
        for s in ["BTCUSDT", "ETHUSDT", "SOLUSDT"] {
            for (t, n) in [(1000, 7), (5000, 30), (10000, 60)] {
                for a in ["1m", "1h", "1d"] {
                    for b in ["gentle", "catch"] {
                        let p = SKTrainP14OnizlemeDTO.Plan(sembol: s, tutar: t, adim: n, aralik: a, baslangic: b)
                        let q = SKTrainP14Istek.onizlemeSorgusu(p)
                        iddia(q.map(\.ad) == ["sembol", "tutar", "adim", "aralik", "baslangic"], "sorgu sırası \(s) \(t) \(n) \(a) \(b)")
                        sorgular.append(Dictionary(uniqueKeysWithValues: q.map { ($0.ad, $0.deger) }))
                        for secim in ["flat", "paced"] {
                            let k = SKTrainP14Istek.turKarari(p, secim: secim)
                            govdeler.append(["kalip": "zamana-yayma", "karar": k.mapValues(duz)])
                        }
                    }
                }
            }
        }
        if let d = try? JSONSerialization.data(withJSONObject: ["sorgular": sorgular, "govdeler": govdeler]) {
            FileManager.default.createFile(atPath: arg[2], contents: d)
        }
        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }

    static func duz(_ h: SKHamJSON) -> Any {
        switch h {
        case .metin(let m): return m
        case .sayi(let s): return s == s.rounded() && abs(s) < 1e15 ? Int(s) as Any : s
        default: return NSNull()
        }
    }
}
