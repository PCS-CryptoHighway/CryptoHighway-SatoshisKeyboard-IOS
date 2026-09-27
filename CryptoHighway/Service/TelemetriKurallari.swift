//
//  TelemetriKurallari.swift
//  CryptoHighway
//
//  TELEMETRİ GÖNDERİM KURALLARI — ARAYÜZSÜZ, ÖLÇÜLEBİLİR.
//
//  NEDEN VAR (DENETIM-IAP-RESTORE-2026-09-28 §4): TF 2008 Restore denemesinde
//  `restore_outcome` satırları 11 dakika kuyrukta bekledi ve sonra 429'a çarptı.
//  İki kusur üst üste gelmişti:
//    T2 — `sentThisSession` süreç ömrü boyunca sayıyordu: 08:25'te açılan
//         süreç 16:20'de 120 tavanına dayanmış, `drain()` sessizce durmuştu.
//    T1 — yeniden açılışta biriken 30 satır AYNI SANİYEDE gitti; sunucunun
//         cihaz kovası (dakikada 30) başlık gelmediği için IP'ye düşmüştü.
//  Ve kuyruk 60'ı aşınca EN ESKİ satır atılıyordu — para olayı (restore
//  sonucu, teslim sayımı) sıradan olayla birlikte düşebilirdi.
//
//  Bu dosya o üç kuralı SwiftUI/UIKit/StoreKit'ten bağımsız tutar ki nöbet
//  (`telemetri_gonderim_guard.py`) onları swiftc ile derleyip GERÇEKTEN
//  koştursun: 8 saat açık süreç, 60'lık birikmiş kuyruk, taşan kuyruk —
//  hepsi tabloda. Kod okumak ölçüm değildir.
//
//  `RestoreOlcu` da buradadır: `AppStore.sync()` hatası kapalı bir sözlüğe
//  düşer (`network` · `cancelled` · `system` …), serbest metin ASLA. Hata
//  metni yalnız cihaz loguna gider; telemetriye sınıf, kod ve alan adı gider.
//

import Foundation
import StoreKit

/// Kayan pencereli hız kuralı — süreç ömrü sayacının yerine.
///
/// İki sınır birden: pencere başına tavan (uzun açık süreç bir daha SUSMAZ,
/// çünkü pencere kayar) ve ardışık iki gönderim arası en az `aralik` saniye
/// (birikmiş kuyruk tek saniyede sunucunun dakikalık kovasına çarpmaz).
/// Zaman `ProcessInfo.systemUptime` gibi tekdüze bir saatten gelir; duvar
/// saati değil (saat değişince pencere kaymasın).
struct TelemetriGonderimKurali {
    let pencere: TimeInterval
    let tavan: Int
    let aralik: TimeInterval
    /// Pencere içindeki başarılı gönderim anları (artan sıra).
    private(set) var gonderimler: [TimeInterval] = []

    init(pencere: TimeInterval, tavan: Int, aralik: TimeInterval) {
        self.pencere = pencere
        self.tavan = max(1, tavan)
        self.aralik = max(0, aralik)
    }

    /// Şimdi gönderilebilir mi; değilse KAÇ SANİYE sonra. 0 = serbest.
    mutating func bekleme(simdi: TimeInterval) -> TimeInterval {
        buda(simdi: simdi)
        var b: TimeInterval = 0
        if let son = gonderimler.last {
            b = max(b, son + aralik - simdi)
        }
        if gonderimler.count >= tavan, let enEski = gonderimler.first {
            b = max(b, enEski + pencere - simdi)
        }
        return max(0, b)
    }

    /// Başarılı bir gönderim gerçekleşti (yalnız sunucu kabul ettiğinde).
    mutating func kaydet(simdi: TimeInterval) {
        gonderimler.append(simdi)
        buda(simdi: simdi)
    }

    private mutating func buda(simdi: TimeInterval) {
        let esik = simdi - pencere
        // `>=` değil `>`: t=0'da kaydedilen, t=pencere'de pencereden ÇIKAR.
        gonderimler.removeAll { $0 <= esik }
    }
}

