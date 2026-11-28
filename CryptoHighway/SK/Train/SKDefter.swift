//
//  SKDefter.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · defter: turlar + dolumlar + funding (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Seferin akan defteri (KARAR 2: defter = turların listesi), en yeni tur
//  üstte. Her tur bir satır: `TUR n` · sembol · aralık · durum · net. Altında
//  satırın kanıtı: dolumlar (yön · fiyat · adet · ücret, `kaynak` sunucunun
//  söylediği) ve P08 perp turunda funding satırları.
//
//  ═══ FUNDING SATIRI (KARAR 41 · plan E3g) ═════════════════════════════════
//  Funding bir DOLUM DEĞİLDİR ve ücret DEĞİLDİR: ayrı satır türü, kendi
//  sözüyle. Kaynak `sonuc.funding.satirlar[{anMs, oran, tutarP1x, …}]`;
//  tutar ve işaret sunucudan (istemci oran × nominal HESAPLAMAZ).
//  Sözü: `sk.train.etiket.funding` (Server `train` grubu, ayna) — EN
//    FUNDING · TR FONLAMA (KARAR 49); TEK yer `SKFundingSatiri.etiket`
//    (defter satırı ve karne aynı sözü okur).
//
//  ═══ SAF SUNUM (Blok 534-d6 S) ════════════════════════════════════════════
//  Tur başlığı (rozet dahil), P01 · P05 · P02 defter satırları, kaçırma ve neden satırları
//  `SKDefterSunum.tur` (Foundation, SwiftUI'siz) üretir: metin · rol · dal orada. Bu dosyadaki
//  View'lar yalnız `[SKDefterSatiri]` çizer; rol → renk tek tablo (`SKDefterRol.renk`, `SKTrainRolGorunumu.swift`). Kapı
//  `sk_train_guard` K: `sonuc`/model okuyan tek yer `SKDefterTurGirdisi(tur)` + P08 funding
//  (`fundingSatirlari`) + dolum satırı (`SKTrainDolumDTO`). Davranış `sk_defter_sunum_534_guard`
//  (swiftc, Server biçimli fikstür, EN + TR) ile kanıtlanır.
//
//  ═══ PERF · YERLEŞİM (Blok 538) ═══════════════════════════════════════════
//  Satırlar düz `VStack`; gölge yok; saat yok (geri sayım
//  `SKTurDurumu`nda). `LazyVStack` KART İÇİNDE KULLANILMAZ: kaydırmanın doğrudan içeriği değilken
//  yüksekliği çizilmemiş satırlardan TAHMİN edilir; dolumlu turlar (3 satır) tek satırlı turlardan
//  uzun olduğundan kart zemini kısa kalıyor, içerik iki yana taşıyordu (EN P03 10-30: «LEDGER»
//  üst kenara biniyor, «ROUND 1 … BUY» alt kenarda kesik). Nöbet `sk_defter_kirpma_538_guard`.
//
//  ═══ SAYFA (#547) ══════════════════════════════════════════════════════════
//  «Onlarca değil» varsayımı tutmadı: P05 seferi 139 tura vardı (kaçırılan turlar da satır), defter
//  hepsini ilk açılışta kuruyordu → tek erişilebilirlik ağacı okuması ≈ 0,9–1,1 sn ana thread
//  (#365 ölçümü + #547 Time Profiler). Defter en yeni `SKDefterSunum.sayfaBoyu` turla açılır; «MORE ›»
//  bir sayfa daha ekler (hiçbir tur düşmez). Nöbet `x547_defter_sayfa_guard`.
//
//  ═══ ARALIK (#539) ═════════════════════════════════════════════════════════
//  Tur etiketinin aralığı oynatıcı şeridiyle aynı: `grafikAraligi` (`SKTrainGrafikSunum.seritAraligi`).
//

import SwiftUI

