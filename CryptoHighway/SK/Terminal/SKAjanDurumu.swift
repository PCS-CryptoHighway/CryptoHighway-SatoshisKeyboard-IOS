//
//  SKAjanDurumu.swift
//  CryptoHighway · Satoshi's Keyboard · SK·AI sohbet durumu + söz metni (M1-D I-d)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ajanın mesaj akışı (Fun paneli, Signal › SK·AI kökü ve Ranked sheet'i
//  AYNI akışı görür — tek `ortak`), okunmamış sayısı, sorulan komutun
//  eyleme çevrilmesi. Çekirdek saf (`SKAjan`); burası bağlamı toplar
//  (kaldıraç, piyasa, bakiye, pozisyon) ve eylemi `SKTerminalDurumu`na
//  yazar. Ajan basmaz: `kapat` yalnız CLOSE tuşunu KURAR (`kapatKurulu`).
//
//  ═══ SÖZ → METİN (EN/TR) ══════════════════════════════════════════════════
//  `SKAjanSozMetni.metin(_:)` her `SKAjanSoz`u `sk.ajan.*` anahtarıyla
//  okur. Prototipin cümleleri korunur; ürün dili: Play → Fun, Craft →
//  Ranked, "Jupiter Perps" → in-game perps akışı (plan §0.3 canlı dil).
//
//  ═══ HENÜZ YOK (not §9 D2) ════════════════════════════════════════════════
//  watch · condition · gerçek takas → sunucu bildirimi / cüzdan (M3):
//  ajan cümlesi yerine tek satır "Opens with SK·AI alerts · not yet".
//  Okuma (`brief`): fiyat + 5 dk hareket YEREL tik penceresinden; derin
//  okuma (momentum, oynaklık, seviyeler) mum verisi ister → "not yet".
//

import Foundation
import Observation

/// Bir satır sohbet.
struct SKAjanMesaj: Identifiable, Equatable {
    enum Kimden: Equatable { case sen, ajan }
    enum Tur: Equatable { case normal, uyari }
    let id = UUID()
    let kimden: Kimden
    let tur: Tur
    let metin: String
    var oneri: SKYol? = nil
}

@MainActor
@Observable
final class SKAjanDurumu {
    static let ortak = SKAjanDurumu()

    private(set) var mesajlar: [SKAjanMesaj] = []
    private(set) var okunmamis = 0
    /// Yalnız gösterim: çipler görünür kalır (D2); sunucu bildirimi yok.
    private(set) var izlenen: [String] = []
    private(set) var kosulSayisi = 0

    private init() {}

    /// Ekran ilk açıldığında (prototip `greeting`), bir kez.
    func selamla(kademe: SKKademe?) {
        guard mesajlar.isEmpty else { return }
        let k = SKAjan.kapsam(kademe)
        ajanDer(AppLocale.t("sk.ajan.selamlama", SKKlavyeMerdiveni.kademeAdi(kademe ?? .standard),
                            Self.izlemeKapasitesiMetni(k.izleme), Self.kosulSayisiMetni(k.kosul)))
    }

    func okundu() { okunmamis = 0 }

    /// Ajanın kendi sözü (alert / bilgi).
    func ajanDer(_ metin: String, tur: SKAjanMesaj.Tur = .normal, oneri: SKYol? = nil) {
        mesajlar.append(SKAjanMesaj(kimden: .ajan, tur: tur, metin: metin, oneri: oneri))
        okunmamis += 1
        if mesajlar.count > 200 { mesajlar.removeFirst(mesajlar.count - 200) }
    }

    /// Oyuncunun sorusu → çekirdek → eylem. Dönüş: yüzeyin yürüteceği yol (varsa).
    @discardableResult
    func sor(_ girdi: String, mod: SKMod, bakiye: (usd: Double, gold: Double?, h2o: Double?)?) -> SKYol? {
        let temiz = girdi.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !temiz.isEmpty else { return nil }
        mesajlar.append(SKAjanMesaj(kimden: .sen, tur: .normal, metin: temiz))
        let d = SKTerminalDurumu.ortak
        let b = SKAjanBaglam(kaldirac: d.kaldirac, klavyeAdi: nil, kademe: SKAjan.kademe(kaldirac: d.kaldirac),
                             mod: mod, sembol: d.sembol, fiyatlar: Self.fiyatlar(),
                             bakiye: bakiye, pozisyonlar: Self.pozisyonlar(), izlenen: izlenen,
                             kosulSayisi: kosulSayisi, denemeKlavyesi: false)
        let c = SKAjan.komut(temiz, b)
        return uygula(c, mod: mod)
    }

