//
//  SKDersOynatici.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · ders oynatıcısı kabuğu (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ders kartının START'ından itilir (`Screen.skTrainDers(id:)`). Kabuk dört
//  parça çizer, kalıbı bilmez:
//   1. Ders kartı — başlık · ⓘ `train.ders.<id>` · tür · vaat · süre ·
//      "nasıl çalışır" satırları (DTO `nasilCalisir`; cümle sözleşmesi `skSatirSarar`, #443).
//   2. Durum şeridi `SKTurDurumu` — tur sayacı · durum · geri sayım · tek satır.
//   3. Karar yuvası `SKKalipKaydi.gorunum(baglam)` — kalıp görünümü (TI-3x).
//   4. Karne `SKKarne` (brüt → ücret → net) + defter `SKDefter`.
//  Hepsinin üstünde canlı başlık (Brif 543): `SKCanliRozeti` + VIRTUAL $.
//
//  ═══ AKIŞ (sunucu kararlıdır; istemci hesap yapmaz) ══════════════════════
//  · Sefer açılışı oyuncunun dokunuşudur (START → `POST /dersler/:id/sefer`).
//    Kartta süren sefer varsa (`oyuncuDurumu == .devam`) aynı POST açık
//    seferi YAZMADAN döner (200, idempotent) → oynatıcı kaldığı yerden açılır.
//  · Tur açılışı `Idempotency-Key` taşır: aynı deneme ağda düşüp yeniden
//    gönderilirse AYNI anahtar gider (sunucu aynı turu 200 döner); sunucu
//    cevap verdiyse (başarı ya da 409/400) anahtar düşer.
//  · WS yok (plan §0): tazeleme = öne geliş + sıradaki tur anı + açık turda
//    15 sn. Uygulama kapalıyken tur sunucuda kapanır; açılışta karne gelir:
//    kart `bitti` ise son biten seferin karnesi + defteri + YENİ SEFER (`SKSonSefer`, Brif 537).
//  · OFFLINE (409 `MARKET_OFFLINE`): yeni tur açılmaz, açık tur sunucuda
//    sürer — tek satır söylenir, defter durur. Satırın yeri (Blok 535-a rol 5):
//    karar cevabı kalıbın kartında, sefer/okuma düşüşü şeritte; ikisi birden yok.
//
//  ═══ SES (plan §3.3 — yeni ses dosyası YOK, terminal kataloğu) ═══════════
//  karar tuşu `action` · işlem açıldı (yeni dolumlu tur) `tradeOpen` — tek profil
//  `SKTrainRolSunum` (Blok 535-a rol 4) · tur KAPANDI net ≥ 0 `win`
//  / < 0 `loss` (işaret sunucunun `netP1x`i) · VOID / kaçırma `dismiss`
//  (oyuncu hatası değil, KARAR 9b) · 400 `INVALID_DECISION` `error` (yalnız
//  o). Her ses haptik eşiyle (`three_senses`): action · dismiss `.light` ·
//  tradeOpen `.medium` · win `.successPop` · loss · error `.warning`.
//  Ambiyans TI-1'in (`SKKokKabuk` tek satır).
//
//  ═══ ANİMASYON ════════════════════════════════════════════════════════════
//  Yalnız `RDLMotion`: tur kapanışı → karnenin gelişi TEK geçiş
//  (`RDLMotion.reveal`); geri sayım yalnız görünen şerit satırında.
//

import FirebaseAuth
import SwiftUI

// MARK: - Durum

@MainActor
@Observable
final class SKDersOynaticiDurumu {
    let dersId: String
    private(set) var yukleme: SKM3KokDurumu = .soruluyor
    private(set) var ders: SKTrainDersDetayDTO?
    private(set) var sefer: SKTrainSeferDTO?
    /// Şeridin tek satırı (sefer/okuma düşüşü; karar cevabı kalıbın kartında); yeni eylemde düşer.
    private(set) var hata: SKTrainHatasi?
    private(set) var calisiyor = false
    /// Son `GET /sefer` okunamadı → sebebi (ritim durdu); başarılı okumada düşer.
    private(set) var okumaHatasi: SKTrainHatasi?
    /// Sunucuya ulaşmamış tur açılışlarının anahtarı, deneme kapsamı başına (yeniden denemede aynı; N1: eylem başına ayrı).
    @ObservationIgnored private var bekleyenAnahtarlar: [String: String] = [:]
    /// X162: seferi yalnız EN SON çıkan okuma yazar. Ritim/zamanlayıcı okuması
    /// `turAc`/`karar` POST'undan ÖNCE çıkıp sonraki okumadan SONRA dönünce sefer
    /// karar öncesine geri sarılıyordu.
    @ObservationIgnored private var sira = SKYanitSirasi()

    init(dersId: String) { self.dersId = dersId }

    // ── Okuma ─────────────────────────────────────────────────────────────

