//
//  SKK4Ablation.swift
//  CryptoHighway
//
//  iOS Blok 365 · K4 · Ö3 ABLATION ÖLÇÜM ANAHTARLARI (2026-10-16) — ÜRÜN KODU DEĞİLDİR.
//  ------------------------------------------------------------------
//  Soru (mimari not `IOS-O3-TIP-AZALTMA-MIMARI-NOTU.md` §3–§6, K4): Pro ve
//  Pro › ACTIVITY ilk dokunuş takılmasının (conformance + metadata + gövde)
//  hangi alt ağaçtan kaç ms geldiği izden okunamıyor (çağıran çerçeve SwiftUI);
//  tek yol ablation — bir alt ağaç ölçüm build'inde kapatılır, aynı araçla
//  yeniden ölçülür, fark o alt ağacın payıdır.
//
//  Bayrak: bu dosya ve bütün anahtar yuvaları yalnız `DEBUG || SK_K4_ABLATION`
//  altında derlenir — Release'te YOK. `SK_K4_ABLATION` (ve derleme zamanı alt
//  bayrakları `SK_K4_FC_DUZ` · `SK_K4_DUNYA_STRUCT` · `SK_K4_SEKME_STRUCT`)
//  yalnız ölçüm kopyasının xcodebuild satırında verilir (`project.pbxproj`a
//  yazılmaz; nöbet `tools/perf/k4_ablation_guard.py`). Çalışma zamanı
//  anahtarları varsayılan KAPALI: `-sk_k4 a,b,c` argümanı yoksa küme boş.
//
//  Anahtarlar (mimari not §6 K4):
//    (i)   SK_K4_FC_DUZ        derleme: Pro'da FocusChamberEnvironment yerine Color.rdlDerinlik
//    (ii)  SK_K4_DUNYA_STRUCT  derleme: FocusChamber `world()`/`neutralChamber()` ayrı struct
//    (iii) SK_K4_SEKME_STRUCT  derleme: CryptoView sekme `Group/switch` ayrı struct
//    (iv)  hero · truemind · equip · badge · combo · quest · signal · kart_hepsi
//                              çalışma zamanı: Activity'de o kart çizilmez
//    (v)   task_gecik          çalışma zamanı: Pro + Activity `.task` gövdeleri 3 s gecikir
//                              ("veri hazır" ↔ tip payı ayrımı)
//
//  Ö7-K8 (mimari not `IOS-O7-LFA-GOZLEM-MIMARI-NOTU.md` §5–§7):
//    (vi)  SK_K4_O7_YAYINSIZ   derleme: LFAViewModel'in okuyucusu 0 beş bayrağı yayınsız
//                              (`getLfaIsLoading` · `getLfaItemsError` · `isEquipmentLoading`
//                              · `isBadgeSlotsLoading` · `isCryptoEquipLoading`)
//    sayac                     çalışma zamanı: Activity ilk gövdesinden 6 s boyunca LFA
//                              `objectWillChange` yayınları + `fetchEquippedItems` çağrıları
//                              sayılır → `tmp/sk-k4-sayac.txt` (ekleme) + os_log `sk.k4`
//    esya_tek                  çalışma zamanı: pencerede ikinci `fetchEquippedItems` atlanır
//                              (Ö7-e çift çağrının payı; ağ −2, yayın −2)
//
//  356 prototipi (`SK_ISITMA_OLCUM`) bu build'de DERLENMEZ: ayrı bayrak, ısıtma
//  ölçümü karışmaz.
//
//  Blok 371 · Ö7-e teşhis (mimari not `IOS-O7E-TASK-CIFT-MIMARI-NOTU.md` §8):
//    kimlik                    çalışma zamanı: kimlik başına doğum/ölüm (`SKK4Ornek`,
//                              `@StateObject` → kapanış kimlik başına bir kez) ·
//                              etiketli `.task` başlangıcı / iptal anı / uyanıştaki
//                              `Task.isCancelled` · `SKUstCamYuvasi` `icerikte` değeri ·
//                              `SKRayKoku.icerik` seçilen dal · kök `onAppear` sayısı
//    yayin_ad                  çalışma zamanı: LFAViewModel'in 16 `@Published`ına ad
//                              etiketli sayaç (§5 dökümü çıkarımdan ölçüme)
//    SK_K4_USTCAM_DUZ          EMEKLİ (Blok 381 · KARAR 119 O1): `SKUstCamYuvasi`in
//                              dalsız ikizi artık ürünün kendisi; bayrak kodda yok.
//                              (Blok 371–375: `content` tek kez, dal yalnız
//                              bindirme/inset kapanışında — ölçüm ikiziydi.)
//  Senaryo `SK_K4_SENARYO=train-truemind` UITest'te (kontrol koşusu R3).
//  Okuma tablosu R1–R4: `scripts/kaydirma-olc.sh` başlığı + `karne/ilk-371/OKUMA.md`.
//

