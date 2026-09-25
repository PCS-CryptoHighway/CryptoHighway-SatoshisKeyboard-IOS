//
//  SKUyanisAkisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C1)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışın vuruşunu yazan TEK yer. Çizelge (`SKVurus`, `SKUyanisZamanlari`)
//  çekirdekte ve nöbetlidir (`sk_anatomi` A1–A3); bu nesne onu ZAMANA ve
//  OYUNCUYA bağlar.
//
//  ═══ İKİ TÜR GEÇİŞ (not §4) ═══════════════════════════════════════════════
//  · Zamanlayıcı geçişi prototipin `advanceIf(from, to)` anlamındadır:
//    *"hâlâ o vuruştaysan ilerle"*. Oyuncu araya girdiyse (ör. intro'da tuşa
//    bastı) geç kalan zamanlayıcı hiçbir şey yazmaz.
//  · Oyuncu geçişi bir olay fonksiyonudur (`tusaBasildi`).
//
//  ═══ KÖK DİSİPLİNİ (not §5) ═══════════════════════════════════════════════
//  Bu nesne kökte `let` durur; onu yalnız YAPRAKLAR gözler. Kök gövdesi
//  vuruş değişince yeniden değerlendirilmez.
//
//  ⚠ NEDEN `@Observable`, `ObservableObject` DEĞİL (ölçüldü 2026-09-24):
//    ilk yazım `ObservableObject` + `@Published` idi ve yaprak
//    `@ObservedObject` ile gözlüyordu. `objectWillChange` YAYINLANDI (sink
//    ile görüldü) ama yaprağın gövdesi BİR KEZ BİLE yeniden değerlendirilmedi
//    (gövdeye konan iz iki ilk çizimden sonra sustu; iOS 27 simülatör,
//    `-skBeat intro`). Sebep ÖLÇÜLEMEDİ. `@Observable`a geçince aynı akış
//    ilk denemede çizildi. Ayrıca doğru olan da bu: yaprak yalnız OKUDUĞU
//    alana abonedir, kök hiçbirini okumaz.
//
//  ═══ BU ADIMDA ════════════════════════════════════════════════════════════
//  intro → prompt (T_PROMPT) · intro/prompt → waking (tuş) · waking → awake
//  (WAKE_MS) · awake → strike-offer (AI_DELAY + n·42 + OFFER_AFTER_AI; n =
//  AI satırının o dildeki harf sayısı). Strike ve sonrası sonraki adımlarda.
//

import CoreGraphics
import Foundation
import Observation

@MainActor
@Observable
final class SKUyanisAkisi {

    private(set) var vurus: SKVurus
    /// Klavyeyi uyandıran tuşun kodu (prototipin `origin`i) — uyanma dalgası
    /// oradan yayılır.
    private(set) var koken: String?
    /// intro saatinin başladığı an. `nil` = saat henüz başlamadı (disclaimer
    /// kabul edilmeden intro başlamaz — not §1).
    private(set) var introBaslangic: Date?
    /// `awake`e girilen an — AI satırının harf saati buradan akar.
    private(set) var uyanikBaslangic: Date?
    /// Uyanma dalgasının başladığı an (oyuncunun tuşu). `-skBeat` ile doğrudan
    /// `awake`e atlanırsa `nil` kalır ve klavye dalgasız, uyanık çizilir.
    private(set) var uyanmaBaslangic: Date?
    /// Klavye görünür mü — prototipin `keyboardVisible`i:
    /// `introComplete || elapsed >= T_LINE1_END`.
    private(set) var klavyeGorunur = false