    func yukle() async {
        guard SKTrainServisi.istenebilir else { yukleme = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        // Y5: ilk cevap bağlanma sınırında gelmezse OFFLINE (`SKTrainBaglanmaSiniri`) — oynatıcı BAĞLANIYOR'da asılı kalmaz.
        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.yukleme == .soruluyor }, { [weak self] in self?.yukleme = .offline })
        defer { if yukleme != .soruluyor { sinir.cancel() } }
        do {
            let d = try await SKTrainServisi.ortak.ders(dersId)
            ders = d
            yukleme = .acik
            // Brif 537: kart `bitti` → son biten seferin karnesi + defteri (önceden yalnız START gelirdi).
            switch SKSonSefer.acilis(d.kart.oyuncuDurumu, seferVar: sefer != nil) {
            case .acikSefer: await seferiGetir()
            case .sonBitenSefer: await sonBitenSeferiGetir()
            case .baslat: break
            case nil: if let s = sefer { await tazele(s.id) }
            }
        } catch {
            // X133: iptal edilen yükleme bir düşüş değil — hâle dokunmaz.
            if Task.isCancelled { return }
            yukleme = .init(trainHatasi: error)
        }
    }

    /// Brif 537: `GET /ilerleme` → dersin son biten seferi (`SKSonSefer.kimlik`) → `GET /sefer/:id`.
    /// Ses yok (geçiş değil, geçmiş). Okunamazsa START kalır, sebep tek satır (`hata`).
    private func sonBitenSeferiGetir() async {
        do {
            let i = try await SKTrainServisi.ortak.ilerleme()
            guard let id = SKSonSefer.kimlik(i.seferler, dersId: dersId, an: SKM3Istemci.an) else { return }
            let s = try await SKTrainServisi.ortak.sefer(id)
            guard sefer == nil else { return }
            RDLMotion.akici(RDLMotion.reveal) { sefer = s }
        } catch {
            let h = SKTrainHatasi.sinifla(error)
            // X133: iptal edilen okuma bir okuma düşüşü değil — şerit satırı açılmaz (`tazele` emsali, 566).
            if h == .istemde { return }
            hataYaz(h, .okuma)
        }
    }

    /// `GET /sefer/:id` — geçişleri sesle söyler (öncekiyle kıyas).
    /// `false` = sunucu okunamadı (şerit tek satır söyler; ritim durur).
    @discardableResult
    func tazele() async -> Bool {
        guard let s = sefer else { return false }
        return await tazele(s.id)
    }

    /// 554 K1: seferin yapı izi (durum · ara karne · turların kimlik·durum·an sayısı); sayılar iz dışında (`SKSeferYapisi`).
    /// İniş d1 Z1: tur İÇİNDEKİ anlar da yapıdır — P09 ara karnesinin gelişi (`araKarne`) ve turun an sayısı: P09 okumaları
    /// (`gorunurDurum["okumalar"]`, S-P09 `RejimGorunurDurumSemasi`) · P06 parça dolumları (`["dolumlar"]` dizileri, S-P06).
    private static func yapiIzi(_ s: SKTrainSeferDTO) -> [String] {
        SKSeferYapisi.iz(durum: s.durum.rawValue, araKarne: s.araKarne != nil,
                         turlar: s.turlar.map { ($0.id, $0.durum.rawValue, anSayisi($0.gorunurDurum)) })
    }

    /// Tur içi an sayısı: okumalar + parça dolumları (öteki kalıplarda 0). Sayım, hesap değil.
    private static func anSayisi(_ g: [String: SKHamJSON]?) -> Int {
        guard let g else { return 0 }
        var dolumlar: [SKHamJSON] = []
        if case .nesne(let d)? = g["dolumlar"] { dolumlar = d.values.flatMap { $0.dizi } }
        return [g["okumalar"]?.dizi ?? [], dolumlar].flatMap { $0 }.count
    }

    @discardableResult
    private func tazele(_ id: String) async -> Bool {
        let n = sira.basla("sefer")
        do {
            let yeni = try await SKTrainServisi.ortak.sefer(id)
            // X162: arada yeni okuma çıktı — o yazar; bu okuma düşüş de sayılmaz.
            guard sira.yazar("sefer", n) else { return true }
            let bitti = sefer?.durum == .acik && yeni.durum != .acik
            gecisiSoyle(eski: sefer, yeni: yeni)
            // 554 K1 (ölçüldü): reveal yalnız YAPI değişince (tur kapanışı → karne · yeni tur · sefer bitti); saniyelik veri
            // tazelemesi (P08 `gorunurDurum`) animasyonsuz ve pompasız — her cevabı reveal ile yazmak bütün oynatıcı ağacını
            // her saniye animasyonlu güncelliyordu (DisplayLink 15–20 ms/s). Karar saf katmanda: `SKSeferYapisi`.
            if SKSeferYapisi.degisti(eski: sefer.map(Self.yapiIzi), yeni: Self.yapiIzi(yeni)) {
                RDLMotion.akici(RDLMotion.reveal) { sefer = yeni }
            } else {
                sefer = yeni
            }
            // KARAR 139: sefer az önce bittiyse kartın `yeniSeferAcilis`i değişti — yalnız bu geçişte
            // dersi bir kez yeniden oku (ritim değil); okunamazsa eski kart kalır, 409 satırı yine söyler.
            if bitti, let d = try? await SKTrainServisi.ortak.ders(dersId) { ders = d }
            // Blok 535-a: okuma düşüşünün tek satırı şeritte — okuma döndüyse o satır da düşer (bayat sebep kalmaz).
            if okumaHatasi != nil, hata == okumaHatasi { hata = nil }
            okumaHatasi = nil
            return true
        } catch {
            // X162: arada yeni okuma çıktı — onun sonucu yazar; bu okumanın düşüşü şerit satırı açmaz.
            guard sira.yazar("sefer", n) else { return false }
            let h = SKTrainHatasi.sinifla(error)
            // 566: görevi iptal edilen okuma bir okuma düşüşü değil — OFFLINE kartı ve şerit satırı açılmaz.
            if h == .istemde { return false }
            hataYaz(h, .okuma)
            okumaHatasi = h
            return false
        }
    }

    // ── Yazma ─────────────────────────────────────────────────────────────

    /// START / YENİ SEFER — idempotent: açık sefer varsa o döner.
    func seferAc() async {
        await seferiGetir()
    }

    private func seferiGetir() async {
        guard !calisiyor else { return }
        calisiyor = true
        defer { calisiyor = false }
        hata = nil
        do {
            let s = try await SKTrainServisi.ortak.seferAc(dersId: dersId)
            RDLMotion.akici(RDLMotion.reveal) { sefer = s }
        } catch {
            let h = SKTrainHatasi.sinifla(error)
            hataYaz(h, .sefer)
            hataSesi(h)
            // Denetim notu 2 (KARAR 139): sunucu «ertesi gün» dediyse kartın `yeniSeferAcilis`i bayat —
            // dersi bir kez yeniden oku (START kapanır, sebep açılış saati); okunamazsa satır yine söyler.
            if case .ertesiGun = h, let d = try? await SKTrainServisi.ortak.ders(dersId) { ders = d }
        }
    }

    /// Denetim notu 1 (KARAR 139): kartın açılış anı gelince dersi bir kez yeniden oku — gece yarısı
    /// geçince START kendiliğinden açılır (ritim değil; anı yoksa ya da geçmişse hemen döner).
    func acilistaYenile() async {
        guard let an = SKM3Istemci.an(ders?.kart.yeniSeferAcilis) else { return }
        let kalan = an.timeIntervalSince(SKTrainZaman.simdi(Date()))
        guard kalan > 0 else { return }
        try? await Task.sleep(for: .seconds(kalan + 1))
        guard !Task.isCancelled, let d = try? await SKTrainServisi.ortak.ders(dersId) else { return }
        ders = d
    }

    /// Kalıbın `turAc`ı — `nil` = açıldı.
    func turAc(_ karar: [String: SKHamJSON]) async -> SKTrainHatasi? {
        guard let ders, let s = sefer else { return .bulunamadi }
        calisiyor = true
        defer { calisiyor = false }
        hata = nil
        // I-P18b (535-a): P18 kartını ekran kendiliğinden açar (oyuncu basmadı) → basış ve kabul sesi yok.
        let akisKarti = ders.kart.kalip == .akis && karar["islem"] == .metin("kart")
        if !akisKarti { SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi) }
        let kapsam = idemKapsami(ders, karar)
        let anahtar = bekleyenAnahtarlar[kapsam] ?? SKTrainServisi.yeniAnahtar()
        bekleyenAnahtarlar[kapsam] = anahtar
        do {
            let tur = try await SKTrainServisi.ortak.turAc(seferId: s.id, kalip: ders.kart.kalip, karar: karar, anahtar: anahtar)
            bekleyenAnahtarlar[kapsam] = nil
            // Ses sunucunun cevabından (yeni tur: önceki dolum 0); tazele düşse de çalar.
            // P18 okuma seçimi tahmin kilidi (P04 rolü, `tradeOpen` bir kez); kendiliğinden kart sessiz.
            // I-P17a: P17 bölge kilidi P04 kilidiyle aynı rol (tek ses profili; plan §3 kabul I-P17a).
            if !akisKarti { kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis) }
            // X281: basışın cevabı (açılan tur) şeride HEMEN yazılır; şerit `GET /sefer`i beklemez, okuma arkadan tamamlar.
            acilanTuruYaz(tur, seferId: s.id)
            await tazele(s.id)
            return nil
        } catch {
            let h = SKTrainHatasi.sinifla(error).dersle(ders)
            // Sunucu cevap verdiyse deneme bitti; ağda düştüyse anahtar kalır.
            if h != .ulasilamadi { bekleyenAnahtarlar[kapsam] = nil }
            hataYaz(h, .karar)
            hataSesi(h)
            return h
        }
    }

    /// X281 (TF 2017 öncesi): «SONRAKİ TUR / TURU OYNA» basışından sonra şerit eski turun BİTTİ hâlinde, `POST` cevabından
    /// sonra bir de `GET /sefer` dönene dek kalıyordu. `POST /sefer/:id/tur` cevabı açılan turun kendisidir (sunucunun
    /// DTO'su, uydurma yok) → seferin listesine hemen eklenir (`seferAc`ın cevabı doğrudan yazması emsali). Bitmiş tur
    /// eklenmez (kazanç / kayıp sesi `tazele`nin kıyasında çalar, `gecisiSoyle`); tur listede varsa okuma yazar. Uçuştaki
    /// eski okumalar düşer (X162 sırası): eklenen turu karar öncesi bir okuma geri saramaz.
    private func acilanTuruYaz(_ tur: SKTrainTurDTO, seferId: String) {
        guard let s = sefer, s.id == seferId, s.durum == .acik,
              let liste = SKAcilanTur.ekle(s.turlar, yeni: tur, bitti: tur.durum.bittiMi) else { return }
        sira.basla("sefer")
        let guncel = s.turlarla(liste)
        // Yeni tur = yapı değişimi (554: reveal yalnız yapı değişince) → okumanın yeni tur reveal'iyle aynı an.
        RDLMotion.akici(RDLMotion.reveal) { sefer = guncel }
    }

    /// Bekleyen anahtarın kapsamı: gövdenin `islem`i; P18'de o eylemin kartı (`SKP18Kapi.idemKapsami`, sunucunun görünür durumundan).
    private func idemKapsami(_ ders: SKTrainDersDetayDTO, _ karar: [String: SKHamJSON]) -> String {
        let islem: String? = if case .metin(let m)? = karar["islem"] { m } else { nil }
        guard ders.kart.kalip == .akis else { return islem ?? "" }
        let g = guncelTur.flatMap { SKTrainAkisGorunurDurumu($0.gorunurDurum.map(SKHamJSON.nesne)) }
        return SKP18Kapi.idemKapsami(islem: islem, etkinW: g?.etkinKart?.W, sonW: g?.kartlar.map(\.W).max())
    }

    /// Kalıbın `kararVer`i — `nil` = kabul edildi.
    func kararVer(_ turId: String, _ karar: [String: SKHamJSON]) async -> SKTrainHatasi? {
        guard let s = sefer else { return .bulunamadi }
        calisiyor = true
        defer { calisiyor = false }
        hata = nil
        SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)
        let once = s.turlar.first { $0.id == turId }?.dolumlar.count ?? 0
        do {
            let tur = try await SKTrainServisi.ortak.karar(turId: turId, karar: karar)
            // P16-PLAN §4 S8: P16 dört yol seçimi tahmin kilidi — P04 kilidiyle aynı rol (`tradeOpen` bir kez).
            kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)
            await tazele(s.id)
            return nil
        } catch {
            let h = SKTrainHatasi.sinifla(error)
            hataYaz(h, .karar)
            hataSesi(h)
            await tazele(s.id)
            return h
        }
    }

    /// Blok 535-a rol 5: karar cevabı kalıbın kartında söylenir (kalıp dönen hatayı çizer);
    /// şerit yalnız sefer/okuma düşüşünü taşır — aynı satır iki yerde yazılmaz.
    private func hataYaz(_ h: SKTrainHatasi, _ kaynak: SKTrainRolSunum.HataKaynagi) {
        if SKTrainRolSunum.seritte(kaynak) { hata = h }
    }

    /// Rol 4: `tradeOpen` yalnız işlem açıldıysa (sunucu cevabında turun dolumu arttı) ya da P04 kilidi.
    private func kabulSesi(oncekiDolum: Int, _ tur: SKTrainTurDTO, bolgeKilidi: Bool) {
        if let ses = SKTrainRolSunum.kabulSesi(kabul: true, oncekiDolum: oncekiDolum, sonrakiDolum: tur.dolumlar.count,
                                               bolgeKilidi: bolgeKilidi) {
            SKTrainRolSunum.cal(ses)
        }
    }

    // ── Görünür türevler (sayım; para hesabı yok) ────────────────────────

    /// Açık ya da en son tur (sıraya göre).
    var guncelTur: SKTrainTurDTO? {
        sefer?.turlar.max { $0.sira < $1.sira }
    }

    /// Net'i olan en son kapanmış tur (karnenin tur bölümü).
    var sonKapananTur: SKTrainTurDTO? {
        sefer?.turlar.filter { $0.durum == .kapandi && $0.netP1x != nil }.max { $0.sira < $1.sira }
    }

    /// Sunucuda süren tur var mı (tazeleme ritmi).
    var turSuruyor: Bool {
        sefer?.turlar.contains { !$0.durum.bittiMi } ?? false
    }

    // ── Ses ───────────────────────────────────────────────────────────────

    /// Hata sesi yalnız oyuncu hatasında (400); 409 ailesi sessiz, satır söyler.
    private func hataSesi(_ h: SKTrainHatasi) {
        if h.kararReddi { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
    }

    /// Yeni biten turları söyler: KAPANDI → net işaretiyle win/loss · VOID ve
    /// kaçırma → dismiss. Tek ses: birden çok tur aynı tazelemede bittiyse en sonuncusu.
    private func gecisiSoyle(eski: SKTrainSeferDTO?, yeni: SKTrainSeferDTO) {
        guard let eski else { return }
        let onceki = Dictionary(uniqueKeysWithValues: eski.turlar.map { ($0.id, $0.durum) })
        let biten = yeni.turlar
            .filter { $0.durum.bittiMi && onceki[$0.id].map { !$0.bittiMi } ?? true }
            .max { $0.sira < $1.sira }
        guard let biten else { return }
        switch biten.durum {
        case .kapandi:
            if let net = biten.netP1x {
                SFXManager.shared.playEnhanced(net >= 0 ? ActionSound.win : ActionSound.loss,
                                               haptic: net >= 0 ? .successPop : .warning)
            }
        case .void, .kacirildiGecerli, .kacirildiHata, .suresiDoldu:
            SFXManager.shared.play(.dismiss, haptic: .light)
        case .acik, .bekliyor, .bilinmeyen:
            break
        }
    }
}