#if DEBUG || SK_K4_ABLATION
import Combine
import QuartzCore
import SwiftUI
import OSLog

/// Ölçüm anahtarları — Release'te bu tip yoktur.
enum SKK4Ablation {
    static let gunluk = Logger(subsystem: "sk.k4", category: "ablation")

    /// Activity'de çalışma zamanında kapatılabilen kartlar (iv).
    static let kartlar: Set<String> = ["hero", "truemind", "equip", "badge", "combo", "quest", "signal"]

    /// `-sk_k4 a,b,c` — argüman yoksa BOŞ (hiçbir anahtar açık değil; ürün yolu).
    static let anahtarlar: Set<String> = {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_k4"), a.indices.contains(i + 1) else { return [] }
        let k = Set(a[i + 1].split(separator: ",").map { String($0) })
        gunluk.notice("K4 anahtarlar: \(k.sorted().joined(separator: ","), privacy: .public)")
        return k
    }()

    /// (iv) Kart kapalı mı: adı ya da `kart_hepsi` verilmişse.
    static func kartKapali(_ ad: String) -> Bool {
        anahtarlar.contains(ad) || (anahtarlar.contains("kart_hepsi") && kartlar.contains(ad))
    }

    /// (v) `.task` gövdesi gecikmesi.
    static let taskGecikme: TimeInterval = 3.0

    /// (v) `task_gecik` açıksa gövde bu kadar bekler; kapalıysa anında döner.
    static func taskGecik() async {
        guard anahtarlar.contains("task_gecik") else { return }
        try? await Task.sleep(nanoseconds: UInt64(taskGecikme * 1_000_000_000))
    }

    /// Blok 371 · `kimlik`: etiketli `.task` yuvası. Gecikme davranışı etiketsizle
    /// aynı (`task_gecik` yoksa anında döner); `kimlik` açıksa görev başlangıcı,
    /// iptal anı (iptal işleyicisi) ve uyanıştaki `Task.isCancelled` yazılır.
    static func taskGecik(_ etiket: String) async {
        guard SKK4Kimlik.ortak.acik else { return await taskGecik() }
        SKK4Kimlik.ortak.kaydet("bas", etiket)
        await withTaskCancellationHandler {
            await taskGecik()
        } onCancel: {
            SKK4Kimlik.ortak.kaydet("iptal", etiket)
        }
        SKK4Kimlik.ortak.kaydet("uyan", etiket, Task.isCancelled ? "c" : "-")
    }
}

/// Blok 371 · `kimlik` anahtarı — kimlik başına doğum/ölüm, görev, dal kayıtları.
/// Anahtar yoksa hiçbir şey yazılmaz. Pencere sayaçla ortaktır (`SKK4Sayac`):
/// kayıt sayaç dökülene dek tutulur; ms Activity ilk gövdesine (t0) göredir,
/// t0'dan önceki olay eksi ms ile yazılır.
final class SKK4Kimlik {
    static let ortak = SKK4Kimlik()

    /// Kimliği sayılan görünümler (`SKK4Ornek` ve etiketli `.task` yuvası adları).
    static let gorunumler: [String] = ["activity", "lfabutton", "lfaequip", "cryptoview"]

    private let kilit = NSLock()
    private var olaylar: [(t: CFTimeInterval, tur: String, ad: String, deger: String)] = []
    private var kokGorunme = 0
    private var bitti = false

    private init() {}

    var acik: Bool { SKK4Ablation.anahtarlar.contains("kimlik") }

