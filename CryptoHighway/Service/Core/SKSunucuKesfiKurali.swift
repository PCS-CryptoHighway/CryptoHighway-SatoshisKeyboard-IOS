//
//  SKSunucuKesfiKurali.swift
//  CryptoHighway
//
//  2026-09-28 · dal `sk-bonjour` — yerel sunucunun Bonjour keşfi, ağsız kurallar.
//
//  ARAYÜZSÜZ VE AĞSIZ: `tools/numbers/sunucu_kesfi_guard.py` bu dosyayı
//  `sunucu_kesfi_probe.swift` ile swiftc'de derler ve tabloyu KOŞAR. Ağ işi
//  (`NWBrowser`) `SKSunucuKesfi.swift`te; karar burada.
//

import Foundation

enum SKSunucuKesfiKurali {
    /// Sunucunun yayın adı — `Server/src/core/process/bonjour-yayini.ts`
    /// `SK_BONJOUR_SERVIS_ADI` ile BİREBİR (nöbet iki tarafı okur). Nötr ad:
    /// Mac'in makine adı (`….local`) kişisel ad taşıyabilir, ikiliye girmez.
    static let servisAdi = "SK Dev Server"

    /// Servis türü biçimi: `_ad._tcp` (RFC 6335: ad ≤ 15 karakter).
    static func servisTuruGecerli(_ tur: String) -> Bool {
        tur.range(of: "^_[a-z0-9-]{1,15}\\._tcp$", options: .regularExpression) != nil
    }

    /// Servis türü Info.plist `NSBonjourServices`ten okunur (tür TEK kaynakta:
    /// iOS'un yerel ağ izni de aynı listeyi okur). İlk geçerli öğe.
    static func servisTuru(_ deger: Any?) -> String? {
        (deger as? [Any])?.compactMap { $0 as? String }.first(where: servisTuruGecerli)
    }

    /// Keşif anahtarı: Info.plist `SKBonjourKesfi` = `$(SK_BONJOUR_KESFI)`;
    /// yalnız "YES" açar (Debug + testflight.sh). Boş/NO = keşif YOK — App Store
    /// derlemesi yerel ağı ARAMAZ ve izin sorusu çıkmaz.
    /// Makine değeri: büyütülmez, yerelsiz karşılaştırılır (`buyuk_harf_yereli_guard` B1;
    /// dosya `swiftc` ile tek başına derlendiği için `BuyukHarf` yardımcısı alınamaz).
    static func acikMi(_ deger: Any?) -> Bool {
        (deger as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            .compare("YES", options: .caseInsensitive, locale: nil) == .orderedSame
    }

    /// Çözülen IPv4 kabul edilir mi? Yalnız özel ağ (RFC 1918: 10/8 ·
    /// 172.16/12 · 192.168/16) — `api-kapisi.sh`in izin listesiyle aynı. Aynı
    /// ağdaki sahte bir yayın uygulamayı genel bir adrese çeviremez.
    /// Loopback yalnız simülatörde (Mac'in kendisi); telefonda anlamsızdır.
    static func kabulEdilir(ipv4 b: [UInt8], loopbackSerbest: Bool) -> Bool {
        guard b.count == 4 else { return false }
        if b[0] == 10 { return true }
        if b[0] == 172 && (16...31).contains(b[1]) { return true }
        if b[0] == 192 && b[1] == 168 { return true }
        if loopbackSerbest && b[0] == 127 { return true }
        return false
    }

    /// Bulunan servisin taban adresi: IP + port, AD DEĞİL. `.local` adı hiçbir
    /// yolda üretilmez; kabul edilmeyen IP'de `nil`.
    static func adres(ipv4 b: [UInt8], port: UInt16, loopbackSerbest: Bool) -> URL? {
        guard port > 0, kabulEdilir(ipv4: b, loopbackSerbest: loopbackSerbest) else { return nil }
        return URL(string: "http://" + b.map { String($0) }.joined(separator: ".") + ":" + String(port))
    }

    /// Etkin taban sırası — TEK KURAL: bu oturumda keşifle bulunan adres,
    /// yoksa derlemeye gömülü adres (`SKAPIBase`), o da yoksa `nil` (OFFLINE).
    static func etkin(kesif: URL?, gomulu: URL?) -> URL? {
        kesif ?? gomulu
    }
}
