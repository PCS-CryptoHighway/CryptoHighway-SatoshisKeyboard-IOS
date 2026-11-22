//
//  SKYollar.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · PATHS + MASTERCLASS (TI-4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  İki çip, tek ekran (plan §4 K-6, notu D10): PATHS (`.yol(.trainYollar)`)
//  merdiveni ve MASTERCLASS (`.yol(.trainUstalik)`) aynı ekranın `ustalik`
//  çıpası. Kaynak tek uç: `GET /sk/train/yollar` → `SKTrainYollarDTO`.
//  M0 `train-paths` sırası: merdiven (sıra · ad · tek satır durum · çubuk ·
//  `biten/yayindaki`), altında ustalık bölümü.
//
//  ═══ KURALLAR ═════════════════════════════════════════════════════════════
//  · İstemci HESAP YAPMAZ (§3.11): kilit, koşul, `biten`, `yayindaki` ve
//    ustalığın açıklığı sunucudan; çubuk yalnız iki sunucu sayısının oranını
//    çizer. Koşul cümlesi sunucunun (dil `Accept-Language`, KARAR 61) — burada
//    yeniden yazılmaz, "LOCKED" yazılmaz.
//  · D10: `ustalik.yayindakiDers == 0` → ustalık bölümü ÇİZİLMEZ. Yalnız
//    MASTERCLASS çipiyle gelinmişse bölüm dürüst boş satırla çizilir (çipe
//    basan oyuncu boş ekrana düşmesin; söz yok, tarih yok, "coming soon" yok).
//  · Yayında dersi olmayan yol sunucudan gelmez (D10) → payda uydurulmaz.
//  · Rozet satırı yalnız `rozet` alanı gelirse (KARAR 35; ödül tablosu bugün
//    boş → alan `nil`, rozet çizilmez). Rozeti olan bir yol varsa kartın
//    sonunda PATH BADGE dipnotu (`sk.train.yol.rozet.dipnot`); yoksa dipnot yok.
//  · Öne gelişte yeniden sorulur (WS olayı yok, plan §0).
//

import SwiftUI

struct SKYollar: View {
    /// MASTERCLASS çıpası — ustalık bölümü.
    static let ustalikCipasi = "ustalik"
    let cipa: String?
    @State private var veri = SKTrainVeri(getir: { try await SKTrainServisi.ortak.yollar() },
                                          kayitVar: { !$0.yollar.isEmpty || $0.ustalik.yayindakiDers > 0 })
    @Environment(\.skKabukIcinde) private var kabukIcinde
    /// Öne gelişte yeniden sorulur, yalnız ekran görünürken (Blok 527 scenePhase
    /// ölçümü: `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep `.background`
    /// döner — öndeyken de; `.onChange` hiç tetiklenmedi). Bildirim okunur.
    @State private var gorunur = false

    init(cipa: String? = nil) {
        self.cipa = cipa
    }

    private var ustalikla: Bool { cipa == Self.ustalikCipasi }

