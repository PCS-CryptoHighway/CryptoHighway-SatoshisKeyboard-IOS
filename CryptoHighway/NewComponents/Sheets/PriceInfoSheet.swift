//
//  PriceInfoSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.02.2026.
//

import SwiftUI

/// EMİR DETAYI — terminalde bir emrin sayıları (3.9, 2026-09-07).
///
/// 🔴 İKİ ETİKET DEX (merkeziyetsiz borsa) SÖZLÜĞÜNDENDİ VE BİRİ YALANDI:
///
///  · **"Price Impact"** bir AMM havuzunda SENİN işleminin fiyatı ne kadar
///    kaydırdığıdır. Burada hesaplanan o değil — gerçekleşme fiyatı ile SON
///    fiyat arasındaki fark (`(effectivePrice - lastPrice) / lastPrice`,
///    emir defteri mantığı). Ad, hesabı YANLIŞ tarif ediyordu.
///
///  · **"Minimum Received"** DEX'te kayma toleransının GARANTİ ALT SINIRIDIR.
///    Burada gösterilen `marketQuote.estimatedTotal` — bir TAHMİN. Bir tahmini
///    "minimum" diye sunmak, kodun tutmadığı bir SÖZ vermektir: oyuncu taban
///    sanır, oysa taban yoktur.
///
/// Adlar KODUN YAPTIĞI ŞEYE çekildi (Birim Fiyat · Son Fiyata Fark · Tahmini
/// Toplam) ve dördü de EN+TR yerelden okunur. Sayıların HESABI DEĞİŞMEDİ —
/// değişen yalnız onlara verilen ADDIR.
///
/// ⚠ Oyun %100 simülasyondur; para yüzeyleri gerçek bir borsa gibi konuşmaz.
struct PriceInfoSheet: View {
    var rate: String = ""
    var priceImpact: String = ""
    var minReceived: String = ""
    var action: (() -> Void) = {}
    var body: some View {
        ZStack{
            DoctrineAtmosphere()
            
            VStack(spacing: 0){
                HStack{
                    Spacer()
                    Text(AppLocale.t("trade.priceInfo.title"))
                        .foregroundStyle(Color.rdlMetin)
                        .font(.inter(normalize(20), weight: .bold))
                    Spacer()
                    Button {
                        hapticFeedback()   // 12.0
                        action()
                    } label: {
                        Image("XThin")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.rdlMetin)
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                            // 12.4 · HEDEF ALANI (Apple HIG ≥44pt). Glif 16pt,
                            // padding'le etkin alan 32pt kalıyordu — kapatma
                            // tuşu parmağın en çok ıskaladığı yerdir. GÖRSEL
                            // ÖLÇÜ DEĞİŞMEDİ: yalnız dokunulabilir alan büyüdü.
                            .frame(width: normalizeWidth(44), height: normalizeWidth(44))
                            .contentShape(Rectangle())
                            .padding(normalize(8))
                            .background {
                                Circle()
                                    .foregroundStyle(Color.rdlMetin.opacity(0.05))
                            }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))
                
                HStack{
                    Text(AppLocale.t("trade.priceInfo.rate"))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    
                    Text(rate)
                        .foregroundStyle(Color.rdlMetin)
                        .font(.inter(normalize(13), weight: .semibold))
                    
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(40))
                
                HStack{
                    Text(AppLocale.t("trade.priceInfo.diff"))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    
                    Text(priceImpact)
                        .foregroundStyle(Color.rdlMetin)
                        .font(.inter(normalize(13), weight: .semibold))
                    
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text(AppLocale.t("trade.priceInfo.total"))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    
                    Text(minReceived)
                        .foregroundStyle(Color.rdlMetin)
                        .font(.inter(normalize(13), weight: .semibold))
                    
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(16))
                
                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(216))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    PriceInfoSheet()
}
