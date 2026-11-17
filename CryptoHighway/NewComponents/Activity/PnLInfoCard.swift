//
//  PnLInfoCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.03.2026.
//

import SwiftUI

struct PnlInfoCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    var title: String
    var value: String
    var description: String
    /// İşaret — renk kaynağı. `nil` = nötr datum (bakiye gibi; kâr/zarar değil).
    ///
    /// ZIT RENK SÖZLEŞMESİ (2026-08-12, ADIM 7): aynı gerçek iki ekranda
    /// farklı konuşuyordu. `ActivityPnl.PnlValueView:114-117` PnL'i
    /// kırmızı/yeşil basıyor; bu kart AYNI PnL'i renksiz basıyordu. Yani
    /// oyuncu Activity'de zararını renkten anlıyor, analiz ekranında
    /// anlamıyordu — hem de asıl "oku ve öğren" ekranı burasıydı.
    ///
    /// Renk üçlüsü ActivityPnl ile BİREBİR aynı (yeni renk icat edilmez):
    /// negatif `.brandRed` · pozitif `.brandGreen` · sıfır nötr (RDL kanonu, 13.1).
    ///
    /// [ARAŞTIRILMADI §5/B1-10] `PnlAnalysisSubData.trend` decode ediliyor ama
    /// değer kümesi sunucuda doğrulanmadı → renk kaynağı `trend` DEĞİL, bu
    /// açıkça geçilen işarettir.
    var signal: Double? = nil
    /// Onay 292 Kalem 2 — açıklama satırının sesli hâli görünen bayttan farklıysa (ör. PNL bakiyesinin bilinmeyen gold
    /// karşılığı «— GOLD» → «GOLD BİLİNMİYOR»). `nil` = görünen bayt okunur.
    var descriptionSesi: String? = nil

    private var valueColor: Color {
        // X381 · Onay 292 Kalem 1: renk basılan sanal $'ın (cent) yönünden; «$0.00» nötr = büyük değer tonu `rdlMetin`.
        guard let signal else { return .rdlMetin }
        return skYonRengi(P1XSymbol.yon(signal), kar: Color.brandGreen, zarar: Color.brandRed, notr: .rdlMetin)
    }
    var body: some View {
        VStack(alignment: .leading) {
            // Mikro-künye eyebrow (Vitrin-1 stageTag grameri) — kahraman
            // datum ledger kaydı ağırlığı kazanır.
            Text(title)
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.satir)

            // Kahraman datum — etiketten net biçimde baskın (14→22pt bold) +
            // mono readout (PnLCelebration altın standardı ile hizalı; rakam
            // yüzeyleri tek okunuş dili). Etiket/açıklama Inter kalır.
            // SAYI POLİTİKASI §7b.2 — çağıran ZATEN biçimlenmiş FACT string'i
            // veriyor (TrueScale). Buradaki ikinci `formatToShortNumber(value)`
            // çağrısı hem gereksiz hem tehlikeliydi: ham bir sayı geçen her yeni
            // çağıranın para değerini sessizce kısaltırdı. Kart artık verilen
            // string'i AYNEN basar; sığmazsa rakam silmez, ölçekler.
            Text(value)
                .font(.monoOlcekli(normalize(20), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.top, normalizeHeight(12))

            Text(description)
                .accessibilityLabel(descriptionSesi ?? description)
                // ⚠ `.light` MÜHÜRLÜDÜR — mikro-kart sözleşmesinin üçüncü
                //   maddesi ("açıklama · Inter · light",
                //   `mikro_kart_sozlesmesi_guard`). 2026-09-14'te metin
                //   ağırlık ölçeğini süpürürken burayı KÖR bir kuralla
                //   `.regular` yapmıştım; nöbet yakaladı ve geri alındı.
                //   Ölçek bir mührün üstünden geçemez.
                .font(.inter(normalize(11), weight: .light))
                .foregroundStyle(Color.rdlSolukIkincil)
                .padding(.top, normalizeHeight(8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.deepNavy.opacity(0.44))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.brandCyan.opacity(0.12), lineWidth: 1)
                )
                
        )
    }
}
