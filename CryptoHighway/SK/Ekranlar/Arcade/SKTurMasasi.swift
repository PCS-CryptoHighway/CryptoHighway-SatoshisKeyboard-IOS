//
//  SKTurMasasi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 ARCADE tur masası (I4-A)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Seçili havuzun masası (prototip `RoundDesk`): piyasa · canlı fiyat ·
//  "next round locks in" · kıvılcım çizgisi (kendi kilit fiyatın taban) ·
//  havuz · UP/DOWN · miktar · durum satırı · son turlar. Kendi girişin varsa
//  çağrılan/koşan tur satırı; uzlaştıysa sonuç kartı (`SKArcadeSonucKarti`).
//
//  ═══ SUNUCUDA OLMAYAN ŞEY ÇİZİLMEZ ════════════════════════════════════════
//  Prototip "running round · lock $" satırını sayfanın kendi gördüğü kilit
//  fiyatından türetir (`lockSeen`) — istemci tahmini. S4-A sözleşmesinde
//  koşan turun kilit fiyatı yalnız KENDİ girişin için gelir (`entry/:id`);
//  o yüzden koşan tur satırı yalnız girişin varken çizilir. "LIVE ENTRIES"
//  akışı ucu yok ⇒ yok.
//

import SwiftUI

struct SKTurMasasi: View {
    let servis: SKArcadeSalonServisi

    /// Kartın zamana bağlı TEK çizimi son 5 saniyenin vurgusudur (çerçeve): iki an yeter — kilitten 5 sn önce
    /// ve kilit anı. Sayaç metni kendi yaprağında akar (X347); kart saniyede bir kurulmaz.
    private static func vurguAnlari(_ kilit: Date?) -> [Date] {
        kilit.map { [$0.addingTimeInterval(-5), $0] } ?? [.distantFuture]
    }

    /// X347b: vurgu anının TETİĞİ. Masa takvimsiz; iki anlık takvim yalnız arka plandaki boş yaprakta ve kimliği kilide
    /// bağlı (yeni turda anlar yeniden kurulur). Yaprak an gelince bunu artırır → masa yeniden çizilir; masanın alt
    /// görünümleri (tuşlar, çipler, sonuç şeridi) kimliğin kapsamı dışında kalır, turdan tura yeniden kurulmaz.
    @State private var vurguTiki = 0

