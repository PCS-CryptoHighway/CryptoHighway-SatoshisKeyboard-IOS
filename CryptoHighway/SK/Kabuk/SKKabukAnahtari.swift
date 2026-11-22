//
//  SKKabukAnahtari.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B4)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `Classic | Satoshi's Keyboard` anahtarı. Plan §0.3 (h.46) anahtarı ÜÇ yere
//  koyar — Ayarlar › Mode · 2.0'ın ilk açılış kartı · iki çekmecenin tepesi —
//  ve burada TEK BİR bileşen olmasının sebebi §0.3'ün rol kuralıdır:
//  *"aynı rol = aynı görünüm, iki gramerde."* Üç yerde üç kopya, üç gün sonra
//  üç ayrı görünümdür.
//
//  ═══ NİYE CLASSIC'TE DE ROL TOKEN'LARI (yeni ham renk YOK) ════════════════
//  Bu anahtar Classic'in çekmecesinde de aynı rollerle çizilir ve bu bir
//  tesadüf değil, ölçülmüş bir seçim: bugünkü varsayılan tema `.pro`dur ve
//  `.pro`da `rdlMetin` → `colorTextDark`, `rdlZemin` → `colorBackgroundDark`,
//  yani ROLLER Classic'in kendi paletini çözer (`Color.swift` · "PRO → ASSET"
//  dalı). Böylece:
//   · Classic'te yabancı durmaz — aynı değerleri okur,
//   · dosyaya YEDİNCİ bir ham hex girmez (Reader'ın 1a hükmü: *"6 renk
//     literaline el sürülmez"* — biz de yenisini eklemeyiz),
//   · tema bir gün çevrildiğinde anahtar da onunla birlikte döner.
//
//  ═══ NİYE ÖNCE ÇEKMECE KAPANIR, SONRA KABUK DEĞİŞİR ═══════════════════════
//  Kabuk değişimi kök ağacını yıkar. O yıkım bir çekmece açıkken olursa
//  oyuncu kapanmayan bir panelin altından başka bir uygulamaya düşer. Bu
//  yüzden `kapanis` çağrılır ve kabuk değişimi ona verilir: SK çekmecesi işi
//  kapanış ANİMASYONU bitince koşturur (`SKCekmece.kapat(sonra:)`, #50),
//  Classic yan menüsü kendi 0,18 sn'siyle — "önce kapan, sonra yürü".
//

import SwiftUI

struct SKKabukAnahtari: View {

    /// Çağıran yerin kapanışı (çekmece kapatma). Ayarlar'da ve kartta YOK —
    /// orada kapanacak bir panel de yoktur.
    /// Kapanış: verilen işi kapanış BİTİNCE çağırır (#50; `SKCekmece.kapat`).
    var kapanis: ((@escaping () -> Void) -> Void)?

    /// "MODE" etiketi çizilsin mi. Ayarlar'da `false`: o sayfanın kendi
    /// bölüm başlığı zaten "Mode" diyor ve aynı kelimeyi iki kez basmak
    /// oyuncuya bir şey söylemez, yalnız yer kaplar.
    var baslikGoster: Bool = true

    @ObservedObject private var secim = SKKabukSecimi.ortak

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            if baslikGoster {
                Text(AppLocale.t("sk.kabuk.baslik", value: "MODE"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
            }

            // X417 (TF 2017 son tarama 3 ✗7, `son-tarama-bb93d7ef/tr/w5-AX1-cekmece.png` · `en/w6-AX1-drawer.png`): AX1'de
            // «SATOSHI'S KE…» kesikti, «CLASSIC» tam boyda — aynı rolde iki görünüm. Pro dilim kontrolüyle aynı rol ve aynı
            // kural (`DoctrineSegmentedControl.dizilim`, Onay 294 · 1.d ortak oran + Onay 292 kalem 5 «sığmazsa alt alta»):
            // iki ad TEK oranla şerit merdiveninde küçülür; tabanda da yarıma sığmazsa yakalar alt alta (tam genişlik, aynı
            // sıra). Tek tek `minimumScaleFactor` YOK.
            let d = duzen
            let yerlesim = d.altAlta ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
            yerlesim {
                ForEach(KabukModu.allCases, id: \.self) { kabuk in
                    yaka(kabuk, oran: d.oran)
                }
            }
            .padding(RDLOlcu.seritKapPayi)   // X60-G · ölçeksiz kap payı: dış boy her ekranda 48
            .background { olcuKopyalari }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { kontrolEni = $0 }
            // §0.3 rol tablosu: birincil düğme köşesi (ray pilinin aynısı).
            .overlay(
                RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                    .stroke(Color.rdlCizgi, lineWidth: 1)
            )
            .accessibilityElement(children: .contain)
            .accessibilityLabel(AppLocale.t("sk.kabuk.baslik", value: "MODE"))
        }
    }

