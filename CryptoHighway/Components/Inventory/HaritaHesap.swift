//
//  HaritaHesap.swift
//  CryptoHighway
//
//  ENVANTER HARİTASI — SAF HESAP (F21.6 · 2026-09-10)
//
//  ═══ NİYE AYRI DOSYA ═════════════════════════════════════════════════════
//  Bu makinede `xcodebuild` yok (yalnız CommandLineTools). SwiftUI gövdesi
//  derlenemez; ama haritanın SAYIYLA konuşan kısmı — hangi kart evrene girer,
//  "N ON THE MAP · H OF T HELD" nasıl toplanır, kaç kanal katlanır — SAF
//  Swift'tir ve `swiftc` ile derlenip KOŞULABİLİR. O yüzden burada durur;
//  `tools/numbers/envanter_haritasi_probe.swift` bu dosyayı derler ve
//  invaryantları sınar. Derlenmeyen kanıt kanıt değildir.
//
//  ═══ EVREN — NEYİN HARİTASI ═══════════════════════════════════════════════
//  Sunucu `GET /users/:id/items/harita` ile ACTIVE kataloğun TAMAMINI verir.
//  Bölüm bunun bir ALT KÜMESİNİ çizer ve alt küme ELLE YAZILMAZ, iki canlı
//  kümeden TÜRETİLİR:
//    · doktrin kodları  — `IdentitySet.allCases.flatMap(\.codes)` (CODEX zaten
//      set olarak çiziyor; aynı parçayı iki bölümde basmak ÇİFTE VİTRİNDİR —
//      `Inventory.swift` İ3 kaydı, 2026-08-24)
//    · sarf kodları     — `itemCatalog.filter(\.consumable)` (GOLD/scroll bir
//      vitrin kalemi değil, ayrı bir ekonomi sınıfı — aynı kayıt)
//  Üç kod literal olarak BURADA YAZILI DEĞİLDİR; yarın bir scroll eklenirse
//  evren kendiliğinden öğrenir.
//
//  ═══ SAYIM — ÜÇ SAYI TEK EVRENDEN ════════════════════════════════════════
//  "N ON THE MAP · H OF T HELD": üçü de AYNI evrenden sayılır, yoksa
//  N ≠ T − H olur ve başlık gözle görülür bir yalan söyler. `Sayim.tutarli`
//  bu eşitliği taşır; probe onu her örnekte sınar.
//
//  ═══ KATLAMA — EN ÇOK İKİ SATIR, KALANI "+N" ═════════════════════════════
//  Kart bir duyuru panosu değil bir künyedir (sunucu sözleşmesi §6). Katlama
//  SIRAYI DEĞİŞTİRMEZ: `prefix` alır, `sorted`/`reversed` bilmez — sıra
//  sunucunundur (kazanım önce, ödeme sonda) ve istemci ikinci kez karar
//  vermez.
//
import Foundation

/// Hesabın tanıdığı kart — GERÇEK `HaritaKarti` buna uyar, probe'un stub'ı da.
protocol HaritaKartiGibi {
    var itemCode: String { get }
    var sahip: Bool { get }
}

extension HaritaKarti: HaritaKartiGibi {}

enum HaritaBolumuHesap {
    /// Kartta katlanmadan görünen en çok kanal satırı.
    static let GORUNEN_TAVAN = 2

    struct Sayim: Equatable {
        /// Elde OLMAYAN kart sayısı — bölümün gövdesi.
        let haritada: Int
        /// Elde olan kart sayısı (aynı evren).
        let elde: Int
        /// Evrenin tamamı.
        let toplam: Int

        /// N = T − H. Başlık ancak bu doğruyken basılır.
        var tutarli: Bool { haritada == toplam - elde }
    }

    struct Katlama<K> {
        let gorunen: [K]
        /// Katlanıp gizlenen satır sayısı — "+N MORE ROADS"ın N'i.
        let gizli: Int
    }

    /// Evren: doktrin ve sarf kodları DIŞARIDA, sıra SUNUCUNUN.
    static func evren<K: HaritaKartiGibi>(
        _ kartlar: [K],
        doktrinKodlari: Set<String>,
        sarfKodlari: Set<String>
    ) -> [K] {
        kartlar.filter { !doktrinKodlari.contains($0.itemCode) && !sarfKodlari.contains($0.itemCode) }
    }

    static func sayim<K: HaritaKartiGibi>(_ evren: [K]) -> Sayim {
        let elde = evren.filter(\.sahip).count
        return Sayim(haritada: evren.count - elde, elde: elde, toplam: evren.count)
    }

    /// Bölümün çizdiği kartlar — elde OLMAYANLAR, sunucu sırasıyla.
    static func eldeOlmayan<K: HaritaKartiGibi>(_ evren: [K]) -> [K] {
        evren.filter { !$0.sahip }
    }

    /// Katlama: kapalıyken ilk `GORUNEN_TAVAN`, açıkken hepsi. Sıra korunur.
    static func katlanan<K>(_ kanallar: [K], acik: Bool) -> Katlama<K> {
        if acik || kanallar.count <= GORUNEN_TAVAN {
            return Katlama(gorunen: kanallar, gizli: 0)
        }
        return Katlama(gorunen: Array(kanallar.prefix(GORUNEN_TAVAN)), gizli: kanallar.count - GORUNEN_TAVAN)
    }

    /// "+N" düğmesi ancak katlanacak bir şey varsa çizilir.
    static func katlamaDugmesiVar(_ kanalSayisi: Int) -> Bool {
        kanalSayisi > GORUNEN_TAVAN
    }
}
