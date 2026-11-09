//
//  SKBtcFallOyunu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL oyun modeli (I5-e)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ekranın VM'i: aşama (bekliyor → başlıyor → canlı → gönderiliyor → bitti),
//  olay defteri (`SKBtcFallDefter`), güç stoğu ve beklemeleri, sunucu
//  başlat/bitir, tahta kaydı. Unity karşılığı `GameManager` + `GameHud` +
//  `PowerUpUI` + `BoardSaveManager`.
//
//  ═══ SKOR SUNUCUNUN (notu §4.6 · §9 D2) ═══════════════════════════════════
//  Ekrandaki sayı ÖNİZLEMEDİR; kesin skor `finish` cevabının `serverScore`u.
//  Tutmayan defter VOID: ödül yok, sebep ekranda (kod adıyla değil, cümleyle).
//
//  ═══ ÇEVRİMDIŞI (notu §4.5) ══════════════════════════════════════════════
//  BTC Fall fiyat istemez: koşu başladıktan sonra ağ olmadan oynanır. Bitiş
//  gönderilemezse defter diske yazılır ve ekran açıldıkça tekrar gönderilir;
//  son hamleden 10 dk sonra sunucu `LATE_FINISH` ile VOID yazar — oyuncu bunu
//  sonuçta görür.
//
//  ═══ KAYIT (Unity `BoardSaveManager`, eksiltme yok) ════════════════════════
//  Ekran kapanınca ya da uygulama arka plana geçince canlı koşu (defter +
//  tahta) diske yazılır; ekran yeniden açılınca kaldığı yerden sürer. Yeni
//  koşu başlatılırsa sunucu yarım kosuyu ödülsüz kapatır (`ABANDONED`).
//

import FirebaseAuth
import Foundation
import Observation
import SpriteKit
import SwiftUI

@MainActor
@Observable
final class SKBtcFallOyunu: SKBtcFallSahneDinleyici {
    enum Asama: Equatable { case bekliyor, basliyor, canli, gonderiliyor, bitti }

    private(set) var asama: Asama = .bekliyor
    /// Defter GÖZLENMEZ (her olay bütün ekranı geçersiz kılardı — perf ölçümü
    /// 2026-10-01): ekranın okuduğu sayılar aşağıda ayrı ayrı aynalanır, her
    /// görünüm yalnız okuduğu sayı değişince çizilir.
    @ObservationIgnored private(set) var defter: SKBtcFallDefter? { didSet { aynala() } }
    private(set) var puan = 0
    private(set) var birlesme = 0
    private(set) var dusus = 0
    private(set) var enYuksek = 0
    private(set) var kullanilanGuc: [SKBtcFallGucu: Int] = [:]
    private(set) var defterVar = false
    private(set) var stok: [SKBtcFallGucu: Int] = [:]
    private(set) var sonuc: SKBtcFallSonucDTO?
    private(set) var bitisHatasi: SKBtcFallHata?
    private(set) var baslatmaHatasi: SKBtcFallHata?
    /// HUD'un sayacı — uçan puan skora varınca ilerler (Unity `GameHud`).
    private(set) var gosterilenPuan = 0
    private(set) var puanVurusu = 0
    private(set) var eldekiKademe: Int?
    private(set) var siradakiKademe: Int?
    private(set) var secilenGuc: SKBtcFallGucu?
    /// Gücün son kullanım anı (duvar saati) — bekleme halkası buradan.
    private(set) var gucAni: [SKBtcFallGucu: Date] = [:]
    /// Bekleme bitince artar — tuşu yeniden açan tek yeniden çizim.
    private(set) var beklemeSayaci = 0
    /// Kutu taştı mı, dışarı mı düştü.
    private(set) var disariDustu = false
    /// Koşuyu oyuncu END RUN ile bitirdi.
    private(set) var oyuncuBitirdi = false
    /// Bu cihazda sunucunun saydığı en iyi skor.
    private(set) var enIyi = 0
    private(set) var cikisSoruluyor = false

    @ObservationIgnored private(set) lazy var sahne: SKBtcFallSahnesi = {
        let s = SKBtcFallSahnesi(dunya: SKBtcFallDunya(oran: SKBtcFallDunya.cihazOrani))
        s.dinleyici = self
        s.eldekiKademe = { [weak self] in self?.defter?.eldekiKademe ?? 1 }
        return s
    }()
    @ObservationIgnored private var acik = false

