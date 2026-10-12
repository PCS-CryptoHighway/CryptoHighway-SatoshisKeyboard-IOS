//
//  SKKaynakIziDeposu.swift
//  CryptoHighway · Satoshi's Keyboard · KAYNAK İZİ (DERSLER KARAR 13, 2026-09-25)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oyundaki her gerçek-dünya sayısının ve oyun kuralının yanında duran 8
//  karakterlik iz kodunun ARKASINDAKİ kayıt. Plan §0.3 KAYNAK İZİ:
//  *"Kayıt tek yerde, her değer resmi kaynaktan doğrulanır; uydurma kaynak
//   yok."*
//
//  ═══ KAYIT YALNIZ SUNUCUDA (orkestra kararı 4) ═══════════════════════════
//  Kayıt Server'dadır (`src/content/sk/kaynak-izi/kayit.json`) ve iOS onu
//  `GET /sk/kaynak-izi` ile bir kez okur. Pakette KOPYA YOKTUR, bilerek:
//  ⓘ kataloğunun aksine bu bir açıklama değil bir KANITTIR — kaynak adresi,
//  erişim tarihi, ölçüm saati. Pakete gömülen bir kanıt sunucudaki kayıt
//  güncellendiği gün bayatlar ve eski tarihi yeni gibi gösterir. Ağ yoksa
//  balon dürüstçe OFFLINE der; uydurma metin basılmaz.
//
//  ⚠ KOD KAYITTAN BAĞIMSIZ GÖRÜNÜR. Kod Swift'te sabittir (kayıttan türer,
//    `kaynak_izi_guard` kayıtta var olduğunu ölçer); kaydın kendisi gelmese
//    de kod ekranda durur ve dokunulunca OFFLINE balonu açılır.
//
//  ═══ CANLI YENİDEN ÖLÇÜM ═════════════════════════════════════════════════
//  `canli == true` kayıtlar için balon ikinci kademede büyüdüğü an
//  `GET /sk/kaynak-izi/:kod/canli` o an okunur. Başarısızsa `OFFLINE · son
//  ölçüm …` — son ölçüm KAYITTAKİ ölçümdür, önbellekten türetilmiş bir sayı
//  değil.
//

import Foundation
import Combine

// MARK: - Tel tipleri (API.md sözleşmesi, Server `kaynak-izi.service.ts`)

/// İki dilli oyuncu metni. Seçim uygulama dilinden (`AppLocale.code`).
struct SKIzIkiDil: Decodable, Equatable {
    let en: String
    let tr: String

    var yerel: String {
        AppLocale.code.lowercased().hasPrefix("tr") ? tr : en
    }
}

/// `GET /sk/kaynak-izi` gövdesi.
struct SKKaynakIziYuku: Decodable {
    let surum: Int
    let kayitlar: [SKKaynakIziKaydi]
}

/// Kayıttaki tek satırın OYUNCU yüzü. İç alanlar (`kullanim`, `kanit`,
/// `karar_satiri`, `olgu` …) yükte yoktur; burada da yoktur.
struct SKKaynakIziKaydi: Decodable, Equatable {
    let kod: String
    let kategori: String
    /// Ham durum. Bilinmeyen bir değer yükü DÜŞÜRMESİN diye dizge; ekrandaki
    /// rozet `durumTuru`ndan gelir.
    let durum: String
    let balon: SKIzBalonMetni
    let belge: SKIzBelge?
    let olcum: SKIzOlcum?
    let gercek_karsilik: SKIzGercekKarsilik?
    let canli: Bool

    var durumTuru: SKIzDurumu? { SKIzDurumu(rawValue: durum) }
}

struct SKIzBalonMetni: Decodable, Equatable {
    let kisa: SKIzIkiDil
    let kaynak: SKIzIkiDil
    let oyunda: SKIzIkiDil?
    let gercekte: SKIzIkiDil?
}

struct SKIzBelge: Decodable, Equatable {
    let url: String
    let erisim_tarihi: String?
}

/// Kayıtlı ölçüm. `sonuc` İKİ DİLLİDİR (API.md 2026-09-25 değişikliği):
/// tek dilli bir ölçüm metni İngilizce arayüzde Türkçe görünüyordu (ölçüldü,
/// `karne/kaynak-izi/iz-2-FKEZ4MKK.png`). `kaynak_izi_guard` Y7 bu alanın
/// `String` olmasını KIRMIZI sayar.
struct SKIzOlcum: Decodable, Equatable {
    let saat_utc: String
    let sonuc: SKIzIkiDil
}

struct SKIzGercekKarsilik: Decodable, Equatable {
    let url: String?
    let erisim_tarihi: String?
    let metin: SKIzIkiDil
}

/// `GET /sk/kaynak-izi/:kod/canli` → 200 gövdesi.
struct SKIzCanliYaniti: Decodable, Equatable {
    let kod: String
    let saat_utc: String
    let sonuc: SKIzIkiDil
    let kayitla_ayni: Bool
}

/// Kaydın dört durumu (kayit.json `durum_sozlugu`).
enum SKIzDurumu: String {
    case dogrulandi = "DOGRULANDI"
    case readerKarari = "READER_KARARI"
    case uyusmuyor = "UYUSMUYOR"
    case dogrulanamadi = "DOGRULANAMADI"
}

// MARK: - Depo

