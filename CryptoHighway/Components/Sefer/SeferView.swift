//
//  SeferView.swift
//  CryptoHighway
//
//  THE OUTBOUND — oynanmayan varlık, sahadan ÇEKİLEREK getiri üretir
//  (2026-09-12 · 21.13).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  Saf kural ve içerik 48b44e5'te inmişti; sunucu yarısı (tablo + üç uç +
//  equip kilidi) bugün canlıya alındı. iOS'ta çağıran yoktu: oyuncu kazandığı
//  bir parçayı yollayamıyordu.
//
//  ═══ İÇERİK EKRANA ÇIKAR ══════════════════════════════════════════════════
//  Katalog sunucudan ZATEN üç tablo taşıyordu (`pencereler` · `basamaklar` ·
//  `slotlar`) ve ilk yazımda ekran yalnız pencereleri basıyordu. Üretilmiş ama
//  GÖRÜNMEYEN içerik, üretilmemiş içerikle aynı şeydir; bu yüzden slot
//  merdiveni, kalibrasyon merdiveni ve üç doktrin damgası da artık ekranda.
//
//  ═══ TEZ ══════════════════════════════════════════════════════════════════
//  Her yerleştirme aktif güçten GERÇEK bir feragattır — seferdeki parça
//  kuşanılamaz. Karşılığı saat başına akan bir orandır ve o oran SATILMAZ:
//  ne pencereyi kısaltan, ne oranı büyüten, ne slot açan bir ürün vardır.
//
//  ═══ GERİ SAYIM YOK ═══════════════════════════════════════════════════════
//  Ekran "DÖNÜŞ 21:40" yazar, "kalan 03:12" DEĞİL. Geri sayan sayaç hem
//  üretilmiş aciliyettir hem de saniyede yeniden çizen ölçülmemiş bir kare
//  maliyetidir. Bu dosyada `Timer` · `TimelineView` YOKTUR.
//
//  ═══ ALTIN NEREDEN GELİR ══════════════════════════════════════════════════
//  Bu dosyada `Color.brandGold` LİTERALİ YOKTUR ve bu bir dolanma değil, bir
//  hattın sürdürülmesidir: kanıt rozetinin rengine karar veren TEK yer
//  `UnvanMuhruDili`dir (emsal: `RankUserScore`, 2026-09-10 — koşulsuz altın
//  kapsül oradan SÖKÜLÜP tek sözlüğe taşınmıştı). Altın burada iki yerde
//  doğar, ikisi de içerik paketinin `brandGold_nerede` listesinde yazılı:
//    · sefere yollanan parçanın PROVEN mührü — sunucu kapısı
//      (`seferEUygunMu` → `kazanilmisMi`) YAPISAL olarak garanti eder,
//    · kalibrasyon merdiveninin ULAŞILMIŞ basamağı.
//  Oran · toplam · açık yol · açık slot altın ALMAZ; paketin kendi
//  `brandGold_nerede_DEGIL` listesi bunları adıyla sayar (mekanik aksan
//  `brandCyan`).
//
//  ═══ HÜKÜM SUNUCUNUN ══════════════════════════════════════════════════════
//  "Döndü mü" · "slot var mı" · "pencere açık mı" · "ne kadar öder" — dördü
//  de sunucunun cevabı. Bu görünüm hiçbirini yeniden hesaplamaz. Eşik ve oran
//  katalogdan GELİR; cümle `Sefer.strings`ten okunur (sayı sunucunun, söz
//  tablonun — aynı cümleyi iki yerden basmak ayrışma üretir).
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış (`RDLMotion.reveal` + kademe), Reduce Motion'da kayma sıfır.
//  Yeni hareket sınıfı YOK — ölçülmemiş kare maliyeti eklenmez.
//
import SwiftUI

