//
//  KazanimDolabiView.swift
//  CryptoHighway
//
//  THE PROOF LOCKER — her kapısı camdan bir dolap (2026-09-12 · 21.11).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  `KazanimDolabiCekirdegi` yazıldı, nöbetlendi, mutasyonla sınandı ve içerik
//  paketinin `kalan` satırı tek bir şey diyordu: *"Ekranın kendisi ve
//  navigasyon montajı"*. Yani kural koda indi, oyuncuya inmedi. Dolap bugün
//  diskte duruyordu ve tek bir karosu görünmüyordu.
//
//  ═══ NE ANLATIR ═══════════════════════════════════════════════════════════
//  Üç ray, tek sıra — hepsi KAZANIMLA açılır:
//    · NÖBET   — kırılmayan gün. Hiçbir şey kırılmış bir zinciri geri getirmez.
//    · KAVŞAK  — sezon kademeleri. Ücretsiz şerit GÜNLE ödenir, parayla asla.
//    · MÜHÜR   — haftayı bir Order alır, bir oyuncu değil. Katkı yoksa mühür yok.
//
//  ═══ HER KAPI CAMDAN ══════════════════════════════════════════════════════
//  Kilitli karo SOLUK ÇİZİLMEZ, GİZLENMEZ ve "devre dışı" DEMEZ: tam çizilir,
//  ANAHTARINI yazar, dokunulabilir ve seni onu kazandıracak ekrana götürür.
//  *"Read what opens it before you spend a single day."*
//
//  ═══ SIFIRDA KAZANILMIŞ-GÖRÜNÜM YOK ═══════════════════════════════════════
//  Seri 0 iken dolap BOŞ görünür ama KAPALI görünmez: karoların hepsi tam
//  çizilir ve hepsi anahtarını yazar. Boş durum bir rakam değil bir CÜMLE
//  basar (ZERO LAW).
//
//  ═══ SATILMAZ ═════════════════════════════════════════════════════════════
//  Dolap bir mağaza değil bir TABELADIR: hiçbir karo satın almaya çıkmaz,
//  hepsi kazandıran yüzeye çıkar. Sahiplenilmemiş ödemeli karo HİÇ çizilmez
//  (çekirdeğin kararı) — kilitli karonun yanında duran bir satın alma
//  kısayolu olurdu. Başlıktaki sayaç YALNIZ kanıtı sayar; satın alınan onunla
//  aynı paydada toplanmaz.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış (`RDLMotion.reveal` + kademe), Reduce Motion'da kayma sıfır.
//  Yeni maliyet sınıfı yok.
//
import SwiftUI

