//
//  SKDenemeGorunumu.swift
//  CryptoHighway · Satoshi's Keyboard · sunucu denemesinin SAF görünümü (Blok 267 · T3)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `GET /sk/path › trial` (`DenemeDurumu`, `sk-ilerleme/deneme.service.ts`)
//  ilk 30 dakikayı SUNUCUNUN saatiyle tutar: 10. dakikada Ancient, 20.'de
//  Legendary, 30.'da ember, günde bir 5 dk replay. Burada hiçbir şey SAYILMAZ:
//  sunucunun anlarından, oyun saatiyle (`SKOyunSaati`, sunucu farkı) çipin fazı
//  türetilir ve iki cevap arasında ne değiştiği (yeni açılım, bitiş, replay)
//  sinemalar (T5) için not edilir. Web ikizi: `w-trial-221`
//  `src/store/sunucu/deneme.ts` (`trialView` · `noteServerTrial` · `chipTrial`)
//  — kurallar BİREBİR; ortak vektör `tools/numbers/deneme_gecis_vektor.json`
//  (RN Blok 268 aynı dosyayı okur).
//
//  ═══ NEDEN SAF ═════════════════════════════════════════════════════════════
//  Yalnız Foundation: nöbet (`sk_deneme_gorunum_guard`) bu dosyayı `swiftc`
//  ile tek başına derleyip vektörü koşturur (`SKCuzdanDurtusu` kalıbı).
//
//  ═══ TEK KAYNAK ════════════════════════════════════════════════════════════
//  `trial` null (başlamadı / `SK_TRIAL_ENABLED` kapalı), 404 ya da OFFLINE →
//  çip bugünkü GUIDE. iOS'ta yerel deneme yolu yok; sahte sayaç da yok.
//

import Foundation

// MARK: - DTO (Server `DenemeDurumu`; alan adları nöbet S ile birebir)

struct SKDenemeAcilimDTO: Decodable, Equatable {
    let tier: String
    let plus: Int
    /// Denemenin başından bu yana ms (`startedAt + atMs` = açılım anı). 0 = strike'ın Paragon'u.
    let atMs: Int64
}

struct SKDenemeReplayDTO: Decodable, Equatable {
    let allowedToday: Bool
    let tier: String?
    let tiers: [String]
}

/// Deneme klavyesi — Server `SkKeyboardDTO`nun burada okunan alt kümesi.
struct SKDenemeKlavyesiDTO: Decodable, Equatable {
    let id: String
    let tier: String
    let plus: Int
    let name: String?
    let serial: Int?
    let trialEndsAt: String?
}

struct SKDenemeDurumuDTO: Decodable, Equatable {
    let startedAt: String
    let endsAt: String
    let remainingMs: Int64
    let ending: Bool
    let ended: Bool
    let unlocked: [SKDenemeAcilimDTO]
    let next: SKDenemeAcilimDTO?
    /// Hâlâ elde olan deneme klavyeleri (ilk 30 dk ya da replay), seri sırası.
    let keyboards: [SKDenemeKlavyesiDTO]
    let replay: SKDenemeReplayDTO
}

// MARK: - Görünüm

/// Web `TrialPhase`: none · live · ending · ended · replay.
enum SKDenemeFazi: Equatable, Hashable {
    case yok, canli, bitiyor, bitti, replay
}

struct SKDenemeGorunumu: Equatable {
    let faz: SKDenemeFazi
    /// İlk 30 dakikanın ya da replay klavyesinin sonu; koşan yoksa nil.
    let bitisMs: Int64?
    let kalanMs: Int64
    /// Elde kalan en yeni deneme klavyesi (sunucunun seri sırasında son).
    let klavye: SKDenemeKlavyesiDTO?
    /// Sunucu cevabının değişeceği bir sonraki an (açılım, bitiş) — `/sk/path` o an bir kez okunur.
    let siradakiAnMs: Int64?
}

