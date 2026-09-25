//
//  SKBeslemeTazeligi.swift
//  CryptoHighway · SK çekirdeği
//
//  CANLI FİYATIN TAZELİĞİ — "LIVE" rozeti ancak akış gerçekten akıyorsa
//  =====================================================================
//
//  Soket açık kalıp mesaj kesilebilir (sunucu takılır, borsa susar). Tazelik
//  kuralı olmasa ekran son fiyatı LIVE rozetiyle sonsuza dek gösterirdi —
//  eski bir sayı canlı gibi durur. Kural prototipin `src/sim/prices.ts`
//  dosyasından birebir: son mesajdan bu yana `STALE_MS` (15 sn) GEÇMİŞSE
//  besleme bayattır; denetim 2 sn'de bir yapılır (`staleTimer`).
//
//  ⚠ Prototip bayat beslemeyi SIM'e (uydurma yürüyüş) düşürür. 2.0'da SIM
//    YOK (§0.3 "Her şey gerçek") ⇒ dürüst karşılığı OFFLINE; mesaj yeniden
//    gelince LIVE kendiliğinden döner.
//
//  ═══ SAF ═════════════════════════════════════════════════════════════════
//  Saat okumaz; yaş dışarıdan verilir. `sk_cekirdek_guard` sınırı prototiple
//  eşler (`besleme` bölümü: sabitler + sınır tablosu).
//

public enum SKBeslemeTazeligi {
    /// Prototip `STALE_MS`.
    public static let bayatlikMs = 15_000
    /// Prototip `staleTimer` aralığı.
    public static let denetimMs = 2_000

    /// Son mesajın yaşı `bayatlikMs`i AŞTIYSA bayat. Sınır dahil taze
    /// (prototip `Date.now() - lastMessage > STALE_MS`).
    public static func bayat(yasMs: Int) -> Bool {
        yasMs > bayatlikMs
    }
}
