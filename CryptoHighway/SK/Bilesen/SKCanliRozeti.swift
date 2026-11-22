//
//  SKCanliRozeti.swift
//  CryptoHighway · Satoshi's Keyboard · canlı besleme rozeti (M1-D I-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Beslemenin hâlleri tek rozette: **LIVE** · **CONNECTING** · **OFFLINE**
//  · **LAST TRADE** (X135: bağlı, bu sembolde son işlem > 5 s)
//  (M0 `statusBadge`, mimari notu §2 + §4.5). SIM yok, replay yok: rozet
//  yalnız gerçek hâli söyler; OFFLINE gizlenmez, amber yazılır.
//
//  ═══ ROL ═════════════════════════════════════════════════════════════════
//  Rozet rolü (700 · 10 · 0,15 em · büyük harf · 18 pt). Renk: LIVE
//  `rdlVeri` · CONNECTING `rdlSoluk` · OFFLINE `rdlAmber` (not §2). Çerçeve
//  M0'daki gibi rengin %60'ı; CONNECTING çerçevesiz (M0 `…`).
//
//  ═══ NABIZ (`nabiz: true`) ═══════════════════════════════════════════════
//  LIVE noktası M0'da `animate-pulse`. Ekranda EN FAZLA BİR rozet nabız
//  taşır ve o nabız ekranın tek SÜRÜCÜSÜDÜR (not §6 · `AmbientGate` DEBUG
//  tekilliği; 543-b'den beri Core Animation katmanı `AmbientNabiz`). Bu, `AmbientBreath` başlığındaki *"Terminal'de bilerek
//  yok"* cümlesinin dürüst istisnasıdır: nefes dekor değil, VERİNİN canlı
//  olduğunu söyler ve veri canlı değilken (CONNECTING/OFFLINE) hiç kurulmaz.
//  543-b (2026-11-01, ölçüldü): nabız `AmbientNabiz` katman kipiyle çizilir —
//  opaklık Core Animation'da, kare başına SwiftUI gövdesi ve `normalize` 0.
//  Görünüm: 6 pt `rdlVeri` nokta, opaklık 0.5 ↔ 1.0, sinüs. Periyot `periyot`:
//  Terminal 2,0 sn (M0) · Train 1,4 sn (`trainNabizPeriyodu`, pilot `@keyframes
//  nabiz 1.4s`; P01 açık tur dairesi aynı periyotta eşi — `AmbientNabizEsi`,
//  rozet atmıyorken o da atmaz; 547-b).
//

import SwiftUI

struct SKCanliRozeti: View {
    let durum: SKBeslemeDurumu
    /// LIVE noktası nefes alsın mı — ekran başına yalnız BİR rozet `true`.
    var nabiz = false
    /// `AmbientGate` anahtarı (ekran başına tek).
    var nabizAnahtari = "sk.terminal.canli"
    /// Nabız periyodu — varsayılan M0 2 sn; Train ekranı pilotun 1,4 sn'si (`trainNabizPeriyodu`, 547-b).
    var periyot = SKCanliRozeti.nabizPeriyodu
    /// X287 (KARAR 161 c): şerit rozetinde çevrimdışı coin sayısı — OFFLINE rozetinin AYNI görünümü, söz «N OFFLINE»
    /// (web `feed.offlineCount` baytı). `nil` = tek beslemenin rozeti (bugünkü söz).
    var cevrimdisiSayisi: Int? = nil

    /// LIVE noktası (6 pt). `body`nin ÜSTÜNDE durur: `kap_zemini_guard` bir
    /// `RoundedRectangle`dan sonraki ilk `.fill(`i kart malzemesi sayar.
    private var nokta: some View {
        Circle().fill(Color.rdlVeri).frame(width: normalize(6), height: normalize(6))
    }