// ACILAN-TUR-SAF:BAS
/// X281 saf kural (yalnız stdlib; nöbet `swiftc` ile koşar): basışın açtığı tur listeye eklenir mi.
/// `nil` = dokunma (tur bitmiş → ses ve karne okumadan gelir · tur zaten listede → okuma yazar).
enum SKAcilanTur {
    static func ekle<T: Identifiable>(_ turlar: [T], yeni: T, bitti: Bool) -> [T]? {
        guard !bitti, !turlar.contains(where: { $0.id == yeni.id }) else { return nil }
        return turlar + [yeni]
    }
}
// ACILAN-TUR-SAF:SON

// MARK: - Ekran

struct SKDersOynatici: View {
    static let dilAnahtari = "sk.cip.lessons"
    /// Başlığın EN varsayılanı — metin anahtardan (`sk.cip.lessons`, iki dilde).
    static let baslik = "LESSONS"
    let dersId: String

    @Environment(\.skKabukIcinde) private var kabukIcinde
    @State private var durum: SKDersOynaticiDurumu
    /// Öne gelişte artar → tazeleme görevi baştan kurulur.
    @State private var ritim = 0
    /// #541: «HOW IT WORKS» listesi katlı gelir; açık/kapalı oturum içinde (oynatıcı yaşadıkça) hatırlanır.
    @State private var nasilAcik = false
    /// d2 B4: kalıbın bildirdiği canlı durum (`SKKalipCanliDurumu`); `nil` = besleme.
    @State private var kalipCanli: SKBeslemeDurumu?
    /// Ritim YALNIZ ekran görünür + uygulama öndeyken döner (Blok 527): P05
    /// penceresinde `GET /sefer/:id` "görüldü" damgalar (KARAR 42 d) — arkada
    /// ya da örtülüyken atılan okuma kaçırmayı oyuncu hatasına çevirirdi.
    /// ⚠ `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep `.background`
    /// döner (`SKFiyatGrafigi` notu) — bildirim okunur.
    @State private var gorunur = false
    /// #540: kalıpların satır kaydırması için `ScrollViewProxy` köprüsü (sabit kimlik).
    @State private var kaydirKoprusu = SKKaydirKoprusu()
    @State private var onde = UIApplication.shared.applicationState == .active
    /// Oturum değişimi (Blok 527, web/RN denetimi): başka hesabın seferi kalmaz.
    @State private var uid = Auth.auth().currentUser?.uid

