//
//  SKYanitSirasi.swift
//  CryptoHighway · Satoshi's Keyboard · yenileme sırası (X162)
//
//  ═══ «UÇUŞTAKİ ESKİ YANIT SON HÂL OLMAZ» ═══════════════════════════════════
//  X157 rol taraması: Arcade · Event yenilemesi (`yenilemeSurada`), Signal
//  pozisyonları ve LeaderBoard ilk sayfası (`guard !isLoading…`) iki biçimde
//  eski veriyi son hâl yapıyordu:
//   (1) Uçuş sürerken gelen «değişti» sinyali (WS karesi · `.gameActionPerformed`
//       · tahta/dönem değişimi) ATILIYORDU → değişiklikten ÖNCE çıkmış isteğin
//       yanıtı son hâl oluyordu (LeaderBoard'da önceki tahtanın sıralaması yeni
//       filtrenin altında kalıyordu).
//   (2) Kapıyı atlayan yollar (`gir()`/`al()` sonrası `yenile()`, `sec()`) ikinci
//       bir isteği üst üste çıkarıyordu; geç dönen ESKİ yanıt yenisini eziyordu.
//  Kural: her istek bir numara alır; yalnız o alanda EN SON çıkan isteğin yanıtı
//  (başarı da düşüş de) yazar, eskisi atılır. Uçuşta gelen sinyal atılmaz,
//  biriktirilir: uçuş bitince bir tur daha okunur. Canlı (WS) değer isteğin
//  çıkışından SONRA geldiyse yanıt onu ezmez.
//
//  Yalnız Foundation (`x162_yanit_sirasi_guard` swiftc'de derler).
//

import Foundation

/// Alan başına istek numarası. Anahtar = yanıtın yazdığı alan ailesi
/// (ör. "liste", "girisler", "acik"); aynı anahtarda yalnız son numara yazar.
struct SKYanitSirasi {
    private var son: [String: Int] = [:]

    /// Yeni istek çıkıyor: numarasını verir. Aynı anahtarda daha önce çıkmış
    /// her isteğin yanıtı bundan sonra yazmaz (çağrıp numarayı atmak =
    /// uçuştaki eski yanıtları geçersiz kılmak).
    @discardableResult
    mutating func basla(_ anahtar: String = "") -> Int {
        let n = (son[anahtar] ?? 0) + 1
        son[anahtar] = n
        return n
    }

    /// Yanıt yazabilir mi: yalnız bu anahtarda EN SON çıkan istek. `sonNo()`
    /// ile alınmış nesil (ör. sayfa devamı) de aynı kapıdan geçer: hiç istek
    /// çıkmadıysa nesil 0'dır ve yazar.
    func yazar(_ anahtar: String = "", _ no: Int) -> Bool {
        (son[anahtar] ?? 0) == no
    }

    /// Şu ana dek çıkmış son numara — canlı değerin damgası (`canliKalir`).
    func sonNo(_ anahtar: String = "") -> Int {
        son[anahtar] ?? 0
    }

    /// Canlı (WS) değer, numarası `yanitNo` olan istek çıktıktan SONRA geldiyse
    /// (damga = geldiği andaki `sonNo` ≥ `yanitNo`) yanıt onu ezmez.
    static func canliKalir(canliDamga: Int?, yanitNo: Int) -> Bool {
        guard let d = canliDamga else { return false }
        return d >= yanitNo
    }

    /// Sohbet geçmişi (eskiden yeniye) yerel listenin YERİNE geçer; ama geçmişte
    /// olmayan ve geçmişin en yenisinden SONRA canlı gelmiş yerel mesajlar sonda
    /// kalır (geçmiş isteği uçarken gelen canlı mesaj silinmez). `an`: ISO-8601
    /// (sunucunun tek biçimi; sözlük sırası = zaman sırası).
    static func gecmisBirlestir<T>(gecmis: [T], yerel: [T], kimlik: (T) -> String, an: (T) -> String) -> [T] {
        let var_ = Set(gecmis.map(kimlik))
        let sinir = gecmis.map(an).max() ?? ""
        return gecmis + yerel.filter { !var_.contains(kimlik($0)) && an($0) > sinir }
    }
}

/// «Değişti» sinyali kapısı: uçuşta gelen sinyal ATILMAZ — biriktirilir; uçuş
/// bitince tek tur daha okunur (kare yağmuru tek ek okumaya iner).
struct SKYenilemeKapisi {
    private(set) var suruyor = false
    private(set) var bekleyen = false

    /// Sinyal geldi. `true` = şimdi oku; `false` = uçuş var, bitince yeniden okunacak.
    mutating func iste() -> Bool {
        if suruyor {
            bekleyen = true
            return false
        }
        suruyor = true
        return true
    }

    /// Uçuş bitti. `true` = arada sinyal geldi, bir tur daha (kapı kapalı kalır);
    /// `false` = kapı açıldı.
    mutating func bitti() -> Bool {
        if bekleyen {
            bekleyen = false
            return true
        }
        suruyor = false
        return false
    }

    /// Ekran kapandı: kapı açılır, biriken sinyal düşer (571b: kapılı tutamaç
    /// iptalle birlikte sıfırlanır — kapı kilitli kalmaz).
    mutating func sifirla() {
        suruyor = false
        bekleyen = false
    }
}