    func kaydet(_ tur: String, _ ad: String, _ deger: String = "") {
        guard acik else { return }
        let t = CACurrentMediaTime()
        kilit.lock(); defer { kilit.unlock() }
        if !bitti { olaylar.append((t, tur, ad, deger)) }
    }

    /// `SKUstCamYuvasi.body` — her değerlendirmede `icerikte`.
    func ustcam(_ dunya: SKDunya, _ icerikte: Bool) { kaydet("ustcam", dunya.rawValue, icerikte ? "t" : "f") }

    /// `SKRayKoku.icerik` — seçilen dal (`cip` = çipin kökü · `kok` = `SKDunyaKoku`).
    func icerik(_ dunya: SKDunya, _ dal: String) { kaydet("icerik", dunya.rawValue, dal) }

    /// `SKKokKabuk.onAppear` — kök VC değişimini dışlamak için sayılır.
    func kokGorundu() {
        guard acik else { return }
        kilit.lock(); defer { kilit.unlock() }
        if !bitti { kokGorunme += 1 }
    }

    /// Sayaç penceresi kapanınca tek satır (`K4 kimlik · …`) `satirlar`a eklenir.
    func satirEkle(_ satirlar: inout [String], t0: CFTimeInterval, dil: String) {
        kilit.lock(); defer { kilit.unlock() }
        bitti = true
        let ms = { (t: CFTimeInterval) in String(Int(((t - t0) * 1000).rounded())) }
        func liste(_ tur: String, _ ad: String) -> String {
            olaylar.filter { $0.tur == tur && $0.ad == ad }.map { ms($0.t) }.joined(separator: " ")
        }
        var parca: [String] = []
        for g in Self.gorunumler {
            parca.append("\(g) dogum [\(liste("dogum", g))] olum [\(liste("olum", g))]")
        }
        let gorev = olaylar.filter { ["bas", "iptal", "uyan"].contains($0.tur) }
            .map { "\($0.ad):\($0.tur)\($0.deger.isEmpty ? "" : "/" + $0.deger) \(ms($0.t))" }
            .joined(separator: " · ")
        parca.append("gorev [\(gorev)]")
        for tur in ["ustcam", "icerik"] {
            // Dünya başına, art arda aynı değer `xN` ile sıkışır (ilk ms yazılır).
            var dunyalar: [String] = []
            for d in SKDunya.allCases {
                var kosu: [(ms: String, deger: String, n: Int)] = []
                for o in olaylar where o.tur == tur && o.ad == d.rawValue {
                    if let son = kosu.last, son.deger == o.deger { kosu[kosu.count - 1].n += 1 }
                    else { kosu.append((ms(o.t), o.deger, 1)) }
                }
                guard !kosu.isEmpty else { continue }
                dunyalar.append(d.rawValue + "[" + kosu.map { "\($0.ms):\($0.deger)" + ($0.n > 1 ? "x\($0.n)" : "") }.joined(separator: " ") + "]")
            }
            parca.append("\(tur) \(dunyalar.joined(separator: " "))")
        }
        parca.append("kok onAppear \(kokGorunme)")
        satirlar.append("K4 kimlik · dil \(dil) · anahtarlar \(SKK4Ablation.anahtarlar.sorted().joined(separator: ",")) · "
            + parca.joined(separator: " · "))
    }
}

/// Blok 371 · `kimlik`: görünüme `@StateObject` olarak takılır. SwiftUI kapanışı
/// kimlik başına BİR kez koşturur → `init` = doğum, `deinit` = ölüm. Yayını yok
/// (gözleyeni yeniden çizdirmez); anahtar yoksa yalnız bir küme sorgusu.
final class SKK4Ornek: ObservableObject {
    let ad: String
    init(_ ad: String) {
        self.ad = ad
        SKK4Kimlik.ortak.kaydet("dogum", ad)
    }
    deinit { SKK4Kimlik.ortak.kaydet("olum", ad) }
}

/// Ö7-K8 sayaçları — `sayac` (ya da `esya_tek`) anahtarı yoksa hiçbir şey yapmaz.
/// Pencere: Activity'nin ilk gövde değerlendirmesi + `pencereSuresi` s. Yazımlar ana
/// thread'de (`.receive(on: .main)`); yine de kilitli.
final class SKK4Sayac {
    static let ortak = SKK4Sayac()

