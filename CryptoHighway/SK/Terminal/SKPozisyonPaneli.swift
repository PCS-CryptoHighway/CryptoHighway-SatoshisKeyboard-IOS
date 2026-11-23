//
//  SKPozisyonPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · OPEN POSITIONS (M1-D I-c)
//
//  ═══ NE (M0 `after-slice1.png` · mimari notu §2 · prototip `PositionPanel.tsx`) ═
//  "OPEN POSITIONS" · ⓘ terminal.position · boş: "No open position. The
//  keyboard is cool and waiting." · her açık pozisyon bir `SKPozisyonKarti`:
//  ↑ LONG BTC · 2.0x · FUN | pnl / pnl % (veri/zarar) · entry · mark · size ·
//  liq · costs paid · borrow so far · [trailing stop at] · TP / SL / TRAIL %
//  yerinde düzenleme ("Update orders") · CLOSE.
//
//  ═══ YAPRAK KURALI (not §6) ═══════════════════════════════════════════════
//  Kart fiyatı `SKTerminalBeslemeOkuyucu`dan okur; mark 250 ms'de bir saf
//  fonksiyonla (`SKPerpsKotasyon.isaretle`, ≤ 50 µs) hesaplanır —
//  `TimelineView(.animation(minimumInterval: 0.25, paused:))`, LIVE değilken
//  DURUR (`surekli_kare_guard` S1 kapısı). Para değiştiren sayı sunucudan
//  gelir (§4.6): kartın PnL'i görüntüdür, karne sunucunun kapanışıdır.
//
//  ═══ CLOSE (§2.6 · §9 D4 · D7) ════════════════════════════════════════════
//  Basışta `POST /positions/:id/close`; cevap = karne. SK·AI "close" deyince
//  tuş KURULU (8 s, `SKTerminalDurumu.kapatKuruluAni`) — ajan basmaz, oyuncu
//  basar. 409 `POSITION_STATE_CHANGED` (gözcü önce kapattı) → aynı kayıt
//  `GET /trades`ten alınır; 409 `PRICE_OFFLINE` → pozisyon açık kalır, tek
//  satır. OFFLINE'da tuş sönük ve NEDENİ kartta yazar (`olu_tap_guard`).
//
//  ═══ KARNE (KARAR 10 · §9 D6 · D7) ════════════════════════════════════════
//  Kapanan kayıt AYNI yerde aşama değiştirir: kart → `SKKapanisKarnesi`
//  (brüt → ücret → net · başa baş · hareket · referans = imza kısa kodu ·
//  "sırada ne var") → "Down to the record ›" ile satır kartına iner. İkinci
//  ekran yok. Likidasyon: payout 0, `costs.close` görünür, net −teminat
//  (KARAR 3 dipnotu).
//
//  ═══ CH_13 SATIRI ═════════════════════════════════════════════════════════
//  Tek liste (§4.2) 1.3 döneminden kalan `CH_13` pozisyonu da getirir. O
//  satır SK formülüyle işaretlenmez: entry · size · liq sunucudan, tek satır
//  "Classic position · managed in the Classic view"; tetik ve CLOSE yok
//  (sunucu SK yolunu CH_13'e kapatır: 409 `RULES_VERSION_MISMATCH`).
//

import SwiftUI

struct SKPozisyonPaneli: View {
    let mod: SKMod
    var servis = SKTerminalServisi.ortak
    @EnvironmentObject private var userVM: UserViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.poz.baslik", value: "OPEN POSITIONS"))
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "terminal.position")
            }
            if let k = servis.sonKarne {
                SKKapanisKarnesi(kayit: k)
            }
            if servis.acikPozisyonlar.isEmpty {
                if servis.sonKarne == nil {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.poz.bos",
                                                     value: "No open position. The keyboard is cool and waiting."))
                }
            } else {
                ForEach(servis.acikPozisyonlar) { p in
                    if p.rulesVersion == "SK_1" {
                        SKPozisyonKarti(pozisyon: p, mod: mod)
                    } else {
                        SKClassicPozisyonSatiri(pozisyon: p)
                    }
                }
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        // E2E 09-28 C11: kapanış hangi yoldan gelirse gelsin (manuel · gözcü WS ·
        // 409 → kayıttan) ödeme ve gold değişti — çubuk ve klavye yuvası tek yerden tazelenir.
        .onChange(of: servis.sonKarne?.id) { _, yeni in
            guard yeni != nil else { return }
            userVM.refreshAfterAction()
        }
    }
}