/// Üst çubuk çipi (web `chipTrial` sunucu dalı). nil → GUIDE.
struct SKDenemeCipi: Equatable {
    let tier: String
    let kalanMs: Int64
    let bitiyor: Bool
}

// MARK: - Geçiş (sinemaların işaretleri; T5 okur)

struct SKDenemeGorulenKlavye: Equatable {
    let id: String
    let tier: String
}

/// Bir önceki cevaptan akılda kalan (web `Seen`).
struct SKDenemeGorulen: Equatable {
    let acilanlar: Set<String>
    let klavyeler: [SKDenemeGorulenKlavye]
    let bitti: Bool
}

struct SKDenemeAcilimGosterimi: Equatable {
    let tier: String
    let plus: Int
    let klavyeId: String?
    let replay: Bool
}

struct SKDenemeBitisGosterimi: Equatable {
    let tiers: [String]
    let replay: Bool
}

struct SKDenemeGosterimi: Equatable {
    let acilim: SKDenemeAcilimGosterimi?
    let bitis: SKDenemeBitisGosterimi?
}

enum SKDenemeKurali {

    /// Son 30 sn: çip TRIAL ENDS + nabız (web `DEMO.trial.endWarnMs`).
    static let bitisUyarisiMs: Int64 = 30_000

    // MARK: Saat

    /// Server ISO anı (kesirli ya da kesirsiz) → epoch ms. Okunamazsa nil.
    static func ms(_ iso: String?) -> Int64? {
        guard let iso else { return nil }
        let kesirli = ISO8601DateFormatter()
        kesirli.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let duz = ISO8601DateFormatter()
        guard let d = kesirli.date(from: iso) ?? duz.date(from: iso) else { return nil }
        return Int64((d.timeIntervalSince1970 * 1000).rounded())
    }

    /// Oyun saati: cihaz + sunucu farkı (`SKSaat.simdiEpochMs` ile aynı hesap);
    /// hizalanmamışsa cihaz saati.
    static func oyunSimdiMs(cihazEpochMs: Int64, sunucuFarkiMs: Int64?) -> Int64 {
        cihazEpochMs + (sunucuFarkiMs ?? 0)
    }

    // MARK: Görünüm (web `trialView`)

    static func eldeki(_ t: SKDenemeDurumuDTO, simdiMs: Int64) -> [SKDenemeKlavyesiDTO] {
        t.keyboards.filter { (ms($0.trialEndsAt) ?? Int64.min) > simdiMs }
    }

    static func gorunum(_ t: SKDenemeDurumuDTO?, simdiMs: Int64) -> SKDenemeGorunumu {
        guard let t else { return SKDenemeGorunumu(faz: .yok, bitisMs: nil, kalanMs: 0, klavye: nil, siradakiAnMs: nil) }
        let klavye = eldeki(t, simdiMs: simdiMs).last
        if !t.ended {
            let bitis = ms(t.endsAt) ?? simdiMs
            let kalan = max(0, bitis - simdiMs)
            let sonraki = t.next.flatMap { n in ms(t.startedAt).map { $0 + n.atMs } }
            let an = min(sonraki ?? Int64.max, bitis)
            if kalan <= 0 { return SKDenemeGorunumu(faz: .bitti, bitisMs: bitis, kalanMs: 0, klavye: nil, siradakiAnMs: an) }
            return SKDenemeGorunumu(faz: kalan <= bitisUyarisiMs ? .bitiyor : .canli, bitisMs: bitis, kalanMs: kalan,
                                    klavye: klavye, siradakiAnMs: an)
        }
        if let klavye, let bitis = ms(klavye.trialEndsAt) {
            return SKDenemeGorunumu(faz: .replay, bitisMs: bitis, kalanMs: max(0, bitis - simdiMs), klavye: klavye,
                                    siradakiAnMs: bitis)
        }
        return SKDenemeGorunumu(faz: .bitti, bitisMs: nil, kalanMs: 0, klavye: nil, siradakiAnMs: nil)
    }

