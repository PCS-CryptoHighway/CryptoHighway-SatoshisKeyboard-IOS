//
//  FrameRatePump.swift
//  CryptoHighway
//
//  120 Hz TALEBİ — ProMotion'da yüksek kare hızını İSTEYEN sürücü.
//
//  ═══ NİYE VAR — READER'IN TEŞHİSİ DOĞRUYDU (2026-08-24) ═══════════════════
//  Reader: *"belki animasyon ve efektlerimiz 120 fps değildir; sayfa
//  geçişlerinden tut her şeyi 120 fps istiyorum."*
//
//  Ölçüldü ve teşhis doğrulandı:
//      SwiftUI `withAnimation` + `.animation(`   558   ← hepsi ana thread
//      `CABasicAnimation` (render server)          0
//      `preferredFrameRateRange` (120 talebi)      1   ← yalnız FPS HUD'unda
//
//  Yani oyunun 558 animasyonundan HİÇBİRİ yüksek kare hızı TALEP etmiyordu.
//
//  ═══ APPLE'IN GERÇEĞİ — iki ayrı şart ════════════════════════════════════
//  1) `CADisableMinimumFrameDurationOnPhone` (Info.plist) — bu olmadan
//     ProMotion donanımda bile ÜÇÜNCÜ TARAF her animasyon 60 fps'e KİLİTLİ.
//     ✅ Bizde VAR (Info.plist), yani tavan zaten açıktı.
//  2) Ama iPhone'da sistem, iPad Pro'daki gibi otomatik kare-pacing YAPMAZ:
//     yüksek hız AÇIKÇA istenmelidir. İstenmediğinde CoreAnimation ekranı
//     düşük hızda tutmayı seçer — pil için doğru, oyun için yanlış.
//
//  Kanonik teknik: boş bir `CADisplayLink` çalıştırmak ve üstünde
//  `preferredFrameRateRange` ile 120 istemek. Link hiçbir iş yapmaz; tek
//  görevi sisteme "şu an yüksek hıza ihtiyacım var" demektir.
//
//  ⚠ `preferredFrameRateRange` bir HINT'tir, GARANTİ değil. Sistem termal
//  duruma, pile ve yüke göre reddedebilir. Bu dosya "120 verir" DEMEZ;
//  "120 İSTER" der. Gerçekleşip gerçekleşmediğini `perf_sample` telemetrisi
//  ve `npm run perf:taban` (KAPI-1: min fps ≥110 VE hitch ≤5 ms/s) söyler.
//
//  ⚠ Low Power Mode'da sistem 60 Hz'i ZATEN geçmez — talep sessizce yok
//  sayılır. Bu yüzden orada hiç kurulmaz (boşuna pil yakmasın).
//
//  ═══ SÜRE — niye kısa ═════════════════════════════════════════════════════
//  Kaynağın kendi uyarısı: *"aşırı süre vermeyin, pil ömrünü düşürür."*
//  Talep bir ANI kapsar (geçiş, tören, tap tepkisi), bir OTURUMU değil.
//  Üst üste gelen talepler uzatır ama link tek kalır — 46 push rotasının
//  arka arkaya çalıştığı bir akışta 46 ayrı link kurmak felaket olurdu.
//

import QuartzCore
import UIKit

@MainActor
enum FrameRatePump {
    /// Tek link — talepler onu UZATIR, yenisini kurmaz.
    private static var link: CADisplayLink?
    /// Talebin bitiş anı (mutlak zaman). Yeni talep bunu ileri taşır.
    private static var bitis: CFTimeInterval = 0
    /// SÜREKLİ mod — `performance` preset'i seçiliyken açık kalır.
    ///
    /// 🔴 NİYE İKİ MOD VAR (2026-08-24): ilk yazım yalnız ANLIK talepti
    /// (geçiş başına 0,45 sn) ve Reader'ın istediği bu değildi:
    /// *"öyle bir ayar istiyorum ki 120 FIXED verebilmeli."*
    /// Anlık talep, geçişler arasında ekranın düşmesine izin verir —
    /// oyun içi 558 animasyonun hiçbiri o pencerede korunmaz.
    ///
    /// Sürekli mod tam olarak o boşluğu kapatır ve 558 dosyaya DOKUNMADAN
    /// hepsini kapsar: ekran zaten 120'deyse her animasyon 120'de çizilir.
    ///
    /// ⚠ Pil bedeli GERÇEK ve oyuncu onu SEÇEREK kabul eder — preset'in adı
    /// "PERFORMANS", alt yazısı "120 hedef". Varsayılan DEĞİLDİR.
    private static var surekli = false

    /// Bu cihaz gerçekten 120 Hz sunabiliyor mu?
    /// ⚠ `maximumFramesPerSecond` cihazın TAVANIDIR; o an neyin koştuğunu
    /// söylemez. 60 Hz bir cihazda talep kurmak yalnız pil yakar.
    static var yuksekHizVar: Bool {
        (UIScreen.main.maximumFramesPerSecond) > 60
    }

