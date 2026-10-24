//
//  UserItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import Foundation

struct UserItem: Codable, Identifiable {
    let id: String
    let userId: String
    let itemId: String
    let itemCode: String
    let quantity: Int
    let availableQuantity: Int
    let level: Int
    let consumable: Bool
    let name: String
    let description: String
    let imageUrl: String
    let createdAt: String?
    /// Veteran yaldızlama — item takılıyken tamamlanan Omegatsu chain sayısı
    /// (kozmetik; kullanımla kazanılır, satılamaz).
    let masteryCount: Int?
    let gildedAt: String?

    /// Kopyanın KÖKENİ — `"EARNED"` | `"PURCHASE"` (sunucu: GEREK-1353).
    ///
    /// ⚠ OPSİYONEL ve bu KASITLI: alan sunucuya 2026-08-27'de eklendi;
    /// zorunlu yapılsaydı eski bir cevap gövdesi decode'u KOMPLE düşürür ve
    /// envanter boş görünürdü. Eksik alan "bilinmiyor"dur, "yok" değil.
    /// 🔴 `var` — ve bu bir DÜZELTMENİN sonucu, tercih değil.
    ///
    /// Önce `let origin: String? = nil` yazdım: BUILD SUCCEEDED verdi ama
    /// derleyici uyardı — *"immutable property will not be decoded because
    /// it is declared with an initial value which cannot be overwritten"*.
    /// Yani alan sunucudan **HİÇ OKUNMAYACAKTI**: `origin` daima `nil`
    /// kalır, `giftable` daima `true` döner ve tüm görünürlük özelliği
    /// SESSİZCE ölürdü. Build yeşil, özellik yok — [[feedback_vakum_basari]].
    ///
    /// `var` + varsayılan: memberwise init'i kırmaz (elle `UserItem(...)`
    /// kuran çağrı yerleri var — ör. `ItemStageView`) **ve** `Codable`
    /// çözümlemesi alanı gerçekten okur.
    var origin: String? = nil

    /// KAZANIM İZİ — `"EARNED_DROP"` | `"EARNED_RANK"` | `"EARNED_EVENT"` |
    /// `"PURCHASED_CASH"` | `"PURCHASED_GOLD"` | `"GRANT_SUB"` | `"UNKNOWN"`
    /// (sunucu: `src/features/user/item/kazanim.ts`).
    ///
    /// 🔴 `origin` İLE AYNI ŞEY DEĞİLDİR ve onunla birleştirilemez. Sunucu
    /// yorumu iki kafesin TERS yönlere kapandığını yazıyor:
    ///   · `origin`      → "bu kopya nakit rayında mı geldi, Gold'a satılabilir mi"
    ///                     (PARA GÜVENLİĞİ; karışımda en KISITLAYICI yapışır)
    ///   · `acquisition` → "oyuncu bunu KAZANDI mı, rozeti hak ediyor mu"
    ///                     (MÜLKİYET KANITI; karışımda en GÜÇLÜ KAZANIM yapışır)
    ///
    /// ⚠ 2026-09-10 ÖLÇÜMÜ — bu iki alan sunucuda 2026-09-07'den beri
    /// cevaba yazılıyordu (`user.item.service.ts:116-117`, oyuncu rotası)
    /// ve iOS deposunda `acquisition`/`sourceLabel` için TOPLAM 0 isabet
    /// vardı: kanıt üretiliyor, taşınıyor ve telefonda çöpe gidiyordu.
    ///
    /// `var` + varsayılan — `origin` ile AYNI sebep: `let ... = nil` yazılırsa
    /// derleyici alanı HİÇ decode etmez, alan daima `nil` kalır ve rozet
    /// sessizce ölür (build yeşil, özellik yok — [[feedback_vakum_basari]]).
    var acquisition: String? = nil

    /// KÖKEN ETİKETİ — sunucunun oyuncuya gösterdiği CÜMLE, olduğu gibi.
    /// Canlı sözlük 2026-09-10'da tam olarak beş cümledir; istemci bu alana
    /// metin ÜRETMEZ, yalnız yankılar (bkz. `KazanimIzi.swift`).
    var sourceLabel: String? = nil