    /// Çip: canlı, bitiyor ya da replay iken; `yok`/`bitti` → nil (GUIDE).
    static func cip(_ t: SKDenemeDurumuDTO?, simdiMs: Int64) -> SKDenemeCipi? {
        guard let t else { return nil }
        let g = gorunum(t, simdiMs: simdiMs)
        guard g.faz == .canli || g.faz == .bitiyor || g.faz == .replay else { return nil }
        let tier = g.klavye?.tier ?? t.unlocked.last?.tier ?? "paragon"
        return SKDenemeCipi(tier: tier, kalanMs: g.kalanMs, bitiyor: g.kalanMs <= bitisUyarisiMs)
    }

    /// `m:ss` (web `fmtClock`): saniye yukarı yuvarlanır, dakika dolgusuz.
    static func saatMetni(_ kalanMs: Int64) -> String {
        let sn = max(0, (kalanMs + 999) / 1000)
        let s = sn % 60
        return String(sn / 60) + ":" + (s < 10 ? "0" : "") + String(s)
    }

    // MARK: Geçiş (web `noteServerTrial`)

    /// Her cevap bir öncekine karşı. İlk cevap (önceki nil) gösterim üretmez:
    /// 12. dakikada açılan uygulama olmuş olanı yeniden oynatmaz. `yeni` nil →
    /// akıl sıfırlanır.
    static func gecis(onceki: SKDenemeGorulen?, yeni: SKDenemeDurumuDTO?, simdiMs: Int64)
        -> (gorulen: SKDenemeGorulen?, gosterim: SKDenemeGosterimi?) {
        guard let yeni else { return (nil, nil) }
        let elde = eldeki(yeni, simdiMs: simdiMs)
        let sonraki = SKDenemeGorulen(acilanlar: Set(yeni.unlocked.map(\.tier)),
                                      klavyeler: elde.map { SKDenemeGorulenKlavye(id: $0.id, tier: $0.tier) },
                                      bitti: yeni.ended)
        guard let onceki else { return (sonraki, nil) }
        var acilim: SKDenemeAcilimGosterimi?
        var bitis: SKDenemeBitisGosterimi?
        if !onceki.bitti && !yeni.ended {
            // 10. ve 20. dakika (atMs > 0): 0. dakikanın Paragon'u strike'ındır, sinema değil.
            if let u = yeni.unlocked.filter({ $0.atMs > 0 && !onceki.acilanlar.contains($0.tier) }).last {
                acilim = SKDenemeAcilimGosterimi(tier: u.tier, plus: u.plus,
                                                 klavyeId: elde.first { $0.tier == u.tier }?.id, replay: false)
            }
        } else if !onceki.bitti && yeni.ended {
            let tiers = onceki.klavyeler.map(\.tier)
            if !tiers.isEmpty { bitis = SKDenemeBitisGosterimi(tiers: tiers, replay: false) }
        } else {
            // Bitişten sonra: replay klavyesi gelir (5 dk) ve gider.
            let eskiIdler = Set(onceki.klavyeler.map(\.id))
            if let k = elde.filter({ !eskiIdler.contains($0.id) }).last {
                acilim = SKDenemeAcilimGosterimi(tier: k.tier, plus: k.plus, klavyeId: k.id, replay: true)
            }
            let yeniIdler = Set(sonraki.klavyeler.map(\.id))
            let gidenler = onceki.klavyeler.filter { !yeniIdler.contains($0.id) }.map(\.tier)
            if !gidenler.isEmpty { bitis = SKDenemeBitisGosterimi(tiers: gidenler, replay: true) }
        }
        let gosterim = (acilim == nil && bitis == nil) ? nil : SKDenemeGosterimi(acilim: acilim, bitis: bitis)
        return (sonraki, gosterim)
    }
}
