// SUNUCU KEŞFİ PROBE'U — `sunucu_kesfi_guard.py` bunu
// `CryptoHighway/Service/Core/SKSunucuKesfiKurali.swift` ile swiftc'de derler ve koşar.
// Kaynak KOPYALANMAZ: probe gerçek dosyayı derler. (2026-09-28, sk-bonjour)
//
// Tablolar:
//   S1 SÜZGEÇ  — yalnız RFC 1918 özel ağ IPv4'ü kabul; loopback yalnız simülatörde;
//               sınırlar (172.15/172.32, 192.169) ve genel/üretim IP'si ret.
//   S2 ADRES   — URL `http://A.B.C.D:PORT`; host her zaman IP (ad yok), port 0 ret.
//   S3 PLIST   — tür `NSBonjourServices`ten; biçim dışı ret; anahtar yalnız "YES".
//   S4 SIRA    — keşif > gömülü > nil.

import Foundation

var iddia = 0
var dusen = 0

func bekle(_ kosul: Bool, _ ad: String) {
    iddia += 1
    if kosul {
        print("✓ \(ad)")
    } else {
        dusen += 1
        print("✕ \(ad)")
    }
}

@main
struct Probe {
    static func main() {
        let K = SKSunucuKesfiKurali.self

        // S1 — süzgeç
        let kabul: [[UInt8]] = [[10, 0, 0, 5], [10, 255, 255, 254], [172, 16, 0, 1], [172, 31, 255, 254],
                                [192, 168, 1, 101], [192, 168, 0, 1]]
        for b in kabul {
            bekle(K.kabulEdilir(ipv4: b, loopbackSerbest: false), "S1 kabul \(b)")
        }
        let ret: [[UInt8]] = [[172, 15, 0, 1], [172, 32, 0, 1], [192, 169, 1, 1], [11, 0, 0, 1],
                              [56, 228, 79, 197], [8, 8, 8, 8], [169, 254, 1, 1], [0, 0, 0, 0],
                              [255, 255, 255, 255], [100, 64, 0, 1]]
        for b in ret {
            bekle(!K.kabulEdilir(ipv4: b, loopbackSerbest: true), "S1 ret \(b)")
        }
        bekle(!K.kabulEdilir(ipv4: [127, 0, 0, 1], loopbackSerbest: false), "S1 loopback telefonda ret")
        bekle(K.kabulEdilir(ipv4: [127, 0, 0, 1], loopbackSerbest: true), "S1 loopback simülatörde kabul")
        bekle(!K.kabulEdilir(ipv4: [192, 168, 1], loopbackSerbest: false), "S1 3 bayt ret")
        bekle(!K.kabulEdilir(ipv4: [192, 168, 1, 1, 1], loopbackSerbest: false), "S1 5 bayt ret")

        // S2 — adres
        let u = K.adres(ipv4: [192, 168, 1, 101], port: 3000, loopbackSerbest: false)
        bekle(u?.absoluteString == "http://192.168.1.101:3000", "S2 biçim http://IP:PORT")
        bekle(u?.host == "192.168.1.101", "S2 host IP")
        bekle(u.map { !($0.host ?? "").contains(where: { $0.isLetter }) } ?? false, "S2 host'ta harf yok (ad değil)")
        bekle(u?.scheme == "http", "S2 şema http (yerel sunucu)")
        bekle(K.adres(ipv4: [192, 168, 1, 101], port: 0, loopbackSerbest: false) == nil, "S2 port 0 ret")
        bekle(K.adres(ipv4: [56, 228, 79, 197], port: 3000, loopbackSerbest: true) == nil, "S2 üretim IP'si ret")
        bekle(K.adres(ipv4: [8, 8, 8, 8], port: 443, loopbackSerbest: true) == nil, "S2 genel IP ret")
        bekle(K.adres(ipv4: [10, 0, 0, 5], port: 65535, loopbackSerbest: false)?.port == 65535, "S2 port üst sınır")

        // S3 — plist
        bekle(K.servisTuru(["_skgame._tcp"]) == "_skgame._tcp", "S3 tür okunur")
        bekle(K.servisTuru(["bozuk", "_skgame._tcp"]) == "_skgame._tcp", "S3 ilk GEÇERLİ öğe")
        bekle(K.servisTuru([]) == nil, "S3 boş liste nil")
        bekle(K.servisTuru(nil) == nil, "S3 anahtar yok nil")
        bekle(K.servisTuru("_skgame._tcp") == nil, "S3 dizi değil nil")
        bekle(K.servisTuru(["_skgame._udp"]) == nil, "S3 udp ret")
        bekle(K.servisTuru(["_SKGAME._tcp"]) == nil, "S3 büyük harf ret")
        bekle(K.servisTuru(["_cok-uzun-servis-adi._tcp"]) == nil, "S3 16+ karakter ret")
        bekle(K.servisTuru(["_skgame._tcp.local."]) == nil, "S3 alan ekli ret")
        bekle(K.acikMi("YES"), "S3 YES açar")
        bekle(K.acikMi(" yes "), "S3 boşluk/harf toleransı")
        bekle(!K.acikMi("NO"), "S3 NO kapalı")
        bekle(!K.acikMi(""), "S3 boş kapalı (Release)")
        bekle(!K.acikMi("$(SK_BONJOUR_KESFI)"), "S3 çözülmemiş ayar kapalı")
        bekle(!K.acikMi(nil), "S3 anahtar yok kapalı")
        bekle(!K.acikMi(true), "S3 bool değil kapalı")

        // S4 — sıra
        let kesif = URL(string: "http://192.168.1.101:3000")
        let gomulu = URL(string: "http://192.168.1.104:3000")
        bekle(K.etkin(kesif: kesif, gomulu: gomulu) == kesif, "S4 keşif önce")
        bekle(K.etkin(kesif: nil, gomulu: gomulu) == gomulu, "S4 keşif yoksa gömülü")
        bekle(K.etkin(kesif: nil, gomulu: nil) == nil, "S4 ikisi de yoksa nil (OFFLINE)")
        bekle(K.etkin(kesif: kesif, gomulu: nil) == kesif, "S4 gömülüsüz derlemede keşif")

        bekle(K.servisAdi == "SK Dev Server", "S5 nötr servis adı")
        bekle(!K.servisAdi.lowercased().contains(".local"), "S5 ad makine adı değil")

        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
