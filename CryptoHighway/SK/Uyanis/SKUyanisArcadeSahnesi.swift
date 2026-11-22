//
//  SKUyanisArcadeSahnesi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C5d)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Üç vuruş: **arcade-call** (tur çağrısı: havuz · UP/DOWN · miktar),
//  **arcade-locked** (kilit · şimdi · sen · kıvılcım çizgisi · Day N),
//  **arcade-result** (uzlaşma · "Open the terminal" · "Next round").
//  Kaynak: prototip `ArcadeStage.tsx` + M0 `paintArcadeCall/Locked` +
//  `arcadeStage()`. Sayılar SUNUCUDAN (`SKArcadeServisi`); istemci çizer.
//
//  ═══ KAPALI HÂL (bugün) ═══════════════════════════════════════════════════
//  Arcade ucu Server'da henüz yok ⇒ arcade-call DÜRÜST kapalı kart: tek
//  satır neden + "Open the terminal". Sahte tur çizilmez (S9 · L208 · L244).
//

import SwiftUI

// MARK: - Biçim

enum SKArcadeBicim {
    /// Prototip `fmtClock`: "0:12".
    static func saat(_ ms: Int) -> String {
        let s = max(0, ms + 999) / 1000
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }

    /// Ödeme katı (KARAR 62 c): EN `1.47x` · TR `1,47x` — sonda ASCII `x`,
    /// iki hane. Tek biçimleyici `SKSayi.carpan` (K6 · I-K6-5).
    static func kat(_ x: Double, dil: SKParaDili) -> String { SKSayi.carpan(x, dil: dil, hane: 2...2) }
}

private func skTarafRengi(_ taraf: String?) -> Color {
    switch taraf {
    case SKArcadeTaraf.up.rawValue: return .rdlVeri
    case SKArcadeTaraf.down.rawValue: return .rdlZarar
    default: return .rdlSoluk
    }
}

/// Yön sözü katalog etiketidir (`sk.arcade.up/down` → UP/DOWN · YUKARI/AŞAĞI);
/// cümle etiketi ekranda göründüğü sözle anar (KARAR 88 a · KARAR 58 b).
private func skTarafMetni(_ taraf: String) -> String {
    SKArcadeYon.ad(taraf)
}

// MARK: - ARCADE-CALL

struct SKUyanisArcadeCagrisi: View {
    let akis: SKUyanisAkisi