// MARK: - Pozisyon kartı (yaprak)

struct SKPozisyonKarti: View {
    let pozisyon: SKPozisyonDTO
    let mod: SKMod
    var servis = SKTerminalServisi.ortak
    var durum = SKTerminalDurumu.ortak

    @EnvironmentObject private var userVM: UserViewModel
    @State private var tpMetni = ""
    @State private var slMetni = ""
    @State private var trailMetni = ""
    @State private var mesgul = false
    @State private var satir: SKTerminalHatasi?
    /// Yerel trailing çapası (yalnız GÖRÜNTÜ; sunucununki bağlayıcı, ≤ 1 yazma/s).
    @State private var yerelCapa: Double?
    /// Likidasyona yaklaşma uyarısı pozisyon başına BİR kez (§9 D5).
    @State private var uyarildi = false
    @State private var tusMerkezi: CGPoint = .zero

    /// SK·AI'ın kurduğu CLOSE tuşu bu kadar süre kurulu kalır (prototip `armedClose` 8 s).
    static let kuruluSuresiMs = 8_000

    private var cekirdek: SKAcikPozisyon { Self.cekirdek(pozisyon, capa: yerelCapa) }

    /// Kartın çekirdek pozisyonu (`yerelCapa` = yerel trailing önizleme çapası). #490 ölçüm kökü de aynı yoldan kurar.
    static func cekirdek(_ pozisyon: SKPozisyonDTO, capa yerelCapa: Double?) -> SKAcikPozisyon {
        SKAcikPozisyon(
            yon: SKYon(rawValue: pozisyon.side) ?? .long, marj: pozisyon.marginUsd,
            buyukluk: pozisyon.sizeUsd, miktar: pozisyon.qty, girisFiyati: pozisyon.entryPrice,
            teminat: pozisyon.collateralUsd,
            acilisMs: (SKZamanYazisi.tarih(pozisyon.openedAt)?.timeIntervalSince1970 ?? 0) * 1000,
            kapanisUcretiBps: pozisyon.feeSnapshot.closeFeeBps,
            odunçYuzdeSaatlik: pozisyon.feeSnapshot.borrowPctPerHour,
            kaymaBps: pozisyon.feeSnapshot.slippageBps,
            tp: pozisyon.tp, sl: pozisyon.sl, trailPct: pozisyon.trailPct,
            trailCapasi: max(yerelCapa ?? 0, pozisyon.trailAnchor ?? pozisyon.entryPrice))
    }