struct SKDefter: View {
    let turlar: [SKTrainTurDTO]
    /// P05 `time` nedeninin süresi — ders sabiti `ROUND_MS` (ms); biçim pilot `mmss(ROUND_MS)` (P05-T030:625) saf katmanda.
    /// Sabit yoksa `nil` → «time» nedeni çizilmez (uydurma süre yok).
    var turSuresiMs: Double? = nil
    /// P05 kaçırılan tur `expired` nedeninin süresi — ders sabiti `FLAG_MS` (ms, pilot `mmss(FLAG_MS)`); yoksa çizilmez.
    var kararSuresiMs: Double? = nil
    /// #539: turun etiketindeki aralık = oynatıcı şeridinin aralığı (`SKTrainGrafikSunum.seritAraligi`; P04 IV 5m · P05 IV
    /// 15m). Şerit ile defter aynı rolü (turun `sembol · aralık` etiketi) aynı kaynaktan yazar; `nil` → turun aralığı.
    var grafikAraligi: String? = nil
    /// #546: başlığı `turSirasi` ile çizen kalıplarda (`SKDersOynatici`) defter başlıkla aynı sayacı yazar + kaçırılan-geçerli gruplanır.
    var sayacli: Bool = false

    /// #547: kaç sayfa açık (her sayfa `SKDefterSunum.sayfaBoyu` tur). Açılışta 1; «MORE ›» bir sayfa ekler.
    @State private var acikSayfa = 1

    var body: some View {
        SKYuzeyKarti(baslik: "LEDGER", dilAnahtari: "sk.train.etiket.defter", bilgi: "train.lesson") {
            if turlar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                let sirali = turlar.sorted { $0.sira > $1.sira }
                // #546: başlıkla aynı sayaç + ardışık «kaçırıldı · geçerli» turlar TEK grup satırı (sayfa birimi öğedir).
                let ogeler = SKDefterSunum.ogeler(sirali.map { SKDefterTurGirdisi($0) }, sayacli: sayacli)
                let gorunen = Array(ogeler.prefix(SKDefterSunum.gorunenTurSayisi(toplam: ogeler.count, acikSayfa: acikSayfa)))
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(Array(gorunen.enumerated()), id: \.offset) { yer, oge in
                        switch oge {
                        case .tur(let i, let numara):
                            SKDefterTuru(tur: sirali[i], turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi,
                                         numara: numara)
                        case .kacirilan(let indeksler):
                            SKDefterKacirilanGrup(turlar: indeksler.map { sirali[$0] }, turSuresiMs: turSuresiMs,
                                                  kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi)
                        }
                        if yer < ogeler.count - 1 {
                            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        }
                    }
                    if gorunen.count < ogeler.count {
                        SKDefterDahaTusu { acikSayfa += 1 }
                    }
                }
            }
        }
    }
}

/// #547: defterin «MORE ›» tuşu — Activity sade görünümünün «MORE ›» tuşuyla aynı rol, aynı söz ve aynı görünüm
/// (`activity.sade.more` · `.dugme` · `rdlVurgu` · dokunma tabanı · haptik + panel hareketi). Bir sayfa (`SKDefterSunum.sayfaBoyu`) daha açar; hiçbir
/// tur düşmez (eksiltme yok), yalnız ilk açılışta çizilmez.
private struct SKDefterDahaTusu: View {
    let ac: () -> Void