    /// Defterin ekrana giden sayıları — yalnız DEĞİŞENİ yazar (gözlem değişmeyende tetiklenmez).
    private func aynala() {
        let d = defter
        if puan != (d?.onizleme ?? 0) { puan = d?.onizleme ?? 0 }
        if birlesme != (d?.birlesmeSayisi ?? 0) { birlesme = d?.birlesmeSayisi ?? 0 }
        if dusus != (d?.dususSayisi ?? 0) { dusus = d?.dususSayisi ?? 0 }
        if enYuksek != (d?.enYuksek ?? 0) { enYuksek = d?.enYuksek ?? 0 }
        for g in SKBtcFallGucu.allCases {
            let n = d?.kullanilan(g) ?? 0
            if kullanilanGuc[g] != n { kullanilanGuc[g] = n }
        }
        if defterVar != (d != nil) { defterVar = d != nil }
    }
    /// X97 #9: sunucu «modül kapalı» dediyse START açık görünmez, sebep satırı yerinde kalır.
    /// Kapı önceden bilinemez (`/start` tek uç, GET yok); ekrana yeniden giriş yeniden sorar.
    var baslatilabilir: Bool {
        SKM3Istemci.istenebilir && asama != .basliyor && asama != .gonderiliyor && baslatmaHatasi != .modulKapali
    }

    // ── Yaşam döngüsü ─────────────────────────────────────────────────────

    func ac() {
        guard !acik else { return }
        acik = true
        SKBtcFallSesi.ortak.hazirla()
        enIyi = SKBtcFallKayit.enIyi()
        if asama == .bekliyor, let k = SKBtcFallKayit.kosuyuOku() {
            geriYukle(k)
        }
        Task { await gonderilmemisiDene() }
    }

    func kapat() {
        guard acik else { return }
        acik = false
        sakla()
    }

    /// Arka plan / ekran kapanışı: canlı koşu diske (Unity `OnApplicationPause`).
    func sakla() {
        guard asama == .canli, let d = defter else { return }
        SKBtcFallKayit.kosuyuYaz(.init(defter: d, toplar: sahne.kayit(), stok: stokSozlugu))
    }

    private var stokSozlugu: [String: Int] {
        Dictionary(uniqueKeysWithValues: stok.map { ($0.key.rawValue, $0.value) })
    }

    private func geriYukle(_ k: SKBtcFallKayit.Kosu) {
        defter = k.defter
        stok = Dictionary(uniqueKeysWithValues: SKBtcFallGucu.allCases.map { ($0, k.stok[$0.rawValue] ?? 0) })
        gosterilenPuan = k.defter.onizleme
        sonuc = nil
        bitisHatasi = nil
        asama = .canli
        sahne.geriYukle(tohum: k.defter.tohum, toplar: k.toplar)
        sahneElDegisti()
    }

    // ── Başlat ────────────────────────────────────────────────────────────

    func basla() {
        guard baslatilabilir else { return }
        SKBtcFallKayit.kosuyuSil()
        asama = .basliyor
        baslatmaHatasi = nil
        Task {
            do {
                let s = try await SKBtcFallServisi.basla()
                defter = SKBtcFallDefter(oyunId: s.id, tohum: s.seed, baslangic: Date())
                stok = Dictionary(uniqueKeysWithValues: SKBtcFallGucu.allCases.map { ($0, s.stok($0)) })
                gucAni = [:]
                sonuc = nil
                bitisHatasi = nil
                disariDustu = false
                oyuncuBitirdi = false
                gosterilenPuan = 0
                SKBtcFallKayit.modulAcik = true
                asama = .canli
                sahne.basla(tohum: s.seed)
            } catch {
                baslatmaHatasi = SKBtcFallHata.sinifla(error)
                if baslatmaHatasi == .modulKapali { SKBtcFallKayit.modulAcik = false }
                asama = sonuc == nil && defter == nil ? .bekliyor : .bitti
            }
        }
    }

    // ── Güçler ────────────────────────────────────────────────────────────

    /// Stok sunucudan geldi mi (ilk `start`tan önce bilinmez).
    var stokBilinir: Bool { !stok.isEmpty }

    func kalanStok(_ g: SKBtcFallGucu) -> Int { max(0, (stok[g] ?? 0) - (kullanilanGuc[g] ?? 0)) }

