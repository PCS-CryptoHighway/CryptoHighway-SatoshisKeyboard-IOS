//
//  IstekGeriCekilme.swift
//  CryptoHighway
//
//  İSTEK SELİ onarımı (IOS-STATS-SEKIL yan bulgusu, 2026-10-02): HTTP yoklama
//  ve yeniden deneme politikası — SAF.
//
//  Ölçülen hata (izole sunucu 3062, Binance kapalı): Fun grafiği `GET /market/chart`ı
//  saniyede ~60 kez çağırdı (00:35:00–:23 her saniye 58–61); ağ kalkanı (1.200/dk)
//  20 sn'de doldu, STATS dahil her uç 429 `RATE_LIMITED_NETWORK`. Kök
//  (`SKFiyatGrafigi`): gövdede kurulan `.onReceive(statePublisher…)` her çizimde
//  yeniden abone olur; `CurrentValueSubject` abonelikte `.connected`ı TEKRAR verir;
//  işleyici deneme sayacını artırır → `.task(id:)` yeniden koşar (istek) ve görünüm
//  yeniden çizilir → yine abonelik → yine `.connected` … boş yanıt sürdükçe kare
//  başına bir istek. Binance açıkken ilk dolu yanıt `mumlar.isEmpty`i kapatır,
//  döngü 7 istekte durur.
//
//  Kural: yoklayan her çağrı bu döngüden geçer. Sayılar `WSGeriCekilme`nin
//  (taban 1 s, ×2, tavan 30 s) — iki formül yok. Sarsıntı (jitter) "eşit
//  sarsıntı": gecikme d ise [d/2, d] aralığında rastgele; yeni sabit yok, tavan
//  aşılmaz. Aynı NAT arkasında Binance'i aynı anda kaybeden cihazlar aynı
//  saniyede vurmasın diye. 429'da (`RATE_LIMITED_*`) kova doludur: doğrudan tavan.
//
//  Saf tutuldu: `tools/numbers/istek_seli_guard.py` bu dosyayı `WSGeriCekilme.swift`
//  ile swiftc'de derleyip `istek_seli_probe.swift`i sanal saatle KOŞAR
//  (boş yanıt 60 s → istek tavanlı · 429 → geri çekilme · görünmez → 0).
//

import Foundation

enum IstekGeriCekilme {
    /// Tek bir isteğin sonucu, döngünün dilinde.
    enum Sonuc: Equatable {
        /// Veri geldi — döngü biter (sonrası canlı tik).
        case dolu
        /// 200 ama boş (ör. Binance kapalı, Redis tik geçmişi yok).
        case bos
        /// Ağ / 5xx / 409 — sonra yeniden denenir.
        case hata
        /// 429 — kova dolu; tavan kadar susulur.
        case sinirli
        /// Hesap yok / modül kapalı — beklemek düzeltmez, döngü biter.
        case kalici
    }

    static var taban: TimeInterval { WSGeriCekilme.taban }
    static var tavan: TimeInterval { WSGeriCekilme.tavan }

    /// `deneme` 1'den başlar. `rastgele` ∈ [0, 1] → [d/2, d]; d ≤ tavan.
    static func gecikme(deneme: Int, sinirli: Bool, rastgele: Double) -> TimeInterval {
        let d = sinirli ? tavan : WSGeriCekilme.gecikme(deneme: deneme, tavan: tavan)
        let r = rastgele.isFinite ? min(max(rastgele, 0), 1) : 0
        return d / 2 + d / 2 * r
    }

    /// Yükleme döngüsü: `getir` veri gelene ya da kalıcı hataya dek geri çekilmeyle
    /// tekrarlanır. `etkin` her istekten ÖNCE okunur (ekran görünmüyor / uygulama
    /// arkada → istek yok); `uyu` iptalde fırlatır → döngü biter. Dönen değer: atılan
    /// istek sayısı (nöbet ve DEBUG sayacı). Ana aktörde koşar: kapanışlar görünüm
    /// durumunu okur/yazar; bekleme askıya alır, thread tutmaz.
    @MainActor @discardableResult
    static func kos(
        etkin: () -> Bool,
        getir: () async -> Sonuc,
        uyu: (TimeInterval) async throws -> Void,
        rastgele: () -> Double = { Double.random(in: 0...1) }
    ) async -> Int {
        var deneme = 0
        var istek = 0
        while !Task.isCancelled, etkin() {
            istek += 1
            let s = await getir()
            switch s {
            case .dolu, .kalici:
                return istek
            case .bos, .hata, .sinirli:
                deneme += 1
                // Uyku yalnız İPTALDE fırlatır (ekran kapandı / anahtar değişti) — düşüş
                // değil; oyuncuya söylenecek hâli `getir` zaten yazdı (OFFLINE satırı).
                let uyandi: Void? = try? await uyu(gecikme(deneme: deneme, sinirli: s == .sinirli, rastgele: rastgele()))
                if uyandi == nil { return istek }
            }
        }
        return istek
    }
}
