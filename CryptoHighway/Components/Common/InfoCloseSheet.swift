//
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (InfoCloseSheet, 2026-09-08 · PK-surec-15 turu) — bu sheet
//  yalnız `Market.swift`ten ve kendi `#Preview`ından doğuyor. `Market.swift`
//  2026-08-14'te ÖLÜ ilan edildi (üretimde sıfır çağrı, rota yok), yani
//  `InfoCloseSheet` bugüne kadar **ölü bir ebeveyn sayesinde CANLI sayılıyordu**.
//
//  🔴 KUSUR NÖBETTEYDİ, KODDA DEĞİL: `muhur_envanter_guard` "bir dış dosyada
//  geçiyorsa CANLI" diyordu ve o dış dosyanın kendisinin ölü olup olmadığına
//  bakmıyordu. Canlılık GEÇİŞLİ DEĞİLDİR ([[feedback_var_olmak_anlamli_degil]]).
//  Aynı turda `#Preview` de kullanım sayılmaz oldu — önizleme derleyiciye
//  görünür, OYUNCUYA görünmez; zaten `Market.swift`i ölü ilan eden ÖLÇÜT
//  buydu (PK-surec-15: *"yalnız kendi #Preview'larından doğuyor"*).
//
//  SİLİNMEDİ: Market ekranı bir gün rota kazanırsa bu sheet'ler onunla
//  birlikte döner. DİRİLME ŞARTI: `MainFlowRouter`a `case market` rotası
//  eklenmesi — o gün bu mühür kaldırılır ve yüzey kendi dil/uyum nöbetlerine
//  girer.
//
//
//  HarvestSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.12.2025.
//

import SwiftUI

/// ⚰️ ÇAĞRISIZ — MÜHÜRLÜ (2026-08-12, §4.10.C.8/2 borcunun kapanışı)
///
/// Bu sheet'in depoda TEK referansı aşağıdaki kendi `#Preview`'ıdır; hiçbir
/// ekran onu sunmuyor (repo taraması: 0 gerçek çağrı yeri). Dosya adı da
/// geçmişini ele veriyor — başlık `HarvestSheet.swift`, içerik "Harvest
/// Profits" / "No profits available to harvest right now."; yani bu, pasif
/// kazanç (harvest) akışının boş-durum yüzeyiydi ve o akış bugün
/// `PassiveHarvestSheet` üzerinden yürüyor.
///
/// SİLİNMEDİ, MÜHÜRLENDİ ([[feedback-transform-dont-delete]]): korunan şey
/// render yolu değil BİLGİ — "harvest boş durumu ayrı bir sheet olarak
/// tasarlanmıştı" kaydı. Yeniden hayata dönerse iki şey ZORUNLU:
///   1. metinler anahtarlanır (bugün ham EN, F3.2 sözleşmesi),
///   2. boş durum şablonuna uyar (glif → başlık → SEBEP → İLERLETEN buton) —
///      bugünkü tek aksiyonu "Close", yani bir çıkmaz (alert/boş-durum
///      sözleşmesi ihlali).
struct InfoCloseSheet: View {
    var action: () -> Void = { }
    var body: some View {
        ZStack{
            Color.rdlZemin
                .ignoresSafeArea()
            
                VStack(spacing: 0){
                    Text(AppLocale.t("harvest.title"))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .padding(.top, normalizeHeight(32))
                    
                    Text(AppLocale.t("harvest.empty"))
                        .font(.inter(normalize(16), weight: .regular))
                        .foregroundStyle(Color.rdlMetin)
                        .padding(.top, normalizeHeight(32))
                    
                    CustomButton(title: AppLocale.t("common.close"), bgColor: .colorPrimary1, textColor: .colorBackgroundDark) {
                        action()
                    }
                    .padding(.top, normalizeHeight(32))
                    
                    Spacer()
                }
        }
        .presentationDetents([.height(normalizeHeight(200))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    @Previewable @State var show = true
    ZStack{
        Color.rdlZemin
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        InfoCloseSheet()
    }
}
