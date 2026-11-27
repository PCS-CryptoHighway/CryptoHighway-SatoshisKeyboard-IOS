//
//  SKTurDurumu.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · oynatıcının durum şeridi (TI-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oynatıcının (`SKDersOynatici`) en üst şeridi: tur sayacı · turun durumu ·
//  sıradaki tura geri sayım · TEK satır sebep (sefer/okuma düşüşü · VOID;
//  karar tuşunun cevabı kalıbın kartında — Blok 535-a rol 5, çift satır yok).
//  Hata ekranı yok (Server `TRAIN_HATA_HTTP`): her düşüş tek bir satır.
//
//  ═══ KURALLAR ═════════════════════════════════════════════════════════════
//  · Durum sözleri `sk.train.durum.*` (ayna; elle yazılmaz). KAPANDI'nın
//    sözü BİTTİ/DONE'dur (katalogda ayrı "closed" yok — aynı rolde ikinci söz
//    doğmaz).
//  · Geri sayım `SKSayacTakvimi(.countdown)` (`CountdownCadence`: sona
//    yaklaştıkça saniyelik) YALNIZ bu satırda; şerit
//    görünmüyorsa saat de yok (120 Hz bütçesi, plan §3.3).
//  · Saat = OYUN SAATİ (#434) · DUVAR ANI (#500, #436 yol 1): `SKTrainZaman`
//    `SKOyunSaati.ortak.trainSaat`i okur — `GET /sk/time` ile hizalanan TEK
//    örneğin (`SKIlerlemeServisi` · sunum paneli `hizala()` çağırır) Train
//    saati: sunucunun duvar anı `epochMs − saatOfsetMs` (alan yoksa 0, eski
//    sunucu). Server Train'i duvar saatinde tutar (karar penceresi borsa
//    tik/mum zamanından doğar); sunum ofseti ≠ 0 iken ofsetli `epochMs`
//    okumak kartı ofset kadar erken/geç kapatırdı. Train dışı yüzeyler (seri ·
//    gün · kesim · arena) ofsetli `saat` ile kalır. Hizalanmadıysa fark `nil`
//    → cihaz saati (`SKOyunSaati.durum` söyler). Train'in bütün sayaçları (tur
//    başlığı · P03 / P16 / P18 kartları · #432 pencere kapısı) bu saatten:
//    sunucunun 409 kuralı (`şimdi ≥ sonKararMs`) sunucunun duvar saatiyle
//    karşılaştırılır, cihaz saati ileri/geri olsa da kapı sunucuyla aynı ms'de
//    kapanır. Geri sayım yine GÖSTERİMDİR: turu açan/kapatan sunucudur (KARAR 5).
//  · Mum aralığı etiketi KARAR 58 (d): TR `15DK · 1SA · 1GÜN`, EN `15M · 1H ·
//    1D` (Server `KLINE_ARALIK_MS`: s · m · h · d; çip emsali `sk.m3.piyasa.grafik.5dk` "5M"/"5DK"); tek harf "s" yok.
//

import SwiftUI

// MARK: - Sözlük (durum · aralık · saat)

extension SKTrainTurDurumu {
    /// Turun tek sözü — (anahtar, EN varsayılanı).
    var metinAnahtari: (String, String) {
        switch self {
        case .bekliyor:         return ("sk.train.durum.bekliyor", "WAITING")
        case .acik:             return ("sk.train.durum.acik", "OPEN")
        case .kapandi:          return ("sk.train.durum.bitti", "DONE")
        case .kacirildiGecerli: return ("sk.train.durum.kacirildiGecerli", "MISSED · AWAY")
        case .kacirildiHata:    return ("sk.train.durum.kacirildiHata", "MISSED · ONLINE")
        case .void:             return ("sk.train.durum.void", "VOID · NO DATA")
        // I-P09c: anahtar Server'da doğar (`train:durum.suresiDoldu`, A4); aynada yoksa varsayılan «—» — söz uydurulmaz.
        case .suresiDoldu:      return ("sk.train.durum.suresiDoldu", "—")
        // Bu build'in tanımadığı Server durumu: anahtar yok, soluk «—».
        case .bilinmeyen:       return ("", "—")
        }
    }

    var metin: String { AppLocale.t(metinAnahtari.0, value: metinAnahtari.1) }

