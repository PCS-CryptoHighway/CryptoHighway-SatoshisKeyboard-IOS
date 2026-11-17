//
//  ShowcaseManagement.swift
//  CryptoHighway
//
//  🔴 1.000 GOLD'LUK SLOT ATIL DURUYORDU (kapandı 2026-09-09).
//
//  `ShowcaseViewModel.toggleItem` tavanı 2026-08-23'te sunucuya bağlandı ve
//  kendi başlığı "ikizi burada duruyordu" diye yazdı. Ama İKİZİN İKİZİ bu
//  DOSYADAYDI: burada DÖRT ayrı sabit `3` vardı —
//    · sayaç paydası          "N / 3"
//    · boş hâl hedefi         ZeroLaw.toTarget(3)
//    · sergi önizlemesi       ForEach(0..<3)
//    · seçim kilidi           isFull = count >= 3  →  .disabled(...)
//  Sonuç ölçüldü: oyuncu 1.000 Gold ödüyor, başlık "4-Slot Display" oluyor,
//  sayaç "3 / 3" yazıyor ve dördüncü satır 0.4 opaklıkta ÖLÜ kalıyordu.
//  Para SÖYLENMEDEN kayboluyordu — ağırlık merdiveninin 1. basamağı.
//  ([[feedback-ikiz-ekran]] · [[feedback_hatirlamak_mekanizma_degil]])
//
//  Tavan artık TEK yerden okunur: `tavan` → `cosmeticVM.showcaseSlots`.
//  Nöbet: tools/numbers/vitrin_slot_tavani_guard.py
//
//  🔴 VE HARCAMANIN İKİ UCU DA SESSİZDİ: `buySlot()` tek dokunuşta ağ
//  çağrısı yapıyordu (onay YOK, bakiye YOK) ve dönen makbuz (`spentGold`)
//  hiçbir yerde okunmuyordu. Onay adımı bir FREN'dir, bir upsell yüzeyi
//  değil: baskı dili yok, geri sayım yok, "son şans" yok.
//  Nöbet: tools/numbers/gold_harcama_onayi_guard.py
//

import SwiftUI

