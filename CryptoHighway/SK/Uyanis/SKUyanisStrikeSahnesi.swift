//
//  SKUyanisStrikeSahnesi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C4d)
//
//  STRIKE-LIVE · STRIKE-RESULT · LEADERBOARD
//  =========================================
//
//  Kaynak: `StrikeStage.tsx` › `StrikeLive` + `ResultCard` ·
//  `LeaderboardSlide.tsx`. M0 eşi: `ch-sk-m0.html` `strikeStage()` ·
//  `resultCard()` · `leaderboardSlide()`.
//
//  ═══ PROTOTİPTEN BİLEREK SAPAN (sunucu sözleşmesi, KARAR 3 + 10) ════════
//  · "Costs are on us" YOK: ücret affı kalktı (Server `strike.rules.ts`).
//    Canlı kartta gerçek ücret satırı (%0,1 her dolumda + açılışta ödenen),
//    sonuç kartında KARAR 10 dökümü: piyasanın verdiği → maliyet → net +
//    BTC'nin gerçek hareketi + başa baş hareketi.
//  · Alan "this minute" değil sunucunun penceresi ("last 24 h",
//    `windowHours`); kimse yoksa dürüst boş satır. Tabloda kademe sütunu
//    yok (sunucu taşımıyor); uydurma sohbet satırı YOK (sunucu kaldırdı).
//  · "N players live" = `field.playersLive` (WS çevrimiçi kümesi); `nil`
//    ise satır hiç çizilmez — sayı uydurulmaz.
//  · Kart sayısı `sonucDegeri` rolü (30, M0 `text-3xl`); iki kartta aynı.
//  ⓘ `strike.costs` ücret satırına ve sonuç dökümünün maliyet satırına
//    BAĞLI (M1-C5a, 2026-09-26): katalog metni Server'da koda uyduruldu
//    (`sk` 9d55513e, "Real costs", %0,1 her dolumda) ve iOS'a aynalandı;
//    canlı değerler (oran · açılışta ödenen) sayfanın LIVE VALUES bölümüne gider.
//

import SwiftUI

// Biçim (`SKStrikeBicim`) kendi dosyasında: arayüzsüz, `swiftc` ile sınanır
// (`tools/numbers/sk_strike_bicim_guard.py` yuvarlama tablosu).

/// Kazanç/zarar/düz rengi — prototipte sonuç ve PnL aynı üçlüyü okur.
/// ⓘ `strike.costs` sayfasının LIVE VALUES satırları — sayı yalnız sunucudan.
enum SKStrikeMaliyetBilgisi {
    static func canli(acilis a: SKStrikeAcilisiDTO) -> [SKCanliDeger] {
        [SKCanliDeger(etiket: SKUyanisMetin.t("uyanis.strike.ucret.oran"), deger: SKStrikeBicim.bps(a.feeBps, dil: AppLocale.paraDili)),
         SKCanliDeger(etiket: SKUyanisMetin.t("uyanis.strike.ucret.acilis"), deger: SKStrikeBicim.dolar(a.openFee, dil: AppLocale.paraDili))]
    }

    static func canli(maliyet c: SKStrikeMaliyetDTO) -> [SKCanliDeger] {
        [SKCanliDeger(etiket: SKUyanisMetin.t("uyanis.sonuc.maliyet"), deger: SKStrikeBicim.dolar(c.total, dil: AppLocale.paraDili))]
    }
}

/// Kazanç/zarar/düz rengi — YUVARLANMIŞ değerden (metinle aynı basamak):
/// "$0.00" yazan bir değer ham −0,004 diye kırmızı çizilmez (orkestra
/// denetimi 7). Yuvarlanmış sıfır = nötr (ana metin rengi).
private func skPnlRengi(_ n: Double?, basamak: Int = 2) -> Color {
    guard let n else { return .rdlSoluk }
    let y = SKStrikeBicim.yuvarla(n, basamak: basamak)
    return y > 0 ? .rdlVeri : (y < 0 ? .rdlZarar : .rdlMetin)
}

// MARK: - STRIKE-LIVE
//
// ⚠ Her `Text` rengini AÇIKÇA taşır (ya kendisi ya kabı). Ölçüldü (C4e,
//   canlı kare): renksiz metin sistemin varsayılanına düştü ve koyu zeminde
//   KOYU çizildi — canlı yüzde ve tablodaki "Sen" okunmuyordu.

struct SKUyanisStrikeCanli: View {
    let akis: SKUyanisAkisi

