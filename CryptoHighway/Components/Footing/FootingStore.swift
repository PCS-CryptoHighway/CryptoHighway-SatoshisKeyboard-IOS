//
//  FootingStore.swift
//  CryptoHighway
//
//  THE FOOTING'İN HAFIZASI — oyuncunun kendi yazdığı dizilim (2026-09-11).
//
//  ═══ NİYE YERELDE ═════════════════════════════════════════════════════════
//  Dizilim bir OYUNCU TERCİHİDİR, bir kazanım değil: kimseye karşı puan
//  taşımaz, kimse onu doğrulamak zorunda değil. Sunucuya yazmak yeni bir uç,
//  yeni bir sözleşme ve yeni bir sessiz kayıp yüzeyi açardı — kazanımı
//  olmayan bir veri için. Kuşanmanın KENDİSİ zaten sunucudadır; burada
//  saklanan yalnız "hangi altı parçayı bu adla andın".
//
//  ═══ HESABA AİT ═══════════════════════════════════════════════════════════
//  Anahtar `HesapKapsami`ye kayıtlıdır: hesap değişince dizilimler GİDER.
//  Aynı telefondaki ikinci oyuncu birincinin dizilimini görmemeli — bu,
//  bugün `ritual.envelopeDay` için de verilen aynı karardır.
//
//  ═══ PARÇA KİMLİĞİ ════════════════════════════════════════════════════════
//  Saklanan şey `userItemId`dir, eşya KODU değil. Kod aynı olabilir ama
//  oyuncunun elindeki NESNE farklıdır (ustalık sayacı ona bağlıdır). Kod
//  saklasaydık "aynı kılıç" dediğimiz şey her seferinde başka bir kılıç olurdu.
//
import Foundation

/// Diske yazılan biçim — `Footing` saf çekirdek tipidir ve `Codable` değildir
/// (bilerek: çekirdek Foundation'dan fazlasını bilmez). Bu yapı köprüdür.
private struct FootingKaydi: Codable {
    var ordinal: Int
    var name: String
    /// "lfa-1" · "crypto-3" → userItemId
    var pieces: [String: String]
}

enum FootingStore {
    /// Hesaba ait anahtar — `HesapKapsami` bunu tanır ve çıkışta siler.
    static let anahtar = "footing.written.v1"

    // MARK: - Köprü

    private static func berthAnahtari(_ b: FootingBerth) -> String {
        "\(b.field.rawValue)-\(b.slot)"
    }

    private static func berth(_ s: String) -> FootingBerth? {
        let p = s.split(separator: "-")
        guard p.count == 2,
              let alan = FootingField(rawValue: String(p[0])),
              let slot = Int(p[1]),
              FootingLayout.slotRange.contains(slot) else { return nil }
        // `FootingBerth.init?` yuva aralığını KENDİ denetler — burada
        // ikinci bir kopya kural yazılmaz.
        return FootingBerth(field: alan, slot: slot)
    }

    // MARK: - Okuma

    /// Yazılı dizilimler — sırasıyla (ordinal artan). Bozuk kayıt SESSİZCE
    /// atlanmaz: ayrıştırılamayan yuva düşer ama dizilim kalır, çünkü beş
    /// parçası okunan bir dizilimi tamamen silmek oyuncunun emeğini yok eder.
    static func yazilanlar() -> [(ordinal: Int, footing: Footing)] {
        guard let ham = UserDefaults.standard.data(forKey: anahtar),
              let kayitlar = try? JSONDecoder().decode([FootingKaydi].self, from: ham)
        else { return [] }
        return kayitlar.sorted { $0.ordinal < $1.ordinal }.map { k in
            var parcalar: [FootingBerth: String] = [:]
            for (ad, itemId) in k.pieces {
                if let b = berth(ad) { parcalar[b] = itemId }
            }
            return (k.ordinal, Footing(name: k.name, pieces: parcalar))
        }
    }

    static func yazili(ordinal: Int) -> Footing? {
        yazilanlar().first { $0.ordinal == ordinal }?.footing
    }

    /// Herhangi bir dizilimde YAZILI olan parça kimlikleri — kurma hükmü
    /// "yazılmamış emeği siliyor muyum" sorusunu buna sorar.
    static func baskaDizilimlerdeYazili(disinda ordinal: Int?) -> Set<String> {
        var kume: Set<String> = []
        for kayit in yazilanlar() where kayit.ordinal != ordinal {
            kume.formUnion(kayit.footing.pieces.values)
        }
        return kume
    }

    // MARK: - Yazma

    /// Dizilimi yaz (aynı ordinal varsa ÜZERİNE yazar — oyuncu bilerek
    /// yeniden yazıyordur; iki farklı "FOOTING I" olamaz).
    static func yaz(_ footing: Footing, ordinal: Int) {
        var kayitlar = kayda(yazilanlar().filter { $0.ordinal != ordinal })
        kayitlar.append(FootingKaydi(
            ordinal: ordinal, name: footing.name,
            pieces: Dictionary(uniqueKeysWithValues:
                footing.pieces.map { (berthAnahtari($0.key), $0.value) })))
        kayitlar.sort { $0.ordinal < $1.ordinal }
        diske(kayitlar)
    }

    static func sil(ordinal: Int) {
        diske(kayda(yazilanlar().filter { $0.ordinal != ordinal }))
    }

    private static func kayda(_ liste: [(ordinal: Int, footing: Footing)]) -> [FootingKaydi] {
        liste.map { k in
            FootingKaydi(ordinal: k.ordinal, name: k.footing.name,
                         pieces: Dictionary(uniqueKeysWithValues:
                            k.footing.pieces.map { (berthAnahtari($0.key), $0.value) }))
        }
    }

    private static func diske(_ kayitlar: [FootingKaydi]) {
        if let veri = try? JSONEncoder().encode(kayitlar) {
            UserDefaults.standard.set(veri, forKey: anahtar)
        }
    }
}
