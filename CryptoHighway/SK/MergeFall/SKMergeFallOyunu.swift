//
//  SKMergeFallOyunu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL oyun modeli (I5-c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ekranın VM'i: aşama (bekliyor → başlıyor → canlı → doğrulanıyor → bitti),
//  hamle defteri (`SKMergeFallDefter`), canlı BTC'den düşüş hızı, sunucu
//  başlat/bitir, günün kurulu ve kendi son oyunların. Prototip `MergeFall.tsx`
//  (`start` · `lock` · `handle` · `gameOver` · `useBtcFall`).
//
//  ═══ TEK SAAT (notu §6) ═══════════════════════════════════════════════════
//  Satır adımını ekranın TEK `TimelineView`i sürer (`minimumInterval` =
//  satır süresi, `paused: !akiyor`); bu sınıf saat kurmaz, yalnız `adim(an:)`
//  çağrısını karşılar. Bekçi görevleri (BTC tazeliği, PAL duraklaması,
//  bildiri) kare değil zaman aşımıdır — birer `Task.sleep`, döngü yok.
//
//  ═══ ISINMA (bulgu I5-c → Server `start.volSamples`) ══════════════════════
//  Hız ilk dakikadan gerçek: `start` sunucunun oyun öncesi 60 sn örneklerini
//  döner (TOO_SLOW sınırını hesapladığı dizinin AYNISI). Oyun başlarken örnek
//  dizisi O diziyle kurulur; istemcinin kendi tikleri yalnız sunucunun son
//  örneğinden SONRAKİ saniyeler için eklenir ve oyun boyunca eklenmeye devam
//  eder. Sunucu boş dizi dönerse (tik yok) kendi örnekleri kalır — sessiz
//  sabit hız yok. Hamle defteri ve skor bundan etkilenmez (replay aynı).
//
//  ═══ OFFLINE (notu §4.5 · §9 D5) ═══════════════════════════════════════════
//  Hız canlı BTC'den gelir: son 60 sn'nin aralığı (`aralikYuzdesi`) →
//  `dususMsSatirBasina`. Akış 5 sn susarsa (`SKTerminalTazelik`, sunucunun
//  `TAZE_MS`iyle aynı sayı) oyun DURUR ve OFFLINE rozeti yanar; sessiz sabit
//  hıza geçilmez. Fiyat dönünce kaldığı yerden sürer. Başlatma da canlı
//  fiyat ister (sunucu 409 `MARKET_OFFLINE`).
//

import Combine
import Foundation
import Observation
import SwiftUI

/// Oyun alanının üstündeki kısa bildiri (prototip `say`).
struct SKMfBildiri: Equatable {
    let id: Int
    let metin: String
}

@MainActor
@Observable
final class SKMergeFallOyunu {
    enum Asama: Equatable { case bekliyor, basliyor, canli, dogruluyor, bitti }
    enum Besleme: Equatable { case baglaniyor, canli, cevrimdisi }

    /// PAL doğunca oyun durur (prototip `pausedUntil = now + 2_600`; sunucu
    /// `MF_PAL_PAUSE_MS` aynı sayıyı süre sınırına katar).
    static let palDuraklamaMs = 2_600
    /// Bildiri ömrü (prototip `say` 1_700 ms).
    static let bildiriMs = 1_700
    /// Son oyunlar listesi (prototip `games.slice(0, 6)`).
    static let oyunSayisi = 6
    /// Örnek penceresi (prototip `useBtcFall` 90 sn tutar, 60 sn'yi ölçer).
    static let ornekPenceresiMs = 90_000