struct SeferView: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var vm = SeferViewModel.shared

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    private var durum: SeferDurumu? { vm.durum }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                ekranBasligi
                baslikBlogu
                // Okuma/yollama hatası başta; TOPLAMA hatası kendi kartında.
                if let hata = vm.hataMesaji, vm.hataSeferi == nil { hataBlogu(hata) }
                if let d = durum {
                    if d.acik.isEmpty {
                        bosDurum
                    } else {
                        ForEach(Array(d.acik.enumerated()), id: \.element.id) { indeks, s in
                            seferKarti(s)
                                .modifier(Varis(varildi: varildi, azHareket: azHareket, sira: indeks))
                        }
                    }
                    slotlarBlogu(d)
                    yollarBlogu(d)
                    kalibrasyonBlogu(d)
                }
            }
            .padding(normalize(12))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi (65) son satırı
            // örtüyordu (ölçüm: karne/probe/dayledger.png). Ölçü
            // `HistoryView` emsalinden; yeni sayı icat edilmedi.
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .pageTitle(SeferMetin.t("sefer.title"))
        .onAppear {
            varildi = true
            vm.okuIfStale()
        }
    }

    // MARK: - Ekran başlığı

    /// ⚠ `.pageTitle(...)` BU EKRANDA GÖRÜNMÜYOR — ölçüldü (kare:
    ///   `karne/probe/sefer.png`, 2026-09-12). Modifier `router.pageTitle`e
    ///   yazar, onu basan şey `TopNavigatorBar`dır ve itilen okuma
    ///   yüzeylerinde o çubuk render edilmiyor: ekran ADSIZ açılıyordu.
    ///   Kardeş yüzey (PROOF SHELF) başlığını KENDİ gövdesinde çiziyor;
    ///   gramer ondan alındı. Modifier yine de duruyor — geri dönüşte üst
    ///   çubuk doğru adı taşısın.
    private var ekranBasligi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(SeferMetin.t("sefer.title"))
                .font(.interOlcekli(normalize(20), relativeTo: .title2, weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            // Doktrin damgası ALT BAŞLIK yerinde: mekaniğin tamamı tek
            // cümlede. [K] EN kanonik. Maliyet kartında İKİNCİ kez yazılmaz.
            Text(SeferMetin.t("sefer.mantra"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Bedel başlığı

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(SeferMetin.t("sefer.cost.header"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin.opacity(0.72))

            // Taban oran SUNUCUDAN — istemci tablosunda kopyası yok. Mekanik
            // sayı mekanik aksanı taşır; oran bir KAZANIM bildirimi değildir.
            if let d = durum {
                Text(SeferMetin.t("sefer.breakdown.base") + "  " + SeferDolar.saatlik(d.temelSaatlikP1x))
                    .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .black))
                    .foregroundStyle(Color.brandCyan)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// Ret sebebi OLDUĞU GİBİ söylenir — sessizce yutulmaz.
    private func hataBlogu(_ mesaj: String) -> some View {
        // İki katman kartı (M1-E §4): malzeme + iç boşluk sarmalayıcıdan,
        // tek satır durum yüzeyde — nesir yuvası yok.
        SKYuzeyKarti {
            Text(mesaj)
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Açık sefer kartı

    private func seferKarti(_ s: SeferSatiri) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                Text(s.dondu ? SeferMetin.t("sefer.returned.title")
                             : SeferMetin.t("sefer.slot.away"))
                    .rdlYazi(.bolum)
                    .foregroundStyle(s.dondu ? Color.brandCyan : Color.rdlSolukIkincil)

                // PROVEN — kanıt mührü. Sunucu kapısı (`seferEUygunMu`) yalnız
                // KAZANILMIŞ edinimi yola alır, yani açık her satır yapısal
                // olarak kanıtlıdır; bu mühür bir iddia değil bir SONUÇTUR.
                UnvanMuhruKapsulu(unvan: UnvanMuhruDili.damga, kazanilmis: true)

                Spacer(minLength: normalizeWidth(6))
                // MUTLAK dönüş anı — geri sayım DEĞİL.
                Text(SeferMetin.t("sefer.backAt") + "  " + donusMetni(s.donus))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
            }
            .frame(minHeight: normalizeHeight(44))

            Text(SeferMetin.cogul("sefer.returned.body", s.saatSayisi, s.saatSayisi))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)

            kirilimBlogu(s.kirilim)

            if s.dondu {
                if vm.hataSeferi == s.id, let hata = vm.hataMesaji { hataBlogu(hata) }
                Button {
                    hapticFeedback()
                    vm.topla(s.id)
                } label: {
                    Text(vm.toplanan == s.id
                         ? SeferMetin.t("sefer.slot.away")
                         : SeferMetin.t("sefer.claim"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(Color.brandCyan)
                        .frame(minHeight: normalizeHeight(44))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(SeferMetin.tf("sefer.a11y.returned", SeferDolar.metin(s.kirilim.toplamP1x)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
        .accessibilityElement(children: .contain)
    }

    /// KIRILIM — toplam değil, toplamın NEREDEN geldiği.
    ///
    /// 🔴 SERİ/SIRALAMA HER ZAMAN "%0" BASIYORDU (A-22 ölçümü, 2026-10-01):
    /// çarpanlar YÜZ TABANLI (Server `seriYuzu` 100…300, `siralamaYuzu`
    /// 100…300) ve `/ 10_000` ikisini de sıfıra indiriyordu. Metin artık
    /// çekirdeğin `SeferCarpanMetni`nden (`170` → "×1.70"). Kırılım yalnız
    /// toplamı yeniden ürettiğinde basılır (`SeferKirilimDogrulama.sunum`);
    /// tutarsızsa yalnız toplam — yanlış bir açıklama basılmaz.
    @ViewBuilder
    private func kirilimBlogu(_ ham: SeferKirilimi) -> some View {
        switch SeferKirilimDogrulama.sunum(ham) {
        case .kirilimla(let k):
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                satir("sefer.breakdown.base", SeferDolar.saatlik(k.temelSaatlikP1x))
                satir("sefer.breakdown.tier", k.kademe)
                satir("sefer.breakdown.streak", SeferCarpanMetni.carpan(k.seriYuz, dil: AppLocale.paraDili))
                satir("sefer.breakdown.rank", SeferCarpanMetni.carpan(k.siralamaYuz, dil: AppLocale.paraDili))
                toplamSatiri(k.toplamP1x)
            }
        case .yalnizToplam(let toplam):
            toplamSatiri(toplam)
        }
    }

    private func toplamSatiri(_ toplamP1x: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Spacer(minLength: 0)
            // Para çipinin tek biçimi (M1-E D7: 8 biçim → 1).
            SKParaCipi(deger: SeferDolar.metin(toplamP1x), birim: .yok, renk: .rdlVurgu)
        }
    }

    private func satir(_ etiket: String, _ deger: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(SeferMetin.t(etiket))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlSolukIkincil)
            Spacer(minLength: normalizeWidth(6))
            Text(verbatim: deger)
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.72))
        }
    }

    // MARK: - Slotlar

    /// Aynı anda kaç parça yolda olabilir. SATIN ALINABİLEN SLOT YOKTUR —
    /// üçünün de şartı kazanımdır ve şart KAPALIYKEN DE YAZILI durur:
    /// okunamayan bir kilit gürültüdür, okunabilen bir kilit hedeftir.
    private func slotlarBlogu(_ d: SeferDurumu) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            ForEach(d.katalog.slotlar) { slot in
                let acik = slot.sira <= d.slotTavani
                let anahtar = "sefer.slot.\(slot.sira)"
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(SeferMetin.t(anahtar + ".name"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(acik ? Color.brandCyan : Color.brandMuted)
                    Text(SeferMetin.t(anahtar + ".opens"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(acik ? 0.58 : 0.42))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - Yollar

    /// Açık pencereler — hangisi hangi seri gününde açılır. Kapalı pencere
    /// GİZLENMEZ: şartı yazılı durur.
    private func yollarBlogu(_ d: SeferDurumu) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            ForEach(d.katalog.pencereler) { p in
                let acik = d.seriGun >= p.acilisSeriGunu
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                        Text(SeferMetin.t(yolAnahtari(p.saatSayisi) + ".name"))
                            .rdlYazi(.bolum)
                            .foregroundStyle(acik ? Color.brandCyan : Color.brandMuted)
                        Spacer(minLength: normalizeWidth(6))
                        Text(verbatim: SureBirimi.saat(p.saatSayisi))   // EN 4h · TR 4 sa (KARAR 58 d)
                            .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    Text(SeferMetin.t(yolAnahtari(p.saatSayisi) + ".lore"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                    // Kapalı yolun ŞARTI yazılır — kilit okunabilir olmalı.
                    if !acik {
                        Text(SeferMetin.tf("sefer.road.opens", p.acilisSeriGunu))
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                            .foregroundStyle(Color.brandMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }

            // Seçimin yasası — bedel ısırmıyorsa karar yoktur. [K]
            Text(SeferMetin.t("sefer.mantra.cost"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// Pencere saatinden içerik anahtarına. Saatler SUNUCUDAN gelir; bu eşleme
    /// yalnız ADI bulur, eşiği DEĞİL.
    private func yolAnahtari(_ saat: Int) -> String {
        switch saat {
        case 4:  return "sefer.road.YAKIN_YOL"
        case 8:  return "sefer.road.UZUN_YOL"
        default: return "sefer.road.UZAK_YOL"
        }
    }

    // MARK: - Kalibrasyon merdiveni

    /// Sayaç, zamanlayıcı DEĞİL. Merdiveni ilerleten tek şey zincirdir;
    /// Gold da nakit de beklemek de basamağı KISALTMAZ. Satılamazlığın kanıtı
    /// merdivenin kendisidir: her basamağın bedeli KAZANILMIŞ P1X, şartı
    /// atılmış zincir.
    ///
    /// KARAR 128 (Server 421): sayaç doğdu — ALL_TIME `playCount`, yalnız temiz
    /// LFA koşusu yazar. Bayrak açıkken durum gövdesi `kalibrasyon`u taşır:
    ///   · açık pencerenin basamağında CANLI SAYAÇ (`atilan / hedef`, sunucudan),
    ///   · pencere yokken sıradaki basamakta «YATIR» DÜĞMESİ (hedef = sunucunun
    ///     `basamak + 1`'i; bedel ve ret kararı sunucuda),
    ///   · sunucu bir basamağı mühürleyince `rungUp` satırı.
    /// Alan YOKSA (bayrak kapalı) merdiven bugünkü gibi okunur: düğme doğmaz,
    /// istemci bayrağı tahmin etmez.
    private func kalibrasyonBlogu(_ d: SeferDurumu) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(SeferMetin.t("sefer.calibration.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin.opacity(0.72))

            ForEach(d.katalog.basamaklar) { b in
                let ulasildi = b.basamak <= d.kalibrasyonBasamagi
                let anahtar = "sefer.calibration.\(b.kod)"
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                        // ULAŞILMIŞ basamak kanıt mührünü taşır; altın kararı
                        // tek sözlükte (`UnvanMuhruDili`) verilir.
                        if ulasildi {
                            Image(systemName: UnvanMuhruDili.kazanilmisGlif)
                                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                                .foregroundStyle(UnvanMuhruDili.kazanilmisDolgu)
                        }
                        Text(SeferMetin.t(anahtar + ".name"))
                            .rdlYazi(.bolum)
                            .foregroundStyle(ulasildi ? Color.rdlMetin : Color.brandMuted)
                        Spacer(minLength: normalizeWidth(6))
                        Text(verbatim: SeferDolar.saatlik(b.saatlikP1x))
                            .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    Text(SeferMetin.t(anahtar + ".lore"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                    // Bedel ve şart — ikisi de KAZANIMLA ödenir.
                    if b.zincirHedefi > 0 {
                        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                            if let k = d.kalibrasyon, let p = k.pencere, p.hedefBasamak == b.basamak {
                                // CANLI SAYAÇ — sunucunun sayısı; tahmin edilmiş ilerleme yok.
                                Text(SeferMetin.cogul("sefer.calibration.counter", p.atilan, p.hedef, p.hedef))
                                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                                    .foregroundStyle(Color.brandCyan)
                            } else if let k = d.kalibrasyon, k.pencere == nil, b.basamak == k.basamak + 1 {
                                yatirDugmesi(b)
                            } else {
                                Text(SeferMetin.tf("sefer.calibration.invest", SeferDolar.metin(b.bedelP1x)))
                                    .rdlYazi(.satir)
                                    .foregroundStyle(Color.brandMuted)
                            }
                            Spacer(minLength: normalizeWidth(6))
                            Text(verbatim: TrueScale.exact(b.zincirHedefi, dil: AppLocale.paraDili))
                                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                                .foregroundStyle(Color.brandMuted)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }

            // Sunucu bir basamağı az önce mühürlediyse yeni oran söylenir.
            if let y = vm.yukselenBasamak, let yb = d.katalog.basamaklar.first(where: { $0.basamak == y }) {
                Text(SeferMetin.tf("sefer.calibration.rungUp", SeferDolar.metin(yb.saatlikP1x)))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.brandCyan)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Ret sebebi merdivenin içinde — sessizce yutulmaz.
            if let hata = vm.kalibrasyonHatasi { hataBlogu(hata) }

            Text(SeferMetin.t("sefer.calibration.goldReject"))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlMetin.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)

            // Satılamazlığın kendi cümlesi. [K]
            Text(SeferMetin.t("sefer.mantra.calibration"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// «YATIR» — sıradaki basamağın penceresini açar. Bedel iadesizdir; uçuştayken
    /// ikinci dokunuş kapalı. Mekanik eylem mekanik aksanı taşır (altın değil).
    private func yatirDugmesi(_ b: SeferBasamagi) -> some View {
        Button {
            hapticFeedback()
            vm.kalibrasyonYatir()
        } label: {
            Text(SeferMetin.tf("sefer.calibration.invest", SeferDolar.metin(b.bedelP1x)))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.brandCyan)
                .frame(minHeight: normalizeHeight(44))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(vm.kalibrasyonIsleniyor)
        .opacity(vm.kalibrasyonIsleniyor ? 0.5 : 1)
    }

    // MARK: - Boş durum

    /// ZERO LAW — "kilitli" değil, "elin boş, yol açık". Kapı MAĞAZAYA değil
    /// LFA'ya çıkar: yol yalnız kazanılmışı alır.
    private var bosDurum: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(SeferMetin.t("sefer.empty"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)

            Button {
                hapticFeedback()
                router.pushLFAPlay()
            } label: {
                Text(SeferMetin.t("sefer.empty.cta"))
                    .rdlYazi(.eylem)
                    .foregroundStyle(Color.brandCyan)
                    .frame(minHeight: normalizeHeight(44))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }
}

/// Tek atış varış — `RDLMotion` token'ı ve kademe tavanı dışına çıkmaz.
/// Reduce Motion'da kayma SIFIR; görünürlük yine de gelir.
/// Sefer'in para sayıları sunucudan P1X biriminde gelir (`…P1x` alanları);
/// P1X adı oyuncuya görünmez (KARAR: sanal $, 100 P1X = $1) → kesin ÷100,
/// `SKCoinPara.dolarMetni` (yuvarlama yok: P1X kuruştur).
enum SeferDolar {
    static func metin(_ p1x: Int) -> String { SKCoinPara.dolarMetni(p1x: Decimal(p1x), dil: AppLocale.paraDili) }
    /// Saatlik oran: EN `$0.05/h` · TR `$0.05/sa` (`sefer.rate.perHour`).
    static func saatlik(_ p1x: Int) -> String { SeferMetin.tf("sefer.rate.perHour", metin(p1x)) }
}

private struct Varis: ViewModifier {
    let varildi: Bool
    let azHareket: Bool
    let sira: Int

    func body(content: Content) -> some View {
        content
            .opacity(varildi ? 1 : 0)
            .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
            .animation(
                RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(sira))),
                value: varildi)
    }
}

/// Mutlak dönüş anının okunur hâli. Geri sayım üretmez — bir SAAT basar.
private func donusMetni(_ tarih: Date) -> String {
    let f = DateFormatter()
    f.timeStyle = .short
    f.dateStyle = .none
    return f.string(from: tarih)
}
