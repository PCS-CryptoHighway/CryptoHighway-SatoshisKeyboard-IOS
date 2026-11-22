//
//  SKManipPiyasaKarti.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · Manipulation piyasa kartı (I4-B)
//
//  Seçili enstrümanın başlığı, fiyatı, 1 sa / 5 dk değişimi ve mum grafiği
//  (`SKMumGrafigi`, yerli Canvas). Açık pozisyonun giriş ve likidasyon
//  çizgileri grafiğe düşer. PUMP: kartın dibinden köz yayılır (parçacık
//  host'u `SKParcacikHavuzu`, ekran ZStack'inde) · DUMP: cam çatlağı (statik
//  `Path`, kare saati yok). Balina alarmı 30 sn üstte durur.
//

import SwiftUI

struct SKManipPiyasaKarti: View {
    let enstruman: SKEnstrumanDTO
    let detay: SKLansmanDetayiDTO?
    let pozisyon: SKManipPozisyonDTO?
    let alarm: SKBalinaDTO?
    let pumping: Bool
    let dumping: Bool
    /// Grafiğin KÜRESEL çerçevesi — parçacık doğuş noktası için ekrana verilir.
    @Binding var cerceve: CGRect

    private var cizgiler: [SKMumCizgisi] {
        guard let p = pozisyon, p.acik else { return [] }
        return [
            SKMumCizgisi(fiyat: p.entry, renk: .rdlVurgu, baslik: SKPiyasaMetin.t("sk.m3.piyasa.grafik.giris", "ENTRY")),
            SKMumCizgisi(fiyat: p.liq, renk: .rdlZarar, baslik: SKPiyasaMetin.t("sk.m3.piyasa.grafik.liq", "LIQ"), kesik: true),
        ]
    }

