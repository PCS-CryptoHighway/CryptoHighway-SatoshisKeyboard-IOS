//
//  SKKalipIkili.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `ikili` (P10 «Correlation: moving together»)
//
//  P10-PLAN §3 I-P10a · pilot `P10-Y014-korelasyon.html` kare 1 sayaç + kare 2 (çift seçici · iki çizgi · tahmin sürgüsü ·
//  kilit) + kare 3 (ölçüm alanı); kare 4–5 karnesi I-P10b'de (`SKKalipKarnesi`). Sefer = 1 tur = ROUND ölçülen tahmin.
//  Kilitten önce yalnız iki normalleştirilmiş çizgi (`GET /sefer/:id/onizleme?a=&b=`; ölçü yok, §4 S8); TAHMİNİ KİLİTLE →
//  `POST /sefer/:id/tur {a, b, pencereMs, tahminAdim}` (tek kurucu `SKTrainIkiliIstek`, sözleşme probu). 409 PENCERE_ESKI
//  → tek satır + önizleme tazelenir (sürgü korunur); 400 ret → sebep satırı. Kilitten sonra her şey `gorunurDurum`dan.
//  İstemci hesaplamaz (KARAR 61) ve uydurmaz (KARAR 97): OFFLINE'da kilit kapalı, fiyat «—», açık taslak korunur.
//
//  ═══ RİTİM (§3 ders 8 · T12) ═══════════════════════════════════════════════
//  Önizleme yalnız görünür + öndeyken: çift değişince, kilitten ve PENCERE_ESKI'den sonra, gün sınırı geçince (pencere
//  `pencereMs + IVMS`'de döner). Süren olay yok; BEKLIYOR tahmin varken `GET /sefer` 15 sn ritmi oynatıcının.
//
//  ═══ ARA HÂL 5 (K2) ════════════════════════════════════════════════════════
//  Kilit gönderilince tuş meşgul ve sözü «KİLİTLENİYOR…» — Server kataloğunun `p10.kilitleniyor`u (a4815c52, ayna);
//  gömülü «LOCKING…» yok (`sk_p10_tahmin_guard`).
//

import SwiftUI

