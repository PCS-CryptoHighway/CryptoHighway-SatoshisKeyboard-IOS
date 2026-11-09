//
//  SKP17Vitrini.swift
//  CryptoHighway · Satoshi's Keyboard · I-P17a görsel kabul vitrini — P17 «Accept or reject» (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  P17 dersi `denetimli`; bölge 72 sa bekler, GEÇTİ/VOID/SINANMADI canlıda ölçüm penceresinde gelmeyebilir (plan §3 «Canlı
//  pencere»). Görsel kabul karesi için GERÇEK `SKKalipKabulRet` gövdesi, Server şemalarıyla doğrulanmış fikstürle
//  (`SKP17VitrinFiksturu` ← `sk_p17_vitrin_fikstur.json`) `-sk_p17_vitrin -sk_p17_hal <hal>` ile oturumsuz kökte çizilir
//  (P16 `-sk_p16_vitrin` yalıtımı). Hâller = plan §3 ara hâlleri: yukleniyor · cevrimdisi · hazir-degil · bos · taslak ·
//  ret · bekliyor · puanlaniyor · kayit · void · tur-bitti; `kart` kare 1 ders kartı (`SKDersKarti`, `kart.bolge` satırı).
//  Önizleme ağa gitmez (fikstürün cevabı); taslak hâllerinde vitrinin bıraktığı ham sürükleme kurulur. Karar tuşu ağa
//  gitmez (kayıt yok). Grafik mumları canlı Binance'tan (ekranın kendi bileşeni); sayılar fikstürün. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP17Vitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p17_vitrin") }

    static var hal: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_p17_hal"), i + 1 < a.count else { return "bos" }
        return a[i + 1]
    }

    /// `-sk_p17_soket_bagli`: oturumu olmayan 375 pt cihazda panel hâllerini ölçmek için (mum grafiği hesap ister, o boş kalır).
    static var soketBagli: Bool { acik && ProcessInfo.processInfo.arguments.contains("-sk_p17_soket_bagli") }

    struct Taslak: Decodable {
        let a: Double
        let b: Double
        let dokunus: Bool
    }

    private struct Hal: Decodable {
        /// Ham (P16 emsali): bekleyen bölgenin `bitisMs`i kaydırıldıktan sonra `SKTrainSeferDTO`ya çözülür.
        let sefer: SKHamJSON
        let onizleme: SKTrainKabulRetOnizlemeDTO?
        let taslak: Taslak?
    }

    private struct Fikstur: Decodable {
        let ders: SKTrainDersDetayDTO
        /// I-P17b: TR kareler için ders metni (`p17.json › metin.tr`; Server isteğin dilinde verir).
        let dersTr: SKTrainDersDetayDTO
        let haller: [String: Hal]
    }

    private static let fikstur: Fikstur? = try? JSONDecoder().decode(Fikstur.self, from: Data(SKP17VitrinFiksturu.json.utf8))

    /// Ekranın önizlemesi (`SKKalipKabulRet.onizlemeDongusu` ağ yerine bunu okur; Server Zod'lu).
    static var onizleme: SKTrainKabulRetOnizlemeDTO? { fikstur?.haller[hal]?.onizleme }

    /// Taslak hâllerinde vitrinin bıraktığı ham sürükleme.
    static var taslak: Taslak? { fikstur?.haller[hal]?.taslak }

    /// Dilin ders detayı (sunucu isteğin dilinde verir).
    private static var ders: SKTrainDersDetayDTO? { AppLocale.code == "tr" ? fikstur?.dersTr : fikstur?.ders }

    /// `karne-*` ve `tur-bitti` hâlleri oyun ekranı değil, karne akışıdır.
    private static var karneHali: Bool { hal.hasPrefix("karne") || hal == "tur-bitti" }

    private static let acilis = Date()

    /// Bekleyen bölgenin `bitisMs`i açılıştan 20 sa sonraya kaydırılır (geri sayım karesi; P16 `sonKararMs` kaydırması emsali).
    private static var baglam: SKKalipBaglami? {
        guard let f = fikstur, let ders, case .nesne(var s)? = f.haller[hal]?.sefer else { return nil }
        if case .dizi(var turlar)? = s["turlar"] {
            for (i, t) in turlar.enumerated() {
                guard case .nesne(var tur) = t, case .nesne(var g)? = tur["gorunurDurum"], case .dizi(var zs)? = g["bolgeler"] else { continue }
                for (j, zh) in zs.enumerated() {
                    guard case .nesne(var z) = zh, case .metin("wait")? = z["st"] else { continue }
                    z["bitisMs"] = .sayi(((acilis.timeIntervalSince1970 + 20 * 3600) * 1000).rounded())
                    zs[j] = .nesne(z)
                }
                g["bolgeler"] = .dizi(zs)
                tur["gorunurDurum"] = .nesne(g)
                turlar[i] = .nesne(tur)
            }
            s["turlar"] = .dizi(turlar)
        }
        guard let veri = try? JSONEncoder().encode(SKHamJSON.nesne(s)),
              let sefer = try? JSONDecoder().decode(SKTrainSeferDTO.self, from: veri) else { return nil }
        return SKKalipBaglami(ders: ders, sefer: sefer, tur: sefer.turlar.last, turAc: { _ in nil }, kararVer: { _, _ in nil },
                              okumaHatasi: nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(verbatim: "p17.vitrin|" + Self.hal)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                    .accessibilityIdentifier("p17.vitrin.hal")
                if Self.hal == "kart", let d = Self.ders {
                    SKDersKarti(kart: d.kart) {}
                } else if Self.karneHali, let d = Self.ders, let b = Self.baglam {
                    // I-P17b: biten seferde oynatıcı oyun ekranını çizmez (`sefer.durum == .acik`); kare gerçek akışın karne +
                    // yeni sefer tuşu + defter sırası. Sefer Server şemasından geçmiş fikstürden; tuş vitrinde iş yapmaz.
                    SKKarne(sefer: b.sefer, tur: nil, ders: d)
                    if b.sefer.durum != .acik {
                        SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.p17.sonraki", value: "READ THE NEXT LEVEL"), acik: true, sebep: nil, yukleniyor: false) {}
                    }
                    SKDefter(turlar: b.sefer.turlar)
                } else if let b = Self.baglam {
                    SKKalipKabulRet(baglam: b)
                } else {
                    SKYuzeyDurumu(metin: "p17.vitrin|fikstür çözülmedi", renk: .rdlZarar)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.rdlZemin)
    }
}
#endif