    var body: some View {
        SKYuzeyKarti(baslik: SKPiyasaBicim.ticker(enstruman.ticker), bilgi: "manip.market", rozet: SKRozet(metin: enstruman.name, renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    if pumping {
                        Image(systemName: "flame.fill").font(.system(.body)).foregroundStyle(Color.rdlKor).accessibilityHidden(true)
                    } else if dumping {
                        Image(systemName: "bolt.slash.fill").font(.system(.body)).foregroundStyle(Color.rdlZarar).accessibilityHidden(true)
                    }
                    SKYuzeyDegeri(metin: SKPiyasaBicim.dolarFiyat(detay?.curve.priceUsd ?? enstruman.priceUsd, dil: AppLocale.paraDili))
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: normalize(2)) {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(SKPiyasaMetin.t("sk.m3.piyasa.grafik.1sa", "1H")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Text(verbatim: SKPiyasaBicim.oranYuzde(enstruman.change1h, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit()
                                .foregroundStyle(skPiyasaOranRengi(enstruman.change1h))
                        }
                        .skTekSatir()
                        HStack(spacing: normalizeWidth(4)) {
                            Text(SKPiyasaMetin.t("sk.m3.piyasa.grafik.5dk", "5M")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            // X352: ayrıntı gelene dek 5 dk değişimi BİLİNMİYOR → «—» soluk (eskiden `?? 0` «0%» basıyordu).
                            Text(verbatim: detay.map { SKPiyasaBicim.oranYuzde($0.change5m, dil: AppLocale.paraDili) } ?? "—").rdlYazi(.satirMetni).monospacedDigit()
                                .foregroundStyle(detay.map { skPiyasaOranRengi($0.change5m) } ?? Color.rdlSoluk)
                        }
                        .skTekSatir()
                    }
                }
                HStack(spacing: normalizeWidth(6)) {
                    SKTokenDurumRozeti(durum: enstruman.durum)
                    SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.mcap", "MCAP") + " " + SKStrikeBicim.dolar(enstruman.marketCapUsd, dil: AppLocale.paraDili), renk: .rdlSoluk, bicim: .ciplak)
                    SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.hacim", "VOL") + " " + SKStrikeBicim.dolar(enstruman.volumeUsd, dil: AppLocale.paraDili), renk: .rdlSoluk, bicim: .ciplak)
                }
                ZStack(alignment: .top) {
                    if let d = detay, !d.candles.isEmpty {
                        SKMumGrafigi(mumlar: d.candles, cizgiler: cizgiler)
                    } else {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.grafik.bos", "NO CANDLES YET"))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    if dumping { SKCamCatlagi() }
                    if let a = alarm { SKBalinaBandi(alarm: a, ticker: enstruman.ticker) }
                }
                .frame(height: normalizeHeight(190))
                .background(GeometryReader { g in
                    Color.clear.onAppear { cerceve = g.frame(in: .global) }
                        .onChange(of: g.frame(in: .global)) { _, y in cerceve = y }
                })
            }
        }
    }
}

/// Prototip `DumpCracks`: statik çatlak yolu, kare saati yok.
struct SKCamCatlagi: View {
    var body: some View {
        Canvas { ctx, b in
            let w = b.width, h = b.height
            var p = Path()
            let cizgiler: [[CGPoint]] = [
                [CGPoint(x: 0.5, y: 0), CGPoint(x: 0.465, y: 0.2), CGPoint(x: 0.535, y: 0.32), CGPoint(x: 0.445, y: 0.5), CGPoint(x: 0.515, y: 0.7), CGPoint(x: 0.47, y: 1)],
                [CGPoint(x: 0.465, y: 0.2), CGPoint(x: 0.3, y: 0.27), CGPoint(x: 0.15, y: 0.13)],
                [CGPoint(x: 0.535, y: 0.32), CGPoint(x: 0.75, y: 0.4), CGPoint(x: 0.9, y: 0.3)],
                [CGPoint(x: 0.445, y: 0.5), CGPoint(x: 0.275, y: 0.63)],
                [CGPoint(x: 0.515, y: 0.7), CGPoint(x: 0.725, y: 0.8)],
            ]
            for c in cizgiler {
                for (i, n) in c.enumerated() {
                    let q = CGPoint(x: n.x * w, y: n.y * h)
                    i == 0 ? p.move(to: q) : p.addLine(to: q)
                }
            }
            ctx.stroke(p, with: .color(Color.rdlZarar.opacity(0.6)), lineWidth: 1.5)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Prototip `WhaleBanner`: gerçek büyük emir, anonim; 30 sn.
struct SKBalinaBandi: View {
    let alarm: SKBalinaDTO
    let ticker: String

    var body: some View {
        let yukari = alarm.movePct >= 0
        let renk: Color = yukari ? .rdlAmber : .rdlZarar
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: yukari ? "arrow.up.right.circle.fill" : "arrow.down.right.circle.fill")
                .font(.system(.title3)).foregroundStyle(renk).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(verbatim: SKPiyasaMetin.t("sk.m3.piyasa.alarm.baslik", "WHALE ALARM") + " · " + ticker)
                    .rdlYazi(.rozet).foregroundStyle(renk).skSatirSarar()
                Text(verbatim: (yukari ? SKPiyasaMetin.t("sk.m3.piyasa.alarm.aldi", "BOUGHT") : SKPiyasaMetin.t("sk.m3.piyasa.alarm.satti", "SOLD"))
                     + " " + SKStrikeBicim.dolar(alarm.sizeUsd, dil: AppLocale.paraDili) + " " + SKPiyasaMetin.t("sk.m3.piyasa.alarm.tekSeferde", "AT ONCE"))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            Spacer(minLength: 0)
            Text(verbatim: SKPiyasaBicim.oranYuzde(alarm.movePct, dil: AppLocale.paraDili))
                .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(renk).skTekSatir()
        }
        .padding(normalize(8))
        .cardStyle(cornerRadius: normalize(RDLOlcu.cipKosesi), accent: renk)
        .padding(normalize(6))
        .allowsHitTesting(false)
    }
}