    var body: some View {
        if let havuz = servis.seciliHavuz {
            let kilit = SKM3Istemci.an(havuz.round.lockAt)
            let _ = vurguTiki   // vurgu anı yaprağının tetiği: gövde o anda yeniden koşar
            let kalanKilit = kilit.map { $0.timeIntervalSince(Date()) } ?? .infinity
            let acik = servis.acikGiris
            let girdi = acik != nil
            let h = havuz.pools
            SKYuzeyKarti(yogun: false,
                         aksan: girdi && kalanKilit <= 5 && kalanKilit > 0 ? .rdlVurgu : .rdlCizgi) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    // Başlık satırı: piyasa · süre · ⓘ'ler · kaynak · canlı
                    HStack(spacing: normalizeWidth(6)) {
                        SKYuzeyEtiketi(metin: String(format: AppLocale.t("sk.arcade.havuz.baslik", value: "%@ · %@ MIN"),
                                                     havuz.name, SKM3Bicim.dakika(havuz.roundMs)),
                                       bilgi: "arcade.round")
                        if havuz.stock {
                            SKBilgiDugmesi(kimlik: "arcade.stocks")
                        }
                        Spacer(minLength: 0)
                        Text(verbatim: havuz.source)
                            .rdlYazi(.etiket)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                        SKCanliRozeti(durum: havuz.live ? .canli : .cevrimdisi)
                    }

                    // Fiyat + sonraki kilit
                    HStack(alignment: .lastTextBaseline, spacing: normalizeWidth(8)) {
                        Text(verbatim: SKUyanisFiyat.metin(servis.seciliFiyat, dil: AppLocale.paraDili))
                            .rdlYazi(.ekranDegeri)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(Color.rdlVurgu)
                        Spacer(minLength: 0)
                        VStack(alignment: .trailing, spacing: 0) {
                            Text(AppLocale.t("sk.arcade.kilitSonraki", value: "NEXT ROUND LOCKS IN"))
                                .rdlYazi(.etiket)
                                .skTekSatir()
                                .foregroundStyle(Color.rdlSoluk)
                            // X347: sayaç kendi yaprağında — saniyede yalnız bu metin boyanır (masa ve sayfa kurulmaz).
                            SKSayacTakvimi(.countdown(deadline: kilit)) { an in
                                Text(verbatim: SKM3Bicim.kalan(kilit, simdi: an.date))
                                    .rdlYazi(.kartBasligi)
                                    .monospacedDigit()
                                    .skTekSatir()
                                    .foregroundStyle((kilit.map { $0.timeIntervalSince(an.date) } ?? .infinity) <= 5 ? Color.rdlZarar : Color.rdlVurgu)
                                    .accessibilityLabel(SKM3Bicim.kalanSesli(kilit, simdi: an.date))   // X347: VoiceOver kısaltmasız süre
                            }
                        }
                    }

                    // Kıvılcım çizgisi — canlı fiyat izi; kendi kilit fiyatın taban.
                    // KARAR 97 (Blok 258): canlı değilken toplanmış iz donar — soluk
                    // ve işaretli kalır (Uyanış Arcade emsali, aynı söz).
                    SKKivilcimCizgisi(noktalar: servis.iz, taban: acik?.lockPrice)
                        .frame(height: normalize(64))
                        .opacity(havuz.live ? 1 : SKGrafikCanlilikKatmani.solukGorunurluk)
                        .overlay(alignment: .topLeading) {
                            if !havuz.live && !servis.iz.isEmpty {
                                Text(SKUyanisMetin.t("uyanis.rozet.cevrimdisi"))
                                    .rdlYazi(.rozet)
                                    .skSatirSarar(dogalEn: true)
                                    .foregroundStyle(Color.rdlSoluk)
                            }
                        }

                    if let acik, acik.kilitli {
                        kilitliSatir(acik)
                    }

                    // Havuz
                    VStack(spacing: normalize(4)) {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(verbatim: SKArcadeYon.ad("up") + " " + SKStrikeBicim.dolar(h.up, dil: AppLocale.paraDili))
                                .foregroundStyle(Color.rdlVeri)
                            Spacer(minLength: 0)
                            HStack(spacing: normalizeWidth(4)) {
                                Text(verbatim: String(format: AppLocale.t("sk.arcade.havuz", value: "pool %@"),
                                                      SKStrikeBicim.dolar(h.up + h.down, dil: AppLocale.paraDili)))
                                    .foregroundStyle(Color.rdlSoluk)
                                SKBilgiDugmesi(kimlik: "arcade.pool")
                                // Kaynak izi: parimutuel bölüşüm kuralı (Jupiter Predict) — `baglar.tsv`.
                                SKIzKodu("EK4RZ0KA")
                            }
                            Spacer(minLength: 0)
                            Text(verbatim: SKArcadeYon.ad("down") + " " + SKStrikeBicim.dolar(h.down, dil: AppLocale.paraDili))
                                .foregroundStyle(Color.rdlZarar)
                        }
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        SKHavuzCubugu(up: h.up, down: h.down, yukseklik: 8)
                    }

                    // UP / DOWN
                    HStack(spacing: normalizeWidth(12)) {
                        SKYanTus(etiket: SKArcadeYon.ad("up"), sembol: "arrowtriangle.up.fill", renk: .rdlVeri,
                                 kat: servis.kat(h, taraf: .up, girdi: girdi, miktar: servis.miktar),
                                 secili: acik?.side == "up", acik: !girdi && havuz.live) { servis.gir(.up) }
                        SKYanTus(etiket: SKArcadeYon.ad("down"), sembol: "arrowtriangle.down.fill", renk: .rdlZarar,
                                 kat: servis.kat(h, taraf: .down, girdi: girdi, miktar: servis.miktar),
                                 secili: acik?.side == "down", acik: !girdi && havuz.live) { servis.gir(.down) }
                    }

                    // Miktar + giriş bedeli. Genişlik kuralı (sk-tus-etiket): çipler
                    // SIKIŞMAZ ("$100" "$10…"a kırpılıyordu); sığmazsa yazı alta iner.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: normalizeWidth(8)) {
                            miktarCipleri(girdi: girdi)
                            Spacer(minLength: 0)
                            girisBedeli
                        }
                        VStack(alignment: .leading, spacing: normalize(8)) {
                            miktarCipleri(girdi: girdi)
                            girisBedeli
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Tek satır durum
                    SKYuzeyDurumu(metin: durumSatiri(havuz: havuz, acik: acik), renk: durumRengi(acik: acik))
                        .frame(maxWidth: .infinity, alignment: .center)

                    // Son turlar
                    HStack(spacing: normalizeWidth(6)) {
                        SKYuzeyEtiketi(metin: "LAST ROUNDS", dilAnahtari: "sk.arcade.sonTurlar", bilgi: "arcade.streak")
                        Spacer(minLength: 0)
                        let s = servis.sonuclar[havuz.id]
                        if let s, !s.results.isEmpty {
                            SKSonucSeridi(sonuclar: s.results.map(\.result), seri: s.streak)
                        } else {
                            SKYuzeyDurumu(metin: "EMPTY · NO ROUNDS YET", dilAnahtari: "sk.arcade.turlar.bos")
                        }
                    }
                }
            }
            .background {
                TimelineView(.explicit(Self.vurguAnlari(kilit))) { vurgu in
                    Color.clear.onChange(of: vurgu.date) { _, _ in vurguTiki &+= 1 }
                }
                .id(kilit)   // X347b: anlar kurulumda sabit — yeni turun kilidinde iki anlık takvim yeniden kurulur
            }
        }
    }

    private func miktarCipleri(girdi: Bool) -> some View {
        SKMiktarCipleri(miktarlar: servis.stakes, secili: servis.miktar, acik: !girdi) { servis.miktarSec($0) }
            .fixedSize(horizontal: true, vertical: false)
    }

    private var girisBedeli: some View {
        Text(verbatim: String(format: AppLocale.t("sk.arcade.giris", value: "entry %@ gold · no cancel"),
                              SKSayi.sayi(Double(servis.entryGold), hane: 0, dil: AppLocale.paraDili)))
            .rdlYazi(.etiket)
            .skTekSatir()
            .foregroundStyle(Color.rdlSoluk)
    }

    /// Kilitli kendi girişin: kilit · şimdi · sen · kazanıyor/kaybediyor · kapanış.
    @ViewBuilder
    private func kilitliSatir(_ g: SKArcadeGirisDurumuDTO) -> some View {
        let simdiFiyat = servis.seciliFiyat ?? (g.live ? g.price : nil)
        let kazanan: String? = {
            guard let k = g.lockPrice, let s = simdiFiyat, s != k else { return nil }
            return s > k ? SKArcadeTaraf.up.rawValue : SKArcadeTaraf.down.rawValue
        }()
        VStack(spacing: normalize(6)) {
            HStack(alignment: .top) {
                sutun("sk.arcade.kilitFiyati", "LOCK", g.lockPrice.map { SKUyanisFiyat.metin($0, dil: AppLocale.paraDili) } ?? "—", .rdlMetin, .leading)
                sutun("sk.arcade.simdi", "NOW", SKUyanisFiyat.metin(simdiFiyat, dil: AppLocale.paraDili), SKArcadeYon.renk(kazanan), .center)
                sutun("sk.arcade.sen", "YOU", SKArcadeYon.ad(g.side) + " " + SKStrikeBicim.dolar(g.stake, dil: AppLocale.paraDili)
                      + (g.multiple.map { " " + SKM3Bicim.kat($0, dil: AppLocale.paraDili) } ?? ""), .rdlMetin, .trailing)
            }
            HStack(spacing: normalizeWidth(6)) {
                SKSayacTakvimi(.countdown(deadline: SKM3Istemci.an(g.closeAt))) { an in
                    Text(verbatim: String(format: AppLocale.t("sk.arcade.kapanis", value: "closes in %@"),
                                          SKM3Bicim.kalan(SKM3Istemci.an(g.closeAt), simdi: an.date)))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                        .accessibilityLabel(String(format: AppLocale.t("sk.arcade.kapanis", value: "closes in %@"), SKM3Bicim.kalanSesli(SKM3Istemci.an(g.closeAt), simdi: an.date)))   // X347: VoiceOver kısaltmasız süre
                }
                Spacer(minLength: 0)
                Text(kazanan == nil
                     ? AppLocale.t("sk.arcade.duz", value: "Level with the lock")
                     : (kazanan == g.side
                        ? AppLocale.t("sk.arcade.kazaniyor", value: "Winning right now")
                        : AppLocale.t("sk.arcade.kaybediyor", value: "Losing right now")))
                    .rdlYazi(.satirMetni)
                    .fontWeight(.bold)
                    .skTekSatir()
                    .foregroundStyle(kazanan == nil ? Color.rdlSoluk : (kazanan == g.side ? Color.rdlVeri : Color.rdlZarar))
            }
        }
    }

    private func sutun(_ anahtar: String, _ varsayilan: String, _ deger: String, _ renk: Color,
                       _ hiza: HorizontalAlignment) -> some View {
        VStack(alignment: hiza, spacing: normalize(2)) {
            Text(AppLocale.t(anahtar, value: varsayilan)).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            Text(verbatim: deger).rdlYazi(.satirMetni).monospacedDigit().skTekSatir().foregroundStyle(renk)
        }
        .frame(maxWidth: .infinity, alignment: hiza == .leading ? .leading : (hiza == .center ? .center : .trailing))
    }

    private func durumSatiri(havuz: SKArcadeHavuzKartiDTO, acik: SKArcadeGirisDurumuDTO?) -> String {
        if let uyari = servis.uyari { return uyari.metin }
        if let acik, !acik.kilitli {
            return String(format: AppLocale.t("sk.arcade.icindesin", value: "You're in the next round: %@ %@."),
                          SKArcadeYon.ad(acik.side), SKStrikeBicim.dolar(acik.stake, dil: AppLocale.paraDili))
        }
        if acik != nil { return "" }
        if !havuz.live {
            return havuz.stock
                ? AppLocale.t("sk.arcade.borsaKapali", value: "EXCHANGE CLOSED · PRICE OFFLINE")
                : AppLocale.t("sk.arcade.fiyatYok", value: "PRICE OFFLINE · ROUNDS LOCK ON LIVE DATA ONLY")
        }
        return AppLocale.t("sk.arcade.sec", value: "Pick a side before the lock.")
    }

    private func durumRengi(acik: SKArcadeGirisDurumuDTO?) -> Color {
        if servis.uyari != nil { return .rdlZarar }
        if acik != nil { return .rdlVeri }
        return .rdlSoluk
    }
}

