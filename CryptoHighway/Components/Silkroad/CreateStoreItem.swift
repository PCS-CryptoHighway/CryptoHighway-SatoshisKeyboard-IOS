//
//  CreateStoreItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import SwiftUI

struct CreateStoreItem: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    var onSelect: (UserItem) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack{
            Color.rdlGirdi
                .ignoresSafeArea()
            
            VStack{
                
                Text(AppLocale.t("chrome.inventory"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(32))
                    .padding(.bottom, normalizeHeight(8))
                    .overlay(alignment: .bottom){
                        RoundedRectangle(cornerRadius: 100)
                            .frame(width: normalizeWidth(120), height: normalizeHeight(1))
                            .foregroundStyle(Color.rdlKazancCH)
                    }
                
                if userVM.isLoading{
                    // Tasarlanmış loading — çıplak spinner yerine satır-şekilli
                    // skeleton (SelectPairSheet iskelet grameri; yalnız loading
                    // ömrü kadar yaşar, repeatForever eklenmez).
                    VStack(spacing: normalizeHeight(8)) {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: normalize(8))
                                .fill(Color.rdlGirdi.opacity(0.6))
                                .frame(height: normalizeHeight(56))
                                .shimmering(active: true)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(32))
                }else if userVM.userItems.isEmpty{
                    ZStack{
                        
                        Image("openPackage")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(172), height: normalizeWidth(172))
                            .foregroundStyle(Color.rdlGirdi)
                        
                        // Adım 6 — ÇELİŞKİ FIX'İ: bu ekran "pazara git" derken
                        // Inventory "LFA oyna" diyordu; oyuncu iki zıt tavsiye
                        // arasında kalıyordu. İKİ DOĞRU DA söylenir (item'lar
                        // Omegatsu dropundan DA pazardan DA gelir) ama buton
                        // AMAÇLANANA gider: kimlik relic'leri drop-only —
                        // oyunun niyeti LFA'dır. Buton Inventory altın-standart
                        // kapsülüyle birebir.
                        VStack(spacing: normalizeHeight(16)) {
                            Text(LocalizedStringKey("createstore.empty.title"))
                                .multilineTextAlignment(.center)
                                .font(.inter(normalize(24), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                                .padding(.top, normalizeHeight(8))

                            Text(LocalizedStringKey("createstore.empty.body"))
                                .multilineTextAlignment(.center)
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlMetin)

                            Button {
                                hapticFeedback()
                                router.pushLFA()
                            } label: {
                                Text(LocalizedStringKey("empty.cta.openLFA"))
                                    .font(.inter(normalize(13), weight: .black))
                                    .foregroundStyle(Color.rdlVurguUstu)
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.vertical, normalizeHeight(12))
                                    .background(Capsule().fill(Color.brandCyan))
                                    .skTekSatir()
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                    .padding(.top, normalizeHeight(16))
               
                }else if userVM.userItems.filter({ $0.pazaraCikabilir }).isEmpty {
                    // E-02 — ÜÇÜNCÜ boş durum: eşya VAR ama LİSTELENEBİLİR yok
                    // (hepsi kuşanılı/rezerve ya da yalnız GOLD). `isEmpty`
                    // kapısı bunu yakalayamıyordu → oyuncu sebepsiz bomboş
                    // liste görüyordu. Şablon: glif → başlık → sebep → CTA.
                    ZStack{
                        Image("openPackage")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(172), height: normalizeWidth(172))
                            .foregroundStyle(Color.rdlGirdi)
                        VStack(spacing: normalizeHeight(16)) {
                            Text(LocalizedStringKey("createstore.empty.listable.title"))
                                .multilineTextAlignment(.center)
                                .font(.inter(normalize(24), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                                .padding(.top, normalizeHeight(8))
                            // +N eşya varsa sebep seviyedir (KARAR 130 a; onay 101).
                            Text(LocalizedStringKey(userVM.userItems.contains(where: { $0.seviyeliIlanRedi }) ? "market.leveled.reject" : "createstore.empty.listable.body"))
                                .multilineTextAlignment(.center)
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlMetin)
                            Button {
                                hapticFeedback()
                                router.pushLFA()
                            } label: {
                                Text(LocalizedStringKey("empty.cta.openLFA"))
                                    .font(.inter(normalize(13), weight: .black))
                                    .foregroundStyle(Color.rdlVurguUstu)
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.vertical, normalizeHeight(12))
                                    .background(Capsule().fill(Color.brandCyan))
                                    .skTekSatir()
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                    .padding(.top, normalizeHeight(16))
                }else{
                    ScrollView{
                        LazyVStack(spacing: normalizeHeight(8)){
                            ForEach(userVM.userItems.filter{$0.pazaraCikabilir}){item in
                                InventoryPageItem(imageName: item.imageUrl, quantity: item.quantity, title: item.name, description: item.description, itemCode: item.itemCode)
                                    // B · SEÇİM — listeden item seçimi.
                                    .onTapGesture {
                                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                        onSelect(item)
                                        dismiss()
                                    }
                                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(32))
                    .refreshable {
                        userVM.getUserItems(forceRefresh: true)
                    }
                }
                
                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(624))])
        .presentationDragIndicator(.visible)
        .onAppear {
            DispatchQueue.main.async{
                userVM.getUserItems(forceRefresh: true)
            }
        }
    }
}

#Preview{
    @Previewable @State var show = true
    ZStack{
        Color.rdlZemin.ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        CreateStoreItem()
            .environmentObject(UserViewModel())
    }
   
}
