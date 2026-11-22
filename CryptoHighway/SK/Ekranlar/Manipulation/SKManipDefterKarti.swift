//
//  SKManipDefterKarti.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · Manipulation defter + limit emir + şerit (I4-B)
//
//  Defter (prototip `BookCard`): yalnız GERÇEK açık limit emirleri, 8 kademe;
//  derinlik çubuğu kademenin toplam adedi. Kimse yoksa boş defter dürüstçe
//  boş — sentetik 12 kademe YOK (§9 D4). Orta fiyat = eğri fiyatı.
//  Limit emir: BUY/SELL · fiyat · adet · ikincil "PLACE"; açık emirlerim ve
//  iptal. Şerit (prototip `TapeCard`): son 12 gerçek işlem, AD YOK; kendi
//  satırların `YOU`.
//

import SwiftUI

struct SKManipDefterKarti: View {
    @Bindable var model: SKManipModeli
    let enstruman: SKEnstrumanDTO

    /// X401 · 33-delta ŞD2 + ŞD3: alanlar decimalPad (ayracı cihaz bölgesinden) — çıplak `Double` TR «,»yı okumuyordu,
    /// tuş kapalı kalıyordu. Okuma oyuncu sayısının tek kuralı (`SKTutarGirdisi` → `SKAjanKomut.miktarOkuma`);
    /// belirsiz (`1,500`) ya da okunamayan alanla emir yok, sebep Onay 296 sözü.
    private var emirGecerli: Bool { (SKTutarGirdisi.sayi(model.emirFiyat) ?? 0) > 0 && (SKTutarGirdisi.sayi(model.emirAdet) ?? 0) > 0 }
    private var emirOkunamaz: Bool { SKTutarGirdisi.okunamaz(model.emirFiyat) || SKTutarGirdisi.okunamaz(model.emirAdet) }