    private var long: Bool { pozisyon.side == "long" }
    /// FUN / RANKED rozeti — `yazi_rolu` R5: yerele SABİT büyütme (ASCII mod adı; Türkçe i→I tuzağı yok).
    private var modAdi: String { SKModRozeti.ad(pozisyon.mode) }

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: pozisyon.marketId) { d, tik, _ in
            TimelineView(.animation(minimumInterval: 0.25, paused: d != .canli)) { baglam in
                let fiyat = d == .canli ? tik?.price : nil
                let isaret = fiyat.map {
                    SKPerpsKotasyon.isaretle(cekirdek, fiyat: $0, simdiMs: baglam.date.timeIntervalSince1970 * 1000)
                }
                let kurulu = durum.kapatKuruluAni.map {
                    baglam.date.timeIntervalSince($0) * 1000 < Double(Self.kuruluSuresiMs)
                } ?? false
                govde(d, isaret: isaret, kurulu: kurulu)
                    .onChange(of: fiyat) { _, f in
                        guard let f, pozisyon.trailPct != nil else { return }
                        // Prototip ratchet'i: yalnız yerel önizleme, sunucu yazmaz.
                        yerelCapa = SKPerpsKotasyon.sonrakiTrailCapasi(cekirdek, fiyat: f)
                    }
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .onAppear { alanlariDoldur() }
        .onChange(of: pozisyon) { _, _ in alanlariDoldur() }
    }

    private func alanlariDoldur() {
        tpMetni = pozisyon.tp.map(Self.sayiMetni) ?? ""
        slMetni = pozisyon.sl.map(Self.sayiMetni) ?? ""
        trailMetni = pozisyon.trailPct.map(Self.sayiMetni) ?? ""
    }

    private static func sayiMetni(_ d: Double) -> String {
        SKTerminalDurumu.girdiMetni(d, dil: AppLocale.paraDili)
    }

    @ViewBuilder
    private func govde(_ d: SKBeslemeDurumu, isaret: SKPozisyonIsareti?, kurulu: Bool) -> some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            baslik(isaret)
            satirlar(isaret)
            if let m = isaret, !uyarildi,
               let oran = SKPerpsKotasyon.likidasyonaKalanOran(girisFiyati: pozisyon.entryPrice, isaret: m.fiyat,
                                                              likidasyon: pozisyon.liqPrice),
               oran < 0.25 {
                // §9 D5: amber, tek satır, akışı bölmez; likidasyonun kendisi kırmızı ve karnedir.
                // Likidasyon fiyatı TEK KAYNAK sunucu (`PositionDTO.liqPrice`, TF 2009 K2).
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.poz.likYakin",
                                                 SKSayi.fark(abs(m.fiyat - pozisyon.liqPrice), referans: m.fiyat, dil: AppLocale.paraDili)),
                              renk: .rdlAmber)
                    .monospacedDigit()
                    .onAppear { uyarildi = true }
            }
            tetikler
            eylemler(d, kurulu: kurulu)
            if let satir {
                SKYuzeyDurumu(metin: AppLocale.t(satir.metinAnahtari), renk: .rdlAmber)
            } else if d != .canli {
                // OFFLINE'da CLOSE sönük — NEDENİ burada (§4.5: pozisyon donuk, fiyat uydurulmaz).
                // KARAR 169 (#136): akış canlı, sembol sessizse söz «son işlem» — OFFLINE yalnız gerçek kopmada.
                SKYuzeyDurumu(metin: SKTerminalTazelik.kilitSonIslem(durumSonIslem: d == .sonIslem, veriTamam: true)
                              ? AppLocale.t("sk.terminal.poz.sonIslem", value: "Last trade · CLOSE waits for a fresh price")
                              : AppLocale.t("sk.terminal.poz.cevrimdisi",
                                            value: "Feed offline · position frozen until prices return"))
            }
        }
    }

    // ── Başlık: taraf · piyasa · kaldıraç · mod | pnl ─────────────────────

    /// #483 (TF 2017 son tarama 13, EN AX1 kayıt satırları kesik): kayıt ailesinin başlığı (açık kart · karne · satır kartı)
    /// tek düzen `SKDefterIkiYan` — sol grup (taraf · piyasa · kaldıraç · mod, klavye) ve sağ grup (PnL, yüzde) yan yana
    /// sığmazsa sağ grup altta sağa dayalı; yazı okuma birimleriyle sözcük arasından sarar. Kesme / küçültme yok.
    static func taraf(_ long: Bool, _ marketId: String, _ kaldirac: Double, mod: String? = nil) -> String {
        ([SKOkumaBirimi.bir((long ? "↑ " : "↓ ") + AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short")) + " " + marketId,
          SKOkumaBirimi.bir("· " + SKKlavyeMerdiveni.kaldiracYazisi(kaldirac, dil: AppLocale.paraDili))]
         + (mod.map { [SKOkumaBirimi.bir("· " + $0)] } ?? [])).joined(separator: " ")
    }

    private func baslik(_ m: SKPozisyonIsareti?) -> some View {
        SKDefterIkiYan(sol: { sarar in
            VStack(alignment: .leading, spacing: normalize(4)) {
                Text(verbatim: Self.taraf(long, pozisyon.marketId, pozisyon.leverage, mod: modAdi))
                    .rdlYazi(.satirMetni).bold()
                    .monospacedDigit()
                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                    .skSatirSarar(dogalEn: !sarar)
                // Klavye adı SUNUCUNUN özetinden (`PositionDTO.keyboard`, prototip
                // `PositionPanel` `displayName(keyboard)`). Tur 14: önce kaldıraçtan
                // `arti: 0` ile türetiliyordu → Paragon +30 "+0" okunurdu. Yoksa ad yok.
                if let kb = pozisyon.keyboard {
                    Text(verbatim: kb.name)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .skSatirSarar(dogalEn: !sarar)
                }
            }
        }, sag: { sarar in
            VStack(alignment: .trailing, spacing: normalize(4)) {
                SKYuzeyDegeri(metin: m.map { SKSanalDolar.pnl($0.pnlNet, dil: AppLocale.paraDili) } ?? "—",
                              renk: m.map { skParaYonRengi($0.pnlNet) } ?? .rdlSoluk)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text(verbatim: m.map { SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi($0.pnlPct, tutar: $0.pnlNet), dil: AppLocale.paraDili) } ?? "")
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(m.map { skYuzdeYonRengi(SKSanalDolar.pnlYuzdesi($0.pnlPct, tutar: $0.pnlNet)) } ?? Color.rdlSoluk)
                    .skSatirSarar(dogalEn: true)
            }
        })
    }

    // ── dl: entry · mark · size · liq · costs paid · borrow · trailing ────

    private func satirlar(_ m: SKPozisyonIsareti?) -> some View {
        SKKotasyonCiftleri(siralar: Self.dlSiralari(pozisyon, isaret: m, trailFiyati: SKPerpsKotasyon.trailDurusFiyati(cekirdek)))
    }

    /// #490 (TF 2017 son tarama 14, AX1 «Likida… ⓘ» · «Ödenen… ⓘ» · «Borçla… ⓘ», giriş değeri küçük): dl çiftleri tek
    /// bileşen `SKKotasyonCiftleri` — yan yana sığmazsa altı hücre (ve trailing) alt alta; kesme / küçültme yok.
    static func dlSiralari(_ pozisyon: SKPozisyonDTO, isaret m: SKPozisyonIsareti?, trailFiyati: Double?) -> [[SKKotasyonCiftleri.Hucre]] {
        let p = { (v: Double?) -> String in v.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—" }
        let odenen = pozisyon.costsSoFar.open + pozisyon.costsSoFar.impact + pozisyon.costsSoFar.slipEntry
        var s: [[SKKotasyonCiftleri.Hucre]] = [
            [.init(etiket: AppLocale.t("sk.terminal.poz.entry", value: "Entry"), deger: p(pozisyon.entryPrice)),
             .init(etiket: AppLocale.t("sk.terminal.poz.mark", value: "Mark"), deger: p(m?.fiyat))],
            [.init(etiket: AppLocale.t("sk.terminal.poz.size", value: "Size"), deger: SKSanalDolar.metin(pozisyon.sizeUsd, dil: AppLocale.paraDili)),
             // TF 2009 K2: tek kaynak sunucu — form (`SKKotasyonDTO.liqPrice`) ile
             // aynı kaynak sınıfı ve aynı biçimleyici (`SKSanalDolar.fiyat`).
             .init(etiket: AppLocale.t("sk.terminal.poz.liq", value: "Liquidation"), deger: p(pozisyon.liqPrice),
                   bilgi: "terminal.liquidation", renk: .rdlZarar)],
            [.init(etiket: AppLocale.t("sk.terminal.poz.odenen", value: "Costs paid"),
                   deger: SKSanalDolar.metin(odenen, dil: AppLocale.paraDili), bilgi: "terminal.costs"),
             .init(etiket: AppLocale.t("sk.terminal.poz.odunc", value: "Borrow so far"),
                   deger: m.map { SKSanalDolar.metin($0.odunc, dil: AppLocale.paraDili) } ?? "—", bilgi: "terminal.costs")],
        ]
        if pozisyon.trailPct != nil {
            s.append([.init(etiket: AppLocale.t("sk.terminal.poz.trail", value: "Trailing stop at"),
                            deger: p(trailFiyati), bilgi: "terminal.orders")])
        }
        return s
    }

    // ── TP · SL · TRAIL % düzenleme ───────────────────────────────────────

    private var tetikler: some View {
        HStack(alignment: .top, spacing: normalize(6)) {
            VStack(alignment: .leading, spacing: normalize(4)) {
                SKYuzeyEtiketi(metin: "TP")
                SKGirdiAlani(metin: $tpMetni, yerTutucu: AppLocale.t("sk.terminal.fiyat"))
            }
            VStack(alignment: .leading, spacing: normalize(4)) {
                SKYuzeyEtiketi(metin: "SL")
                SKGirdiAlani(metin: $slMetni, yerTutucu: AppLocale.t("sk.terminal.fiyat"))
            }
            VStack(alignment: .leading, spacing: normalize(4)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.poz.trailPct", value: "TRAIL %"))
                SKGirdiAlani(metin: $trailMetni, yerTutucu: "%")
            }
        }
    }

    /// E2E 09-28 C8: TR "EMİRLERİ GÜNCELLE" + KAPAT bir satıra sığmayınca KAPAT sağ
    /// kenardan taşıyor, iki ⓘ ortada başıboş kalıyordu. Her ⓘ kendi tuşunun
    /// yanında (ⓘ ait olduğu öğenin yerinde kalır, §0.3); sığmazsa iki satır.
    private func eylemler(_ d: SKBeslemeDurumu, kurulu: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: normalize(8)) {
                guncelleTusu
                Spacer(minLength: normalize(8))
                kapatTusu(d, kurulu: kurulu)
            }
            VStack(alignment: .leading, spacing: normalize(8)) {
                guncelleTusu
                kapatTusu(d, kurulu: kurulu)
            }
        }
    }

    private var guncelleTusu: some View {
        HStack(spacing: normalize(4)) {
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.poz.guncelle", value: "UPDATE ORDERS"),
                          bicim: .birincil, boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {
                tetikleriUygula()
            }
            .fixedSize(horizontal: true, vertical: false)
            SKBilgiDugmesi(kimlik: "terminal.orders")
        }
    }

    private func kapatTusu(_ d: SKBeslemeDurumu, kurulu: Bool) -> some View {
        HStack(spacing: normalize(4)) {
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.poz.kapat", value: "CLOSE"),
                          renk: .rdlAmber, bicim: .tus(golge: 5), boy: .esnek(asgariYukseklik: 44),
                          acik: d == .canli && !mesgul, secili: kurulu) {
                kapat()
            }
            .fixedSize(horizontal: true, vertical: false)
            .onGeometryChange(for: CGPoint.self) { CGPoint(x: $0.frame(in: .global).midX, y: $0.frame(in: .global).midY) }
                action: { tusMerkezi = $0 }
            SKBilgiDugmesi(kimlik: "terminal.close")
        }
    }

    // ── Sunucu: tetikler ───────────────────────────────────────────────────

    private func tetikleriUygula() {
        guard !mesgul else { return }
        // X404 · Onay 296 Ş2: yazılı ama okunamayan alan (`95,000`) sessizce atlanmaz — istek gitmez,
        // öteki alan da gönderilmez; söz hata satırında (formla aynı bant sözü).
        guard SKTerminalDurumu.okunur([tpMetni, slMetni, trailMetni]) else { satir = .sayiOkunamadi; return }
        func deger(_ metin: String, _ eski: Double?) -> SKTetikDegeri {
            let yeni = SKTerminalDurumu.sayi(metin)
            if metin.trimmingCharacters(in: .whitespaces).isEmpty { return eski == nil ? .dokunma : .kaldir }
            guard let yeni else { return .dokunma }
            return yeni == eski ? .dokunma : .koy(yeni)
        }
        let g = SKTetikIstegi(tp: deger(tpMetni, pozisyon.tp), sl: deger(slMetni, pozisyon.sl),
                              trailPct: deger(trailMetni, pozisyon.trailPct))
        guard g.tp != .dokunma || g.sl != .dokunma || g.trailPct != .dokunma else { return }
        mesgul = true
        satir = nil
        Task {
            do {
                _ = try await servis.tetikler(pozisyon.id, g)
                SKSesCalar.ortak.cal(.tick, kazanc: 0.4)
            } catch {
                satir = SKTerminalHatasi.sinifla(error)
            }
            mesgul = false
        }
    }

    // ── Sunucu: kapanış (karne) ────────────────────────────────────────────

    private func kapat() {
        guard !mesgul else { return }
        mesgul = true
        satir = nil
        durum.kapatKurulumuDus()
        SKParcacikHavuzu.ortak.yay(.spark, nokta: tusMerkezi, sayi: 30, guc: 1.1)
        Task {
            do {
                let k = try await servis.kapat(pozisyon.id, clientKey: UUID().uuidString)
                servis.karneGoster(k)
                SKSesCalar.ortak.cal(k.pnlNetUsd < 0 ? .hiss : .chime, kazanc: 0.5)
            } catch let h as SKTerminalHatasi where h == .durumDegisti {
                // Gözcü önce kapattı: aynı kayıt kayıttan (§4.2 close satırı).
                await servis.karneyiKayittanAl(pozisyon.id)
            } catch {
                satir = SKTerminalHatasi.sinifla(error)
            }
            mesgul = false
        }
    }
}

