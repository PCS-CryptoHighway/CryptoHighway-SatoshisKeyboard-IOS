//
//  MergeFall.swift
//  CryptoHighway
//
//  Created by Assistant on 3.09.2025.
//

// ─────────────────────────────────────────────────────────────────────────────
// i18n:[ÖLÜ] — 2026-08-16, ÖLÇÜLDÜ (rota taraması, tahmin değil)
//
// Bu yüzeye giden ROTA YOK. `GamesHubView` MINERIFT ve MERGEFALL'ı
// `forgingCard(...)` ile çiziyor (GamesHubView.swift:44-53) — o kart bir
// `Button` DEĞİL, dövülme hâlindeki modülün ilanı. Canlı tek modül DŌJŌ
// (`pushFightArenaGate`). `MainFlowRouter`da `pushMineRift`/`pushMergeFall`
// yok; repo genelinde bu tipe giden tek referans zinciri kendi içinde kapalı.
//
// NE ANLAMA GELİR: buradaki hiçbir dize bir oyuncuya ULAŞMIYOR. Bu yüzden
// `strings_doctor` dil cırcırları (C8-C12) bu dosyayı SAYMAZ — ölü yüzeyin
// çevirisi, sürüme giren `.strings` tablosunu hiç okunmayacak satırlarla
// şişirir ve GERÇEK borcu gizler.
//
// SİLİNMEZ ([[feedback-transform-dont-delete]]): korunan şey render yolu
// değil BİLGİ. Modül gerçekten açılırsa bu mühür kaldırılır ve dosya aynı
// turda dil kapısından geçirilir — mühürün kalkması dilin borcunu da açar.
// ─────────────────────────────────────────────────────────────────────────────
import SwiftUI

struct MergeFall: View {
    var body: some View {
        Text("MergeFall")
            .font(.dmSans(20, weight: .bold))
            .foregroundStyle(.colorTextDark)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.colorSurfaceDark)
    }
}

#Preview {
    MergeFall()
}



