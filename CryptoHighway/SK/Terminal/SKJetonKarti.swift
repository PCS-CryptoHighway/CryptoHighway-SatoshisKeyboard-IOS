//
//  SKJetonKarti.swift
//  CryptoHighway · Satoshi's Keyboard · TOKEN REPORT CARD (M1-D I-d)
//
//  ═══ DÜRÜST KAPALI (mimari notu §9 D2) ════════════════════════════════════
//  Prototipin kartı (mint/freeze authority, top 10 holders, organic score,
//  exchange verified) DEMO veriyle doluydu. Gerçek kaynak (token kayıt
//  servisi) bağlı değil; sunucu `GET /sk/terminal/token-card/:market` →
//  503 `SOURCE_OFFLINE`. Karar: **kart yerinde durur, tek satır "not yet",
//  SAYI YOK** — eksiltme yasak + her şey gerçek birlikte. Satır etiketleri
//  bile çizilmez: sayısız bir "Top 10 holders" satırı boş bir vaat olurdu.
//
//  Kaynak bağlanınca `SKTerminalServisi.tokenKarti` DTO döndürür ve satırlar
//  o gün doğar; bu dosyanın başlığı da o gün yeniden yazılır.
//

import SwiftUI

struct SKJetonKarti: View {
    var durum = SKTerminalDurumu.ortak

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.jeton.baslik", durum.sembol), bilgi: "token.card")
            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.jeton.henuz", value: "Live source not connected yet."))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}
