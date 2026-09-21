//
//  SKKabukDurumu.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Kabuğun DURUMU: hangi kabuk (Classic ↔ SK), hangi mod, her dünyanın pil
//  değeri. Dünya SEÇİMİ burada DEĞİL — o `SKKokKabuk`un kendi `@State`i ve
//  `MainFlowRouter.activeTab`; iki gerçeklik yaratılmaz.
//
//  ═══ NEDEN AYRI BİR NESNE (kök disiplini) ═════════════════════════════════
//  Bu nesneyi KÖK OKUMAZ. Yalnız yapraklar okur: `SKRaySatiri`, `SKCekmece`.
//  Emsal aynı depodan: `CoachmarkBridge` / `OmegatsuTransparencyModifier` —
//  *"nesneyi MODIFIER tutar, kök tutmaz; yayın gelince yalnız modifier
//  gövdesi yeniden değerlendirilir, `content` opak kalır"*. Pil dokunuşu
//  120 Hz bütçesinde kökü ellememelidir.
//
//  ⚠ `@AppStorage` KULLANILMADI: `@AppStorage` bir View özelliğidir ve onu
//    köke koymak kökün reaktif kaynak sayısını artırır. Kalıcılık burada,
//    `UserDefaults`tan SENKRON okunur — açılışta yarış yoktur.
//

import Foundation
import Combine

// MARK: - Kabuk modu

/// Hangi kabuk çalışıyor (plan §0.3 · "Classic modu").
///
/// ⚠ VARSAYILAN `.classic` — bu adım bittiğinde uygulamayı açan hiç kimse
///   için hiçbir şey değişmez. Oyuncuya görünen üç anahtar (Ayarlar › Mode ·
///   2.0 ilk açılış kartı · çekmecenin tepesi) **M1-B4'ün işidir**. Bugün
///   SK kabuğu yalnız `-sk_kabuk sk` başlatma argümanıyla ya da
///   `UserDefaults`a elle yazılan anahtarla açılır (B1'in `-sk_tema` emsali).
enum KabukModu: String {
    case classic
    case sk

    static let anahtar = "sk_kabuk"

    /// Süreç ömrü boyunca sabit. Açılışta bir kez okunur: kabuk değişimi
    /// kök ağacı yeniden kurar, yani bir `@Published` olarak yaşaması
    /// anlamsız ve pahalı olurdu (M1-B4 anahtarı uygulamayı yeniden kurar).
    static let aktif: KabukModu = {
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-\(anahtar)"), ix + 1 < a.count,
           let m = KabukModu(rawValue: a[ix + 1]) {
            return m
        }
        if let kayit = UserDefaults.standard.string(forKey: anahtar),
           let m = KabukModu(rawValue: kayit) {
            return m
        }
        return .classic
    }()
}

// MARK: - Durum

@MainActor
final class SKKabukDurumu: ObservableObject {

    static let ortak = SKKabukDurumu()

    /// `terminal` dünyasının modu — sol tuşun adı budur.
    @Published var mod: SKMod {
        didSet { yaz(SKDunya.terminal, mod.rawValue) }
    }

    /// Öteki dünyaların pil değerleri (anahtar = `SKPilSecenegi.anahtar`).
    /// `pro` burada YOK: Pro'nun coin'i `MainFlowRouter.proSelectedCoin`tır
    /// ve onun tek sahibi `CryptoView`dir — ikinci bir gerçeklik yazmayız.
    @Published private(set) var altPil: [SKDunya: String]

    private init() {
        let d = UserDefaults.standard
        let a = ProcessInfo.processInfo.arguments

        func baslangic(_ dunya: SKDunya) -> String {
            // Ölçüm argümanı: `-sk_pil <dunya>:<deger>` (kare çekimi için).
            if let ix = a.firstIndex(of: "-sk_pil"), ix + 1 < a.count {
                let parca = a[ix + 1].split(separator: ":", maxSplits: 1)
                if parca.count == 2, String(parca[0]) == dunya.rawValue {
                    let deger = String(parca[1])
                    if dunya.pil.secenekler.contains(where: { $0.anahtar == deger }) {
                        return deger
                    }
                }
            }
            if let kayit = d.string(forKey: Self.anahtar(dunya)),
               dunya.pil.secenekler.contains(where: { $0.anahtar == kayit }) {
                return kayit
            }
            return dunya.pil.varsayilan
        }

        mod = SKMod(rawValue: baslangic(.terminal)) ?? .fun
        var sozluk: [SKDunya: String] = [:]
        for dunya in [SKDunya.train, .keyboard, .signal] {
            sozluk[dunya] = baslangic(dunya)
        }
        altPil = sozluk
    }

    /// Bir dünyanın BUGÜNKÜ pil değeri. Pro için `proSelectedCoin` dışarıdan
    /// verilir — bu nesne coin'i saklamaz.
    func pilDegeri(_ dunya: SKDunya, proCoin: String) -> String {
        switch dunya {
        case .terminal: return mod.rawValue
        case .pro:      return proCoin
        default:        return altPil[dunya] ?? dunya.pil.varsayilan
        }
    }

    func sec(_ dunya: SKDunya, _ deger: String) {
        guard dunya.pil.secenekler.contains(where: { $0.anahtar == deger }) else { return }
        if dunya == .terminal {
            mod = SKMod(rawValue: deger) ?? mod
        } else {
            altPil[dunya] = deger
            yaz(dunya, deger)
        }
    }

    /// 🔴 ANAHTARLAR İNŞA EDİLMEZ, YAZILIR.
    ///
    /// İlk yazımda bu satır `"sk_pil_\(dunya.rawValue)"` idi ve derleme
    /// geçti — ama `hesap_kapsam_guard` o anahtarları GÖREMİYORDU: kaynakta
    /// dize olarak yoklar. Görülmeyen bir anahtar sınıflandırılamaz, ve
    /// sınıflandırılmamış bir anahtar hesap değişiminde ne silinir ne kalır —
    /// kararı kimse vermemiştir. Beşi de aşağıda düz yazılı.
    private static func anahtar(_ dunya: SKDunya) -> String {
        switch dunya {
        case .terminal: return "sk_pil_terminal"
        case .train:    return "sk_pil_train"
        case .keyboard: return "sk_pil_keyboard"
        case .signal:   return "sk_pil_signal"
        case .pro:      return "sk_pil_pro"
        }
    }

    private func yaz(_ dunya: SKDunya, _ deger: String) {
        UserDefaults.standard.set(deger, forKey: Self.anahtar(dunya))
    }
}
