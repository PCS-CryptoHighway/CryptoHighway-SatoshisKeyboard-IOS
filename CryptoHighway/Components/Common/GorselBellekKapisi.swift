//
//  GorselBellekKapisi.swift
//  CryptoHighway
//
//  ═══════════════════════════════════════════════════════════════════════════
//  GÖRSEL BELLEK KAPISI — resim önbelleğinin TAVANI (2026-09-12)
//  ═══════════════════════════════════════════════════════════════════════════
//
//  🔴 NİYE DOĞDU — ÖLÇÜM, TAHMİN DEĞİL.
//
//  Prod `perf_sample` örnekleri (427 Release kaydı, ssh tüneliyle salt okur;
//  karne: sunucu deposu `karne/perf-yeniden-olcum-2026-09-12.md`) şunu söyledi:
//
//      bellek 71–74 MB  →  takılma 12,0 ms/s
//      bellek 74–79 MB  →  takılma 13,1
//      bellek 79–111 MB →  takılma 14,6
//      bellek 114–267 MB→  takılma 50,1        ← 3,4 KAT
//      r(bellek ↔ takılma) = 0,492
//
//  İlişki TEK YÖNLÜ ve en güçlü eksen bu. (Kıyas: aracın kendi hipotezi olan
//  "fiyat akışı" eksenini aynı veriyle sınadım — r = 0,243 ve bantlar tek
//  yönlü bile değildi; o hipotez ÇÜRÜDÜ ve ona düzeltme yazılmadı.)
//
//  Ve bellek GERİ İNMİYOR: Terminal (`tab.main`) p50 = 75 MB, ama ondan sonra
//  girilen HER ekranın MİNİMUMU 95–134 MB. Bir ekranın minimumu yüksekse yük
//  o ekrana GELMEDEN ÖNCE zaten vardı — yani sorun "şu ekran pahalı" değil,
//  "alınan yer BIRAKILMIYOR".
//
//  🔴 MEKANİZMA — SINIR HİÇ KONMAMIŞTI.
//  Depoda Kingfisher'ın önbellek yapılandırması HİÇBİR YERDE yok (ölçüldü:
//  `memoryStorage` · `totalCostLimit` · `ImageCache.default` → sıfır isabet).
//  Yapılandırma yoksa varsayılan geçerlidir ve Kingfisher'ın varsayılan bellek
//  tavanı CİHAZ BELLEĞİNİN %25'idir — bu cihazda yüzlerce MB. Yani tavan
//  vardı ama oyunun değil, kütüphanenin tavanıydı ve oyunun bütçesiyle
//  ilgisi yoktu.
//
//  Üstüne dokuz çağrı yeri `.cacheMemoryOnly()` diyor (`ItemIcon` dahil — yani
//  envanterdeki HER simge). O çağrı "diske yazma, YALNIZ RAM'de tut" demektir:
//  görseller ne diske iner ne de RAM'den düşer.
//
//  ⇒ BU DOSYA TEK BİR ŞEY YAPAR: tavanı OYUNUN bütçesine göre koyar.
//
//  ⚠ NE YAPMAZ (kapsam açıkça yazılı — kapsamadığını bilmek kapsadığını
//    sanmaktan iyidir):
//    · `.cacheMemoryOnly()` çağrı yerlerine DOKUNMAZ. Onları kaldırmak
//      görselleri diske indirir (RAM'i daha da düşürür) ama her yüzeyin
//      davranışını değiştirir — ayrı kalem, kendi önce/sonra kanıtıyla.
//    · Takılmanın TEK sebebinin bellek olduğunu İDDİA ETMEZ. r = 0,49 güçlü
//      ama tek başına açıklamaz; bu bir kalem, çözümün tamamı değil.
//
//  ⚠ KANIT SONRAKİ ÖRNEKLERDEN GELİR: bu değişiklik "kapandı" sayılmaz;
//    sunucu deposundaki `scripts/perf-taban-tunel.sh` yeniden koşar ve
//    114 MB üstü bandın payı düşmediyse kalem AÇIK kalır. Reader'a telefonda
//    ölçüm yaptırılmaz — HUD açıkken örnekler kendiliğinden düşüyor.
//

import Foundation
import Kingfisher

enum GorselBellekKapisi {

    /// RAM tavanı. Ölçülen taban ≈ 75 MB; görsellere 48 MB verildiğinde
    /// toplam, takılmanın 3,4 kat arttığı 114 MB eşiğinin ALTINDA kalır.
    ///
    /// ⚠ SAYI UYDURULMADI, ÖLÇÜMDEN TÜRETİLDİ — ama bir TAHMİNDİR ve öyle
    ///   yazılıdır: doğru sayı, sonraki örneklerde 114 MB üstü bandın payını
    ///   düşüren sayıdır. Düşmezse burası yeniden ayarlanır.
    static let ramTavaniBayt: Int = 48 * 1024 * 1024

    /// Diskte kalma süresi. Simgeler DEĞİŞMEYEN varlıklardır; bir haftalık
    /// ömür, tekrar indirmeyi de RAM'de tutmayı da gereksiz kılar.
    static let diskOmruGun: TimeInterval = 7 * 24 * 60 * 60

    /// Disk tavanı — süresiz büyüyen bir önbellek de bir sızıntıdır.
    static let diskTavaniBayt: UInt = 200 * 1024 * 1024

    /// Uygulama açılışında BİR KEZ çağrılır (`AppDelegate`).
    static func kur() {
        let onbellek = ImageCache.default
        onbellek.memoryStorage.config.totalCostLimit = ramTavaniBayt
        // Adet tavanı da konur: çok sayıda KÜÇÜK görsel maliyet tavanını
        // doldurmadan da sözlüğü şişirir (her giriş kendi defter yükünü taşır).
        onbellek.memoryStorage.config.countLimit = 150
        onbellek.diskStorage.config.sizeLimit = diskTavaniBayt
        onbellek.diskStorage.config.expiration = .seconds(diskOmruGun)

        // 🔴 ARKA PLANDA RAM BIRAKILIR. iOS arka plandaki uygulamayı bellek
        //    baskısında ÖLDÜRÜR; oyuncu geri döndüğünde açılışı yeniden yaşar
        //    (ölçümde `acilis` fazı en kötü faz: 55,5 ms/s). Görselleri arka
        //    planda tutmanın bir faydası yok, bedeli var.
        onbellek.memoryStorage.config.cleanInterval = 30
        onbellek.memoryStorage.config.expiration = .seconds(300)
    }
}