    var body: some View {
        switch durum {
        case .canli:
            HStack(spacing: normalize(6)) {
                if nabiz {
                    AmbientNabiz(screenKey: nabizAnahtari, period: periyot,
                                 renk: .rdlVeri, bicim: .nokta(dip: 0.5, tepe: 1.0), cap: normalize(6))
                } else {
                    nokta
                }
                Text(AppLocale.t("sk.rozet.canli", value: "LIVE"))
            }
            .rdlYazi(.rozet)
            .lineLimit(1)
            .fixedSize()   // #458: rozet yazısı doğal eninde, küçülmez
            .foregroundStyle(Color.rdlVeri)
            .rdlTusIcBoslugu(.rozet, 6)
            .frame(minHeight: RDLOlcu.rozetYuksekligi)   // #458: boy taban, AX1'de büyür
            .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlVeri.opacity(0.6), lineWidth: 1))
            .accessibilityLabel(AppLocale.t("sk.rozet.canli.a11y", value: "Live prices"))
        case .baglaniyor:
            Text(AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING"))
                .rdlYazi(.rozet)
                .lineLimit(1)
                .fixedSize()   // #458: rozet yazısı doğal eninde, küçülmez
                .foregroundStyle(Color.rdlSoluk)
                .padding(.horizontal, normalize(6))
                .frame(minHeight: RDLOlcu.rozetYuksekligi)   // #458: boy taban, AX1'de büyür
        case .sonIslem:
            // X135: bağlı, akış canlı, bu sembolde son işlem > 5 s — OFFLINE değil,
            // LIVE da değil. Onaylı CH sözü (`terminal.price.lastKnown`), soluk ve
            // çerçeveli (VIRTUAL $ rozetiyle aynı sakin dil; alarm rengi yok).
            Text(AppLocale.t("terminal.price.lastKnown", value: "LAST TRADE"))
                .rdlYazi(.rozet)
                .lineLimit(1)
                .fixedSize()   // #458: rozet yazısı doğal eninde, küçülmez
                .foregroundStyle(Color.rdlSoluk)
                .rdlTusIcBoslugu(.rozet, 6)
                .frame(minHeight: RDLOlcu.rozetYuksekligi)   // #458: boy taban, AX1'de büyür
                .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlCizgi, lineWidth: 1))
        case .cevrimdisi:
            Text(cevrimdisiSayisi.map { AppLocale.t("sk.rozet.cevrimdisiSayisi", SKSayi.sayi(Double($0), hane: 0, dil: AppLocale.paraDili)) }
                 ?? AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"))
                .rdlYazi(.rozet)
                .lineLimit(1)
                .fixedSize()   // #458: rozet yazısı doğal eninde, küçülmez
                .foregroundStyle(Color.rdlAmber)
                .rdlTusIcBoslugu(.rozet, 6)
                .frame(minHeight: RDLOlcu.rozetYuksekligi)   // #458: boy taban, AX1'de büyür
                .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlAmber.opacity(0.6), lineWidth: 1))
        }
    }

    /// M0 `animate-pulse` = 2 sn (Tailwind); `RDLMotion.breathPeriod` (4 sn)
    /// dekoratif nefesin kanonu, bu bir sinyal — prototipin kadansı.
    static let nabizPeriyodu: Double = 2.0
    /// Train ekranının TEK periyodu (547-b): pilot iki nabzı da `@keyframes nabiz 1.4s` ile sürer —
    /// oynatıcı LIVE rozeti ve P01 açık tur dairesi (eş) aynı periyot, aynı duvar saati fazı.
    static let trainNabizPeriyodu: Double = 1.4
}

/// "VIRTUAL $" rozeti — canlı dil (plan §0.3): para çipleri VIRTUAL $,
/// LIVE rozetinin yanında. Rozet rolü, soluk çerçeve.
struct SKSanalDolarRozeti: View {
    var body: some View {
        Text(AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"))
            .rdlYazi(.rozet)
            .lineLimit(1)
            .fixedSize()   // #458: rozet yazısı doğal eninde, küçülmez
            .foregroundStyle(Color.rdlSoluk)
            .rdlTusIcBoslugu(.rozet, 6)
            .frame(minHeight: RDLOlcu.rozetYuksekligi)   // #458: boy taban, AX1'de büyür
            .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}