struct ShowcaseManagement: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var showcaseVM = ShowcaseViewModel()
    @ObservedObject private var cosmeticVM = CosmeticViewModel.shared
    /// Onay adımı — Gold ağ çağrısına GİTMEDEN önceki tek fren.
    @State private var slotOnayiAcik = false

    /// 🔴 TAVANIN TEK KAYNAĞI. Bu ekranda başka hiçbir yerde slot sayısı
    /// YAZILMAZ: sabit yazılan her sayı satın alınan slotu sessizce öldürür
    /// (bu dosyanın başlığındaki kusur).
    private var tavan: Int { cosmeticVM.showcaseSlots }

    /// Harcanabilir Gold — `quantity` DEĞİL `availableQuantity`: pazarda
    /// askıya alınmış Gold harcanamaz, onu bakiye diye göstermek yalan olur.
    /// `nil` = "henüz bilmiyorum" ("sıfır" değil) — bilinmeyen bakiye satın
    /// almayı ENGELLEMEZ, yalnız yazılmaz.
    private var altin: Int? { userVM.goldBakiyesi }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color.brandGold
                    )

                    VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.rdlAltinMetin)
                        Text(AppLocale.t("profile.header.showcase"))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .rdlYazi(.bolum)
                    }
                    .padding(.top, normalizeHeight(12))

                    // Title + slot counter
                    HStack {
                        // 🔴 "3 Slotluk Vitrin" SABİT sayı taşıyordu; slot
                        // satın alınabilir olunca o başlık YALAN söylerdi.
                        // Sayı tek kaynaktan (sunucu) okunur.
                        Text(String(format: AppLocale.t("showcase.nSlot", value: "%d-Slot Display"),
                                    cosmeticVM.showcaseSlots))
                            .font(.inter(normalize(20), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                        Spacer()
                        // ZERO LAW (Doktrin 2. Kural) — hiç seçilmemişte sıfır
                        // glifi değil, hedefe bakan biçim.
                        // 🔴 PAYDA SUNUCUDAN: sabit sayı yazılıydı ve satın
                        // alınmış dördüncü slot sayaçta hiç görünmüyordu.
                        Text(showcaseVM.selectedItemIds.count > 0
                             ? "\(showcaseVM.selectedItemIds.count) / \(tavan)"
                             : ZeroLaw.toTarget(tavan))
                            .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .padding(.horizontal, normalizeWidth(8))
                            .padding(.vertical, normalizeHeight(4))
                            .brandChipBackground(accent: Color.brandGold)
                    }
                    .padding(.horizontal, normalizeWidth(16))

                    // Current showcase preview
                    currentShowcasePreview
                        .padding(.horizontal, normalizeWidth(16))

                    // Inventory picker
                    Text(AppLocale.t("showcase.pickFromInventory", value: "Select items from your inventory"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(16))

                    if showcaseVM.isLoading {
                        ProgressView()
                            .tint(Color.rdlVurgu)
                            .padding(.top, normalizeHeight(20))
                    } else {
                        inventoryPicker
                    }

                    // Save button
                    Button {
                        showcaseVM.saveShowcase {
                            // Kimlik-kürasyon anı — dünyaya hangi yüzünü
                            // göstereceğini seçtin; sessiz toast değil, imza.
                            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                            // Kanonik feedback dili ($+5 pop) — merkez pop, worn
                            // doktrin accent'i pop içinde otomatik çözülür (tek kaynak).
                            NotificationCenter.default.post(
                                name: .realizePop,
                                object: RealizePayload(
                                    heroText: AppLocale.t("showcase.set.hero"),
                                    subtitle: AppLocale.t("showcase.theFaceYouShow"),
                                    magnitude: .subtle,
                                    tone: .gain,
                                    sound: .silent
                                )
                            )
                        }
                    } label: {
                        if showcaseVM.isSaving {
                            ProgressView()
                                .tint(Color.rdlMetin)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, normalizeHeight(12))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .fill(Color.rdlVurgu.opacity(0.6))
                                )
                        } else {
                            Text(AppLocale.t("showcase.save", value: "Save Showcase"))
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlVurguUstu)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, normalizeHeight(12))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .fill(Color.rdlVurgu)
                                )
                        }
                    }
                    .disabled(showcaseVM.isSaving)
                    .padding(.horizontal, normalizeWidth(16))

                    if let error = showcaseVM.errorMessage {
                        Text(error)
                            .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
                            .foregroundStyle(Color.rdlZararCH)
                            .padding(.horizontal, normalizeWidth(16))
                    }

                        makbuzSeridi

                        slotSatinAlmaSeridi

                        Spacer()
                            .frame(height: normalizeHeight(32))
                    }
                }
            }
        }
        .onAppear {
            showcaseVM.fetchShowcase()
            userVM.getUserItems(forceRefresh: true)
            // [52] — slot tavanı ve fiyat SUNUCUDAN. Bu çağrı olmadan
            // `toggleItem` taban değere düşer ve satın alınmış slot İŞLEMEZ.
            cosmeticVM.fetchIfStale()
            // Ekran YENİ açıldı: bir önceki harcamanın makbuzu burada
            // durursa, bu turda ödeme yapılmış gibi okunur.
            cosmeticVM.makbuzOkundu()
        }
        .pageTitle(AppLocale.t("page.showcase"))
    }

    /// [52] — SLOT SATIN ALMA ŞERİDİ (Reader kararı 2026-08-23).
    ///
    /// Gold sink; USD SKU YOK. Fiyat SUNUCUDAN gelir — burada hiçbir sayı
    /// yazılı değil. Tavana ulaşılınca şerit HİÇ ÇİZİLMEZ: satın alınacak
    /// bir şey yokken buton göstermek ölü butondur.
    @ViewBuilder
    private var slotSatinAlmaSeridi: some View {
        if let fiyat = cosmeticVM.catalog?.showcase.nextPriceGold {
            // Bakiye BİLİNİYORSA ve yetmiyorsa: buton çalışmaz ve SEBEBİNİ
            // söyler (GEREK-0725). Bakiye bilinmiyorsa (`nil`) hiçbir şey
            // engellenmez — bilmediğimizi bilmek, uydurmaktan iyidir.
            let yetersiz = (altin.map { $0 < fiyat }) ?? false
            Button {
                hapticFeedback()
                // 🔴 ESKİDEN BURASI DOĞRUDAN `cosmeticVM.buySlot()` İDİ:
                // tek dokunuş = ağ çağrısı = harcanmış Gold. Artık bir FREN
                // var; ödeme kararı ikinci bir dokunuşla verilir.
                slotOnayiAcik = true
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "plus.rectangle.on.rectangle")
                        .font(.system(size: normalize(14), weight: .semibold))
                        .foregroundStyle(Color.brandAmber)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizedStringKey("showcase.slot.buy.title"))
                            .foregroundStyle(Color.brandAmber.opacity(0.9))
                            .rdlYazi(.bolum)
                        Text(LocalizedStringKey("showcase.slot.buy.body"))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin.opacity(0.75))
                        // BAKİYE — bu ekranın hiçbir yerinde oyuncunun kendi
                        // Gold'u YAZMIYORDU. Fiyatı görüp bakiyeyi görmemek,
                        // kararın yarısını gizlemektir.
                        if let sahip = altin {
                            Text(AppLocale.t("cosmetic.balance", TrueScale.exact(sahip, dil: AppLocale.paraDili)))
                                .foregroundStyle(Color.rdlSoluk)
                                .rdlYazi(.satir)
                                .monospacedDigit()
                        }
                        if yetersiz, let sahip = altin {
                            // Dürüst eksiklik — baskı DEĞİL: geri sayım yok,
                            // "son şans" yok, yalnız eksik tutar.
                            Text(AppLocale.t("cosmetic.short", TrueScale.exact(fiyat - sahip, dil: AppLocale.paraDili)))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .rdlYazi(.satir)
                        }
                    }

                    Spacer(minLength: 0)

                    if cosmeticVM.isPurchasing {
                        ProgressView().tint(Color.brandAmber)
                    } else {
                        // Fiyat GERÇEK: sunucunun verdiği sayı basılır.
                        Text(verbatim: TrueScale.exact(fiyat, dil: AppLocale.paraDili))
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandAmber)
                            .monospacedDigit()
                        Image("gold_icon")
                            .resizable()
                            .frame(width: normalize(14), height: normalize(14))
                    }
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(Color.brandAmber.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                                .stroke(Color.brandAmber.opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.horizontal, normalizeWidth(16))
            }
            .buttonStyle(LFAPressStyle())
            .disabled(cosmeticVM.isPurchasing || yetersiz)
            .opacity(yetersiz ? 0.55 : 1)
            .accessibilityHint(yetersiz && altin != nil
                               ? AppLocale.t("cosmetic.short", TrueScale.exact(fiyat - (altin ?? 0), dil: AppLocale.paraDili))
                               : "")
            // ONAY ADIMI — FREN. Ne alındığı, ne ödendiği ve ödemeden
            // SONRAKİ bakiye burada yazılıdır; iptal eşit ağırlıkta durur.
            .confirmationDialog(
                AppLocale.t("cosmetic.confirm.title"),
                isPresented: $slotOnayiAcik,
                titleVisibility: .visible
            ) {
                Button(AppLocale.t("cosmetic.confirm.pay", TrueScale.exact(fiyat, dil: AppLocale.paraDili))) {
                    cosmeticVM.buySlot()
                }
                Button(AppLocale.t("common.cancel"), role: .cancel) {}
            } message: {
                Text(onayMetni(fiyat: fiyat))
            }
            // HATA YERİNDE — ret slot tuşunun hemen altında (eskiden hiç
            // basılmıyordu: yalnız `cosmeticVM.errorMessage`e yazılıyordu).
            if let hata = cosmeticVM.slotHatasi {
                Text(hata)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlZararCH)
                    .padding(.horizontal, normalizeWidth(16))
            }
        }
    }

    /// Onay diyaloğunun gövdesi — ÜÇ cümle, üçü de ölçülebilir:
    /// ① ne değişiyor · ② ne ödeniyor · ③ ödedikten sonra ne kalıyor.
    /// Satış dili YOK (E-05: ödeme butonunun üstünde baskı aracı olmaz).
    private func onayMetni(fiyat: Int) -> String {
        var satirlar = [
            AppLocale.plural("cosmetic.confirm.slot.effect", tavan, tavan + 1),
            AppLocale.t("cosmetic.confirm.cost", TrueScale.exact(fiyat, dil: AppLocale.paraDili)),
        ]
        if let sahip = altin {
            satirlar.append(AppLocale.t("cosmetic.confirm.after",
                                        TrueScale.exact(sahip, dil: AppLocale.paraDili),
                                        TrueScale.exact(max(0, sahip - fiyat), dil: AppLocale.paraDili)))
        }
        return satirlar.joined(separator: "\n")
    }

    /// MAKBUZ — sunucunun "senden şu kadar aldım" cevabı.
    ///
    /// 🔴 `CosmeticPurchaseResult.spentGold` iki yerde YAZILIP sıfır yerde
    /// OKUNUYORDU. Fiyat ekranda vardı ama GERÇEKTEN alınan tutar hiçbir
    /// zaman gösterilmiyordu; harcamanın kapanışı sessizdi.
    @ViewBuilder
    private var makbuzSeridi: some View {
        if let harcanan = cosmeticVM.sonHarcananAltin {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlAltinMetin)

                VStack(alignment: .leading, spacing: 2) {
                    Text(AppLocale.t("cosmetic.receipt.title"))
                        .foregroundStyle(Color.rdlAltinMetin.opacity(0.9))
                        .rdlYazi(.bolum)
                    Text(AppLocale.t("cosmetic.receipt.spent", TrueScale.exact(harcanan, dil: AppLocale.paraDili)))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))
                    // Sunucunun bildirdiği YENİ tavan — istemci saymaz.
                    if let yeniTavan = cosmeticVM.makbuzdakiSlotSayisi {
                        Text(AppLocale.t("cosmetic.receipt.slots", yeniTavan))
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.mantra)
                    }
                }

                Spacer(minLength: 0)

                Button {
                    hapticFeedback()
                    cosmeticVM.makbuzOkundu()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: normalize(16)))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                .accessibilityLabel(AppLocale.t("cosmetic.receipt.dismiss"))
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                    .fill(Color.brandGold.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                            .stroke(Color.brandGold.opacity(0.25), lineWidth: 1)
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    /// Vitrin-1 — sergi item'ını envanterdeki gerçek kayda bağlar: ShowcaseItem
    /// DTO'sunda itemCode yok; pixel-art/tier/yaldız UserItem'dan çözülür.
    /// Eşleşme yoksa nil → çağıran eski görünüme düşer (kırılmaz).
    private func ownedUserItem(for showcaseItem: ShowcaseItem) -> UserItem? {
        userVM.userItems.first { $0.id == showcaseItem.id || $0.itemId == showcaseItem.itemId }
    }

    // MARK: - Current Showcase Preview

    private var currentShowcasePreview: some View {
        HStack(spacing: normalizeWidth(12)) {
            // 🔴 YUVA SAYISI SUNUCUDAN: sabit sayı yazılıydı — satın alınan
            // dördüncü yuva önizlemede HİÇ çizilmiyordu.
            ForEach(0..<max(0, tavan), id: \.self) { index in
                if index < showcaseVM.showcaseItems.count {
                    let item = showcaseVM.showcaseItems[index]
                    VStack(spacing: normalizeHeight(4)) {
                        // Vitrin-1 — sergi önizlemesi artık pixel-art + tier
                        // çerçevesiyle (itemCode geçilmiyordu → sanat bypass
                        // oluyordu). Envanter kaydı yoksa eski görünüm birebir.
                        if let owned = ownedUserItem(for: item) {
                            TierFrameView(
                                tier: owned.tierInfo.tier,
                                size: .small,
                                motif: TierFrameMotif.forItemCode(owned.itemCode)
                            ) {
                                ItemIcon(
                                    itemCode: owned.itemCode,
                                    imageUrl: item.imageUrl.isEmpty ? nil : item.imageUrl,
                                    tier: owned.tierInfo.tier,
                                    gilded: owned.isGilded
                                )
                            }
                        } else {
                            ItemIcon(itemCode: nil, imageUrl: item.imageUrl, size: normalizeWidth(48))
                                .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
                        }

                        // i18n:[K] 2026-09-10 — EŞYA ADI — kayıtlı hüküm gereği kanonik ve DEĞİŞMEZ: bunlar eşyadır, mekanik değil. Çeviri eşyanın kimliğini ikiye böler.
                        Text(item.name)
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                            .lineLimit(1)
                    }
                    .frame(width: normalizeWidth(80))
                } else {
                    VStack(spacing: normalizeHeight(4)) {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.rdlMetin.opacity(0.05))
                            .frame(width: normalizeWidth(48), height: normalizeWidth(48))
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: normalize(16)))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.2))
                            )

                        Text("Empty")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .frame(width: normalizeWidth(80))
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlVurgu.opacity(0.15), lineWidth: 1)
                )
        )
    }

    // MARK: - Inventory Picker

    private var inventoryPicker: some View {
        // SESSİZ ÖLÜ TAP KAPANDI (PK-doktrin-30, 2026-09-08). Üç yuva dolunca
        // seçilmemiş her satır soluyor ve dokunuş SESSİZCE yutuluyordu; `isFull`
        // dosyada yalnız `.disabled` ve `.opacity`te geçiyordu, sınır hiçbir
        // yerde YAZMIYORDU. GEREK-0725: devre dışı her kontrol SEBEBİNİ ve
        // ROTASINI söyler. Sınır KAZANIMLA değil KURALLA geldiği için metin
        // yeterli — sayaç her durumda görünür, dolunca rota cümlesi eklenir.
        let secili = showcaseVM.selectedItemIds.count
        return LazyVStack(spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                // 🔴 TAVAN SUNUCUDAN (burada ÜÇ yerde birden sabitti).
                Text(String(format: AppLocale.t("showcase.limit.count"), secili, tavan))
                    .font(.inter(normalize(12), weight: .bold))
                    .foregroundStyle(secili >= tavan ? Color.rdlVurgu : Color.rdlSolukIkincil)
                if secili >= tavan {
                    Text(AppLocale.t("showcase.limit.full"))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                Spacer()
            }
            .padding(.bottom, normalizeHeight(2))

            ForEach(userVM.userItems) { item in
                let isSelected = showcaseVM.selectedItemIds.contains(item.id)
                // 🔴 KİLİDİN KENDİSİ. Buradaki sabit sayı yüzünden ödenmiş
                // slot ÖLÜYDÜ: `.disabled` + 0.4 opaklık + "Full" ipucu.
                let isFull = showcaseVM.selectedItemIds.count >= tavan

                Button {
                    // Vitrin kürasyonu — seçim fısıltısı (feeling).
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    showcaseVM.toggleItem(item.id)
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        // Sergi picker'ında kazanılmış tier çerçevesi (sergilenecek
                        // item'lar çıplak değil — tam da sergi anında statü görünür).
                        TierFrameView(
                            tier: item.tierInfo.tier,
                            size: .small,
                            motif: TierFrameMotif.forItemCode(item.itemCode)
                        ) {
                            ItemIcon(
                                itemCode: item.itemCode,
                                imageUrl: item.imageUrl,
                                tier: item.tierInfo.tier,
                                gilded: item.isGilded
                            )
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            // i18n:[K] 2026-09-10 — EŞYA ADI — aynı kanon; vitrinde görünen ad sunucunun verdiği addır.
                            Text(item.displayName)
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(Color.rdlMetin)
                            // ZERO LAW — bu seçici userItems'ı filtrelemiyor;
                            // tükenmiş relic "x0" basardı.
                            Text(item.quantity > 0 ? formattedQuantity(item.quantity, dil: AppLocale.paraDili) + "x" : ZeroLaw.notYet)
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)
                        }

                        Spacer()

                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(isSelected ? Color.rdlVurgu : Color.rdlMetin.opacity(0.3))
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(isSelected ? Color.rdlVurgu.opacity(0.08) : Color.rdlMetin.opacity(0.03))
                    )
                }
                .disabled(!isSelected && isFull)
                .opacity(!isSelected && isFull ? 0.4 : 1)
                // Sebep SATIRIN KENDİSİNDE de durur: başlıktaki sayaç gözle
                // görülür, ama ekran okuyucu kullanan oyuncu soluk satıra
                // dokunduğunda BUGÜNE KADAR hiçbir şey duymuyordu. Devre dışı
                // kontrol sebebini SÖYLER (GEREK-0725), yalnız göstermez.
                .accessibilityHint(!isSelected && isFull
                                   ? AppLocale.t("showcase.limit.full") : "")
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ShowcaseManagement()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
        .environmentObject(UserViewModel())
}