    private func uygula(_ c: SKAjanCevap, mod: SKMod) -> SKYol? {
        let d = SKTerminalDurumu.ortak
        switch c.eylem {
        case .onDoldur(let sembol, let yon, let marj):
            if let sembol { d.sembol = sembol }
            if let marj, marj > 0 { d.marjMetni = SKTerminalDurumu.girdiMetni(marj, dil: AppLocale.paraDili) }
            d.onerilenYon = yon
        case .tetikler(let tp, let sl, let trail):
            if let tp { d.tpMetni = SKTerminalDurumu.girdiMetni(tp, dil: AppLocale.paraDili) }
            if let sl { d.slMetni = SKTerminalDurumu.girdiMetni(sl, dil: AppLocale.paraDili) }
            if let trail { d.trailMetni = SKTerminalDurumu.girdiMetni(trail, dil: AppLocale.paraDili) }
        case .kapat:
            d.kapatKur()
        case .mod(let hedef):
            SKKabukDurumu.ortak.sec(.terminal, hedef.rawValue)
        case .git(let rota):
            guard let yol = Self.yol(rota) else {
                ajanDer(AppLocale.t("sk.ajan.henuzEkran"))
                return nil
            }
            ajanDer(SKAjanSozMetni.metin(c.soz))
            return yol
        case .izle, .izlemeyiBirak, .kosul, .kosullariTemizle, .gercekTakas:
            // D2: sunucu bildirimi / cüzdan yok — tek satır, sayı yok.
            ajanDer(AppLocale.t("sk.ajan.henuz"))
            return nil
        case .okuma(let sembol):
            ajanDer(okuma(sembol: sembol, kademe: SKAjan.kademe(kaldirac: d.kaldirac), kaldirac: d.kaldirac))
            return nil
        case nil:
            break
        }
        ajanDer(SKAjanSozMetni.metin(c.soz), oneri: c.oneri.flatMap(Self.yol))
        return nil
    }

    // ── Okuma (yerel) ─────────────────────────────────────────────────────

    /// "BTC $81,100.00 · 5 min +0.12%. Leaning up." + derin okuma satırı + kapanış.
    private func okuma(sembol: String, kademe: SKKademe?, kaldirac: Double?) -> String {
        let saat = SKTerminalBeslemeSaati.ortak
        guard let fiyat = Self.fiyatlar()[sembol] else {
            return AppLocale.t("sk.ajan.okumaYok", sembol)
        }
        var satirlar: [String] = []
        if let pct = saat.hareketPct(sembol) {
            let egilim = abs(pct) < 0.25 ? AppLocale.t("sk.ajan.egilim.yatay")
                : pct > 0 ? AppLocale.t("sk.ajan.egilim.yukari") : AppLocale.t("sk.ajan.egilim.asagi")
            satirlar.append(AppLocale.t("sk.ajan.okuma", sembol, SKSanalDolar.fiyat(fiyat), SKSanalDolar.yuzde(pct), egilim))
        } else {
            satirlar.append(AppLocale.t("sk.ajan.okumaKisa", sembol, SKSanalDolar.fiyat(fiyat)))
        }
        if SKAjan.kapsam(kademe).derin {
            satirlar.append(AppLocale.t("sk.ajan.derinHenuz"))
            if let k = kaldirac, k > 0 {
                satirlar.append(AppLocale.t("sk.ajan.likMesafesi", SKKlavyeMerdiveni.kaldiracYazisi(k),
                                            String(format: "%.1f", max(0, 100 / k - 0.2)), String(format: "%.1f", k)))
            }
        } else {
            satirlar.append(AppLocale.t("sk.ajan.derinAncient"))
        }
        satirlar.append(AppLocale.t("sk.ajan.okumaKapanis"))
        return satirlar.joined(separator: "\n")
    }

    // ── Bağlam toplayıcılar ───────────────────────────────────────────────

    private static func fiyatlar() -> [String: Double] {
        var f: [String: Double] = [:]
        for s in SKPazarListesi.semboller {
            if let t = PriceStore.shared.tickers[s] ?? PriceStore.shared.tickers[s + "USDT"], t.price > 0 { f[s] = t.price }
        }
        return f
    }

    private static func pozisyonlar() -> [SKAjanPozisyon] {
        let fiyatlar = fiyatlar()
        return SKTerminalServisi.ortak.acikPozisyonlar.compactMap { p in
            guard let yon = SKYon(rawValue: p.side), let fiyat = fiyatlar[p.marketId] else { return nil }
            // Kâr sunucudan (I-c kartı); burada yalnız likidasyon uzaklığı yerel.
            return SKAjanPozisyon(sembol: p.marketId, yon: yon, kaldirac: p.leverage, pnlNet: 0, pnlPct: 0,
                                  likFiyati: p.liqPrice, fiyat: fiyat)
        }
    }