/// 🔴 JSON ÇÖZME ANA İŞ PARÇACIĞINDAN İNDİ (sk-akici, 2026-09-26): sınıf
///   `@MainActor` olduğu için `getir` de ana aktörde koşuyordu — 90 KB'lık
///   kayıt (152 kod) ve her canlı yanıt ANA İŞ PARÇACIĞINDA çözülüyordu.
///   `getir`/`adres` artık `nonisolated`: ağ ve çözme dışarıda, yalnız sonuç
///   ana aktörde yazılır. Kayıt kabuk açılırken bir kez istenir
///   (`SKKokKabuk.onAppear`). Ölçüm: `-sk_iz_sure` (`SKIzKodu`).
@MainActor
final class SKKaynakIziDeposu: ObservableObject {

    static let ortak = SKKaynakIziDeposu()

    enum Durum: Equatable {
        /// Henüz istenmedi — ilk balon açılınca yüklenir.
        case bos
        case yukleniyor
        case hazir
        /// Sunucuya ulaşılamadı ya da cevap çözülemedi. Uydurma yok.
        case offline
        /// Sunucu cevap verdi: 404, `SK_KAYNAK_IZI_ENABLED` kapalı. Bağlantı
        /// var, özellik yok — OFFLINE değil (Blok 208).
        case kapali
    }

    /// Canlı yeniden ölçümün hâli (yalnız `canli == true` kayıtlar).
    enum Canli: Equatable {
        case olculuyor
        case sonuc(SKIzCanliYaniti)
        case offline
        /// 404 bayrak kapalı (Blok 208).
        case kapali
    }

    /// `getir`in 200 dışı cevabı. `modulKapali` = 404 + bayrak gövdesi
    /// (`{message:'Not Found'}`); bilinmeyen kodun 404'ü (`{hata:…}`) değil.
    struct HTTPHatasi: Error {
        let kod: Int
        let modulKapali: Bool
    }

    nonisolated private static func kapaliMi(_ e: Error) -> Bool {
        (e as? HTTPHatasi)?.modulKapali == true
    }

    @Published private(set) var durum: Durum = .bos
    @Published private(set) var canli: [String: Canli] = [:]
    private(set) var kayitlar: [String: SKKaynakIziKaydi] = [:]

    /// İsteğin tavanı. Sunucunun dış uca verdiği süre 5 sn; üstüne ağ payı.
    private static let zamanAsimi: TimeInterval = 10

    private init() {}

    func kayit(_ kod: String) -> SKKaynakIziKaydi? { kayitlar[kod] }

    /// Kaydı BİR KEZ yükler. Başarılı yükten sonra bir daha istemez; OFFLINE
    /// kaldıysa bir sonraki balonda yeniden dener (bağlantı dönmüş olabilir —
    /// dönmediyse yine OFFLINE der).
    func yukle() {
        guard durum == .bos || durum == .offline || durum == .kapali else { return }
        guard let url = Self.adres("sk/kaynak-izi") else {
            durum = .offline
            return
        }
        durum = .yukleniyor
        Task { [weak self] in
            let sonuc: Result<SKKaynakIziYuku, Error>
            do { sonuc = .success(try await Self.getir(SKKaynakIziYuku.self, url)) } catch { sonuc = .failure(error) }
            guard let self else { return }
            switch sonuc {
            case .success(let yuk):
                var sozluk: [String: SKKaynakIziKaydi] = [:]
                for k in yuk.kayitlar { sozluk[k.kod] = k }
                self.kayitlar = sozluk
                self.durum = .hazir
            case .failure(let hata):
                self.durum = Self.kapaliMi(hata) ? .kapali : .offline
            }
        }
    }

    /// Canlı ölçümü O AN ister. Aynı balon açıkken ikinci kez istemez.
    func canliOlc(_ kod: String) {
        if case .olculuyor = canli[kod] { return }
        guard let url = Self.adres("sk/kaynak-izi/\(kod)/canli") else {
            canli[kod] = .offline
            return
        }
        canli[kod] = .olculuyor
        Task { [weak self] in
            let durum: Canli
            do { durum = .sonuc(try await Self.getir(SKIzCanliYaniti.self, url)) } catch {
                durum = Self.kapaliMi(error) ? .kapali : .offline
            }
            guard let self else { return }
            self.canli[kod] = durum
        }
    }

    /// Balon kapanınca canlı sonuç silinir: bir sonraki açılış YENİDEN ölçer,
    /// eski ölçümü "canlı" diye göstermez (tasarım notu §4).
    func canliUnut(_ kod: String) {
        canli[kod] = nil
    }

    // ── Ağ ───────────────────────────────────────────────────────────────

    nonisolated private static func adres(_ yol: String) -> URL? {
        APIConfig.adres?.appendingPathComponent(yol)
    }

    /// 200 + çözülen gövde → değer. Öteki her şey (ağ hatası, 404, 503
    /// OFFLINE, çözülemeyen yük) HATA olarak çağırana çıkar; çağıran onu
    /// ekranda söyler — bayrak 404'ü KAPALI, kalanı OFFLINE (Blok 208).
    nonisolated private static func getir<T: Decodable>(_ tip: T.Type, _ url: URL) async throws -> T {
        var istek = URLRequest(url: url)
        istek.httpMethod = "GET"
        istek.timeoutInterval = zamanAsimi
        istek.setValue("application/json", forHTTPHeaderField: "Accept")
        let (veri, yanit) = try await URLSession.shared.data(for: istek)
        guard let http = yanit as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard http.statusCode == 200 else {
            let govde = (try? JSONSerialization.jsonObject(with: veri)) as? [String: Any]
            throw HTTPHatasi(kod: http.statusCode,
                             modulKapali: http.statusCode == 404 && govde?["hata"] == nil)
        }
        return try JSONDecoder().decode(tip, from: veri)
    }
}