    var body: some View {
        Button {
            hapticFeedback()
            withAnimation(RDLMotion.honest(RDLMotion.panel)) { ac() }
        } label: {
            HStack {
                // Defter AX1 sözleşmesi (#453 · `x443_ax1_train_guard` D1): küçültme yok, sarar.
                Text(AppLocale.t("activity.sade.more", value: "MORE"))
                    .rdlYazi(.dugme)
                    .skSatirSarar()
                Text(verbatim: "›")
                    .rdlYazi(.dugme)
                    .skSatirSarar()
            }
            .foregroundStyle(Color.rdlVurgu)
            .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// #546: ardışık «kaçırıldı · geçerli» turların tek satırı — EN «134 missed · valid» · TR «134 kaçırıldı · geçerli». Dokununca
/// açılır: üstte açıklama başlığı («Missed while away or offline — not counted as errors»), altında her tur kendi satırıyla
/// (hiçbir kayıt silinmez; sayfa #547 gibi onar onar). Kaçırıldı · hata bu gruba GİRMEZ.
private struct SKDefterKacirilanGrup: View {
    let turlar: [SKTrainTurDTO]
    let turSuresiMs: Double?
    let kararSuresiMs: Double?
    let grafikAraligi: String?

    @State private var acik = false
    @State private var acikSayfa = 1

    var body: some View {
        let metin = SKDefterSunum.kacirilanGrupMetni(adet: turlar.count, sozluk: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Button {
                hapticFeedback()
                withAnimation(RDLMotion.honest(RDLMotion.panel)) { acik.toggle() }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(verbatim: metin)
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .skSatirSarar()
                    Spacer(minLength: 0)
                    Text(verbatim: acik ? "⌃" : "⌄")
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                }
                .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(acik ? AppLocale.t("sk.train.nasil.a11y.acik", value: "Expanded") : AppLocale.t("sk.train.nasil.a11y.kapali", value: "Collapsed"))
            if acik {
                Text(verbatim: AppLocale.t("sk.train.defter.kacirilanGrupBaslik", value: "Missed while away or offline — not counted as errors"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
                let gorunen = Array(turlar.prefix(SKDefterSunum.gorunenTurSayisi(toplam: turlar.count, acikSayfa: acikSayfa)))
                ForEach(gorunen) { tur in
                    SKDefterTuru(tur: tur, turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi)
                }
                if gorunen.count < turlar.count {
                    SKDefterDahaTusu { acikSayfa += 1 }
                }
            }
        }
    }
}

/// Uygulamanın sözlüğü — `AppLocale` + `.buyukHarf(.dil)` (saf katman `SKDefterSozlugu`yu parametre alır; Blok 534-d6 S).
extension SKDefterSozlugu {
    static var uygulama: SKDefterSozlugu {
        SKDefterSozlugu(dil: AppLocale.paraDili,
                        t: { AppLocale.t($0, value: $1) },
                        cogul: { AppLocale.plural($0, $1, $2) },
                        buyukHarf: { $0.buyukHarf(.dil) })
    }
}

extension SKDefterTurGirdisi {
    /// `SKTrainTurDTO`nun sunuma giren alanları — tek okuma yeri (kapı K: `sonuc`/model okuyan View yok).
    /// #539: `grafikAraligi` (oynatıcı şeridinin aralığı) varsa turun etiketi onu yazar; şeritle aynı ifade, aynı kaynak.
    /// #546: `numara` defterin yazdığı tur numarası (`SKDefterSunum.ogeler`); `nil` → grup içi satır, küresel `sira` yazılmaz.
    init(_ tur: SKTrainTurDTO, grafikAraligi: String? = nil, numara: Int? = nil) {
        self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,
                  netP1x: tur.netP1x, ucretP1x: tur.ucretP1x, karar: tur.karar, sonuc: tur.sonuc,
                  secimYazili: SKDefterSunum.secimYazili(tur.gorunurDurum), numara: numara, numaraGizli: numara == nil)
    }
}

/// Defterin bir turu: saf katmanın satırları (başlık · P01 · P05 · kaçırma · P02) + kanıt satırları (dolum · funding).
/// Blok 534-d6 S: metin, sayı, rol ve dal `SKDefterSunum.tur`dan gelir; burada yalnız çizim.
private struct SKDefterTuru: View {
    let tur: SKTrainTurDTO
    let turSuresiMs: Double?
    let kararSuresiMs: Double?
    let grafikAraligi: String?
    /// #546: başlıkla aynı sayaçtan numara; `nil` → grup içi satır (küresel `sira` yazılmaz).
    var numara: Int? = nil

    var body: some View {
        let satirlar = SKDefterSunum.tur(SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi, numara: numara), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs,
                                         sozluk: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                SKDefterSatirGorunumu(satir: satir)
            }
            ForEach(Array(tur.dolumlar.enumerated()), id: \.offset) { _, d in
                SKDolumSatiri(dolum: d)
            }
            ForEach(Array(fundingSatirlari.enumerated()), id: \.offset) { _, f in
                SKFundingSatiri(satir: f)
            }
        }
    }

    /// P08 funding satırları (KARAR 41) — `sonuc.funding.satirlar`; S kapsamı dışı (dolum gibi kanıt satırı), kapı K listesinde.
    private var fundingSatirlari: [[String: SKHamJSON]] {
        (tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\.nesneDegeri)
    }
}

// SK-DEFTER-SATIRI:BAS
/// #453 (TF 2017 son tarama 9, AX1 402 pt P15 «TUR 8 BTC · 1…», «-$1,…», EN «ROUND…»): defter satırı (P01–P18 tek
/// bileşen; tur başlığı · dolum · funding) tek satır sözleşmesindeydi (`skTekSatir`): AX1'de uzun rozetin («VOID · VERİ
/// YOK», «KAÇIRILDI · YOKTUN») yanında sol parçalar küçülüp «…» ile kesiliyordu. Şimdi `SKDefterIkiYan`: parçalar DOĞAL
/// eninde yan yana sığarsa tek satır; sığmazsa sol grup üstte, sağ grup altında sağa dayalı; bir grup kendi içinde de
/// sığmazsa parçaları alt alta (yazı sarar). Kesme / küçültme yok.
struct SKDefterIkiYan<Sol: View, Sag: View>: View {
    /// `sarar` = yığın dalı: yazı parçaları sarar (`skSatirSarar(dogalEn: !sarar)`; doğal en dalında tek satır doğal en).
    @ViewBuilder let sol: (_ sarar: Bool) -> Sol
    @ViewBuilder let sag: (_ sarar: Bool) -> Sag
    var bosluk: CGFloat = normalizeWidth(8)

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: bosluk) {
                sol(false)
                Spacer(minLength: 0)
                sag(false)
            }
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: bosluk) { sol(false) }
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) { sol(true) }
                }
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: bosluk) { sag(false) }
                    VStack(alignment: .trailing, spacing: normalizeHeight(2)) { sag(true) }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Bir satır: sol parçalar · esnek boşluk · sağ parçalar, ya da etiket/değer kotasyonu.