    /// Rozet rengi: açık tur vurgu, bekleyen amber; biten soluk. Kaçırma ve
    /// VOID oyuncu hatası DEĞİLDİR (KARAR 9b) → kırmızı değil, soluk.
    /// Blok 534-d7 N3: tablo TEK — saf `SKDefterSunum.durumRolu` (davranış nöbeti fikstürle bağlar) → rol rengi
    /// (`SKDefterRol.renk`, plan §0.3). İkinci kopya yok.
    var renk: Color { SKDefterSunum.durumRolu(self).renk }

    /// Tur bitti mi (buradan çıkış yok — Server `TERMINAL_TUR_DURUMLARI`).
    var bittiMi: Bool { self != .acik && self != .bekliyor }
}

extension SKTrainSeferDurumu {
    var metin: String {
        switch self {
        case .acik:  return AppLocale.t("sk.train.durum.acik", value: "OPEN")
        case .bitti: return AppLocale.t("sk.train.durum.bitti", value: "DONE")
        case .iflas: return AppLocale.t("sk.train.durum.iflas", value: "BUST")
        case .void:  return AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
        case .suresiDoldu: return AppLocale.t(SKTrainDurumSozu.suresiDoldu, value: "—")
        case .bilinmeyen: return "—"
        }
    }

    var renk: Color {
        switch self {
        case .acik: return .rdlVurgu
        case .iflas: return .rdlZarar
        case .bitti, .void, .suresiDoldu, .bilinmeyen: return .rdlSoluk
        }
    }
}

/// I-P09c · EXPIRE taslağı Z3: süresi dolan tur/seferin sözü EN «EXPIRED» · TR «SÜRESİ DOLDU» (m3 `piyasa.durum.expired`
/// ile aynı eşleme, KARAR 57). Anahtar Server `train:durum.suresiDoldu`da doğar ve aynayla gelir; o güne dek satır «—».
enum SKTrainDurumSozu {
    static let suresiDoldu = "sk.train.durum.suresiDoldu"

    /// I-P09c d2 (Onay 217): tanınmayan kalıpta START rolünün sözü — `train:kart.guncelle` EN «UPDATE THE APP TO PLAY THIS
    /// LESSON» · TR «BU DERS İÇİN UYGULAMAYI GÜNCELLE». Server'da doğar, aynayla gelir; aynada yokken soluk «—» (söz uydurulmaz).
    static let guncelleAnahtari = "sk.train.kart.guncelle"
    static var guncelle: String {
        let m = AppLocale.t(guncelleAnahtari, value: "")
        return m.isEmpty || m == guncelleAnahtari ? "—" : m
    }
}

/// Train'in zaman sözlüğü — tek yer.
enum SKTrainZaman {
    /// #434 · Oyun saati: `/sk/time` ile hizalanan tek örnek (`SKOyunSaati.ortak`). Çıplak `SKSaat()` YOK —
    /// ikinci, hiç hizalanmayan bir saat Train'i cihaz saatine düşürürdü (dosya başı).
    /// #500 · `trainSaat` = duvar anı (`epochMs − saatOfsetMs`); ofsetli `saat` Train'de okunmaz (#436 yol 1).
    @MainActor static var saat: SKSaat { SKOyunSaati.ortak.trainSaat }

    /// Şu an — Train saati (oyun saatinin duvar anı, #500) üzerinden (kaynak dışarıdan; saf çekirdek kuralı).
    @MainActor static func simdi(_ cihaz: Date) -> Date {
        let ms = saat.simdiEpochMs(cihazEpochMs: Int64(cihaz.timeIntervalSince1970 * 1000))
        return Date(timeIntervalSince1970: TimeInterval(ms) / 1000)
    }

    /// Sunucunun ISO anı → UTC gün + saat (`30 Oct, 00:00` · TR `30 Eki 00:00`); yalnız gösterim.
    /// Çözülemezse `nil` (uydurma saat yok).
    static func utcAn(_ iso: String?, dil: SKParaDili = AppLocale.paraDili) -> String? {
        guard let an = SKM3Istemci.an(iso) else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        f.timeZone = TimeZone(identifier: "UTC")
        f.setLocalizedDateFormatFromTemplate("dMMMHHmm")
        return f.string(from: an)
    }