    static let pencereSuresi: TimeInterval = 6.0

    private let kilit = NSLock()
    private var abonelikler: [AnyCancellable] = []
    private var t0: CFTimeInterval?
    private var bitti = false
    private var yayinlar: [CFTimeInterval] = []
    private var esyaCagrilari: [CFTimeInterval] = []
    private var esyaAtlanan = 0

    private init() {}

    var acik: Bool { SKK4Ablation.anahtarlar.contains("sayac") || SKK4Ablation.anahtarlar.contains("esya_tek") }

    /// Blok 371 · `yayin_ad`: her `@Published` ad etiketiyle sayılır.
    var adAcik: Bool { SKK4Ablation.anahtarlar.contains("yayin_ad") }

    /// Pencereyi açan anahtarlar: sayaç + Blok 371 `kimlik` / `yayin_ad`.
    var izAcik: Bool { acik || adAcik || SKK4Kimlik.ortak.acik }

    func gozle(_ vm: LFAViewModel) {
        if acik {
            let c = vm.objectWillChange.sink { [weak self] _ in self?.yayin() }
            kilit.lock(); abonelikler.append(c); kilit.unlock()
        }
        guard adAcik else { return }
        // LFAViewModel'in 18 `@Published`ı (Blok 375: + badgeHali · badgeSlotsHali) (nöbet Y13 kümeyi dosyadan sayar).
        // `$alan` abone olunca o anki değeri bir kez verir → `dropFirst`.
        adla("items", vm.$items)
        #if !SK_K4_O7_YAYINSIZ
        adla("getLfaIsLoading", vm.$getLfaIsLoading)
        adla("getLfaItemsError", vm.$getLfaItemsError)
        adla("isEquipmentLoading", vm.$isEquipmentLoading)
        adla("isBadgeSlotsLoading", vm.$isBadgeSlotsLoading)
        adla("isCryptoEquipLoading", vm.$isCryptoEquipLoading)
        #endif
        adla("equippedItems", vm.$equippedItems)
        adla("availableItems", vm.$availableItems)
        adla("isEquipActionLoading", vm.$isEquipActionLoading)
        adla("kusanmaDamgasi", vm.$kusanmaDamgasi)
        adla("kusanmaSlotu", vm.$kusanmaSlotu)
        adla("badgeStatus", vm.$badgeStatus)
        adla("isBadgeLoading", vm.$isBadgeLoading)
        adla("badgeHali", vm.$badgeHali)
        adla("badgeSlots", vm.$badgeSlots)
        adla("badgeSlotsHali", vm.$badgeSlotsHali)
        adla("cryptoEquippedItems", vm.$cryptoEquippedItems)
        adla("cryptoAvailableItems", vm.$cryptoAvailableItems)
    }

    private var adliYayinlar: [(ad: String, t: CFTimeInterval)] = []

    private func adla<P: Publisher>(_ ad: String, _ p: P) where P.Failure == Never {
        let c = p.dropFirst().sink { [weak self] _ in self?.adliYayin(ad) }
        kilit.lock(); abonelikler.append(c); kilit.unlock()
    }

    private func adliYayin(_ ad: String) {
        let t = CACurrentMediaTime()
        kilit.lock(); defer { kilit.unlock() }
        if pencerede(t) { adliYayinlar.append((ad, t)) }
    }

    private func pencerede(_ t: CFTimeInterval) -> Bool {
        guard let t0, !bitti else { return false }
        return t >= t0 && t - t0 <= Self.pencereSuresi
    }

    private func yayin() {
        let t = CACurrentMediaTime()
        kilit.lock(); defer { kilit.unlock() }
        if pencerede(t) { yayinlar.append(t) }
    }

    /// `true` → çağrıyı atla (yalnız `esya_tek` açık ve pencerede ikinci+ çağrı).
    func esya() -> Bool {
        guard acik else { return false }
        let t = CACurrentMediaTime()
        kilit.lock(); defer { kilit.unlock() }
        guard pencerede(t) else { return false }
        esyaCagrilari.append(t)
        if SKK4Ablation.anahtarlar.contains("esya_tek") && esyaCagrilari.count > 1 {
            esyaAtlanan += 1
            return true
        }
        return false
    }

