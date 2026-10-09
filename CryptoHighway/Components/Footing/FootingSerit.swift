//
//  FootingSerit.swift
//  CryptoHighway
//
//  THE FOOTING — tek satırlık dizilim şeridi (2026-09-11 · 21.6).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  `FootingCore` 2026-09-11'de yazıldı, nöbetlendi, mutasyonla sınandı — ve
//  kendi klasörü dışından HİÇ çağrılmadı. Oyuncu her seansta altı kuşanma
//  konumunu elleriyle yeniden kuruyor ve o emeğin hiçbir izi kalmıyordu.
//  Bu dosya o emeği bir NESNEYE çevirir: oyuncunun kendi yazdığı dizilim.
//
//  ═══ ÇARPAN YOK — YAPISAL OLARAK ══════════════════════════════════════════
//  `Footing` yapısında stat/bonus/çarpan alanı YOKTUR. Dizilim yalnız
//  HATIRLAR, KALDIRMAZ. Bir alan olsaydı "düzeni satın al, skoru al" kapısı
//  açılırdı; alan olmadığı için o kapı kapalıdır ve bu ekran da onu açamaz.
//
//  ═══ 🔴 SESSİZ KAYIP KAPISI ═══════════════════════════════════════════════
//  SET tek dokunuştur — ANCAK üzerindeki mevcut parçalardan biri hiçbir
//  dizilimde YAZILI DEĞİLSE araya bir onay girer ve KAÇ parçanın kaybolacağı
//  SÖYLENİR. Yazılmamış bir emeği tek dokunuşla silmek ağırlık merdiveninin
//  birinci maddesidir (para/hak SÖYLENMEDEN kaybediliyor). Bu bir sürtünme
//  EKLEMESİ değil, bir kaybın SÖYLENMESİDİR.
//
//  ═══ EKSİK PARÇA KAZANIMA ÇIKAR ═══════════════════════════════════════════
//  Elden çıkmış parça için MAĞAZA yolu yoktur (`MissingRoute` tek case'dir ve
//  `.store` eklenemez). Yuva BOŞ görünür ve tek yol LFA'dır.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  SIFIR animasyon — cihaz taban ölçümü KIRMIZI, ölçülmemiş maliyet eklenmez
//  (`ÖLÇÜM BORCU`).
//
import SwiftUI

struct FootingSerit: View {
    /// Hangi alanın sayfasındayız — şerit iki sayfada da AYNIDIR, yalnız
    /// "şu an üzerinde olan" okuması alana göre değişir.
    let alan: FootingField

    @EnvironmentObject private var lfaVM: LFAViewModel
    @EnvironmentObject private var signalVM: SignalViewModel

    // Ölçekli tipografi ORTAM OKUMASI ister; okunmazsa punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    /// Reduce Motion — kayma SIFIRLANIR; opaklık `honest` kapısından geçer.
    @Environment(\.accessibilityReduceMotion) private var azHareket
    /// Tek atışlık varış. `onAppear`de bir kez true olur ve bir daha dönmez —
    /// tekrar YOK, durdurulacak döngü YOK.
    @State private var varildi = false


    @State private var yazilanlar: [(ordinal: Int, footing: Footing)] = []
    @State private var adYaziliyor = false
    @State private var taslakAd = ""
    @State private var yazilacakOrdinal = 1
    @State private var onayBekleyen: (ordinal: Int, plan: FootingSetPlan)?
    @State private var tasiOnayi: (ordinal: Int, plan: FootingSetPlan)?
    @State private var sonuc: String?

    // MARK: - Kilit kapıları

    /// FOOTING I — tamamlanmış zincir eşiği. Eşik uydurulmadı, deponun kendi
    /// kalibre ettiği veteran eşiğinden (GILD_THRESHOLD) ödünç alındı.
    private var kapiI: FootingGate? {
        FootingGate(channel: FootingChannels.chainChannel,
                    threshold: FootingChannels.chainThreshold,
                    // Okunmadıysa nil — `FootingGate.progress` nil'i "ölçülemiyor"
                    // diye çizer (FOOTING II emsali); "0 / N" uydurulmaz.
                    progress: signalVM.signalProgress?.longestChainCount)
    }