// MARK: - CH_13 satırı (tek liste)

struct SKClassicPozisyonSatiri: View {
    let pozisyon: SKPozisyonDTO

    var body: some View {
        let long = pozisyon.side == "long"
        VStack(alignment: .leading, spacing: normalize(4)) {
            SKDefterIkiYan(sol: { sarar in
                Text(verbatim: SKPozisyonKarti.taraf(long, pozisyon.marketId, pozisyon.leverage))
                    .rdlYazi(.satirMetni).bold()
                    .monospacedDigit()
                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                    .skSatirSarar(dogalEn: !sarar)
            }, sag: { _ in
                Text(verbatim: "CH_13")
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlTusIcBoslugu(.rozet, 6)
                    .frame(minHeight: RDLOlcu.rozetYuksekligi)
                    .overlay(RoundedRectangle(cornerRadius: normalize(4)).stroke(Color.rdlCizgi, lineWidth: 1))
            }, bosluk: normalize(6))
            // #490: kayıt ailesinin yan yana kotasyon bloğu (`SKKotasyonCiftleri`): sığmazsa alt alta, kesme / küçültme yok.
            SKKotasyonCiftleri(siralar: [[
                .init(etiket: AppLocale.t("sk.terminal.poz.entry", value: "Entry"), deger: SKSanalDolar.fiyat(pozisyon.entryPrice, dil: AppLocale.paraDili)),
                .init(etiket: AppLocale.t("sk.terminal.poz.liq", value: "Liquidation"), deger: SKSanalDolar.fiyat(pozisyon.liqPrice, dil: AppLocale.paraDili),
                      renk: .rdlZarar),
            ]])
            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.poz.classic", value: "Classic position · managed in the Classic view"))
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}

// MARK: - Kapanış karnesi (KARAR 10 · §9 D6)

/// Aynı kayıt aşama değiştirir (§9 D7): pozisyon kartının yerinde durur,
/// "Down to the record ›" ile satır kartına iner. Brüt → ücret → net · başa
/// baş · hareket · ödeme · referans (imza kısa kodu ya da "unsigned").
struct SKKapanisKarnesi: View {
    let kayit: SKKapaliIslemDTO
    var servis = SKTerminalServisi.ortak

    private var likidasyon: Bool { kayit.reason == "liquidation" }
    private var long: Bool { kayit.side == "long" }

    /// X286 · KARAR 161 (d): gözcünün kapattığı kaydın tek satır haberi — YALNIZ var olan etiketlerden
    /// (sebep `sk.terminal.sebep.*` · coin · yön `sk.terminal.long/short` · net `SKSanalDolar.pnl`); yeni söz yok.
    /// Prototip tostu: «Stop-loss hit · BTC LONG» / «−$0.05 after costs», ton zarar ya da kâr.
    private var tetikHaberi: String? {
        guard servis.tetikHaberiId == kayit.id, SKTetikKapanisi.tetikMi(kayit.reason) else { return nil }
        return [SKIslemSebebi.metin(kayit.reason),
                kayit.marketId + " " + AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short"),
                SKSanalDolar.pnl(kayit.pnlNetUsd, dil: AppLocale.paraDili)].joined(separator: " · ")
    }

    // ── Kapanış karnesinin son satırı (K11) ───────────────────────────────

    private var siradaSatiri: some View {
        SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.karne.sirada",
                                         value: "Next: the record below keeps this trade, signed."))
    }

