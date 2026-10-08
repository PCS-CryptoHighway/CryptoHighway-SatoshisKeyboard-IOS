//
//  SKSaat.swift
//  CryptoHighway · SK çekirdeği
//
//  UYANIŞIN SAATİ — cihazın saatine GÜVENMEYEN zaman
//  =================================================
//
//  Uyanışın 13 vuruşu, serinin gün sınırı ve strike'ın geri sayımı aynı saate
//  bakmak zorunda. Cihazın saati o saat DEĞİLDİR: oyuncu değiştirebilir,
//  sürüklenebilir, uçak modundan farklı dönebilir. Bu yüzden sunucuda
//  `GET /sk/time` var (M1-B1'de doğdu) ve bu dosya onun istemci tarafıdır.
//
//  ═══ İKİ AYRI ZAMAN — KARIŞTIRILIRSA İKİSİ DE BOZULUR ════════════════════
//   · **Duvar saati** (`epochMs`) — "şu an hangi an". Sunucuyla hizalanır.
//     Gün sınırı, kilitlenme anı, zaman damgası bunu okur.
//   · **Tek yönlü süre** (`monotonMs`) — "ne kadar geçti". Sistem uykuya
//     dalsa da geri gitmez, kullanıcı saati değiştirse de etkilenmez.
//     Animasyon ve vuruş ilerleyişi bunu okur.
//
//  ⚠ Bir geri sayımı duvar saatiyle sürmek, oyuncunun saati geri almasıyla
//    süreyi uzatmasına izin verirdi. Bir gün sınırını monoton saatle sürmek
//    ise uygulamayı kapatınca sınırı kaybettirirdi. İkisi ayrı tutuluyor.
//
//  ═══ SAF ═════════════════════════════════════════════════════════════════
//  Bu dosya `Date()` ya da `CACurrentMediaTime()` ÇAĞIRMAZ; ikisini de
//  dışarıdan alır. Sebep ölçülebilirlik: bir saat, kendi kaynağını kendi
//  okuyorsa sınanamaz. Üretimde `SKSistemZamani` bağlanır, ölçümde sabit
//  sayılar verilir.
//
//  ═══ BAĞLANDI (M5 · I6-b, 2026-10-01) ═══════════════════════════════════
//  Kaynak `SKSistemZamani.swift` (bu klasör); `GET /sk/time` istemcisi ve
//  uygulamanın tek örneği `SK/Sunum/SKOyunSaati.swift`. İlk okuyucu sunum
//  panelinin oyun saati; geri sayım yazan ekranlar (M3/M4) `Date()`dan buna
//  sonra geçer — bu taşta değil.
//

import Foundation

/// Zamanın iki kaynağı. Üretimde sistem, ölçümde sabit.
public protocol SKZamanKaynagi {
    /// Duvar saati — 1970'ten beri geçen milisaniye.
    var cihazEpochMs: Int64 { get }
    /// Tek yönlü süre — başlangıcı önemsiz, yalnız FARKI anlamlı.
    var monotonMs: Int64 { get }
}

/// Uyanışın saati. Sunucu farkını tutar, iki zamanı da verir.
public struct SKSaat {
    /// Sunucu ile cihaz arasındaki fark (sunucu − cihaz), ms.
    /// Hiç hizalanmadıysa `nil` — ve bu bilinmezlik SAKLANMAZ:
    /// `hizalandiMi` false ise ekran OFFLINE/bilinmiyor gösterir.
    public private(set) var sunucuFarkiMs: Int64?

    public init(sunucuFarkiMs: Int64? = nil) {
        self.sunucuFarkiMs = sunucuFarkiMs
    }

    public var hizalandiMi: Bool { sunucuFarkiMs != nil }

    /// `GET /sk/time` cevabıyla hizalar.
    ///
    /// `gidisDonusMs` verilirse sunucu anına yolun YARISI eklenir: cevap
    /// yazıldığı anda değil, elimize geçtiği anda okunuyor. Yarı-yol
    /// varsayımı kabadır ama YÖNÜ doğrudur ve ölçülebilir; hiç düzeltmemek
    /// saati sistematik olarak geri bırakırdı.
    public mutating func hizala(sunucuEpochMs: Int64, cihazEpochMs: Int64, gidisDonusMs: Int64 = 0) {
        let tekYon = max(0, gidisDonusMs) / 2
        sunucuFarkiMs = (sunucuEpochMs + tekYon) - cihazEpochMs
    }

    /// Hizalanmış duvar saati. Hizalanmadıysa cihazın saatini döner —
    /// ve `hizalandiMi` bunun bir TAHMİN olduğunu söyler.
    public func simdiEpochMs(cihazEpochMs: Int64) -> Int64 {
        cihazEpochMs + (sunucuFarkiMs ?? 0)
    }

    /// Aynı soru, kaynağın kendisiyle (üretimde `SKSistemZamani`).
    public func simdiEpochMs(_ kaynak: SKZamanKaynagi) -> Int64 {
        simdiEpochMs(cihazEpochMs: kaynak.cihazEpochMs)
    }

    /// Bir başlangıçtan bu yana geçen süre (monoton kaynaktan).
    public func gecenMs(baslangicMonotonMs: Int64, simdiMonotonMs: Int64) -> Int64 {
        max(0, simdiMonotonMs - baslangicMonotonMs)
    }

    /// Uyanışta `gecenMs` kadar süre geçtiğinde hangi vuruş yürürlükte?
    /// `waking` bu aramaya girmez: onu oyuncunun tuşu doğurur (bkz.
    /// `SKUyanisVuruslari`).
    public func vurus(gecenMs: Int64) -> SKVurus? {
        SKUyanisVuruslari.tabloVurusu(saniye: Double(gecenMs) / 1000)
    }
}
