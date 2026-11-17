//
//  DayLedgerView.swift
//  CryptoHighway
//
//  THE DAY LEDGER — dört saat döner, biri dönmez (2026-09-11 · 21.7).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  `DayLedgerReading` çekirdeği yazıldı, nöbetlendi, mutasyonla sınandı — ve
//  içerik paketinin kendi `kalan` satırı şunu söylüyordu:
//      "PARK-YUZEY: Profile › Day Ledger ekranı (SwiftUI) çizilmedi."
//  Yani kural koda indi, oyuncuya inmedi. Reader'ın *"ürettiğin hiçbirisi yok
//  oyunda, deneyimleyemiyorum"* cümlesinin ölçülmüş karşılığı buydu: bu
//  klasörde View sayısı 0'dı. Bu dosya o çekirdeğin YÜZEYİDİR.
//
//  ═══ NE ANLATIR ═══════════════════════════════════════════════════════════
//  Bugün harcadığın her hak, dört katmanda: GÜN · HAFTA · SEZON · KALICI.
//  İlk üçü döner; dördüncüsünün saati YOKTUR ve hiç sıfırlanmamıştır.
//  Defterin bütün tezi o dördüncü katmandadır: oynamadığın bir gün onu
//  düşüremez ve onu yükseltecek satılık hiçbir şey yoktur.
//
//  ═══ SESSİZ KAYIP SÖZE DÖKÜLÜR ════════════════════════════════════════════
//  Bir kota dolduğunda oyuncu emeğinin KARŞILIKSIZ kaldığını sanır. Gerçek
//  bu değil: skor, P1X ve düşüş dokunulmamıştır, yalnız HXP ertesi günü
//  bekler. Bu cümle (`dayLedger.day.capFull`) kota dolduğu anda BASILIR —
//  sessiz kayıp, söylenmediği sürece kayıptır.
//
//  ═══ SAHTE ACİLİYET YOK ═══════════════════════════════════════════════════
//  Burada geri sayım YOKTUR. "00:00 UTC" bir ROTASYON BEYANIDIR, baskı aracı
//  değil. Nabız atan halka, kırmızı sayaç, "son X saat" dili — hiçbiri yok ve
//  içerik paketinde park sebepleriyle birlikte yazılı.
//
//  ═══ SATILMAZ ═════════════════════════════════════════════════════════════
//  Bu yüzeyde satın alınabilecek öge sayısı SIFIRDIR
//  (`DayLedgerReading.satilikOgeSayisi`). Kota yenileme · hemen bitirme ·
//  seri dondurma · telafi · gün atlama afordansları YASAK ve çekirdek onları
//  ADIYLA reddeder.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış satır varışı: `RDLMotion.reveal` + kademe. YENİ MALİYET SINIFI
//  YOK — aynı satır bugün `HighWaterHall` · `SicilKaidesi` · `KanitRafiView`
//  içinde canlıda koşuyor. Kademe tavanı çekirdekten gelir (6×35 ms = 210 ms)
//  ve Reduce Motion'da gecikme SIFIRDIR: sayılar ilk kareden itibaren doğru.
//  Sayaç tırmanışı ve kota halkası nabzı PARK — cihaz taban ölçümü kırmızı.
//
import SwiftUI

