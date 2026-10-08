//
//  SKLaunchFormu.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · yeni token formu (I4-B)
//
//  Prototip `LaunchForm`: ad (≤ 24) · ticker (2–8, A–Z0–9) · dev buy çipleri ·
//  anti-sniper anahtarı · vesting çipleri · TEK birincil tuş. Bedel (20 gold
//  + dev buy) ve açılış piyasa değeri sunucunun kuralıdır; ⓘ anlatır, burada
//  hesaplanmaz. Başarılı lansman: whoosh + damga + köz (parçacık host'u).
//

import SwiftUI

struct SKLaunchFormu: View {
    @Bindable var model: SKLaunchModeli
    @State private var tusCercevesi: CGRect = .zero

    var body: some View {
        SKYuzeyKarti(baslik: "NEW VIRTUAL TOKEN", dilAnahtari: "sk.m3.piyasa.form", bilgi: "launch.page",
                     rozet: SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.form.sanal", "VIRTUAL TOKENS"), renk: .rdlVeri, bicim: .cerceve)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                SKYuzeyEtiketi(metin: "NAME", dilAnahtari: "sk.m3.piyasa.form.ad")
                SKPiyasaGirdisi(yerTutucu: SKPiyasaMetin.t("sk.m3.piyasa.form.adIpucu", "2–24 LETTERS, DIGITS OR SPACES"), metin: $model.ad, enFazla: 24)
                SKYuzeyEtiketi(metin: "TICKER", dilAnahtari: "sk.m3.piyasa.form.ticker")
                SKPiyasaGirdisi(yerTutucu: SKPiyasaMetin.t("sk.m3.piyasa.form.tickerIpucu", "2–8 LETTERS OR DIGITS"), metin: $model.ticker, buyukHarf: true, enFazla: 8)
                    .onChange(of: model.ticker) { _, y in
                        let s = y.buyukHarf(.kod).filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
                        if s != y { model.ticker = s }
                    }
                SKYuzeyEtiketi(metin: "DEV BUY", dilAnahtari: "sk.m3.piyasa.form.devBuy", bilgi: "launch.rug")
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKLaunchModeli.devBuylar, id: \.self) { d in
                        SKSecimCipi(metin: d == 0 ? SKPiyasaMetin.t("sk.m3.piyasa.form.yok", "NONE") : SKStrikeBicim.dolar(Double(d), dil: AppLocale.paraDili),
                                    secili: model.devBuy == d) { model.devBuy = d }
                    }
                }
                HStack(spacing: normalizeWidth(6)) {
                    SKYuzeyEtiketi(metin: "ANTI-SNIPER FEE", dilAnahtari: "sk.m3.piyasa.form.antiSniper", bilgi: "launch.sniper")
                    Spacer(minLength: 0)
                    SKSecimCipi(metin: model.antiSniper ? SKPiyasaMetin.t("sk.m3.piyasa.acik", "ON") : SKPiyasaMetin.t("sk.m3.piyasa.kapali", "OFF"),
                                secili: model.antiSniper) { model.antiSniper.toggle() }
                        .frame(width: normalizeWidth(72))
                }
                SKYuzeyEtiketi(metin: "VESTING FOR YOU", dilAnahtari: "sk.m3.piyasa.form.vesting", bilgi: "launch.vesting")
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKLaunchModeli.vestPctler, id: \.self) { v in
                        SKSecimCipi(metin: SKSayi.bps(Double(v) * 100, dil: AppLocale.paraDili, hane: 0...0), secili: model.vestPct == v) { model.vestPct = v }
                    }
                }
                HStack(spacing: normalizeWidth(6)) {
                    Text(SKPiyasaMetin.t("sk.m3.piyasa.form.bedel", "COSTS GOLD + THE DEV BUY"))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    SKBilgiDugmesi(kimlik: "launch.curve").frame(height: RDLOlcu.bilgiCapi)
                }
                SKPiyasaHataSatiri(metin: model.hataMetni(.lansman))
                SKPiyasaBirincilTus(metin: SKPiyasaMetin.t("sk.m3.piyasa.form.baslat", "LAUNCH") + (model.ticker.isEmpty ? "" : " " + SKPiyasaBicim.ticker(model.ticker)),
                                    acik: model.formGecerli,
                                    sebep: SKPiyasaMetin.t("sk.m3.piyasa.form.eksik", "NAME 2–24 · TICKER 2–8 FIRST"),
                                    yukleniyor: model.yukleniyor) {
                    Task {
                        if await model.lansmanAc() {
                            SKSesCalar.ortak.cal(.whoosh, kazanc: 0.7)
                            SKSesCalar.ortak.cal(.stamp, kazanc: 0.5)
                            SFXManager.shared.haptic(.successPop)
                            if tusCercevesi != .zero {
                                SKParcacikHavuzu.ortak.yay(.ember, nokta: CGPoint(x: tusCercevesi.midX, y: tusCercevesi.midY), sayi: 40, guc: 1.2)
                            }
                        }
                    }
                }
                .background(GeometryReader { g in
                    Color.clear.onAppear { tusCercevesi = g.frame(in: .global) }
                        .onChange(of: g.frame(in: .global)) { _, y in tusCercevesi = y }
                })
            }
        }
    }
}