    /// AI satırının harf aralığı (ms). Kaynak: `Landing.tsx`
    /// `setInterval(…, 42)` — adlandırılmış bir sabit değil, satır içi sayı;
    /// bu yüzden `SKUyanisZamanlari`nda (A3) değil burada.
    // `nonisolated`: sabit bir sayı; `SKUyanisSatirlari.aiHarfi` (izolasyonsuz)
    // okur — ana aktöre bağlı kalınca Swift 6 uyarısı veriyordu (denetim D).
    nonisolated static let aiHarfMs = 42
    /// Klavyenin belirmesi (ms). Kaynak: `Landing.tsx` klavye kabı
    /// `transition-[opacity,max-width] duration-[1400ms]`. ⚠ Adlı sabit
    /// olduğu için `hareket_dili_guard` H2 (literal süre alfabesi) onu
    /// SAYMAZ — bu bilerek ve yazılı: süre uydurulmadı, prototipten geldi.
    static let klavyeBelirmeMs = 1_400
    /// AI satırında kaç harfte bir tık (`Landing.tsx` `count % 3`).
    static let aiTikAdimi = 3

    @ObservationIgnored private var bekleyenler: [Task<Void, Never>] = []
    @ObservationIgnored private let bitis: () -> Void
    /// h.46a'nın girdisi: oyuncu kabuk sorusunu uyanış BAŞLAMADAN önce
    /// cevaplamış mıydı (`SKUyanisKaydi.basla()`). Bitişte seçim buna göre
    /// korunur ya da SK › Fun › Terminal'e inilir.
    @ObservationIgnored private let basladigindaYanitliydi: Bool

    init(baslangic: SKVurus = .intro, basladigindaYanitliydi: Bool, bitis: @escaping () -> Void) {
        self.vurus = baslangic
        self.basladigindaYanitliydi = basladigindaYanitliydi
        self.bitis = bitis
    }

    /// intro'yu geçmiş mi (prototipin `introComplete`i).
    var introTamam: Bool { vurus.sira >= SKVurus.prompt.sira }
    /// Klavye uyandı mı (prototipin `lit`i).
    var uyandi: Bool { vurus.sira >= SKVurus.waking.sira }

    // MARK: - Saat

    /// Disclaimer kapalı: saat başlar. Bir kez; ikinci çağrı no-op.
    /// Başlangıç vuruşunun zamanlayıcısı (varsa) burada kurulur — `-skBeat`
    /// bir vuruşa atladığında prototipin `jumpToBeat`ı gibi o vuruşun kendi
    /// zamanlayıcısı koşar.
    func saatiBaslat() {
        guard introBaslangic == nil else { return }
        introBaslangic = Date()
        SKSesCalar.ortak.hazirla()   // kit ilk dokunuştan önce hazır olsun (M1-C4)
        if introTamam { klavyeGorunur = true }
        #if DEBUG
        print("[skUyanis] saat başladı vurus=\(vurus.rawValue)")
        #endif
        vurusaGirildi(vurus)
    }

    // MARK: - Oyuncu olayları

    /// Bir tuşa basıldı (ekran klavyesi ya da donanım klavyesi).
    /// `nokta`: tuşun KÜRESEL merkezi — uyanışın kıvılcım ve közü oradan
    /// doğar (prototip `Landing.tsx` `wake`: `emitAt(el, 'spark', 28, 1.1)` +
    /// `emitAt(el, 'ember', 40, 1.2)`). VoiceOver eyleminde konum yok ⇒ yok.
    func tusaBasildi(_ kod: String, nokta: CGPoint? = nil) {
        // Prototipte ses vuruş denetiminden ÖNCE çalar: her basış tıklar.
        SKSesCalar.ortak.cal(.click)
        SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
        guard introBaslangic != nil else { return }
        guard vurus == .intro || vurus == .prompt else { return }
        koken = kod
        gec(.waking)
        if let nokta {
            let havuz = SKParcacikHavuzu.ortak
            havuz.yay(.spark, nokta: nokta, sayi: Self.uyanisKivilcimi.sayi, guc: Self.uyanisKivilcimi.guc)
            havuz.yay(.ember, nokta: nokta, sayi: Self.uyanisKozu.sayi, guc: Self.uyanisKozu.guc)
        }
    }

    /// Uyanış patlaması (`Landing.tsx` `wake`) — sayı ve güç prototipten.
    static let uyanisKivilcimi = (sayi: 28, guc: 1.1)
    static let uyanisKozu = (sayi: 40, guc: 1.2)