    var body: some View {
        let ekran = ScrollViewReader { kaydirici in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    if let y = veri.deger, veri.durum == .acik || veri.durum == .bos {
                        merdiven(y.yollar)
                        if y.ustalik.yayindakiDers > 0 || ustalikla {
                            ustalik(y.ustalik).id(Self.ustalikCipasi)
                        }
                    } else {
                        durumKarti
                    }
                }
                .padding(normalize(12))
                .padding(.bottom, AltSeritAcikligi.pay)
            }
            .onChange(of: veri.deger?.ustalik) { _, u in
                guard ustalikla, u != nil else { return }
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { kaydirici.scrollTo(Self.ustalikCipasi, anchor: .top) }
            }
        }
        .skM3KokZemini()
        .task { await veri.yukle() }
        .refreshable { await veri.yukle() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur { Task { await veri.yukle() } }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            if gorunur { Task { await veri.yukle() } }
        }

        if kabukIcinde {
            ekran
        } else {
            ekran.pageTitle(ustalikla ? AppLocale.t("sk.cip.masterclass") : AppLocale.t("sk.cip.paths"))
        }
    }

    // ── Veri yokken: tek kart, tek satır gerçek durum ──────────────────────

    private var durumKarti: some View {
        Group {
            if ustalikla {
                SKYuzeyKarti(baslik: "MASTERCLASS", dilAnahtari: "sk.cip.masterclass", bilgi: "train.masterclass") {
                    SKYuzeyDurumu(metin: veri.durum.metin)
                }
            } else {
                SKYuzeyKarti(baslik: "PATHS", dilAnahtari: "sk.cip.paths", bilgi: "train.paths") {
                    SKYuzeyDurumu(metin: veri.durum.metin)
                }
            }
        }
    }

    // ── Merdiven ───────────────────────────────────────────────────────────

    private func merdiven(_ yollar: [SKTrainYolDTO]) -> some View {
        SKYuzeyKarti(baslik: "PATHS", dilAnahtari: "sk.train.bolum.yollar", bilgi: "train.paths") {
            if yollar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(yollar.enumerated()), id: \.element.id) { i, yol in
                        if i > 0 { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
                        SKYolSatiri(yol: yol)
                    }
                    if yollar.contains(where: { $0.rozet != nil }) {
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        rozetDipnotu
                    }
                }
            }
        }
    }

    /// Rozet nasıl kazanılır — yalnız bir yol `rozet` taşıyorsa çizilir.
    private var rozetDipnotu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKYuzeyEtiketi(metin: "PATH BADGE", dilAnahtari: "sk.train.yol.rozet")
            Text(AppLocale.t("sk.train.yol.rozet.dipnot"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, normalizeHeight(8))
        .accessibilityElement(children: .combine)
    }

    // ── Ustalık (MASTERCLASS) ──────────────────────────────────────────────

    private func ustalik(_ u: SKTrainUstalikDTO) -> some View {
        SKYuzeyKarti(baslik: "MASTERCLASS", dilAnahtari: "sk.train.bolum.ustalik", bilgi: "train.masterclass",
                     rozet: u.yayindakiDers > 0 ? SKRozet(metin: "\(u.yayindakiDers)", renk: .rdlAmber) : nil) {
            if u.yayindakiDers == 0 {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else if u.acik {
                SKYuzeyDurumu(metin: "OPEN", dilAnahtari: "sk.train.durum.acik", renk: .rdlAmber)
            } else if let kosul = u.kosul {
                SKYuzeyDurumu(metin: kosul, sarar: true)
            }
        }
    }
}

// MARK: - Merdiven satırı

/// M0 `train-paths` satırı: sıra · ad · durum (kilit koşulu sarılır, X313 G2) · çubuk · `biten/yayindaki`.
private struct SKYolSatiri: View {
    let yol: SKTrainYolDTO

    var body: some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            Text("\(yol.sira)")
                .rdlYazi(.kartBasligi)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(yol.kilitli ? Color.rdlSoluk : .rdlAmber)
                .frame(width: normalizeWidth(18), alignment: .leading)
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(verbatim: yol.ad)  // sunucunun adı (dil `Accept-Language`) — veri, çevrilecek nesir değil
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(yol.kilitli ? Color.rdlSoluk : .rdlMetin)
                    .skTekSatir()
                // X313 G2: kilitliyken sunucunun koşul cümlesi sarılır, «…» ile kesilmez (X261 K · Train kökü emsali).
                SKYuzeyDurumu(metin: durumMetni, renk: yol.kilitli ? .rdlSoluk : .rdlAmber, sarar: yol.kilitli)
                SKYolCubugu(biten: yol.biten, yayindaki: yol.yayindaki, kilitli: yol.kilitli)
            }
            Spacer(minLength: 0)
            if let rozet = yol.rozet {
                // Rozet yalnız ödül tablosu verirse gelir (KARAR 35); kazanılınca yanar.
                Image(systemName: rozet.kazanildi ? "rosette" : "seal")
                    .imageScale(.small)
                    .foregroundStyle(rozet.kazanildi ? Color.rdlAmber : .rdlSoluk)
                    .accessibilityLabel(AppLocale.t("sk.train.yol.rozet.a11y", rozet.kazanildi
                        ? AppLocale.t("sk.train.yol.rozet.kazanildi") : AppLocale.t("sk.train.yol.rozet.bekliyor")))
            }
            Text("\(yol.biten)/\(yol.yayindaki)")
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
        .padding(.vertical, normalizeHeight(8))
        .accessibilityElement(children: .combine)
    }

    /// Kilitliyse sunucunun koşul cümlesi; açıksa bitti/açık (sunucu sayılarından).
    private var durumMetni: String {
        if yol.kilitli { return yol.kosul ?? SKM3KokDurumu.bos.metin }
        if yol.yayindaki > 0, yol.biten >= yol.yayindaki {
            return AppLocale.t("sk.train.durum.bitti", value: "DONE")
        }
        return AppLocale.t("sk.train.durum.acik", value: "OPEN")
    }
}

