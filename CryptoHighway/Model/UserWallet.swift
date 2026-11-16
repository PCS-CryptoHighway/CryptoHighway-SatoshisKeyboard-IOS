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
        totalBalanceDouble * havuzPaylari.market
    }

    /// SIGNAL havuzunun büyüklüğü — Cüzdan'da "%90" şeridinin sayısı.
    var signalPoolAllocation: Double {
        totalBalanceDouble * havuzPaylari.signal
    }

    /// 🔴 İKİ ŞERİDİN TEK KAYNAĞI — paylar TAMAMLAYICI çıkar (toplamları 1).
    ///
    /// ═══ KAPATILAN KUSUR (2026-09-10) ═══════════════════════════════════
    /// Önce iki şerit AYRI AYRI türetiliyordu ve kaynakları asimetrikti:
    ///
    ///     market  = dagitimPayi("MARKET") ?? 0.1     ← tabloyu okuyabilir
    ///     signal  = dagitimPayi("SIGNAL") ?? 0.9     ← tabloyu ASLA okuyamaz
    ///
    /// Çünkü sunucunun havuz kümesi `enum MemoryCorePool { MAIN ACTIVITY
    /// TERMINAL MARKET }` — **SIGNAL diye bir havuz YOK** (prisma/schema.prisma
    /// + `src/features/memoryCore/` taraması: 0 isabet). Yani `dagitimPayi
    /// ("SIGNAL")` yapısal olarak daima `nil`; SIGNAL şeridi her koşulda %90
    /// sabitine düşer. MARKET ise tabloyu onurlandırır.
    ///
    /// İki farklı kaynak ⇒ toplam artık bakiye DEĞİL. Gerçek üretim koduyla
    /// ölçüldü (1.000 P1X, barbell AÇIK):
    ///
    ///     MARKET=0  (bugünkü sunucu tohumu)  →  100 + 900 = 1000  (%100) ✓
    ///     MARKET=30 (setDistribution açılırsa) → 300 + 900 = 1200  (%120) ✗
    ///     MARKET=50                            → 500 + 900 = 1400  (%140) ✗
    ///
    /// **200–400 P1X ekranda YOKTAN VAR EDİLİYORDU.** Bugün patlamıyor çünkü
    /// sunucu her hesabı `MAIN=100, diğerleri 0` tohumluyor ve `setDistribution`
    /// ucu (`PUT /memory-cores/distribution`) iOS'tan **hiç çağrılmıyor** — yani
    /// kusur tam da o ucu bağlayacak turda patlayacaktı.
    ///
    /// ⚠ Bu kusuru asıl saklayan şey KODUN ALTINDAKİ YORUMDU: "Kapı toplam
    /// üzerinedir, tek havuz üzerine değil: bir gün `setDistribution`
    /// kullanılırsa (%70/%30 gibi) tablo devreye girer" — yorum tam da bu
    /// senaryo için GÜVENLİ olduğunu iddia ediyordu. Kapı toplam üzerineydi,
    /// evet; ama kapıdan sonra iki şerit AYRI kaynağa gidiyordu.
    ///
    /// 2026-08-22'nin AYNADAKİ GÖRÜNTÜSÜ: o gün para ekranda BUHARLAŞIYORDU
    /// (960/1000), bugün YOKTAN VAR EDİLİYOR (1200/1000). Tek yasa ikisini de
    /// kapatır: **iki şerit bakiyeyi PAYLAŞTIRIR, ondan bağımsız hesaplanmaz.**
    ///
    /// ⚠ SUNUCU GERÇEĞİ — DÜZELTİLDİ (2026-09-10, çürütme turu ÇÜRÜK-2):
    /// Buradaki eski cümle ("sunucu bunu doğrular… ikisi birlikte tam bakiye
    /// eder") yalnız MARKET payı %10 iken doğruydu. Ölçülen sunucu:
    /// `memoryCore.strategy.ts` `getMaxMarketRisk = toplam × 0.10` ve
    /// `mission.cycle.service.ts` `signalCapital = toplam × 0.90` — İKİSİ DE
    /// dağıtım tablosuna BAKMAZ; sunucunun barbell bölmesi SABİT 10/90'dır.
    /// Bu model tabloyu okur (YASA-2), sunucu okumaz: MARKET=%30 yazan bir
    /// tabloda ekran 300/700 gösterir, sunucu 100/900 ile açar. Bugün prod'da
    /// tablo tohumdur (MAIN=100, diğerleri 0 → YASA-3 ile 10/90) ve iOS'ta
    /// tabloyu değiştiren yüzey YOK; yani ayrışma GİZİL. Hangi tarafın
    /// gerçek olacağı bir ÜRÜN KARARIDIR ve hüküm defterinde AÇIK durur
    /// (`motor:butce-sinirinda-yarim-kalan-tur` → cuzdan-havuz). Bu yorum
    /// o karar verilmeden "sunucu doğruluyor" DEMEZ.
    ///
    /// Nöbet: `tools/numbers/cuzdan_havuz_guard.py` (YASA-1 TAMAMLAYICILIK) —
    /// artık metin taraması değil, bu dosyayı `swiftc` ile DERLEYİP sayı ölçer.
    ///
    /// Yüzdelerin TEK KAYNAĞI (2026-09-10, ÇÜRÜK-1): Cüzdan kartlarının "%90"/"%10"
    /// etiketleri eskiden elle yazılmış sabitlerdi ve şeritlerin sayısını
    /// yalanlayabiliyordu (MARKET=%30'da "90%" yazıp 700 basardı). Etiket de
    /// şerit de aynı paylardan türer:
    var marketPayYuzde: Int { Int((havuzPaylari.market * 100).rounded()) }
    var signalPayYuzde: Int { Int((havuzPaylari.signal * 100).rounded()) }

    private var havuzPaylari: (market: Double, signal: Double) {
        // Barbell KAPALI: sunucu manuel emri 403 BARBELL_OFF ile reddeder —
        // market şeridi 0, tüm sermaye sinyal tarafındadır.
        guard isBarbellActive else { return (0, 1) }
        let market = min(max(dagitimPayi("MARKET") ?? 0.1, 0), 1)
        // SIGNAL payı TÜRETİLİR, ayrıca okunmaz. Sunucuda SIGNAL havuzu
        // olmadığı için "sinyal payı" tanımı gereği MARKET'in tümleyenidir.
        return (market, 1 - market)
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
    ///
    /// 🔴 DÜZELTME (2026-09-10) — YUKARIDAKİ SATIR BİR GÜVENLİK İDDİASIYDI VE
    /// YANLIŞTI. Kapı gerçekten toplam üzerineydi, ama kapıdan SONRA iki şerit
    /// AYRI kaynağa gidiyordu ve `setDistribution` açıldığı an toplam %120'ye
    /// çıkıyordu. Kapı korunuyor (o ayrı bir kusuru, 2026-08-22 sıfırlarını
    /// kapatır); tamamlayıcılık artık `havuzPaylari`nın işi. Yorum kodu taklit
    /// eder: bu satır kusuru ANLATIRKEN kusurun ÜSTÜNÜ örtüyordu.
    ///
    /// ⚠ `havuz` parametresi olarak "SIGNAL" geçmek ANLAMSIZDIR — sunucunun
    /// `MemoryCorePool` kümesinde SIGNAL yok, dönüş daima `nil`.
    private func dagitimPayi(_ havuz: String) -> Double? {
        dagitimYuzdesi(havuz).map { Double($0) / 100.0 }
    }

    /// Aynı kuralın TAM SAYI hâli — Decimal aritmetiği için.
    ///
    /// 🔴 İKİ YERE YAZILMADI: `dagitimPayi` artık BUNU okuyor. Kuralı iki
    ///    yere yazmak, birini değiştirip ötekini unutmanın davetidir.
    private func dagitimYuzdesi(_ havuz: String) -> Int? {
        guard let dagitimlar = distributions else { return nil }
        let oyunHavuzlari = dagitimlar.filter { $0.pool == "MARKET" || $0.pool == "SIGNAL" }
        guard oyunHavuzlari.reduce(0, { $0 + $1.percentage }) > 0 else { return nil }
        guard let d = oyunHavuzlari.first(where: { $0.pool == havuz }) else { return nil }
        return d.percentage
    }

    // ══ DECIMAL PAYLAŞTIRMA — PARÇALAR BÜTÜNÜ AŞAMAZ ════════════════════
    //
    // 🔴 ÖLÇÜLEN KUSUR (2026-09-13, `karne/probe/wallet.png`):
    //
    //     ActivityTerminal  4,067,990,958,340,273.00
    //     ReaderSignals     3,661,191,862,506,246.00   ← gerçek ...245,70
    //     CryptoMarket        406,799,095,834,027.30
    //     ─────────────────────────────────────────
    //     parçalar          4,067,990,958,340,273.30   ← bütünden 0,30 FAZLA
    //
    // Sebep: paylaştırma `Double` ile yapılıyordu. `Double`ın çözünürlüğü
    // 4,5 katrilyonun üstünde 0,5'e çıkar ⇒ %90 satırı YUKARI yuvarlandı ve
    // hata OYUNCUNUN LEHİNE oldu. Yasa bunu ayrıca yasaklar.
    //
    // ⚠ BU DOSYANIN KENDİ YASASI ZATEN YAZILIYDI (2026-09-10, yukarıda):
    //   *"iki şerit bakiyeyi PAYLAŞTIRIR, ondan bağımsız hesaplanmaz."*
    //   Yazılıydı ama İKİ ÇARPMAYLA uygulanıyordu; iki çarpımın toplamı
    //   yuvarlama altında bütünü vermez. Aritmetik değil YAPI gerekiyordu:
    //   **biri hesaplanır, öteki KALANDIR.**

    /// Bakiye — kayıpsız. Sunucu zaten ondalık DİZE gönderiyor.
    var totalBalanceDecimal: Decimal {
        Decimal(string: p1xBalance, locale: Locale(identifier: "en_US_POSIX")) ?? 0
    }

    /// MARKET havuzu — AŞAĞI yuvarlanır (gösterim gerçeğin üstüne çıkamaz).
    ///
    /// X337 (TF 2017 `tr/a2-15-y6-cuzdan`): yuvarlama TAM P1X'e iner. Ekran sanal $ basar
    /// (÷100, iki hane) ⇒ görünen en küçük birim 1 P1X = 1 cent. İki ondalıklı P1X'e
    /// yuvarlanınca yarım cent iki şeritte de YUKARI basılıyordu: bakiye $97,95 iken
    /// ReaderSignals $88,16 + CryptoMarket $9,80 = $97,96 ve CryptoMarket, sunucunun
    /// tavanından (`getMaxMarketRisk` → `.floor()`: 979 P1X = $9,79, emir sayfasındaki
    /// çip) 1 cent fazla. Nöbet: `tools/numbers/x337_cuzdan_cent_guard.py`.
    var marketPoolAllocationDecimal: Decimal {
        guard isBarbellActive else { return 0 }
        let yuzde = min(max(dagitimYuzdesi("MARKET") ?? Self.sunucuPazarYuzdesi, 0), 100)
        return tamP1xPayi(yuzde: yuzde)
    }

    /// Sunucunun Barbell payı: `memoryCore.strategy.ts` `BARBELL_RISK_PERCENT = 0.10` (tabloya bakmaz).
    private static let sunucuPazarYuzdesi = 10

    /// Bakiyenin yüzde payı, TAM P1X'e AŞAĞI — pay hesabının ve yuvarlamasının TEK yeri (X337).
    /// Şerit (`marketPoolAllocationDecimal`) ve sunucu alanı yokken emir tavanı
    /// (`marketAvailableBalance`) aynı sayıyı buradan alır; sunucunun `getMaxMarketRisk`i de `.floor()`.
    private func tamP1xPayi(yuzde: Int) -> Decimal {
        var ham = totalBalanceDecimal * Decimal(yuzde) / 100
        var sonuc = Decimal()
        NSDecimalRound(&sonuc, &ham, 0, .down)
        return sonuc
    }

    /// SIGNAL havuzu — HESAPLANMAZ, ÇIKARILIR. İki şerit her ölçekte
    /// toplamı verir; bu bir aritmetik tercih değil YAPISAL bir garantidir.
    var signalPoolAllocationDecimal: Decimal {
        totalBalanceDecimal - marketPoolAllocationDecimal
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
            // X337 (ikinci denetim A-4): sunucu alanı yokken tavan sunucunun kuralıyla AYNI sayı — bakiyenin
            // %10'u, tam P1X'e aşağı. `× 0.1` yarım centi taşıyordu: 9.795 P1X'te emir çipi $9,80, Cüzdan
            // şeridi $9,79 (aynı rol, iki sayı). Pay sunucunun sabiti; tabloyu şerit okur (birleştirilmez).
            return NSDecimalNumber(decimal: tamP1xPayi(yuzde: Self.sunucuPazarYuzdesi)).doubleValue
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
