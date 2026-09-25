//
//  SKUyanisStrike.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C4c)
//
//  STRIKE-OFFER — iki büyük tuş, dönen halka, tek cümle
//  ==================================================
//
//  Kaynak: `StrikeStage.tsx` › `StrikeOffer` + `StrikeKey` · `Ring.tsx`.
//  M0 eşi: `ch-sk-m0.html` `strikeStage()` (LIVE değilken tuş %40 opak,
//  `aria-disabled`).
//
//  ═══ ROL KURALI (plan §0.3) — PROTOTİPTEN BİLEREK SAPAN ÜÇ ŞEY ═════════
//  · LONG/SHORT yazısı `.tus` rolü (700 · 15 · 0,20 em · büyük harf · köşe
//    8). Prototip 18 px · 0,25 em · köşe 12 yazıyor; "aynı rol = aynı
//    görünüm" ⇒ Pro'nun REINFORCE/ATTACK tuşlarıyla aynı rol.
//  · Alt satır ("price goes up") `.etiket` rolü: 10 px soluk — prototipin
//    boyu ve rengi; etiket ailesi büyük harf yazar (prototip küçük harf).
//  · Tuş gölgesi `rdlTusGolgesi` (sabit `#2a1f0c` değil — §0.3).
//
//  ═══ TUŞ NE ZAMAN AÇIK (M1-C4d) ═══════════════════════════════════════
//  Strike bir işlemdir: sonuç ve gold SUNUCUDAN (not §7). Tuş açık = LIVE
//  **ve** `SKStrikeServisi.acik` (adres + bootstrap `SK_ONBOARDING_ENABLED`
//  + oturum). Kapalıyken NEDENİNİ söyler; bir strike fiyat yokluğundan ya
//  da ağdan geri döndüyse o sebep de tek satır yazılır.
//

import SwiftUI

enum SKUyanisStrike {
    /// Teklif halkasının turu (`DEMO.firstStrike.offerRingMs`).
    static let halkaMs = 15_000
    /// Halkanın kadansı (`useClockNow(50)`).
    static let halkaKadansMs = 50
    /// Halka boyu ve çizgisi (`<Ring size={52} />`, `stroke = 3`).
    static let halkaCapi: CGFloat = 52
    static let halkaCizgisi: CGFloat = 3
    /// `amber-faint` = vurgu %38 + zemin (M0 `build/css.js`).
    static let halkaIzOrani = 0.38
    /// Tuşun ölçüsü (`h-24 w-36`) ve katı gölgesi (`0 8px 0`).
    static let tusGenislik: CGFloat = 144
    static let tusYukseklik: CGFloat = 96
    static let tusGolgesi: CGFloat = 8
}

enum SKStrikeTarafi: String {
    case long, short
}

/// Strike-offer sahnesi. Beslemeyi gözleyen yaprak (LIVE değilken tuşlar bekler).
struct SKUyanisStrikeTeklifi: View {
    let akis: SKUyanisAkisi
    @State private var halkaBas = Date()

    var body: some View {
        SKBeslemeOkuyucu { durum, _ in
            let servis = SKStrikeServisi.ortak.acik == true
            let acik = durum == .canli && servis
            return VStack(spacing: normalize(12)) {
                // Önceki deneme neden geri döndü (fiyat yok, ağ yok) — sonuç uydurulmaz.
                if let not = akis.strikeNotu {
                    Text(SKUyanisMetin.t(not.metinAnahtari))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlZarar)
                        .multilineTextAlignment(.center)
                }
                HStack(spacing: normalize(12)) {
                    SKStrikeTusu(taraf: .long, acik: acik) { akis.strikeSec($0) }
                    SKTeklifHalkasi(bas: halkaBas)
                    SKStrikeTusu(taraf: .short, acik: acik) { akis.strikeSec($0) }
                }
                // Kapalı tuş NEDENİNİ söyler (`olu_tap_guard`): canlı fiyat yok ⇒
                // tuşlar bekler; canlı ama strike ucu yok ⇒ henüz açık değil.
                if !acik {
                    Text(SKUyanisMetin.t(durum != .canli ? "uyanis.strike.bekler" : "uyanis.strike.kapali"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .multilineTextAlignment(.center)
                }
                HStack(spacing: normalize(8)) {
                    Text(SKUyanisMetin.t("uyanis.strike.alt"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .multilineTextAlignment(.center)
                    SKBilgiDugmesi(kimlik: "strike.offer")
                        .frame(height: RDLOlcu.bilgiCapi)
                }
            }
        }
        // Halka her tur başında hafif tıklar (`play('tick', { gain: 0.3 })`).
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(SKUyanisStrike.halkaMs))
                guard !Task.isCancelled else { return }
                halkaBas = Date()
                SKSesCalar.ortak.cal(.tick, kazanc: 0.3)
            }
        }
    }
}