/// İnce ilerleme çubuğu — iki sunucu sayısının oranı (M0 `bar`). Geometri
/// okunmaz: dolgu `scaleEffect` ile ölçeklenir (liste içinde ucuz).
/// KARAR 164 (c): kilitli yolda çubuk GERÇEK sayıyı gösterir (biten ders gizlenmez),
/// dolgu satırın kilit rengine (sıra + ad ile aynı `rdlSoluk`) iner; açık yolda amber.
/// Kilidi istemci hesaplamaz: yalnız sunucunun `kilitli` alanı çizilir (KARAR 164 (d)).
private struct SKYolCubugu: View {
    let biten: Int
    let yayindaki: Int
    let kilitli: Bool

    var body: some View {
        let oran = yayindaki > 0 ? min(1, Double(biten) / Double(yayindaki)) : 0
        // İz = girdi zemini (M0 `bg-panel-2` = `--in`; B29 · X289), çizgi değil.
        Capsule()
            .fill(Color.rdlGirdi)
            .overlay {
                Capsule()
                    .fill(kilitli ? Color.rdlSoluk : .rdlAmber)
                    .scaleEffect(x: oran, y: 1, anchor: .leading)
            }
            .frame(height: normalize(3))
            .clipShape(Capsule())
            .accessibilityHidden(true)
    }
}

// MARK: - Veri

/// Bir Train ucunun verisi + gerçek durumu (`SKTrainYoklamasi`nın veri tutan
/// ikizi: aynı sınıflama — istek atılamazsa `.offline`, kodsuz 404 `.kapali`,
/// kayıt yok `.bos`, kayıt var `.acik`). Açılışta ve öne gelişte sorulur;
/// döngü yok. Hata yutulmaz: her düşüş tipli bir hâle iner.
@MainActor
@Observable
final class SKTrainVeri<Deger> {
    private(set) var deger: Deger?
    private(set) var durum: SKM3KokDurumu = .soruluyor
    @ObservationIgnored private let getir: @MainActor () async throws -> Deger
    @ObservationIgnored private let kayitVar: (Deger) -> Bool

    init(getir: @escaping @MainActor () async throws -> Deger, kayitVar: @escaping (Deger) -> Bool) {
        self.getir = getir
        self.kayitVar = kayitVar
    }

    func yukle() async {
        guard SKTrainServisi.istenebilir else {
            deger = nil
            durum = SKM3Istemci.oturumsuz ? .hesap : .offline
            return
        }
        // Y5: ilk cevap bağlanma sınırında gelmezse OFFLINE (`SKTrainBaglanmaSiniri`) — kart BAĞLANIYOR'da asılı kalmaz.
        // İptalde sınır SÜRER (görünüm dönmezse); cevap hâli yazınca iptal edilir.
        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.durum == .soruluyor }, { [weak self] in self?.durum = .offline })
        let s = await sonuc()
        // X133: iptal edilen görev bir düşüş değil — değere ve hâle dokunmaz (`SKDersListesi` emsali).
        if Task.isCancelled { return }
        switch s {
        case .geldi(let d, let h):
            deger = d
            durum = h
        case .dustu(let h):
            deger = nil
            durum = h
        }
        if durum != .soruluyor { sinir.cancel() }
    }

    private enum Sonuc {
        case geldi(Deger, SKM3KokDurumu)
        case dustu(SKM3KokDurumu)
    }

    private func sonuc() async -> Sonuc {
        do {
            let d = try await getir()
            return .geldi(d, kayitVar(d) ? .acik : .bos)
        } catch {
            return .dustu(.init(trainHatasi: error))
        }
    }
}