struct KazanimDolabiView: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var signalVM: SignalViewModel
    @ObservedObject private var seasonVM = HighwayPassViewModel.shared
    @ObservedObject private var ordersVM = OrdersViewModel.shared

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    // MARK: - Veri

    /// Sezon satırları — sunucunun `SeasonTierDTO` listesinin saf aynası.
    private var sezonSatirlari: [DolapSezonSatiri] {
        (seasonVM.home?.tiers ?? []).map {
            DolapSezonSatiri(kademe: $0.tier,
                             serit: $0.track,
                             alindi: $0.claimed,
                             alinabilir: $0.claimable)
        }
    }

    private var karolar: [DolapKarosu] {
        KazanimDolabi.dolap(
            // 🔴 KAZANILAN GERİ ALINMAZ (2026-09-13). Burası `currentStreak`i
            //    okuyordu: 7 günlük seriyi TAMAMLAMIŞ bir oyuncunun serisi
            //    kırılınca 3. ve 7. gün NÖBET karoları KAZANILMIŞ'tan
            //    KİLİTLİ'ye düşüyordu — dolabın kanıt sayacı da ("3 / 12")
            //    onunla birlikte geriliyordu. Dolap bir DURUM panosu değil
            //    bir KANIT defteridir.
            //    Sunucu bu kuralı zaten yazmış: basamak mührü
            //    `reach = max(longestStreak, newStreak)` ile atılır ve
            //    `@@unique` sayesinde ÖMÜRDE BİR KEZ — "kırılma işareti
            //    silmez, tekrar da açmaz" (mission.progress.service.ts).
            //    Ekran o ölçüyü kullanmıyordu; artık kullanıyor.
            //    (`longestStreak` sunucuda `max(...)` ile yazılır, yani
            //     daima ≥ `currentStreak`; ayrıca max almak gereksiz.)
            seri: signalVM.signalProgress?.longestStreak ?? 0,
            basamaklar: StreakTier.milestones,
            sezonSatirlari: sezonSatirlari,
            xpPerTier: seasonVM.home?.season?.xpPerTier ?? 0,
            // HAM KOD DEĞİL AD: `season_2` bir veritabanı kodudur ve
            // ekranda görüldü (2026-09-12 simülatör karesi). Dönüşüm
            // çekirdekte, saf ve sınanabilir.
            sezonKodu: KazanimDolabi.sezonAdi(seasonVM.home?.season?.code ?? ""),
            // 🔴 `nil` ile `0` AYRI ŞEY: `nil` = oyuncu bir Order'a HİÇ katkı
            // vermemiş (sunucu alanı yalnız `myOrder` varken doldurur),
            // `0` = katkı var ama hafta alınmadı. Çekirdek ikisine AYRI
            // reçete yazar ve "0 sealed" hiç basılmaz.
            muhurSayaci: ordersVM.standings?.me != nil ? (ordersVM.standings?.crests ?? 0) : nil)
    }

    private var sayac: (kazanilmis: Int, toplam: Int) { KazanimDolabi.kanitSayaci(karolar) }

    // MARK: - Gövde

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslikBlogu
                if KazanimDolabi.bos(karolar) { bosDurum }
                ForEach(DolapRayi.allCases, id: \.rawValue) { ray in
                    let rayKarolari = karolar.filter { $0.ray == ray }
                    if !rayKarolari.isEmpty { rayBolumu(ray, rayKarolari) }
                }
                loreBlogu
            }
            .padding(normalize(12))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi (65) son satırı
            // örtüyordu (ölçüm: karne/probe/dayledger.png). Ölçü
            // `HistoryView` emsalinden; yeni sayı icat edilmedi.
            .padding(.bottom, normalizeHeight(64))
        }
        // X60-550b: üst şeritteki sayfa adı da ad olur (Profil · Cüzdan …),
        // alt cümle değil.
        .pageTitle(LockerMetin.t("locker.title"))
        .onAppear {
            varildi = true
            seasonVM.fetchIfStale()
            ordersVM.fetchIfStale()
        }
    }

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // X74: itilen ekranda üst çubuk çizilmez; `.pageTitle` tek başına adı
            // ekrana basmıyordu. Kardeşler (Hunt · RecordHall · Sefer) gibi başlık gövdede.
            Text(LockerMetin.t("locker.title"))
                .font(.interOlcekli(normalize(20), relativeTo: .title2, weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            // Sayaç YALNIZ kanıtı sayar — satın alınan aynı paydaya girmez.
            Text(LockerMetin.tf("locker.counter", sayac.kazanilmis, sayac.toplam))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlAltinMetin)

            Text(LockerMetin.t("locker.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - Ray

    private func rayBolumu(_ ray: DolapRayi, _ rayKarolari: [DolapKarosu]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(LockerMetin.t(kuralAnahtari(ray)))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(Array(rayKarolari.enumerated()), id: \.element.id) { indeks, karo in
                karoSatiri(karo)
                    .opacity(varildi ? 1 : 0)
                    .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                    .animation(
                        RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                        value: varildi)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// Rayın kural cümlesi — her rayın kendi dürüstlük beyanı.
    private func kuralAnahtari(_ ray: DolapRayi) -> String {
        switch ray {
        case .nobet:  return "locker.rail.watch.rule"
        case .kavsak: return "locker.rail.interchange.rule"
        case .muhur:  return "locker.rail.seal.rule"
        }
    }

    // MARK: - Karo

    /// Kilitli karo da DÜĞMEDİR: dokunulur ve kazandıran ekrana götürür.
    /// "Devre dışı" bir karo, kapısı camdan olmayan bir dolap olurdu.
    private func karoSatiri(_ karo: DolapKarosu) -> some View {
        Button {
            hapticFeedback()
            varisaGit(karo.ray)
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(LockerMetin.t(KazanimDolabi.halAnahtari(karo)))
                        .rdlYazi(.satir)
                        .foregroundStyle(karoRengi(karo))
                    Spacer(minLength: normalizeWidth(6))
                    Text(LockerMetin.t(KazanimDolabi.varisAnahtari(karo)))
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }

                // ANAHTAR — kilitli karo da bunu taşır; hedef GİZLENMEZ.
                Text(anahtarCumlesi(karo))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: normalizeHeight(44), alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(LockerMetin.tf("locker.a11y.tile",
                                           LockerMetin.t(KazanimDolabi.halAnahtari(karo)),
                                           LockerMetin.t(KazanimDolabi.varisAnahtari(karo)),
                                           anahtarCumlesi(karo)))
        .accessibilityHint(LockerMetin.t("locker.a11y.hint"))
    }

    /// Reçete cümlesi — argümanları ÇEKİRDEK verir, görünüm uydurmaz.
    private func anahtarCumlesi(_ karo: DolapKarosu) -> String {
        var args: [CVarArg] = []
        if let metin = karo.anahtarMetni { args.append(metin) }
        args.append(contentsOf: karo.anahtarSayilari.map { $0 as CVarArg })
        return args.isEmpty
            ? LockerMetin.t(karo.anahtarAnahtari)
            : String(format: LockerMetin.t(karo.anahtarAnahtari), arguments: args)
    }

    /// Karo rengi — çekirdeğin token kararının aynası. Altın YALNIZ kanıtta;
    /// satın alınan kervan sarısı, kilitli sönük.
    private func karoRengi(_ karo: DolapKarosu) -> Color {
        switch karo.hal {
        case .kazanilmis:   return Color.brandGold
        case .satinAlinmis: return Color.kervanAltini
        case .kilitli:      return Color.brandMuted
        }
    }

    /// Karo, onu KAZANDIRAN yüzeye çıkar — mağazaya değil.
    private func varisaGit(_ ray: DolapRayi) {
        switch ray {
        case .nobet:  router.pushSignal()
        case .kavsak: router.pushHighwayPass()
        case .muhur:  router.pushOrderHub()
        }
    }

    // MARK: - Boş durum + lore

    /// ZERO LAW — rakam değil KELİME. "0 kazanıldı" yazmak, kımıldamamış bir
    /// sayacı kımıldamış göstermektir.
    private var bosDurum: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(LockerMetin.t("locker.empty.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin.opacity(0.72))
            Text(LockerMetin.t("locker.empty.body"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    private var loreBlogu: some View {
        Text(LockerMetin.t("locker.lore"))
            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
            .foregroundStyle(Color.rdlSoluk)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .cardStyle()
    }
}
