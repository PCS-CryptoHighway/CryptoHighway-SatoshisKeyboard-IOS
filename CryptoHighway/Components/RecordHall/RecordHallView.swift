//
//  RecordHallView.swift
//  CryptoHighway
//
//  THE RECORD HALL — düşüşlerinin dosyası, deseni ve seansı (2026-09-11 · 21.8).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  `RecordHallReading` çekirdeği 2026-09-10'da yazıldı, nöbetlendi, mutasyonla
//  sınandı — ve kendi başlığında şöyle diyordu: *"ÇAĞIRANI YOK (bilerek
//  yazılı)"*. Dış çağrı sayımı ölçüldü: **0**. Yani 80 dizelik bir içerik
//  gövdesi diskte duruyordu ve oyuncu tek satırını göremiyordu.
//  Reader'ın cümlesi tam buydu: *"icerik derinligi yok icerikler nerede"*.
//
//  ═══ NE ANLATIR ═══════════════════════════════════════════════════════════
//  Üç katman, üçü de oyuncunun KENDİ satırlarından türer:
//    ① DOSYA   — her likidasyon bir dosya: nereye girdin, likidasyon çizgisi
//                neredeydi, KENDİ çizgini koydun mu, ve seni alan tick.
//    ② DESEN   — yedi dosya bir desen yapar. Altı bir hikâyedir ve hikâye
//                sana zaten inandığın şeyi söyler. Kapı kilitliyken "LOCKED"
//                demez, KALAN MESAFEYİ söyler.
//    ③ SEANS   — desene karşı yazılan tek ödev. Alındığında mühür düşer ve
//                GERİ ALINMAZ; çünkü mühür bir yere yazılmaz, kapanmış
//                satırların saf fonksiyonudur.
//
//  ═══ ÖDÜL YOK, MAĞAZA YOK ═════════════════════════════════════════════════
//  Çekirdeğin tiplerinde puan/çarpan/P1X/rozet alanı YOKTUR ve bu ekranda
//  satın alınabilecek hiçbir şey yoktur. Mühür "pays nothing" der ve bu bir
//  üslup değil YAPIDIR: ödeyecek alan yok.
//
//  ═══ SESSİZ KAYIP SAYILIR ═════════════════════════════════════════════════
//  Sunucunun fiyat/tarih alanları dizedir; çözülemeyen satır DÜŞER ve
//  düşenler SAYILIR (`Sonuc.atlanan`). Sıfır değilse ekranda söylenir —
//  sessizce kaybolan satır, olmayan satırla aynı şekle sahiptir.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış: `RDLMotion.reveal` + kademe (tavan 6 × 35 ms = 210 ms),
//  Reduce Motion'da kayma SIFIR. Yeni maliyet sınıfı yok — aynı satır bugün
//  `HighWaterHall` · `DayLedgerView` · `SicilKaidesi` içinde canlıda koşuyor.
//
import SwiftUI

