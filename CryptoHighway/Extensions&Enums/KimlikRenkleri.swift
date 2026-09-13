//
//  KimlikRenkleri.swift
//  CryptoHighway
//
//  KİMLİK DOKTRİNİ RENKLERİ — UI'DAN BAĞIMSIZ TEK KAYNAK (2026-09-13)
//  ==================================================================
//
//  🔴 NEDEN AYRI DOSYA VE NEDEN `Foundation`:
//  BUSHIDO/TEMPEST/TETSU renkleri depoda SEKİZ dosyada elle kopyalanmıştı
//  ve `kanon_hex_guard` onları göremiyordu — çünkü kopya tespiti KANONA
//  bağlı ve kanon eksikti. Üçü `Color.swift`e alınınca nöbet AYNI GÜN
//  15 kopya saydı.
//
//  Ama kopyaların ikisi `MantraVault` ve `RecordsLedger` içindeydi ve o iki
//  dosya BİLEREK `Foundation`-only: saf veri katmanı, SwiftUI'ya hiç
//  dokunmuyor (*"backend yok, client-side türetme"* — kendi başlıkları).
//  Renk sabitini almak için oraya `import SwiftUI` yazmak, tek bir dize
//  uğruna UI'yı model katmanına sokmak olurdu — kusuru düzeltirken mimariyi
//  bozmak. Bu yüzden DİZİLER burada, UI'dan bağımsız durur; `Color.swift`
//  token'ları bu dizilerden doğar, tersi değil.
//
//  ⚠ DEĞERLER DEĞİŞMEDİ. Bu dosya bir yeniden-renklendirme değil bir
//    TEKİLLEŞTİRMEDİR: kazanılan kimliğin rengi üç yerde üç kez yazılmaz.
//

import Foundation

/// Kimlik doktrini (IdentitySet) aksan renkleri — hex dize biçiminde.
///
/// Renkli karşılıkları: `Color.setBushido` · `.setTempest` · `.setTetsu`
/// (`Color.swift`, bu sabitlerden türer).
enum KimlikRenkleri {
    /// BUSHIDO — STILL HAND
    static let bushido = "D9A441"
    /// TEMPEST — STORMBORN
    static let tempest = "35E0FF"
    /// TETSU — UNBROKEN
    static let tetsu = "E0562B"
}