    func activityIsaretle() {
        guard izAcik else { return }
        kilit.lock()
        let ilk = t0 == nil
        if ilk { t0 = CACurrentMediaTime() }
        kilit.unlock()
        guard ilk else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.pencereSuresi + 0.5) { self.dok() }
    }

    private func dok() {
        kilit.lock()
        bitti = true
        let t0 = self.t0 ?? 0
        let ms = { (x: [CFTimeInterval]) in x.map { String(Int(((($0 - t0) * 1000)).rounded())) }.joined(separator: " ") }
        let ilkSaniye = yayinlar.filter { $0 - t0 <= 1.0 }.count
        let a = ProcessInfo.processInfo.arguments
        let dil = a.firstIndex(of: "-app_language").flatMap { a.indices.contains($0 + 1) ? a[$0 + 1] : nil } ?? "?"
        var satirlar: [String] = []
        if acik {
            satirlar.append("K4 sayac · dil \(dil) · anahtarlar \(SKK4Ablation.anahtarlar.sorted().joined(separator: ",")) · "
                + "pencere \(Int(Self.pencereSuresi)) s · LFA yayin \(yayinlar.count) (ilk 1 s: \(ilkSaniye)) · "
                + "fetchEquippedItems cagri \(esyaCagrilari.count) (atlanan \(esyaAtlanan)) · "
                + "yayin ms [\(ms(yayinlar))] · esya ms [\(ms(esyaCagrilari))]")
        }
        if adAcik {
            // Blok 371 · `yayin_ad`: `ad xN [ms…]`, ilk görülüş sırasıyla.
            var sira: [String] = []
            for y in adliYayinlar where !sira.contains(y.ad) { sira.append(y.ad) }
            let parca = sira.map { ad -> String in
                let t = adliYayinlar.filter { $0.ad == ad }.map(\.t)
                return "\(ad) x\(t.count) [\(ms(t))]"
            }
            satirlar.append("K4 yayin_ad · dil \(dil) · anahtarlar \(SKK4Ablation.anahtarlar.sorted().joined(separator: ",")) · "
                + "pencere \(Int(Self.pencereSuresi)) s · toplam \(adliYayinlar.count) · yayin [\(parca.joined(separator: " · "))]")
        }
        kilit.unlock()
        if SKK4Kimlik.ortak.acik { SKK4Kimlik.ortak.satirEkle(&satirlar, t0: t0, dil: dil) }
        for metin in satirlar { SKK4Ablation.gunluk.notice("\(metin, privacy: .public)") }
        let yol = FileManager.default.temporaryDirectory.appendingPathComponent("sk-k4-sayac.txt")
        let satir = Data(satirlar.map { $0 + "\n" }.joined().utf8)
        if let h = try? FileHandle(forWritingTo: yol) {
            h.seekToEndOfFile(); h.write(satir); try? h.close()
        } else {
            try? satir.write(to: yol)
        }
    }
}

extension SKK4Ablation {
    /// `LFAViewModel.init` yuvası.
    static func lfaGozle(_ vm: LFAViewModel) { SKK4Sayac.ortak.gozle(vm) }
    /// `LFAViewModel.fetchEquippedItems` yuvası; `true` → çağrıyı atla.
    static func esyaCagrisi() -> Bool { SKK4Sayac.ortak.esya() }
}

extension View {
    /// Ö7-K8: Activity gövdesi ilk değerlendirildiğinde sayaç penceresi açılır.
    /// Gövde tipini değiştirmez (`self` döner).
    func k4ActivityIsaret() -> Self {
        SKK4Sayac.ortak.activityIsaretle()
        return self
    }

    /// (iv) Kart ablation'ı: anahtar açıksa kart hiç çizilmez (gövdesi
    /// değerlendirilmez → tipleri çözülmez, `.task`ı koşmaz).
    @ViewBuilder
    func k4Kart(_ ad: String) -> some View {
        if SKK4Ablation.kartKapali(ad) { EmptyView() } else { self }
    }
}
#endif
