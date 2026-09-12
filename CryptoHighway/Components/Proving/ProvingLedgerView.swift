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
    @ObservedObject private var vm = ProvingViewModel.shared

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    private var okuma: ProvingOkumasi? { vm.okuma }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                ekranBasligi
                if let hata = vm.hataMesaji { hataBlogu(hata) }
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
                    }
                    mantraBlogu.modifier(ProvingVaris(varildi: varildi, azHareket: azHareket, sira: 4))
                }
            }
            .padding(normalize(14))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi son satırı örterdi.
            // Ölçü kardeş defterlerden (AV DEFTERİ); yeni sayı icat edilmedi.
            .padding(.bottom, normalizeHeight(70))
        }
        .pageTitle(ProvingMetin.t("proving.title"))
        .onAppear {
            varildi = true
            vm.okuIfStale()
        }
    }

    // MARK: - Başlık

    private var ekranBasligi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(ProvingMetin.t("proving.subtitle"))
                .font(.interOlcekli(normalize(13), relativeTo: .subheadline, weight: .medium))
                .foregroundStyle(Color.colorTextDark.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Açılış tarihi (geçmiş uydurulmaz)

    @ViewBuilder
    private func acilisBlogu(_ o: ProvingOkumasi) -> some View {
        if let acilis = o.acilisTarihi {
            Text(ProvingMetin.tf("proving.opened.on", gunYazisi(acilis)))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.55))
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
                .foregroundStyle(Color.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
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
            return ProvingMetin.tf("proving.foot.ham", o.deneme, o.karsilik)
        }
        return ProvingMetin.tf(
            anahtar,
            Int(gosterilen.rounded()), Int(senin.rounded()), o.deneme, Int(bant.rounded()))
    }

    // MARK: - Kapsam — iki ölçek tek ortalamaya girmez

    private var kapsamBlogu: some View {
        Text(ProvingMetin.t("proving.foot.scope"))
            .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
            .foregroundStyle(Color.colorTextDark.opacity(0.58))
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
                .foregroundStyle(Color.colorTextDark.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
            Text(ProvingMetin.t("proving.empty.falls"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
    }

    // MARK: - Mantralar — [K] damgaları, TR'de AYNEN EN kalır

    private var mantraBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(ProvingMetin.t("proving.mantra.rate"))
            Text(ProvingMetin.t("proving.mantra.count"))
        }
        .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
        .foregroundStyle(Color.colorTextDark.opacity(0.45))
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Hata — SESSİZ DÜŞÜŞ YOK

    private func hataBlogu(_ mesaj: String) -> some View {
        // "Defter boş" ile "okuyamadım" AYNI ŞEKLE sahip olamaz; ikisi aynı
        // görünürse oyuncu kendi geçmişinin silindiğini sanır.
        Text(mesaj)
            .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
            .foregroundStyle(Color.colorError)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .cardStyle()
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
