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
        if let pay = dagitimPayi("MARKET") { return totalBalanceDouble * pay }
        return totalBalanceDouble * 0.1
    }

    /// SIGNAL havuzunun büyüklüğü — Cüzdan'da "%90" şeridinin sayısı.
    var signalPoolAllocation: Double {
        if let pay = dagitimPayi("SIGNAL") { return totalBalanceDouble * pay }
        return totalBalanceDouble * (isBarbellActive ? 0.9 : 1.0)
    }

    /// Dağıtım tablosundaki pay — **tablo anlamlı DEĞİLSE `nil`**.
    ///
    /// 🔴 BU KAPI OLMADAN CÜZDAN TÜM PARAYI SIFIR GÖSTERİYORDU (2026-08-22).
    /// Zincir üç halkalıydı ve üçü de tek tek ölçüldü:
    ///   1. Sunucu her hesabı `percentage: pool === 'MAIN' ? 100 : 0` ile
    ///      yaratıyor → MARKET ve SIGNAL satırları VAR, değerleri **0**.
    ///   2. `setDistribution` ucu var ama iOS onu **hiç çağırmıyor**
    ///      (repo taraması: 0 çağrı) → sıfırlar ömür boyu kalıyor.
    ///   3. Sunucunun GERÇEK kuralı sabit: `BARBELL_RISK_PERCENT = 0.10`.
    ///      `getMaxMarketRisk` dağıtım tablosuna **bakmıyor** bile.
    /// Yani istemci, sunucunun kullanmadığı ölü bir tabloyu birinci sırada
    /// okuyordu: `first(where:)` satırı BULUYOR, yüzde 0, sonuç 0. Ekran
    /// "%90" yazıp altına 0, "%10" yazıp altına 0 basıyordu — 1.000 P1X'i
    /// olan oyuncunun Cüzdan'ında **hiçbir yerde para görünmüyordu**.
    ///
    /// Ders (`?? 0` ailesinin akrabası): bir kaydın VAR OLMASI, o kaydın
    /// ANLAMLI olduğunu göstermez. `first(where:)` bulduğu için "veri var"
    /// sanılıyordu; oysa bulunan şey hiç doldurulmamış bir varsayılandı.
    ///
    /// Kapı toplam üzerinedir, tek havuz üzerine değil: bir gün
    /// `setDistribution` kullanılırsa (%70/%30 gibi) tablo devreye girer;
    /// bugün olduğu gibi hepsi 0 iken barbell kuralı konuşur.
    private func dagitimPayi(_ havuz: String) -> Double? {
        guard let dagitimlar = distributions else { return nil }
        let oyunHavuzlari = dagitimlar.filter { $0.pool == "MARKET" || $0.pool == "SIGNAL" }
        guard oyunHavuzlari.reduce(0, { $0 + $1.percentage }) > 0 else { return nil }
        guard let d = oyunHavuzlari.first(where: { $0.pool == havuz }) else { return nil }
        return Double(d.percentage) / 100.0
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