    private var karneDugmesi: some View {
        Button {
            hapticFeedback(style: .light)
            servis.karneDus()
        } label: {
            Text(AppLocale.t("sk.terminal.karne.indir", value: "Down to the record ›"))
                .rdlYazi(.dugme)
                .foregroundStyle(Color.rdlVurgu)
                .skSatirSarar(dogalEn: true)   // #483: düğme sözü küçülmez; sığmazsa ViewThatFits cümleyi üste alır
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            if let h = tetikHaberi {
                // Kartın kendi tek satırı (`SKPozisyonKarti` bandıyla aynı rol `SKYuzeyDurumu`); ton prototipin
                // tostu gibi: tasfiye `rdlZarar`, değilse netin para yönü rengi (`skParaYonRengi`, karnenin neti ile aynı).
                SKYuzeyDurumu(metin: h, renk: likidasyon ? .rdlZarar : skParaYonRengi(kayit.pnlNetUsd), sarar: true)
                    .monospacedDigit()
            }
            // #483: kayıt ailesinin başlığı (`SKPozisyonKarti.taraf` · `SKDefterIkiYan`): sığmazsa PnL altta sağa dayalı.
            SKDefterIkiYan(sol: { sarar in
                VStack(alignment: .leading, spacing: normalize(4)) {
                    Text(verbatim: SKPozisyonKarti.taraf(long, kayit.marketId, kayit.leverage))
                        .rdlYazi(.satirMetni).bold()
                        .monospacedDigit()
                        .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                        .skSatirSarar(dogalEn: !sarar)
                    Text(verbatim: SKIslemSebebi.metin(kayit.reason))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(likidasyon ? Color.rdlZarar : Color.rdlSoluk)
                        .skSatirSarar(dogalEn: !sarar)
                }
            }, sag: { _ in
                VStack(alignment: .trailing, spacing: normalize(4)) {
                    SKYuzeyDegeri(metin: SKSanalDolar.pnl(kayit.pnlNetUsd, dil: AppLocale.paraDili),
                                  renk: skParaYonRengi(kayit.pnlNetUsd))
                        .monospacedDigit()
                    Text(verbatim: SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd), dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(skYuzdeYonRengi(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd)))
                        .skSatirSarar(dogalEn: true)
                }
            })
            VStack(spacing: normalize(4)) {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.brut", value: "Gross"), deger: SKSanalDolar.pnl(kayit.gross, dil: AppLocale.paraDili))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.ucret", value: "Costs"),
                                 // X262: maliyet eksi tutardır ama sıfırın işareti yoktur — elle «-» «−$0,00» basıyordu.
                                 deger: SKSanalDolar.pnl(-abs(kayit.costs.total), dil: AppLocale.paraDili), bilgi: "terminal.costs")
                if likidasyon {
                    // KARAR 3 dipnotu: çıkış ücreti kaybedilen teminattan, görünür.
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.kapanisUcreti", value: "Close fee · from lost collateral"),
                                     deger: SKSanalDolar.metin(kayit.costs.close, dil: AppLocale.paraDili))
                }
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.net", value: "Net"), deger: SKSanalDolar.pnl(kayit.pnlNetUsd, dil: AppLocale.paraDili),
                                 degerRengi: skParaYonRengi(kayit.pnlNetUsd))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.basaBas", value: "Break-even move"),
                                 deger: SKSanalDolar.yuzde(SKKarneEkseni.basaBas(kayit.breakEvenMovePct, long: long), dil: AppLocale.paraDili))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.hareket", value: "Price move"), deger: SKSanalDolar.yuzde(kayit.movePct, dil: AppLocale.paraDili))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.odeme", value: "Paid out"), deger: SKSanalDolar.metin(kayit.payoutUsd, dil: AppLocale.paraDili))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.karne.referans", value: "Reference"),
                                 deger: SKIslemDogrulama.kisaKod(kayit) ?? AppLocale.t("sk.terminal.kayit.imzasiz", value: "unsigned"),
                                 bilgi: "terminal.history")
            }
            // #483: makbuz satırı küçülmez — EN AX1 «Close fee · from lost collateral» 0,76'ya iniyordu; sığmazsa etiket
            // sözcük arasından sarar ya da değer altta sağa dayalı (`SKKotasyonSatiri` üst üste dalı).
            .environment(\.skKotasyonEtiketiSarar, true)
            // dil-rol K11: EN cümle düğmenin yanına sığmıyor, "…" ile kesiliyordu.
            // Sığarsa tek satır (TR); sığmazsa cümle tam genişlikte, düğme altında.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: normalize(6)) {
                    siradaSatiri.fixedSize(horizontal: true, vertical: false)
                    Spacer(minLength: 0)
                    karneDugmesi
                }
                VStack(alignment: .trailing, spacing: normalize(2)) {
                    siradaSatiri.frame(maxWidth: .infinity, alignment: .leading)
                    karneDugmesi
                }
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
            .stroke(likidasyon ? Color.rdlZarar : Color.rdlCizgi, lineWidth: 1))
    }
}

