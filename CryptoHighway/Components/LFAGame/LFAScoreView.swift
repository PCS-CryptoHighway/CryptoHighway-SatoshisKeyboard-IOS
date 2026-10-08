//
//  LFAScoreView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

struct LFAScoreView: View {
    var title: String = "Best Score"
    var colors: [Color] = [.lfaFirstBlue, .lfaSecondBlue, .lfaThirdBlue]
    // 🔴 İKİ KARDEŞ KUTUDAN YALNIZ BİRİ PARLIYORDU. Üstelik parıltı ham
    //    `Color.yellow` (kanon dışı sistem rengi) ve SARI bu oyunda PARA
    //    rengidir — skor kutusunda para rengi bir süs, renge anlam yükleyen
    //    bütün dili çürütür. Varsayılan KAPALI: iki kardeş artık yalnız
    //    ETİKETİYLE ve SAYISIYLA ayrılır. Parametre duruyor (dönüştür, silme).
    var showSun: Bool = false
    var rank: String = "0"
    var score: String = "0"

    // 🔴 PARAMETRE YALAN SÖYLÜYORDU (2026-09-14 · indeks:21.201)
    //    `colors` DÖRT yüzeyden YALNIZ BİRİNDE (başlık) kullanılıyordu;
    //    kenarlık, sıra ve skor `.lfaFirstBlue` diye ÇAKILIYDI. Sonuç
    //    karede görünüyor (`karne/probe/equip-alt.png`): COMBO başlığı MOR,
    //    kutusu MAVİ, sayısı MAVİ. Yani bileşen kendi sözleşmesini
    //    tutmuyordu ve ekranda ÜÇ renk birden çıkıyordu.
    // ⇒ Tek kaynak: vurgu bir kez kurulur, dört yüzey de onu okur.
    private var vurgu: LinearGradient {
        LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
    }

    // 🔴 YUVALANMA OKUNMUYORDU (2026-09-14 · indeks:21.202)
    //    `cardWrap` kabı r=12 ve İÇİNE konan kutular da r=12'ydi. Aynı
    //    yarıçap iki kademede birden kullanılınca göz kabı içerikten
    //    AYIRAMAZ — ekran yuvalanmış bir düzen değil, üst üste yığılmış
    //    kutular gibi okunur. Alfabe zaten dardı ({8, 12, kapsül}); kusur
    //    harf SAYISINDA değil, harflerin bir KADEME taşımamasındaydı.
    // ⇒ KAP r=12 · KABIN İÇİ r=8 · kapsül yalnız BİRİNCİL EYLEM · çember
    //   yalnız ikon-buton.
    var body: some View {
        VStack{
            Text(title)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(vurgu)
            ZStack{
                
                RoundedRectangle(cornerRadius: normalize(8))
                    .fill(Color.clear)
                    .frame(width: normalizeWidth(40), height: normalizeHeight(40))
                    .background {
                        if showSun{
                            // Köşe ışıması yalnız RadialGradient'le (ham 🟡 emoji
                            // kaldırıldı: soğuk-mavi RDL kutusunda renkli sistem
                            // glyph'i sırıtıyor + halenin çift-süsüydü).
                            RadialGradient(
                                colors: [
                                    Color.yellow.opacity(0.3),
                                    Color.clear
                                ],
                                center: .topTrailing,
                                startRadius: 0,
                                endRadius: normalizeWidth(35)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .stroke(vurgu, lineWidth: normalize(0.5))
                    }
                    
                VStack(alignment: .center, spacing: normalizeHeight(2)){
                    // 2026-07-21 fix — rank her zaman "-" (placeholder) geliyordu →
                    // "#-" bozuk/boş okunuyordu. Gerçek rank yoksa satırı gizle,
                    // skoru temiz+büyük göster (kullanıcı: "İstatistik boş/kırık").
                    let hasRank = rank != "-" && rank != "0" && !rank.isEmpty
                    if hasRank {
                        Text("#\(rank)")
                            .font(.inter(normalize(11), weight: .bold))
                            .foregroundStyle(vurgu)
                            .contentTransition(.numericText())
                    }

                    // ZERO LAW (2026-08-17) — 2. Kural: SIFIR YOK. Skor/combo
                    // sıfırken bu satır "0" basıyordu; vazgeçmenin glifi ekranda
                    // belirmez. MUAMELE **GİZLEME**, kelime DEĞİL — ve gerekçesi
                    // ölçülmüş: combo her zincirden ve her erimeden sonra sıfıra
                    // döner (LFAStore.comboPhase `.idle`), yani `NOT YET`
                    // ("henüz kımıldamadı") ilk zincirden sonra YALAN olurdu.
                    //
                    // Emsal DÖRT yerde: (1) bu bileşenin KENDİ `hasRank` mantığı
                    // (üstte, "gerçek rank yoksa satırı gizle"), (2) scoreBubble
                    // (LFAPlayView:993 `rawScore != "0"`), (3) hero sayacı
                    // (LFAPlayView:1052 `comboValue == 0 ? ""`), (4) burası.
                    //
                    // Kutu + başlık KALIR: kart HStack içinde ve tamamen gizlemek
                    // layout zıplaması üretirdi (RDL okunabilirlik sözleşmesi).
                    let hasScore = score != "0" && !score.isEmpty
                    if hasScore {
                        Text("\(formatToShortNumber(score, dil: AppLocale.paraDili))")
                            .font(.inter(normalize(hasRank ? 12 : 15), weight: .black))
                            .foregroundStyle(vurgu)
                            .contentTransition(.numericText())
                    }
                }
      
            }
        }
    }
}

#Preview {
    LFAScoreView()
}