/// Kuyruk taşması ve gönderim sırası — para olayı korunur, para önce gider.
enum TelemetriKuyrugu {
    /// `yeni`yi ekler; kuyruk `tavan`ı aşarsa korunmayan EN ESKİ satır düşer.
    /// Hepsi korunuyorsa ve gelen korunmuyorsa GELEN düşer; hepsi korunuyorsa
    /// ve gelen de korunuyorsa en eski korunan düşer (kuyruk sonsuz büyümez).
    static func ekle<T>(_ kuyruk: [T], _ yeni: T, tavan: Int, korunur: (T) -> Bool) -> [T] {
        var k = kuyruk
        k.append(yeni)
        while k.count > max(1, tavan) {
            if let i = k.firstIndex(where: { !korunur($0) }) {
                k.remove(at: i)
            } else {
                k.removeFirst()
            }
        }
        return k
    }

    /// Bir sonraki gönderilecek satırın dizini: ilk korunan (para) satır;
    /// yoksa FIFO (en eski). Boş kuyrukta nil.
    static func siradaki<T>(_ kuyruk: [T], korunur: (T) -> Bool) -> Int? {
        guard !kuyruk.isEmpty else { return nil }
        return kuyruk.firstIndex(where: korunur) ?? 0
    }

    /// Kuyruktaki ham zarftan `meta.event` adı. Zarf bir kez serileştirilip
    /// saklandığı için (`eid` sözleşmesi) okuma JSON üzerinden yapılır; bozuk
    /// gövde nil döner, çökmez.
    static func olayAdi(_ govde: Data) -> String? {
        guard let nesne = try? JSONSerialization.jsonObject(with: govde) as? [String: Any],
              let meta = nesne["meta"] as? [String: Any] else { return nil }
        return meta["event"] as? String
    }
}

/// `restore_outcome` / `unfinished_scan` ölçülerinin KAPALI sözlükleri.
enum RestoreOlcu {
    /// `AppStore.sync()` hatasının sınıfı — `none` · `cancelled` · `network` ·
    /// `system` · `storefront` · `not_entitled` · `unsupported` · `unknown` ·
    /// `other`. Serbest metin yoktur; tanınmayan her şey `other`dır.
    static func syncHatasi(_ hata: Error?) -> String {
        guard let hata else { return "none" }
        if hata is CancellationError { return "cancelled" }
        if hata is URLError { return "network" }
        if let sk = hata as? StoreKitError {
            switch sk {
            case .userCancelled: return "cancelled"
            case .networkError: return "network"
            case .systemError: return "system"
            case .notAvailableInStorefront: return "storefront"
            case .notEntitled: return "not_entitled"
            case .unknown: return "unknown"
            default: return "unsupported"
            }
        }
        return "other"
    }

    /// Hatanın sayısal kodu (0-99999'a kırpılır). `systemError` için ALTTAKİ
    /// hatanın kodu (ASDErrorDomain 509 "hesap yok" gibi) — sınıfı ayıran o.
    static func syncKodu(_ hata: Error?) -> String {
        guard let hata else { return "0" }
        let ns = altHata(hata) as NSError
        return String(max(0, min(abs(ns.code), 99_999)))
    }

    /// Hatanın alanı (domain) — yalnız bilinen Apple alanları kısa adla
    /// (`asd` · `sk` · `url` · `amsk` · `ams`); gerisi `other`. Alan adı
    /// serbest metindir ve olduğu gibi gönderilmez.
    static func syncAlani(_ hata: Error?) -> String {
        guard let hata else { return "none" }
        let alan = (altHata(hata) as NSError).domain
        switch alan {
        case "ASDErrorDomain": return "asd"
        case "SKErrorDomain": return "sk"
        case NSURLErrorDomain: return "url"
        case "AMSErrorDomain": return "ams"
        case "AMSKErrorDomain": return "amsk"
        case "StoreKit.StoreKitError", "StoreKitError": return "storekit"
        default: return "other"
        }
    }

    private static func altHata(_ hata: Error) -> Error {
        if let sk = hata as? StoreKitError {
            switch sk {
            case .systemError(let ic): return ic
            case .networkError(let ic): return ic
            default: return hata
            }
        }
        return hata
    }
}