    /// FOOTING II — haftalık sıralama dilimi.
    ///
    /// ⚠ `progress: nil` — SAYI YOK, SIFIR DEĞİL. Haftalık sıra ucu bu
    ///   yüzeye bağlı değil; eskiden burada `0` yazılıydı ve ekran HERKESE
    ///   `0 / 100` gösteriyordu (ölçüm: karne/probe/equip.png, 2026-09-12).
    ///   Uç bağlandığı gün buraya gerçek sıra girer; o güne kadar oyuncuya
    ///   uydurma bir ilerleme gösterilmez. Kilit ŞARTI yazılı kalır.
    private var kapiII: FootingGate? {
        FootingGate(channel: FootingChannels.rankChannel,
                    threshold: FootingChannels.rankThreshold,
                    progress: nil)
    }

    private func kapi(_ ordinal: Int) -> FootingGate? { ordinal == 1 ? kapiI : kapiII }

    // MARK: - Şu anki hâl

    /// Şu an kuşanılmış konumlar → userItemId. İki alan AYRI okunur; bir
    /// dizilim altı yuvanın tamamını taşır ama her sayfa kendi yarısını bilir.
    private var uzerindeki: [FootingBerth: String] {
        var harita: [FootingBerth: String] = [:]
        for item in lfaVM.equippedItems {
            if let s = item.equippedSlot, let b = FootingBerth(field: .lfa, slot: s) {
                harita[b] = item.id
            }
        }
        for item in lfaVM.cryptoEquippedItems {
            if let s = item.equippedSlot, let b = FootingBerth(field: .crypto, slot: s) {
                harita[b] = item.id
            }
        }
        return harita
    }

    /// Sahip olunan userItemId kümesi — kurma hükmünün sahiplik kapısı.
    private var sahipOlunan: Set<String> {
        Set(lfaVM.equippedItems.map(\.id)).union(lfaVM.cryptoEquippedItems.map(\.id))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            baslikBlogu
            // VARIŞ — tek atış, opaklık; iki satır 35 ms arayla gelir.
            ForEach(Array([1, 2].enumerated()), id: \.element) { indeks, ordinal in
                satir(ordinal)
                    .opacity(varildi ? 1 : 0)
                    .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                    .animation(
                        RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                        value: varildi
                    )
            }
            if let sonuc {
                Text(sonuc)
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            mantraSatiri
        }
        .padding(normalize(12))
        .cardStyle()
        .onAppear {
            yazilanlar = FootingStore.yazilanlar()
            varildi = true
        }
        // 🔴 SESSİZ KAYIP ONAYI — `confirmationDialog`, sistem `alert`i DEĞİL.
        // Depo alert'ten tek yönlü geri çekiliyor (`rdl_alert_guard`): oyuncu
        // karar anında markasız bir iOS kutusu görmemeli. Yıkıcı onayın doğru
        // biçimi eylemi ADIYLA yazan bir seçim sayfasıdır.
        .confirmationDialog(FootingMetin.t("footing.set.confirm.title"),
                            isPresented: Binding(get: { onayBekleyen != nil },
                                                 set: { if !$0 { onayBekleyen = nil } }),
                            titleVisibility: .visible) {
            Button(FootingMetin.t("footing.set.confirm.cta"), role: .destructive) {
                if let b = onayBekleyen { uygula(b.plan) }
                onayBekleyen = nil
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) { onayBekleyen = nil }
        } message: {
            // NE KAYBEDİLECEĞİ SAYIYLA yazılır — "bazı parçalar" demek
            // kaybı söylemek değil, örtmektir.
            Text(FootingMetin.tf("footing.set.confirm.body",
                                 onayBekleyen?.plan.replacesUnwritten ?? 0))
        }
        // TAŞIMA da bir KURMADIR ve aynı sessiz kayıp kapısından geçer:
        // öbür alanda üzerinde olan yazılmamış bir parçayı siliyorsa bu
        // SÖYLENİR. Tek fark hedefin karşı alan olması.
        .confirmationDialog(FootingMetin.t("footing.carry"),
                            isPresented: Binding(get: { tasiOnayi != nil },
                                                 set: { if !$0 { tasiOnayi = nil } }),
                            titleVisibility: .visible) {
            Button(FootingMetin.t("footing.set"), role: .destructive) {
                if let t = tasiOnayi { uygula(t.plan, yalnizKarsiAlan: true) }
                tasiOnayi = nil
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) { tasiOnayi = nil }
        } message: {
            Text(FootingMetin.tf("footing.set.confirm.body",
                                 tasiOnayi?.plan.replacesUnwritten ?? 0))
        }
    }