    /// Beklemenin bitiş anı (duvar saati; sunucu da defterin `t`siyle ölçer).
    func beklemeBitisi(_ g: SKBtcFallGucu) -> Date? {
        guard let a = gucAni[g] else { return nil }
        let bitis = a.addingTimeInterval(Double(SKBtcFallKurali.gucBeklemeMs) / 1000 + 0.05)
        return bitis > Date() ? bitis : nil
    }

    func gucKullanilabilir(_ g: SKBtcFallGucu) -> Bool {
        _ = beklemeSayaci
        return asama == .canli && kalanStok(g) > 0 && beklemeBitisi(g) == nil
            && (secilenGuc == nil || secilenGuc == g)
    }

    /// Güç tuşu (Unity `PowerUpButton` → `PowerUpManager.SelectPowerUp`).
    /// Seçim açıkken aynı tuş seçimden vazgeçer.
    func gucTusu(_ g: SKBtcFallGucu) {
        if secilenGuc == g {
            sahne.secimiIptal()
            secilenGuc = nil
            return
        }
        guard gucKullanilabilir(g) else { return }
        sahne.gucSec(g)
        secilenGuc = sahne.secilenGuc
    }

    // ── Çıkış (Unity `LeavePanel`) ────────────────────────────────────────

    func cikisiSor(_ acik: Bool) { cikisSoruluyor = acik && asama == .canli }

    /// Koşuyu şimdi bitir: defter gönderilir, skor ödenir (Unity `QuitBtn` →
    /// `FinishGameInternal`).
    func simdiBitir() {
        cikisSoruluyor = false
        guard asama == .canli else { return }
        sahneBitti(disari: false, oyuncuBitirdi: true)
    }

    // ── Sahnenin bildirdikleri ────────────────────────────────────────────

    func sahneDusurdu(x: Double) {
        defter?.dusus(x: x)
        sahneElDegisti()
    }

    func sahneBirlesti(kademe: Int) {
        defter?.birlesme(kademe: kademe)
    }

    func sahneGucUyguladi(_ g: SKBtcFallGucu, kademe: Int?, adet: Int?) {
        defter?.guc(g, kademe: kademe, adet: adet)
        gucAni[g] = Date()
        secilenGuc = nil
        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(SKBtcFallKurali.gucBeklemeMs + 100))
            self?.beklemeSayaci += 1
        }
    }

    func sahnePuanVardi() {
        withAnimation(RDLMotion.honest(RDLMotion.settle, travel: false)) {
            gosterilenPuan = puan
        }
        puanVurusu += 1
        SKBtcFallSesi.ortak.skor()
    }

    func sahneElDegisti() {
        eldekiKademe = sahne.eldeki?.kademe
        siradakiKademe = defter.map { sahne.eldeki == nil ? $0.eldekiKademe : $0.siradakiKademe }
        secilenGuc = sahne.secilenGuc
    }

    func sahneBitti(disari: Bool) { sahneBitti(disari: disari, oyuncuBitirdi: false) }

    private func sahneBitti(disari: Bool, oyuncuBitirdi: Bool) {
        guard asama == .canli, let d = defter else { return }
        sahne.bitir()
        disariDustu = disari
        self.oyuncuBitirdi = oyuncuBitirdi
        secilenGuc = nil
        eldekiKademe = nil
        gosterilenPuan = d.onizleme
        SKBtcFallKayit.kosuyuSil()
        SKBtcFallKayit.gonderilmemisiYaz(d)
        gonder(d)
    }

    // ── Bitiş ─────────────────────────────────────────────────────────────

    private func gonder(_ d: SKBtcFallDefter) {
        asama = .gonderiliyor
        bitisHatasi = nil
        Task {
            do {
                let s = try await SKBtcFallServisi.bitir(d)
                sonucGeldi(s, defter: d)
            } catch {
                let h = SKBtcFallHata.sinifla(error)
                if h == .zatenBitti { SKBtcFallKayit.gonderilmemisiSil() }
                bitisHatasi = h
                asama = .bitti
            }
        }
    }

    private func sonucGeldi(_ s: SKBtcFallSonucDTO, defter d: SKBtcFallDefter) {
        SKBtcFallKayit.gonderilmemisiSil()
        sonuc = s
        if s.valid, let p = s.serverScore, p > enIyi {
            enIyi = p
            SKBtcFallKayit.enIyiYaz(p)
        }
        #if DEBUG
        print("[skBTC] bitiş status=\(s.status) valid=\(s.valid) sunucu=\(s.serverScore.map(String.init) ?? "—") onizleme=\(d.onizleme) void=\(s.voidReason ?? "—") düşüş=\(d.dususSayisi)/\(s.summary.drops) birleşme=\(d.birlesmeSayisi)/\(s.summary.merges) güç=\(s.summary.powers) esles=\(s.serverScore == d.onizleme ? "EVET" : "HAYIR")")
        #endif
        asama = .bitti
    }

    func bitisiYenidenGonder() {
        guard let d = defter ?? SKBtcFallKayit.gonderilmemisiOku() else { return }
        gonder(d)
    }

    /// Ekran açılışında: önceki koşunun gönderilemeyen bitişi.
    private func gonderilmemisiDene() async {
        guard asama == .bekliyor, SKM3Istemci.istenebilir, let d = SKBtcFallKayit.gonderilmemisiOku() else { return }
        defter = d
        gosterilenPuan = d.onizleme
        gonder(d)
    }

    /// Sonuçta önizleme ile sunucu skoru tuttu mu.
    var onizlemeEslesti: Bool? {
        guard let s = sonuc, s.valid, let p = s.serverScore, let d = defter else { return nil }
        return p == d.onizleme
    }
}

