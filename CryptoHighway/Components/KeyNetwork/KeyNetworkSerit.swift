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
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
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

    /// Blok 375 · KARAR 93 — kapının verisi sunucudan GELMEDİYSE neden
    /// (OFFLINE · kapalı · hesap). Veri yokken kapı hesaplanmaz: `?? 0` ile
    /// "KİLİTLİ 0/3" demek, 3 eşyası takılı oyuncuya bilinmeyen bir sayıyı
    /// uydurmaktı (mimari not 375 §5). Veri bir kez geldiyse o gerçek kalır.
    private var bilinmeyen: SKM3KokDurumu? {
        switch kimlik {
        case .ucuncuYuva: return lfaVM.badgeStatus == nil ? lfaVM.badgeHali : nil
        case .terminal: return lfaVM.badgeSlots.isEmpty ? lfaVM.badgeSlotsHali : nil
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            baslikSatiri
            // X417 (TF 2017 son tarama 3 ✗3, `son-tarama-bb93d7ef/tr/w5-AX1-pro-asagi.png`): etiket sütunu sabit 52 pt idi;
            // AX1'de «ANAHTAR» / «AÇILAN» kelime ortasından bölündü («ANAHT/AR», «AÇILA/N»). Kelime ortası bölünme hiçbir
            // yerde olmaz (X415 düğüm ızgarası emsali: ölçü İDEAL endir). İki satır tek `Grid`: etiket sütunu iki etiketin
            // en genişi kadar (en az bugünkü 52 pt → L'de aynı), etiket kendi doğal eninde tek satır; değer kalanı alıp sarar.
            Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: normalizeWidth(8), verticalSpacing: normalizeHeight(4)) {
                alan("wayin.key.label", KeyNetworkMetin.cogul(kimlik.kok + ".key", kimlik.esik))
                alan("wayin.opens.label", KeyNetworkMetin.t(kimlik.kok + ".opens"))
            }
            if let hal = bilinmeyen {
                SKYuzeyDurumu(metin: hal.metin)
            } else if !kapi.acik {
                nasilSatiri
            }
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
                .rdlYazi(.bolum)
                // Altın YALNIZ açık kapıda: açan şey kazanılmış bir anahtardır.
                .foregroundStyle(kapi.acik ? Color.brandGold : Color.rdlMetin.opacity(0.72))

            Spacer(minLength: normalizeWidth(6))

            // Blok 375: veri yokken sayaç ve KİLİTLİ yazılmaz (hâl satırı altta).
            if bilinmeyen == nil {
            // Sayaç YALNIZ sayım kapısında. "1/1" bir ilerleme değildir.
            if let s = kapi.sayac {
                Text(KeyNetworkMetin.tf("wayin.count", s.simdi, s.tavan))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            Text(KeyNetworkMetin.t(kapi.durumAnahtari))
                .rdlYazi(.satir)
                .foregroundStyle(kapi.acik ? Color.brandGold.opacity(0.75) : Color.rdlSolukIkincil)
            }
        }
        // X60 · başlık satırı dokunulmaz bir satır; 44 pt asgari boy kartın üstüne
        // boş bir bant koyuyordu (üst pay ≈ 28, alt pay 12 — kart tepeden ağır).
    }

    private func alan(_ etiket: String, _ deger: String) -> some View {
        GridRow(alignment: .firstTextBaseline) {
            Text(KeyNetworkMetin.t(etiket))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlSolukIkincil)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: normalizeWidth(52), alignment: .leading)
            Text(deger)
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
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
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var erisimEtiketi: String {
        let ad = KeyNetworkMetin.t(kimlik.kok + ".title")
        let anahtar = KeyNetworkMetin.cogul(kimlik.kok + ".key", kimlik.esik)
        if let hal = bilinmeyen {
            // Blok 375: "Kilitli" değil, hâlin kendisi (onaylı söz; yeni anahtar yok).
            return [ad, anahtar, hal.metin].joined(separator: ". ")
        }
        if kapi.acik {
            return KeyNetworkMetin.tf("wayin.a11y.open", ad, anahtar)
        }
        let ilerleme = kapi.sayac.map { KeyNetworkMetin.tf("wayin.count", $0.simdi, $0.tavan) }
            ?? KeyNetworkMetin.t("wayin.state.locked")
        return KeyNetworkMetin.tf("wayin.a11y.locked", ad, anahtar, ilerleme)
    }
}