private struct SKDefterSatirGorunumu: View {
    let satir: SKDefterSatiri

    var body: some View {
        switch satir {
        case .sutunlar(let sol, let sag):
            SKDefterIkiYan(sol: { sarar in
                ForEach(Array(sol.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p, sarar: sarar) }
            }, sag: { sarar in
                ForEach(Array(sag.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p, sarar: sarar) }
            })
        case .kotasyon(let etiket, let deger, let rol):
            SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)
        }
    }
}

/// Tek parça: rozet (`SKRozet` çerçeve) ya da yazı (rolün yazı rolü + rengi; sayısal kasa). Doğal en dalında yazı
/// `fixedSize` (ölçek tabanına inmez), yığın dalında sarar.
private struct SKDefterParcaGorunumu: View {
    let parca: SKDefterParca
    var sarar = false

    var body: some View {
        if parca.bicim == .rozet {
            SKRozet(metin: parca.metin, renk: parca.rol.renk, bicim: .cerceve)
        } else {
            let yazi = Text(verbatim: parca.metin)
            (parca.sayisal ? yazi.monospacedDigit() : yazi)
                .rdlYazi(parca.rol.yaziRolu)
                .foregroundStyle(parca.rol.renk)
                .skSatirSarar(dogalEn: !sarar)
        }
    }
}
// SK-DEFTER-SATIRI:SON