// MARK: - Kayıt (Application Support, hesap başına)

enum SKBtcFallKayit {
    // SÖZLEŞME: PAKET-İÇİ — bu JSON bir AĞ YANITI DEĞİLDİR: cihazın kendi diskindeki
    // BTC Fall kaydıdır (Application Support/BtcFall, hesap başına). Sunucuya giden
    // tek biçim `SKBtcFallOlay`ın dizi kodlamasıdır.
    struct Kosu: Codable {
        let defter: SKBtcFallDefter
        let toplar: [SKBtcFallTopKaydi]
        let stok: [String: Int]
    }

    private static var hesap: String { Auth.auth().currentUser?.uid ?? "anonim" }

    private static func url(_ ad: String) -> URL? {
        guard let kok = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        else { return nil }
        let klasor = kok.appendingPathComponent("BtcFall", isDirectory: true)
        try? FileManager.default.createDirectory(at: klasor, withIntermediateDirectories: true)
        return klasor.appendingPathComponent("\(ad)-\(hesap).json")
    }

    private static func yaz<T: Encodable>(_ v: T, _ ad: String) {
        guard let u = url(ad), let veri = try? JSONEncoder().encode(v) else { return }
        try? veri.write(to: u, options: .atomic)
    }

    private static func oku<T: Decodable>(_ ad: String) -> T? {
        guard let u = url(ad), let veri = try? Data(contentsOf: u) else { return nil }
        return try? JSONDecoder().decode(T.self, from: veri)
    }

    private static func sil(_ ad: String) {
        guard let u = url(ad) else { return }
        try? FileManager.default.removeItem(at: u)
    }

    static func kosuyuYaz(_ k: Kosu) { yaz(k, "kosu") }
    static func kosuyuOku() -> Kosu? { oku("kosu") }
    static func kosuyuSil() { sil("kosu") }
    static func gonderilmemisiYaz(_ d: SKBtcFallDefter) { yaz(d, "gonderilmedi") }
    static func gonderilmemisiOku() -> SKBtcFallDefter? { oku("gonderilmedi") }
    static func gonderilmemisiSil() { sil("gonderilmedi") }

    /// Hesabın küçük durumu (dosyada, hesap başına — UserDefaults değil:
    /// cihaz-global anahtar ikinci hesaba sızardı, `hesap_kapsam_guard`).
    // SÖZLEŞME: PAKET-İÇİ — bu JSON bir AĞ YANITI DEĞİLDİR: cihazın kendi diskindeki
    // BTC Fall kaydıdır (Application Support/BtcFall, hesap başına). Sunucuya giden
    // tek biçim `SKBtcFallOlay`ın dizi kodlamasıdır.
    private struct Durum: Codable {
        var enIyi = 0
        var modulAcik = false
    }

    private static var durum: Durum {
        get { oku("durum") ?? Durum() }
        set { yaz(newValue, "durum") }
    }

    /// Modül bu hesap için açık görüldü mü (Classic GamesHub kartının kapısı).
    static var modulAcik: Bool {
        get { durum.modulAcik }
        set { durum.modulAcik = newValue }
    }

    static func enIyi() -> Int { durum.enIyi }
    static func enIyiYaz(_ p: Int) { durum.enIyi = p }
}