    var body: some View {
        VStack(spacing: normalize(12)) {
            HStack(spacing: normalize(8)) {
                Group {
                    if let a = akis.strikeAcilisi {
                        RDLCarpanliMetin(SKUyanisMetin.t("uyanis.strike.deneme") + " " + SKStrikeBicim.kaldirac(a.leverage, dil: AppLocale.paraDili))
                    } else {
                        RDLCarpanliMetin(SKUyanisMetin.t("uyanis.strike.deneme"))
                    }
                }
                .rdlYazi(.rozet)
                .skSatirSarar(dogalEn: true)
                .foregroundStyle(Color.rdlVurgu)
                .rdlTusIcBoslugu(.rozet, 8)
                .frame(minHeight: RDLOlcu.rozetYuksekligi)
                .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlVurgu, lineWidth: 1))
                SKBilgiDugmesi(kimlik: "strike.trial")
            }
            if let a = akis.strikeAcilisi {
                SKStrikeCanliKart(akis: akis, acilis: a)
                // M0: "Costs are on us … ⓘ strike.costs" satırı; bizde gerçek ücret + aynı ⓘ.
                HStack(spacing: normalize(6)) {
                    Text(verbatim: String(format: SKUyanisMetin.t("uyanis.strike.ucret"),
                                          SKStrikeBicim.bps(a.feeBps, dil: AppLocale.paraDili), SKStrikeBicim.dolar(a.openFee, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .multilineTextAlignment(.center)
                    SKBilgiDugmesi(kimlik: "strike.costs", canli: SKStrikeMaliyetBilgisi.canli(acilis: a))
                }
            } else {
                SKDonusumYazisi()
            }
        }
    }
}

/// "TRANSFORMING" — prototipte `animate-pulse-amber`; istem rolüyle aynı nabız.
private struct SKDonusumYazisi: View {
    var body: some View {
        // `SKUyanisIstemi` kalıbı: tavanlı kadans (`surekli_kare_guard` S1),
        // sonsuz `repeatForever` YOK; nabız saatten türetilir.
        TimelineView(.animation(minimumInterval: EffectsSettings.ambientMinInterval(
            maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 30.0
        ))) { baglam in
            // pulse-amber: 1,6 sn, ease-in-out, opaklık 0,55 ↔ 1.
            let faz = baglam.date.timeIntervalSinceReferenceDate
                .truncatingRemainder(dividingBy: 1.6) / 1.6
            let dalga = 0.5 - 0.5 * cos(2 * .pi * faz)
            Text(SKUyanisMetin.t("uyanis.strike.donusum"))
                .rdlYazi(.istem)
                .skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
                .opacity(0.55 + 0.45 * dalga)
                .padding(.vertical, normalize(24))
        }
    }
}

private struct SKStrikeCanliKart: View {
    let akis: SKUyanisAkisi
    let acilis: SKStrikeAcilisiDTO

