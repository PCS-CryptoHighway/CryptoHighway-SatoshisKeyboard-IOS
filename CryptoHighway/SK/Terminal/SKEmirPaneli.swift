//
//  SKEmirPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · NEW POSITION paneli (M1-D I-b)
//
//  ═══ NE (M0 `after-tall.png` · mimari notu §2) ════════════════════════════
//  "NEW POSITION · FUN|RANKED · BTC" · kaldıraç salt okunur ("2.0x" + ⓘ
//  terminal.leverage) · SIDE ⓘ + iki `SKAksiyonTusu` (↑ LONG `rdlVeri` ·
//  ↓ SHORT `rdlZarar`) · MARGIN + USD eki · %10 · %25 · %50 · MAX · ⓘ
//  terminal.margin · TAKE-PROFIT · STOP-LOSS · TRAILING STOP % (ⓘ
//  terminal.orders) · kotasyon listesi (Size · Entry (est.) · Open fee ·
//  Price impact · Slippage (est.) · Close fee (est.) · Borrow /h ·
//  Liquidation · Battery; Ranked: + Network fee (H2O) ⓘ craft.fee, Battery
//  ⓘ craft.battery).
//
//  ═══ BASIŞ = AKSİYON · TUŞ = ONAY (§2.6 · §9 D4) ══════════════════════════
//  Kotasyon listesi tuşun hemen üstünde; ek modal yok. LONG/SHORT basışta
//  `POST /positions`; cevap gelene dek `mesgul` (ikinci basış yutulur); 409 →
//  tek satır dürüst durum ("Feed offline · nothing opened"). OFFLINE'da tuş
//  basılabilir ama SÖNÜK (§4.5): sunucu 409 der, istemci fiyat uydurmaz.
//
//  ═══ PARA MATEMATİĞİ SUNUCUDA (§4.6) ══════════════════════════════════════
//  Listedeki sayılar sunucunun `POST /quote` cevabıdır (marj/piyasa değişince
//  400 ms sonra bir istek). Kaldıraç da oradan (`leverage` ya da size/marj):
//  klavyeyi sunucu bilir. Sunucu yoksa satırlar "—" ve tek satır durum;
//  yerel `SKPerpsKotasyon` yalnız sunucu kotasyonu ile AYNI girdiyle
//  önizleme çizer (kaldıraç bilinince) — sayılar `sk_kural_esitligi`.
//
//  ═══ KAYNAK İZİ ═══════════════════════════════════════════════════════════
//  Open fee satırı **UCGHJ635** taşır (ücret 0 → %0,1; KARAR 3 / h.30).
//

import SwiftUI

struct SKEmirPaneli: View {
    let mod: SKMod
    var durum = SKTerminalDurumu.ortak
    var servis = SKTerminalServisi.ortak

    @EnvironmentObject private var userVM: UserViewModel
    @FocusState private var odak: Alan?

    private enum Alan: Hashable { case marj, tp, sl, trail }

