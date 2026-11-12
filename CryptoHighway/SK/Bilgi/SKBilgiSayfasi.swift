//
//  SKBilgiSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · ⓘ sayfası (M1-B3)
//
//  ═══ BEŞ BÖLÜM ════════════════════════════════════════════════════════════
//  WHAT IT IS · HOW IT WORKS · IN THIS GAME · TRADE-OFFS · LIVE VALUES.
//  İlk dördü M0 taslağının `build/parts/info.js` sırasıdır ve o sıra
//  karardır: önce ne olduğu, sonra nasıl çalıştığı, sonra BU OYUNDA bugün
//  ne durumda olduğu, en sonda bedeli. Beşincisi M1-B3'ün eklediğidir —
//  taslakta yoktu.
//
//  ═══ NİYE BEŞİNCİ BÖLÜM ═══════════════════════════════════════════════════
//  Dört bölüm de STATİK metindir. "Bu ekranda şu an ne oluyor" sorusunun
//  cevabı metinde yazamaz: yazsaydı bir gün bayatlar ve sayfa yalan söyler.
//  LIVE VALUES o cevabı sayfayı AÇAN yerden alır; hiçbir değer burada
//  üretilmez. Dizi boşsa bölüm ÇİZİLMEZ — boş bir başlık, bilgi yokluğunu
//  bilgi varmış gibi gösterir.
//
//  ═══ NİYE `ZStack` KARDEŞİ ════════════════════════════════════════════════
//  `SKCekmece` ile aynı sebep, aynı yazı: `.sheet` kökün gövdesine reaktif
//  modifier ekler ve `root_purity_guard`ın başlığındaki cihaz donması tam
//  olarak o desendir. Simülatör onu tolere ettiği için kusur burada değil
//  telefonda görünür — yani ölçemeyeceğimiz bir yerde.
//
//  ⚠ `urun` ALANI ÇİZİLMEZ. Katalogdaki o satırlar ürünün gelecekte ne
//    yapacağını anlatan iç notlardır (Server `cikar.mjs` başlığı) ve TR'ye
//    bilerek çevrilmemişlerdir. Oyuncuya vaat okutmayız; `SKBilgiSayfa`
//    o alanı zaten okumaz.
//

import SwiftUI

struct SKBilgiSayfasi: View {
    @Binding var istek: SKBilgiIstegi?

    @State private var kaydirma: CGFloat = 0
    /// Gövdenin ölçülen yüksekliği (0 = henüz ölçülmedi).
    @State private var govdeBoyu: CGFloat = 0