    // MARK: - Başlık

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(FootingMetin.t("footing.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin)

            Text(FootingMetin.t("footing.subtitle"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Bir dizilim satırı

    @ViewBuilder
    private func satir(_ ordinal: Int) -> some View {
        if let kapi = kapi(ordinal), !FootingCore.isUnlocked(kapi) {
            kilitliSatir(ordinal, kapi)
        } else if let yazili = yazilanlar.first(where: { $0.ordinal == ordinal })?.footing {
            yaziliSatir(ordinal, yazili)
        } else if adYaziliyor && yazilacakOrdinal == ordinal {
            adAlani(ordinal)
        } else {
            bosSatir(ordinal)
        }
    }

    /// KİLİTLİ — şart ADIYLA ve ilerlemeyle yazılır. "Yakında" denmez.
    private func kilitliSatir(_ ordinal: Int, _ kapi: FootingGate) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "lock.fill")
                .font(.glifOlcekli(normalize(11), relativeTo: .caption2, weight: .semibold))
                .foregroundStyle(Color.brandMuted.opacity(0.7))
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(ordinal == 1
                     ? FootingMetin.cogul("footing.locked.I", kapi.threshold)
                     : FootingMetin.tf("footing.locked.II", kapi.threshold))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
                // ÖLÇÜLMEYEN İLERLEME BASILMAZ — `nil` ile `0` AYRI şeylerdir.
                if let ilerleme = kapi.progress {
                    Text(FootingMetin.tf("footing.locked.progress", ilerleme, kapi.threshold))
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FootingMetin.tf(
            "footing.a11y.locked",
            ordinal == 1 ? FootingMetin.cogul("footing.locked.I", kapi.threshold)
                         : FootingMetin.tf("footing.locked.II", kapi.threshold),
            kapi.progress ?? 0, kapi.threshold))
    }

    /// YAZILI — ad · parça sayısı · eksik sayısı · SET düğmesi.
    private func yaziliSatir(_ ordinal: Int, _ footing: Footing) -> some View {
        let plan = FootingCore.plan(
            footing: footing,
            owned: sahipOlunan,
            currentlyEquipped: uzerindeki,
            writtenElsewhere: FootingStore.baskaDizilimlerdeYazili(disinda: ordinal))
        return HStack(spacing: normalizeWidth(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                // Oyuncunun kendi yazdığı ad — çevrilmez, olduğu gibi basılır.
                Text(verbatim: footing.name)
                    .rdlYazi(.bolum)
                    .foregroundStyle(Color.rdlAltinMetin)
                    .lineLimit(1)
                if plan.missingCount > 0 {
                    Text(FootingMetin.t("footing.piece.missing"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            Spacer(minLength: 0)
            Button {
                // ÜÇ DUYU: kurmak bir karardır, parmakta duyulur.
                HapticManager.fire(.soft)
                if plan.needsConfirm {
                    onayBekleyen = (ordinal, plan)
                } else {
                    uygula(plan)
                }
            } label: {
                Text(FootingMetin.t("footing.set"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.inkOnGold)
                    .padding(.horizontal, normalizeWidth(12))
                    .frame(minHeight: 44)
                    .background(Capsule().fill(Color.brandGold))
                    .skTekSatir()
            }
            .buttonStyle(LFAPressStyle())

            // CARRY OVER — yalnız ÖBÜR alanda kurulacak parça VARSA çizilir.
            // Karşı yarısı boş bir dizilim için düğme göstermek, basıldığında
            // hiçbir şey yapmayan bir kapı olurdu.
            if karsiAlandaKurulacak(footing) > 0 {
                Button {
                    HapticManager.fire(.soft)
                    tasiOnayi = (ordinal, plan)
                } label: {
                    Text(FootingMetin.t("footing.carry"))
                        .rdlYazi(.eylem)
                        .foregroundStyle(Color.rdlAltinMetin)
                        .padding(.horizontal, normalizeWidth(8))
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(FootingMetin.cogul("footing.a11y.row", footing.name,
                                            plan.setCount, plan.missingCount))
    }

    /// BOŞ — henüz yazılmamış. Dört parça: glif · başlık · SEBEP · kapı.
    private func bosSatir(_ ordinal: Int) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(8)) {
            Image(systemName: "square.and.pencil")
                .font(.glifOlcekli(normalize(12), relativeTo: .caption2, weight: .light))
                .foregroundStyle(Color.brandMuted.opacity(0.6))
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(FootingMetin.t("footing.empty.title"))
                    .rdlYazi(.bolum)
                    .foregroundStyle(Color.brandMuted)
                Text(FootingMetin.t("footing.empty.body"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    HapticManager.fire(.soft)
                    yazilacakOrdinal = ordinal
                    taslakAd = FootingCore.defaultName(forOrdinal: ordinal)
                    adYaziliyor = true
                } label: {
                    // 🔴 ALTIN KAPSÜL, PLAY İLE YARIŞIYORDU (indeks:21.200)
                    //    Kare `karne/probe/equip.png`: ekranda İKİ dolu
                    //    kapsül vardı — PLAY (mint) ve bu (altın) — oysa
                    //    LFAGame.swift'in kendi yorumu *"PLAY bu ekranın TEK
                    //    birincil eylemi kalır"* diyor. Kural vardı, yarım
                    //    uygulanmıştı: iki dolu kapsül iki birincil demektir
                    //    ve o ekranın hiyerarşisi yoktur.
                    //    ⚠ Üstelik altın bu oyunda PARA rengidir; "dizilimini
                    //    yaz" ne harcar ne kazandırır — renk yalan söylüyordu.
                    Text(FootingMetin.t("footing.write"))
                        .rdlTus(.ikincil)
                }
                .buttonStyle(LFAPressStyle())
            }
            Spacer(minLength: 0)
        }
    }

    /// AD ALANI — SATIR İÇİ, modal DEĞİL. Sözleşmenin akışı zaten budur:
    /// WRITE (1) → alan dürüst varsayılanla açılır → CONFIRM (1). Modal
    /// ekranı değiştirirdi; oyuncu neyi adlandırdığını göremezdi.
    ///
    /// Alan BOŞ DOĞMAZ: boş alan "bir şey yapman lazım" der ve oyuncu ne
    /// yapacağını bilmez; dolu alan "istersen değiştir" der.
    private func adAlani(_ ordinal: Int) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            TextField(FootingCore.defaultName(forOrdinal: ordinal), text: $taslakAd)
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .foregroundStyle(Color.rdlMetin)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .padding(.horizontal, normalizeWidth(8))
                .frame(minHeight: 44)
                .background(RoundedRectangle(cornerRadius: normalize(8))
                    .fill(Color.colorBlack.opacity(0.25)))

            Text(FootingMetin.t("footing.write.hint"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: normalizeWidth(8)) {
                Button {
                    HapticManager.fire(.soft)
                    yazmayiBitir()
                } label: {
                    // 🔴 ALTIN KAPSÜL, PLAY İLE YARIŞIYORDU (indeks:21.200)
                    //    Kare `karne/probe/equip.png`: ekranda İKİ dolu
                    //    kapsül vardı — PLAY (mint) ve bu (altın) — oysa
                    //    LFAGame.swift'in kendi yorumu *"PLAY bu ekranın TEK
                    //    birincil eylemi kalır"* diyor. Kural vardı, yarım
                    //    uygulanmıştı: iki dolu kapsül iki birincil demektir
                    //    ve o ekranın hiyerarşisi yoktur.
                    //    ⚠ Üstelik altın bu oyunda PARA rengidir; "dizilimini
                    //    yaz" ne harcar ne kazandırır — renk yalan söylüyordu.
                    Text(FootingMetin.t("footing.write"))
                        .rdlTus(.ikincil)
                }
                .buttonStyle(LFAPressStyle())

                Button {
                    // Vazgeçmek de bir karardır ve parmakta duyulur. Mühürle
                    // susturmak yerine his veriliyor: muafiyet cırcırı yalnız
                    // DÜŞER, bir yenisi bedava doğmaz.
                    HapticManager.fire(.soft)
                    adYaziliyor = false
                } label: {
                    Text(AppLocale.t("common.cancel"))
                        .rdlYazi(.eylem)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.horizontal, normalizeWidth(8))
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Bu dizilimin ÖBÜR alanında kaç parça kurulabilir.
    ///
    /// Sıfırsa CARRY OVER çizilmez: basıldığında hiçbir şey yapmayan bir
    /// düğme bir kapı değil bir vaattir.
    private func karsiAlandaKurulacak(_ footing: Footing) -> Int {
        let karsi: FootingField = (alan == .lfa) ? .crypto : .lfa
        return footing.pieces.filter { $0.key.field == karsi && sahipOlunan.contains($0.value) }.count
    }

    /// Mantra — satın alınmaz, dizilim yazıldığında görünür.
    private var mantraSatiri: some View {
        Text(yazilanlar.isEmpty
             ? FootingMetin.t("footing.mantra.neverStands")
             : FootingMetin.t("footing.mantra.remembers"))
            .rdlYazi(.mantra)
            .foregroundStyle(Color.rdlSolukIkincil)
    }

    // MARK: - Eylemler

    /// Yazma — oyuncunun ÜZERİNDE OLAN altı parçası olduğu gibi kaydedilir.
    /// Oyun hiçbir şey seçmez; yalnız o anki duruşu yazar.
    private func yazmayiBitir() {
        let ad = taslakAd.trimmingCharacters(in: .whitespacesAndNewlines)
        let footing = Footing(
            name: ad.isEmpty ? FootingCore.defaultName(forOrdinal: yazilacakOrdinal) : ad,
            pieces: uzerindeki)
        FootingStore.yaz(footing, ordinal: yazilacakOrdinal)
        yazilanlar = FootingStore.yazilanlar()
        adYaziliyor = false
        sonuc = FootingMetin.t("footing.mantra.wrote")
    }

    /// Kurma — hüküm ÇEKİRDEKTEN gelir, bu fonksiyon yalnız uygular.
    /// Eksik parça için yuva BOŞ bırakılır: uydurma bir şey kuşanılmaz.
    /// - Parameter yalnizKarsiAlan: CARRY OVER'da yalnız ÖBÜR alanın yuvaları
    ///   kurulur. Bulunduğun alanı da kurmak, "taşı" düğmesini sessizce bir
    ///   "her şeyi kur" düğmesine çevirirdi — oyuncunun basmadığı bir eylem.
    private func uygula(_ plan: FootingSetPlan, yalnizKarsiAlan: Bool = false) {
        let karsi: FootingField = (alan == .lfa) ? .crypto : .lfa
        for (berth, itemId) in plan.toSet {
            if yalnizKarsiAlan && berth.field != karsi { continue }
            switch berth.field {
            case .lfa:    lfaVM.equipItem(userItemId: itemId, slot: berth.slot)
            case .crypto: lfaVM.equipCryptoItem(userItemId: itemId, slot: berth.slot)
            }
        }
        // SONUÇ SÖYLENİR: kaç parça kuruldu, kaç yuva boş kaldı. Sessiz bir
        // "tamam" kısmi başarıyı tam başarı gibi gösterirdi.
        sonuc = plan.isComplete
            ? FootingMetin.cogul("footing.result.full", plan.setCount)
            : FootingMetin.tf("footing.result.partial",
                              plan.setCount, FootingLayout.berthCount, plan.missingCount)
    }
}
