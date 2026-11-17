//
//  UpgradeBadge.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.03.2026.
//

import SwiftUI

struct UpgradeBadge: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    /// Paywall'ı açar (varsayılan no-op → #Preview güvenli).
    var onUpgrade: () -> Void = {}
    /// Badge'i kapatır.
    var onClose: () -> Void = {}

    // Ryu Etkisi — Settings'in en-direkt satın-alma banner'ı kuşanılan
    // doktrini konuşur: unvan eyebrow'u + accent stroke/CTA + doktrin-tint
    // gift glyph. Kuşanma yoksa hiçbir iz yok (nötr banner BİREBİR korunur).
    // Fiyat/dürüst-değer copy'sine dokunulmaz.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    /// Kart aksanı — kuşanılan doktrin varsa onunki, yoksa marka camgöbeği.
    private var aksan: Color { worn?.accent ?? .brandCyan }

    var body: some View {
        HStack{
            // 🔴 YABANCI CİSİM SÖKÜLDÜ (2026-09-14 · G-serisi):
            // Burada `Image("gift-box")` duruyordu — parlak, 3B render
            // edilmiş, mor+altın, yumuşak gölgeli bir stok emoji görseli.
            // Oyun ise DÜZ, koyu, mono/piksel bir dünya: `karne/probe/`
            // karelerinde o kutu tek başına BAŞKA BİR UYGULAMADAN gelmiş
            // gibi duruyordu. Ve mor+altın bu yüzeyin kimlik rengi DEĞİL —
            // kart aksanı `worn?.accent ?? .brandCyan`.
            //
            // ⚠ Görsel SİLİNMEDİ, ağaçta duruyor (21.137: silmek yasak).
            //   Yerine oyunun KENDİ kabı + KENDİ glifi kondu:
            //     · yarıçap 16 — K1 alfabesinde (2·4·6·8·12·16·24·32)
            //     · `glifOlcekli` — metin boyu ayarıyla ölçeklenir
            //     · aksan doktrinden gelir; eski "template silüet üstüne
            //       bindir" numarası artık GEREKMİYOR, renk doğal.
            ZStack {
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(aksan.opacity(0.10))
                RoundedRectangle(cornerRadius: normalize(16))
                    .strokeBorder(aksan.opacity(0.35), lineWidth: 1)
                Image(systemName: "gift.fill")
                    .font(.glifOlcekli(normalize(32), relativeTo: .title2, weight: .semibold))
                    .foregroundStyle(aksan)
            }
            .frame(width: normalizeWidth(80), height: normalizeWidth(80))
            
            // 2026-07-18 — eski deneme vaadi söküldü (o gün StoreKit'te intro
            // offer yoktu). 2026-09-04 (F11.14): deneme ifşası artık abonelik
            // KARTINDA, StoreKit `introOffers` + `canPromiseTrial` kapısıyla
            // (`PurchaseScreen.denemeSatiri`). Bu rozet dürüst değer copy'sidir.
            // ⚠ BU YORUM 2026-09-13'te DÜZELTİLDİ. Eskiden *"açık gradyan
            // üstünde KOYU metin; gökkuşağı gradyanda açık metin
            // okunmuyordu"* diyordu — gradyan SÖKÜLDÜ (aşağıdaki
            // `cardStyle` kaydı), zemin artık koyu, metin de açık.
            // Hiyerarşi korundu: başlık bold, gövde hafif.
            VStack(alignment: .leading, spacing: 2) {
                // Kuşanılan doktrinin unvanı (STILL HAND / STORMBORN / UNBROKEN).
                // Mono tracking korundu; rengi 2026-09-13'te koyudan doktrinin
                // KENDİ accent'ine döndü (zemin koyulaştı).
                if let worn {
                    Text(worn.title)
                        .rdlYazi(.satir)
                        // Koyu kart üstünde doktrinin KENDİ rengi: hem okunur
                        // hem kimliği taşır. (Açık gradyan döneminde koyuydu.)
                        .foregroundStyle(worn.accent)
                }
                // SE TURU (2026-08-12): bu iki satırın TR karşılığı YOKTU —
                // Türk oyuncu Ayarlar'ın tamamını Türkçe okurken YALNIZ bu
                // banner İngilizce kalıyordu (tek ekranda iki dil).
                // Nokta-anahtar (F3.2): cümle-anahtar yasak.
                // `NSLocalizedString` DEĞİL: o `Bundle.main` tablosunu okur ve
                // süreç ömründe önbelleklidir → uygulama-içi dil değişimini
                // GÖRMEZ (plan F3.3). Dil `.environment(\.locale)` ile
                // uygulanıyor ve ona YALNIZ `LocalizedStringKey` cevap verir.
                // Kanonik desen: `QuestStripView:38`.
                // M1-E E1-7 — ölçüldü: Simple'da bu kartın yazısı 2,69:1
                // (`karne/m1e/kontrast.tsv`; başlık kör beyaz, gövde kör
                // #8E8E8E, kart artık açık). Rol: başlık `rdlMetin`, gövde
                // `rdlSolukIkincil` — Pro'da aynı asset (piksel 0).
                Text(LocalizedStringKey("settings.upgrade.title"))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(LocalizedStringKey("settings.upgrade.body"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            Spacer()

            Button {
                hapticFeedback()
                onUpgrade()
            } label: {
                // SE TURU (2026-08-12, 375pt + TR): CTA metni SIKIŞIYORDU.
                // HStack'te 80pt ikon + iki satır gövde + `Spacer()` varken
                // buton esneyebilir bir eleman; "Upgrade" (7 harf) sığarken
                // "Yükselt" (7 harf ama daha geniş glifler) pili taşırıyordu.
                // `fixedSize` butonu SIKIŞTIRILAMAZ yapar — daralması gereken
                // taraf gövde metnidir, satın alma çağrısı değil.
                Text("Upgrade")
                    .font(.inter(normalize(14), weight: .bold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    // 🔴 KONTRAST HATASI (2026-08-12, SE turunda görüldü).
                    //
                    // Nötr dalda metin `colorBackgroundDark` (**#121212**),
                    // pilin zemini `#020E14`. Yani KOYU ÜSTÜNE KOYU:
                    // kontrast ≈ 1.1:1 — CTA pratikte GÖRÜNMÜYORDU.
                    //
                    // Hatanın kaynağı üstteki gerekçenin YANLIŞ YERE
                    // uygulanması: "açık gradyan üstünde KOYU metin" kuralı
                    // BANNER GÖVDESİ için doğru, ama bu buton kendi KOYU
                    // zeminini taşıyor — orada metin AÇIK olmalı.
                    //
                    // Kimi vurduğu önemli: kuşanılıysa metin parlak accent
                    // üstünde koyu (okunur ✅); kuşanılmamışta görünmez.
                    // Yani Ayarlar'ın en direkt satın alma çağrısı, tam da
                    // HENÜZ ÖDEMEMİŞ oyuncuda kayboluyordu — F2.1'in
                    // (pathVow kuşanma-şartlıydı) aynı sınıfı, ikinci yüzeyde.
                    // Prod ölçümü: hesapların %92'si kuşanmamış.
                    // 🔴 DAL KALDIRILDI (2026-09-13). Yukarıdaki kayıt
                    // 2026-08-12'de CTA'nın hesapların %92'sinde görünmez
                    // olduğunu anlatıyor ve çareyi bir DALDA aramıştı
                    // (`worn == nil ? koyu : açık`). Dal, iki zemin arasında
                    // gidip gelen bir tasarımın belirtisiydi. Zemin artık TEK
                    // (koyu kart) ve kural da tek: CTA DOLU accent taşır,
                    // metni koyudur. Nötr dalda accent `brandCyan` — yani
                    // henüz ödememiş oyuncu da parlak bir tuş görür.
                    .foregroundStyle(worn == nil ? Color.inkOnAccent : Color.inkOnGold)
                    .padding(.horizontal, normalizeWidth(12))
                    // X60-F C7: birincil eylem ≥ 44 pt (RDLTus birincil ile aynı taban; doktrin aksanı korunur).
                    .frame(minHeight: RDLOlcu.dokunmaTabani)
                    .background(worn?.accent ?? Color.brandCyan)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(24)))
            }
            .buttonStyle(PrimaryCTAStyle())

        }
        .overlay(alignment: .topTrailing, content: {
            Button {
                hapticFeedback()
                onClose()
            } label: {
                // 🔴 İKİ KUSUR BİR ARADA (2026-09-14):
                //
                // ① HAM VARLIK — `Image("X")` bir PNG'ydi. Oyun kapatma,
                //    geri, ok gibi her chrome glifini SF Symbol ile basıyor;
                //    tek bir yerde bitmap kullanmak o glifi ölçekten,
                //    ağırlıktan ve dinamik tipten KOPARIR.
                //
                // ② KANON DIŞI RENK — `Color(hex: "35464E")`. Ne Color.swift'te
                //    ne KimlikRenkleri'nde var; uydurulmuş bir slate.
                //    ⚠ VE HİÇBİR NÖBET GÖRMÜYORDU: `kanon_hex_guard` yalnız
                //      "kanon rengini ham yazmak"ı arıyor, "kanonda OLMAYAN
                //      renk uydurmak"ı DEĞİL. Ölçüldü: 72 ayrı kanon dışı
                //      hex · 101 kullanım. (Bu, ikisinin de mandallanması
                //      gereken AYRI iki kusur olduğunu gösterdi.)
                //
                // ⚠ Dokunma hedefi de büyüdü: 12pt glif + 4pt pay = 20pt idi.
                //   Artık 28pt çember + 8pt dokunma payı.
                Image(systemName: "xmark")
                    .font(.glifOlcekli(normalize(11), relativeTo: .caption, weight: .bold))
                    // M1-E E1-7 — kapatma çipi: zemin `rdlGirdi` (Pro'da
                    //   aynı `colorSurfaceDark`, piksel 0), glif `rdlMetin`.
                    .foregroundStyle(Color.rdlMetin)
                    .frame(width: normalizeWidth(28), height: normalizeWidth(28))
                    .background(Color.rdlGirdi)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.rdlDerinlik, lineWidth: 2))
                    // ⚠ GÖRSEL ÇEMBER 28pt KALIR, DOKUNULABİLİR ALAN 44pt OLUR.
                    //   Emsal `hedef_alani_taban.txt`te yazılı: `PriceInfoSheet`
                    //   kapatma tuşu aynı reçeteyle düzeltildi — *"görsel ölçü
                    //   DEĞİŞMEDİ, yalnız dokunulabilir alan büyüdü. Kapatma
                    //   tuşu parmağın en çok ıskaladığı yerdir."*
                    .frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)
                    .contentShape(Circle())
            }
            .offset(x: normalize(16), y: -normalize(12))

        })
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(16))
        // ══ 🔴 GÖKKUŞAĞI GRADYAN SÖKÜLDÜ (2026-09-13, G-serisi) ════════════
        //
        // The Reader: *"renk bile tutmuyor... baştan sonra kopuk bir deneyim
        // veriyor."* Ve ölçüm onu doğruladı: `kare_uyumu_guard` bu tek
        // yüzeyin `settings`/`settings-alt` karelerinde **7 kanon dışı ton**
        // ürettiğini saydı — deponun EN KİRLİ iki karesi. Sebep buradaydı:
        //     LinearGradient([#7EFFD8, #00ED97, #0057FF])
        // Üç ham hex, üçü de kanonda YOK, ve aralarındaki geçiş DÖRT hue
        // boyunca gidiyordu (nane → yeşil → cyan → mavi). Koyu zeminli bir
        // oyunun içinde açık, dört renkli bir şerit: başka bir uygulamadan
        // yapıştırılmış gibi duruyordu.
        //
        // ⚠ VE BU DOSYA ÜÇ KEZ YAMALANMIŞ — ÜÇÜ DE AYNI KÖKÜN BELİRTİSİ:
        //   ① *"Gökkuşağı gradyanda açık metin okunmuyordu"* → metin koyuya
        //     çevrildi (yukarıdaki yorum bu adı KENDİSİ koymuş)
        //   ② SE turu: CTA metni sıkışıyordu → `fixedSize`
        //   ③ 2026-08-12: CTA koyu-üstüne-koyu, hesapların %92'sinde
        //     GÖRÜNMÜYORDU → dallı `foregroundStyle`
        //   Her yama belirtiyi aldı, kökü bıraktı. *Kusur ikinci kez olduysa
        //   ilk çözüm yorumdu* ([[feedback_hatirlamak_mekanizma_degil]]).
        //
        // ✅ KÖK ÇÖZÜM — ve rengi ben SEÇMEDİM, ÖLÇTÜM:
        //   `kare_uyumu_guard` raporunda `.brandCyan` 73 karenin **32'sinde**
        //   var ve oyunun kendi satın-alma yüzeyi olan `store` karesinin de
        //   birincil rengi O. Yani bu banner zaten var olan bir dili
        //   konuşmuyordu; artık konuşuyor (G10 — aynı rol, aynı görünüm).
        //   Kap da icat değil: deponun kanonik `cardStyle` reçetesi.
        //
        // ⚠ `brandGold` BİLEREK KULLANILMADI: altın YALNIZ KAZANILANA ayrılmış
        //   aksandır (`altin_yasasi_guard`) ve bu bir satın alma çağrısıdır.
        //
        // ⚠ DÜRÜST TAKAS: gökkuşağı şerit gözü daha çok çekiyordu ve bu bir
        //   PARA yüzeyi. Ama CTA hâlâ ekrandaki en parlak dolu eleman — göz
        //   yine oraya iniyor; kaybolan yalnız dört renkli ZEMİN. Karşılığında
        //   üç yamanın kökü kapandı ve kontrast artık DALSIZ: dolu accent
        //   üstünde koyu metin, kuşanılı da olsa değil de.
        .cardStyle(cornerRadius: normalize(24), accent: worn?.accent ?? .brandCyan)
    }
}

#Preview {
    UpgradeBadge()
}