    init(dersId: String) {
        self.dersId = dersId
        _durum = State(initialValue: SKDersOynaticiDurumu(dersId: dersId))
    }

    var body: some View {
        if kabukIcinde {
            kaydirmaKabi
        } else {
            kaydirmaKabi.pageTitle(AppLocale.t(Self.dilAnahtari, value: Self.baslik))
        }
    }

    private var kaydirmaKabi: some View {
        ScrollViewReader { vekil in
            kaydirma
                .onAppear {
                    // #540: kalıplar (P04) olay anında değen satırı görünür kaydırır.
                    kaydirKoprusu.eylem = { kimlik in
                        RDLMotion.akici(RDLMotion.reveal) { vekil.scrollTo(kimlik, anchor: .center) }
                    }
                }
        }
        .environment(\.skKaydir, kaydirKoprusu)
    }

    private var kaydirma: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                canliBaslik
                if let ders = durum.ders {
                    dersKarti(ders)
                    if let sefer = durum.sefer {
                        seferBolumu(ders, sefer)
                    } else {
                        baslat(ders)
                    }
                } else {
                    SKYuzeyKarti(baslik: "LESSONS", dilAnahtari: Self.dilAnahtari, bilgi: "train.lesson") {
                        SKYuzeyDurumu(metin: durum.yukleme == .bos
                                      ? AppLocale.t("sk.train.kok.kapali", value: "No lesson is open to play.")
                                      : durum.yukleme.metin)
                    }
                }
                #if DEBUG
                // Brif 543: ölçek çubuğu + vurgu kenarı fikstür önizlemesi (yalnız `-sk_543_olcek_onizleme`).
                if SKOlcekOnizleme.acik { SKOlcekOnizleme() }
                #endif
                // Tek satır durum rolü — kökle (`SKTrainKoku`) aynı rol, aynı görünüm (TI-K rol süpürmesi).
                SKYuzeyDurumu(metin: "Education · VIRTUAL $ · not investment advice", dilAnahtari: "sk.train.kok.apple")
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
            // d2 B4: kalıbın canlı kaynağı (P07 defter önizlemesi) varsa üst rozet onu okur.
            .onPreferenceChange(SKKalipCanliDurumu.self) { kalipCanli = $0 }
        }
        .simultaneousGesture(DragGesture(minimumDistance: 8)
            .onChanged { _ in kaydirKoprusu.elleSon = Date() }
            .onEnded { _ in kaydirKoprusu.elleSon = Date() })
        .skM3KokZemini()
        .task(id: uid) { await durum.yukle() }
        // Denetim notu 1: açılış anında ders bir kez yeniden okunur (gece yarısı START açılır).
        .task(id: durum.ders?.kart.yeniSeferAcilis) { await durum.acilistaYenile() }
        .task(id: RitimAnahtari(sefer: durum.sefer?.id, sayac: ritim, etkin: gorunur && onde)) {
            guard gorunur && onde else { return }
            if ritim > 0 { await durum.tazele() }
            await tazelemeRitmi()
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // Öne geliş: ritim yeniden kurulur (eski görev iptal; tek döngü).
            onde = true
            ritim += 1
            oturumuDenetle()
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            // Öne geliş: ritim yeniden kurulur (eski görev iptal; tek döngü).
            onde = true
            ritim += 1
            oturumuDenetle()
        }
        .onReceive(NotificationCenter.default.publisher(for: .AuthStateDidChange)) { _ in oturumuDenetle() }
    }

    /// Hesap değiştiyse eski seferin durumu atılır, ders yeni hesapla okunur.
    private func oturumuDenetle() {
        let yeni = Auth.auth().currentUser?.uid
        guard yeni != uid else { return }
        durum = SKDersOynaticiDurumu(dersId: dersId)
        uid = yeni
    }

    // ── 0. Canlı başlık (R3 I1 · Brif 543, denetim 0.1) ─────────────────

    /// Oynatıcının başlığında beslemenin gerçek hâli: `SKCanliRozeti` (LIVE nabızlı · CONNECTING · OFFLINE) +
    /// `SKSanalDolarRozeti` — plan §0.3 canlı dil «● LIVE DATA · VIRTUAL $» (pilot `_canli.js` `[data-canli]`).
    /// Coins/Arena ile aynı bileşen, aynı kaynak (`SKTerminalBeslemeOkuyucu`: soket + son tik yaşı).
    /// Ekranın tek nabız SÜRÜCÜSÜ bu rozettir (`AmbientGate` anahtarı ekran başına tek); P01 açık tur dairesi
    /// aynı periyot (1,4 sn) ve fazda atan eşidir (`AmbientNabizEsi`, 547-b).
    /// P02 perf (2026-11-05, f662e8c8 kökü): başlık kendi `Equatable` görünümünde — oynatıcının gövdesi (tazeleme ·
    /// tur · karne) yeniden değerlendirildikçe besleme okuyucusu ve rozet yeniden kurulmaz; yalnız sembol ya da kalıbın
    /// canlı hâli değişince. Görünüm birebir (aynı HStack, aynı roller).
    private var canliBaslik: some View {
        SKOynaticiCanliBasligi(sembol: Self.canliSembol(tur: durum.guncelTur, ders: durum.ders),
                               kalipCanli: kalipCanli)
            .equatable()
    }

    /// Rozetin izlediği sembol: süren turun sembolü → dersin `SEMBOL` / `SYM` sabiti → BTC (beslemenin
    /// canlılık çapası, `SKBeslemeDurumu.hesapla` ile aynı). Hesap değil, seçim.
    /// P10 KUYRUK K14: ikili turun `sembol`ü sunucunun yer tutucusudur (BTCUSDT) → okunmaz; rozet oynanan çiftin ilk
    /// bacağını izler (`SKP10Saf.rozetCoini` = şerit çiftiyle tek kaynak), çift yoksa ders sabiti → BTC.
    /// Çıktı yalnız bir `String`: Equatable başlığın girdisi yalnız sembol değişince değişir.
    static func canliSembol(tur: SKTrainTurDTO?, ders: SKTrainDersDetayDTO?) -> String {
        if let tur, tur.kalip == .ikili {
            if let a = SKP10Saf.rozetCoini(SKTrainIkiliGorunurDurumu(tur.gorunurDurum)) { return SKTerminalBeslemeSaati.temizle(a) }
        } else if let tur {
            return SKTerminalBeslemeSaati.temizle(tur.sembol)
        }
        for anahtar in ["SEMBOL", "SYM"] {
            if case .metin(let s) = ders?.sabitler[anahtar]?.deger ?? .yok { return SKTerminalBeslemeSaati.temizle(s) }
        }
        return "BTC"
    }

    // ── 1. Ders kartı ────────────────────────────────────────────────────

    private func dersKarti(_ ders: SKTrainDersDetayDTO) -> some View {
        // X283: ders kartıyla aynı rol — tür rozeti başlık satırında değil, vaatin altında kendi satırında (`SKDersKarti`).
        // #443 (TF 2017 son tarama 7 AX1): başlık, vaat ve «nasıl çalışır» satırları CÜMLEDİR → sarar, küçülmez
        // (`skSatirSarar`). Kural listesi AX1'de «Fiyat: Binance'ten canlı BTC, ETH ve SO…» diye kesiliyor, kısa satırlar
        // («Geç: dışarıda kal.») tam, uzunlar 0,76'ya küçük çiziliyordu — aynı listede iki punto. P01–P18 tek bileşen.
        SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(verbatim: ders.kart.vaat)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar()
                HStack(spacing: normalizeWidth(8)) {
                    SKRozet(metin: ders.kart.tur.metin, renk: .rdlAmber, bicim: .cerceve)
                    Spacer(minLength: 0)
                }
                if let sure = SKDersKarti.sureMetni(ders.kart) {
                    Text(verbatim: sure)
                        .rdlYazi(.etiket)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .skSatirSarar()   // #446 meta satırı sarar
                }
                SKDersNasilBolumu(satirlar: ders.nasilCalisir, acik: $nasilAcik)
            }
        }
    }

    /// ⓘ kimliği Server sayfasıyla (`train.ders.p01`); katalogda yoksa ⓘ çizilmez.
    static func bilgiKimligi(_ id: String) -> String { "train.ders." + id.lowercased() }

    // ── Sefer yok: START ─────────────────────────────────────────────────

    private func baslat(_ ders: SKTrainDersDetayDTO) -> some View {
        let kilitli = ders.kart.oyuncuDurumu == .kilitli
        let ertesiGun = SKTrainZaman.yeniSeferSatiri(ders.kart.yeniSeferAcilis)
        // I-P09c d1 (D1) · d2: tanınmayan kalıp oynanmaz — tuş kapalı, sözü «uygulamayı güncelle» (Onay 217, aynada yokken «—»).
        let oynanir = ders.kart.kalip.oynanirMi
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            SKPiyasaBirincilTus(metin: oynanir ? AppLocale.t("sk.train.eylem.basla", value: "START") : SKTrainDurumSozu.guncelle,
                                acik: oynanir && !kilitli && ertesiGun == nil,
                                sebep: kilitli ? (ders.kart.kosul ?? SKTrainHatasi.kilitli(kosul: nil).metin) : (oynanir ? ertesiGun : nil),
                                yukleniyor: durum.calisiyor) {
                Task { await durum.seferAc() }
            }
            if let hata = durum.hata {
                SKYuzeyDurumu(metin: hata.metin, renk: hata.kararReddi ? .rdlZarar : .rdlSoluk)
            }
        }
    }

    // ── Sefer: şerit · yuva · karne · defter ─────────────────────────────

    @ViewBuilder
    private func seferBolumu(_ ders: SKTrainDersDetayDTO, _ sefer: SKTrainSeferDTO) -> some View {
        SKYuzeyKarti(yogun: true) {
            SKTurDurumu(sefer: sefer, kalip: ders.kart.kalip, tur: durum.guncelTur, hata: durum.hata,
                        yenidenSor: durum.okumaHatasi != nil ? { ritim += 1 } : nil,
                        sureDoldu: { Task { await durum.tazele() } },
                        grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler),
                        coinSayisi: { if case .metin(let s) = ders.sabitler["SYMS"]?.deger ?? .yok { return s.split(separator: ",").count }
                                      return nil }(),
                        turBoyuSabiti: ders.sabitler["ROUND"]?.deger.sayi.flatMap { Int(exactly: $0) })
        }
        if sefer.durum == .acik {
            SKKalipKaydi.gorunum(baglam(ders, sefer))
        }
        // I-P09b (orkestra onayı): P09 rejimde sefer = 1 tur — sefer sürerken kapanan tur yoktur; tur karnesi (kare 4,
        // rozet AÇIK) sunucunun `araKarne`sinden çizilir, d1 Z1: yalnız seferde okuma varken (pilot kilit ekranının
        // altında boş karne yok). Öteki dersler birebir.
        // I-P10b: P10 ikili de sefer = 1 tur — karne (tablo · defter · tur karnesi) seferde en az bir tahmin varken.
        // I-P17b: P17 de sefer = 1 tur — karne seferde en az bir okuma varken (sunucunun `tur.okunan`ı). Aşağıdaki koşulla birlikte doğmaz.
        if ders.kart.kalip == .kabulRet, sefer.durum == .acik, durum.sonKapananTur == nil, SKP17KarneSunum.okunanVar(sefer.araKarne) {
            SKKarne(sefer: sefer, tur: nil, ders: ders)
                .transition(.opacity)
        }
        if sefer.durum != .acik || durum.sonKapananTur != nil || (ders.kart.kalip == .rejim && SKP09KarneSunum.okumaVar(sefer.araKarne))
            || (ders.kart.kalip == .ikili && SKP10KarneSunum.tahminVar(sefer.araKarne)) {
            SKKarne(sefer: sefer, tur: durum.sonKapananTur, ders: ders)
                .transition(.opacity)
        }
        if sefer.durum != .acik {
            // KARAR 139: yeni sefer ertesi UTC gününde — tuş kapalı, sebep sunucunun açılış saati.
            let ertesiGun = SKTrainZaman.yeniSeferSatiri(ders.kart.yeniSeferAcilis)
            // I-P09b: P09 rejimde tuş pilot kare 5 sözüyle (PİYASAYI YENİDEN OKU); öteki dersler birebir.
            // I-P09c d2: tanınmayan kalıpta söz «uygulamayı güncelle», tuş kapalı.
            SKPiyasaBirincilTus(metin: !ders.kart.kalip.oynanirMi ? SKTrainDurumSozu.guncelle
                                    : ders.kart.kalip == .rejim
                                    ? AppLocale.t("sk.train.p09.yenidenOku", value: "READ THE MARKET AGAIN")
                                    // I-P10b (KARAR 147): P10 biten seferden yeni sefer pilot kare 5 sözüyle (NEXT ROUND).
                                    : ders.kart.kalip == .ikili
                                    ? AppLocale.t("sk.train.p10.sonrakiTur", value: "NEXT ROUND")
                                    // I-P17b (KARAR 147): P17 biten seferden yeni sefer pilot kare 5 sözüyle.
                                    : ders.kart.kalip == .kabulRet
                                    ? AppLocale.t("sk.train.p17.sonraki", value: "READ THE NEXT LEVEL")
                                    : AppLocale.t("sk.train.eylem.yeniSefer", value: "START A NEW CAMPAIGN"),
                                acik: ertesiGun == nil && ders.kart.kalip.oynanirMi,
                                sebep: ders.kart.kalip.oynanirMi ? ertesiGun : nil,
                                yukleniyor: durum.calisiyor) {
                Task { await durum.seferAc() }
            }
        }
        // Blok 534-d3 K2: P05 «time» nedeninin süresi ders sabitinden (pilot `mmss(ROUND_MS)`).
        // Blok 534-d4 K2-1: kaçırılan tur «expired» süresi FLAG_MS (pilot `mmss(FLAG_MS)`, P05-T030:625).
        // Blok 534-d6 S: sabit ms olarak geçer; ms → sn ve `mmss` biçimi saf katmanda (`SKDefterSunum.nedenMetni`).
        // P09 kapanış AÇIK-1: parasız kalıpta (P09 rejim) defter kartı yok — okuma tablosu karnenin parçası.
        // I-P16b (P16-PLAN §3 «SKDefterSunum P16 dalı»): P16 parasız ama olay listesi («Last impulses») defterin kendisidir
        // (P15 emsali) — defter kartı çizilir, başlıkta net yok (`SKDefterSunum.baslik`).
        if ders.kart.kalip.paraliMi || ders.kart.kalip == .itki || ders.kart.kalip == .kabulRet {
            // #546: `sayacli` = başlık `turSirasi` ile çizilen kalıplar; P03 (`cagri`, sunucunun `turYeri`si) ve `ikili` kendi sayacında.
            // #539: defterin tur etiketi şeritle aynı aralığı yazar (P04 «5DK» · P05 «15DK»; turun kayıt aralığı 1m / 1s değil).
            SKDefter(turlar: sefer.turlar, turSuresiMs: ders.sabitler["ROUND_MS"]?.deger.sayi,
                     kararSuresiMs: ders.sabitler["FLAG_MS"]?.deger.sayi,
                     grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler),
                     sayacli: SKDefterSunum.sayacliMi(ders.kart.kalip))
        }
    }

    private func baglam(_ ders: SKTrainDersDetayDTO, _ sefer: SKTrainSeferDTO) -> SKKalipBaglami {
        let d = durum
        return SKKalipBaglami(ders: ders, sefer: sefer, tur: d.guncelTur,
                              // d3 (P06 canlı bulgu): tur açılınca tazeleme ritmi yeniden kurulur — açılıştan önce «süren bir şey
                              // yok» diye biten görev, oyuncunun açtığı turu (P01 · P04 · P06) hiç tazelemiyordu.
                              turAc: { karar in
                                  let h = await d.turAc(karar)
                                  if h == nil { ritim += 1 }
                                  return h
                              },
                              kararVer: { turId, karar in await d.kararVer(turId, karar) },
                              okumaHatasi: d.okumaHatasi,
                              // Ritim hata ile durduysa yeniden kurulur (görev `ritim > 0` iken önce tazeler).
                              yenidenSor: { ritim += 1 })
    }

    // ── Tazeleme ritmi (WS yok) ──────────────────────────────────────────

    /// Sıradaki tur anına kadar bekler (en az 1, en çok 30 sn); bilinmiyorsa
    /// ve sunucuda süren tur varsa 15 sn; turu sunucu açan derste (kartın
    /// `sunucuAcar`ı: P02 · P03 · P05) tur yokken de 15 sn. Süren bir şey yoksa ya da sunucu
    /// okunamazsa döngü biter (`istek_seli_envanter` sınıfı `hata-durur`).
    /// P18 etkin kartı (ritim için; sunucunun `gorunurDurum`u).
    private var akisEtkinKart: SKTrainAkisEtkinKart? {
        durum.guncelTur.flatMap { SKTrainAkisGorunurDurumu($0.gorunurDurum.map(SKHamJSON.nesne)) }?.etkinKart
    }

    private func tazelemeRitmi() async {
        while !Task.isCancelled {
            guard let s = durum.sefer, s.durum == .acik else { return }
            let bekle: TimeInterval
            if let k = durum.ders?.kart, k.kalip == .akis,
                      let r = SKP18Kapi.ritim(durum: akisEtkinKart?.durum, W: akisEtkinKart?.W,
                                              winMs: durum.ders?.sabitler["WIN_MS"]?.deger.sayi.map { Int($0) },
                                              simdiMs: Int(SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000)) {
                // I-P18b (§3 ders 8 · d1 K5): kart pencere sürüyor / kayıt bekleniyorken kapanışa uyanır, kapanıştan
                // sonraki 30 sn 2 sn ritim (yalnız `GET /sefer`; Binance'e istek yok).
                bekle = r
            } else if let an = SKM3Istemci.an(s.siradakiTur) {
                bekle = min(30, max(1, an.timeIntervalSince(SKTrainZaman.simdi(Date()))))
            } else if durum.turSuruyor {
                bekle = 15
            } else if let kart = durum.ders?.kart, SKKalipKaydi.sunucuAcar(kart) {
                // P02/P03/P05: turu sunucu açar (kartın `sunucuAcar`ı); ekran görünür + öndeyken 15 sn.
                bekle = 15
            } else {
                return
            }
            try? await Task.sleep(for: .seconds(bekle))
            if Task.isCancelled { return }
            // Hata DURDURUR (sel yok): öne geliş ya da yeni sefer yeniden başlatır.
            guard await durum.tazele() else { return }
        }
    }
}

