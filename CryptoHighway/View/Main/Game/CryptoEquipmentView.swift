//
//  CryptoEquipmentView.swift
//  CryptoHighway
//
//  Activity > CryptoHighway slot tap → push edilen Crypto Equipment sayfası.
//  2026-05-02: Eski sheet (`CryptoMarketEquipSection`) yerine bağımsız sayfa.
//  Görsel deneyim: LFAGame (LFA Equipment) ile birebir hizalı —
//  StarfieldBackdrop + concentric-rings hero + bgEnd card pattern + monospaced
//  HUD typography + accent solid CTA.
//

import SwiftUI
import Kingfisher

struct CryptoEquipmentView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var lfaVM: LFAViewModel
    /// 2026-07-05 — Klavye kuşanma tutorial'ı (keyboard-required UX ayağı).
    @EnvironmentObject var coachmark: TutorialCoordinator

    @State private var selectedSlot: Int? = nil
    @State private var showPickerSheet: Bool = false
    @State private var showActionSheet: Bool = false

    // LFALaserView / LFAGame ile birebir.
    private static var accent: Color { Color.brandCyan }
    private static var textBright: Color { Color.rdlMetinYumusak }
    private static var textMuted: Color { Color.brandMuted }
    private static var bgEnd: Color { TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlZemin }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {

                ScrollView(showsIndicators: false) {
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    ZStack(alignment: .top) {
                        StarfieldBackdrop(
                            starCount: 36,
                            height: normalizeHeight(280),
                            accent: Self.accent
                        )

                        VStack(spacing: normalizeHeight(32)) {
                            heroSection
                                .padding(.top, normalizeHeight(20))
                                .coachmarkAnchor("equip.hero")

                            // THE FOOTING — oyuncunun kendi yazdığı dizilim.
                            // Sayfanın TEPESİNDE duruyor çünkü dizilim
                            // kuşanmadan ÖNCE hatırlanır; aşağıda dursaydı
                            // oyuncu altı yuvayı elleriyle kurduktan sonra
                            // görürdü ve emek zaten harcanmış olurdu.
                            FootingSerit(alan: .crypto)
                                .padding(.horizontal, normalizeWidth(16))

                            // EQUIPMENT SLOTS card
                            cardWrap {
                                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                                    Text(AppLocale.t("equip.slots.title"))
                                        .foregroundStyle(Self.accent)
                                        .rdlYazi(.bolum)

                                    HStack(spacing: normalizeWidth(12)) {
                                        ForEach(1...3, id: \.self) { slot in
                                            equipSlotCard(
                                                slot: slot,
                                                item: lfaVM.cryptoEquippedItem(forSlot: slot)
                                            )
                                        }
                                    }
                                    .coachmarkAnchor("equip.slots")
                                }
                            }

                            Spacer().frame(height: normalizeHeight(40))
                        }
                        // 🔴 SAYFA KENARI HİZAYA ÇEKİLDİ (20pt → 16pt · 2026-09-15 · hüküm 21.233)
                        //    39 sayfanın 32'si 16pt; bu sayfaya girince bütün
                        //    içerik 4pt içeri kayıyordu.
                        .padding(.horizontal, normalizeWidth(16))
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .pageTitle(AppLocale.t("page.cryptoEquipment"))
        .onAppear {
            // İlk girişte klavye-kuşanma turu (bir kez; coach_cryptoEquip_done).
            coachmark.startIfNeeded(.cryptoEquip)
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`);
        // LFAEquipmentSection ile aynı rol, davranış aynen.
        .task {
            lfaVM.fetchCryptoEquippedItems()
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
                lfaVM.fetchCryptoAvailableItems()
                showPickerSheet = true
            }
            Button(AppLocale.t("item.unequip"), role: .destructive) {
                guard let slot = selectedSlot else { return }
                lfaVM.unequipCryptoItem(slot: slot)
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: - Hero Section

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(20)) {
            ZStack {
                Circle()
                    .stroke(Self.accent.opacity(0.18), lineWidth: 1)
                    .frame(width: normalize(140), height: normalize(140))

                Circle()
                    .stroke(Self.accent.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(96), height: normalize(96))

                Image(systemName: "keyboard")
                    .font(.system(size: normalize(32), weight: .semibold))
                    .foregroundStyle(Self.accent)
            }

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("lfa.equipment.cryptoTitle"))
                    .foregroundStyle(Self.accent)
                    .rdlYazi(.bolum)

                Text(AppLocale.t("etiket.loadout"))
                    .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.textBright)
                    .tracking(0.5)

                Text(AppLocale.t("cryptoEquip.intro"))
                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .regular))
                    .foregroundStyle(Self.textMuted.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.top, normalizeHeight(4))
            }
        }
    }

    // MARK: - Card Wrapper

    @ViewBuilder
    private func cardWrap<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap_zemini numune)
            //    Reader ekipman sayfasını İKİ KEZ adıyla işaret etti:
            //    *"lfa equipment sayfasını geçiştirdin, hâlâ authenticity yok."*
            //    Ölçüm sebebi gösterdi: bu ekranda 8 kap var ve KANONİK KABUK
            //    ÇAĞRISI SIFIRDI — her kap kendi yarıçapını (16/12/8), kendi
            //    dolgusunu ve kendi kenarını icat ediyordu.
            //
            //    ⚠ VE BU ELLE YAZILAN ŞEY ZATEN KANONUN KENDİSİYDİ: kenar
            //      `accent.opacity(0.18)` — `cardStyle`ın `accentBorder()`i
            //      birebir aynı sayı. Yani kod, kanonu KOPYALIYOR ama
            //      ÇAĞIRMIYORDU; kanona gelen her iyileştirme (dövülmüş
            //      bizote) bu yüzeye HİÇ ULAŞMIYORDU.
            .cardStyle(
                cornerRadius: normalize(16),
                accent: Self.accent,
                fill: TemaYonetici.ortak.etkinTema == .pro ? Self.bgEnd.opacity(0.5) : Color.rdlKart
            )
    }

    // MARK: - Slot Card

    private func equipSlotCard(slot: Int, item: EquippedGameItem?) -> some View {
        Button {
            hapticFeedback()
            selectedSlot = slot
            if item != nil {
                showActionSheet = true
            } else {
                lfaVM.fetchCryptoAvailableItems()
                showPickerSheet = true
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                if let item {
                    TierFrameView(tier: item.tierInfo.tier, size: .small, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                    }

                    // 🔴 İKİZ KUSUR (2026-09-14 · indeks:21.199). Hemen ÜSTTE
                    //    bir `TierFrameView` var — kademe ÇERÇEVEDE söyleniyor.
                    //    Adın da kademe rengini taşıması, kartı o renge boyar
                    //    ve kazanılan parça bir hata yüzeyi gibi okunur
                    //    (LFA ekipman ekranında piksel ölçüldü: %19 kırmızı).
                    Text(item.displayName)
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                        .foregroundStyle(Self.textMuted.opacity(0.3))
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .overlay(
                            Image(systemName: "plus")
                                .font(.system(size: normalize(16), weight: .medium))
                                .foregroundStyle(Self.textMuted.opacity(0.5))
                        )

                    Text(AppLocale.t("equip.slot.label", slot))
                        .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Self.textMuted.opacity(0.6))
                    // Standing etiket — Klavye sözleşmesi coachmark'a gömülü
                    // kalmasın: pozisyon açmanın ön şartı SLOTUN ÜSTÜNDE yazar.
                    Text(AppLocale.t("equip.slot.keyboard"))
                        .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .semibold))
                        .tracking(0.5)
                        .foregroundStyle(Self.textMuted.opacity(0.5))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(8))
            // ⚖ KANONA ÇEKİLMEDİ — SEBEBİ BU: bu kabın KENARI bir DURUM
            //   sinyali taşıyor (kuşanılmış → aksan 0.35 · boş → sessiz 0.15).
            //   `cardStyle`ın kenarı tek ve sabittir (`accentBorder()` 0.18);
            //   kabuğa geçmek "dolu mu boş mu" ayrımını SİLERDİ. Kanon bir
            //   ANLAMI yutuyorsa kanon değil KAYIP olur. Kabuğa durum-kenarı
            //   eklemek ayrı bir karardır, bu turda yapılmadı.
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlCukur(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(
                                item != nil ? Self.accent.opacity(0.35) : Self.textMuted.opacity(0.15),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Picker Sheet

    private var itemPickerSheet: some View {
        // Sadece SEÇİLİ slot'a takılı item gizlenir; başka slot'lardaki
        // equipped item'ler picker'da kalır (swap akışı için zorunlu).
        // User raporu: "inventorymde daha iyi klavyeler var, listede
        // gözükmüyorlar" — eski global filter (tüm slot'lar) çok agresifti.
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
        let mevcutEsya = selectedSlot.flatMap { lfaVM.cryptoEquippedItem(forSlot: $0) }
        let currentSlotItemId = mevcutEsya?.id
        let pickerItems = lfaVM.cryptoAvailableItems.filter { $0.id != currentSlotItemId }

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
                    // i18n:[K] 2026-09-10 — EŞYA ADI — [K] mühürlü kanonik ad.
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


            if pickerItems.isEmpty {
                Spacer()
                // Adım 6 altın standart — boş durum çıkmaz değil kapıdır:
                // glif → başlık → sebep → yönlendiren buton (Inventory emsali).
                // Buton sheet'i kapatır ve item'in KAYNAĞINA götürür.
                EmptyListView(
                    title: AppLocale.t("equip.empty.title"),
                    subtitle: AppLocale.t("equip.empty.reason.keyboard"),
                    actionTitle: AppLocale.t("equip.empty.cta"),
                    action: {
                        showPickerSheet = false
                        router.pushLFA()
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
                                lfaVM.equipCryptoItem(userItemId: item.id, slot: slot) {
                                    showPickerSheet = false
                                }
                            } label: {
                                HStack(spacing: normalizeWidth(12)) {
                                    TierFrameView(tier: item.tierInfo.tier, size: .medium) {
                                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        // 🔴 İKİZ KUSUR (indeks:21.199) — satırın
                                        //    SOLUNDA `TierFrameView(.medium)` var.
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