    /// Sunucu kotasyonu için bekleme (yazarken her tuşta istek atılmaz).
    static let kotasyonGecikmesiMs = 400
    /// E2E 09-28 C6: "Entry (est.)" bayatlamasın — fiyat tazelik yasasıyla aynı
    /// kadansta (`SKTerminalTazelik.tazeMs`) sunucudan yeniden istenir; hata
    /// dönerse döngü durur (409 Ranked kapalı her 5 s'de vurmasın).
    static let kotasyonTazelemeMs = SKTerminalTazelik.tazeMs

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            baslik
            taraf
            marjin
            tetikler
            SKKotasyonListesi(mod: mod)
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        // Servis kapalıyken (sunucu yoktu) yazılan teminat, servis açılınca kotasyon alsın.
        // #474 (denetci-3 RET): FUN ↔ RANKED tek kökte bu görünüm yeniden kurulmaz — mod kimlikte değilse süren
        // döngü eski modla (`mode: mod.rawValue`) tazelemeyi sürdürür, Ranked'de Fun rakamları kalırdı. Mod kimlikte.
        .task(id: "\(durum.kotasyonAnahtari)|\(mod.rawValue)|\(servis.acik == true)") { await kotasyonIste() }
    }

    // ── Başlık ───────────────────────────────────────────────────────────

    private var baslik: some View {
        HStack(spacing: normalize(6)) {
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.yeniPozisyon", mod.tusAdi.buyukHarf(.kod), durum.sembol))
            Spacer(minLength: 0)
            RDLCarpanliMetin(durum.kusanilanKaldirac(servis.acikPozisyonlar).map { SKKlavyeMerdiveni.kaldiracYazisi($0, dil: AppLocale.paraDili) } ?? "—")   // `1,0x`: kasa x'i büyütmez · X286 B99-a: yuvayla tek kaynak
                .rdlYazi(.rozet)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skSatirSarar(dogalEn: true)
            SKBilgiDugmesi(kimlik: "terminal.leverage")
        }
    }

    // ── SIDE ─────────────────────────────────────────────────────────────

    private var taraf: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.taraf", value: "SIDE"), bilgi: "terminal.side")
            durumBandi
            SKTerminalBeslemeOkuyucu(sembol: durum.sembol) { d, _, _ in
                let acik = d == .canli && servis.acik == true && !durum.mesgul
                HStack(spacing: normalize(8)) {
                    SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.long", value: "LONG"),
                                  ikon: .yanda("arrow.up"), renk: .rdlVeri,
                                  bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: acik,
                                  secili: acik && durum.secilenYon == .long) {
                        ac(.long)
                    }
                    SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.short", value: "SHORT"),
                                  ikon: .yanda("arrow.down"), renk: .rdlZarar,
                                  bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: acik,
                                  secili: acik && durum.secilenYon == .short) {
                        ac(.short)
                    }
                }
            }
        }
    }

    /// HATA YERİNDE (Kasa `durumSatiri` emsali): açılışın reddi basılan
    /// LONG/SHORT'un hemen üstünde söylenir, kartın dibinde değil.
    @ViewBuilder
    private var durumBandi: some View {
        if let h = durum.durumSatiri {
            SKYuzeyDurumu(metin: AppLocale.t(h.metinAnahtari), renk: .rdlAmber)
        } else if servis.acik == false, let n = servis.neden {
            SKYuzeyDurumu(metin: AppLocale.t(n.metinAnahtari))
        }
    }

    // ── Kapalı form (X261 S11) ───────────────────────────────────────────

    /// Terminal BU SUNUCUDA kapalı (bayrak 404) ya da hesap yok: LONG/SHORT basılamaz,
    /// formun geri kalanı da doldurulamaz. Önce %10 çipi teminata sayı yazıyordu,
    /// LONG tepkisizdi (TF 2017 elle deneme kare 17). `ulasilamadi` (sunucu o an
    /// yok) BURADA DEĞİL: yazılan teminat servis açılınca kotasyon alır (`.task(id:)`).
    /// Görünüm `SKAksiyonTusu` KAPALI TUŞ kuralı: %40 opak, basılmaz (M0 `opacity-40`).
    var formKapali: Bool {
        servis.acik == false && (servis.neden == .modulKapali || servis.neden == .hesapGerekli)
    }

    // ── MARGIN ───────────────────────────────────────────────────────────

    /// Sanal $ bakiyesi (h.34: 100 P1X = 1 $; ad görünmez).
    private var bakiyeUsd: Double? {
        userVM.wallet.flatMap { Double($0.p1xBalance) }.map { $0 / 100 }
    }

    private var marjin: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.marjin", value: "MARGIN"), bilgi: "terminal.margin")
            SKGirdiAlani(metin: Binding(get: { durum.marjMetni }, set: { durum.marjMetni = $0 }),
                         yerTutucu: "0", ek: AppLocale.t("sim.badge"), acik: !formKapali)   // marj oyun parası: VIRTUAL $ / SANAL $ (h.34)
                .focused($odak, equals: .marj)
            HStack(spacing: normalize(6)) {
                ForEach([0.10, 0.25, 0.50, 1.0], id: \.self) { oran in
                    SKYuzdeCipi(etiket: oran == 1 ? AppLocale.t("sk.terminal.max", value: "MAX")
                                                 : SKSayi.bps(oran * 10_000, dil: AppLocale.paraDili, hane: 0...0),
                                acik: !formKapali) {   // EN 10% · TR %10 (KARAR 52 i)
                        guard let b = bakiyeUsd else { return }
                        durum.marjMetni = SKTerminalDurumu.girdiMetni((b * oran * 100).rounded(.down) / 100, hane: 2, dil: AppLocale.paraDili)
                    }
                }
            }
        }
    }

    // ── Tetikler ─────────────────────────────────────────────────────────

    private var tetikler: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack(spacing: normalize(8)) {
                VStack(alignment: .leading, spacing: normalize(4)) {
                    SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"))
                    SKGirdiAlani(metin: Binding(get: { durum.tpMetni }, set: { durum.tpMetni = $0 }),
                                 yerTutucu: AppLocale.t("sk.terminal.fiyat", value: "price"), acik: !formKapali)
                        .focused($odak, equals: .tp)
                }
                VStack(alignment: .leading, spacing: normalize(4)) {
                    SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"))
                    SKGirdiAlani(metin: Binding(get: { durum.slMetni }, set: { durum.slMetni = $0 }),
                                 yerTutucu: AppLocale.t("sk.terminal.fiyat", value: "price"), acik: !formKapali)
                        .focused($odak, equals: .sl)
                }
            }
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.trail", value: "TRAILING STOP"))
            SKGirdiAlani(metin: Binding(get: { durum.trailMetni }, set: { durum.trailMetni = $0 }),
                         yerTutucu: AppLocale.t("sk.terminal.mesafe", value: "distance"), ek: "%", acik: !formKapali)
                .focused($odak, equals: .trail)
            // Web `OrderPanel` `order.optional` (Blok 201): dipnot TRAILING STOP alanının
            // altında, maliyetlerden önce; ⓘ terminal.orders etikette değil burada.
            HStack(spacing: normalizeWidth(6)) {
                SKYuzeyDurumu(metin: AppLocale.t("terminal.order.optional"))
                SKBilgiDugmesi(kimlik: "terminal.orders")
            }
        }
    }

    // ── Sunucu kotasyonu ─────────────────────────────────────────────────

    private func kotasyonIste() async {
        let anahtar = durum.kotasyonAnahtari
        guard servis.acik == true, let m = durum.marj, m > 0 else { durum.kotasyonDustu(); return }
        try? await Task.sleep(for: .milliseconds(Self.kotasyonGecikmesiMs))
        while !Task.isCancelled {
            do {
                let k = try await servis.kotasyon(SKKotasyonIstegi(marketId: durum.sembol, side: durum.secilenYon.rawValue,
                                                                    margin: m, mode: mod.rawValue))
                guard !Task.isCancelled else { return }
                durum.kotasyonGeldi(k, anahtar: anahtar)
                // X286 · B108: tazeleme YALNIZ kendi bandını siler — açılış reddi (geçersiz tetik …) kalır.
                durum.kotasyonBandiniSil()
            } catch {
                // 571 (X133 deseni): her marj tuşu `.task(id:)`i yeniler — iptal edilen kotasyon bandı «ulaşılamadı» yapmaz.
                guard !Task.isCancelled else { return }
                durum.kotasyonDustu()
                durum.hataGoster(error, kaynak: .kotasyon)
                return
            }
            try? await Task.sleep(for: .milliseconds(Self.kotasyonTazelemeMs))
        }
    }

    // ── Açılış ───────────────────────────────────────────────────────────

    private func ac(_ yon: SKYon) {
        // X262 · KARAR 160 (e): basış önce formun tarafını yazar (pilot `patch({ side })`, `OrderPanel.tsx:86`) —
        // açılış reddedilse de kotasyon bu tarafa döner.
        durum.secilenYon = yon
        guard !durum.mesgul else { return }
        // X262 · S1: teminat boş / 0 iken basış SESSİZ kalmaz (pilot `OrderPanel.tsx:96-99` «Enter a margin first»;
        // Onay 284 web baytı). Tuşun görünümü değişmez (tuş = onay, M1D §2.6).
        // X404 · Onay 296 Ş2: yazılı ama okunamayan teminat (`10,000` · `1,2,3`) «Önce teminat gir» DEĞİL —
        // oyuncu yazmıştı (KARAR 61); tek bant `.sayiOkunamadi`. `teminatYok` yalnız boş / 0.
        guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .acilis); return }
        guard let m = durum.marj, m > 0 else { durum.durum(.teminatYok, kaynak: .acilis); return }
        // X404 · KARAR (B) + Onay 296 Ş2: yazılı ama okunamayan / belirsiz tetik (`95,000`) sessizce DÜŞMEZ —
        // açılış o tetik olmadan gitmez, bant söyler.
        guard SKTerminalDurumu.okunur([durum.tpMetni, durum.slMetni, durum.trailMetni]) else {
            durum.durum(.sayiOkunamadi, kaynak: .acilis); return
        }
        odak = nil
        durum.onerilenYon = nil   // SK·AI'ın işareti tek basışlıktır
        durum.mesgulYap(true)
        durum.durum(nil, kaynak: .acilis)   // yeni basış eski bandı siler (kaynağı ne olursa olsun)
        let istek = SKAcilisIstegi(marketId: durum.sembol, side: yon.rawValue, margin: m, mode: mod.rawValue,
                                   tp: durum.tp, sl: durum.sl, trailPct: durum.trailPct,
                                   clientKey: UUID().uuidString)
        Task {
            do {
                _ = try await servis.ac(istek)
                SKSesCalar.ortak.cal(.chime, kazanc: 0.5)
                // E2E 09-28 C7: tetikler artık pozisyon kartında yaşar; formda kalırsa
                // bir sonraki açılış kaymış fiyatla 422 yer. Teminat kalır.
                durum.tpMetni = ""; durum.slMetni = ""; durum.trailMetni = ""
                // C11: teminat + gold değişti — çubuk ve klavye yuvası aynı anda tazelensin.
                userVM.refreshAfterAction()
            } catch {
                durum.hataGoster(error, kaynak: .acilis)
            }
            durum.mesgulYap(false)
        }
    }
}