    /// KARAR 139 · «Yeni sefer … UTC'de açılır.» — saat sunucunun (`yeniSeferAcilis` / 409 `acilis`).
    /// Açılış anı GEÇTİYSE `nil` (denetim notu 1: gece yarısından sonra START kapalı kalmaz; sunucu
    /// hâlâ kapalı derse 409 `.ertesiGun` dersi yeniden okutur — `SKDersOynaticiDurumu.seferiGetir`).
    @MainActor static func yeniSeferSatiri(_ iso: String?, simdi: Date? = nil) -> String? {
        let simdi = simdi ?? SKTrainZaman.simdi(Date())   // #434/#500: Train duvar saati (varsayılan argüman yalıtım almaz)
        guard let t = SKM3Istemci.an(iso), t > simdi, let an = utcAn(iso) else { return nil }
        return String(format: AppLocale.t("sk.train.durum.yeniSeferAcilis", value: "A new campaign opens %@ UTC."), an)
    }

    /// Mum aralığı etiketi (KARAR 58 d) — uygulama diliyle; biçim `SKDefterSunum.swift` `SKTrainZaman.aralik(_:dil:)`
    /// (Blok 534-d6 S: saf katman, dil parametreli).
    static func aralik(_ a: String) -> String { aralik(a, dil: AppLocale.paraDili) }
}

// MARK: - Şerit

