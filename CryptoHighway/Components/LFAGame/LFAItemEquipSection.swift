//
//  LFAItemEquipSection.swift
//  CryptoHighway
//
//  LFA hub sayfasındaki 3 equipment slot — item giyim/çıkarma
//

import SwiftUI
import Kingfisher

struct LFAItemEquipSection: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var lfaVM: LFAViewModel
    // Adım 6 — boş durumun yönlendiren butonu odaya push atar.
    @EnvironmentObject private var router: MainFlowRouter

    @State private var selectedSlot: Int? = nil
    @State private var showPickerSheet: Bool = false
    @State private var showActionSheet: Bool = false
    /// THE ANTEROOM ② — seçicideki etki-türü süzgeci; sheet her açılışta temiz başlar.
    @State private var secilenTur: ItemBlueprint? = nil

    /// KADEMELİ VARIŞ (2026-09-14 · indeks:21.197) — üç yuva birlikte PATLAMAZ,
    /// soldan sağa oturur. Tek jest: 2×35 ms gecikme + 220 ms varış = 290 ms,
    /// `panel`in kendi süresinin mertebesinde.
    @State private var vardi = false

    /// TÖREN TETİĞİ — yuva başına SON damga.
    /// ⚠ Doğrudan `lfaVM.kusanmaDamgasi` tetik olarak verilemez: 2. yuva
    /// davrandığında 1. yuvanın tetiği de (damga → 0) DEĞİŞİR ve o da kutlar.
    /// Her yuva yalnız KENDİ damgasını saklar; ötekiler kımıldamaz.
    @State private var sonDamga: [Int: Int] = [:]

    // 🔴 YUVALANMA OKUNMUYORDU (2026-09-14 · indeks:21.202)
    //    `cardWrap` kabı r=12 ve İÇİNE konan kutular da r=12'ydi. Aynı
    //    yarıçap iki kademede birden kullanılınca göz kabı içerikten
    //    AYIRAMAZ — ekran yuvalanmış bir düzen değil, üst üste yığılmış
    //    kutular gibi okunur. Alfabe zaten dardı ({8, 12, kapsül}); kusur
    //    harf SAYISINDA değil, harflerin bir KADEME taşımamasındaydı.
    // ⇒ KAP r=12 · KABIN İÇİ r=8 · kapsül yalnız BİRİNCİL EYLEM · çember
    //   yalnız ikon-buton.
    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text("EQUIPMENT")
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(Color.rdlSolukIkincil)
                .tracking(1.5)

            HStack(spacing: normalizeWidth(12)) {
                ForEach(1...3, id: \.self) { slot in
                    equipSlotCard(
                        slot: slot,
                        item: lfaVM.equippedItem(forSlot: slot)
                    )
                    .opacity(vardi ? 1 : 0)
                    .offset(y: vardi ? 0 : normalizeHeight(8))
                    .animation(
                        RDLMotion.honest(RDLMotion.reveal)?
                            .delay(RDLMotion.staggerDelay(slot - 1)),
                        value: vardi
                    )
                }
            }

            // 🔴 SAYFA KENDİ BAŞLIĞINDAKİ SÖZÜ TUTMUYORDU (2026-09-15 · 21.206)
            //    "Loadout & Stats. Earned gear. SHARPER CHAINS." diyor ama
            //    zincire ne olduğunu hiçbir yerde söylemiyordu. Yan yana üç
            //    yalıtık sayı bir ENVANTERDİR; LOADOUT ise SONUCU OLAN bir
            //    yapılandırmadır.
            //
            // ⚠ Yeni sayı türetilmedi. Buradaki üç değer, PLAY'e basıldığında
            //   motorun yüklediği üç girdinin TA KENDİSİ (zincir ölçüldü:
            //   LFAViewModel → LFAButton:182-185 → configureEquipmentStats).
            //   Yuva "bu parça ne", bu şerit "koşu ne alıyor" der.
            TasinanYuk(
                tapTavani: lfaVM.cpsMaxLimit,
                omegatsuCarpani: lfaVM.mugetsuMultiplier,
                atesYigini: lfaVM.cpsPerTrigger
            )
            .padding(.top, normalizeHeight(8))
            .opacity(vardi ? 1 : 0)
            .animation(
                RDLMotion.honest(RDLMotion.reveal, travel: false)?
                    .delay(RDLMotion.staggerDelay(3)),
                value: vardi
            )
        }
        .onAppear {
            vardi = true
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`);
        // LFAEquipmentSection ile aynı rol, davranış aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            lfaVM.fetchEquippedItems()
        }
        .onChange(of: lfaVM.kusanmaDamgasi) { _, yeni in
            guard let slot = lfaVM.kusanmaSlotu else { return }
            sonDamga[slot] = yeni
        }
        .sheet(isPresented: $showPickerSheet) {
            itemPickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .confirmationDialog(
            AppLocale.t("equip.slot.label", selectedSlot ?? 1),   // Onay 287 G11 (6a)
            isPresented: $showActionSheet,
            titleVisibility: .visible
        ) {
            Button(AppLocale.t("item.swap")) {
                lfaVM.fetchAvailableItems()
                secilenTur = nil
                showPickerSheet = true
            }
            Button(AppLocale.t("item.unequip"), role: .destructive) {
                guard let slot = selectedSlot else { return }
                lfaVM.unequipItem(slot: slot)
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: - Slot Card

    private func equipSlotCard(slot: Int, item: EquippedGameItem?) -> some View {
        Button {
            SFXManager.shared.haptic(.selectionChange)
            selectedSlot = slot
            if item != nil {
                showActionSheet = true
            } else {
                lfaVM.fetchAvailableItems()
                secilenTur = nil
                showPickerSheet = true
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                if let item {
                    TierFrameView(tier: item.tierInfo.tier, size: .small, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                    }

                    // 🔴 SLOT, ÇERÇEVENİN SÖYLEDİĞİNİ TEKRAR EDİYORDU
                    //    (2026-09-14 · `karne/probe/equip-alt.png`)
                    //
                    // Burada `item.displayName` basılıyordu ve o ad
                    // `formatItemName` ile şöyle kuruluyor:
                    //      "Primal Ancient" + " " + name
                    //           ↑ TIER                ↑ EŞYANIN KENDİ ADI
                    //
                    // Ama TIER ZATEN ÇERÇEVEDİR: hemen üstteki
                    // `TierFrameView(tier:)` rengi, motifi ve kenarı
                    // kademeden alır. Yani slot, ~118pt'lik genişliğinin
                    // YARISINI çerçevenin söylediğini TEKRAR ETMEYE
                    // harcıyor, geriye kalan yarıda 30 karakterlik adı
                    // 7pt'ye indirip (0.7 ölçek) YİNE kırpıyordu.
                    //
                    // Karede üç slot da böyle görünüyordu:
                    //   "Primal Ancient Ultimate Master"
                    //   "Primal Ancient APS Master"
                    //   "Primal Ancient Prism Refractor"
                    // Üçü de kırmızı, üçü de kırpık, üçü de OKUNAMIYOR —
                    // oyuncu NE TAŞIDIĞINI göremiyordu.
                    //
                    // ⇒ İKİ KANAL, İKİ OLGU, TEKRAR YOK:
                    //     çerçeve → KADEME     ·     yazı → EŞYANIN ADI
                    //   Kademenin SEVİYESİ (`+N`) çerçevede YOKTUR; o yüzden
                    //   ayrı ve küçük bir çentik olarak kalır.
                    // 🔴 KART BİR ALARM GİBİ GÖRÜNÜYORDU (2026-09-14 · indeks:21.199)
                    //    Kare `karne/probe/equip-alt.png`: doygun pikselin
                    //    **%19'u KIRMIZI, %6,6'sı TURUNCU** — ve hepsi bu üç
                    //    karttan geliyordu. Sebep, kademe renginin BEŞ ayrı
                    //    yüzeye birden basılmasıydı: çerçeve kenarı · çerçeve
                    //    parıltısı · ikon zemini · AD · GÜÇ DEĞERİ.
                    //    Üç kart × beş kırmızı yüzey = oyuncunun kazandığı en
                    //    değerli şeyler, bir hata ekranı gibi okunuyordu.
                    //
                    // ⚠ Kendi kuralımı yarım uygulamışım: iki tur önce
                    //   "çerçeve KADEME, yazı AD" diye yazdım ve yazının
                    //   İÇERİĞİNİ düzelttim — ama RENGİNİ kademede bıraktım.
                    //
                    // ⇒ KART BAŞINA TEK KADEME YÜZEYİ: kademe yalnız ÇERÇEVEdedir.
                    //   AD okunabilirlik rengindedir · GÜÇ kazanç rengindedir
                    //   (brandCyan — ekranın PLAY ile paylaştığı tek aksan).
                    VStack(spacing: normalizeHeight(2)) {
                        Text(item.name)
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.85)
                        // 🔴 EKRAN KENDİ SÖZÜNÜ TUTMUYORDU (2026-09-14).
                        //
                        // Sayfanın başlığı aynen şunu vaat ediyor:
                        //      "Earned gear. SHARPER CHAINS."
                        // Ama slot yalnız ADI basıyordu; kuşanılan parçanın
                        // zinciri NASIL keskinleştirdiği HİÇBİR YERDE yazmıyordu.
                        //
                        // ⚠ VE VERİ ZATEN VARDI, sadece YANLIŞ YERDEYDİ:
                        //   `statSatiri` seçici sayfasında (picker) basılıyor —
                        //   yani oyuncu SEÇERKEN gücü görüyor, KUŞANDIKTAN
                        //   sonra o bilgi kayboluyordu. Kararın bilgisi karardan
                        //   sonra silinmiş oluyordu.
                        //
                        // ⇒ Slota `statMetni` (yalnız DEĞER) kondu: adın kendisi
                        //   statın TÜRÜNÜ zaten söylüyor ("APS Master" → APS),
                        //   eksik olan tek olgu DEĞERDİ.
                        //   Tam etiket ("Omegatsu Multiplier ×6") seçicide ve
                        //   dokunuşla açılan sayfada kalır — 118pt'lik bir
                        //   yuvaya sığmaz ve sığdırmaya çalışmak yine kırpardı.
                        //
                        // ⚠ `statMetni` MOTORA BAĞLI OLMAYAN taslakta `nil` döner
                        //   ve o zaman HİÇBİR ŞEY çizilmez — dosyanın kendi
                        //   kuralı: *"olmayan güç yazılmaz"*. Uydurulmuş bir
                        //   sayı, boş bir slottan daha kötüdür.
                        // ⚠ KAYNAK `KunyeEtkiDali` — `ItemBlueprint` DEĞİL.
                        //   Eskisi 5 kod tanıyordu, bu 8 tanıyor ve SUNUCU
                        //   AYNASIDIR (nöbet Y1 birebir eşliyor). Eşya
                        //   sayfası da aynı tablodan okur: bir eşya artık
                        //   iki ekranda AYNI şeyi söylüyor.
                        if let dal = KunyeEtkiDali.coz(item.itemCode),
                           let guc = dal.kisaIsaret(level: item.level ?? 0) {
                            RDLCarpanliMetin(guc)   // Künye kısa işareti `25x`: kasa x'i büyütmez
                                .rdlYazi(.satir)
                                .foregroundStyle(Color.brandCyan)
                        } else if let dl = item.tierInfo.displayLevel {
                            // Gücü olmayan parçada seviye çentiği kalır —
                            // çerçevenin taşımadığı tek olgu odur.
                            Text("+\(dl)")
                                .rdlYazi(.satir)
                                .foregroundStyle(Color.rdlSoluk)
                        }
                    }
                } else {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                        .foregroundStyle(Color.rdlMetin.opacity(0.2))
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .overlay(
                            Image(systemName: "plus")
                                .font(.system(size: normalize(16), weight: .medium))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        )

                    Text(AppLocale.t("equip.slot.label", slot))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    // Standing etiket (derin-okuma OPEN kalemi) — boş slot
                    // yalnız numara değil, İLERLETEN davet taşır (E-01 dili).
                    Text(AppLocale.t("equip.slot.tap"))
                        .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .semibold))
                        .tracking(0.5)
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(8))
            .background {
                TransparentBlurView(removeAllFilters: true)
                    .blur(radius: 4, opaque: true)
                    .background(Color.rdlMetin.opacity(0.05))
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(8))
                    .stroke(
                        item != nil ? Color.brandCyan.opacity(0.3) : Color.rdlMetin.opacity(0.1),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
        // 🔴 KUŞANMA ANI ARTIK GÖRÜLÜYOR (2026-09-14 · indeks:21.197).
        //    Eskiden eşya yuvaya IŞINLANIYORDU: sheet kapanıyor, liste
        //    sunucudan tazeleniyor, eşya bir sonraki karede ORADA oluyordu.
        //    Artık davranan yuva TEK ATIŞLIK üç vuruşlu töreni oynar
        //    (çarpma 0.08 → tutuş 0.22 → oturuş 0.14 = 0.44 ≈ `arrive`).
        //
        //    Halkanın rengi MARKA rengi değil, gelen parçanın KENDİ kademe
        //    rengidir — tören neyin olduğunu renkle de söyler. Boş yuvada
        //    (çıkarma) kademe rengi yoktur; kenar rengi kullanılır, çünkü
        //    çıkarma bir kazanım değildir ve öyle parlamamalıdır.
        .torenVurusu(
            tetik: sonDamga[slot] ?? 0,
            vurgu: item?.tierInfo.tier.nameColor ?? Color.rdlMetin.opacity(0.35),
            kose: normalize(8)
        )
    }

    // MARK: - Picker Sheet

    private var itemPickerSheet: some View {
        // Slot-spesifik filter — sadece SEÇİLİ slot'taki item gizlenir;
        // başka slot'lardaki equipped item'ler swap için picker'da kalır.
        // Eski global filter (tüm equipped) inventory'deki item'leri
        // tamamen gizliyordu — user raporu: "daha iyi item'lerim var ama
        // listede gözükmüyor".
        // ═══ KIYAS (2026-09-09) — ÜÇ İKİZ BİRLİKTE ═══════════════════════
        // 🔴 SEÇİCİ, SLOTTAKİNİ LİSTEDEN ÇIKARIYOR (`filter { $0.id != ... }`)
        // ve başlıkta yalnız "Equip to Slot N" yazıyordu: aday ile slottaki
        // eşya ASLA aynı ekranda değildi. Oyuncu neyi neyle değiştirdiğini
        // göremeden kuşanıyordu. Aynı desen üç dosyada birden yaşıyor
        // (LFAItemEquipSection · CryptoMarketEquipSection · CryptoEquipmentView)
        // ve üçü AYNI turda kapanır — tek yerde kapatılan kusur ikizinde
        // yaşar ([[feedback_ikiz_ekran]]).
        //
        // ⚠ Kıyas SEVİYEYLE sınırlı değil: motora bağlı taslakta stat da
        // yazılır (salt-okur; `computeStat` DONUK).
        let mevcutEsya = selectedSlot.flatMap { lfaVM.equippedItem(forSlot: $0) }
        let currentSlotItemId = mevcutEsya?.id
        let adaylar = lfaVM.availableItems.filter { $0.id != currentSlotItemId }
        // THE ANTEROOM ② (2026-09-10) — kısa liste ETKİ TÜRÜNE göre süzülür;
        // sıralama yalnız aynı birim içinde. Gerekçe ve ölçüm: Anteroom/AnteroomShortlist.swift.
        let pickerItems = AnteroomShortlist.apply(adaylar, kind: secilenTur)

        return VStack(spacing: 0) {
            Text(AppLocale.t("equip.toSlot", selectedSlot ?? 1))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            // Slottaki mevcut eşya — ADIYLA, seviyesiyle ve (varsa) statıyla.
            if let mevcut = mevcutEsya {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("equip.current.label"))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.satir)
                    // i18n:[K] 2026-09-10 — EŞYA ADI — [K] mühürlü kanonik ad; çeviri eşyanın kimliğini böler.
                    // ⚠ BURASI İSTİSNADIR VE GEREKÇESİ ÖLÇÜLDÜ: bu satırın
                    //   yanında ÇERÇEVE YOK (tek satırlık "şu an takılı"
                    //   başlığı). Kademe kapta yaşar kuralı, kap OLMADIĞINDA
                    //   kademeyi sessizleştirmeyi değil, TEK KANALA düşmeyi
                    //   gerektirir — yoksa oyuncu neyi neyle değiştirdiğini
                    //   göremez. Nöbet B2 dosya bazlı saydığı için bu satır
                    //   açıkça işaretlenir; sayı düşerse mandal kilitlenir.
                    Text(mevcut.displayName)
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(mevcut.tierInfo.tier.nameColor)
                        .lineLimit(1)
                    if let taslak = ItemBlueprint.from(itemCode: mevcut.itemCode),
                       let etki = taslak.statSatiri(level: mevcut.level ?? 0) {
                        Text(etki)
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.rdlSoluk)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(8))
                .accessibilityElement(children: .combine)
            }

            // THE ANTEROOM ② — süzgeç çipleri: yalnız listede adayı olan türler
            // çip olur, yani süzgeç boş liste üretemez (aşağıdaki boş durum
            // "eşyan yok" der ve o cümle yalnız GERÇEKTEN eşya yokken doğrudur).
            if !adaylar.isEmpty {
                AnteroomShortlistFilterRow(items: adaylar, secilen: $secilenTur)
            }

            if pickerItems.isEmpty {
                Spacer()
                // Adım 6 altın standart — çıplak "No items available" yerine
                // sebep + yönlendiren buton (Inventory emsali, tek kanonik ses:
                // drop'un kaynağı Omegatsu'dur). Buton sheet'i kapatır, oyuncuyu
                // odaya götürür.
                EmptyListView(
                    title: AppLocale.t("equip.empty.title"),
                    subtitle: AppLocale.t("equip.empty.reason"),
                    actionTitle: AppLocale.t("equip.empty.cta"),
                    action: {
                        showPickerSheet = false
                        router.pushLFAPlay()
                    }
                )
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(pickerItems) { item in
                            Button {
                                hapticFeedback()
                                guard let slot = selectedSlot else { return }
                                lfaVM.equipItem(userItemId: item.id, slot: slot, tier: item.tierInfo.tier, itemCode: item.itemCode) {
                                    showPickerSheet = false
                                }
                            } label: {
                                HStack(spacing: normalizeWidth(12)) {
                                    TierFrameView(tier: item.tierInfo.tier, size: .medium, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        // 🔴 AYNI KUSUR, AYNI DOSYADA (indeks:21.199)
                                        //    Bu satırın SOLUNDA zaten bir
                                        //    `TierFrameView(size: .medium)` duruyor —
                                        //    yani kademe ÇERÇEVEDE söyleniyor. Adın da
                                        //    kademe rengini taşıması, yuvadaki kartta
                                        //    düzelttiğim kusurun seçicideki İKİZİDİR
                                        //    ([[feedback_ikiz_ekran]]) ve nöbet B2 onu
                                        //    ben "bitti" dedikten SONRA yakaladı.
                                        Text(item.displayName)
                                            .font(.inter(normalize(14), weight: .semibold))
                                            .foregroundStyle(Color.rdlMetin)

                                        Text("Qty: \(item.availableQuantity)")
                                            .font(.inter(normalize(11), weight: .medium))
                                            .foregroundStyle(Color.rdlSolukIkincil)
                                        if let taslak = ItemBlueprint.from(itemCode: item.itemCode),
                                           let etki = taslak.statSatiri(level: item.level ?? 0) {
                                            // Adayın statı — kıyasın öteki yarısı.
                                            Text(etki)
                                                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                                .foregroundStyle(Color.rdlSoluk)
                                                .lineLimit(1)
                                        }
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: normalize(12)))
                                        .foregroundStyle(Color.rdlSolukIkincil)
                                }
                                .padding(normalizeWidth(12))
                                // 🔴 KENAR ARTIK KARTIN — VIP'İN DİLİ (2026-09-15 · hüküm 21.230)
                                //    VIP ölçüldü: kaplarının kenarının 5/5'i KARTIN KENDİ AKSANI,
                                //    sabit bir marka rengi DEĞİL. Reader'ın "anatomik nizam" dediği
                                //    şeyin bir parçası bu: her kap kim olduğunu KENARIYLA söylüyor.
                                //    Bu satır bir EŞYAYI gösteriyor ve eşyanın kimliği kademesidir —
                                //    ikonu zaten `TierFrameView(tier:)` ile o rengi taşıyor, kabı
                                //    taşımıyordu. Yetenek kanonda ZATEN VARDI (`accent:`); 69
                                //    çağrının yalnız 7'si kullanıyordu.
                                .cardStyle(
                                    cornerRadius: normalize(8),
                                    accent: item.tierInfo.tier.frameBorderColor
                                )
                            }
                            .buttonStyle(LFAPressStyle())
                            .disabled(lfaVM.isEquipActionLoading)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }
}