    /// Prototip rotası → bugün gerçekten var olan CH ekranı; yoksa `nil` (dürüst "not yet").
    nonisolated static func yol(_ r: SKAjanRota) -> SKYol? {
        switch r {
        case .forge: return .quantumForge
        case .packs: return .packs
        case .inventory: return .inventory
        case .leaderboards: return .leaderboards
        case .streak: return .streakHub
        case .wallet: return .wallet
        case .profile: return .profile
        case .lfa: return .lfa
        case .terminal, .arcade, .events, .manipulation, .launch, .mergeFall, .duel, .royale,
             .legend, .council, .vote, .hall, .invite, .transparency:
            return nil
        }
    }

    nonisolated static func sayiMetni(_ v: Double) -> String {
        v == v.rounded() ? String(Int(v)) : String(v)
    }

    nonisolated static func izlemeKapasitesiMetni(_ n: Int) -> String {
        n >= SKAjan.pazarlar.count ? AppLocale.t("sk.ajan.herPiyasa")
            : AppLocale.t(n == 1 ? "sk.ajan.piyasaTek" : "sk.ajan.piyasaCok", n)
    }

    nonisolated static func kosulSayisiMetni(_ n: Int) -> String {
        n == 0 ? AppLocale.t("sk.ajan.kosulHenuzYok") : AppLocale.t(n == 1 ? "sk.ajan.kosulTek" : "sk.ajan.kosulCok", n)
    }
}

// MARK: - Söz → metin

enum SKAjanSozMetni {
    private static func t(_ k: String, _ args: CVarArg...) -> String {
        args.isEmpty ? AppLocale.t(k) : String(format: AppLocale.t(k), arguments: args)
    }
    private static func yonAdi(_ y: SKYon) -> String { y == .long ? "LONG" : "SHORT" }
    private static func modAdi(_ m: SKMod) -> String { m == .fun ? "Fun" : "Ranked" }