    /// `sure` saniye boyunca yüksek kare hızı İSTE.
    ///
    /// - Parameter sure: talebin ömrü. Bir ANI kapsamalı (geçiş/tören),
    ///   bir oturumu değil. Varsayılan `RDLMotion.panel`ın biraz üstü.
    static func iste(_ sure: Double = 0.45) {
        // Üç kapı — üçü de sessizce değil, GEREKÇELİ:
        //  · cihaz 120 sunamıyorsa talep anlamsız
        //  · Low Power'da sistem zaten 60'ı geçmez
        //  · oyuncu düşük-güç presetini SEÇTİYSE kararına saygı duyulur
        guard yuksekHizVar,
              !ProcessInfo.processInfo.isLowPowerModeEnabled,
              EffectsSettings.quality != .lowPower
        else { return }

        gozlemciyiKur()

        let simdi = CACurrentMediaTime()
        // `sure == 0` → SÜRESİZ (sürekli mod). `.infinity` yerine bayrak
        // kullanılır: zamanlayıcı hiç kurulmaz, yani kapanma yarışı doğmaz.
        if sure > 0 { bitis = max(bitis, simdi + sure) }

        if link == nil {
            let l = CADisplayLink(target: BosHedef.paylasilan, selector: #selector(BosHedef.bosAdim))
            // Aralığın ALT ucu da 120: "en az 120 istiyorum" demek, sistemin
            // araya düşük hızlı kareler sıkıştırmasını engeller.
            l.preferredFrameRateRange = CAFrameRateRange(minimum: 120, maximum: 120, preferred: 120)
            l.add(to: .main, forMode: .common)
            link = l
        }
        if !surekli { zamanlaKapat() }
    }

    /// Preset'e bakıp sürekli modu açar/kapar.
    ///
    /// `FPSCounterWindow.sync()` emsali: ayar ekranı toggle'ı ve uygulama
    /// açılışı STATİK olarak çağırır — reaktif bağ YOK, çünkü bu karar
    /// düşük frekanslıdır ve köke gözlem eklemek 120Hz bütçesini yer.
    static func senkronize() {
        let istenen = EffectsSettings.quality == .performance
        guard istenen != surekli else { return }
        surekli = istenen
        if istenen {
            iste(0)          // 0 = süresiz; `surekli` bayrağı kapatana kadar
        } else {
            birak()
        }
    }

    /// Arka-plan gözlemcisi BİR KEZ kurulur.
    ///
    /// Gözlemciyi burada kurmak, çağıranı bağlamamak içindir: `AppDelegate`e
    /// eklenseydi bu dosya "kendi temizliğini yapan" olmaktan çıkar ve bir
    /// gün biri o satırı silince talep arka planda pil yakmaya devam ederdi.
    /// Sınıfın kendi ömrünü kendi yönetmesi, unutulabilir bir adım bırakmaz.
    private static var gozlemciKuruldu = false

    private static func gozlemciyiKur() {
        guard !gozlemciKuruldu else { return }
        gozlemciKuruldu = true
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil, queue: .main,
        ) { _ in
            MainActor.assumeIsolated { birak() }
        }
        // Ön plana dönüşte sürekli mod GERİ KURULUR — yoksa oyuncu bir kez
        // uygulamadan çıktığında preset'i sessizce etkisiz kalırdı.
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil, queue: .main,
        ) { _ in
            MainActor.assumeIsolated {
                if surekli { surekli = false; senkronize() }
            }
        }
    }

    /// Talebi hemen bırak — arka plana geçerken çağrılır.
    /// Talebi bırak. ⚠ `surekli` bayrağını TEMİZLEMEZ: arka plandan dönen
    /// oyuncu preset'ini yeniden seçmek zorunda kalmamalı — `senkronize()`
    /// ön plana dönüşte onu geri kurar.
    static func birak() {
        link?.invalidate()
        link = nil
        bitis = 0
    }

    private static func zamanlaKapat() {
        let kalan = bitis - CACurrentMediaTime()
        guard kalan > 0 else { birak(); return }
        DispatchQueue.main.asyncAfter(deadline: .now() + kalan + 0.01) {
            // Bu arada talep uzatılmış olabilir; bitişe bakmadan kapatmak
            // aktif bir geçişin ortasında hızı düşürürdü.
            if CACurrentMediaTime() >= bitis { birak() }
        }
    }

    /// `CADisplayLink` hedefini GÜÇLÜ tutar; bu yüzden hedef, view değil
    /// ömrü belirli tek bir nesne olmalı (aksi hâlde retain döngüsü).
    private final class BosHedef {
        static let paylasilan = BosHedef()
        /// Bilerek boş: link'in tek görevi hız TALEP ETMEK, iş yapmak değil.
        @objc func bosAdim() {}
    }
}
