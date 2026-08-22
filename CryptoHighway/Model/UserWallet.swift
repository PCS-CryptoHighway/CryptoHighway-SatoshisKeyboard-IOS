//
//  UserWallet.swift
//  CryptoHighway
//
//  Backend MemoryCore response model
//

import Foundation

struct UserWallet: Decodable, Identifiable {
    let id: String
    let userId: String
    let mode: String
    let distributionType: String?
    var strategyMode: String?
    let createdAt: String
    let updatedAt: String
    let poolBalances: [PoolWallet]
    let distributions: [DistributionWallet]?
    let p1xBalance: String
    let p1xReserved: String
    /// 🔴 SUNUCUNUN FİİLEN UYGULADIĞI CryptoMarket TAVANI (2026-08-22).
    ///
    /// `memoryCore.strategy.ts#getAvailableMarketMargin`:
    ///     floor(Σ TÜM havuzlar × %10) − açık market marjı
    /// ve barbell KAPALIYKEN "0" (sunucu manuel emri 403 BARBELL_OFF ile
    /// tamamen reddeder).
    ///
    /// İstemci bunu HESAPLAYAMAZ — açık pozisyon marjları bu payload'da yok.
    /// Bu yüzden aşağıdaki iki hesap onu TERCİH EDER ve yalnız yokken kendi
    /// tahminlerine düşer.
    ///
    /// ⚠ OPSİYONEL ve `?? 0` YASAK: eski sunucu ya da düşen bir hesap `nil`
    /// gönderir. `nil` "BİLİNMİYOR"dur, "sıfır" DEĞİL — sıfır saymak oyuncunun
    /// harcayabileceği parayı gizlerdi.
    let marketAvailableP1x: String?

    var isBarbellActive: Bool {
        strategyMode == "BARBELL"
    }

    /// Total balance as Double
    var totalBalanceDouble: Double {
        Double(p1xBalance) ?? 0
    }

    /// MARKET havuzunun BÜYÜKLÜĞÜ — Cüzdan'da "%10" şeridinin sayısı.
    ///
    /// ⚠ `marketAvailableBalance` İLE AYNI ŞEY DEĞİLDİR ve olmamalıdır.
    /// Havuzda duran para ile ŞU AN harcanabilen para farklıdır: açık bir
    /// pozisyonun marjı havuzdadır ama yeni emre veremezsin.
    ///
    /// 🔴 BU AYRIM BİR KEZ SİLİNDİ (2026-08-22, aynı gün geri alındı).
    /// Önce ikisi "aynı para için iki farklı sayı" sanıldı ve İKİSİ DE
    /// sunucunun `marketAvailableP1x` alanına bağlandı. O alan
    /// `getAvailableMarketMargin` = `maxRisk − usedMargin`, yani havuzun
    /// boyu değil KALANI. Sonuç: 1.000 P1X'i olan ve 40 P1X'i açık
    /// pozisyonda duran oyuncunun Cüzdan'ında %90 şeridi 900, %10 şeridi
    /// 60 yazıyordu — toplam 960. **60 P1X ekranda buharlaşıyordu.**
    ///
    /// Ders: iki sayının farklı olması tek başına kusur değildir; önce
    /// NEYİ ölçtükleri sorulur. Bu satır bir daha birleştirilmez —
    /// `tools/numbers/cuzdan_havuz_guard.py` nöbeti kırılmadan olmaz.
    var marketPoolAllocation: Double {
        guard isBarbellActive else { return 0 }
        if let dist = distributions?.first(where: { $0.pool == "MARKET" }) {
            return totalBalanceDouble * Double(dist.percentage) / 100.0
        }
        return totalBalanceDouble * 0.1
    }

    /// Allocated balance for SIGNAL pool based on distribution percentages.
    var signalPoolAllocation: Double {
        if let dist = distributions?.first(where: { $0.pool == "SIGNAL" }) {
            return totalBalanceDouble * Double(dist.percentage) / 100.0
        }
        return totalBalanceDouble * (isBarbellActive ? 0.9 : 1.0)
    }

    /// Manuel (MARKET) işlemler için harcanabilir tavan.
    ///
    /// 🔴 BARBELL KAPALIYKEN TÜM BAKİYEYİ DÖNÜYORDU — oysa sunucu o hâlde
    /// manuel emri TAMAMEN reddediyor (403 BARBELL_OFF). Yani istemci,
    /// sunucunun onurlandırmayacağı bir tavan vaat ediyordu. Sunucunun
    /// söylediği sayı artık birinci sırada ve o hâlde "0" geliyor.
    ///
    /// ⚠ VE DÜRÜST SINIR (ölçüldü): barbell kapalıyken bu dal oyuncuya
    /// ULAŞMIYOR — `CryptoView` LONG/SHORT'u önden yakalayıp `switch.2`
    /// sayfasını açıyor ("Cüzdana git" butonlu), `LongShortSheet` hiç
    /// doğmuyor. Yani buradaki "0" bir çıkmaz ÜRETMEZ; yalnız model
    /// sunucuyla aynı şeyi söylesin diye doğru. Numpad'in tavanı
    /// görünürken barbell daima AÇIKTIR.
    ///
    /// ⚠ Havuzun BÜYÜKLÜĞÜ için `marketPoolAllocation` — birleştirilmez.
    var marketAvailableBalance: Double {
        if let sunucu = marketAvailableP1x, let v = Double(sunucu) { return v }
        if isBarbellActive {
            if let marketPool = poolBalances.first(where: { $0.pool == "MARKET" }) {
                let balance = Double(marketPool.p1xBalance) ?? 0
                let reserved = Double(marketPool.p1xReserved) ?? 0
                let available = max(balance - reserved, 0)
                if available > 0 { return available }
            }
            return totalBalanceDouble * 0.1
        }
        return totalBalanceDouble
    }

    // MARK: - Backward compatibility aliases (eski kod usdBalance kullanıyor)
    var usdBalance: String { p1xBalance }
    var usdReserved: String { p1xReserved }
}

struct PoolWallet: Decodable, Identifiable {
    let id: String
    let memoryCoreId: String
    let pool: String
    let p1xBalance: String
    let p1xReserved: String
    let createdAt: String
    let updatedAt: String

    // Backward compat
    var usdBalance: String { p1xBalance }
    var usdReserved: String { p1xReserved }
    var walletId: String { memoryCoreId }
}

struct DistributionWallet: Decodable, Identifiable {
    let id: String
    let memoryCoreId: String
    let pool: String
    let percentage: Int

    var walletId: String { memoryCoreId }
}