/// `ClosedTradeDTO.reason` çözücüsü — Server `TerminalKapanisSebebi`
/// (`terminal.adapter.ts`) ile birebir. Ham dize imzanın parçasıdır
/// (`SKIslemKaydi.kanonik`), o yüzden kayıtta dize kalır; ekrana yalnız bu
/// çözücüden geçen etiket çıkar.
enum SKKapanisSebebi: String, CaseIterable {
    case manual
    case takeProfit = "take-profit"
    case stopLoss = "stop-loss"
    case trailingStop = "trailing-stop"
    case liquidation
    case trialEnded = "trial-ended"   // S2-b' — deneme klavyesi süresi doldu
    case legendLost = "legend-lost"   // efsane #8 — Satoshi's Keyboard tahtı kaybedildi

    /// Localizable anahtarı (EN+TR).
    var metinAnahtari: String {
        switch self {
        case .manual: return "sk.terminal.sebep.manual"
        case .takeProfit: return "sk.terminal.sebep.tp"
        case .stopLoss: return "sk.terminal.sebep.sl"
        case .trailingStop: return "sk.terminal.sebep.trail"
        case .liquidation: return "sk.terminal.sebep.liquidation"
        case .trialEnded: return "sk.terminal.sebep.trialEnded"
        case .legendLost: return "sk.terminal.sebep.legendLost"
        }
    }
}

