//
//  SKCoinsGovdesi.swift
//  CryptoHighway · Satoshi's Keyboard · Item Terminal › COINS gövdesi (E-3/COINS)
//
//  ═══ NE (mimari notu §2.3, plan §0.4 h.31) ════════════════════════════════
//  Her coin eşyası bir satır kartı: sembol · ad · canlı $ (Binance akışı,
//  `SKTerminalBeslemeOkuyucu` — terminalle AYNI okuma ve AYNI üç hâl) ·
//  emir defteri (yalnız gerçek oyuncu emirleri; boşsa dürüst boş) · Kasa
//  tuşları (BUY / SELL, canlı fiyattan). Altta oyuncunun Kasa defteri.
//
//  ═══ ÇİZİLMEYENLER — VE NEDEN (ölçüldü 2026-10-01) ═══════════════════════
//  · ADET (dalga-9'da ÇİZİLDİ): elde satırı sunucunun E8 coin satırından
//    (`SKCoinServisi` başlığı); açık SELL emri rezervi varsa kullanılabilir
//    adet yanında. Okunamazsa "—"; tarihçeden türetilmez.
//  · BANT (h.31, kaynak izi BA57ZPK3): Server coin emrinde bant UYGULAMIYOR
//    (`coin-emri.ts`te yok, kaydın `kullanim` listesi boş). Uygulanmayan bir
//    kuralı ekrana yazmak gerçek olmayan bir söz olurdu; bant Server'da
//    doğunca bu satırın altına iz koduyla girer.
//  · ⓘ: COINS/Kasa için Server'da ⓘ sayfası yok (iki ev kuralı, plan §0.3);
//    sayfa doğunca `SKYuzeyKarti(bilgi:)` ile bağlanır, nesir yüzeye yazılmaz.
//
//  ═══ KASA'NIN ADI — KARAR 22 (d) ile, ders: ═══════════════════════════════
//  Ad yapılan işi doğrudan söyler: *"'they do the service I need' … that's
//  usually going to be covered by YOUR NAME"* — ders (tam yol, tek satır):
//  `/Users/Shared/Masters/strategic-marketing/Live-Captions&Screens/Strategic Marketing/2 - Full Marketing Project Walkthroughs (2026)/Full Marketing Project Walkthroughs (2026)/Full Marketing Project Walkthroughs (2026)/FULL GMB + SEO PROJECT WALKTHROUGH (2026)/02-ALTYAZI.md`
//  satır 446–453.
//  Kasanın işi: coin'i CANLI FİYATTAN alıp satmak ⇒ EN "LIVE PRICE DESK",
//  TR "CANLI FİYAT MASASI". Kasa oyuncu gibi görünmez, adıyla durur (KARAR 27
//  (a) dayanağı, sahte etkinlik dersi). Server'ın `counterparty: "Vault"`
//  alanı ekrana basılmaz; ad tek yerde: `coin.kasa.ad`.
//

import SwiftUI

/// Kasa sayfasının hedefi (coin + yön).
struct SKKasaHedefi: Identifiable, Equatable {
    let sembol: String
    let yon: SKKasaYonu
    var id: String { sembol + yon.rawValue }
}

