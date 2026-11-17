//
//  NameColorSheet.swift
//  CryptoHighway
//
//  [52] — İSİM RENGİ (500 Gold, Reader kararı 2026-08-23).
//
//  🔴 PALET SUNUCUDAN GELİR, BURADA LİSTE YOK. Sunucu `NAME_COLOR_PALETTE`
//  anahtarlarını gönderir; bu ekran yalnız her anahtarı bir RDL rengine
//  çevirir. Serbest hex bilerek YOK — üç şeyi birden kırardı: RDL
//  tutarlılığı, okunabilirlik (koyu zeminde siyah isim) ve kötüye kullanım
//  (arka planla aynı rengi seçip GÖRÜNMEZ olmak).
//
//  Fiyat da sunucudan: istemci sabit yazsaydı iki yerde yaşar ve biri
//  değişince öteki yalan söylerdi.
//
//  🔴 ONAY ADIMI YOKTU (kapandı 2026-09-09). Renk dairesine dokunmak
//  DOĞRUDAN `vm.buyNameColor(...)` çağırıyordu: tek dokunuş = ağ çağrısı =
//  harcanmış Gold, sonra sheet kapanıyordu. Uygulamada 22 `.confirmationDialog`
//  / `.alert` yeri var ve bu PARA yüzeyinde SIFIRDI. Fiyat ekrandaydı ama
//  BAKİYE hiç yoktu (bu dosyada `userVM` bile geçmiyordu) ve dönen makbuz
//  (`spentGold`) hiçbir yerde okunmuyordu.
//
//  Onay adımı bir FREN'dir, bir upsell yüzeyi değil: baskı dili yok, geri
//  sayım yok, "son şans" yok — yalnız ne alındığı, ne ödendiği ve ödedikten
//  sonra ne kaldığı.
//  Nöbet: tools/numbers/gold_harcama_onayi_guard.py
//

import SwiftUI