/// X286 · KARAR 161 (d): gözcü kapanışının sesi — saf (nöbet probe'u derler). Prototip `store/engine.ts:44-45`:
/// tasfiye `clang` (kazanç 0,5 · perde 0,8), değilse net ≥ 0 `chime`, net < 0 `hiss` (kazanç 0,45). Uygulamanın
/// MEVCUT sentez sesleri (`SKSes`); `nil` = tetik kapanışı değil (manuel · deneme bitti · klavye kaybı).
enum SKTetikKapanisi {
    static let tetikSebepleri: Set<SKKapanisSebebi> = [.takeProfit, .stopLoss, .trailingStop, .liquidation]

    static func tetikMi(_ sebep: String) -> Bool {
        SKKapanisSebebi(rawValue: sebep).map(tetikSebepleri.contains) ?? false
    }

    static func ses(sebep: String, net: Double) -> (ses: SKSes, kazanc: Float, perde: Double?)? {
        guard tetikMi(sebep) else { return nil }
        if sebep == SKKapanisSebebi.liquidation.rawValue { return (.clang, 0.5, 0.8) }
        return (net >= 0 ? .chime : .hiss, 0.45, nil)
    }
}

/// Kapanış sebebi → oyuncu dili (prototip `TradeHistory.tsx` `REASON`).
enum SKIslemSebebi {
    static func metin(_ sebep: String) -> String {
        // Bilinmeyen sebep (yeni sunucu değeri) ham kalır: uydurma etiket yazılmaz.
        guard let s = SKKapanisSebebi(rawValue: sebep) else { return sebep }
        return AppLocale.t(s.metinAnahtari)
    }
}