    private(set) var asama: Asama = .bekliyor
    private(set) var defter: SKMergeFallDefter?
    private(set) var sonuc: SKMfSonucDTO?
    /// Bitiş gönderilemedi — defter elde, tekrar denenebilir.
    private(set) var bitisHatasi: SKMfHata?
    private(set) var baslatmaHatasi: SKMfHata?
    /// Sunucu (kurul/oyunlar okuması) — OFFLINE mı, hazır mı.
    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    /// `.offline` iken: sunucu 404 dedi (bayrak kapalı) ⇒ "NOT OPEN ON THIS
    /// SERVER", OFFLINE değil (Blok 208 · LFK `kapali` emsali).
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409/403 hesap kodu) ⇒
    /// onaylı hesap cümlesi (Blok 210).
    private(set) var hesap = false
    private(set) var besleme: Besleme = .baglaniyor
    private(set) var volYuzde: Double = 0
    private(set) var dususMs: Int = SKMergeFall.dususMsSatirBasina(volatiliteYuzde: 0)
    private(set) var bildiri: SKMfBildiri?
    /// PAL doğum anı — doluyken oyun durur ve tören çizilir.
    private(set) var palAni: Date?
    private(set) var kurul: SKMfKurulDTO?
    private(set) var oyunlar: [SKMfOyunOzetiDTO] = []

    /// Kuyunun küresel çerçevesi — parçacıkların yeri (ekran yazar).
    @ObservationIgnored var kuyuCercevesi: CGRect = .zero
    @ObservationIgnored private var oyunId: String?
    @ObservationIgnored private var ornekler: [(t: Int, fiyat: Double)] = []
    @ObservationIgnored private var sonAdim: Date?
    @ObservationIgnored private var abonelik: AnyCancellable?
    @ObservationIgnored private var tazelikBekcisi: Task<Void, Never>?
    @ObservationIgnored private var bildiriGorevi: Task<Void, Never>?
    @ObservationIgnored private var palGorevi: Task<Void, Never>?
    @ObservationIgnored private var bildiriSayaci = 0
    @ObservationIgnored private var acik = false

    // ── Yaşam döngüsü ─────────────────────────────────────────────────────

    func ac() {
        guard !acik else { return }
        acik = true
        abonelik = RealTimeCenter.shared.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] f in
                MainActor.assumeIsolated { self?.fiyatGeldi(f) }
            }
        // Bağlanma süresi dolana dek CONNECTING; tik gelmezse OFFLINE.
        tazelikBekcisiniKur(ms: SKTerminalTazelik.baglanmaMs)
        Task { await yenile() }
    }

    func kapat() {
        guard acik else { return }
        acik = false
        abonelik = nil
        tazelikBekcisi?.cancel()
        tazelikBekcisi = nil
    }

    /// Kurul + son oyunlar. İkisi de düşerse ekran düşüşü söyler: 404
    /// (bayrak kapalı) "NOT OPEN ON THIS SERVER", ağ · 5xx OFFLINE (Blok 208).
    func yenile() async {
        guard SKM3Istemci.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        async let k = Self.sonuc { try await SKMergeFallServisi.kurul() }
        async let o = Self.sonuc { try await SKMergeFallServisi.oyunlar(limit: Self.oyunSayisi) }
        let (kr, or) = await (k, o)
        let kk = try? kr.get()
        let oo = try? or.get()
        if let kk { kurul = kk }
        if let oo { oyunlar = oo.games }
        // Düşüş oyuncuya söylenir (`yutan_dusus_guard`): iki okuma da boşsa
        // ekranın tek satırı düşüşün sebebidir.
        if kk == nil, oo == nil, case .failure(let hata) = kr {
            kapali = SKMfHata.sinifla(hata) == .modulKapali
            hesap = SKMfHata.sinifla(hata) == .hesapGerekli
            baglanti = .offline
        } else {
            kapali = false
            hesap = false
            baglanti = .hazir
        }
    }

    /// Okumanın hatasını kaybetmeden taşır (404 ↔ ağ ayrımı için).
    private static func sonuc<T>(_ f: () async throws -> T) async -> Result<T, Error> {
        do { return .success(try await f()) } catch { return .failure(error) }
    }

    // ── Canlı BTC → hız ───────────────────────────────────────────────────

    private func fiyatGeldi(_ f: [String: Double]) {
        guard let fiyat = f.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == "BTC" && $0.value > 0 })?.value
        else { return }
        let simdi = Int((Date().timeIntervalSince1970 * 1000).rounded())
        // Saniyede bir örnek (prototip 1 sn aralıkla örnekler; sunucu `saniyeyeIndir`).
        if let son = ornekler.last, son.t / 1000 == simdi / 1000 {
            ornekler[ornekler.count - 1] = (simdi, fiyat)
        } else {
            ornekler.append((simdi, fiyat))
        }
        hiziOlc(simdi: simdi)
        if besleme != .canli {
            besleme = .canli
            // Durduğu yerden: bekleme adıma sayılmaz.
            sonAdim = Date()
        }
        tazelikBekcisiniKur(ms: SKTerminalTazelik.tazeMs)
    }

    private func hiziOlc(simdi: Int) {
        ornekler.removeAll { $0.t < simdi - Self.ornekPenceresiMs }
        volYuzde = SKMergeFall.aralikYuzdesi(ornekler, simdi: simdi)
        dususMs = SKMergeFall.dususMsSatirBasina(volatiliteYuzde: volYuzde)
    }

    /// Oyun başında: sunucunun 60 sn'si taban, kendi örneklerim yalnız onun
    /// son saniyesinden sonrası. Sunucu boş döndüyse kendi örneklerim kalır.
    private func isit(_ sunucu: [SKMfOrnekDTO]) {
        let taban = sunucu
            .filter { $0.t.isFinite && $0.price > 0 }
            .map { (t: Int($0.t.rounded(.down)), fiyat: $0.price) }
            .sorted { $0.t < $1.t }
        guard let sonSaniye = taban.last.map({ $0.t / 1000 }) else { return }
        let kendi = ornekler.count
        ornekler = taban + ornekler.filter { $0.t / 1000 > sonSaniye }
        hiziOlc(simdi: Int((Date().timeIntervalSince1970 * 1000).rounded()))
        #if DEBUG
        print("[skMF] isinma sunucu=\(taban.count) kendi=\(kendi) birlesik=\(ornekler.count) "
              + "vol=\(String(format: "%.4f", volYuzde)) dususMs=\(dususMs)")
        #endif
    }

    private func tazelikBekcisiniKur(ms: Int) {
        tazelikBekcisi?.cancel()
        tazelikBekcisi = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(ms))
            guard !Task.isCancelled else { return }
            self?.besleme = .cevrimdisi
        }
    }

    // ── Saat kapısı ───────────────────────────────────────────────────────

    /// Ekranın `TimelineView`i yalnız bu doğruyken akar.
    var akiyor: Bool {
        asama == .canli && besleme == .canli && palAni == nil && defter?.parca != nil
    }

    /// OFFLINE yüzünden duran canlı oyun (rozet + satır).
    var cevrimdisiDurdu: Bool { asama == .canli && besleme != .canli }

    /// Başlatılabilir mi: sunucu adresi + oturum + canlı fiyat.
    var baslatilabilir: Bool {
        SKM3Istemci.istenebilir && besleme == .canli && baglanti != .offline
            && asama != .basliyor && asama != .canli && asama != .dogruluyor
    }

    /// Satır adımı (`TimelineView` karesi). Aralık dolmadıysa bekler —
    /// ilk kare durduktan sonra hemen gelir, adım bir satır süresi sonra.
    func adim(an: Date) {
        guard akiyor, defter != nil else { return }
        guard let son = sonAdim else { sonAdim = an; return }
        guard an.timeIntervalSince(son) * 1000 >= Double(dususMs) * 0.95 else { return }
        sonAdim = an
        guard let olaylar = defter!.adim() else { return }
        kilitlendi(olaylar)
    }

    // ── Oyuncu ────────────────────────────────────────────────────────────

    /// Prototip `pointerdown`: sütuna kay, bırak.
    func sutunaDokun(_ sutun: Int) {
        guard asama == .canli, akiyor, defter?.parca != nil else { return }
        let olaylar = defter!.sutunaDusur(sutun)
        sonAdim = Date()
        kilitlendi(olaylar)
    }

    /// Prototip `move` (← →): VoiceOver'ın ayar jesti buradan geçer.
    func kaydir(_ yon: Int) {
        guard akiyor, defter?.kaydir(yon) == true else { return }
        SKSesCalar.ortak.cal(.tick, kazanc: 0.15)
    }

    /// Prototip `hardDrop` (Space): kapak bulunduğu sütuna düşer.
    func birak() {
        guard let c = defter?.parca?.sutun else { return }
        sutunaDokun(c)
    }

    func basla() {
        guard baslatilabilir else { return }
        let onceki = asama
        asama = .basliyor
        baslatmaHatasi = nil
        Task {
            do {
                let b = try await SKMergeFallServisi.basla()
                guard let tohum = b.tohum else {
                    asama = onceki
                    baslatmaHatasi = .ulasilamadi
                    return
                }
                oyunId = b.id
                isit(b.volSamples)
                defter = SKMergeFallDefter(tohum: tohum)
                sonuc = nil
                bitisHatasi = nil
                bildiri = nil
                palAni = nil
                sonAdim = Date()
                asama = .canli
                SKSesCalar.ortak.cal(.wake, kazanc: 0.5)
            } catch {
                // Düşüş oyuncuya söylenir: 409 MARKET_OFFLINE · kapalı modül · ağ.
                let h = SKMfHata.sinifla(error)
                baslatmaHatasi = h
                if h == .modulKapali { kapali = true; baglanti = .offline }
                if h == .hesapGerekli { hesap = true; baglanti = .offline }
                asama = onceki
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
            }
        }
    }

    /// Bitiş gönderilemediyse aynı defterle yeniden.
    func bitisiYenidenGonder() {
        guard asama == .bitti, sonuc == nil, bitisHatasi != nil else { return }
        asama = .dogruluyor
        Task { await bitisiGonder() }
    }

    // ── Kilit · birleşme · son ────────────────────────────────────────────

    private func kilitlendi(_ olaylar: [SKMfOlayi]) {
        guard let d = defter else { return }
        if d.tasti {
            oyunBitti()
            return
        }
        let kilitlenen = d.hamleler.last.map { SKMergeFall.dogusKademesi(tohum: d.tohum, indeks: $0.i) } ?? 0
        SKSesCalar.ortak.cal(.thock, kazanc: 0.45, perde: 1.1 - Double(kilitlenen) * 0.05)
        for e in olaylar { birlesti(e) }
    }

    private func birlesti(_ e: SKMfOlayi) {
        yay(sutun: e.sutun, satir: e.satir, kademe: e.kademeye)
        SKSesCalar.ortak.cal(.click, kazanc: 0.55, perde: 0.75 + Double(e.kademeye) * 0.13)
        if e.zincir >= 2 {
            SKSesCalar.ortak.cal(.tick, kazanc: 0.4, perde: 1 + Double(e.zincir) * 0.15)
            soyle(String(format: SKMergeFallMetin.t("mf.banner.chain"), e.zincir,
                         SKMergeFallBicim.sayi(e.puan)))
        }
        if e.kademeye == SKMergeFall.palKademesi {
            palAni = Date()
            SKSesCalar.ortak.cal(.clang, kazanc: 0.6, perde: 0.8)
            SKSesCalar.ortak.cal(.fire, kazanc: 0.6)
            SKSesCalar.ortak.cal(.chime, kazanc: 0.7)
            if kuyuCercevesi != .zero {
                SKParcacikHavuzu.ortak.yay(.ember, nokta: CGPoint(x: kuyuCercevesi.midX, y: kuyuCercevesi.midY),
                                           sayi: 120, guc: 1.8)
            }
            palGorevi?.cancel()
            palGorevi = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(Self.palDuraklamaMs))
                guard !Task.isCancelled, let self else { return }
                self.palAni = nil
                self.sonAdim = Date()
            }
        }
    }

    /// Prototip `burst`: `tier >= 5` köz, altı kıvılcım.
    private func yay(sutun: Int, satir: Int, kademe: Int) {
        guard kuyuCercevesi != .zero else { return }
        let x = kuyuCercevesi.minX + (CGFloat(sutun) + 0.5) / CGFloat(SKMergeFall.sutun) * kuyuCercevesi.width
        let y = kuyuCercevesi.minY + (CGFloat(satir) + 0.5) / CGFloat(SKMergeFall.satir) * kuyuCercevesi.height
        SKParcacikHavuzu.ortak.yay(kademe >= 5 ? .ember : .spark, nokta: CGPoint(x: x, y: y),
                                   sayi: 8 + kademe * 6, guc: 0.6 + Double(kademe) * 0.15)
    }

    private func soyle(_ metin: String) {
        bildiriSayaci += 1
        let id = bildiriSayaci
        bildiri = SKMfBildiri(id: id, metin: metin)
        bildiriGorevi?.cancel()
        bildiriGorevi = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(Self.bildiriMs))
            guard !Task.isCancelled, let self, self.bildiri?.id == id else { return }
            self.bildiri = nil
        }
    }

    private func oyunBitti() {
        SKSesCalar.ortak.cal(.hiss, kazanc: 0.6)
        asama = .dogruluyor
        Task { await bitisiGonder() }
    }

    private func bitisiGonder() async {
        guard let id = oyunId, let d = defter else { asama = .bitti; return }
        do {
            let s = try await SKMergeFallServisi.bitir(oyunId: id, hamleler: d.hamleler)
            sonuc = s
            bitisHatasi = nil
            asama = .bitti
            #if DEBUG
            print("[skMF] replay id=\(id) status=\(s.status) void=\(s.voidReason ?? "-") "
                  + "onizleme=\(d.skor)/\(d.birlesme)/\(d.enUzunZincir)/\(d.enYuksek)/\(d.palSayisi) "
                  + "sunucu=\(s.score.map(String.init) ?? "-")/\(s.merges.map(String.init) ?? "-")/"
                  + "\(s.chainMax.map(String.init) ?? "-")/\(s.tierMax.map(String.init) ?? "-")/"
                  + "\(s.pals.map(String.init) ?? "-") hamle=\(d.hamleler.count) gold=\(s.gold) "
                  + "sunucuHiz=\(s.speed.fallMsMin.map(String.init) ?? "-")..\(s.speed.fallMsMax.map(String.init) ?? "-") "
                  + "esles=\(onizlemeEslesti.map { $0 ? "EVET" : "HAYIR" } ?? "-")")
            #endif
            if let enIyi = s.drops.max(by: { $0.tier < $1.tier }) {
                SKSesCalar.ortak.cal(.rarity, kazanc: 0.6,
                                     perde: enIyi.rarity == "relic" ? 1.35 : enIyi.rarity == "epic" ? 1.2 : 1)
            }
            await yenile()
        } catch {
            // Düşüş oyuncuya söylenir: sonuç kartı "gönderilemedi" + tekrar.
            bitisHatasi = SKMfHata.sinifla(error)
            asama = .bitti
        }
    }

    // ── Türetimler ────────────────────────────────────────────────────────

    /// Sunucunun sayısı ekrandaki önizlemeyle aynı mı (notu §4.6).
    /// `nil` = sunucu saymadı (VOID) ya da sonuç yok.
    var onizlemeEslesti: Bool? {
        guard let s = sonuc, s.sayildi, let d = defter, let skor = s.score else { return nil }
        return skor == d.skor && s.merges == d.birlesme && s.chainMax == d.enUzunZincir
            && s.tierMax == d.enYuksek && s.pals == d.palSayisi
    }
}

// MARK: - Biçim

enum SKMergeFallBicim {
    /// Prototip `fmtInt`: EN "4,860" · TR "4.860" — uygulamanın dili (KARAR
    /// 52 b). Tek biçimleyici `SKSayi` (K6 · I-K6-5).
    static func sayi(_ n: Int) -> String { SKSayi.sayi(Double(n), hane: 0, dil: AppLocale.paraDili) }

    /// Prototip `fmtAgo`: "12s" · "5m" · "2h 10m" · "31h 05m". Bilinmeyen an "—".
    static func once(_ an: Date?, simdi: Date = Date()) -> String {
        guard let an else { return "—" }
        // dil-rol: tek kapı `SKGecenSure` (TR sn · dk · sa, saat sınırsız; KARAR 58 d · Blok 383).
        return SKGecenSure.kisa(simdi.timeIntervalSince(an), dil: AppLocale.paraDili)
    }

    /// Kademe indeksinden ad (`SKKlavyeMerdiveni`, kısaltma yok).
    static func kademeAdi(_ k: Int) -> String {
        SKKlavyeMerdiveni.kademeAdi(SKMergeFall.kademeler[max(0, min(SKMergeFall.palKademesi, k))])
    }
}