    /// COIN SATIRI (Server sk-coin, 2026-10-02): adet `quantityE8`de durur
    /// (E8 tamsayı METNİ, 1 coin = 100000000); `quantity` coin satırında DAİMA
    /// 0'dır ve adet oradan OKUNMAZ. `availableQuantityE8` = E8 − açık SELL emri
    /// rezervi. Genel satırda üç alan da yoktur (`nil`). `var` + varsayılan:
    /// `origin` ile aynı sebep (`let … = nil` decode edilmez).
    var coinSymbol: String? = nil
    var quantityE8: String? = nil
    var availableQuantityE8: String? = nil

    /// SK eşya özeti (Server `user.item.types.ts` `sk`): klavye · kozmetik ·
    /// usta… Yalnız aktarım kilidi okunur (KARAR 46: `transferable: false`).
    var sk: SKEsyaOzeti? = nil

    struct SKEsyaOzeti: Codable, Equatable {
        let kind: String
        var transferable: Bool? = nil
    }

    /// Aktarılabilir mi (hediye · takas · mağaza) — GÖRÜNÜRLÜK, yetki DEĞİL;
    /// kapı sunucuda (409 `SK_ITEM_NOT_TRANSFERABLE`). Sunucu `false` dediyse
    /// eylem hiç sunulmaz; alan yoksa engellenmez (`giftable` ile aynı kural).
    var aktarilabilir: Bool { sk?.transferable != false }

    var isGilded: Bool { gildedAt != nil }

    /// Hediye/takas edilebilir mi — GÖRÜNÜRLÜK, yetki DEĞİL.
    ///
    /// 🔴 Karar SUNUCUDA (`transferUserItem` kapısı). Bu özellik yalnız
    /// oyuncunun kuralı ÇARPMADAN ÖNCE görmesi için var: gerçek parayla
    /// alınmış bir kopya taşınamaz.
    ///
    /// ⚠ `origin == nil` ise **ENGELLENMEZ**: köken bilinmiyorsa oyuncunun
    /// LEHİNE yorumlanır (sunucu zaten reddeder). Tersi olsaydı, alanı
    /// göndermeyen bir sunucu sürümünde oyuncunun tüm envanteri sessizce
    /// hediye edilemez görünürdü — kapı olmayan yerde kilit.
    var giftable: Bool { origin != "PURCHASE" && aktarilabilir }

    /// Pazara ilan edilebilir mi — GÖRÜNÜRLÜK, yetki DEĞİL; satılabilirliğin
    /// TEK EVİ (eşya sahnesindeki «Sat» düğmesi + Caravan envanter seçicisi).
    ///
    /// Pazar yalnız **+0** işlem görür (DERSLER KARAR 130 a; sunucu rezervasyonu
    /// `level: 0` satırında arar). Seviyeli kopya ilan edilirse sunucu ya
    /// yanıltıcı «yetersiz eşya» der ya da — oyuncunun +0'ı da varsa — **+0'ı
    /// satar** (OLCUM-424 P1/P2). Kapı sunucuda (`LEVELED_ITEM_NOT_TRADABLE`,
    /// iki dilli cümle `sunucuSozu` ile çizilir); burada oyuncu düğmeyi hiç görmez.
    /// Nöbet: `tools/numbers/pazar_seviye_429_guard.py`.
    var pazaraCikabilir: Bool {
        availableQuantity > 0 && itemCode != "GOLD" && aktarilabilir && level == 0
    }

    /// Satılabilir olurdu ama seviyeli (+N): sebep GİZLENMEZ, yazılır — sunucunun
    /// `LEVELED_ITEM_NOT_TRADABLE` sözü `market.leveled.reject` (onay 101; Blok 437-I).
    var seviyeliIlanRedi: Bool {
        level > 0 && availableQuantity > 0 && itemCode != "GOLD" && aktarilabilir
    }

    var displayName: String {
        formatItemName(name, level: level)
    }

    var tierInfo: TierDisplayInfo {
        TierDisplayInfo.from(internalLevel: level)
    }
}