// MARK: - Kotasyon listesi (yaprak)

/// Taslağın `<dl>`i. Sayılar sunucu kotasyonundan; yoksa "—".
struct SKKotasyonListesi: View {
    let mod: SKMod
    var durum = SKTerminalDurumu.ortak

    var body: some View {
        let k = durum.sonKotasyon
        let d = { (v: Double?) -> String in v.map { SKSanalDolar.metin($0, dil: AppLocale.paraDili) } ?? "—" }
        // Giriş ve likidasyon PİYASA FİYATIDIR: hane `fiyatBasamagi` (KARAR 52 (i));
        // açık pozisyon kartıyla aynı biçimleyici (TF 2009 K2). Ayraçlar dile
        // bağlanmadı — KARAR 52 I2 kalanı (bütün fiyatlar birlikte).
        let f = { (v: Double?) -> String in v.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—" }
        // Taslak `space-y-1` = 3; ritim alfabesinde 3 yok (kap_dili K4), en yakın harf 4.
        VStack(spacing: normalize(4)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size"), deger: d(k?.size), bilgi: "terminal.margin")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.entry", value: "Entry (est.)"), deger: f(k?.entryPrice))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.openFee", value: "Open fee"), deger: d(k?.openFee),
                             bilgi: "terminal.costs") { SKIzKodu("UCGHJ635") }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.impact", value: "Price impact"), deger: d(k?.impactFee))
            // X286 · KARAR 161 (a): giriş + çıkış kayması tahmini (her satır yine 2 hane, KARAR 52 e).
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.slippage", value: "Slippage (est.)"), deger: d(k.map(SKKotasyonToplami.kayma)))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.closeFee", value: "Close fee (est.)"), deger: d(k?.closeFee))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.borrow", value: "Borrow"),
                             deger: k.map { AppLocale.t("terminal.perHour", SKSanalDolar.metin($0.borrowPerHour, dil: AppLocale.paraDili)) } ?? "—", bilgi: "terminal.costs")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.liq", value: "Liquidation"), deger: f(k?.liqPrice),
                             bilgi: "terminal.liquidation", degerRengi: .rdlZarar)
            if mod == .ranked {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.networkFee", value: "Network fee"),
                                 deger: k?.battery.map { "\($0.networkFeeH2o) H2O" } ?? "—", bilgi: "craft.fee")
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.battery", value: "Battery"),
                             deger: k?.battery.map { b in
                                 mod == .ranked ? "\(b.gold) gold · \(b.h2o) H2O" : "\(b.gold) gold"
                             } ?? "—",
                             bilgi: mod == .ranked ? "craft.battery" : "terminal.battery")
            // X286 · KARAR 161 (b) (B93-a eksiltme): «toplam maliyet» dipnotu listenin dibinde — prototip
            // `OrderPanel.tsx:262-264`, web `order.jupiterCompare`. Söz Server kataloğunun `sk.terminal.k.toplamDipnot`u
            // (Onay 286 A1, aynalı). Rol: formun öteki dipnotu (`terminal.order.optional`) — `SKYuzeyDurumu`; cümle
            // uzun, sarılır. Kotasyon yoksa yok (web gibi).
            if let k {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.k.toplamDipnot", d(SKKotasyonToplami.acipKapama(k))), sarar: true)
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        // #490: kayıt ailesinin kotasyon tablosu (açık kart · karne ile aynı rol) AX1'de kesilmez / küçülmez — etiket
        // sözcük arasından sarar ya da değer altta sağa dayalı (`SKKotasyonSatiri` üst üste dalı). L'de sığan satır aynen.
        .environment(\.skKotasyonEtiketiSarar, true)
    }
}