    private var sayfa: SKBilgiSayfa? {
        istek.flatMap { SKBilgiKatalog.sayfa($0.kimlik) }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if let sayfa, let istek {
                // Emsal `SKCekmece:56` — tam ekran zemin bir `Button` OLAMAZ,
                // yoksa VoiceOver ekranın tamamını düğme sanar. Arkaya dokunup
                // kapatmanın kendi geri bildirimi kayma animasyonudur; oraya
                // bir haptik koymak kapanışı iki kez söylemek olur.
                //
                // Erişilebilirlik tarafı: bu yüzey VoiceOver'dan GİZLİDİR
                // (`accessibilityHidden`) ve kör oyuncunun kaçışı panelin
                // `.escape` eylemidir — yani `a11y:[YOK]` MÜHRÜ GEREKMEZ.
                //
                // ⚠ VE MÜHÜR BİLEREK YAZILMADI. İlk yazımda yazılmıştı;
                //   `voiceover_kumanda_guard` o muafiyetin MANDALINI ölçüyor
                //   (taban 1) ve sayı gerekçesiz büyüyordu. `tap_a11y_guard`ın
                //   ARKA PLAN muafiyeti bu yüzeyi zaten tanıyor — yeter ki
                //   tetikle `Color.black` arasına altı satırdan fazlası
                //   girmesin (o nöbetin kendi penceresi `KOD[i-6:i+4]`).
                //   Bedava olmayan bir muafiyeti, bedava olanı dururken
                //   almak mandalı boşa harcamaktı.
                Color.rdlOrtu.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    // his:[YOK] — arka plan kapanışı sessizdir (yukarıdaki gerekçe).
                    .onTapGesture { kapat() }
                    .accessibilityHidden(true)
                    .zIndex(1)

                panel(sayfa, istek.kimlik, istek.canli, istek.canliBasligi)
                    .background(Color.rdlOrtuPaneli.ignoresSafeArea(edges: .bottom))
                    .overlay(alignment: .top) {
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                    }
                    .offset(y: kaydirma)
                    // Sürükleme sıcak yolu: parmak miras animasyona takılmaz
                    // (emsal `SKCekmece` · `SideMenuView`in korkuluğu).
                    .animation(nil, value: kaydirma)
                    .simultaneousGesture(surukleme)
                    .transition(.move(edge: .bottom))
                    .accessibilityAction(.escape) { kapat() }
                    .zIndex(2)
            }
        }
        .animation(RDLMotion.honest(RDLMotion.panel), value: istek)
        // Yeni sayfa açılınca ölçülen boy sıfırlanır (DENETIM-M1B #57): önceki
        // sayfanın boyu ilk karede taşınıyordu, "ilk kare tavan" yalnız ilk
        // açılışta doğruydu. `kapat()`a konmaz — kapanışta panel tavana sıçrardı.
        .onChange(of: istek?.kimlik) { _, yeni in
            if yeni != nil { govdeBoyu = 0 }
        }
    }

    // ── Panel ────────────────────────────────────────────────────────────

    private func panel(_ s: SKBilgiSayfa, _ kimlik: String, _ canli: [SKCanliDeger],
                       _ canliBasligi: SKCanliBaslik?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            tutamak
            // ⚠ KISA SAYFA UZUN PANEL AÇMAZ — VE BU İKİ KEZ ÖLÇÜLDÜ.
            //   (1) Çıplak `ScrollView` kendisine verilen yüksekliğin TAMAMINI
            //       alır: dört satırlık bir sayfa da ekranın %72'sini kaplar.
            //   (2) `ViewThatFits(in: .vertical)` da düzeltmedi — karede panel
            //       yine tam tavan boyundaydı (zemin y=640'tan ekran altına,
            //       piksel ölçümü). Sebep: sığma testi alt görünümlere YATAY
            //       öneriyi iletmiyor, sarılan metinler ideal genişlik isteyip
            //       "sığmadı" diyor ve kaydırmalı dal seçiliyor.
            //   Kalan yol ÖLÇMEK: gövde kendi boyunu bildirir, panel
            //   `min(boy, tavan)` olur. Bir tahmin değil bir sayı.
            ScrollView(.vertical, showsIndicators: false) {
                govdeYigini(s, kimlik, canli, canliBasligi)
                    .background(
                        GeometryReader { g in
                            Color.clear.preference(key: SKGovdeBoyu.self,
                                                   value: g.size.height)
                        }
                    )
            }
            // ⚠ ÖLÇÜM ASENKRONDUR VE BU KASITLI. `root_purity_guard`ın
            //   başlığındaki GÜVENLİ mimari tam olarak budur: preference
            //   senkron OKUNMAZ, `.onPreferenceChange` ile alınır. Senkron
            //   okuyan biçim (`overlayPreferenceValue`) gerçek cihazda
            //   AttributeGraph döngüsü doğurmuştu.
            .onPreferenceChange(SKGovdeBoyu.self) { yeni in
                guard abs(yeni - govdeBoyu) > 0.5 else { return }
                govdeBoyu = yeni
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: panelBoyu)
    }

    /// Panelin yüksekliği: gövdenin ÖLÇÜLEN boyu, tavanla sınırlı.
    /// Ölçüm gelmeden önce (her sayfanın ilk karesi — boy sayfa değişince
    /// sıfırlanır, #57) tavan kullanılır — panel bir an için büyük doğar ama
    /// ASLA içeriğini kırpmaz.
    private var panelBoyu: CGFloat {
        let tavan = UIScreen.main.bounds.height * 0.72
        return govdeBoyu > 0 ? min(govdeBoyu, tavan) : tavan
    }

    private func govdeYigini(_ s: SKBilgiSayfa, _ kimlik: String, _ canli: [SKCanliDeger],
                             _ canliBasligi: SKCanliBaslik?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            bolumBasligi("WHAT IT IS", "sk.bilgi.ne", ustBosluk: 0)
            // ⚠ `verbatim:` — bu dize `.strings` KANALINDAN GEÇMEZ ve beyanı
            //   koda yazmak `strings_doctor` C14'ün istediği şeydir. Kaynağı
            //   katalog (`SK/Bilgi/icerik`); çevirisi de orada yaşar
            //   (`Server/src/content/sk/info-tr`, 191/191 hazır ama HENÜZ
            //   BAĞLI DEĞİL — M1-B3'ün borcu, `DURUM.md`de yazılı).
            Text(verbatim: s.baslik)
                .rdlYazi(.kartBasligi)
                .foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
                .padding(.top, normalize(2))
            govde(s.nedir).padding(.top, normalize(4))

            if !s.nasilSatirlari.isEmpty {
                bolumBasligi("HOW IT WORKS", "sk.bilgi.nasil")
                ForEach(Array(s.nasilSatirlari.enumerated()), id: \.offset) { _, satir in
                    madde(satir, renk: .rdlMetin)
                }
            }

            if let oyunda = s.prototip, !oyunda.isEmpty {
                bolumBasligi("IN THIS GAME", "sk.bilgi.oyunda")
                govde(oyunda).padding(.top, normalize(4))
            }

            if !s.dengeSatirlari.isEmpty {
                bolumBasligi("TRADE-OFFS", "sk.bilgi.dengeler")
                ForEach(Array(s.dengeSatirlari.enumerated()), id: \.offset) { _, satir in
                    madde(satir, renk: .rdlSoluk)
                }
            }

            if !canli.isEmpty {
                bolumBasligi(canliBasligi?.ingilizce ?? "LIVE VALUES", canliBasligi?.anahtar ?? "sk.bilgi.canli")
                ForEach(canli) { d in canliSatir(d) }
            }

            // KAYNAK İZİ (DERSLER KARAR 13): bu sayfanın anlattığı gerçek-dünya
            // sayılarının ve oyun kurallarının iz kodları. Tablo kayıttan
            // ÜRETİLİR (`SKKaynakIziSayfalari`, `kaynak_izi_guard` eşitliği
            // ölçer); sayfanın kodu yoksa bölüm çizilmez.
            let izler = SKKaynakIziSayfalari.kodlar(kimlik)
            if !izler.isEmpty {
                bolumBasligi("SOURCE TRACE", "sk.iz.baslik")
                SKIzAkisi(kodlar: izler)
                    // Balonun "HOW IT WORKS" satırı bu sayfayı yeniden önermesin.
                    .environment(\.skIzSayfasi, kimlik)
                    .padding(.top, normalize(8))
            }

            kapatDugmesi
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalize(24))
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Sürgü tutamağı — M0 taslağının `.grab` çubuğu. Dekoratif değil:
    /// panelin sürüklenebilir olduğunu söyleyen tek görsel işaret.
    private var tutamak: some View {
        HStack {
            Spacer()
            Capsule()
                .fill(Color.rdlCizgi)
                .frame(width: normalizeWidth(36), height: normalize(4))
            Spacer()
        }
        .padding(.top, normalize(8))
        .padding(.bottom, normalize(12))
        .contentShape(Rectangle())
        .accessibilityHidden(true)
    }

    private func bolumBasligi(_ metin: String, _ anahtar: String,
                              ustBosluk: CGFloat = 16) -> some View {
        // Etiket = soluk (§0.3; denetim #9). Vurgu α0,4 ⓘ glifinin rengidir,
        // etiketin değil.
        Text(AppLocale.t(anahtar, value: metin))
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skTekSatir()
            .padding(.top, normalize(ustBosluk))
    }

    /// Gövde metni tek satır sözleşmesinin DIŞINDADIR ve bu kasıtlı:
    /// sözleşme kırılmaması KARAR olan yazılar içindir (etiket, değer,
    /// başlık). Bir açıklama paragrafı sarılmalıdır — küçültülerek
    /// sığdırılan bir paragraf okunmaz hâle gelir.
    private func govde(_ metin: String) -> some View {
        Text(metin)
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetin)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func madde(_ metin: String, renk: Color) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            Text(verbatim: "›")
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlBilgi)
            Text(metin)
                .rdlYazi(.satirMetni)
                .foregroundStyle(renk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, normalize(4))
    }

    /// ⚠ İKİ KATMAN BİLEŞENLERİNİ BU SATIR ÇAĞIRIR, ve bu kasıtlı: kendi
    ///   dosyasında ölü duran bir sözleşme bileşeni kural sayılmaz
    ///   (`olu_yuzey_muhur_guard`ın ölçtüğü tam bu). Etiket ve değer burada
    ///   yüzey öğeleridir; tek satır sözleşmesini BİLEŞENDEN alırlar.
    ///
    /// ⚠ Etiket `AppLocale`den ÇEVRİLMİŞ gelir, değer bir sayı ya da koddur
    ///   (`BTC`, `26`); ikisi de `.strings`in çevireceği nesir değildir.
    private func canliSatir(_ d: SKCanliDeger) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            SKYuzeyEtiketi(metin: d.etiket)
            Spacer(minLength: normalizeWidth(8))
            SKYuzeyDurumu(metin: d.deger, renk: .rdlMetin)
        }
        .frame(height: normalize(28))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
        }
    }

    private var kapatDugmesi: some View {
        Button {
            hapticFeedback(style: .light)
            kapat()
        } label: {
            Text(AppLocale.t("sk.bilgi.kapat", value: "DONE"))
                .rdlYazi(.dugme)
                .foregroundStyle(Color.inkOnAccent)
                .skTekSatir()
                .rdlTusIcBoslugu(.dugme)
                .frame(maxWidth: .infinity)
                // 44 MUTLAK (HIG): `normalize(44)` 402 pt'te 41'e iniyordu ve uyanışın
                // 44'lük düğmeleriyle (BAĞLA · TERMİNALİ AÇ) boyu tutmuyordu (orkestra 11).
                .frame(minHeight: 44)
                .background(
                    RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                        .fill(Color.brandCyan)
                )
        }
        .buttonStyle(.plain)
        .padding(.top, normalize(16))
    }

    // ── Davranış ─────────────────────────────────────────────────────────

    private func kapat() {
        withAnimation(RDLMotion.honest(RDLMotion.panel)) {
            istek = nil
            kaydirma = 0
        }
    }

    private var surukleme: some Gesture {
        DragGesture()
            .onChanged { d in
                // Yalnız AŞAĞI. Yukarı çekmek paneli büyütmez — büyüyen bir
                // panel, kaydırma ile sürüklemeyi aynı jeste bindirirdi.
                kaydirma = max(0, d.translation.height)
            }
            .onEnded { d in
                let esik = normalize(96)
                if d.translation.height > esik || d.predictedEndTranslation.height > esik * 2 {
                    kapat()
                } else {
                    withAnimation(RDLMotion.honest(RDLMotion.panel)) { kaydirma = 0 }
                }
            }
    }
}

// MARK: - Gövde boyu ölçüsü

/// Gövdenin kendi yüksekliğini panele bildiren kanal. `max` ile indirgenir:
/// iki ölçüm gelirse büyük olan kazanır, yani panel içeriği KIRPMAZ.
private struct SKGovdeBoyu: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