/// Tazeleme görevinin kimliği: sefer değişince ya da öne gelişte yeniden kurulur.
private struct RitimAnahtari: Equatable {
    let sefer: String?
    let sayac: Int
    let etkin: Bool
}

/// Oynatıcının canlı başlığı (R3 I1 · Brif 543): `SKCanliRozeti` + `SKSanalDolarRozeti`. Girdisi iki değer; `Equatable`
/// olduğu için oynatıcının gövdesi her değerlendirildiğinde değil, yalnız bu ikisi değişince yeniden kurulur (P02 perf).
struct SKOynaticiCanliBasligi: View, Equatable {
    let sembol: String
    /// Kalıbın kendi canlı hâli (`SKKalipCanliDurumu`); `nil` = beslemenin hâli.
    let kalipCanli: SKBeslemeDurumu?

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: sembol) { d, _, _ in
            HStack(spacing: normalizeWidth(6)) {
                SKCanliRozeti(durum: kalipCanli ?? d, nabiz: true, nabizAnahtari: "train.oynatici.nabiz", periyot: SKCanliRozeti.trainNabizPeriyodu)
                SKSanalDolarRozeti()
                Spacer(minLength: 0)
            }
        }
    }
}

/// #541 (ders kararı A, issue yorumu 7226038094): P01–P18 ortak ders kartındaki «nasıl çalışır» listesi KATLI gelir.
/// Başlık her zaman görünür («HOW IT WORKS / NASIL ÇALIŞIR» = `sk.bilgi.nasil`, onaylı ad), dokununca açılır; satırlar
/// aynen durur (silinmez, kısaltılmaz; #443: cümle sarar, küçülmez). Hareket `RDLMotion.akici(.panel)` (oynatıcıda çıplak withAnimation yok, #554 K) + haptik emsali: defterin «MORE ›» tuşu.
private struct SKDersNasilBolumu: View {
    let satirlar: [String]
    @Binding var acik: Bool

    var body: some View {
        if !satirlar.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Button {
                    hapticFeedback()
                    RDLMotion.akici(RDLMotion.panel) { acik.toggle() }
                } label: {
                    HStack(spacing: normalizeWidth(8)) {
                        Text(AppLocale.t("sk.bilgi.nasil", value: "HOW IT WORKS"))
                            .rdlYazi(.dugme)
                            .skSatirSarar()
                        Spacer(minLength: 0)
                        Text(verbatim: "›")
                            .rdlYazi(.dugme)
                            .skTekSatir()
                            .rotationEffect(.degrees(acik ? 90 : 0))
                    }
                    .foregroundStyle(Color.rdlVurgu)
                    .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(.isButton)
                .accessibilityValue(acik ? AppLocale.t("sk.train.nasil.a11y.acik", value: "Expanded")
                                         : AppLocale.t("sk.train.nasil.a11y.kapali", value: "Collapsed"))
                if acik {
                    ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                        Text(verbatim: "› " + satir)
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSoluk)
                            .skSatirSarar()
                    }
                }
            }
        }
    }
}