struct SKKalipIkili: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .ikili
    let baglam: SKKalipBaglami

    @State private var a: String?
    @State private var b: String?
    @State private var adim: Int?
    @State private var dokunuldu = false
    @State private var onizleme: SKTrainIkiliOnizlemeDTO?
    @State private var onizlemeOkunamadi = false
    /// Sunucu cevap verdi ama okunamadı (429 · 5xx) — OFFLINE değil, kendi satırı (P09 d1 Z3 emsali).
    @State private var onizlemeSunucuHatasi: SKP09Saf.SunucuHatasi?
    @State private var onizlemeTiki = 0
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// Sunucunun okuduğu son canlı fiyatlar (coin → fiyat; önizleme `canli`). Bilinmeyen coin «—».
    @State private var fiyatlar: [String: Double] = [:]
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active
    /// Olay farkının önceki izi (açılışta `nil` → eski olay çalmaz; KARAR 143).
    @State private var oncekiIz: [String: SKTrainIkiliDurumu]?
    @State private var toast: SKTrainToastIcerigi?

    private struct OnizlemeAnahtari: Equatable {
        let sefer: String
        let a: String?
        let b: String?
        let etkin: Bool
        let tik: Int
    }

    private var dil: SKParaDili { AppLocale.paraDili }
    private func metinSabiti(_ ad: String) -> String? {
        if case .metin(let s) = baglam.ders.sabitler[ad]?.deger ?? .yok { return s }
        return nil
    }
    private func sayiSabiti(_ ad: String) -> Double? { baglam.ders.sabitler[ad]?.deger.sayi }
    private var birinciler: [String] { SKP10Saf.liste(metinSabiti("A_SYMS")) }
    private var ikinciler: [String] { SKP10Saf.liste(metinSabiti("B_SYMS")) }
    private var pencereler: [Int] { SKP10Saf.pencereler(metinSabiti("PENCERELER")) }
    private var step: Double? { sayiSabiti("STEP") }
    private var nmax: Int? { sayiSabiti("NMAX").flatMap { Int(exactly: $0) } }
    private var ivms: Double? { sayiSabiti("IVMS") }
    private var denemeTavani: Int? { sayiSabiti("DENEME_TAVANI").flatMap { Int(exactly: $0) } }
    private var durum: SKTrainIkiliGorunurDurumu? { baglam.tur.flatMap { SKTrainIkiliGorunurDurumu($0.gorunurDurum) } }
    private var seferAcik: Bool { baglam.sefer.durum == .acik }
    private var onizlemeEtkin: Bool { seferAcik && gorunur && onde && a != nil && b != nil && a != b }
    private var cevrimdisi: Bool { onizlemeOkunamadi || onizleme?.neden == .OFFLINE }

    var body: some View {
        Group {
            if let step, let nmax, let ivms, !birinciler.isEmpty, !ikinciler.isEmpty {
                icerik(step: step, nmax: nmax, ivms: ivms)
            } else {
                SKKalipIskeleti()
            }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false; oncekiIz = nil }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
            oncekiIz = nil
            toast = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
        .preference(key: SKKalipCanliDurumu.self, value: rozetDurumu)
    }

    /// KARAR 97 Ek 1 · X252: rozet EKRANDAKİ çift fiyatının hâlini söyler. Çift fiyatı yalnız önizlemeden yazılır ve
    /// önizleme pencerenin gün sınırında bir kez yeniden sorulur (saatlerce aynı sayı) — spot akışı bu satırı beslemez →
    /// sayı ekrandaysa «SON İŞLEM» (nabızsız), «CANLI» değil · OFFLINE önce · çift seçili, sayı yolda → «bağlanıyor» ·
    /// çift seçilmemiş (ekranda fiyat yok) → kalıp söz söylemez, rozet beslemenin bağlantı hâlini okur.
    private var rozetDurumu: SKBeslemeDurumu? {
        if cevrimdisi { return .cevrimdisi }
        guard let a, let b, a != b else { return nil }
        return fiyatlar[a] != nil || fiyatlar[b] != nil ? .sonIslem : .baglaniyor
    }

    private func icerik(step: Double, nmax: Int, ivms: Double) -> some View {
        let g = durum
        let ts = g?.tahminler ?? []
        let sebep = SKP10Saf.sebep(a: a, b: b, onizleme: onizleme, okunamadi: onizlemeOkunamadi,
                                   bekleyenVar: ts.contains { $0.st == .bekliyor }, dokunuldu: dokunuldu)
        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Sefer ACIK, tur yok (ilk kilitten önce) → sıfır dürüst sayıdır (pilot 0/5); sefer yoksa «—».
            SKP10Sayac(sayac: g?.sayac ?? (seferAcik && baglam.tur == nil
                                           ? .init(olculen: 0, boyu: Int(sayiSabiti("ROUND") ?? 0), isabet: 0, sonCift: nil, sonOlcum: nil) : nil),
                       dil: dil)
            if seferAcik {
                SKP10CiftSecici(birinciler: birinciler, ikinciler: ikinciler, a: a, b: b, fiyatlar: fiyatlar, acik: !mesgul, dil: dil,
                                secA: { cifteGec(a: $0, b: b) }, secB: { cifteGec(a: a, b: $0) })
                grafik(nmax: nmax, ivms: ivms)
                    .overlay(alignment: .top) { SKTrainToast(icerik: $toast).padding(.top, normalizeHeight(12)) }
                kilitPaneli(sebep: sebep, step: step)
            }
            SKP10OlcumAlani(tahmin: SKP10Saf.odak(ts), pencereler: pencereler, nmax: nmax, ivms: ivms, denemeTavani: denemeTavani, dil: dil)
            defter(ts)
        }
        .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, a: a, b: b, etkin: onizlemeEtkin, tik: onizlemeTiki)) {
            await onizlemeDongusu(etkin: onizlemeEtkin, ivms: ivms)
        }
        .onChange(of: g.map { SKP10Saf.iz($0.tahminler) }) { _, yeni in olaylariSoyle(yeni, g?.tahminler ?? []) }
        .onAppear { if oncekiIz == nil { oncekiIz = g.map { SKP10Saf.iz($0.tahminler) } } }
    }

    // MARK: - Kare 2 · grafik

    @ViewBuilder
    private func grafik(nmax: Int, ivms: Double) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(verbatim: String(format: AppLocale.t("sk.train.p10.grafik"), SKSayi.sayi(Double(nmax), hane: 0, dil: dil)))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            if let o = onizleme, o.a == a, o.b == b, let s = o.seri {
                SKTrainGrafigi.IkiCizgi(veri: .init(t: s.t, a: s.a, b: s.b,
                                                    dikeyler: SKP10Saf.dikeyler(t: s.t, pencereler: pencereler).map { .init(gun: $0.gun, zamanMs: $0.zamanMs) }),
                                        baslikA: o.a, baslikB: o.b, cevrimdisi: cevrimdisi)
                let p = SKP10Saf.pencereAraligi(pencereMs: o.pencereMs, nmax: nmax, ivms: ivms)
                Text(verbatim: String(format: AppLocale.t("sk.train.p10.pencereTarihi"), SKP10Saf.tarih(p.basMs), SKP10Saf.tarih(p.sonMs),
                                      SKSayi.sayi(Double(nmax), hane: 0, dil: dil)))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Text(verbatim: String(format: AppLocale.t("sk.train.p10.acildi"), SKP10Sunum.cift(o.a, o.b),
                                      SKP10Saf.saat(o.okunduMs, dilim: .current)))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            } else {
                // Ara hâl 1 · 2 · OFFLINE: grafik yok, dürüst satır (uydurma çizgi yok).
                Text(verbatim: a == nil || b == nil ? AppLocale.t("sk.train.p10.ciftSec")
                     : cevrimdisi ? AppLocale.t("sk.train.p10.offline") : AppLocale.t("sk.train.p10.yukleniyor"))
                    .rdlYazi(.satirMetni).foregroundStyle(cevrimdisi ? Color.rdlAmber : Color.rdlSoluk)
                    .frame(maxWidth: .infinity, minHeight: normalize(120))
            }
        }
    }

    // MARK: - Kare 2 · kilit paneli

    private func kilitPaneli(sebep: SKP10Saf.Sebep?, step: Double) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            SKP10TahminSurgusu(adim: dokunuldu ? adim : nil, step: step, acik: !mesgul && !cevrimdisi, dil: dil) { yeni in
                adim = yeni
                dokunuldu = true
            }
            if let s = onizlemeSunucuHatasi {
                Text(verbatim: s.metin).rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber)
            } else if let s = sebep, let m = SKP10Sunum.sebep(s, coin: nil) {
                Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(s == .surguyeDokunulmadi ? Color.rdlSoluk : Color.rdlAmber)
            }
            // Karar cevabı tuşun ÜSTÜNDE (554 · rol 5).
            if let h = kararHatasi {
                SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
            }
            SKPiyasaBirincilTus(metin: AppLocale.t(mesgul ? "sk.train.p10.kilitleniyor" : "sk.train.p10.kilitle"),
                                acik: sebep == nil && onizlemeSunucuHatasi == nil && !mesgul, yukleniyor: mesgul) {
                Task { await kilitle(sebep: sebep) }
            }
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    // MARK: - Defter

    @ViewBuilder
    private func defter(_ ts: [SKTrainIkiliGorunurDurumu.Tahmin]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: AppLocale.t("sk.train.p10.defter.baslik")).rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
            if ts.isEmpty {
                // Ortak boş-durum reçetesi (glif · başlık · sebep · kapı); sözler Server kataloğundan. Kapı ÇİFT SEÇ: sefer
                // açıkken birinci listenin ilk coinini seçili getirir (oyuncu değiştirir; ikinci coin yine oyuncunun).
                EmptyListView(title: AppLocale.t("sk.train.p10.tahminYok"), subtitle: AppLocale.t("sk.train.p10.defter.bos"),
                              actionTitle: seferAcik && a == nil ? AppLocale.t("sk.train.p10.ciftSec") : nil,
                              action: { if a == nil { cifteGec(a: birinciler.first, b: b) } })
            } else {
                ForEach(ts.sorted { $0.n > $1.n }) { t in
                    SKP10TahminSatiri(tahmin: t, denemeTavani: denemeTavani, dil: dil)
                }
            }
        }
    }

    // MARK: - Eylemler

    private func cifteGec(a yA: String?, b yB: String?) {
        guard yA != a || yB != b else { return }
        a = yA
        b = yB
        kararHatasi = nil
    }

    private func kilitle(sebep: SKP10Saf.Sebep?) async {
        guard !mesgul, let govde = SKP10Saf.kilitGovdesi(a: a, b: b, onizleme: onizleme, adim: adim, sebep: sebep) else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(govde)?.dersle(baglam.ders)
        mesgul = false
        // Kabul edildiyse yeni tahmin yeni dokunuş ister; PENCERE_ESKI'de sürgü korunur (yeni pencereyle yeniden kilit).
        if kararHatasi == nil { dokunuldu = false }
        // S-P10-2 Z1: kilit cevabı 409 CAMPAIGN_CLOSED ise sefer bitmiştir → oynatıcı `GET /sefer` ile tazeler.
        if kararHatasi == .seferKapali { baglam.yenidenSor() }
        onizlemeTiki += 1
    }

    // MARK: - Olay (KARAR 143 emsali)

    private func olaylariSoyle(_ yeni: [String: SKTrainIkiliDurumu]?, _ ts: [SKTrainIkiliGorunurDurumu.Tahmin]) {
        defer { oncekiIz = yeni }
        guard gorunur, onde, let son = SKP10Saf.yeniSonuclar(eski: oncekiIz, yeni: ts).max(by: { $0.n < $1.n }) else { return }
        if let m = son.olay?.metin(baglam.ders.sonucCumleleri) {
            RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: son.id + "·" + son.st.rawValue, metin: m) }
        }
        // Turu kapatan sonuçta ses oynatıcının tur sesine bırakılır (çift ses yok, P04 kuralı).
        guard baglam.tur?.durum.bittiMi != true else { return }
        switch SKP10Saf.ses(son) {
        case .kazanc: SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)
        case .kayip: SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .warning)
        case .soluk: SFXManager.shared.play(.dismiss, haptic: .light)
        }
    }

    // MARK: - Önizleme ritmi

    private func onizlemeDongusu(etkin: Bool, ivms: Double) async {
        guard etkin, SKTrainServisi.istenebilir, let a, let b else { return }
        var deneme = 0
        while !Task.isCancelled {
            var bekle: TimeInterval
            do {
                let o = try await SKTrainServisi.ortak.ikiliOnizleme(seferId: baglam.sefer.id, a: a, b: b)
                if Task.isCancelled { return }
                onizleme = o
                onizlemeOkunamadi = false
                onizlemeSunucuHatasi = nil
                if let c = o.canli.a { fiyatlar[o.a] = c.fiyat }
                if let c = o.canli.b { fiyatlar[o.b] = c.fiyat }
                deneme = 0
                // Pencere gün sınırında döner: bir sonraki sınırdan 2 sn sonra bir kez yeniden sorulur.
                let simdiMs = SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000
                bekle = Swift.max(5, (o.pencereMs + ivms - simdiMs) / 1_000 + 2)
            } catch {
                if Task.isCancelled { return }
                let h = SKTrainHatasi.sinifla(error)
                switch h {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                default: break
                }
                onizleme = nil
                if case .server(let st, _)? = error as? APIError {
                    onizlemeOkunamadi = false
                    onizlemeSunucuHatasi = SKP09Saf.sunucuHatasi(durum: st)
                } else {
                    onizlemeOkunamadi = true
                    onizlemeSunucuHatasi = nil
                }
                deneme += 1
                bekle = IstekGeriCekilme.gecikme(deneme: deneme, sinirli: h == .sinirli, rastgele: Double.random(in: 0...1))
            }
            try? await Task.sleep(for: .seconds(bekle))
        }
    }
}
