//
//  SKCiftDegisim+Ses.swift
//  CryptoHighway
//
//  Onay 292 Kalem 2 — eşya çifti 24 sa değişiminin kalıcı «—»su (24 saatte işlem yok) adsız durur; VoiceOver sözü
//  onaylı ad + `ZeroLaw.unknown` («24 saatlik değişim BİLİNMİYOR» / «24h change UNKNOWN»; «BİLİNMİYOR» söz tablosuna
//  yazılmaz, YASA-12). Bilinen değer görünen baytla okunur. Ayrı dosya: `SKCiftDegisim.swift` nöbetin swiftc probunda
//  bağımsız derlenir (AppLocale / ZeroLaw'a bağlanmaz).
//

import Foundation

extension SKCiftDegisim {
    static func sesi(_ degisim: Double?, metin: String) -> String {
        degisim == nil ? AppLocale.t("a11y.noun.change24h") + " " + ZeroLaw.unknown : metin
    }
}