struct SKCoinsGovdesi: View {
    private let servis = SKCoinServisi.ortak
    @State private var kasaHedefi: SKKasaHedefi?
    /// Uygulama önde mi. `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep
    /// `.background` döner (Blok 527 ölçümü) → `willResign`/`didBecomeActive` bildirimi.
    @State private var onde = UIApplication.shared.applicationState == .active
    /// Defter tazeleme aralığı (sn). Blok 529-d1: 10 → 30.
    static let aralik: Double = 30

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            icerik
            if servis.hal == .hazir && !servis.ciftler.isEmpty {
                SKKasaDefteriKarti(servis: servis)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
        // Defter tazelemesi yalnız ekran öndeyken (pazar tazeleme kuralı,
        // `TerminalCaravanView.tazelemeIzni` emsali); çift başına 30 sn
        // (Blok 529-d1 ölçümü: 10 sn'de 5 çift = 30 istek/dk → ≈ 10/dk).
        // Hiçbir defter gelmezse ya da 429'da `IstekGeriCekilme` (taban 30 sn
        // korunur); bir defter gelince 30 sn'ye döner.
        // İptal edilen yükleme (onde çevrildi) hâl yazmaz; liste hâlâ hazır
        // değilse döngü defter yerine listeyi yeniden ister — kart OFFLINE'a
        // çivilenmez.
        .task(id: onde) {
            while servis.yukleniyor, !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
            }
            if servis.hal != .hazir { await servis.yukle() }
            kareArgumaniyla()
            var deneme = 0
            var sinirli = false
            while !Task.isCancelled, onde {
                let bekle = deneme == 0 ? Self.aralik : max(Self.aralik, IstekGeriCekilme.gecikme(
                    deneme: deneme, sinirli: sinirli, rastgele: Double.random(in: 0...1)))
                try? await Task.sleep(for: .seconds(bekle))
                guard !Task.isCancelled, onde else { break }
                if servis.hal != .hazir {
                    await servis.yukle()
                    if servis.hal == .hazir { deneme = 0; sinirli = false }
                    else if servis.hesap { return }
                    else { deneme += 1; sinirli = false }
                    continue
                }
                switch await servis.defterleriTazele() {
                case .dolu: deneme = 0; sinirli = false
                case .kalici: return
                case .sinirli: deneme += 1; sinirli = true
                case .bos, .hata: deneme += 1; sinirli = false
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .sheet(item: $kasaHedefi) { hedef in
            SKKasaSayfasi(hedef: hedef)
        }
    }

    /// KARE ARGÜMANI — `-sk_kasa SOL:BUY` (DEBUG): yüklemeden sonra o coinin
    /// Kasa sayfasını açar. Takas ETMEZ (onay yine oyuncunun dokunuşudur).
    /// ⚠ RELEASE'te bu kod DERLENMEZ.
    private func kareArgumaniyla() {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard kasaHedefi == nil, let ix = a.firstIndex(of: "-sk_kasa"), ix + 1 < a.count else { return }
        let p = a[ix + 1].split(separator: ":").map(String.init)
        guard p.count == 2, let yon = SKKasaYonu(rawValue: p[1]), servis.cift(p[0]) != nil else { return }
        kasaHedefi = SKKasaHedefi(sembol: p[0], yon: yon)
        #endif
    }

    @ViewBuilder
    private var icerik: some View {
        switch servis.hal {
        case .bilinmiyor:
            SKYuzeyDurumu(metin: SKCoinMetin.t("coin.yukleniyor"))
                .frame(maxWidth: .infinity, alignment: .leading)
        case .offline:
            if servis.hesap {
                // Sunucu/yerel oturum hesap istedi: OFFLINE rozeti yalan olur (KARAR 93).
                SKYuzeyKarti(baslik: "COINS", dilAnahtari: "sk.terminal.pil.coins") {
                    SKYuzeyDurumu(metin: SKM3KokDurumu.hesap.metin)
                }
            } else {
                SKYuzeyKarti(baslik: "COINS", dilAnahtari: "sk.terminal.pil.coins",
                             rozet: SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlAmber)) {
                    SKYuzeyDurumu(metin: SKCoinMetin.t("coin.cevrimdisi"))
                }
            }
        case .hazir:
            if servis.ciftler.isEmpty {
                SKYuzeyKarti(baslik: "COINS", dilAnahtari: "sk.terminal.pil.coins") {
                    SKYuzeyDurumu(metin: "No coin markets yet.", dilAnahtari: "sk.terminal.coins.bos")
                }
            } else {
                ForEach(servis.ciftler) { cift in
                    if let sembol = cift.coinSymbol {
                        SKCoinSatiri(cift: cift, sembol: sembol,
                                     defter: servis.defterler[sembol],
                                     elde: servis.eldeler[sembol],
                                     kasa: servis.kasa) { yon in
                            kasaHedefi = SKKasaHedefi(sembol: sembol, yon: yon)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Coin satırı

struct SKCoinSatiri: View {
    let cift: SKCoinCifti
    let sembol: String
    let defter: SKCoinDefteri?
    let elde: SKCoinEldeki?
    let kasa: SKKasaErisimi
    let kasaAc: (SKKasaYonu) -> Void

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: sembol) { durum, tik, yasMs in
            SKYuzeyKarti(yogun: true) {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    baslik(durum: durum)
                    fiyatSatiri(durum: durum, fiyat: tik?.price, yasMs: yasMs)
                    eldeSatiri
                    defterSatiri
                    kasaSatiri(canli: durum == .canli)
                }
            }
        }
    }

    private func baslik(durum: SKBeslemeDurumu) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: sembol)
                .rdlYazi(.kartBasligi)
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            Text(verbatim: SKCoinKumesi.adlar[sembol] ?? cift.baseItemName.buyukHarf(.kod))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            SKCanliRozeti(durum: durum)
        }
    }

    /// Canlı $ — OFFLINE'da son görülen fiyat SOLUK durur ("son görülen · N s",
    /// terminal kartıyla aynı yasa §4.5); tik hiç gelmediyse "—".
    private func fiyatSatiri(durum: SKBeslemeDurumu, fiyat: Double?, yasMs: Int?) -> some View {
        let sonGorulen = (durum == .cevrimdisi || durum == .sonIslem) && fiyat != nil && yasMs != nil
        return HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(verbatim: (durum == .canli || sonGorulen) ? SKSanalDolar.fiyat(fiyat ?? .nan, dil: AppLocale.paraDili) : "—")
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(durum == .canli ? Color.rdlVeri : Color.rdlSoluk)
                .skTekSatir()
            if sonGorulen {
                Text(AppLocale.t("sk.terminal.sonGorulenKisa", (yasMs ?? 0) / 1000))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .monospacedDigit()
                    .skTekSatir()
            }
            Spacer(minLength: 0)
            SKSanalDolarRozeti()
        }
    }

    /// Elde — sunucunun E8 coin satırı (KARAR 52 (i) dize sayı: yalnız ayraç
    /// dile göre). Açık SELL emri rezervi varsa kullanılabilir adet yanında.
    private var eldeSatiri: some View {
        let dil = AppLocale.paraDili
        let adet = elde.flatMap { SKCoinPara.e8Adedi($0.adetE8) }
        let serbest = elde.flatMap { SKCoinPara.e8Adedi($0.kullanilabilirE8) }
        return HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
            Text(SKCoinMetin.t("coin.elde"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: adet.map { SKCoinPara.adetMetni($0, dil: dil) + " " + sembol } ?? "—")
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(adet == nil ? Color.rdlSoluk : Color.rdlMetin)
                .skTekSatir()
            if let adet, let serbest, serbest < adet {
                Text(SKCoinMetin.t("coin.elde.kullanilabilir", SKCoinPara.adetMetni(serbest, dil: dil)))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

    /// Emir defteri — yalnız oyuncu emirleri. Kasa burada YOK (defter dışı).
    @ViewBuilder
    private var defterSatiri: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(SKCoinMetin.t("coin.defter"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: 0)
            if let defter {
                if defter.bos {
                    Text(SKCoinMetin.t("coin.defter.bos"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                } else {
                    defterOzeti(defter)
                }
            } else {
                Text(verbatim: "—")
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
            }
        }
    }

    private func defterOzeti(_ d: SKCoinDefteri) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            if let bid = d.bestBid.flatMap({ SKCoinPara.fiyatMetni(p1xMetni: $0, dil: AppLocale.paraDili) }) {
                Text(SKCoinMetin.t("coin.defter.alis", bid))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlKazanc)
                    .skTekSatir()
            }
            if let ask = d.bestAsk.flatMap({ SKCoinPara.fiyatMetni(p1xMetni: $0, dil: AppLocale.paraDili) }) {
                Text(SKCoinMetin.t("coin.defter.satis", ask))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlZarar)
                    .skTekSatir()
            }
            Text(SKCoinMetin.t("coin.defter.emir", d.emirSayisi))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    /// Kasa tuşları — canlı tik yoksa kapalı (sunucu da 409 `PRICE_OFFLINE`
    /// der; tuş önden dürüst). Kasa bu hesaba kapalıysa tek satır.
    @ViewBuilder
    private func kasaSatiri(canli: Bool) -> some View {
        switch kasa {
        case .kapali:
            SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.kapali"))
        case .hesap:
            SKYuzeyDurumu(metin: SKM3KokDurumu.hesap.metin)
        case .offline:
            SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.cevrimdisi"))
        case .bilinmiyor, .acik:
            HStack(spacing: normalizeWidth(8)) {
                ForEach(SKKasaYonu.allCases) { yon in
                    SKAksiyonTusu(
                        etiket: SKCoinMetin.t(yon == .alis ? "coin.kasa.al" : "coin.kasa.sat"),
                        altYazi: SKCoinMetin.t("coin.kasa.canliFiyattan"),
                        renk: yon == .alis ? .rdlKazanc : .rdlZarar,
                        bicim: .tus(golge: 4),
                        boy: .esnek(asgariYukseklik: 52),
                        acik: canli && kasa == .acik,
                        basildi: { kasaAc(yon) }
                    )
                }
            }
        }
    }
}

// MARK: - Kasa defteri (oyuncunun kendi işlemleri)

struct SKKasaDefteriKarti: View {
    let servis: SKCoinServisi

    var body: some View {
        SKYuzeyKarti(baslik: SKCoinMetin.t("coin.kasa.defter.baslik")) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                switch servis.kasa {
                case .kapali:
                    SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.kapali"))
                case .hesap:
                    SKYuzeyDurumu(metin: SKM3KokDurumu.hesap.metin)
                case .offline, .bilinmiyor:
                    SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.cevrimdisi"))
                case .acik:
                    if servis.tarihce.isEmpty {
                        SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.defter.bos"))
                    } else {
                        ForEach(servis.tarihce) { SKKasaSatiri(islem: $0) }
                        if servis.tarihceSonraki != nil {
                            Button {
                                hapticFeedback(style: .light)
                                Task { await servis.tarihceDevami() }
                            } label: {
                                Text(SKCoinMetin.t("coin.kasa.defter.devam"))
                                    .rdlYazi(.satirMetni)
                                    .foregroundStyle(Color.rdlVurgu)
                                    .frame(minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

/// Tek Kasa satırı: yön · adet · fiyat · net (ücret ayrı). Sayılar sunucunun.
struct SKKasaSatiri: View {
    let islem: SKKasaIslemi

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(SKCoinMetin.t(islem.alis ? "coin.kasa.satir.alis" : "coin.kasa.satir.satis",
                               islem.quantity, islem.coinSymbol))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(islem.alis ? Color.rdlKazanc : Color.rdlZarar)
                .skTekSatir()
            if let fiyat = SKCoinPara.fiyatMetni(p1xMetni: islem.priceP1x, dil: AppLocale.paraDili) {
                Text(SKCoinMetin.t("coin.kasa.satir.fiyat", fiyat))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            Spacer(minLength: 0)
            if let net = SKCoinPara.dolarMetni(p1xMetni: islem.netP1x, dil: AppLocale.paraDili) {
                Text(verbatim: (islem.alis ? "-" : "+") + net)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
            }
        }
        .accessibilityElement(children: .combine)
    }
}
