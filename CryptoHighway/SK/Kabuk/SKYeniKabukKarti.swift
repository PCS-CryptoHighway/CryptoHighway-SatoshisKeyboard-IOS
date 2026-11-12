//
//  SKYeniKabukKarti.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Anahtarın üçüncü yeri (plan §0.3 · h.46): mevcut hesapların 2.0'ı ilk
//  açtığında BİR KEZ gördüğü kart — *"Satoshi's Keyboard geldi · Dene /
//  Classic'te kal."*
//
//  ═══ NİYE TIKLAYIP GEÇİLEMEZ ══════════════════════════════════════════════
//  Zemine dokunup kapatma YOK ve bu bir katılık değil bir dürüstlük: kart
//  cevaplanmadan kapanırsa bir dahaki açılışta yine doğar, yani "geç" diyen
//  oyuncuya aynı şeyi ikinci kez sormuş oluruz. İki cevap da tek dokunuştur
//  ve ikisi de eşit meşrudur — *"Classic'te kal"* bir vazgeçiş değil bir
//  KARARdır ve öyle görünür (sönük değil, ikinci düğme).
//
//  ═══ NİYE VAAT YOK ════════════════════════════════════════════════════════
//  Metin bugün GERÇEKTEN olan şeyi söyler: aynı hesap, aynı ilerleme, başka
//  bir kabuk — ve geri dönüş yolu (Ayarlar › Mode). Henüz yazılmamış ekranlar
//  sayılmaz; çekmecedeki `SOON` rozetinin kuralı burada da geçerli
//  (§0.3 · "her şey gerçek").
//
//  ⚠ ÜST ÇUBUK VE ÇEKMECE BU KARTIN ALTINDA KALIR ama kart bir `.sheet`
//    DEĞİLDİR: `root_purity_guard`ın kapattığı desen kökteki reaktif
//    modifier'dır ve bir sheet tam olarak odur. Çekmecenin kendi gerekçesiyle
//    aynı (`SKCekmece` başlığı): kart `ZStack`in kardeşidir.
//

import SwiftUI

struct SKYeniKabukKarti: View {

    /// Cevap verildi — kapıyı kapatan yer (kart `SKKabukKapisi`de yaşar).
    var cevaplandi: () -> Void

    var body: some View {
        ZStack {
            // ⚠ Bu zemin bir `Button` DEĞİLDİR ve `onTapGesture` da almaz:
            //   dokunuşu YUTAR ki altındaki kabuk kart açıkken kullanılmasın.
            //   VoiceOver ekranın tamamını bir düğme sanmaz (emsal
            //   `SKCekmece` ve `SideMenuView:108`, aynı sınıflama).
            Color.rdlOrtu.opacity(0.55)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .accessibilityHidden(true)

            kart
                .padding(.horizontal, normalizeWidth(24))
        }
        .accessibilityElement(children: .contain)
    }

    private var kart: some View {
        VStack(alignment: .leading, spacing: normalize(12)) {
            Text(AppLocale.t("sk.kabuk.kart.etiket", value: "NEW IN 2.0"))
                .rdlYazi(.etiket)
                .skTekSatir()
                // Etiket = soluk (§0.3; denetim #9) — aynı rol, aynı görünüm.
                .foregroundStyle(Color.rdlSoluk)

            // ⚠ TEK SATIR SÖZLEŞMESİ — `metin_sigma_guard` Y3. İlk yazımda
            //   başlığı sarmalı yazdım ve nöbet haklı olarak kırmızı yandı:
            //   `.kartBasligi` rolünün sözleşmesi tek satırdır (§0.3), ve bir
            //   rol "bu sefer" gevşemez. Başlık zaten tek satıra sığar;
            //   sığmadığı gün küçülür, kırılmaz.
            Text(AppLocale.t("sk.kabuk.kart.baslik",
                             value: "Satoshi's Keyboard is here"))
                .rdlYazi(.kartBasligi)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("sk.kabuk.kart.govde",
                             value: "Same account, same progress — a different shell. "
                                  + "You can switch back any time in Settings › Mode."))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: normalizeWidth(8)) {
                dugme(AppLocale.t("sk.kabuk.kart.classic", value: "STAY IN CLASSIC"),
                      birincil: false) { yanitla(.classic) }
                dugme(AppLocale.t("sk.kabuk.kart.dene", value: "TRY IT"),
                      birincil: true) { yanitla(.sk) }
            }
            .padding(.top, normalize(4))
        }
        .padding(RDLOlcu.kartIcBosluk)
        // ⚠ KABUK ELLE KURULMAZ — `cardStyle()` ÇAĞRILIR.
        //   İlk yazımda kartın zeminini `RoundedRectangle().fill(...)` +
        //   ayrı bir `stroke` ile kendim kurdum; `kap_zemini_guard` Z1
        //   kırmızı yandı ve haklıydı: depodaki 669 kabın kanonik kabuğu
        //   `.cardStyle()`tır ve o kabuk yalnız dolgu değil, kartın
        //   DÖVÜLMÜŞ KENARINI da taşır. Elle kurulan her kabuk o kenarı
        //   sessizce düşürür — yeni bir lehçe doğar.
        //
        // 🔴 DOLGU `rdlZemin`, VARSAYILAN `kartZemini` DEĞİL — VE SEBEBİ
        //    KAREDE GÖRÜLDÜ. Varsayılan kart malzemesi Pro temasında siyah
        //    α0,2'dir; bir KARTIN üstünde durduğu ekran zaten opaktır, o
        //    yüzden orada doğrudur. Bu yüzey bir kart değil bir PERDEdir:
        //    ilk karede altındaki Activity ekranı kartın İÇİNDEN okunuyordu
        //    ("Barbell Modu" yazısı başlığın arkasından geçiyordu). Saydam
        //    bir perde ucuz durur (hüküm 38) ve okunmaz. `rdlZemin` ekranın
        //    kendi opak zeminidir; emsal `SKBilgiSayfasi:73`, aynı sınıf
        //    yüzey, aynı çözüm. Malzeme alfabesine yeni bir ad GİRMEZ —
        //    `cardStyle` zaten tek bir `fill(fill)` çağrısıdır.
        //    X127-4: açık temada beyaz örtü üstünde beyaz kart kenarsız kalıyordu → `rdlOrtuPaneli` (açıkta M0 `--panel`,
        //    öteki temalarda yine `rdlZemin`).
        .cardStyle(fill: .rdlOrtuPaneli)
    }

    private func dugme(_ metin: String, birincil: Bool,
                       _ eylem: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback(style: .light)
            eylem()
        } label: {
            Text(metin)
                .rdlYazi(.dugme)
                .skTekSatir()
                .foregroundStyle(birincil ? Color.inkOnAccent : Color.rdlMetin)
                .rdlTusIcBoslugu(.dugme)
                .frame(maxWidth: .infinity)
                // 44 pt DOKUNMA HEDEFİ — `hedef_alani_guard`ın yasası.
                .frame(height: normalize(44))
                // Dolgu kanon adıyla, ön plan rolle (ray pilinin gerekçesi).
                .background {
                    if birincil {
                        RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                            .fill(Color.brandCyan)
                    } else {
                        RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                            .stroke(Color.rdlCizgi, lineWidth: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func yanitla(_ secilen: KabukModu) {
        SKKabukKarti.yanitla(secilen)
        cevaplandi()
    }
}
