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

    func gozle(_ vm: LFAViewModel) {
        guard acik else { return }
        let c = vm.objectWillChange.sink { [weak self] _ in self?.yayin() }
        kilit.lock(); abonelikler.append(c); kilit.unlock()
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
        guard acik else { return }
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
        let metin = "K4 sayac · dil \(dil) · anahtarlar \(SKK4Ablation.anahtarlar.sorted().joined(separator: ",")) · "
            + "pencere \(Int(Self.pencereSuresi)) s · LFA yayin \(yayinlar.count) (ilk 1 s: \(ilkSaniye)) · "
            + "fetchEquippedItems cagri \(esyaCagrilari.count) (atlanan \(esyaAtlanan)) · "
            + "yayin ms [\(ms(yayinlar))] · esya ms [\(ms(esyaCagrilari))]"
        kilit.unlock()
        SKK4Ablation.gunluk.notice("\(metin, privacy: .public)")
        let yol = FileManager.default.temporaryDirectory.appendingPathComponent("sk-k4-sayac.txt")
        let satir = Data((metin + "\n").utf8)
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