    var body: some View {
        let long = acilis.side == SKStrikeTarafi.long.rawValue
        let c = akis.strikeCanli
        let canli = c?.live == true
        HStack(alignment: .center, spacing: normalize(12)) {
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(verbatim: (long ? "↑ " : "↓ ") + SKUyanisMetin.t(long ? "uyanis.strike.long" : "uyanis.strike.short") + " BTC")
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                Text(verbatim: SKUyanisMetin.t("uyanis.strike.giris") + " " + SKUyanisFiyat.metin(acilis.entryPrice, dil: AppLocale.paraDili))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                Text(verbatim: SKUyanisMetin.t("uyanis.strike.boyut") + " " + SKStrikeBicim.dolar(acilis.size, dil: AppLocale.paraDili))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
            }
            .skTekSatir()
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: normalize(2)) {
                Text(verbatim: canli ? SKStrikeBicim.isaretliDolar(c?.pnlNet ?? 0, dil: AppLocale.paraDili) : "—")
                    .rdlYazi(.sonucDegeri)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(canli ? skPnlRengi(c?.pnlNet) : Color.rdlSoluk)
                    .contentTransition(.numericText())
                HStack(spacing: normalize(6)) {
                    if canli, let ham = c?.pnlPct {
                        // Tutarın yuvarlanmış değerine bağlı (dil-rol K3): "$0.00" altında "-0.12%" basılmaz.
                        let p = SKSanalDolar.pnlYuzdesi(ham, tutar: c?.pnlNet ?? 0)
                        Text(verbatim: SKStrikeBicim.yuzde(p, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(skPnlRengi(p))
                    } else {
                        Text(SKUyanisMetin.t("uyanis.rozet.cevrimdisi")).rdlYazi(.rozet).skSatirSarar(dogalEn: true).foregroundStyle(Color.rdlSoluk)
                    }
                    SKBilgiDugmesi(kimlik: "strike.pnl")
                }
                .skTekSatir()
                // Kombo satırı yer tutar (prototip `h-5`): kart zıplamaz.
                RDLCarpanliMetin(akis.kombo >= 3 ? SKUyanisMetin.t("uyanis.strike.kombo") + " " + SKSayi.carpan(Double(akis.kombo), dil: AppLocale.paraDili) : " ")
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .foregroundStyle(Color.rdlVurgu)
                    .id(akis.kombo)
                    .transition(.scale(scale: 1.7).combined(with: .opacity))
                    .animation(RDLMotion.honest(RDLMotion.reveal), value: akis.kombo)
            }
            .fixedSize()

            VStack(alignment: .trailing, spacing: normalize(4)) {
                SKStrikeSaati(bitis: akis.strikeBitis, sureMs: Self.sureMs(acilis))
                Button {
                    SFXManager.shared.haptic(.light)
                    akis.strikeKapat()
                } label: {
                    // Yoldaki kapanış NEDENİYLE yazılır; ikinci basış akışta yok sayılır.
                    // Rol: sessiz düğme (`.dugme` + soluk) — connect'in "Not now"u ile
                    // AYNI rol (orkestra denetimi 11: biri etiket, biri düğmeydi).
                    Text(SKUyanisMetin.t(akis.kapaniyor ? "uyanis.strike.kapaniyor" : "uyanis.strike.kapat"))
                        .rdlYazi(.dugme)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(normalize(12))
        .background(Color.rdlKart.opacity(0.9), in: RoundedRectangle(cornerRadius: normalize(6)))
        .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlCizgi, lineWidth: 1))
        .overlay(alignment: .bottom) {
            // Kapanış olmadıysa ya da fiyat koptuysa NEDENİ kartın altında.
            if let not = akis.strikeNotu {
                Text(verbatim: not == .fiyatYok ? SKUyanisMetin.t("uyanis.strike.kapanmadi") : not.metin)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlZarar)
                    .multilineTextAlignment(.center)
                    .offset(y: normalize(28))
            } else if c != nil, !canli {
                Text(SKUyanisMetin.t("uyanis.strike.canli.yok"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .offset(y: normalize(28))
            }
        }
    }

    static func sureMs(_ a: SKStrikeAcilisiDTO) -> Double {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let o = f.date(from: a.openedAt), let e = f.date(from: a.endsAt) else { return 15_000 }
        return e.timeIntervalSince(o) * 1000
    }
}

/// Kalan süre halkası (`<Ring size={56} />`): son 5 sn zarar renginde.
private struct SKStrikeSaati: View {
    let bitis: Date?
    let sureMs: Double

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.1)) { baglam in
            let kalan = max(0, (bitis?.timeIntervalSince(baglam.date) ?? sureMs / 1000) * 1000)
            let saniye = Int((kalan / 1000).rounded(.up))
            let renk = kalan < 5_000 ? Color.rdlZarar : Color.rdlVurgu
            ZStack {
                Circle().stroke(Color.rdlVurgu.opacity(SKUyanisStrike.halkaIzOrani), lineWidth: SKUyanisStrike.halkaCizgisi)
                Circle()
                    .trim(from: 0, to: max(0, min(1, kalan / sureMs)))
                    .stroke(renk, style: StrokeStyle(lineWidth: SKUyanisStrike.halkaCizgisi, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(verbatim: "\(saniye)")
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
            }
            .padding(SKUyanisStrike.halkaCizgisi / 2)
            .frame(width: normalize(56), height: normalize(56))
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - STRIKE-RESULT

struct SKUyanisStrikeSonucKarti: View {
    let akis: SKUyanisAkisi
    let sonuc: SKStrikeSonucuDTO
    @State private var girdi = false

    var body: some View {
        let won = sonuc.won == true
        // Düz = METİNDE sıfır (yuvarlanmış); −0,005 "−$0.01" yazar ve düz değildir.
        let duz = sonuc.sonuclandi && SKStrikeBicim.yuvarla(sonuc.pnlNet ?? 0, basamak: 2) == 0
        // Kazandı ∧ alan yok (onay 29 E-1): web `result.noField`, rengi `text-amber-dim` = soluk.
        let alanYok = won && sonuc.field == nil
        let cerceve: Color = !sonuc.sonuclandi ? .rdlCizgi : (won ? .rdlVeri : (duz ? .rdlVurgu : .rdlZarar))
        let long = sonuc.side == SKStrikeTarafi.long.rawValue
        VStack(spacing: normalize(8)) {
            RDLCarpanliMetin(String(format: SKUyanisMetin.t("uyanis.sonuc.baslik"),
                                  SKUyanisMetin.t(long ? "uyanis.strike.long" : "uyanis.strike.short"),
                                  SKStrikeBicim.kaldirac(akis.strikeAcilisi?.leverage ?? 0, dil: AppLocale.paraDili)))
                .rdlYazi(.etiket)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)

            if sonuc.sonuclandi, let net = sonuc.pnlNet, let pct = sonuc.pnlPct {
                Text(verbatim: SKStrikeBicim.isaretliDolar(net, dil: AppLocale.paraDili) + " (" + SKStrikeBicim.yuzde(SKSanalDolar.pnlYuzdesi(pct, tutar: net), dil: AppLocale.paraDili) + ")")
                    .rdlYazi(.sonucDegeri)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(won ? Color.rdlVeri : (duz ? Color.rdlVurgu : Color.rdlZarar))
                HStack(spacing: normalize(6)) {
                    Text(verbatim: satir(won: won, duz: duz))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(alanYok ? Color.rdlSoluk : (won ? Color.rdlMetin : Color.rdlVurgu))
                        .multilineTextAlignment(.center)
                    SKBilgiDugmesi(kimlik: "strike.result")
                }
                SKStrikeDokumu(sonuc: sonuc)
            } else {
                Text(SKUyanisMetin.t("uyanis.sonuc.void"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlVurgu)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: normalize(12)) {
                if sonuc.gold > 0 {
                    Text(verbatim: String(format: SKUyanisMetin.t("uyanis.sonuc.gold"), formattedQuantity(sonuc.gold, dil: AppLocale.paraDili)))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(Color.rdlVurgu)
                        .rdlTusIcBoslugu(.rozet, 8)
                        .frame(minHeight: RDLOlcu.rozetYuksekligi)
                        .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlVurgu, lineWidth: 1))
                        // Uçan gold buradan kalkar (prototip `data-reward-gold`).
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { akis.goldRozetCercevesi = $0 }
                }
                if !won {
                    Button {
                        SFXManager.shared.haptic(.medium)
                        akis.rovans()
                    } label: {
                        Text(SKUyanisMetin.t(duz || !sonuc.sonuclandi ? "uyanis.sonuc.tekrar" : "uyanis.sonuc.rovans"))
                            .rdlYazi(.dugme)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlZarar)
                            .rdlTusIcBoslugu(.dugme, 12)
                            .frame(minHeight: 44)
                            .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlZarar, lineWidth: 1).padding(.vertical, normalize(8)))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(normalize(16))
        .frame(maxWidth: .infinity)
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(cerceve, lineWidth: 2))
        // Prototip: `initial={{ scale: 1.35, opacity: 0, y: -30 }}` yay.
        .scaleEffect(girdi ? 1 : 1.35)
        .opacity(girdi ? 1 : 0)
        .offset(y: girdi ? 0 : -normalize(30))
        .onAppear { withAnimation(RDLMotion.honest(RDLMotion.panel)) { girdi = true } }
    }

    private func satir(won: Bool, duz: Bool) -> String {
        if won {
            // Alan (öteki oyuncuların strike'ları) gelmediyse dürüst "sıralama henüz yok" —
            // kaybeden satırı DEĞİL (onay 29 E-1; web `StrikeStage.tsx` `result.noField`).
            // Web'in `result.ranking` dalı burada yok: iOS'ta alan sonuçla aynı cevapta gelir,
            // sonradan gelmez; "sıralanıyorsun" tutulmayan bir vaat olurdu.
            guard let f = sonuc.field else {
                return String(format: SKUyanisMetin.t("uyanis.sonuc.alan.yok"),
                              SKStrikeSaatBicimi.metin(SKStrikeSaatBicimi.pencereSaat, dil: AppLocale.paraDili))
            }
            if let p = f.percentile {
                return String(format: SKUyanisMetin.t("uyanis.sonuc.yuzdelik"), SKSayi.yuzde(Double(p), dil: AppLocale.paraDili, hane: 0...0).replacingOccurrences(of: "+", with: ""),
                              SKStrikeSaatBicimi.metin(f.windowHours, dil: AppLocale.paraDili))
            }
            return String(format: SKUyanisMetin.t("uyanis.sonuc.alan.bos"), SKStrikeSaatBicimi.metin(f.windowHours, dil: AppLocale.paraDili))
        }
        return SKUyanisMetin.t(duz ? "uyanis.sonuc.duz" : "uyanis.sonuc.sanal")
    }
}

enum SKStrikeSaatBicimi {
    /// Alan penceresi (saat) — Server `strike.rules.ts` `ALAN_PENCERE_MS` aynası
    /// (web `STRIKE_WINDOW_HOURS`). Yalnız alan GELMEDİĞİNDE okunur; alan varsa
    /// sunucunun `windowHours`u (nöbet `uyanis_sonuc_alan_guard` S4).
    static let pencereSaat: Double = 24

    /// Pencere saati: tam saatte ondalık yok, değilse bir hane — EN `24` ·
    /// `1.5` · TR `1,5` (K6 · I-K6-5, `SKSayi`).
    static func metin(_ saat: Double, dil: SKParaDili) -> String {
        SKSayi.sayi(saat, hane: 0...1, dil: dil)
    }
}

/// KARAR 10 dökümü: piyasanın verdiği → maliyet → net · BTC hareketi · başa baş.
private struct SKStrikeDokumu: View {
    let sonuc: SKStrikeSonucuDTO

    var body: some View {
        VStack(spacing: normalize(4)) {
            if let g = sonuc.gross { satir("uyanis.sonuc.brut", SKStrikeBicim.isaretliDolar(g, dil: AppLocale.paraDili), skPnlRengi(g)) }
            if let c = sonuc.costs {
                satir("uyanis.sonuc.maliyet", SKStrikeBicim.isaretliDolar(-c.total, dil: AppLocale.paraDili), .rdlZarar,
                      bilgi: "strike.costs", canli: SKStrikeMaliyetBilgisi.canli(maliyet: c))
            }
            if let n = sonuc.pnlNet { satir("uyanis.sonuc.net", SKStrikeBicim.isaretliDolar(n, dil: AppLocale.paraDili), skPnlRengi(n)) }
            if let m = sonuc.movePct { satir("uyanis.sonuc.hareket", SKStrikeBicim.yuzde(m, dil: AppLocale.paraDili, basamak: 3), .rdlMetin) }
            if let b = sonuc.breakEvenMovePct { satir("uyanis.sonuc.basabas", SKStrikeBicim.yuzde(b, dil: AppLocale.paraDili, basamak: 3).replacingOccurrences(of: "+", with: ""), .rdlMetin) }
        }
        .padding(.top, normalize(4))
    }

    private func satir(_ anahtar: String, _ deger: String, _ renk: Color,
                       bilgi: String? = nil, canli: [SKCanliDeger] = []) -> some View {
        HStack {
            Text(SKUyanisMetin.t(anahtar)).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi, canli: canli)
            }
            Spacer(minLength: normalize(8))
            Text(verbatim: deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(renk)
        }
        .skTekSatir()
    }
}

// MARK: - LEADERBOARD (kayan panel)

struct SKUyanisSiralama: View {
    let sonuc: SKStrikeSonucuDTO
    let alan: SKStrikeAlanDTO
    @State private var sira: Int
    @State private var girdi = false
    @Environment(\.skBilgiAc) private var bilgiAc
    @EnvironmentObject private var authVM: AuthViewModel

