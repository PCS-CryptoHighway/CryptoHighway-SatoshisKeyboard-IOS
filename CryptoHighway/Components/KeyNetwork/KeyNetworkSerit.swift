//
//  KeyNetworkSerit.swift
//  CryptoHighway
//
//  THE WAY IN — kapının üstünde anahtarı yazan şerit (2026-09-12 · 21.10).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  İki kapı bugün oyunda KAPALI duruyor ve oyuncu anahtarını HİÇBİR YERDE
//  okuyamıyor: üçüncü rozet yuvası sessizce kilitli, Terminal ise 403
//  duvarına çarpana kadar hiçbir şey söylemiyor. Okunamayan kapı zorluk
//  değil gürültüdür.
//
//  ═══ NE YAZAR ═════════════════════════════════════════════════════════════
//  ANAHTAR (ne gerekiyor) · AÇILAN (ne açılıyor) · İLERLEME (kaç/kaç) ·
//  NASIL KAZANILIR. Dördü de kapının üstünde, düz harflerle.
//
//  ═══ ÇUBUK NE GÖSTERMEZ ═══════════════════════════════════════════════════
//  Düşüş şansı · olasılık · süre · tahmini seans YAZILMAZ. Belirli bir
//  master'ın düşme şansı Omegatsu başına ≈ %0,002'dir; onu bir çubuk gibi
//  göstermek SAHTE İLERLEMEDİR. Çekirdekte o alanlar zaten YOK.
//
//  ═══ GERİ SAYIM YOK ═══════════════════════════════════════════════════════
//  Hiçbir kilit zamanla kısalmaz. Bu dosyada `Timer` · `TimelineView` ·
//  geri sayım YOKTUR ve "son şans" dili geçmez.
//
//  ═══ SATILMAZ ═════════════════════════════════════════════════════════════
//  Şerit mağazaya ÇIKMAZ. Kapı kapalıyken bile yol LFA'ya ya da Kervan'a
//  gider — ikisi de oyunun içi. `KeyNetworkAgi.satilikOgeSayisi` SIFIR.
//
//  ═══ ALTIN NEREDE ═════════════════════════════════════════════════════════
//  Kapı AÇIKSA başlık altın: açan şey kazanılmış bir anahtardır. Kapalıyken
//  nötr — kilit bir kayıp değil, henüz gelinmemiş bir yerdir.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış (`RDLMotion.reveal`), Reduce Motion'da kayma sıfır. Yeni
//  maliyet sınıfı yok; `repeatForever` yok.
//
import SwiftUI

struct KeyNetworkSerit: View {
    /// Bu yüzeyin KENDİ kapısı — şerit bir ekranda yalnız oraya ait kapıyı
    /// yazar. İki kapıyı her yerde göstermek, kapıyı bir liste hâline
    /// getirirdi; oysa kapı durduğu yerde okunur.
    let kimlik: KeyNetworkKapiKimligi

    @EnvironmentObject private var lfaVM: LFAViewModel
    @EnvironmentObject private var router: MainFlowRouter

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    /// `deployment.service.ts` KEYBOARD_ITEM_CODE — sunucunun filtresi.
    private let klavyeKodu = "KEYBOARD"

    /// Crypto yuvasının SLOT İNDEKSİ — `gameSlug='crypto'` slotu 3'tür.
    /// ⚠ Bu 3, üçüncü yuva kapısının EŞİĞİ olan 3 ile aynı sayı ama AYNI
    ///   ŞEY DEĞİL: biri bir adres, öteki bir eşik. Adlandırılmadıkları
    ///   sürece bir gün biri ötekinin yerine düzeltilir.
    private let cryptoYuvasi = 3

    /// Crypto yuvasında (slot 3) GERÇEKTEN klavye var mı. Filtresiz
    /// `first` YANLIŞ olur: slotta klavye dışında bir item varsa kapı açık
    /// görünürdü ve sunucu yine 403 derdi.
    private var klavyeTakili: Bool {
        lfaVM.badgeSlot(forSlot: cryptoYuvasi)?.equippedItems.contains { $0.itemCode == klavyeKodu } ?? false
    }