    var body: some View {
        SKYuzeyKarti(baslik: "ORDER BOOK", dilAnahtari: "sk.m3.piyasa.defter", bilgi: "manip.book",
                     rozet: SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.defter.gercek", "REAL ORDERS ONLY"), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                if let d = model.defter {
                    if d.empty {
                        SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.defter.bos", "EMPTY BOOK · NO OPEN LIMIT ORDERS"))
                    } else {
                        let enBuyuk = max((d.asks + d.bids).map(\.size).max() ?? 1, 1e-9)
                        ForEach(Array(d.asks.prefix(8).reversed().enumerated()), id: \.offset) { _, k in
                            SKDefterKademesi(k: k, oran: k.size / enBuyuk, alis: false)
                        }
                    }
                    HStack(spacing: normalizeWidth(6)) {
                        Text(verbatim: SKPiyasaBicim.dolarFiyat(d.curvePriceUsd, dil: AppLocale.paraDili))
                            .rdlYazi(.satirMetni).monospacedDigit().fontWeight(.bold).foregroundStyle(Color.rdlVurgu).skTekSatir()
                        Text(SKPiyasaMetin.t("sk.m3.piyasa.defter.egri", "CURVE")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        Spacer(minLength: 0)
                        // Makas DOLAR: Server `enIyiFiyatlar` `spread = ask - bid`
                        // (Blok 237; web `${fmtPrice(book.spread)}` aynı rol).
                        // Yüzde basmak birim hatasıydı — `sk_manip_defter_guard` D1.
                        if let s = d.spread {
                            Text(verbatim: SKPiyasaMetin.t("sk.m3.piyasa.defter.makas", "SPREAD") + " " + SKPiyasaBicim.dolarFiyat(s, dil: AppLocale.paraDili))
                                .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        }
                    }
                    .padding(.vertical, normalize(2))
                    .overlay(alignment: .top) { Divider().overlay(Color.rdlCizgi) }
                    .overlay(alignment: .bottom) { Divider().overlay(Color.rdlCizgi) }
                    if !d.empty {
                        let enBuyuk = max((d.asks + d.bids).map(\.size).max() ?? 1, 1e-9)
                        ForEach(Array(d.bids.prefix(8).enumerated()), id: \.offset) { _, k in
                            SKDefterKademesi(k: k, oran: k.size / enBuyuk, alis: true)
                        }
                    }
                } else {
                    SKYuzeyDurumu(metin: model.durum.satir ?? SKPiyasaMetin.t("sk.m3.piyasa.durum.yukleniyor", "READING THE SERVER…"))
                }

                Divider().overlay(Color.rdlCizgi)
                SKYuzeyEtiketi(metin: "LIMIT ORDER", dilAnahtari: "sk.m3.piyasa.emir")
                HStack(spacing: normalizeWidth(6)) {
                    SKSecimCipi(metin: SKPiyasaMetin.t("sk.m3.piyasa.emir.al", "BUY"), secili: model.emirAlis) { model.emirAlis = true }
                    SKSecimCipi(metin: SKPiyasaMetin.t("sk.m3.piyasa.emir.sat", "SELL"), secili: !model.emirAlis) { model.emirAlis = false }
                }
                HStack(spacing: normalizeWidth(6)) {
                    SKPiyasaGirdisi(yerTutucu: SKPiyasaMetin.t("sk.m3.piyasa.emir.fiyat", "PRICE $"), metin: $model.emirFiyat, ondalik: true)
                    SKPiyasaGirdisi(yerTutucu: SKPiyasaMetin.t("sk.m3.piyasa.emir.adet", "SIZE · TOKENS"), metin: $model.emirAdet, ondalik: true)
                }
                // HATA YERİNDE: limit emrin reddi kendi tuşunun üstünde.
                SKPiyasaHataSatiri(metin: model.hataMetni(.limit))
                SKPiyasaIkincilTus(metin: SKPiyasaMetin.t("sk.m3.piyasa.emir.ver", "PLACE LIMIT ORDER"),
                                   acik: emirGecerli,
                                   sebep: emirOkunamaz ? AppLocale.t("sk.terminal.hata.sayi")
                                                       : SKPiyasaMetin.t("sk.m3.piyasa.emir.eksik", "Enter a price and a size first."),
                                   yukleniyor: model.yukleniyor) {
                    Task { await model.emirVer() }
                }
                if let acik = model.benim?.openOrders, !acik.isEmpty {
                    SKYuzeyEtiketi(metin: "YOUR OPEN ORDERS", dilAnahtari: "sk.m3.piyasa.emir.acik")
                    ForEach(acik) { e in
                        // İptal reddi o emrin satırının (✕'in) hemen üstünde.
                        SKPiyasaHataSatiri(metin: model.hataMetni(.iptal(e.id)))
                        HStack(spacing: normalizeWidth(6)) {
                            SKRozet(metin: e.side == "BUY" ? SKPiyasaMetin.t("sk.m3.piyasa.emir.al", "BUY") : SKPiyasaMetin.t("sk.m3.piyasa.emir.sat", "SELL"),
                                    renk: e.side == "BUY" ? .rdlVeri : .rdlZarar, bicim: .ciplak)
                            Text(verbatim: SKPiyasaBicim.adet(e.remaining, dil: AppLocale.paraDili) + " @ " + SKPiyasaBicim.dolarFiyat(e.price, dil: AppLocale.paraDili))
                                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                            Spacer(minLength: 0)
                            Button {
                                SFXManager.shared.haptic(.light)
                                Task { await model.emirIptal(e.id) }
                            } label: {
                                Image(systemName: "xmark").font(.system(.caption).weight(.bold))
                                    .foregroundStyle(Color.rdlSoluk).frame(width: 44, height: 44).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(SKPiyasaMetin.t("sk.m3.piyasa.emir.iptal", "CANCEL ORDER"))
                        }
                    }
                }
            }
        }
    }
}

/// Bir kademe: fiyat · adet · derinlik çubuğu (kademenin payı).
private struct SKDefterKademesi: View {
    let k: SKDefterKademesiDTO
    let oran: Double
    let alis: Bool