struct RecordHallView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var signalVM: SignalViewModel
    @EnvironmentObject private var positionsVM: PositionsViewModel

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false
    /// Açık olan dosyanın kimliği — aynı anda EN FAZLA BİR tane.
    @State private var acikDosya: String?

    // MARK: - Veri

    private var sonuc: RecordHallKaynak.Sonuc {
        RecordHallKaynak.dosyalar(positionsVM.closedPositions)
    }

    private var dususler: [RecordHallPosition] { sonuc.dosyalar.filter(\.isFall) }

    private var kapi: RecordHallPatternGate {
        RecordHallReading.readPattern(
            positions: sonuc.dosyalar,
            returnStreakLongest: signalVM.signalProgress?.longestStreak ?? 0)
    }

    // MARK: - Gövde

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                baslikBlogu
                dosyaBolumu
                desenBolumu
                loreBlogu
            }
            .padding(normalize(14))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi (65) son satırı
            // örtüyordu (ölçüm: karne/probe/recordhall.png). Ölçü
            // `HistoryView` emsalinden; yeni sayı icat edilmedi.
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .pageTitle(RecordHallMetin.t("recordhall.title"))
        .onAppear {
            varildi = true
            // Satırlar sunucudan okunur. Bayat önbellek "hiç düşmedin" der ve
            // bu bir YALANDIR.
            positionsVM.refreshPositions(targetStatus: "CLOSED")
        }
    }

    // MARK: - Başlık

    /// ⚠ `.pageTitle(...)` BU EKRAN SINIFINDA ÇİZİLMİYOR — ölçüldü
    ///   (karne/probe/recordhall.png, 2026-09-12): modifier yalnız `router.pageTitle`e yazar ve onu
    ///   basan `TopNavigatorBar` İTİLEN okuma yüzeylerinde render edilmez.
    ///   Başlık GÖVDEDE; modifier geri dönüşteki üst çubuk için duruyor.
    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(RecordHallMetin.t("recordhall.title"))
                .font(.interOlcekli(normalize(22), relativeTo: .title2, weight: .bold))
                .foregroundStyle(Color.colorTextDark)

            // ⚠ `recordhall.subtitle` BURADA BASILMAZ: o cümle
            //   `recordhall.intro`nun İLK CÜMLESİDİR ve ikisi arka arkaya
            //   basılınca oyuncu aynı cümleyi üst üste okuyordu
            //   (ölçüm: karne/probe/recordhall.png, 2026-09-12). Üst satırın
            //   işi artık ekranın ADINI söylemek.
            Text(RecordHallMetin.t("recordhall.intro"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
    }

    // MARK: - ① Dosya bölümü

    private var dosyaBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            bolumBasligi("recordhall.file.header", "recordhall.file.sub")

            if dususler.isEmpty {
                bosDurum("recordhall.file.empty.title", "recordhall.file.empty.body")
            } else {
                ForEach(Array(dususler.prefix(12).enumerated()), id: \.element.id) { indeks, dosya in
                    dosyaSatiri(dosya)
                        .opacity(varildi ? 1 : 0)
                        .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                        .animation(
                            RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                            value: varildi)
                }
                // 🔴 DÜŞEN SATIR SESSİZ KALMAZ — ama oyuncunun ekranında da
                // durmaz: çözülemeyen bir fiyat/tarih bir OYUN HÂLİ değil bir
                // ARIZADIR ve yorumlayamayacağı bir sayı oyuncuya bilgi değil
                // gürültü verir. Teşhis Debug koşusunda görünür, Release'te yok.
                #if DEBUG
                if sonuc.atlanan > 0 {
                    Text(verbatim: "DEBUG · \(sonuc.atlanan) satır çözülemedi")
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.colorTextMutedDark2)
                        .accessibilityHidden(true)
                }
                #endif
            }

            Text(RecordHallMetin.t("recordhall.file.pricePath"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.45))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
    }

    private func dosyaSatiri(_ dosya: RecordHallPosition) -> some View {
        let acik = acikDosya == dosya.id
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Button {
                hapticFeedback()
                acikDosya = acik ? nil : dosya.id
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(10)) {
                    // ÖZEL AD — çift kodu çevrilmez; `verbatim` bunu BEYAN eder
                    // (yoksa `strings_doctor` C14 onu çevrilmemiş model metni sayar).
                    Text(verbatim: dosya.symbol)
                        .font(.monoOlcekli(normalize(12), relativeTo: .caption, weight: .black))
                        .tracking(1.0)
                        .foregroundStyle(Color.colorTextDark)

                    Text(RecordHallMetin.tf("recordhall.file.power") + " ×\(dosya.power)")
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.colorTextDark.opacity(0.5))

                    // HANGİ GÜN — bir düşüş dosyası bir ANIN kaydıdır.
                    // Tarihi olmayan yedi özdeş satır bir defter değil bir
                    // tekrardır (ölçüm: karne/probe/recordhall.png).
                    if let kapandi = dosya.closedAt {
                        Text(gunYazisi(kapandi))
                            .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                            .foregroundStyle(Color.colorTextDark.opacity(0.5))
                    }

                    Spacer(minLength: normalizeWidth(6))

                    // Kendi çizgisini koymuş mu — dosyanın en ağır tek bilgisi.
                    Text(RecordHallMetin.t(dosya.stopLine == nil
                                           ? "recordhall.file.none" : "recordhall.file.yourLine"))
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                        .tracking(0.8)
                        .foregroundStyle(Color.colorTextMutedDark2)

                    // AÇILIR OLDUĞUNU SÖYLEYEN İŞARET. Kart dört alan söz
                    // veriyor ve dördü de satırın ARKASINDAYDI; satırda
                    // dokunulabilirlik işareti yoktu. Söz veren kart ile sözü
                    // tutan gövde arasında görünmez bir kapı duruyordu.
                    Image(systemName: "chevron.right")
                        .font(.system(.caption2).weight(.semibold))
                        .foregroundStyle(Color.colorTextMutedDark2)
                        .rotationEffect(.degrees(acik ? 90 : 0))
                }
                .frame(minHeight: normalizeHeight(44))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(RecordHallMetin.tf("recordhall.a11y.file", dosya.symbol, dosya.power,
                                                   RecordHallMetin.t("recordhall.file.ended.liquidation")))

            if acik { dosyaGovdesi(dosya) }
        }
    }

    @ViewBuilder
    private func dosyaGovdesi(_ dosya: RecordHallPosition) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            alan("recordhall.file.entry", sayi(dosya.entry))
            alan("recordhall.file.liquidationLine", sayi(dosya.liquidationLine))
            alan("recordhall.file.yourLine", sayi(dosya.stopLine))
            alan("recordhall.file.yourTarget", sayi(dosya.targetLine))
            alan("recordhall.file.closingTick", sayi(dosya.closePrice))
            alan("recordhall.file.howItEnded",
                 RecordHallMetin.t("recordhall.file.ended.liquidation"))
        }
        .padding(.leading, normalizeWidth(4))
    }

    /// Bir alan satırı. Değer YOKSA "NONE SET" yazar — boş dize bir ölçüm
    /// değil bir belirsizliktir, ve "kurmadın" bilgisi dosyanın kendisidir.
    private func alan(_ anahtar: String, _ deger: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(RecordHallMetin.t(anahtar))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(0.8)
                .foregroundStyle(Color.colorTextDark.opacity(0.45))
            Spacer(minLength: normalizeWidth(6))
            Text(deger ?? RecordHallMetin.t("recordhall.file.none"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(deger == nil ? Color.colorTextMutedDark2 : Color.colorTextDark)
        }
    }

    /// FACT SAYI KISALTILMAZ: fiyat tam basılır, "1,2K" yazılmaz.
    /// Satırın günü. Emsal: `ProvingLedgerView.gunYazisi` — aynı biçim,
    /// oyuncunun SEÇTİĞİ dilde (cihaz dili değil).
    private func gunYazisi(_ t: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: AppLocale.code)
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: t)
    }

    private func sayi(_ d: Decimal?) -> String? {
        guard let d else { return nil }
        return NSDecimalNumber(decimal: d).stringValue
    }

    // MARK: - ② Desen + ③ Seans

    private var desenBolumu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            bolumBasligi("recordhall.pattern.header", "recordhall.pattern.sub")

            switch kapi {
            case let .needFiles(have):
                // Kilitli kapı "LOCKED" demez, KALAN MESAFEYİ söyler.
                bosDurum("recordhall.pattern.empty.files.title",
                         "recordhall.pattern.empty.files.body",
                         sayac: RecordHallMetin.tf("recordhall.pattern.empty.files.count", have))
            case let .needDays(have):
                bosDurum("recordhall.pattern.empty.days.title",
                         "recordhall.pattern.empty.days.body",
                         sayac: RecordHallMetin.tf("recordhall.pattern.empty.days.count", have))
            case let .read(desenler):
                if desenler.isEmpty {
                    bosDurum("recordhall.pattern.none.title", "recordhall.pattern.none.body")
                } else {
                    ForEach(Array(desenler.enumerated()), id: \.offset) { indeks, desen in
                        desenKarti(desen)
                            .opacity(varildi ? 1 : 0)
                            .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                            .animation(
                                RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                                value: varildi)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
    }

    private func desenKarti(_ desen: RecordHallPattern) -> some View {
        let kok = desen.localizationKey
        let ders = RecordHallKaynak.atamaAni(sonuc.dosyalar).map {
            RecordHallReading.lesson(for: desen, assignedAt: $0, positions: sonuc.dosyalar)
        }
        return VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            Text(RecordHallMetin.t(kok + ".title"))
                .font(.monoOlcekli(normalize(11), relativeTo: .caption, weight: .black))
                .tracking(1.4)
                .foregroundStyle(Color.colorTextDark)

            Text(RecordHallMetin.t(kok + ".body"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)

            Text(RecordHallMetin.t("recordhall.pattern.session"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(1.2)
                .foregroundStyle(Color.colorTextDark.opacity(0.45))
                .padding(.top, normalizeHeight(2))

            Text(RecordHallMetin.t(kok + ".session"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.colorTextDark.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)

            if let ders { dersDurumu(ders) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(RecordHallMetin.tf("recordhall.a11y.pattern",
                                               RecordHallMetin.t(kok + ".title")))
    }

    /// Mühür ALTIN, açık seans nötr. Altın burada meşrudur: mühür kazanılmış
    /// bir kayıttır, satın alınamaz ve geri de alınamaz (çekirdek ilk uyan
    /// pencerede durur, sonraki düşüş onu değiştiremez).
    @ViewBuilder
    private func dersDurumu(_ ders: RecordHallReading.Lesson) -> some View {
        switch ders.state {
        case let .open(positionsSince):
            Text(positionsSince > 0
                 ? RecordHallMetin.tf("recordhall.lesson.open.since", positionsSince)
                 : RecordHallMetin.t("recordhall.lesson.open"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(1.0)
                .foregroundStyle(Color.colorTextMutedDark2)
                .accessibilityLabel(RecordHallMetin.t("recordhall.a11y.lesson.open"))
        case let .taken(_, onAttempt):
            VStack(alignment: .leading, spacing: normalizeHeight(3)) {
                Text(RecordHallMetin.t("recordhall.lesson.header"))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .tracking(1.6)
                    .foregroundStyle(Color.brandGold)
                Text(RecordHallMetin.tf("recordhall.lesson.takenOn", onAttempt))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.brandGold.opacity(0.7))
                Text(RecordHallMetin.t("recordhall.lesson.body"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.colorTextDark.opacity(0.55))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, normalizeHeight(3))
            .accessibilityLabel(RecordHallMetin.t("recordhall.a11y.lesson.taken"))
        }
    }

    // MARK: - Ortak parçalar

    private func bolumBasligi(_ baslik: String, _ alt: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(3)) {
            Text(RecordHallMetin.t(baslik))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(2.2)
                .foregroundStyle(Color.colorTextDark)
            Text(RecordHallMetin.t(alt))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.45))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// ZERO LAW — boş durum bir hata değil, henüz yazılmamış bir sayfadır.
    /// Kilitli kapı kalan mesafeyi söyler; "LOCKED" demez.
    private func bosDurum(_ baslik: String, _ govde: String, sayac: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(RecordHallMetin.t(baslik))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(1.4)
                .foregroundStyle(Color.colorTextDark.opacity(0.7))
            Text(RecordHallMetin.t(govde))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
            if let sayac {
                Text(sayac)
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                    .tracking(1.2)
                    .foregroundStyle(Color.colorTextMutedDark2)
            }
        }
    }

    private var loreBlogu: some View {
        Text(RecordHallMetin.t("recordhall.lore"))
            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
            .foregroundStyle(Color.colorTextDark.opacity(0.45))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(14))
            .cardStyle()
    }
}