    @State private var adEnleri: [KabukModu: CGFloat] = [:]
    private var adDogal: CGFloat { adEnleri.values.max() ?? 0 }
    @State private var kontrolEni: CGFloat = 0
    /// Yakanın iç payı yok (yazı dilimin ortasında); kap payı kontrolün kendi dolgusu (`kontrolEni` onu da içerir).
    private var duzen: (oran: CGFloat, altAlta: Bool) {
        DoctrineSegmentedControl.dizilim(dogal: adDogal, kontrol: kontrolEni, adet: KabukModu.allCases.count,
                                         icPay: 0, aralik: 0, kapPayi: RDLOlcu.seritKapPayi)
    }

    /// X417 ölçü kopyaları: ölçek 1, kısıtsız, çizilmez (ortak oranın doğal eni; dizilimden bağımsız).
    private var olcuKopyalari: some View {
        ZStack {
            ForEach(KabukModu.allCases, id: \.self) { kabuk in
                Text(AppLocale.t(kabuk.dilAnahtari, value: kabuk.etiket))
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .environment(\.skYaziOlcegi, 1)
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { adEnleri[kabuk] = $0 }
            }
        }
        .hidden()
        .accessibilityHidden(true)
    }

    private func yaka(_ kabuk: KabukModu, oran: CGFloat) -> some View {
        let secili = kabuk == secim.mod
        return Button {
            hapticFeedback(style: .light)
            degistir(kabuk)
        } label: {
            // X417: ORTAK oran (`oran`); sözleşmenin tabanı yalnız oran seçildikten sonra kalan güvence (oran sığanı seçer).
            Text(AppLocale.t(kabuk.dilAnahtari, value: kabuk.etiket))
                .rdlYazi(.rozet)
                .skSatirSarar(dogalEn: true)
                .environment(\.skYaziOlcegi, oran)
                .foregroundStyle(secili ? Color.inkOnAccent : Color.rdlSoluk)
                // X60-G (547 çapraz C7): dilim yazı + 2×6 ölçekli dolgu idi → SE 18 pt, 402 pt 22 pt.
                // Pro'daki `DoctrineSegmentedControl` ile aynı rol: dilim dokunma tabanı (44, ölçeksiz),
                // kap payıyla şerit `RDLOlcu.seritBoyu` (48).
                .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
                // ⚠ MALZEME KANON ADIYLA YAZILIR (ray pilinin kendi gerekçesi):
                //   `Color.rdlVurgu` tanımı gereği `brandCyan`dır; rol adıyla
                //   yazılan bir DOLGU aynı rengin ikinci yazımını
                //   `kap_zemini_guard`ın alfabesine sokar. Ön plan rolle,
                //   dolgu kanonla konuşur.
                .background {
                    if secili {
                        RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                            .fill(Color.brandCyan)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }

    /// Seçili yakaya basmak hiçbir şey yapmaz — kök ağacını boşuna yıkmayız.
    private func degistir(_ kabuk: KabukModu) {
        guard kabuk != secim.mod else { return }
        guard let kapanis else {
            secim.sec(kabuk)
            return
        }
        kapanis { secim.sec(kabuk) }
    }
}