    /// Strike tuşu (LONG/SHORT). Prototipte basış tıklar ve `beginStrike`e
    /// gider; strike-live SUNUCUNUN strike ucunu ister ve o uç bugün YOK
    /// (`SKUyanisStrike.servisVar`, DURUM.md › C4c). Tuş o yüzden kapalı
    /// çizilir; bu fonksiyon servis yokken hiçbir şey yazmaz.
    func strikeSec(_ taraf: SKStrikeTarafi) {
        guard vurus == .strikeOffer, SKUyanisStrike.servisVar else { return }
        SKSesCalar.ortak.cal(.click)
        SKSesCalar.ortak.cal(.thock, kazanc: 0.8)
    }

    /// "Open the terminal" — uyanışın tek çıkışı.
    func terminaliAc() {
        bekleyenler.forEach { $0.cancel() }
        bekleyenler.removeAll()
        SKUyanisKaydi.tamamla(basladigindaYanitliydi: basladigindaYanitliydi)
        bitis()
    }

    // MARK: - Geçiş

    private func gec(_ yeni: SKVurus) {
        vurus = yeni
        #if DEBUG
        print("[skUyanis] vurus=\(yeni.rawValue)")
        #endif
        vurusaGirildi(yeni)
    }

    /// Her vuruşun giriş zamanlayıcısı (prototipte vuruşa bağlı `useEffect`ler).
    private func vurusaGirildi(_ v: SKVurus) {
        SKUyanisHesapKaydi.vurusYaz(v)
        switch v {
        case .intro:
            let kalan = SKUyanisZamanlari.istemMs - gecenMs
            sonra(ms: max(0, SKUyanisZamanlari.satir1BitisMs - gecenMs)) { $0.klavyeGorunur = true }
            sonra(ms: max(0, kalan)) { $0.ilerleEger(.intro, .prompt) }
        case .prompt:
            klavyeGorunur = true
        case .waking:
            klavyeGorunur = true
            uyanmaBaslangic = Date()
            SKSesCalar.ortak.cal(.wake, kazanc: 0.9, perde: 1)
            sonra(ms: SKUyanisZamanlari.uyanmaMs) { $0.ilerleEger(.waking, .awake) }
        case .awake:
            uyanikBaslangic = Date()
            SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.8, perde: 1)
            let harf = SKUyanisMetin.t("uyanis.ai").count
            // AI satırı konuşurken her üçüncü harfte hafif tık
            // (`Landing.tsx`: `if (count % 3 === 0) play('click', { gain: 0.12 })`).
            for n in stride(from: Self.aiTikAdimi, through: harf, by: Self.aiTikAdimi) {
                sonra(ms: SKUyanisZamanlari.aiGecikmesiMs + n * Self.aiHarfMs) { a in
                    guard a.vurus == .awake else { return }
                    SKSesCalar.ortak.cal(.click, kazanc: 0.12)
                }
            }
            sonra(ms: Self.teklifeKalanMs(harf: harf)) {
                $0.ilerleEger(.awake, .strikeOffer)
            }
        default:
            break
        }
    }

    /// Prototipin `advanceIf`i: yalnız hâlâ `from`daysan `to`ya geç.
    private func ilerleEger(_ from: SKVurus, _ to: SKVurus) {
        guard vurus == from else { return }
        gec(to)
    }

    /// awake → strike-offer süresi: AI susar, sonra teklif gelir.
    static func teklifeKalanMs(harf: Int) -> Int {
        SKUyanisZamanlari.aiGecikmesiMs + harf * aiHarfMs + SKUyanisZamanlari.teklifAiSonrasiMs
    }

    /// intro saatinden bu yana geçen süre (ms); saat başlamadıysa 0.
    var gecenMs: Int {
        guard let b = introBaslangic else { return 0 }
        return Int(Date().timeIntervalSince(b) * 1000)
    }

    private func sonra(ms: Int, _ is: @escaping @MainActor (SKUyanisAkisi) -> Void) {
        let t = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(ms))
            guard !Task.isCancelled, let self else { return }
            `is`(self)
        }
        // Zamanlayıcı `self`i zayıf tutar: nesne giderse sessizce düşer.
        bekleyenler.append(t)
    }
}