/// Dolum: `BUY · $81,108.11 × 0.0123 · FEE · $0.10`.
private struct SKDolumSatiri: View {
    let dolum: SKTrainDolumDTO

    var body: some View {
        // #453: tur satırıyla aynı iki yan düzen (AX1'de sığmazsa ücret alt satıra; kesme / küçültme yok).
        SKDefterIkiYan(sol: { sarar in
            Text(verbatim: yon)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Self.yonRengi(dolum.yon))
                .skSatirSarar(dogalEn: !sarar)
            Text(verbatim: fiyat + " × " + adet)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skSatirSarar(dogalEn: !sarar)
        }, sag: { sarar in
            Text(verbatim: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@").replacingOccurrences(of: "%@", with: SKTrainPara.metin(dolum.ucretP1x)))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar(dogalEn: !sarar)
        }, bosluk: normalizeWidth(6))
    }

    /// I-P09c d1 (D2): yön üç hâl — tanınmayan yön karşı tarafa düşmez (soluk «—»).
    private var yon: String {
        switch dolum.yon {
        case .alis: return AppLocale.t("sk.m3.piyasa.emir.al", value: "BUY")
        case .satis: return AppLocale.t("sk.m3.piyasa.emir.sat", value: "SELL")
        case .bilinmeyen: return "—"
        }
    }

    static func yonRengi(_ y: SKTrainDolumYonu) -> Color {
        switch y {
        case .alis: return .rdlVeri
        case .satis: return .rdlZarar
        case .bilinmeyen: return .rdlSoluk
        }
    }

    /// Dec(36,6) dize → piyasa fiyatı biçimi (`fiyatBasamagi`); biçimsizse ham dize.
    private var fiyat: String {
        guard let p = Double(dolum.fiyat), p.isFinite else { return dolum.fiyat }
        return SKSanalDolar.fiyat(p, dil: AppLocale.paraDili)
    }

    private var adet: String { dolum.adetMetni }
}

extension SKTrainDolumDTO {
    /// Adet dizesi float'a uğramaz; yalnız ayraç dile göre (KARAR 52 i). Defter ve tur kartlarının BÜYÜKLÜK satırı
    /// aynı biçimi okur (Blok 534-f: tur kartı ham dizeyi basıyordu, TR «0.224915»).
    var adetMetni: String {
        guard let d = SKCoinPara.ondalik(adet) else { return adet }
        return SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)
    }
}

/// P08 funding satırı — ücret değil, dolum değil (KARAR 41).
struct SKFundingSatiri: View {
    /// KARAR 49: EN FUNDING · TR FONLAMA (Server `train.etiket.funding`).
    static var etiket: String { AppLocale.t("sk.train.etiket.funding", value: "FUNDING") }

    let satir: [String: SKHamJSON]

    var body: some View {
        // #453: tur satırıyla aynı iki yan düzen (AX1'de sığmazsa tutar alt satıra; kesme / küçültme yok).
        SKDefterIkiYan(sol: { sarar in
            Text(verbatim: Self.etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar(dogalEn: !sarar)
            if let an = anMetni {
                Text(verbatim: an)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar(dogalEn: !sarar)
            }
            if let oran = satir["oran"]?.sayi {
                Text(verbatim: SKSanalDolar.yuzde(oran * 100, dil: AppLocale.paraDili))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar(dogalEn: !sarar)
            }
        }, sag: { sarar in
            if let tutar = satir.p1x("tutarP1x") {
                Text(verbatim: SKTrainPara.pnl(tutar))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKTrainPara.renk(tutar))
                    .skSatirSarar(dogalEn: !sarar)
            }
        }, bosluk: normalizeWidth(6))
    }

    /// Funding anı (UTC saat:dakika) — sunucunun `anMs`i.
    private var anMetni: String? {
        guard let ms = satir["anMs"]?.sayi, ms.isFinite else { return nil }
        return SKM3Istemci.utc(Date(timeIntervalSince1970: ms / 1000)) + " UTC"
    }
}
