//
//  ProvingLedgerView.swift
//  CryptoHighway
//
//  THE PROVING (SINANMA DEFTERİ) — gösterilen sayının ekranı (2026-09-12).
//
//  ═══ TEZ ══════════════════════════════════════════════════════════════════
//  Oyun oyuncuya bir sayı söylüyor: *"bu denemede şansın %25."* O sayı bugüne
//  kadar söyleniyor, zar atılıyor ve ATILIYORDU. Bu ekran tek bir cümlenin
//  zeminidir: **"bana %25 dendi; kırk deneme yaptım, yedisi tuttu."**
//
//  ═══ BU EKRAN BİR ŞİKÂYET DEFTERİ DEĞİL ═══════════════════════════════════
//  Burada "kötü şans" yok, "telafi" yok, "acıma" yok. Gösterilen oran ile
//  yaşanan oran yan yana durur ve ikisi uyuşuyorsa ekran bunu SÖYLER. Oyunun
//  kendi dürüstlüğünü sınadığı yer burasıdır.
//
//  ═══ KÜÇÜK N YÜZDE BASMAZ ═════════════════════════════════════════════════
//  Dört denemede ilan edilen %25'in HİÇ tutmama olasılığı %31,64'tür — o
//  sayıda bir yüzde ölçüm değil GÜRÜLTÜDÜR. Merdivenin ilk basamağı ham sayı
//  basar ve sebebini yazar. Kararı SUNUCU verir (`yuzdeGoster`); bu görünüm
//  eşiği yeniden hesaplamaz.
//
//  ═══ İKİ ÖLÇEK TEK ORTALAMAYA GİRMEZ ══════════════════════════════════════
//  Reforge'un gösterdiği bir OLASILIK, Terminal'in gösterdiği bir FİYAT
//  EŞİĞİdir. Alt toplam yalnız oranları toplar ve bunu ekranda söyler
//  (`proving.foot.scope`).
//
//  ═══ GEÇMİŞ UYDURULMAZ ════════════════════════════════════════════════════
//  Defter yalnız AÇILDIĞI GÜNDEN sonrasını bilir ve tarihini yazar
//  (`proving.opened.on`). Geriye dönük satır, "o an sana şu oran gösterildi"
//  cümlesini yalan yapardı.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış (`RDLMotion.reveal` + kademe), Reduce Motion'da kayma sıfır.
//  YENİ HAREKET SINIFI YOK: kare bütçesi bugün ölçüldü ve KIRMIZI (bellek
//  114 MB üstünde takılma 3,4 kat) — ölçülmemiş maliyet eklenmez.
//
import SwiftUI