struct NameColorSheet: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @ObservedObject private var vm = CosmeticViewModel.shared
    /// Bakiye kaynağı — sunan taraf ORTAMI AÇIKÇA GEÇMEK ZORUNDA.
    ///
    /// 🔴 BU YORUM BİR KEZ TERSİNİ SÖYLEDİ VE ÇÖKMEYİ SAKLADI (2026-09-10).
    /// Eski hâli şuydu: *"aynı yuvadan sunulan `IdentityClaimSheet` de
    /// `@EnvironmentObject` okuyor — yani ortam bu sheet'e geçiyor (emsal
    /// ölçüldü, varsayılmadı)."* Emsal tam TERSİNİ kanıtlıyordu:
    /// `IdentityClaimSheet` ortamı okuyabiliyor ÇÜNKÜ `AccountInfo:567`
    /// ona `.environmentObject(...)` ile AÇIKÇA veriyor. `NameColorSheet`e
    /// kimse vermiyordu ve eksik bir `@EnvironmentObject` nil değil ÇÖKMEDİR.
    /// Depoda kural zaten yazılıydı: `Friends.swift:339` —
    /// *"Sheet ortamı MİRAS ALMAZ — ikisi de açıkça geçilir."*
    /// Bir yorumun "ölçüldü" demesi, ölçüldüğü anlamına gelmiyor.
    @EnvironmentObject var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss

    /// Onay adımı — hangi anahtar onaylanıyor. `nil` = diyalog kapalı.
    @State private var onaylanacak: String? = nil

    /// Harcanabilir Gold — `availableQuantity` (pazarda askıdaki Gold
    /// harcanamaz). `nil` = "henüz bilmiyorum", "sıfır" DEĞİL.
    private var altin: Int? { userVM.goldBakiyesi }

    /// Palet anahtarı → RDL rengi. Anahtar bilinmiyorsa çizilmez —
    /// uydurma bir renk göstermek, sunucunun söylemediği bir şeyi
    /// söylemek olurdu.
    private func renk(_ anahtar: String) -> Color? {
        switch anahtar {
        case "cyan":    return .brandCyan
        case "amber":   return .brandAmber
        case "crimson": return Color.rdlZararCH
        case "jade":    return .brandTunes400
        case "violet":  return Color(red: 0.60, green: 0.40, blue: 0.95)
        case "steel":   return Color.rdlMetin
        default:        return nil
        }
    }

    var body: some View {
        ZStack {
            Color.rdlZemin.ignoresSafeArea()

            VStack(spacing: normalizeHeight(16)) {
                HStack {
                    Text(LocalizedStringKey("namecolor.title"))
                        .foregroundStyle(Color.rdlMetin)
                        .rdlYazi(.bolum)
                    Spacer()
                    // his:[YOK] — sheet kapatma; kapanış hareketi geri bildirimdir.
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))

                Text(LocalizedStringKey("namecolor.body"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))

                if let katalog = vm.catalog {
                    let secili = katalog.nameColor.current
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(12)), count: 3),
                              spacing: normalizeHeight(12)) {
                        ForEach(katalog.nameColor.palette, id: \.self) { anahtar in
                            if let c = renk(anahtar) {
                                Button {
                                    // Zaten seçili olana ödeme YAPTIRILMAZ —
                                    // sunucu da 409 döner; istemci o hatayı
                                    // beklemeden susar.
                                    guard anahtar != secili else { return }
                                    hapticFeedback()
                                    // 🔴 ESKİDEN BURASI DOĞRUDAN
                                    // `vm.buyNameColor(anahtar)` İDİ. Artık
                                    // karar ikinci bir dokunuşla verilir.
                                    onaylanacak = anahtar
                                } label: {
                                    VStack(spacing: normalizeHeight(6)) {
                                        Circle()
                                            .fill(c)
                                            .frame(width: normalize(34), height: normalize(34))
                                            .overlay(
                                                Circle().stroke(
                                                    anahtar == secili ? Color.brandAmber : .clear,
                                                    lineWidth: 2)
                                            )
                                        Text(verbatim: anahtar)
                                            .foregroundStyle(Color.rdlMetin.opacity(anahtar == secili ? 0.9 : 0.5))
                                            .rdlYazi(.satir)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, normalizeHeight(8))
                                }
                                .buttonStyle(LFAPressStyle())
                                .disabled(vm.isPurchasing || anahtar == secili)
                            }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))

                    HStack(spacing: normalizeWidth(6)) {
                        // Fiyat SUNUCUDAN — sabit yazılmaz.
                        Text(verbatim: "\(katalog.nameColor.priceGold)")
                            .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                            .foregroundStyle(Color.brandAmber)
                            .monospacedDigit()
                        Image("gold_icon")
                            .resizable()
                            .frame(width: normalize(14), height: normalize(14))
                        Text(LocalizedStringKey("namecolor.priceNote"))
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.rdlSoluk)
                    }

                    // BAKİYE — fiyatı gösterip bakiyeyi göstermemek, kararın
                    // yarısını gizlemektir. Bilinmiyorsa hiç yazılmaz.
                    if let sahip = altin {
                        Text(AppLocale.t("cosmetic.balance", TrueScale.exact(sahip, dil: AppLocale.paraDili)))
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.satir)
                            .monospacedDigit()
                        if sahip < katalog.nameColor.priceGold {
                            // Dürüst eksiklik — baskı DEĞİL.
                            Text(AppLocale.t("cosmetic.short",
                                             TrueScale.exact(katalog.nameColor.priceGold - sahip, dil: AppLocale.paraDili)))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .rdlYazi(.satir)
                        }
                    }

                    // MAKBUZ — sunucunun "senden şu kadar aldım" cevabı.
                    // `spentGold` bu güne kadar YAZILIP hiç okunmuyordu.
                    if let harcanan = vm.sonHarcananAltin {
                        VStack(spacing: normalizeHeight(2)) {
                            HStack(spacing: normalizeWidth(6)) {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: normalize(12), weight: .semibold))
                                    .foregroundStyle(Color.rdlAltinMetin)
                                Text(AppLocale.t("cosmetic.receipt.spent", TrueScale.exact(harcanan, dil: AppLocale.paraDili)))
                                    .font(.inter(normalize(11), weight: .medium))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.75))
                            }
                            // Makbuzun ÖTEKİ yarısı: ne gitti VE ne geldi.
                            // Sunucunun döndürdüğü renk okunur — istemci
                            // "herhâlde seçtiğim olmuştur" demez.
                            if let renk = vm.makbuzdakiRenk {
                                Text(AppLocale.t("cosmetic.confirm.color.effect",
                                                 renk.buyukHarf(.kod)))
                                    .foregroundStyle(Color.rdlSoluk)
                                    .rdlYazi(.mantra)
                            }
                        }
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.vertical, normalizeHeight(6))
                        .background(
                            Capsule().fill(Color.brandGold.opacity(0.08))
                        )
                    }
                } else if vm.isLoading {
                    ProgressView().tint(Color.brandAmber)
                }

                if let hata = vm.errorMessage {
                    Text(hata)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlZararCH)
                        .padding(.horizontal, normalizeWidth(16))
                }

                Spacer(minLength: 0)
            }
        }
        // ONAY ADIMI — FREN. Ne alındığı, ne ödendiği ve ödemeden SONRAKİ
        // bakiye burada yazılıdır; iptal eşit ağırlıkta durur.
        .confirmationDialog(
            AppLocale.t("cosmetic.confirm.title"),
            isPresented: Binding(
                get: { onaylanacak != nil },
                set: { if !$0 { onaylanacak = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let anahtar = onaylanacak, let fiyat = vm.catalog?.nameColor.priceGold {
                Button(AppLocale.t("cosmetic.confirm.pay", TrueScale.exact(fiyat, dil: AppLocale.paraDili))) {
                    onaylanacak = nil
                    // Sheet KAPANMIYOR artık: makbuz görülmeden kapanan
                    // ekran, harcamanın kapanışını yine sessiz bırakırdı.
                    // Kapatma oyuncunun elinde (sağ üstteki xmark).
                    vm.buyNameColor(anahtar)
                }
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) { onaylanacak = nil }
        } message: {
            Text(onayMetni())
        }
        .onAppear {
            vm.fetchIfStale()
            // Bakiye bu ekranda YAZILI: kaynağı doldurulmadan yazılamaz.
            userVM.fetchGoldItem()
            // Bir önceki harcamanın makbuzu bu turda ödeme yapılmış gibi
            // okunmasın.
            vm.makbuzOkundu()
        }
    }

    /// Onay diyaloğunun gövdesi — ÜÇ cümle: ne değişiyor · ne ödeniyor ·
    /// sonra ne kalıyor. Satış dili YOK (E-05).
    private func onayMetni() -> String {
        guard let fiyat = vm.catalog?.nameColor.priceGold else { return "" }
        var satirlar = [
            AppLocale.t("cosmetic.confirm.color.effect",
                        (onaylanacak ?? "").buyukHarf(.kod)),
            AppLocale.t("cosmetic.confirm.cost", TrueScale.exact(fiyat, dil: AppLocale.paraDili)),
        ]
        if let sahip = altin {
            satirlar.append(AppLocale.t("cosmetic.confirm.after",
                                        TrueScale.exact(sahip, dil: AppLocale.paraDili),
                                        TrueScale.exact(max(0, sahip - fiyat), dil: AppLocale.paraDili)))
        }
        return satirlar.joined(separator: "\n")
    }
}