struct SKTurDurumu: View {
    let sefer: SKTrainSeferDTO
    /// Dersin kalıbı (ders kartından) — P03 sayacı sunucunun yerinden okunur.
    let kalip: SKTrainKalip
    /// Açık ya da son tur; sefer başında `nil`.
    let tur: SKTrainTurDTO?
    /// Oynatıcının şerit satırı (sefer/okuma düşüşü); `nil` = sebep yok.
    let hata: SKTrainHatasi?
    /// Blok 535-a rol 5: okuma düşüşünün TEK satırı şerittedir; ritim durduysa satır dokunulur ve
    /// oynatıcı yeniden sorar (`nil` = dokunulmaz). Kalıp kartı aynı sebebi ikinci kez yazmaz.
    var yenidenSor: (() -> Void)? = nil
    /// Geri sayım sıfıra vardı → oynatıcı sunucuya yeniden sorar.
    var sureDoldu: () -> Void = {}
    /// Brif 545 (544 yan bulgusu) + TF 2015 T4: şerit başlığı grafiğin hemen üstündedir ve dersin GRAFİK aralığını söyler
    /// (`SKTrainGrafikSunum.seritAraligi`: P04 IV 5m · P02 IV 15m · P08 ATR_ARALIK 1h). Turun `aralik`'ı Server'ın kayıt
    /// aralığıdır (P04 «1m» dakika fiyatı · P02 «1m» GAP_IV boşluk dolumu · P08 «1m» MUM_ARALIK). #539: defterin tur etiketi
    /// aynı rolü taşır ve oynatıcıdan AYNI değeri alır (`SKDefter.grafikAraligi`) — şerit «BTC · 15DK» iken defter «1S»
    /// yazıyordu. `nil` (grafiği ders sabitinden olmayan kalıp) → turun aralığı birebir.
    var grafikAraligi: String? = nil
    /// Dersin coin sayısı (ders sabiti `SYMS`); yalnız turu tek coine bağlı olmayan P18 (`akis`) etiketinde okunur.
    var coinSayisi: Int? = nil
    /// TF 2015 T1: dersin `ROUND` sabiti (tur başına ölçülen tahmin; yalnız ikili sayacında, tur yokken «0 / ROUND»).
    var turBoyuSabiti: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // TUR-BASLIGI:BAS
            // #446 (TF 2017 son tarama 8 AX1 TR P03 «TUR 1 / 5  BTC · 15…»): sayaç + «SEMBOL · ARALIK» TEK metin, TEK rol
            // (`.satirMetni`; pilotta iki boy yok), iki okuma birimi (`SKOkumaBirimi`) — sığmazsa birimlerin ARASINDAN sarar,
            // hiçbiri kesilmez/küçülmez. Geri sayım + rozet doğal eninde sağda. P01–P18 tur başlığı bu tek bileşen.
            HStack(spacing: normalizeWidth(8)) {
                baslikMetni
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .skSatirSarar()
                    .layoutPriority(1)
                Spacer(minLength: 0)
                // P06 d2: zamana-yayma turunu oyuncu açar; `siradakiTur` orada yalnız mum takviminin bir sonraki sınırıdır
                // (planla ilgisiz «0:43»). Kalıbın gerçek sayacı kare 3'te (`siradakiParcaMs` / `planBitisMs`).
                if sefer.durum == .acik, kalip != .zamanaYayma, let bitis = SKM3Istemci.an(sefer.siradakiTur) {
                    SKTurGeriSayimi(bitis: bitis, doldu: sureDoldu)
                        .fixedSize()
                }
                SKRozet(metin: rozetMetni, renk: rozetRengi, bicim: .cerceve)
                    .fixedSize()
            }
            // TUR-BASLIGI:SON
            if let satir = sebepSatiri {
                if let yenidenSor {
                    Button {
                        SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)
                        yenidenSor()
                    } label: {
                        SKYuzeyDurumu(metin: satir, renk: sebepRengi)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text(AppLocale.t("common.retry", value: "Retry")))
                } else {
                    SKYuzeyDurumu(metin: satir, renk: sebepRengi)
                }
            }
        }
    }

    /// #446: sayaç (metin rengi) + etiket (soluk) tek `Text` — tek punto; birimler arası iki boşluk tek kırılma yeri.
    private var baslikMetni: Text {
        let s = Text(verbatim: SKOkumaBirimi.bir(sayac)).foregroundStyle(Color.rdlMetin)
        guard let etiket = turEtiketi else { return s }
        return s + Text(verbatim: "  " + SKOkumaBirimi.bir(etiket)).foregroundStyle(Color.rdlSoluk)
    }

    /// Sayacın yanındaki soluk etiket: `SEMBOL · ARALIK` (`SKDefterSunum.etiket`, defter başlığıyla tek kaynak: kısa ad, yer
    /// tutucu aralık düşer). P10 KUYRUK K2: ikili turda sembol/aralık sunucunun yer tutucusudur («BTCUSDT · —») → etiket
    /// oynanan çift (`SKP10Saf.seritCifti`, biçim `SKP10Sunum.cift` «BTC/PAXG»); çift yoksa etiket yok. X133-b: P18 turu tek
    /// coine bağlı değil (pencereler üç coinde açılır, turun `sembol`ü yalnız ilk kartın) → ders kartının onaylı «3 COINS»
    /// sözü (`sk.train.p16.ucCoin`); coin sayısı 3 değilse etiket yok (uydurma söz yok).
    private var turEtiketi: String? {
        guard let tur else { return nil }
        if kalip == .ikili {
            return SKP10Saf.seritCifti(SKTrainIkiliGorunurDurumu(tur.gorunurDurum)).map { SKP10Sunum.cift($0.a, $0.b) }
        }
        if kalip == .akis {
            return coinSayisi == 3 ? AppLocale.t("sk.train.p16.ucCoin", value: "3 COINS") : nil
        }
        return SKDefterSunum.etiket(kalip: kalip, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, dil: AppLocale.paraDili)
    }

    /// `TUR n / hedef` — hedef yoksa (sefer kalıpla biter, KARAR 39) `TUR n`.
    /// P03 (`cagri`) sayacı sunucunun yerinden (`cagriYeri`); öbür kalıplar `SKTrainRolSunum.turSirasi`
    /// (rol 7: biten + süren tur — AÇIK ya da BEKLİYOR, X275 — kaçırılan sayılmaz, üst sınır hedef). `tur.sira` sayaç
    /// DEĞİLDİR — kaçırılan turları da sayar (TF 2013 kabulü D2: P05 «TUR 6 / 5»).
    private var sayac: String {
        // TF 2015 T1: ikili turda sayaç kartıyla tek kaynak (`SKP10Saf.seritSayaci`: sunucunun `sayac.olculen / boyu`).
        if kalip == .ikili {
            let s = SKP10Saf.seritSayaci(SKTrainIkiliGorunurDurumu(tur?.gorunurDurum), turVar: tur != nil, turBoyu: turBoyuSabiti)
            return String(format: AppLocale.t("sk.train.durum.turSayaci", value: "ROUND %1$@ / %2$@"),
                          s.map { "\($0.n)" } ?? "—", s.map { "\($0.boyu)" } ?? "—")
        }
        let n: String
        if let cagri = cagriYeri {
            n = cagri.map { "\($0.yer)" } ?? "—"
        } else {
            // TF 2015 T5: hiç tur başlamadıysa sayı yok — dürüst boş «—» (pilot: gerçek tur yoksa kare «—»; P08'de tur
            // pozisyonla açılır, sefer açılınca «ROUND 0» yazıyordu). İlk tur açılınca sayaç 1'den sayar.
            let s = SKTrainRolSunum.turSirasi(bitenTur: sefer.bitenTur, sureVar: sefer.turlar.contains { $0.durum == .acik || $0.durum == .bekliyor }, hedefTur: sefer.hedefTur)
            n = s == 0 ? "—" : "\(s)"
        }
        if let hedef = sefer.hedefTur {
            return String(format: AppLocale.t("sk.train.durum.turSayaci", value: "ROUND %1$@ / %2$@"), n, "\(hedef)")
        }
        return AppLocale.t("sk.train.etiket.tur", value: "ROUND") + " " + n
    }

    /// Blok 532 · P03: seferin çağrı kaydı varsa sayaç sunucunun yazdığı yerden
    /// (`gorunurDurum.turYeri.yer`; P03 seferi tek tur = `hedefTur` yer). Seçimsiz
    /// (YOK) ve karar bekleyen çağrı yer almaz (null) → seferde sunucunun yazdığı en
    /// son yer; hiç yoksa «—» (istemci saymaz). Ders `cagri` değilse dış `nil`.
    private var cagriYeri: SKTrainTurYeri?? {
        guard kalip == .cagri else { return nil }
        let yer = sefer.turlar.filter { $0.kalip == .cagri }.sorted { $0.sira > $1.sira }
            .lazy.compactMap { SKTrainTurYeri($0.gorunurDurum?["turYeri"]) }.first
        return .some(yer)
    }

    /// Sefer bittiyse seferin sözü; sürüyorsa turun.
    private var rozetMetni: String {
        if sefer.durum != .acik { return sefer.durum.metin }
        return tur?.durum.metin ?? sefer.durum.metin
    }

    private var rozetRengi: Color {
        if sefer.durum != .acik { return sefer.durum.renk }
        // Brif 549 · KARAR 145: seçimi yazılmış BEKLIYOR şeritte de soluk (defterle aynı tek tablo).
        return tur.map { SKDefterSunum.durumRolu($0.durum, secimYazili: SKDefterSunum.secimYazili($0.gorunurDurum)).renk } ?? sefer.durum.renk
    }

    /// Tek satır: eylem hatası önce (oyuncunun son dokunuşunun cevabı);
    /// yoksa VOID turun dürüst sebebi. OFFLINE açık turu durdurmaz — tur
    /// sunucuda sürer, yalnız yeni tur açılmaz (plan §3.3 oynanış).
    private var sebepSatiri: String? {
        if let hata { return hata.metin }
        if tur?.durum == .void || sefer.durum == .void {
            return AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA")
        }
        return nil
    }

    private var sebepRengi: Color {
        hata?.kararReddi == true ? .rdlZarar : .rdlSoluk
    }
}

/// Sıradaki tura geri sayım — saat yalnız bu satırda tıkar.
private struct SKTurGeriSayimi: View {
    let bitis: Date
    let doldu: () -> Void
    @State private var bildirildi = false

    var body: some View {
        // Kadans kalan süreden (`CountdownCadence`): uzakken seyrek, sonda saniyelik.
        SKSayacTakvimi(.countdown(deadline: bitis)) { ctx in
            let kalan = bitis.timeIntervalSince(SKTrainZaman.simdi(ctx.date))
            Text(verbatim: SKM3Bicim.kalan(bitis, simdi: SKTrainZaman.simdi(ctx.date)))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))
                .skTekSatir()
                .accessibilityLabel(SKM3Bicim.kalanSesli(bitis, simdi: SKTrainZaman.simdi(ctx.date)))   // X347: VoiceOver kısaltmasız süre
                .onChange(of: kalan <= 0) { _, sifir in
                    guard sifir, !bildirildi else { return }
                    bildirildi = true
                    doldu()
                }
        }
    }
}