    static func metin(_ s: SKAjanSoz) -> String {
        switch s {
        case .bosSoyle: return t("sk.ajan.bos")
        case .yardim(let kademe, let izleme, let kosul):
            var satirlar = [t("sk.ajan.yardim.1"), t("sk.ajan.yardim.2"), t("sk.ajan.yardim.3"),
                            t("sk.ajan.yardim.4", kademe, SKAjanDurumu.izlemeKapasitesiMetni(izleme))]
            satirlar.append(kosul > 0 ? t("sk.ajan.yardim.5", SKAjanDurumu.kosulSayisiMetni(kosul)) : t("sk.ajan.yardim.5paragon"))
            satirlar.append(t("sk.ajan.yardim.6"))
            return satirlar.joined(separator: "\n")
        case .tetigiBenCekmem: return t("sk.ajan.tetigiBenCekmem")
        case .gercekTakasSoyle: return t("sk.ajan.gercekTakasSoyle")
        case .gercekTakasHazir: return t("sk.ajan.henuz")
        case .oyunMuGercekMi: return t("sk.ajan.oyunMuGercekMi")
        case .rehber: return t("sk.ajan.rehber")
        case .kapatKuruldu: return t("sk.ajan.kapatKuruldu")
        case .tetikSayiIste(let alan): return t("sk.ajan.tetikSayiIste", alan, alan == "trail" ? "1%" : "210")
        case .tetikFormda(let alan, let deger):
            let etiket = alan == "trail" ? t("sk.ajan.trailingEtiketi", SKAjanDurumu.sayiMetni(deger))
                : "\(alan.buyukHarf(.kod)) \(SKAjanDurumu.sayiMetni(deger))"
            return t("sk.ajan.tetikFormda", etiket)
        case .modZaten(let m): return t("sk.ajan.modZaten", modAdi(m))
        case .modGecis(let m, let deneme):
            let not = m == .ranked ? (deneme ? t("sk.ajan.modNot.deneme") : t("sk.ajan.modNot.ranked")) : t("sk.ajan.modNot.fun")
            return t("sk.ajan.modGecis", modAdi(m)) + " " + not
        case .kosullarTemizlendi(let n): return t("sk.ajan.kosullarTemizlendi", SKAjanDurumu.kosulSayisiMetni(n))
        case .kosulYok: return t("sk.ajan.kosulYok")
        case .kosulKademeKapali(let kademe, let izleme): return t("sk.ajan.kosulKademeKapali", kademe, SKAjanDurumu.izlemeKapasitesiMetni(izleme))
        case .kosulPiyasaFiyatIste: return t("sk.ajan.kosulPiyasaFiyatIste")
        case .kosulKapasiteDolu(let kademe, let n): return t("sk.ajan.kosulKapasiteDolu", kademe, SKAjanDurumu.kosulSayisiMetni(n))
        case .kosulBekliyor: return t("sk.ajan.henuz")
        case .kosulListesiBos(let n): return t("sk.ajan.kosulListesiBos", n)
        case .izlemeBirakildi(let l): return t("sk.ajan.izlemeBirakildi", l.joined(separator: ", "))
        case .izlenenYok: return t("sk.ajan.izlenenYok")
        case .izleniyor(let l): return t("sk.ajan.izleniyor", l.joined(separator: ", "))
        case .izleSoyle(let kademe, let izleme): return t("sk.ajan.izleSoyle", kademe, SKAjanDurumu.izlemeKapasitesiMetni(izleme))
        case .izlemeKapasiteDolu(let kademe, let izleme, let izlenen):
            return t("sk.ajan.izlemeKapasiteDolu", kademe, SKAjanDurumu.izlemeKapasitesiMetni(izleme))
                + (izlenen.isEmpty ? "" : " " + t("sk.ajan.izlemeKapasiteDolu.uzeri", izlenen.joined(separator: ", ")))
        case .izlemeyeAlindi: return t("sk.ajan.henuz")
        case .okuyor(let s): return t("sk.ajan.okuyor", s)
        case .emirHazir(let yon, let sembol, let marj, let notu):
            let ozet = [yon.map(yonAdi), sembol, marj.map { SKSanalDolar.metin($0, dil: AppLocale.paraDili) }].compactMap { $0 }.joined(separator: " ")
            var m = t("sk.ajan.emirHazir", ozet)
            if let notu {
                m += " " + t("sk.ajan.kaldiracNotu", notu.klavyeAdi ?? t("sk.ajan.klavyeniz"),
                             SKKlavyeMerdiveni.kaldiracYazisi(notu.kaldirac), SKKlavyeMerdiveni.kaldiracYazisi(notu.istenen))
            }
            m += " " + t("sk.ajan.tusuBas", yon == .short ? "↓ SHORT" : "↑ LONG")
            return m
        case .pozisyonYok: return t("sk.ajan.pozisyonYok")
        case .pozisyonlar(let l):
            return l.map { p in
                var s = t("sk.ajan.pozisyonSatiri", yonAdi(p.yon), p.sembol, SKKlavyeMerdiveni.kaldiracYazisi(p.kaldirac),
                          SKSanalDolar.fiyat(p.likFiyati), String(format: "%.2f", p.likUzakligiPct))
                if p.dar { s += " " + t("sk.ajan.pozisyonDar") }
                return s
            }.joined(separator: "\n")
        case .gorevler: return t("sk.ajan.gorevler")
        case .deneme: return t("sk.ajan.deneme")
        case .bakiyeYok: return t("sk.ajan.bakiyeYok")
        case .bakiye(let usd, let gold, let h2o, let batarya, let k):
            var m = t("sk.ajan.bakiye", SKSanalDolar.metin(usd, dil: AppLocale.paraDili), gold.map(SKAjanDurumu.sayiMetni) ?? "—",
                      h2o.map(SKAjanDurumu.sayiMetni) ?? "—")
            if let batarya {
                m += "\n" + t(batarya == 1 ? "sk.ajan.bataryaTek" : "sk.ajan.bataryaCok", batarya, SKKlavyeMerdiveni.kaldiracYazisi(k))
            }
            return m
        case .aciliyor(let r): return t("sk.ajan.aciliyor", t("sk.ajan.rota." + r.anahtar))
        case .sozluk(let konu, let kaldirac):
            var m = t("sk.ajan.sozluk." + konu.rawValue)
            if konu == .leverage, let k = kaldirac { m += " " + t("sk.ajan.sozluk.leverage.simdi", SKKlavyeMerdiveni.kaldiracYazisi(k)) }
            return m
        case .selam: return t("sk.ajan.selam")
        case .kimsin: return t("sk.ajan.kimsin")
        case .satoshi: return t("sk.ajan.satoshi")
        case .tesekkur: return t("sk.ajan.tesekkur")
        case .varsayilan: return t("sk.ajan.varsayilan")
        }
    }
}

extension SKAjanRota {
    /// `/arena/duel` → `arena.duel` (dize anahtarı).
    var anahtar: String { rawValue.dropFirst().replacingOccurrences(of: "/", with: ".").replacingOccurrences(of: "-", with: "") }
}