/// Mod rozeti metni ("FUN" · "RANKED"): ASCII ad, yerele sabit büyütme
/// (`yazi_rolu` R5 — `String.uppercased()` Türkçede i → I; burada yerel
/// `en_US_POSIX`e mühürlü, emsal `SKKlavyeSanati.kapakYazisi`).
/// X308: Server Pro Classic satırını tek defterde `classic` yollar (h.30) — rozet var olan
/// `sk.kabuk.classic` («CLASSIC») sözüyle; eskiden tanınmayan her ham değer FUN'a düşüyordu.
/// Başka tanınmayan ham değer «—» (plan § 0.3 yeni ham değer kuralı, KARAR 149); `SKMod`'a vaka eklenmez.
enum SKModRozeti {
    static func ad(_ ham: String) -> String {
        if let m = SKMod(rawValue: ham) { return m.tusAdi.buyukHarf(.kod) }
        if ham == "classic" { return AppLocale.t("sk.kabuk.classic") }
        return "—"
    }
}

// MARK: - Karne ekseni (X262 · KARAR 160 d)

/// «Başa baş hareketi» «Fiyat hareketi» ile AYNI eksende okunur: ham fiyat yönü. Sunucu
/// `breakEvenMovePct`yi işaretsiz yollar (`costs.total / size`); LONG'da fiyatın yükselmesi
/// gerekir (+), SHORT'ta düşmesi (−). «Fiyat hareketi» sunucunun mark → mark değeridir, değişmez.
enum SKKarneEkseni {
    static func basaBas(_ pct: Double, long: Bool) -> Double {
        guard pct.isFinite else { return pct }
        return long ? abs(pct) : -abs(pct)
    }
}