    private var kapi: KeyNetworkKapi {
        KeyNetworkAgi.kapi(kimlik,
                           takiliLfaEsya: lfaVM.badgeStatus?.equippedCount ?? 0,
                           klavyeTakili: klavyeTakili)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            baslikSatiri
            alan("wayin.key.label", KeyNetworkMetin.tf(kimlik.kok + ".key", kimlik.esik))
            alan("wayin.opens.label", KeyNetworkMetin.t(kimlik.kok + ".opens"))
            if !kapi.acik { nasilSatiri }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(12))
        .cardStyle()
        .opacity(varildi ? 1 : 0)
        .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
        .animation(RDLMotion.honest(RDLMotion.reveal), value: varildi)
        .onAppear { varildi = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(erisimEtiketi)
    }

    // MARK: - Başlık

    private var baslikSatiri: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(KeyNetworkMetin.t(kimlik.kok + ".title"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(1.6)
                // Altın YALNIZ açık kapıda: açan şey kazanılmış bir anahtardır.
                .foregroundStyle(kapi.acik ? Color.brandGold : Color.colorTextDark.opacity(0.72))

            Spacer(minLength: normalizeWidth(6))

            // Sayaç YALNIZ sayım kapısında. "1/1" bir ilerleme değildir.
            if let s = kapi.sayac {
                Text(KeyNetworkMetin.tf("wayin.count", s.simdi, s.tavan))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.colorTextMutedDark2)
            }

            Text(KeyNetworkMetin.t(kapi.durumAnahtari))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(1.2)
                .foregroundStyle(kapi.acik ? Color.brandGold.opacity(0.75) : Color.colorTextMutedDark2)
        }
        .frame(minHeight: normalizeHeight(44))
    }

    private func alan(_ etiket: String, _ deger: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(KeyNetworkMetin.t(etiket))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(0.8)
                .foregroundStyle(Color.colorTextDark.opacity(0.42))
                .frame(width: normalizeWidth(52), alignment: .leading)
            Text(deger)
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// NASIL KAZANILIR — kapalı kapı yalnız kilidi değil YOLU da söyler.
    /// Yol oyunun İÇİNE çıkar: LFA ya da Kervan. Mağazaya değil.
    ///
    /// 🔴 TERMİNAL KAPISININ CÜMLESİ BU TURDA BASILMIYOR ve sebebi şu:
    /// kanonik cümle Kervan fiyatını taşıyor ("lists one for %d Gold") ve o
    /// fiyatı istemcide DOĞRULAYAN bir alan YOK (`UserGameItem` modelinde
    /// `goldPrice` yok — ölçüldü). Doğrulanamayan bir rakamı basmak, kapının
    /// üstüne UYDURULMUŞ bir sayı yazmaktır; kilidi okunur kılmaz, yalan
    /// söyler. ANAHTAR · AÇILAN · DURUM yine yazılı — kapının asıl vaadi
    /// bunlar. Fiyat cümlesi, alan sunucudan geldiği gün açılır.
    @ViewBuilder
    private var nasilSatiri: some View {
        if kimlik == .ucuncuYuva {
            Text(KeyNetworkMetin.t(kimlik.kok + ".how"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.48))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var erisimEtiketi: String {
        let ad = KeyNetworkMetin.t(kimlik.kok + ".title")
        let anahtar = KeyNetworkMetin.tf(kimlik.kok + ".key", kimlik.esik)
        if kapi.acik {
            return KeyNetworkMetin.tf("wayin.a11y.open", ad, anahtar)
        }
        let ilerleme = kapi.sayac.map { KeyNetworkMetin.tf("wayin.count", $0.simdi, $0.tavan) }
            ?? KeyNetworkMetin.t("wayin.state.locked")
        return KeyNetworkMetin.tf("wayin.a11y.locked", ad, anahtar, ilerleme)
    }
}