private struct SKStrikeTusu: View {
    let taraf: SKStrikeTarafi
    let acik: Bool
    let sec: (SKStrikeTarafi) -> Void

    var body: some View {
        let long = taraf == .long
        let renk = long ? Color.rdlVeri : Color.rdlZarar
        let kose = RoundedRectangle(cornerRadius: normalize(8))
        Button {
            // Basışın hissi (ses akışta: click + thock 0,8); CH'nin haptik ayarına bağlı.
            SFXManager.shared.haptic(.medium)
            sec(taraf)
        } label: {
            VStack(spacing: normalize(4)) {
                Image(systemName: long ? "arrow.up" : "arrow.down")
                    .font(.title3.weight(.bold))
                Text(SKUyanisMetin.t(long ? "uyanis.strike.long" : "uyanis.strike.short"))
                    .rdlYazi(.tus)
                    .skTekSatir()
                Text(SKUyanisMetin.t(long ? "uyanis.strike.long.alt" : "uyanis.strike.short.alt"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
            }
            .foregroundStyle(renk)
            .frame(width: normalize(SKUyanisStrike.tusGenislik), height: normalize(SKUyanisStrike.tusYukseklik))
            .background(Color.rdlGirdi, in: kose)
            .overlay(kose.stroke(renk, lineWidth: 2))
            .background(Color.rdlTusGolgesi.clipShape(kose).offset(y: normalize(SKUyanisStrike.tusGolgesi)))
            .contentShape(kose)
        }
        .buttonStyle(.plain)
        .disabled(!acik)
        // ⚠ Ölçüldü (M1-C4c karesi): tek katman olmadan %40 opaklık her
        //   katmana ayrı uygulanıyor ve gölge tuşun İÇİNDEN görünüyordu.
        .compositingGroup()
        .opacity(acik ? 1 : 0.4)
    }
}

/// Geri sayım halkası (`Ring.tsx`): iz + kalan kısım, tepeden saat yönünde.
private struct SKTeklifHalkasi: View {
    let bas: Date

    var body: some View {
        TimelineView(.periodic(from: bas, by: Double(SKUyanisStrike.halkaKadansMs) / 1000)) { baglam in
            let gecen = baglam.date.timeIntervalSince(bas) * 1000
            let kalan = max(0, min(1, 1 - gecen / Double(SKUyanisStrike.halkaMs)))
            ZStack {
                Circle()
                    .stroke(Color.rdlVurgu.opacity(SKUyanisStrike.halkaIzOrani), lineWidth: SKUyanisStrike.halkaCizgisi)
                Circle()
                    .trim(from: 0, to: kalan)
                    .stroke(Color.rdlVurgu, style: StrokeStyle(lineWidth: SKUyanisStrike.halkaCizgisi, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .padding(SKUyanisStrike.halkaCizgisi / 2)
            .frame(width: normalize(SKUyanisStrike.halkaCapi), height: normalize(SKUyanisStrike.halkaCapi))
        }
        .accessibilityHidden(true)
    }
}