    var body: some View {
        // `nil` (soru yolda) bekleme satırıdır; kapalı kart yalnız cevap/düşüş
        // geldikten sonra — nedeni olmadan OFFLINE ya da "açık değil" yazılmaz (Blok 210).
        if SKArcadeServisi.ortak.acik != false {
            if let tur = akis.arcadeTur {
                SKArcadeTurKarti(akis: akis, tur: tur)
            } else {
                Text(SKUyanisMetin.t("uyanis.arcade.bekliyor"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
            }
        } else {
            SKArcadeKapaliKarti(akis: akis)
        }
    }
}

/// Uç yokken: neden + tek çıkış. Çalışmayan tur çizilmez. Neden gerçek
/// (Blok 210): 404 "açık değil" · hesap isteyen cevap hesap cümlesi · ağ OFFLINE.
private struct SKArcadeKapaliKarti: View {
    let akis: SKUyanisAkisi
    private var servis: SKArcadeServisi { SKArcadeServisi.ortak }

    var body: some View {
        VStack(spacing: normalize(12)) {
            // ⓘ YOK: `arcade.round` sayfası açık olmayan bir özelliğin vaadini okuturdu
            // (L238: hazır olmayan sayfa listelenmez; orkestra denetimi 2026-09-26).
            Text(SKUyanisMetin.t("uyanis.arcade.baslik"))
                .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            Text(servis.hesap ? SKM3KokDurumu.hesap.metin : (servis.kapali ? SKUyanisMetin.t("uyanis.arcade.kapali") : SKM3KokDurumu.offline.metin))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.center)
            // Yalnız DOĞRU olan yazılır (orkestra denetimi 11): "Terminal açık" DEĞİL
            // (SK'de Fun › Terminal "MÜHÜRLÜ"); strike VOID bittiyse gold vaat edilmez.
            if let s = akis.strikeSonucu, s.sonuclandi {
                Text(SKUyanisMetin.t(s.gold > 0 ? "uyanis.arcade.kapali.alt" : "uyanis.arcade.kapali.alt.goldsuz"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
            }
            #if DEBUG
            // Probe notu (yalnız `-skBeat`): M0'ın "This beat needs live market data" satırı.
            if let not = akis.probeNotu {
                Text(verbatim: not)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
            }
            #endif
            SKTerminalTusu(akis: akis)
        }
        .padding(normalize(16))
        .frame(maxWidth: .infinity)
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}

/// "Open the terminal" — uyanışın tek çıkışı; genel `SKAksiyonTusu`nun
/// birincil biçimi (M1-D I-a). Tık sesi burada, haptik bileşende.
struct SKTerminalTusu: View {
    let akis: SKUyanisAkisi

    var body: some View {
        SKAksiyonTusu(etiket: SKUyanisMetin.t("uyanis.arcade.terminal"), bicim: .birincil) {
            SKSesCalar.ortak.cal(.click)
            akis.terminaliAc()
        }
    }
}

private struct SKArcadeTurKarti: View {
    let akis: SKUyanisAkisi
    let tur: SKArcadeTurDTO

    private func miktarCipleri(girdi: Bool) -> some View {
        // #469: miktar çipi küçülmez — sığmayan alt satıra akar (`SKAkisDuzeni`; L'de tek satır, görünüm aynı).
        SKAkisDuzeni(aralik: normalize(8), satirAraligi: normalize(8)) {
            ForEach(tur.stakes, id: \.self) { m in
                let secili = akis.arcadeMiktar == m
                Button {
                    SFXManager.shared.haptic(.light)
                    akis.arcadeMiktarSec(m)
                } label: {
                    Text(verbatim: SKStrikeBicim.dolar(m, dil: AppLocale.paraDili))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .monospacedDigit()
                        .foregroundStyle(secili ? Color.rdlVurguUstu : Color.rdlVurgu)
                        .rdlTusIcBoslugu(.rozet, 8)
                        .frame(minHeight: 44)
                        .background(secili ? Color.rdlVurgu : Color.clear, in: RoundedRectangle(cornerRadius: normalize(2)))
                        .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(girdi)
                .opacity(girdi ? 0.4 : 1)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var girisYazisi: some View {
        Text(verbatim: String(format: SKUyanisMetin.t("uyanis.arcade.giris"), SKSayi.sayi(Double(tur.entryGold), hane: 0, dil: AppLocale.paraDili)))
            .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
    }

    var body: some View {
        let girdi = tur.myEntryId != nil
        let toplam = tur.pools.up + tur.pools.down
        let pay = toplam > 0 ? tur.pools.up / toplam : 0.5
        VStack(spacing: normalize(12)) {
            HStack(spacing: normalize(6)) {
                Text(SKUyanisMetin.t("uyanis.arcade.baslik"))
                    .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
                SKBilgiDugmesi(kimlik: "arcade.round")
                Spacer(minLength: 0)
                SKArcadeGeriSayim(bitis: akis.arcadeKilitAni, anahtar: "uyanis.arcade.baslar")
            }
            // Havuz çubuğu — yalnız GERÇEK girişler; kimse yoksa yarı yarıya ve $0.
            VStack(spacing: normalize(4)) {
                HStack {
                    Text(verbatim: skTarafMetni(SKArcadeTaraf.up.rawValue) + " " + SKStrikeBicim.dolar(tur.pools.up, dil: AppLocale.paraDili))
                        .foregroundStyle(Color.rdlVeri)
                    Spacer(minLength: 0)
                    HStack(spacing: normalize(4)) {
                        Text(verbatim: String(format: SKUyanisMetin.t("uyanis.arcade.havuz"), SKStrikeBicim.dolar(toplam, dil: AppLocale.paraDili)))
                            .foregroundStyle(Color.rdlSoluk)
                        SKBilgiDugmesi(kimlik: "arcade.pool")
                    }
                    Spacer(minLength: 0)
                    Text(verbatim: skTarafMetni(SKArcadeTaraf.down.rawValue) + " " + SKStrikeBicim.dolar(tur.pools.down, dil: AppLocale.paraDili))
                        .foregroundStyle(Color.rdlZarar)
                }
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .skTekSatir()
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.rdlZarar)
                        Capsule().fill(Color.rdlVeri).frame(width: g.size.width * pay)
                    }
                }
                .frame(height: normalize(8))
                .animation(RDLMotion.honest(RDLMotion.reveal), value: pay)
            }
            HStack(spacing: normalize(12)) {
                SKArcadeTarafTusu(taraf: .up, kat: kat(.up), secili: tur.myEntryId != nil && akis.arcadeGiris?.side == "up",
                                  acik: !girdi && tur.live) { akis.arcadeSec($0) }
                SKArcadeTarafTusu(taraf: .down, kat: kat(.down), secili: tur.myEntryId != nil && akis.arcadeGiris?.side == "down",
                                  acik: !girdi && tur.live) { akis.arcadeSec($0) }
            }
            // Genişlik kuralı (sk-tus-etiket): tutar çipi SIKIŞMAZ — "$100" "$10…"a
            // kırpılıyordu. Satır sığmazsa giriş yazısı alt satıra iner.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: normalize(8)) {
                    miktarCipleri(girdi: girdi)
                    Spacer(minLength: 0)
                    girisYazisi
                }
                VStack(alignment: .leading, spacing: normalize(8)) {
                    miktarCipleri(girdi: girdi)
                    girisYazisi
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Durum satırı: içindesin · bir taraf seç · neden olmadı · fiyat yok.
            Text(verbatim: durumSatiri(girdi: girdi))
                .rdlYazi(.satirMetni)
                .foregroundStyle(akis.arcadeNotu != nil ? Color.rdlZarar : (girdi ? Color.rdlVeri : Color.rdlSoluk))
                .multilineTextAlignment(.center)
                .frame(minHeight: normalize(20))
        }
        .padding(normalize(16))
        .frame(maxWidth: .infinity)
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    /// Seçili miktarla o tarafa girilse ödeme katı (prototip `payoutMultiple(withStake…)`);
    /// girildiyse sunucunun havuzuyla. Saf çekirdek kuralı (`SKArcade`).
    private func kat(_ t: SKArcadeTaraf) -> Double {
        let havuz = SKArcadeHavuzu(up: tur.pools.up, down: tur.pools.down)
        let h = tur.myEntryId != nil ? havuz : SKArcade.katilimla(havuz, taraf: t, miktar: akis.arcadeMiktar)
        return SKArcade.odemeKati(h, taraf: t)
    }

    private func durumSatiri(girdi: Bool) -> String {
        if let not = akis.arcadeNotu { return not.metin }
        if let bilgi = akis.arcadeBilgi { return bilgi }
        if girdi, let g = akis.arcadeGiris {
            return String(format: SKUyanisMetin.t("uyanis.arcade.icindesin"), skTarafMetni(g.side), SKStrikeBicim.dolar(g.stake, dil: AppLocale.paraDili))
        }
        if !tur.live { return SKUyanisMetin.t("uyanis.strike.bekler") }
        return SKUyanisMetin.t("uyanis.arcade.sec")
    }
}

/// Geri sayım "starts in 0:12" / "closes in 0:41" — saniye kadansı.
private struct SKArcadeGeriSayim: View {
    let bitis: Date?
    let anahtar: String

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.1)) { baglam in
            let kalan = Int(((bitis?.timeIntervalSince(baglam.date) ?? 0) * 1000).rounded())
            Text(verbatim: String(format: SKUyanisMetin.t(anahtar), SKArcadeBicim.saat(kalan)))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
        }
    }
}

/// UP/DOWN — genel `SKAksiyonTusu` (M1-D I-a, not §9 D7); kat alt yazıda.
private struct SKArcadeTarafTusu: View {
    let taraf: SKArcadeTaraf
    let kat: Double
    let secili: Bool
    let acik: Bool
    let sec: (SKArcadeTaraf) -> Void

    var body: some View {
        SKAksiyonTusu(
            etiket: skTarafMetni(taraf.rawValue),
            ikon: .yanda(taraf == .up ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill"),
            // KARAR 62 c: katın `x`i sayıyla gelir; dizenin eski önde `×`i süzülür
            // (I-K6-7 dizeyi `%@` yapınca süzgeç boşa düşer).
            altYazi: String(format: SKUyanisMetin.t("uyanis.arcade.kat").replacingOccurrences(of: "×", with: ""),
                            SKArcadeBicim.kat(kat, dil: AppLocale.paraDili)),
            renk: skTarafRengi(taraf.rawValue),
            bicim: .tus(golge: 6),
            boy: .esnek(asgariYukseklik: 72),
            acik: acik,
            secili: secili
        ) { sec(taraf) }
    }
}

// MARK: - ARCADE-LOCKED

struct SKUyanisArcadeKilitli: View {
    let akis: SKUyanisAkisi

    var body: some View {
        if let g = akis.arcadeGiris {
            let kilit = g.lockPrice
            let simdi = g.live ? g.price : nil
            let kazanan: String? = {
                guard let kilit, let simdi, simdi != kilit else { return nil }
                return simdi > kilit ? SKArcadeTaraf.up.rawValue : SKArcadeTaraf.down.rawValue
            }()
            VStack(spacing: normalize(12)) {
                HStack(spacing: normalize(6)) {
                    Text(SKUyanisMetin.t("uyanis.arcade.kilitli"))
                        .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
                    SKBilgiDugmesi(kimlik: "arcade.round")
                    Spacer(minLength: 0)
                    SKArcadeGeriSayim(bitis: akis.arcadeKapanisAni, anahtar: "uyanis.arcade.kapanir")
                }
                HStack(alignment: .top) {
                    sutun("uyanis.arcade.kilit", kilit.map { SKUyanisFiyat.metin($0, dil: AppLocale.paraDili) } ?? SKUyanisMetin.t("uyanis.arcade.kilitleniyor"), .rdlMetin, .leading)
                    sutun("uyanis.arcade.simdi", simdi.map { SKUyanisFiyat.metin($0, dil: AppLocale.paraDili) } ?? SKUyanisMetin.t("uyanis.rozet.cevrimdisi"), skTarafRengi(kazanan), .center)
                    sutun("uyanis.arcade.sen", skTarafMetni(g.side) + " " + SKStrikeBicim.dolar(g.stake, dil: AppLocale.paraDili)
                          + (g.multiple.map { " " + SKArcadeBicim.kat($0, dil: AppLocale.paraDili) } ?? ""), .rdlMetin, .trailing)
                }
                SKKivilcimCizgisi(noktalar: akis.arcadeFiyatIzi, taban: kilit)
                    .frame(height: normalize(72))
                Text(verbatim: SKUyanisMetin.t(kazanan == nil ? "uyanis.arcade.duz" : (kazanan == g.side ? "uyanis.arcade.kazaniyor" : "uyanis.arcade.kaybediyor")))
                    .rdlYazi(.satirMetni).fontWeight(.bold).skTekSatir()
                    .foregroundStyle(kazanan == nil ? Color.rdlSoluk : (kazanan == g.side ? Color.rdlVeri : Color.rdlZarar))
                if let gun = g.streakDays {
                    HStack(spacing: normalize(6)) {
                        Image(systemName: "flame.fill").font(.caption).foregroundStyle(Color.rdlVurgu).accessibilityHidden(true)
                        Text(verbatim: String(format: SKUyanisMetin.t("uyanis.arcade.seri"), "\(gun)"))
                            .rdlYazi(.satirMetni).foregroundStyle(Color.rdlVurgu)
                        SKBilgiDugmesi(kimlik: "bar.streak")
                    }
                    .skTekSatir()
                }
            }
            .padding(normalize(16))
            .frame(maxWidth: .infinity)
            .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
            .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlVurgu, lineWidth: 1))
        }
    }

    private func sutun(_ anahtar: String, _ deger: String, _ renk: Color, _ hiza: HorizontalAlignment) -> some View {
        VStack(alignment: hiza, spacing: normalize(2)) {
            Text(SKUyanisMetin.t(anahtar)).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            Text(verbatim: deger).rdlYazi(.satirMetni).monospacedDigit().skTekSatir().foregroundStyle(renk)
        }
        .frame(maxWidth: .infinity, alignment: hiza == .leading ? .leading : (hiza == .center ? .center : .trailing))
    }
}

/// Prototip `Sparkline`: canlı fiyat izi, kilit fiyatı kesikli taban çizgisi.
struct SKKivilcimCizgisi: View {
    let noktalar: [Double]
    let taban: Double?

    var body: some View {
        Canvas { ctx, boyut in
            var hepsi = noktalar
            if let taban { hepsi.append(taban) }
            guard let en = hepsi.min(), let ust = hepsi.max() else { return }
            let aralik = max(ust - en, 1e-9)
            func y(_ v: Double) -> CGFloat { boyut.height - CGFloat((v - en) / aralik) * (boyut.height - 4) - 2 }
            if let taban {
                var t = Path(); t.move(to: CGPoint(x: 0, y: y(taban))); t.addLine(to: CGPoint(x: boyut.width, y: y(taban)))
                ctx.stroke(t, with: .color(Color.rdlSoluk.opacity(0.6)), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            guard noktalar.count > 1 else { return }
            var p = Path()
            for (i, v) in noktalar.enumerated() {
                let x = CGFloat(i) / CGFloat(noktalar.count - 1) * boyut.width
                i == 0 ? p.move(to: CGPoint(x: x, y: y(v))) : p.addLine(to: CGPoint(x: x, y: y(v)))
            }
            let son = noktalar.last!, renk: Color = taban.map { son > $0 ? .rdlVeri : (son < $0 ? .rdlZarar : .rdlVurgu) } ?? .rdlVurgu
            ctx.stroke(p, with: .color(renk), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

// MARK: - ARCADE-RESULT

struct SKUyanisArcadeSonucu: View {
    let akis: SKUyanisAkisi
    @State private var girdi = false

    var body: some View {
        if let g = akis.arcadeGiris {
            let kazandi = g.outcome == "win"
            let kaybetti = g.outcome == "loss"
            let cerceve: Color = g.status == "VOID" ? .rdlCizgi : (kazandi ? .rdlVeri : (kaybetti ? .rdlZarar : .rdlVurgu))
            VStack(spacing: normalize(8)) {
                Text(SKUyanisMetin.t("uyanis.arcade.sonuc"))
                    .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
                if kazandi, g.jackpot == true {
                    Text(SKUyanisMetin.t("uyanis.arcade.ikramiye"))
                        .rdlYazi(.tus).skTekSatir().foregroundStyle(Color.rdlVurgu)
                }
                if let kar = g.profit {
                    Text(verbatim: SKStrikeBicim.isaretliDolar(kar, dil: AppLocale.paraDili))
                        .rdlYazi(.sonucDegeri).monospacedDigit().skTekSatir()
                        .foregroundStyle(kazandi ? Color.rdlVeri : (kaybetti ? Color.rdlZarar : Color.rdlVurgu))
                        .contentTransition(.numericText())
                }
                Text(verbatim: aciklama(g))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).multilineTextAlignment(.center)
                if let k = g.lockPrice, let c = g.closePrice {
                    Text(verbatim: String(format: SKUyanisMetin.t("uyanis.arcade.kilitten"), SKUyanisFiyat.metin(k, dil: AppLocale.paraDili), SKUyanisFiyat.metin(c, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni).monospacedDigit().skTekSatir().foregroundStyle(Color.rdlSoluk)
                }
                HStack(spacing: normalize(12)) {
                    SKTerminalTusu(akis: akis)
                    Button {
                        SFXManager.shared.haptic(.light)
                        akis.sonrakiTur()
                    } label: {
                        Text(SKUyanisMetin.t("uyanis.arcade.sonraki"))
                            .rdlYazi(.dugme).skTekSatir().foregroundStyle(Color.rdlVurgu)
                            .rdlTusIcBoslugu(.dugme, 12)
                            .frame(minHeight: 44)
                            .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlCizgi, lineWidth: 1).padding(.vertical, normalize(8)))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(normalize(16))
            .frame(maxWidth: .infinity)
            .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
            .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(cerceve, lineWidth: 2))
            .scaleEffect(girdi ? 1 : 1.25)
            .opacity(girdi ? 1 : 0)
            .onAppear { withAnimation(RDLMotion.honest(RDLMotion.panel)) { girdi = true } }
        }
    }

    private func aciklama(_ g: SKArcadeDurumDTO) -> String {
        if g.status == "VOID" { return SKUyanisMetin.t("uyanis.arcade.void") }
        if g.outcome == "refund" { return SKUyanisMetin.t("uyanis.arcade.iade") }
        guard let w = g.winningSide else { return "" }
        let yon = skTarafMetni(w)
        // Tek kaynak: Server i18n `arcade:gitti` aynası (KARAR 88 a).
        let sablon = g.outcome == "win" && g.jackpot == true
            ? AppLocale.t("sk.arcade.gitti.kucuk", value: "Price went %@ · the smaller side won.")
            : AppLocale.t("sk.arcade.gitti", value: "Price went %@.")
        return String(format: sablon, yon)
    }
}

// MARK: - ESC tuşundaki alev ("Day N")

/// Prototip `FlameOnKey`: ESC tuşunun üstünde alev + "Day N" (klavye çerçevesinden konumlanır).
struct SKArcadeAlev: View {
    let gun: Int
    let klavye: CGRect
    @State private var girdi = false

    var body: some View {
        if klavye.width > 0, let t = SKKlavyeDuzeni.tusIndeksi["Escape"] {
            let olcek = klavye.width / SKKlavyeDuzeni.genislik
            let merkez = CGPoint(x: klavye.minX + CGFloat(t.merkezX) * olcek,
                                 y: klavye.minY + CGFloat(t.merkezY) * olcek - CGFloat(t.yukseklik) * olcek * 0.9)
            VStack(spacing: 0) {
                Image(systemName: "flame.fill")
                    .font(.title3)
                    .foregroundStyle(Color.rdlVurgu)
                    .accessibilityHidden(true)
                Text(verbatim: String(format: SKUyanisMetin.t("uyanis.arcade.gun"), "\(gun)"))
                    .rdlYazi(.rozet).skSatirSarar(dogalEn: true).foregroundStyle(Color.rdlVurgu)
                    .shadow(color: Color.rdlVurgu.opacity(0.6), radius: normalize(4))
            }
            .position(merkez)
            .scaleEffect(girdi ? 1 : 0.01)
            .opacity(girdi ? 1 : 0)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .onAppear { withAnimation(RDLMotion.honest(RDLMotion.panel)) { girdi = true } }
        }
    }
}