struct ProvingLedgerView: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @ObservedObject private var vm = ProvingViewModel.shared

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    private var okuma: ProvingOkumasi? { vm.okuma }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                ekranBasligi
                if let hata = vm.hataMesaji { hataBlogu(hata) }
                // 🔴 OKUMA OLMASA DA EKRAN KONUŞUR. Eski hâlde gövdenin
                //    TAMAMI `if let okuma` içindeydi: okuma düşünce ya da
                //    henüz gelmeyince oyuncu BOŞ BİR SİYAHLIK görüyordu —
                //    nereye geldiğini bile bilmeden. Kapsam cümlesi ve
                //    mantralar VERİDEN BAĞIMSIZDIR; onlar her hâlde durur.
                if okuma == nil { kapsamBlogu }
                if let o = okuma {
                    acilisBlogu(o).modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 0))
                    if o.deneme == 0 {
                        bosBlok.modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 1))
                    } else {
                        altToplam(o).modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 1))
                        kapsamBlogu.modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 2))
                        if !o.yuzdeGoster {
                            kucukNBlogu.modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 3))
                        }
                        satirListesi(o).modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 4))
                    }
                }
                // 🔴 DÜŞÜŞ BANDI OKUMAYA BAĞLI DEĞİLDİR ve öyle olmamalıydı:
                //    kendi kaynağı var (`vm.dususler` ← terminal ucu). Eski
                //    hâlde `if let okuma` içindeydi, yani DENEME defteri
                //    düşünce DÜŞÜŞ satırları da kayboluyordu — birbirinden
                //    bağımsız iki ölçek, tek arızada birlikte susuyordu.
                dususBandi.modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 5))
                mantraBlogu.modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 6))
            }
            .padding(normalize(12))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi son satırı örterdi.
            // Ölçü kardeş defterlerden (AV DEFTERİ); yeni sayı icat edilmedi.
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .pageTitle(ProvingMetin.t("proving.title"))
        .onAppear {
            varildi = true
            vm.okuIfStale()
        }
    }

    // MARK: - Başlık

    /// ⚠ `.pageTitle(...)` BU EKRAN SINIFINDA ÇİZİLMİYOR — ölçüldü
    ///   (`karne/probe/proving.png`, 2026-09-12): modifier `router.pageTitle`e
    ///   yazar ve onu basan `TopNavigatorBar` İTİLEN okuma yüzeylerinde render
    ///   edilmez. Aynı ölçüm kardeş dosyada (HuntLedgerView) ZATEN yazılıydı ve
    ///   ben okumadan aynı kusuru ürettim. Başlık GÖVDEDE; modifier geri
    ///   dönüşteki üst çubuk için duruyor.
    private var ekranBasligi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(ProvingMetin.t("proving.title"))
                .font(.interOlcekli(normalize(20), relativeTo: .title2, weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(ProvingMetin.t("proving.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // [K] DOKTRİN DAMGASI — iki dilde de EN kalır.
            Text(ProvingMetin.t("proving.mantra.rate"))
                .rdlYazi(.mantra)
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, normalizeHeight(4))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Açılış tarihi (geçmiş uydurulmaz)

    @ViewBuilder
    private func acilisBlogu(_ o: ProvingOkumasi) -> some View {
        if let acilis = o.acilisTarihi {
            Text(ProvingMetin.tf("proving.opened.on", gunYazisi(acilis)))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(normalize(12))
                .cardStyle()
        }
    }

    // MARK: - Alt toplam — GÖSTERİLEN ve SENİN

    private func altToplam(_ o: ProvingOkumasi) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(ProvingMetin.t("proving.foot.title"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .bold))
                // 🔴 ALTIN YALNIZ KANIT KADEMESİNDE. Kararı SUNUCU verir
                //    (`kanitDili`); "kazanılan ile satın alınan aynı görsel
                //    dili paylaşmaz" hükmü burada da geçerlidir ve bu bir
                //    KAZANIMDIR: yetmiş üç deneme yürünerek birikir.
                .foregroundStyle(o.kanitDili ? Color.brandGold : Color.brandCyan)
            Text(kademeCumlesi(o))
                .font(.interOlcekli(normalize(13), relativeTo: .subheadline, weight: .medium))
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// Merdiven cümlesini SUNUCUNUN seçtiği kademeden kurar.
    ///
    /// ⚠ EŞİK BURADA YENİDEN HESAPLANMAZ: hangi cümlenin basılacağına sunucu
    ///   karar verdi (`kademe.kimlik`). İstemci kendi eşiğini tutsaydı, iki
    ///   merdiven bir gün ayrışır ve oyuncu "kanıt" derken sunucu "okuma"
    ///   diyordu olurdu.
    private func kademeCumlesi(_ o: ProvingOkumasi) -> String {
        let son = o.kademe.kimlik.split(separator: ".").last.map(String.init) ?? "ham"
        let anahtar = "proving.foot.\(son)"
        guard o.yuzdeGoster,
              let gosterilen = o.gosterilen,
              let senin = o.senin,
              let bant = o.bantPuan
        else {
            // Ham kademe: yüzde YOK, ham sayı ve sebebi.
            return ProvingMetin.cogul("proving.foot.ham", o.deneme, o.karsilik)
        }
        return ProvingMetin.cogul(
            anahtar,
            Int(gosterilen.rounded()), Int(senin.rounded()), o.deneme, Int(bant.rounded()))
    }

    // MARK: - SATIRLAR — defterin kendisi

    /// Her satır O AN GÖSTERİLEN oranı yanında taşır.
    ///
    /// ⚠ ORAN YENİDEN BİÇİMLENMEZ: sunucu dizeyi `Decimal(7,4)` kolonundan
    ///   olduğu gibi gönderir ve ekran onu olduğu gibi basar. Bir `Double`
    ///   dönüşümü + yeniden biçimleme, defterin TEK işini riske atardı.
    private func satirListesi(_ o: ProvingOkumasi) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            ForEach(o.satirlar.prefix(SATIR_TAVANI)) { satir in
                HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                    Text(gunYazisi(satir.tarih))
                        .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                    Text(oranYazisi(satir.gosterilenOran))
                        .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.85))
                    Spacer(minLength: normalize(4))
                    // SONUÇ HAM KOD DEĞİL CÜMLEDİR: "true/false" bir defter dili değildir.
                    Text(ProvingMetin.t(satir.tuttu
                        ? "proving.result.answered" : "proving.result.unanswered"))
                        .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .bold))
                        // 🔴 ALTIN YOK: tutan bir deneme bir KAZANIM DEĞİL bir
                        //    SONUÇTUR. Altını buraya koymak, şansı başarı gibi
                        //    göstermek olurdu.
                        .foregroundStyle(satir.tuttu ? Color.brandCyan : Color.brandMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if o.kirpildi {
                // SESSİZ KIRPMA SAYIYI YALAN YAPAR — kırpıldıysa SÖYLENİR.
                Text(ProvingMetin.t("proving.mantra.line"))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// Fiyat — `TrueScale` ile, KISALTMASIZ (FACT sayılar kısaltılmaz).
    private func fiyat(_ d: Decimal) -> String {
        TrueScale.exactMoney(NSDecimalNumber(decimal: d).doubleValue, dil: AppLocale.paraDili)
    }

    /// İLAN EDİLEN ile GERÇEKLEŞEN arasındaki mesafe.
    ///
    /// ⚠ SIFIR OLMAK ZORUNDA DEĞİL ve sıfır olmaması bir KUSUR DEĞİLDİR:
    ///   dolum, seviyenin KENDİSİNİ değil seviyeyi GEÇEN tick'i alır ve bu
    ///   kural yayınlıdır. Defter o kuralı DOĞRULAR, suçlamaz.
    private func mesafeYazisi(_ satir: ReckoningRow) -> String {
        guard let mesafe = satir.distanceFromDeclared else { return "—" }
        let yuzde = NSDecimalNumber(decimal: mesafe).doubleValue * 100
        return ProvingMetin.tf("proving.file.drift", SKSayi.bps(yuzde * 100, dil: AppLocale.paraDili, hane: 2...2))   // EN 0.12% · TR %0,12
    }

    /// Oranı OLDUĞU GİBİ basar; yalnız kuyruk sıfırları kırpılır (98,9252 → 98,9252
    /// · 100,0000 → 100). Yuvarlama YOKTUR.
    private func oranYazisi(_ ham: String) -> String {
        var s = ham
        if s.contains(".") {
            while s.hasSuffix("0") { s.removeLast() }
            if s.hasSuffix(".") { s.removeLast() }
        }
        // Yuvarlama yok, yalnız ayraç ve `%`ın yeri dile göre (KARAR 52 i):
        // EN `98.9252%` · TR `%98,9252`. Eski hâl EN'de de `%98.9252` basıyordu.
        let dil = AppLocale.paraDili
        return SKSayi.yuzdeYeri(dil == .tr ? s.replacingOccurrences(of: ".", with: ",") : s, dil: dil)
    }

    // MARK: - Kapsam — iki ölçek tek ortalamaya girmez

    private var kapsamBlogu: some View {
        Text(ProvingMetin.t("proving.foot.scope"))
            .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
            .foregroundStyle(Color.rdlMetin.opacity(0.58))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .cardStyle()
    }

    // MARK: - Küçük n — sayı gürültüyse söylenir

    private var kucukNBlogu: some View {
        Text(ProvingMetin.tf("proving.why.small", ProvingSabitleri.kucukNOran))
            .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
            .foregroundStyle(Color.brandMuted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .cardStyle()
    }

    // MARK: - Boş durum — ZERO LAW: kanıt uydurmaz, özür dilemez

    private var bosBlok: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(ProvingMetin.t("proving.empty.body"))
                .font(.interOlcekli(normalize(13), relativeTo: .subheadline, weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
            // ⚠ DÜŞÜŞ CÜMLESİ BURADAN ÇIKARILDI (2026-09-12 simülatör karesi):
            //   bu blok DENEME defteri boşken çizilir ve "No falls recorded"
            //   diyordu — hemen ALTINDA on dokuz düşüş satırı dururken.
            //   Kendi ekranıyla çelişen bir kart, oyuncunun okuduğu her sayıya
            //   gölge düşürür. Düşüşün boş hâli KENDİ bandında (`dususBosDurum`).
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    // MARK: - DÜŞÜŞ BANDI — defterin ikinci yarısı

    /// Düşüş satırları: ilan edilen seviye ile gerçekleşen kapanış yan yana.
    ///
    /// 🔴 ORTALAMAYA GİRMEZ ve bu ekranda YAZILI (`proving.foot.scope`): bir
    ///    likidasyon eşiği bir FİYATTIR, bir olasılık değil. İki ölçek tek
    ///    ortalamaya sokulursa "%X gösterildi, %Y yaşadın" cümlesi ANLAMSIZ
    ///    olur ([[feedback_olcek_sessiz_yuvarlar]]).
    ///
    /// 🔴 KAPSAM ÇEKİRDEĞİN: `MANUAL` kapanış burada YOKTUR — kendi elinle
    ///    kapattığın bir pozisyon bir düşüş değildir ve ekran bunu söyler.
    @ViewBuilder
    private var dususBandi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(ProvingMetin.t("proving.kind.fall"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .bold))
                // ALTIN YOK: bir düşüş bir kazanım değildir.
                .foregroundStyle(Color.brandMuted)

            if let hata = vm.dususHatasi {
                // "Hiç düşüş yok" ile "okuyamadım" AYNI ŞEKLE sahip olamaz.
                Text(hata)
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlZararCH)
                    .fixedSize(horizontal: false, vertical: true)
            } else if vm.dususler.isEmpty {
                // BOŞ DURUM KENDİ SEMBOLÜNDE: `.isEmpty` dalının içine çizilen
                // bir gövdeyi dört-parça yasası HİÇ GÖREMEZ (nöbet ölçüyor).
                dususBosDurum
            } else {
                ForEach(vm.dususler.prefix(SATIR_TAVANI)) { satir in
                    VStack(alignment: .leading, spacing: normalizeHeight(0)) {
                        // Üst satır YALNIZ sembol: tarih ve sonuç aşağıdaki
                        // gramerin İÇİNDE zaten var; iki kez basmak tekrardı.
                        Text(verbatim: satir.symbol)
                            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .bold))
                            .foregroundStyle(Color.rdlMetin.opacity(0.8))

                        // 🔴 GRAMER BİLDİRİMİN: "%1$@ · threshold %2$@ ·
                        //    closed at %3$@ · %4$@" = tarih · EŞİK · KAPANIŞ
                        //    FİYATI · sonuç. İlk yazımda dört yuvanın DÖRDÜ DE
                        //    kaymıştı ve kare MAKUL görünüyordu — sayılar
                        //    birbirine yakındı. Yuvaları bildirimden okumak,
                        //    kendi sıramı uydurmaktan güvenlidir.
                        Text(ProvingMetin.tf(
                            "proving.row.fall",
                            gunYazisi(satir.closedAt),
                            fiyat(satir.declaredLevel),
                            fiyat(satir.closePrice),
                            ProvingMetin.t(satir.outcome.localizationKey)))
                            .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                            .fixedSize(horizontal: false, vertical: true)

                        // MESAFE AYRI SATIRDA ve sıfır olması bir KUSUR DEĞİL:
                        // dolum seviyenin KENDİSİNİ değil onu GEÇEN tick'i
                        // alır; kural yayınlı, defter onu DOĞRULAR.
                        Text(mesafeYazisi(satir))
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, normalizeHeight(2))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
    }

    /// Düşüş bandının BOŞ HÂLİ — kanıt uydurmaz, özür dilemez.
    ///
    /// "Hiç düşüş yok" bir başarısızlık DEĞİLDİR ve ekran onu öyle anlatmaz:
    /// kendi elinle kapattığın pozisyon buraya yazılmaz, yani boşluk çoğu
    /// zaman KAPSAM kararının sonucudur.
    private var dususBosDurum: some View {
        Text(ProvingMetin.t("proving.empty.falls"))
            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
            .foregroundStyle(Color.rdlSoluk)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Mantralar — [K] damgaları, TR'de AYNEN EN kalır

    private var mantraBlogu: some View {
        // ⚠ `proving.mantra.rate` BURADA YOK: o cümle BAŞLIKTA duruyor.
        //   İlk karede ikisi de basılıyordu ve aynı cümle ekranda İKİ KEZ
        //   görünüyordu (`karne/probe/proving.png`, 2026-09-12). Tekrar bir
        //   vurgu değil bir dikkatsizliktir.
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(ProvingMetin.t("proving.mantra.count"))
            Text(ProvingMetin.t("proving.mantra.line"))
        }
        .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
        .foregroundStyle(Color.rdlSoluk)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Hata — SESSİZ DÜŞÜŞ YOK

    private func hataBlogu(_ mesaj: String) -> some View {
        // "Defter boş" ile "okuyamadım" AYNI ŞEKLE sahip olamaz; ikisi aynı
        // görünürse oyuncu kendi geçmişinin silindiğini sanır.
        // ⚠ ALARM DEĞİL BİLGİ: okumanın düşmesi oyuncunun HATASI değildir ve
        //   kırmızı bir şerit onu öyle gösterir. Kardeş ekran (THE HUNT) aynı
        //   hâli sönük bir kartta söylüyor; ölçü oradan alındı, yeni renk
        //   icat edilmedi.
        // İki katman kartı (M1-E §4): malzeme + iç boşluk sarmalayıcıdan,
        // tek satır durum yüzeyde — nesir yuvası yok.
        SKYuzeyKarti {
            Text(mesaj)
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func gunYazisi(_ t: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: AppLocale.code)
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: t)
    }
}

/// Ekranın SAYI sabitleri — ikinci bir kaynak değil, sunucu bildiriminin aynası.
/// Ekranda çizilen EN FAZLA satır. Kırpma SESSİZ değildir — kırpıldıysa
/// ekran söyler (`kirpildi`). Sayı kare bütçesinden gelir: bugün ölçülen taban
/// KIRMIZI ve uzun liste kaydırmada iş demektir.
private let SATIR_TAVANI = 50

enum ProvingSabitleri {
    /// `KUCUK_N_KANITI.ilanEdilenOran` (sunucu bildirimi). Cümlede geçen tek
    /// sayı budur ve neden küçük n'in yasak olduğunu ANLATIR.
    static let kucukNOran = 25
}

private struct ProvingVaris: ViewModifier {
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
