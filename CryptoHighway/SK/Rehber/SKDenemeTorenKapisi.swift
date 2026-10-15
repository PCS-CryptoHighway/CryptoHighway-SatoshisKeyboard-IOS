//
//  SKDenemeTorenKapisi.swift
//  CryptoHighway · Satoshi's Keyboard · deneme sinemasının TÖREN KAPISI (Blok 269 · T5)
//
//  ═══ MEKANİZMA 1 (`CelebrationExclusion` doktrini) ════════════════════════
//  Deneme sineması oyuncunun istemediği bir anda açılır (10./20. dakika,
//  replay, 30. dakika) → otomatik açılan kart: sunmadan ÖNCE
//  `quietForAutoPresent` okunur; sessizse `trialCeremonyActive` İLAN edilir
//  (öteki auto-present'ler bekler), değilse hiçbir şeye dokunulmaz ve tören
//  sırada bekler (gösterim servis kapatana dek durur). Kapanış iki yerden:
//  bitiriş ve `onDisappear` — bayrak sızarsa bütün törenler susar.
//
//  Saf (yalnız Foundation): `sk_deneme_toreni_guard` C1 bu dosyayı
//  `CelebrationExclusion.swift` ile `swiftc`de tek başına derleyip koşar.
//

import Foundation

enum SKDenemeTorenKapisi {
    /// Sessizse bayrağı yakar ve `true`; değilse dokunmaz ve `false`.
    /// Bayrak zaten yanıksa `quietForAutoPresent` `false`tur → ikinci açılış yok.
    static func ac() -> Bool {
        guard CelebrationExclusion.quietForAutoPresent else { return false }
        CelebrationExclusion.trialCeremonyActive = true
        return true
    }

    static func kapat() {
        CelebrationExclusion.trialCeremonyActive = false
    }
}