struct DayLedgerView: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var signalVM: SignalViewModel
    @ObservedObject private var seasonVM = HighwayPassViewModel.shared
    @ObservedObject private var dailyVM = DailyChallengeViewModel.shared

    /// Reduce Motion — kayma SIFIRLANIR; opaklık `honest` kapısından geçer.
    @Environment(\.accessibilityReduceMotion) private var azHareket
    /// Tek atışlık varış. `onAppear`de bir kez true olur ve bir daha dönmez.
    @State private var varildi = false
    /// Açıklaması açık olan satırın kimliği — aynı anda EN FAZLA BİR tane.
    @State private var acikAciklama: String?

    // MARK: - Girdi

    /// Ekranın gördüğü tek gerçek. Hiçbir sayı burada hesaplanmaz; `nil`
    /// gelen alan satırı sessizce gizler (çekirdeğin kararı).
    private var girdi: DayLedgerKaynak.Girdi {
        var bayraklar: Set<String> = []
        // Sezon satırları yalnız sunucu "sezon var" derse çizilir. Bayrağı
        // istemci TÜRETMEZ: `available` sunucunun cevabıdır.
        if seasonVM.available { bayraklar.insert("SEASON_ENABLED") }
        let ilerleme = signalVM.signalProgress
        return DayLedgerKaynak.Girdi(
            gunlukZincir: dailyVM.status?.currentChain,
            gunlukZincirHedefi: dailyVM.status?.targetChain,
            hxpKotalari: seasonVM.home?.dailyQuota ?? [],
            haftalikSira: nil,          // PARK-SUNUCU: haftalık sıra ucu bu ekrana bağlı değil
            sezonKademesi: seasonVM.home?.progress?.tier,
            enUzunSeri: ilerleme?.longestStreak,
            enUzunZincir: ilerleme?.longestChainCount,
            enYuksekAps: ilerleme?.bestPeakAps.map { Int($0.rounded(.down)) },
            muhurSayisi: nil,           // PARK-SUNUCU: mühür sayımı ayrı uçtan gelir
            acikBayraklar: bayraklar
        )
    }

    private var tumSatirlar: [DayLedgerKaynak.Cizilecek] { DayLedgerKaynak.cizilecekler(girdi) }
    private var bosMu: Bool { tumSatirlar.isEmpty }
    private var kotaCumlesiGerekli: Bool {
        DayLedgerReading.kotaCumlesiGerekliMi(tumSatirlar.map(\.okuma))
    }

    // MARK: - Gövde

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslikBlogu
                if bosMu {
                    bosDurum
                } else {
                    ForEach(DayLedgerRitim.allCases, id: \.rawValue) { ritim in
                        let satirlar = tumSatirlar.filter { $0.satir.ritim == ritim }
                        if !satirlar.isEmpty {
                            katman(ritim, satirlar: satirlar)
                        }
                    }
                    if kotaCumlesiGerekli { kotaBlogu }
                }
                loreBlogu
            }
            .padding(normalize(12))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi (65) son satırı
            // örtüyordu (ölçüm: karne/probe/dayledger.png). Ölçü
            // `HistoryView` emsalinden; yeni sayı icat edilmedi.
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .pageTitle(DayLedgerMetin.t("dayLedger.title"))
        .onAppear {
            varildi = true
            // Sayılar sunucudan okunur, telefonda hesaplanmaz. Bayat okuma
            // "bugün hiç yapmadın" der ve bu bir YALANDIR.
            dailyVM.fetchIfStale()
            seasonVM.fetchIfStale()
        }
    }

    // MARK: - Başlık

    /// ⚠ `.pageTitle(...)` BU EKRAN SINIFINDA ÇİZİLMİYOR — ölçüldü
    ///   (karne/probe/dayledger.png, 2026-09-12): modifier yalnız `router.pageTitle`e yazar ve onu
    ///   basan `TopNavigatorBar` İTİLEN okuma yüzeylerinde render edilmez.
    ///   Başlık GÖVDEDE; modifier geri dönüşteki üst çubuk için duruyor.
    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(DayLedgerMetin.t("dayLedger.title"))
                .font(.interOlcekli(normalize(20), relativeTo: .title2, weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            // [K] MÜHÜRLÜ — doktrin damgası çevrilmez, TR tablosunda da EN durur.
            Text(DayLedgerMetin.t("dayLedger.mantra"))
                .rdlYazi(.mantra)
                .foregroundStyle(Color.rdlAltinMetin)
                .fixedSize(horizontal: false, vertical: true)

            Text(DayLedgerMetin.t("dayLedger.intro"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - Katman (bir ritim)

    private func katman(_ ritim: DayLedgerRitim, satirlar: [DayLedgerKaynak.Cizilecek]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(DayLedgerMetin.t(ritim.baslikAnahtari))
                    .rdlYazi(.bolum)
                    .foregroundStyle(ritim.doner ? Color.rdlMetin : Color.brandGold)

                // Saat cümlesi bir BEYANDIR, geri sayım değil: ne kadar
                // kaldığını söylemez, ne zaman döndüğünü söyler.
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(DayLedgerMetin.t(ritim.saatAnahtari))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                    // KAYNAK İZİ — günlük dönüm 00:00 UTC (kesim takvimi).
                    if ritim == .gun {
                        SKIzKodu("SZAYXQBK")
                    }
                }
            }

            ForEach(Array(satirlar.enumerated()), id: \.element.id) { indeks, cizilecek in
                defterSatiri(cizilecek)
                    .opacity(varildi ? 1 : 0)
                    .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                    .animation(
                        RDLMotion.honest(RDLMotion.reveal.delay(
                            DayLedgerReading.varisGecikmesi(indeks, reduceMotion: azHareket))),
                        value: varildi
                    )
            }

            // KALICI katmanın beyanı katmanın SONUNDA durur: önce sayılar
            // görülür, sonra o sayıların neden düşmediği söylenir.
            if ritim == .kalici {
                // ÜÇÜNCÜ RİTİM — WHAT REMAINS. İçerik paketinin kendi kararı:
                // "AYNI ekranda bir BÖLÜM, yeni ekran DEĞİL". Dönmeyen saati
                // ayrı bir ekrana taşımak aynı gerçeği iki yerde anlatırdı.
                WhatRemainsSerit()
                    .padding(.top, normalizeHeight(6))

                Text(DayLedgerMetin.t("dayLedger.permanent.claim"))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - Satır

    private func defterSatiri(_ cizilecek: DayLedgerKaynak.Cizilecek) -> some View {
        let ad = DayLedgerMetin.t(cizilecek.satir.adAnahtari)
        let sayi = DayLedgerReading.sayiMetni(cizilecek.okuma) ?? ""
        let acik = acikAciklama == cizilecek.id
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                Text(ad)
                    .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.86))

                Spacer(minLength: normalizeWidth(8))

                // Sayı TEK RAKAM DİLİYLE: kısaltma yok, yuvarlama yok.
                Text(sayi)
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(sayiRengi(cizilecek))

                Button {
                    // Salt okunur bir açıklama — düğme bir şey SATMAZ, açar.
                    // Dokunuş HİSSEDİLİR: satır açılıp kapanıyor, yani oyuncunun
                    // yaptığı gerçek bir durum değişikliği var. İZOLE SES YOK —
                    // bir açıklamayı sesle duyurmak clutter'dır (Y16); tören sesi
                    // kanonik başarım host'unun işidir, bir bilgi satırının değil.
                    hapticFeedback()
                    acikAciklama = acik ? nil : cizilecek.id
                } label: {
                    Image(systemName: "info.circle")
                        .font(.glifOlcekli(normalize(12), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(width: normalizeWidth(44), height: normalizeHeight(44))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(DayLedgerMetin.t("dayLedger.a11y.rowInfo"))
            }
            .frame(minHeight: normalizeHeight(44))

            if acik {
                Text(DayLedgerMetin.t("dayLedger.info.source"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(a11yCumlesi(ad: ad, okuma: cizilecek.okuma))
    }

    /// Sayının rengi — içerik paketinin `token_aynasi.kural` maddesi:
    /// *"brandGold YALNIZ kazanılmış sayının kendisini taşır; kotası dolan
    /// satır SÖNER — sönme bir ceza değil, 'bugünlük bitti' okumasıdır."*
    ///
    /// ⚠ İLK YAZIMDA TERSİ YAPILDI: dolan kota ALTIN yanıyordu, yani
    ///   "bugünlük bitti" bir ÖDÜL rozetine dönüşüyordu. Yasanın yasakladığı
    ///   iddia tam olarak budur; `altin_yasasi_guard` onu yakaladı.
    private func sayiRengi(_ cizilecek: DayLedgerKaynak.Cizilecek) -> Color {
        if cizilecek.satir.ritim == .kalici { return Color.brandGold }
        if cizilecek.okuma.dolu { return Color.rdlSolukIkincil }
        return Color.rdlMetin
    }

    /// VoiceOver cümlesi. Kota DOLDUĞUNDA ayrı cümle okunur: "doldu" tek
    /// başına *"boşuna mı oynuyorum"* dedirtir; cümlenin ikinci yarısı
    /// (koşular sayılmaya devam ediyor) birincisi kadar önemlidir.
    private func a11yCumlesi(ad: String, okuma: DayLedgerOkuma) -> String {
        guard let anahtar = DayLedgerReading.a11yAnahtari(okuma) else { return ad }
        switch okuma {
        case .yok:
            return ad
        case let .kotali(kullanilan, tavan):
            if kullanilan == 0 { return DayLedgerMetin.tf(anahtar, ad) }
            return okuma.dolu
                ? DayLedgerMetin.tf(anahtar, ad, tavan)
                : DayLedgerMetin.tf(anahtar, ad, kullanilan, tavan)
        case let .duz(deger):
            return deger == 0
                ? DayLedgerMetin.tf(anahtar, ad)
                : DayLedgerMetin.tf(anahtar, ad, "\(deger)")
        }
    }

    // MARK: - Kota bloğu (sessiz kaybın sesi)

    /// Bugün DOLAN satırlar. Cümle bunlardan doğar; elle yazılmaz.
    private var dolanlar: [DayLedgerKaynak.Cizilecek] { tumSatirlar.filter { $0.okuma.dolu } }

    private var kotaBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // 🔴 HER DOLAN SATIR KENDİ CÜMLESİNİ YAZAR (2026-09-12).
            //   Eskiden burada TEK ve SABİT bir cümle vardı: metriğin adı
            //   ("OMEGATSU") ve sayıları ("50 of 50") metnin İÇİNE yazılıydı,
            //   ama basılma koşulu "HERHANGİ bir kota doldu" idi. Simülatör
            //   karesinde dolan satır `Daily login 1/1`di ve cümle iki satır
            //   yukarıdaki `Omegatsu complete 0/50` satırıyla ÇELİŞİYORDU.
            //   Ekranın kendi sayısını yalanlaması, hiç cümle olmamasından
            //   kötüdür.
            ForEach(dolanlar) { c in
                if let s = DayLedgerReading.doluSayilari(c.okuma) {
                    Text(DayLedgerMetin.tf("dayLedger.day.capFull",
                                           DayLedgerMetin.t(c.satir.adAnahtari),
                                           s.kullanilan, s.tavan))
                        .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // TESELLİ AYRI CÜMLE, AYRI KAPSAM: yalnız bir HXP satırı
            // dolduğunda doğrudur (kural çekirdekte, sınanabilir).
            if DayLedgerReading.hxpTesellisiGerekliMi(dolanlar.map(\.satir.kimlik)) {
                Text(DayLedgerMetin.t("dayLedger.day.capFull.hxp"))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Tavan OLAY sayar, puan değil — ×2 penceresinde de yerinde durur.
            Text(DayLedgerMetin.t("dayLedger.cap.counts"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - Boş durum (ZERO LAW)

    /// Boş defter bir HATA değildir: henüz yazılmamış bir sayfadır. Cümle
    /// suçlamaz, acele ettirmez ve satacak bir şey önermez.
    private var bosDurum: some View {
        Text(DayLedgerMetin.t("dayLedger.empty"))
            .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
            .foregroundStyle(Color.rdlMetin.opacity(0.62))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .cardStyle()
    }

    // MARK: - Lore

    private var loreBlogu: some View {
        Text(DayLedgerMetin.t("dayLedger.lore"))
            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
            .foregroundStyle(Color.rdlSoluk)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .cardStyle()
    }
}
