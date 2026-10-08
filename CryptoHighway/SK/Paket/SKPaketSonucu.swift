//
//  SKPaketSonucu.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  Açılışın sonuç kartı — prototip `Crate` reveal kartı (w 320 · p-5 · 2 px
//  nadirlik çerçevesi · nadirlik etiketi 10 px 0,35 em · glif 96 · ad xl).
//
//  ═══ TEK CTA ÇİFTİ (M2 §9 D4) ═════════════════════════════════════════════
//  KEEP · SELL BACK 85%. Başka düğme YOK: "bir daha aç", "bir tane daha",
//  indirimli ikinci paket bu kartta doğmaz. Geri alım yalnız bu açılışta ve
//  sunucunun verdiği `buybackUntil` içinde; süre dolduysa düğme çizilmez
//  (geri sayım da yok — `countdown_kadans_guard`; baskı dili yok, E-05).
//  Sunucu yine de son sözü söyler (409 BUYBACK_CLOSED → tek satır).
//
//  ═══ MAKBUZ (`gold_harcama_onayi_guard` Y3) ═══════════════════════════════
//  Harcamanın kapanışı sessiz değil: kart ne ödendiğini söyler; geri alımda
//  ne iade edildiğini söyler.
//

import SwiftUI

struct SKPaketSonucu: View {
    let acilis: SKPaketAcilisiDTO
    /// Ödenen tutarın metni (sunucu `price` ya da açılan paketin fiyatı).
    let odenen: String?
    let kapat: () -> Void

    @State private var iade: String?
    @State private var hata: SKPaketHatasi?
    @State private var satiliyor = false

    private var nadirlik: SKPaketNadirligi { acilis.nadirlik ?? .common }

    var body: some View {
        VStack(spacing: normalize(12)) {
            // Nadirlik bir ROZETTİR (renkli rol), etiket değil — etiket rolü soluk kalır.
            Text(AppLocale.t(nadirlik.etiketAnahtari, value: nadirlik.rawValue))
                .rdlYazi(.rozet)
                .skTekSatir()
                .foregroundStyle(nadirlik.renk)

            Image(systemName: glif)
                .font(.system(.largeTitle, weight: .semibold))
                .foregroundStyle(nadirlik.renk)
                .frame(height: normalize(96))
                .accessibilityHidden(true)

            Text(odulAdi)
                .rdlYazi(.kartBasligi)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)

            if let seri = acilis.reward.serial {
                HStack(spacing: normalize(6)) {
                    Text(seriMetni(seri))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                    SKBilgiDugmesi(kimlik: "inventory.serial")
                        .frame(height: RDLOlcu.bilgiCapi)
                }
            }

            if let odenen {
                Text(AppLocale.t("sk.paket.makbuz", value: "Paid") + " " + odenen)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
            }
            if let iade {
                Text(AppLocale.t("sk.paket.iadeMakbuzu", value: "Sold back for") + " " + iade)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(Color.rdlKazanc)
            }
            if let hata {
                Text(verbatim: hata.metin)
                    .rdlYazi(.satirMetni)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlZarar)
            }

            VStack(spacing: normalize(8)) {
                dugme(iade == nil ? AppLocale.t("sk.paket.tut", value: "KEEP")
                                  : AppLocale.t("sk.paket.kapat", value: "CLOSE"),
                      birincil: true, eylem: kapat)
                if iade == nil, hata != .geriAlimKapali, acilis.geriAlimAcik(Date()), let para = acilis.para,
                   let tutar = acilis.buybackAmount {
                    HStack(spacing: normalize(6)) {
                        dugme(AppLocale.t("sk.paket.geriSat", value: "SELL BACK 85%") + " · " + para.metin(tutar, dil: AppLocale.paraDili),
                              birincil: false) {
                            Task { await geriSat(para) }
                        }
                        SKBilgiDugmesi(kimlik: "packs.buyback")
                            .frame(height: RDLOlcu.bilgiCapi)
                    }
                }
            }
            .padding(.top, normalize(4))
        }
        .padding(normalize(20))
        .frame(maxWidth: normalize(320))
        .cardStyle(accent: nadirlik.renk, fill: .rdlZemin)
        .overlay(
            RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
                .stroke(nadirlik.renk, lineWidth: 2)
        )
        .torenVurusu(tetik: acilis.id, vurgu: nadirlik.renk, kose: RDLOlcu.kartKosesi)
    }

    private func geriSat(_ para: SKPaketParasi) async {
        // Çift dokunuş iki istek doğurmaz; ikinci dokunuş sessiz değil, aynı
        // cevabı bekler (düğme görünür kalır — `olu_tap_guard` sessiz kapı).
        guard !satiliyor else { return }
        satiliyor = true
        defer { satiliyor = false }
        switch await SKPaketServisi.ortak.geriSat(acilis) {
        case .success(let c):
            hapticFeedback(style: .light)
            SKSesCalar.ortak.cal(.tick, kazanc: 0.6, perde: 1.3)
            iade = (SKPaketParasi(rawValue: c.currency.lowercased()) ?? para).metin(c.refund, dil: AppLocale.paraDili)
        case .failure(let h):
            hata = h
        }
    }

    private var glif: String {
        guard acilis.reward.type == "cosmetic" else { return "scroll" }
        switch acilis.reward.kind {
        // S2-c `reward.kind`: keycaps | animation | badge | frame | pfp
        case "keycaps": return "keyboard"
        case "animation": return "sparkles"
        case "badge": return "rosette"
        case "frame": return "square.dashed"
        case "pfp": return "person.crop.circle"
        default: return "seal"
        }
    }

    private var odulAdi: String {
        let o = acilis.reward
        if o.type == "cosmetic" { return o.name ?? AppLocale.t(nadirlik.etiketAnahtari, value: nadirlik.rawValue) }
        var parca: [String] = []
        if let c = o.copy, c > 0 {
            parca.append("\(c) " + AppLocale.t(c == 1 ? "sk.paket.copyScroll" : "sk.paket.copyScrolls",
                                               value: c == 1 ? "Copy Scroll" : "Copy Scrolls"))
        }
        if let b = o.boost, b > 0 {
            parca.append("\(b) " + AppLocale.t(b == 1 ? "sk.paket.boostScroll" : "sk.paket.boostScrolls",
                                               value: b == 1 ? "Boost Scroll" : "Boost Scrolls"))
        }
        return parca.joined(separator: " + ")
    }

    private func seriMetni(_ seri: Int) -> String {
        // Seri numarası ETİKET sayıdır: gruplanmaz, dilden bağımsız (KARAR 52 i
        // "#sıra" kuralı · K6 I-K6-8). Eskiden cihaz bölgesiyle gruplanıyordu.
        let no = "No. \(seri)"
        guard let sezon = acilis.reward.season else { return no }
        return AppLocale.t("sk.paket.sezon", value: "Season") + " \(sezon) · " + no
    }

    private func dugme(_ metin: String, birincil: Bool, eylem: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback(style: .light)
            eylem()
        } label: {
            Text(metin)
                .rdlYazi(.dugme)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(birincil ? Color.inkOnAccent : Color.rdlMetin)
                .rdlTusIcBoslugu(.dugme)
                .frame(maxWidth: .infinity)
                .frame(height: normalize(44))
                .background {
                    if birincil {
                        RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).fill(Color.brandCyan)
                    } else {
                        RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
