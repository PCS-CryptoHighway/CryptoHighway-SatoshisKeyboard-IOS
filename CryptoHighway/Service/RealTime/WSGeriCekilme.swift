//
//  WSGeriCekilme.swift
//  CryptoHighway
//
//  M1-D onarım A1 (DENETIM-M1D-E2E-2026-09-28): WS yeniden bağlanma politikası — SAF.
//
//  Eski hâl: `maxReconnectAttempts = 5` (1.3 mirası) → 1-2-4-8-16 s denemesinden sonra
//  (~31 s) servis `.failed("Max reconnect attemps reached")` ile DURUYORDU; sunucu
//  geri gelse de terminal sonsuza dek OFFLINE kalıyor, ön plana gelmek de kurtarmıyordu.
//  Yeni hâl: sınır yok, gecikme `tavan`da sabitlenir, sonsuz denenir; ön plana
//  gelişte sayaç sıfırlanıp hemen denenir (RealTimeService).
//
//  Saf tutuldu: `tools/numbers/ws_geri_cekilme_guard.py` bu dosyayı swiftc ile derleyip
//  "kesinti 60 s → dönüşten sonra ilk başarılı deneme ≤ tavan + 5 s" iddiasını koşar.
//

import Foundation

enum WSGeriCekilme {
    /// Gecikme tavanı (sn). Kesinti ne kadar uzarsa uzasın sunucu döndükten sonra
    /// en geç bu kadar (+ bağlanma süresi) içinde CANLI'ya dönülür.
    static let tavan: TimeInterval = 30
    /// İlk gecikme (sn); her denemede iki katına çıkar.
    static let taban: TimeInterval = 1

    /// `deneme` 1'den başlar: 1 → 1 s, 2 → 2 s, 3 → 4 s … tavan.
    static func gecikme(deneme: Int, tavan: TimeInterval = tavan) -> TimeInterval {
        let n = max(1, deneme)
        // 2^(n-1) taşmasın: 2^20 s zaten her tavandan büyük.
        let us = Double(min(n - 1, 20))
        return min(tavan, taban * pow(2, us))
    }

    /// Deneme sınırı. `nil` = sonsuz (A1). Sayı yazılırsa servis o denemeden sonra
    /// durur ve kesinti sonsuz OFFLINE olur — nöbet bunu kırmızı yakar.
    static let azamiDeneme: Int? = nil

    /// Simülasyon (nöbet + belge): sunucu `t = 0`da düşer, `kesinti` sn sonra döner.
    /// Her deneme anında (bağlanma süresi `baglanma` sn) sunucu yoksa başarısız olur
    /// ve bir sonraki gecikme planlanır. Dönen değer: sunucu döndükten sonra CANLI'ya
    /// kadar geçen süre (sn); servis durursa `nil`.
    static func donustenSonraCanli(
        kesinti: TimeInterval,
        tavan: TimeInterval = tavan,
        azamiDeneme: Int? = azamiDeneme,
        baglanma: TimeInterval = 0.5
    ) -> TimeInterval? {
        var t: TimeInterval = 0
        var deneme = 0
        while true {
            if let azami = azamiDeneme, deneme >= azami { return nil }
            deneme += 1
            t += gecikme(deneme: deneme, tavan: tavan)
            if t >= kesinti { return t + baglanma - kesinti }
            t += baglanma
        }
    }
}