    var body: some View {
        let renk: Color = alis ? .rdlVeri : .rdlZarar
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: SKPiyasaBicim.fiyat(k.price, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(renk).skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: SKPiyasaBicim.adet(k.size, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
        .padding(.horizontal, normalizeWidth(4))
        .background(alignment: .trailing) {
            GeometryReader { g in
                Capsule().fill(renk.opacity(0.15))
                    .frame(width: max(2, g.size.width * CGFloat(oran)))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}

/// Sayı girdisi — `rdlGirdi` zemini, `rdlCizgi` kenarı; etiket rolü.
struct SKPiyasaGirdisi: View {
    let yerTutucu: String
    @Binding var metin: String
    var ondalik: Bool = false
    var buyukHarf: Bool = false
    var enFazla: Int = 24

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
        TextField(yerTutucu, text: $metin)
            .textFieldStyle(.plain)
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .foregroundStyle(Color.rdlMetin)
            .keyboardType(ondalik ? .decimalPad : .default)
            .textInputAutocapitalization(buyukHarf ? .characters : .never)
            .autocorrectionDisabled()
            .padding(.horizontal, normalizeWidth(12))
            .frame(minHeight: 44)
            .background(Color.rdlGirdi, in: kose)
            .overlay(kose.stroke(Color.rdlCizgi, lineWidth: 1))
            .onChange(of: metin) { _, y in
                var s = buyukHarf ? y.buyukHarf(.kod) : y
                if s.count > enFazla { s = String(s.prefix(enFazla)) }
                if s != y { metin = s }
            }
    }
}

// MARK: - Şerit

struct SKManipSeritKarti: View {
    let rows: [SKSeritSatiriDTO]

    var body: some View {
        SKYuzeyKarti(baslik: "TAPE", dilAnahtari: "sk.m3.piyasa.serit", bilgi: "manip.records",
                     rozet: SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.serit.adsiz", "NO NAMES"), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                if rows.isEmpty {
                    SKYuzeyDurumu(metin: SKPiyasaMetin.t("sk.m3.piyasa.serit.bos", "EMPTY · NO TRADES YET"))
                }
                ForEach(Array(rows.prefix(12).enumerated()), id: \.offset) { _, r in
                    // #458 (denetci-3 rol kuralı, ref402 AX1 TR «DEF…», fiyat / tutar 0,76'ya küçülüyordu): şerit satırı
                    // ortak defter satırı `SKDefterIkiYan` — parçalar doğal eninde yan yana; sığmazsa saat · fiyat üstte,
                    // tutar · yer · SEN altta sağa dayalı; grup da sığmazsa parçalar alt alta. Yer sütunu en az 44 pt
                    // (satırlar arası hiza), tavan yok. Kesme / küçültme yok; «SEN» satır vurgusu kalır.
                    SKDefterIkiYan(sol: { sarar in
                        Text(verbatim: SKPiyasaBicim.tarih(r.at).map { SKPiyasaBicim.saat($0) } ?? "—")
                            .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skSatirSarar(dogalEn: !sarar)
                        Text(verbatim: SKPiyasaBicim.fiyat(r.price, dil: AppLocale.paraDili))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(r.side == "buy" ? Color.rdlVeri : Color.rdlZarar)
                            .skSatirSarar(dogalEn: !sarar)
                    }, sag: { sarar in
                        Text(verbatim: SKStrikeBicim.dolar(r.quoteUsd, dil: AppLocale.paraDili))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skSatirSarar(dogalEn: !sarar)
                        Text(r.venue == "book" ? SKPiyasaMetin.t("sk.m3.piyasa.serit.defter", "BOOK") : SKPiyasaMetin.t("sk.m3.piyasa.defter.egri", "CURVE"))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skSatirSarar(dogalEn: !sarar)
                            .frame(minWidth: normalizeWidth(44), alignment: .trailing)
                        if r.mine {
                            SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.sen", "YOU"), renk: .rdlVurgu, bicim: .dolgu)
                        }
                    }, bosluk: normalizeWidth(6))
                    .padding(.horizontal, normalizeWidth(4))
                    .background(r.mine ? Color.rdlVurgu.opacity(0.08) : Color.clear, in: Capsule())
                }
            }
        }
    }
}