    init(sonuc: SKStrikeSonucuDTO, alan: SKStrikeAlanDTO) {
        self.sonuc = sonuc
        self.alan = alan
        _sira = State(initialValue: alan.rankAtZero)
    }

    /// Kendi satırı (KARAR 88 c, M0 `G.wallet ? handle : 'YOU'`): hesap
    /// bağlıysa oyuncunun adı, değilse YOU / SEN. Bağlılık kimlik sahnesiyle
    /// aynı yüklem (`connected || account.linked`); ad boşsa yedek söz.
    static func kendiAdi(_ durum: SKCuzdanDurumuDTO?, kullaniciAdi: String?) -> String {
        let ad = kullaniciAdi?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard let durum, durum.connected || durum.account.linked, !ad.isEmpty else {
            return SKUyanisMetin.t("uyanis.tablo.sen")
        }
        return ad
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack {
                Text(verbatim: String(format: SKUyanisMetin.t("uyanis.tablo.baslik"), SKStrikeSaatBicimi.metin(alan.windowHours, dil: AppLocale.paraDili)))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "strike.leaderboard")
            }
            // Ölçülemeyen sayı çizilmez (sunucu `null`).
            if let n = alan.playersLive {
                HStack(spacing: normalize(6)) {
                    Circle().fill(Color.rdlVeri).frame(width: normalize(6), height: normalize(6))
                    Text(verbatim: SKUyanisMetin.cogul("uyanis.tablo.canli", n))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlVeri)
                }
                .skTekSatir()
            }
            if alan.top.isEmpty {
                emptyState
            } else {
                ForEach(Array(alan.top.enumerated()), id: \.offset) { i, r in
                    HStack(spacing: normalize(8)) {
                        Text(verbatim: "#\(i + 1)").foregroundStyle(Color.rdlSoluk).frame(width: normalize(32), alignment: .leading)
                        Text(verbatim: r.handle).foregroundStyle(Color.rdlMetin).lineLimit(1).truncationMode(.tail).frame(maxWidth: .infinity, alignment: .leading)
                        Text(verbatim: SKStrikeBicim.yuzde(r.pnlPct, dil: AppLocale.paraDili)).foregroundStyle(skPnlRengi(r.pnlPct))
                    }
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                }
                Text(verbatim: "⋯").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).frame(maxWidth: .infinity)
            }
            HStack(spacing: normalize(8)) {
                HStack(spacing: normalize(4)) {
                    Text(verbatim: "#\(sira)")
                        .contentTransition(.numericText(value: Double(sira)))
                    if alan.rankAfter < alan.rankAtZero {
                        Text(verbatim: "▲").foregroundStyle(Color.rdlVeri)
                    }
                }
                .fontWeight(.bold)
                .foregroundStyle(Color.rdlVurgu)
                Text(verbatim: Self.kendiAdi(SKCuzdanServisi.ortak.durum, kullaniciAdi: authVM.user?.username))
                    .fontWeight(.bold).foregroundStyle(Color.rdlMetin)
                    .lineLimit(1).truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let p = sonuc.pnlPct {
                    Text(verbatim: SKStrikeBicim.yuzde(p, dil: AppLocale.paraDili)).foregroundStyle(skPnlRengi(p))
                }
            }
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .skTekSatir()
            .padding(.horizontal, normalize(8))
            .padding(.vertical, normalize(6))
            .background(Color.rdlVurgu.opacity(0.1), in: RoundedRectangle(cornerRadius: normalize(2)))
            .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlVurgu, lineWidth: 1))
        }
        .padding(normalize(12))
        .frame(maxWidth: normalize(340))
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, lineWidth: 1))
        // ⚠ Prototipin `shadow-2xl`i YOK: gölgeli kök konteyner ekran dışı
        //   çizim ister (`offscreen_census`); panel opak zemin + çizgiyle ayrılır.
        // Prototip: sağdan yayla kayar (`x: '115%'` → 0) — kanonun panel yayı.
        .offset(x: girdi ? 0 : normalize(400))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.panel)) { girdi = true }
            // Sıra 0% PnL'in yerinden senin yerine sayar (prototip `CountUp`
            // 1.400 ms, 500 ms sonra) — kanonun tören temposuyla (0,9 sn).
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                withAnimation(RDLMotion.honest(RDLMotion.ceremony, travel: false)) { sira = alan.rankAfter }
            }
        }
    }

    /// Dürüst boş (sunucu `strikers == 0`): kalabalık üretilmez; neden boş
    /// olduğu ve tablonun nasıl dolduğu yazılır, kapı ⓘ'ye açılır.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            HStack(spacing: normalize(6)) {
                Image(systemName: "person.2")
                    .font(.caption2)
                    .foregroundStyle(Color.rdlSoluk)
                    .accessibilityHidden(true)
                Text(SKUyanisMetin.t("uyanis.tablo.bos"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
            }
            Text(verbatim: String(format: SKUyanisMetin.t("uyanis.tablo.bos.sebep"), SKStrikeSaatBicimi.metin(alan.windowHours, dil: AppLocale.paraDili)))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
            Button {
                SFXManager.shared.haptic(.light)
                bilgiAc(SKBilgiIstegi(kimlik: "strike.leaderboard", canli: []))
            } label: {
                // Kapı bir eylemdir: düğme rolü (etiket soluk kalır — `sk_etiket_rengi_guard`).
                Text(SKUyanisMetin.t("uyanis.tablo.nasil"))
                    .rdlYazi(.dugme)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlVurgu)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