// MARK: - Sonuç kartı

/// Ekran açıkken uzlaşan kendi girişin (prototip: toast + jackpot örtüsü).
/// Sonuç okuma kuralı S4-A: iade + kazanan dolu = tek taraflı tur (D1);
/// iade + kazanan yok = beraberlik; VOID = fiyat ölçülemedi (gold da döner).
struct SKArcadeSonucKarti: View {
    let sonuc: SKArcadeGirisDurumuDTO
    let havuzAdi: String?
    let kapat: () -> Void
    @State private var girdi = false

    var body: some View {
        let kazandi = sonuc.outcome == "win"
        let kaybetti = sonuc.outcome == "loss"
        let cerceve: Color = sonuc.void ? .rdlCizgi : (kazandi ? .rdlVeri : (kaybetti ? .rdlZarar : .rdlVurgu))
        SKYuzeyKarti(baslik: havuzAdi.map { String(format: AppLocale.t("sk.arcade.sonuc.baslik", value: "%@ · RESULT"), $0) }
                        ?? AppLocale.t("sk.arcade.sonuc", value: "RESULT"),
                     rozet: sonuc.void ? SKRozet(metin: AppLocale.t("sk.arcade.void", value: "VOID"), renk: .rdlSoluk) : nil,
                     aksan: cerceve) {
            VStack(spacing: normalize(6)) {
                if kazandi, sonuc.jackpot == true, let kar = sonuc.profit {
                    SKJackpotPatlamasi(kar: kar)
                } else if let kar = sonuc.profit {
                    Text(verbatim: SKStrikeBicim.isaretliDolar(kar, dil: AppLocale.paraDili))
                        .rdlYazi(.sonucDegeri)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(kazandi ? Color.rdlVeri : (kaybetti ? Color.rdlZarar : Color.rdlVurgu))
                        .frame(maxWidth: .infinity)
                }
                SKYuzeyDurumu(metin: aciklama, renk: .rdlMetin)
                    .frame(maxWidth: .infinity, alignment: .center)
                if let k = sonuc.lockPrice, let c = sonuc.closePrice {
                    Text(verbatim: String(format: AppLocale.t("sk.arcade.kilitten", value: "lock %@ → close %@"),
                                          SKUyanisFiyat.metin(k, dil: AppLocale.paraDili), SKUyanisFiyat.metin(c, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(maxWidth: .infinity)
                }
                Button {
                    hapticFeedback(style: .light)
                    kapat()
                } label: {
                    Text(AppLocale.t("sk.arcade.sonuc.kapat", value: "OK"))
                        .rdlYazi(.dugme)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .padding(.horizontal, normalize(16))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .scaleEffect(girdi ? 1 : 1.15)
        .opacity(girdi ? 1 : 0)
        .onAppear { withAnimation(RDLMotion.honest(RDLMotion.panel)) { girdi = true } }
    }

    private var aciklama: String {
        if sonuc.void { return AppLocale.t("sk.arcade.void.metin", value: "Price could uyari be measured: stake and gold returned.") }
        if sonuc.tekTarafli { return AppLocale.t("sk.arcade.iade.tekTaraf", value: "No one on the other side: stake returned, entry gold kept.") }
        if sonuc.beraberlik { return AppLocale.t("sk.arcade.iade.duz", value: "Level with the lock: stake returned.") }
        guard let w = sonuc.winningSide else { return "" }
        return String(format: AppLocale.t(sonuc.outcome == "win" && sonuc.jackpot == true
                                          ? "sk.arcade.gitti.kucuk" : "sk.arcade.gitti",
                                          value: sonuc.outcome == "win" && sonuc.jackpot == true
                                          ? "Price went %@ · the smaller side won." : "Price went %@."),
                      SKArcadeYon.ad(w))
    }
}