// MARK: - Girdi alanı ve yüzde çipi

/// Taslağın `<input>`ı: girdi zemini, 12 px, isteğe bağlı sağ ek ("USD" · "%").
struct SKGirdiAlani: View {
    @Binding var metin: String
    let yerTutucu: String
    var ek: String? = nil
    /// `false` → KAPALI TUŞ kuralı (`SKAksiyonTusu`): %40 opak, yazılamaz (X261 S11).
    var acik = true

    var body: some View {
        HStack(spacing: normalize(6)) {
            TextField(text: $metin, prompt: Text(verbatim: yerTutucu).foregroundStyle(Color.rdlSoluk)) {
                Text(verbatim: yerTutucu)
            }
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .keyboardType(.decimalPad)
            .foregroundStyle(Color.rdlMetin)
            if let ek {
                Text(verbatim: ek)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
        }
        .padding(.horizontal, normalize(8))
        .frame(minHeight: 44)
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .disabled(!acik)
        .compositingGroup()
        .opacity(acik ? 1 : 0.4)
    }
}

/// %10 · %25 · %50 · MAX — rozet rolü, 44 pt dokunma alanı (görünür yükseklik rozet).
struct SKYuzdeCipi: View {
    let etiket: String
    /// `true`: genişliği metni kadar (SK·AI çipleri, taslak `flex-wrap`); `false`: satırı eşit böler.
    var sikisik = false
    /// `false` → KAPALI TUŞ kuralı (`SKAksiyonTusu`): %40 opak, basılmaz (X261 S11).
    var acik = true
    let sec: () -> Void

    var body: some View {
        Button {
            hapticFeedback(style: .light)
            sec()
        } label: {
            Text(verbatim: etiket)
                .rdlYazi(.rozet)
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar(dogalEn: true)
                .rdlTusIcBoslugu(.rozet, sikisik ? 8 : 4)
                .frame(maxWidth: sikisik ? nil : .infinity, minHeight: 44)
                .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!acik)
        .compositingGroup()
        .opacity(acik ? 1 : 0.4)
    }
}
