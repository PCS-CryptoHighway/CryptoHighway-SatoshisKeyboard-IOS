//
//  SKBtcFallSahnesi.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL SpriteKit sahnesi (I5-e)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  CH 1.3 BTC Fall'un (Unity MergeFall) oyun alanı, kurallar AYNEN:
//  `GameManager` · `SpawnManager` · `DropperController` · `MergeResolver` ·
//  `CapacitySensor` · `OutOfContainer` · `PowerUpManager` · `*PowerUpSO` ·
//  `FeedbackManager`/`CameraShaker` · `Particle` · `FloatingScoreText`.
//  Sayılar `SKBtcFallKurali` (sunucuyla ortak) + `SKBtcFallVarlik` (Unity
//  prefab/sahne ölçüleri) — bu dosya sayı uydurmaz.
//
//  ═══ FİZİK (K1, orkestra onayı 10-01) ═════════════════════════════════════
//  `SKPhysicsWorld` = Box2D ailesi; Unity'nin 2D fiziği de Box2D. 1 Unity
//  birimi = 1 m = 150 pt (PhysicsKit'in oranı) → yerçekimi −9,81 × 2 m/s²
//  (Unity `gravityScale 2`), kütle 2 × ölçek, sürtünme top 0,4 · duvar 0
//  (`SlipperyWall2D`) · taban 0,4, sekme 0, açısal sönüm 0,05, doğrusal 0,
//  sürekli çarpışma (Unity `m_CollisionDetection: 1`). SpriteKit'in sabit
//  adım ayarı yok: fizik kare başına adım atar (120 Hz). Notun "60 Hz fizik"
//  satırı bu motorla birebir kurulamaz — K1 kaydı.
//
//  ═══ DEFTERLE TEK GERÇEK ══════════════════════════════════════════════════
//  Her fiziksel olay olduğu ANDA deftere yazılır (VM'in `sahne…` çağrıları):
//  düşürme bırakıldığında, birleşme yeni kademe doğduğunda (Unity
//  `TriggerMergeSuccess` anı), güç uygulandığında. Güç, uçuştaki birleşme
//  bitmeden UYGULANMAZ (en çok 0,1 sn bekler): birleşen çift o anda kutuda
//  hem var hem yok sayılırdı ve DUST_SWEEP'in `n`i sunucunun sayımıyla
//  ayrışırdı (`CONSERVATION`).
//
//  ═══ PERF (notu §6) ═══════════════════════════════════════════════════════
//  `SKView` 120 Hz (`SKBtcFallGorunumu`), `ignoresSiblingOrder` (z = kademe → aynı dokular
//  birlikte çizilir), görünmezken `isPaused`. Kare başına ayırma yok:
//  sensör/kutu dışı denetimi düz döngü; gövde yeniden kurulumu yalnız doğum
//  tween'inde (0,25 sn). Ses `SKAudioNode` değil (`SKBtcFallSesi`).
//

import SpriteKit
import UIKit

/// Sahnenin VM'e bildirdikleri.
@MainActor
protocol SKBtcFallSahneDinleyici: AnyObject {
    func sahneDusurdu(x: Double)
    func sahneBirlesti(kademe: Int)
    func sahneGucUyguladi(_ g: SKBtcFallGucu, kademe: Int?, adet: Int?)
    /// Uçan puan skora vardı (Unity `GameHud.ScoreUpdate`).
    func sahnePuanVardi()
    func sahneBitti(disari: Bool)
    func sahneElDegisti()
}

// SÖZLEŞME: PAKET-İÇİ — bu JSON bir AĞ YANITI DEĞİLDİR: cihazın kendi diskindeki
// BTC Fall kaydıdır (Application Support/BtcFall, hesap başına). Sunucuya giden
// tek biçim `SKBtcFallOlay`ın dizi kodlamasıdır.
/// Kayıt/geri yükleme için tahtanın bir topu.
struct SKBtcFallTopKaydi: Codable, Equatable {
    let kademe: Int
    let x: Double, y: Double, aci: Double
    let vx: Double, vy: Double, w: Double
}

final class SKBtcFallSahnesi: SKScene, SKPhysicsContactDelegate {
    static let ptm: CGFloat = 150
    private static let topKategori: UInt32 = 1 << 0
    private static let duvarKategori: UInt32 = 1 << 1
    /// Unity `minCollisionVelocity` (taban 6; T2 prefab'ı 2).
    private static func sesEsigi(_ k: Int) -> CGFloat { k == 2 ? 2 : 6 }
    private static let dogumSuresi: TimeInterval = 0.25   // MergeItem spawnAnimDuration (prefab)
    private static let birlesmeSuresi: TimeInterval = 0.1 // MergeResolver mergeDuration
    private static let dusurucuDonus: TimeInterval = 0.2  // DropperController DelayedCall(0.2f)
    /// Kamera sarsıntısı eyleminin adı (SKAction anahtarı; UserDefaults değil).
    private static let sarsAnahtari = "kamera.sars"

    weak var dinleyici: SKBtcFallSahneDinleyici?
    /// Temanın metin rolü (`rdlMetin`) — kılavuz ve uçan puan bunu boyar. Unity
    /// beyazdı (koyu zemin); açık temada beyaz kaybolurdu (`kor_beyaz_guard`).
    private(set) var metinRengi: UIColor = SKBtcFallVarlik.kilavuzRengi
    let dunya: SKBtcFallDunya
    var hareketiAzalt = false

    // Oyun hâli
    private(set) var canli = false
    private var tohum = ""
    private var acilisKalan = 0, acilisIndeksi = 0
    private var acilisZamani: TimeInterval = 0
    private var yeniTopZamani: TimeInterval?
    private var dusurucuAcik = true
    private var dusurucuDonusZamani: TimeInterval?
    private var simT: TimeInterval = 0
    private var sonAn: TimeInterval?
    private(set) var eldeki: SKBtcFallTop?
    private var parmak: CGFloat?
    private var surukluyor = false
    private var sensorT: TimeInterval?
    private var tehlikeYanip: TimeInterval = 0
    private var birlesmeler: [(a: SKBtcFallTop, b: SKBtcFallTop, kalan: TimeInterval, merkez: CGPoint)] = []
    private(set) var toplar: [SKBtcFallTop] = []
    /// Güç seçimi (Unity `PowerUpManager`).
    private(set) var secilenGuc: SKBtcFallGucu?
    private var secilenler: [SKBtcFallTop] = []
    private var bekleyenGuc: (SKBtcFallGucu, [SKBtcFallTop])?
    /// Kademe sırası: Unity `nextTier` sırası yok — defterin `eldekiKademe`si.
    var eldekiKademe: () -> Int = { 1 }

    // Düğümler
    private let kok = SKNode()
    private let tehlike: SKSpriteNode
    private let kilavuz: SKSpriteNode
    private let kamera = SKCameraNode()

    init(dunya: SKBtcFallDunya) {
        self.dunya = dunya
        let p = Self.ptm
        tehlike = SKSpriteNode(color: SKBtcFallVarlik.tehlikeRengi,
                               size: CGSize(width: 2 * dunya.sensorYariG * p, height: 2 * dunya.sensorYariY * p))
        kilavuz = SKSpriteNode(texture: Self.kilavuzDokusu(), size: CGSize(width: 0.075 * p, height: 1))
        super.init(size: CGSize(width: dunya.pencereGenislik * p, height: dunya.pencereYukseklik * p))
        anchorPoint = CGPoint(x: 0.5, y: -SKBtcFallDunya.pencereAlt / dunya.pencereYukseklik)
        scaleMode = .aspectFit
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.81 * 2)
        physicsWorld.contactDelegate = self
        addChild(kok)
        addChild(kamera)
        camera = kamera
        kamera.position = CGPoint(x: 0, y: (SKBtcFallDunya.pencereAlt + SKBtcFallDunya.pencereUst) / 2 * p)
        kur()
    }

    required init?(coder: NSCoder) { fatalError("kod ile kurulur") }

    // MARK: - Kurulum

    private func kur() {
        let p = Self.ptm, d = dunya
        let kutu = SKSpriteNode(texture: SKBtcFallVarlik.kutu,
                                size: CGSize(width: d.kutuKirpG * p, height: d.kutuKirpY * p))
        kutu.position = CGPoint(x: -0.045 * 0.65 * d.sx * p, y: d.kutuKirpMerkezY * p)
        kutu.zPosition = 0
        kok.addChild(kutu)

        func duvar(_ merkez: CGPoint, _ boy: CGSize, surtunme: CGFloat) {
            let n = SKNode()
            n.position = CGPoint(x: merkez.x * p, y: merkez.y * p)
            let b = SKPhysicsBody(rectangleOf: CGSize(width: boy.width * p, height: boy.height * p))
            b.isDynamic = false
            b.friction = surtunme
            b.restitution = 0
            b.categoryBitMask = Self.duvarKategori
            b.collisionBitMask = Self.topKategori
            b.contactTestBitMask = Self.topKategori
            n.physicsBody = b
            kok.addChild(n)
        }
        let duvarY = (d.duvarUst + d.duvarAlt) / 2, duvarB = d.duvarUst - d.duvarAlt, duvarG = d.duvarDis - d.duvarIc
        duvar(CGPoint(x: -(d.duvarIc + duvarG / 2), y: duvarY), CGSize(width: duvarG, height: duvarB), surtunme: 0)
        duvar(CGPoint(x: d.duvarIc + duvarG / 2, y: duvarY), CGSize(width: duvarG, height: duvarB), surtunme: 0)
        duvar(CGPoint(x: 0, y: (d.tabanUst + d.tabanAlt) / 2),
              CGSize(width: 2 * d.tabanYari, height: d.tabanUst - d.tabanAlt), surtunme: 0.4)

        tehlike.position = CGPoint(x: 0, y: d.sensorY * p)
        tehlike.alpha = 0
        tehlike.zPosition = 5
        kok.addChild(tehlike)

        kilavuz.anchorPoint = CGPoint(x: 0.5, y: 1)
        kilavuz.colorBlendFactor = 1
        kilavuz.color = metinRengi
        kilavuz.zPosition = 6
        kilavuz.isHidden = true
        kok.addChild(kilavuz)

        let ust = SKSpriteNode(texture: SKBtcFallVarlik.ustCizgi,
                               size: CGSize(width: d.ustCizgiG * p, height: d.ustCizgiY * p))
        ust.position = CGPoint(x: 0, y: d.ustCizgiMerkezY * p)
        ust.zPosition = 40
        ust.alpha = 0.9
        kok.addChild(ust)
    }

    /// Kılavuz çizgisi: beyaz, üstte 0,55 → altta 0,2 opak (sahne değerleri).
    private static func kilavuzDokusu() -> SKTexture {
        let boy = CGSize(width: 2, height: 64)
        let r = UIGraphicsImageRenderer(size: boy)
        let img = r.image { c in
            let renk = SKBtcFallVarlik.kilavuzRengi
            let renkler = [renk.withAlphaComponent(0.55).cgColor, renk.withAlphaComponent(0.2).cgColor] as CFArray
            let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: renkler, locations: [0, 1])!
            c.cgContext.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: boy.height), options: [])
        }
        return SKTexture(image: img)
    }

    /// Seçim halkası (Unity `SelectionSprite`; sprite Unity paket varlığı,
    /// diskte yok → halka çizilir).
    static let halkaDokusu: SKTexture = {
        let boy = CGSize(width: 256, height: 256)
        let img = UIGraphicsImageRenderer(size: boy).image { c in
            c.cgContext.setStrokeColor(SKBtcFallVarlik.kilavuzRengi.cgColor)
            c.cgContext.setLineWidth(14)
            c.cgContext.strokeEllipse(in: CGRect(origin: .zero, size: boy).insetBy(dx: 9, dy: 9))
        }
        return SKTexture(image: img)
    }()

    static let parcacikDokusu: SKTexture = {
        let img = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).image { c in
            c.cgContext.setFillColor(SKBtcFallVarlik.kilavuzRengi.cgColor)
            c.cgContext.fillEllipse(in: CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        return SKTexture(image: img)
    }()

    /// Tema değişince (zemin + metin rolü) — yalnız fark varsa yazar.
    func temaUygula(zemin: UIColor, metin: UIColor) {
        if backgroundColor != zemin { backgroundColor = zemin }
        if metinRengi != metin {
            metinRengi = metin
            kilavuz.color = metin
        }
    }

    // MARK: - Koşu

    /// Yeni koşu: açılış dökümü + ilk top (Unity `SpawnManager.StartGame`).
    func basla(tohum: String) {
        temizle()
        self.tohum = tohum
        canli = true
        acilisKalan = SKBtcFallKurali.acilisSayisi
        acilisIndeksi = 0
        acilisZamani = 0
        eldekiniDogur()
    }

    /// Kayıttan geri yükleme (Unity `RestoreSavedBoard`).
    func geriYukle(tohum: String, toplar kayit: [SKBtcFallTopKaydi]) {
        temizle()
        self.tohum = tohum
        canli = true
        let p = Self.ptm
        for k in kayit {
            let t = SKBtcFallTop(kademe: k.kademe)
            t.position = CGPoint(x: k.x * p, y: k.y * p)
            t.zRotation = CGFloat(k.aci)
            kok.addChild(t)
            t.dinamikYap(dogumda: false)
            t.physicsBody?.velocity = CGVector(dx: k.vx, dy: k.vy)
            t.physicsBody?.angularVelocity = CGFloat(k.w)
            toplar.append(t)
        }
        eldekiniDogur()
    }

    /// Tahtanın kaydı. Uçuştaki birleşme önce TAMAMLANIR (defter ↔ tahta tek gerçek).
    func kayit() -> [SKBtcFallTopKaydi] {
        while !birlesmeler.isEmpty { birlesmeyiBitir(0) }
        let p = Self.ptm
        return toplar.filter { !$0.birlesiyor }.map { t in
            let v = t.physicsBody?.velocity ?? .zero
            return SKBtcFallTopKaydi(kademe: t.kademe, x: Double(t.position.x / p), y: Double(t.position.y / p),
                                     aci: Double(t.zRotation), vx: Double(v.dx), vy: Double(v.dy),
                                     w: Double(t.physicsBody?.angularVelocity ?? 0))
        }
    }

    func bitir() {
        canli = false
        eldeki?.removeFromParent()
        eldeki = nil
        surukluyor = false
        secimiKapat()
        kilavuz.isHidden = true
    }

    private func temizle() {
        for t in toplar { t.removeFromParent() }
        toplar.removeAll()
        eldeki?.removeFromParent()
        eldeki = nil
        birlesmeler.removeAll()
        secilenler.removeAll()
        secilenGuc = nil
        bekleyenGuc = nil
        sensorT = nil
        yeniTopZamani = nil
        dusurucuAcik = true
        dusurucuDonusZamani = nil
        tehlike.alpha = 0
        kok.enumerateChildNodes(withName: "parcacik") { n, _ in n.removeFromParent() }
    }

    // MARK: - Dokunuş (Unity `DropperController.Update` · `PowerUpManager.HandleInput`)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let d = touches.first?.location(in: self) else { return }
        if secilenGuc != nil { secimeDokun(d); return }
        parmak = d.x
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard secilenGuc == nil, let d = touches.first?.location(in: self) else { return }
        parmak = d.x
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        parmak = nil
        if surukluyor { birak() }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        parmak = nil
        surukluyor = false
    }

    /// Eldeki topu `x` (pt) noktasına taşır — dokunuş ve VoiceOver/prob aynı yolu kullanır.
    func eldekiniTasi(_ x: CGFloat) {
        guard let e = eldeki else { return }
        let r = SKBtcFallVarlik.spriteYaricapi(e.kademe) * Self.ptm
        let sinir = dunya.dogumUc * Self.ptm
        e.position.x = min(sinir - r, max(-sinir + r, x))
    }

    /// Eldeki topu bırakır (Unity `DropCurrentItem`).
    func birak() {
        surukluyor = false
        guard canli, dusurucuAcik, let e = eldeki else { return }
        eldeki = nil
        e.dinamikYap(dogumda: e.dogumKalan > 0)
        toplar.append(e)
        dinleyici?.sahneDusurdu(x: dunya.defterX(e.position.x / Self.ptm))
        yeniTopZamani = simT + Double(SKBtcFallKurali.dusmeAraligiMs) / 1000
        kilavuz.isHidden = true
        dinleyici?.sahneElDegisti()
    }

    var eldekiX: CGFloat? { eldeki?.position.x }
    var eldekiSinir: ClosedRange<CGFloat> {
        let r = SKBtcFallVarlik.spriteYaricapi(eldeki?.kademe ?? 1) * Self.ptm
        let s = dunya.dogumUc * Self.ptm
        return (-s + r)...(s - r)
    }

    var birakilabilir: Bool { canli && dusurucuAcik && eldeki != nil }

    // MARK: - Güçler (Unity `PowerUpManager` + `*PowerUpSO`)

    /// Seçim modunu açar; hedefsiz güç (DUST_SWEEP) hemen uygulanır.
    func gucSec(_ g: SKBtcFallGucu) {
        guard canli, secilenGuc == nil, bekleyenGuc == nil else { return }
        let gerekli = Self.hedefSayisi(g)
        if gerekli == 0 {
            uygula(g, [])
            return
        }
        secilenGuc = g
        secilenler = []
        dusurucuAcik = false
        dusurucuDonusZamani = nil
        kilavuz.isHidden = true
        surukluyor = false
        for t in toplar where t.secilebilir { t.halkaGoster(true, hareketiAzalt: hareketiAzalt) }
    }

    /// Seçimden vazgeç (Unity'de tuş yok; seçilecek top kalmayınca oyuncu takılı kalmasın).
    func secimiIptal() {
        guard secilenGuc != nil else { return }
        secimiKapat()
        dusurucuyuGeriAc()
    }

    static func hedefSayisi(_ g: SKBtcFallGucu) -> Int {
        switch g {
        case .tokenBurn, .pumpIt: return 1
        case .p2pSwap: return 2
        case .dustSweep: return 0
        }
    }

    /// Seçim modunda dokunulan nokta (pt). Unity: çarpıştırıcı yarıçapında,
    /// bırakılmış, birleşmeyen, tepe olmayan top.
    @discardableResult
    func secimeDokun(_ n: CGPoint) -> Bool {
        guard let g = secilenGuc else { return false }
        let hit = toplar.first { t in
            t.secilebilir && !secilenler.contains(t)
                && hypot(t.position.x - n.x, t.position.y - n.y) <= SKBtcFallVarlik.yaricap(t.kademe) * Self.ptm
        }
        guard let hit else { return false }
        secilenler.append(hit)
        hit.secildi()
        if secilenler.count >= Self.hedefSayisi(g) {
            let hedefler = secilenler
            secimiKapat()
            uygula(g, hedefler)
        }
        return true
    }

    /// Henüz seçilmemiş, seçilebilir topların ŞU ANKİ konumları (prob).
    var secilebilirler: [(kademe: Int, konum: CGPoint)] {
        toplar.filter { $0.secilebilir && !secilenler.contains($0) }.map { ($0.kademe, $0.position) }
    }

    private func secimiKapat() {
        secilenGuc = nil
        secilenler = []
        for t in toplar { t.halkaGoster(false, hareketiAzalt: hareketiAzalt) }
    }

    private func uygula(_ g: SKBtcFallGucu, _ hedefler: [SKBtcFallTop]) {
        if !birlesmeler.isEmpty {
            bekleyenGuc = (g, hedefler)
            return
        }
        bekleyenGuc = nil
        switch g {
        case .tokenBurn:
            guard let t = hedefler.first, toplar.contains(t), t.kademe < SKBtcFallKurali.tepeKademe else { break }
            kaldir(t)
            patlat(kademe: t.kademe, konum: t.position)
            dinleyici?.sahneGucUyguladi(g, kademe: t.kademe, adet: nil)
            puanUcur(SKBtcFallKurali.kademePuani(t.kademe + 1), t.position, kademe: t.kademe + 1)
        case .pumpIt:
            guard let t = hedefler.first, toplar.contains(t), t.kademe < SKBtcFallKurali.tepeKademe else { break }
            let yer = t.position
            kaldir(t)
            dogur(kademe: t.kademe + 1, konum: yer)
            dinleyici?.sahneGucUyguladi(g, kademe: t.kademe, adet: nil)
            puanUcur(SKBtcFallKurali.kademePuani(t.kademe + 1), yer, kademe: t.kademe + 1)
        case .p2pSwap:
            guard hedefler.count == 2, toplar.contains(hedefler[0]), toplar.contains(hedefler[1]) else { break }
            let (a, b) = (hedefler[0], hedefler[1])
            (a.position, b.position) = (b.position, a.position)
            dinleyici?.sahneGucUyguladi(g, kademe: nil, adet: nil)
        case .dustSweep:
            let bosta = toplar.filter { !$0.birlesiyor }
            if let enAz = bosta.map(\.kademe).min() {
                var n = 0
                if enAz < SKBtcFallKurali.tepeKademe {
                    for t in bosta where t.kademe == enAz {
                        kaldir(t)
                        patlat(kademe: t.kademe, konum: t.position)
                        puanUcur(SKBtcFallKurali.kademePuani(t.kademe + 1), t.position, kademe: t.kademe + 1)
                        n += 1
                    }
                }
                dinleyici?.sahneGucUyguladi(g, kademe: enAz, adet: n)
            } else {
                dinleyici?.sahneGucUyguladi(g, kademe: nil, adet: nil)
            }
        }
        dusurucuyuGeriAc()
    }

    private func dusurucuyuGeriAc() {
        dusurucuDonusZamani = simT + Self.dusurucuDonus
    }

    // MARK: - Kare

    override func update(_ currentTime: TimeInterval) {
        let dt = min(0.1, max(0, currentTime - (sonAn ?? currentTime)))
        sonAn = currentTime
        sonDt = dt
        #if DEBUG
        olcer.kare(dt: dt, an: CACurrentMediaTime(), toplar: toplar.count)
        defer { olcer.updateBitti(CACurrentMediaTime()) }
        #endif
        guard canli else { return }
        simT += dt

        if let z = dusurucuDonusZamani, simT >= z {
            dusurucuAcik = true
            dusurucuDonusZamani = nil
        }

        // Açılış dökümü: 0,02 sn arayla 12 top, alan sınırlarında tohumlu konum.
        if acilisKalan > 0 {
            acilisZamani -= dt
            while acilisKalan > 0 && acilisZamani <= 0 {
                let k = SKBtcFallKurali.acilisKademesi(tohum: tohum, indeks: acilisIndeksi)
                let h = SKHash.tohum("\(tohum):btc-fall:pos")
                let ux = SKHash.birim(h, acilisIndeksi * 3), uy = SKHash.birim(h, acilisIndeksi * 3 + 1)
                let ua = SKHash.birim(h, acilisIndeksi * 3 + 2)
                let x = dunya.alanMinX + (dunya.alanMaxX - dunya.alanMinX) * CGFloat(ux)
                let y = dunya.alanMinY + (dunya.alanMaxY - dunya.alanMinY) * CGFloat(uy)
                let t = SKBtcFallTop(kademe: k)
                t.position = CGPoint(x: x * Self.ptm, y: y * Self.ptm)
                t.zRotation = CGFloat(ua) * 2 * .pi
                kok.addChild(t)
                t.dogumBaslat()
                t.dinamikYap(dogumda: true)
                toplar.append(t)
                acilisIndeksi += 1
                acilisKalan -= 1
                acilisZamani += Double(SKBtcFallKurali.acilisAdimMs) / 1000
            }
        }

        if let z = yeniTopZamani, simT >= z {
            yeniTopZamani = nil
            eldekiniDogur()
        }

        // Doğum tween'i (0,25 sn OutBack) — çarpıştırıcı sprite'la büyür (Unity ölçeği).
        for t in toplar where t.dogumKalan > 0 { t.dogumIlerle(dt, sure: Self.dogumSuresi) }
        if let e = eldeki, e.dogumKalan > 0 { e.dogumIlerle(dt, sure: Self.dogumSuresi) }

        // Birleşmeler: 0,1 sn InBack küçül + merkeze kay, sonra üst kademe doğar.
        if !birlesmeler.isEmpty {
            for j in birlesmeler.indices.reversed() {
                birlesmeler[j].kalan -= dt
                let b = birlesmeler[j]
                let k = 1 - max(0, b.kalan) / Self.birlesmeSuresi
                let e = Self.inBack(k)
                for t in [b.a, b.b] {
                    t.setScale(max(0, 1 - e))
                    t.position = CGPoint(x: t.birlesmeBas.x + (b.merkez.x - t.birlesmeBas.x) * e,
                                         y: t.birlesmeBas.y + (b.merkez.y - t.birlesmeBas.y) * e)
                }
                if b.kalan <= 0 { birlesmeyiBitir(j) }
            }
            if birlesmeler.isEmpty, let (g, h) = bekleyenGuc { uygula(g, h) }
        }

        // Eldeki top parmağı izler (Unity: buton basılıyken).
        if let x = parmak, dusurucuAcik, eldeki != nil {
            surukluyor = true
            eldekiniTasi(x)
        }
        kilavuzuCiz()
        if secilenGuc != nil { for t in toplar { t.nabiz(simT) } }
    }

    override func didSimulatePhysics() {
        #if DEBUG
        olcer.fizikBitti(CACurrentMediaTime())
        #endif
        guard canli else { return }
        // Kapasite sensörü: 0,2 sn bekleme + 2 sn tehlike; bölge boşalınca sıfır.
        let d = dunya, p = Self.ptm
        var bolgede = false
        var disari = false
        for t in toplar where !t.birlesiyor {
            let r = SKBtcFallVarlik.yaricap(t.kademe) * t.xScale * p
            let qx = min(max(t.position.x, -d.sensorYariG * p), d.sensorYariG * p)
            let qy = min(max(t.position.y, (d.sensorY - d.sensorYariY) * p), (d.sensorY + d.sensorYariY) * p)
            let dx = t.position.x - qx, dy = t.position.y - qy
            if dx * dx + dy * dy < r * r { bolgede = true }
            if t.position.y - r <= d.disariUst * p { disari = true }
        }
        if disari {
            dinleyici?.sahneBitti(disari: true)
            return
        }
        let bekleme = Double(SKBtcFallKurali.tehlikeBeklemeMs) / 1000
        let sure = Double(SKBtcFallKurali.tehlikeMs) / 1000
        if bolgede {
            let simdi = (sensorT ?? 0) + sonDt
            sensorT = simdi
            if simdi >= bekleme + sure {
                dinleyici?.sahneBitti(disari: false)
                return
            }
        } else {
            sensorT = nil
        }
        tehlikeyiCiz()
    }

    private var sonDt: TimeInterval = 0
    #if DEBUG
    private var olcer = SKBtcFallKareOlcer()
    #endif

    /// 0…1 — sensörün 2 sn sayacı (0,2 sn bekleme sonrası).
    var tehlikeIlerlemesi: CGFloat {
        guard let s = sensorT else { return 0 }
        let bekleme = Double(SKBtcFallKurali.tehlikeBeklemeMs) / 1000
        return CGFloat(min(1, max(0, (s - bekleme) / (Double(SKBtcFallKurali.tehlikeMs) / 1000))))
    }

    /// Tehlike çizgisi: şeffaf → kırmızı; %60'tan sonra 15 Hz'lik ping-pong yanıp sönme.
    private func tehlikeyiCiz() {
        let ilerleme = tehlikeIlerlemesi
        if ilerleme <= 0 {
            if tehlike.alpha != 0 { tehlike.alpha = 0 }
            tehlikeYanip = 0
            return
        }
        var a = ilerleme
        if ilerleme > 0.6 {
            tehlikeYanip += sonDt
            let ping = abs((tehlikeYanip * 15).truncatingRemainder(dividingBy: 2) - 1)
            a = (0.2 + (0.8 - 0.2) * CGFloat(ping)) / 0.8
        }
        tehlike.alpha = a
    }

    /// Kılavuz: eldeki topun altından ilk yüzeye (top · taban · duvar).
    private func kilavuzuCiz() {
        guard let e = eldeki, dusurucuAcik else {
            kilavuz.isHidden = true
            return
        }
        let p = Self.ptm
        let bas = e.position.y - SKBtcFallVarlik.spriteYaricapi(e.kademe) * e.xScale * p
        var son = bas - 50 * p
        let x = e.position.x
        if abs(x) <= dunya.tabanYari * p { son = max(son, dunya.tabanUst * p) }
        if abs(x) >= dunya.duvarIc * p, abs(x) <= dunya.duvarDis * p { son = max(son, dunya.duvarUst * p) }
        for t in toplar where !t.birlesiyor {
            let r = SKBtcFallVarlik.yaricap(t.kademe) * t.xScale * p
            let dx = x - t.position.x
            guard abs(dx) <= r else { continue }
            let ust = t.position.y + (r * r - dx * dx).squareRoot()
            if ust <= bas { son = max(son, ust) }
        }
        kilavuz.isHidden = false
        kilavuz.position = CGPoint(x: x, y: bas)
        kilavuz.size.height = max(1, bas - son)
    }

    // MARK: - Temas (Unity `MergeItem.OnCollisionEnter2D`)

    func didBegin(_ contact: SKPhysicsContact) {
        let a = contact.bodyA.node as? SKBtcFallTop
        let b = contact.bodyB.node as? SKBtcFallTop
        // Ses: göreli hız ≥ topun eşiği (m/s). Unity'nin 0,2 sn bekleme alanı
        // kodda hiç güncellenmiyor (`lastAudioTime` yazılmaz) → bekleme YOK.
        let va = contact.bodyA.velocity, vb = contact.bodyB.velocity
        let goreli = hypot(va.dx - vb.dx, va.dy - vb.dy) / Self.ptm
        if let t = a ?? b, goreli >= Self.sesEsigi(t.kademe) { SKBtcFallSesi.ortak.carpisma() }
        guard canli, let a, let b, a.kademe == b.kademe, a.kademe < SKBtcFallKurali.tepeKademe,
              !a.birlesiyor, !b.birlesiyor, a.physicsBody != nil, b.physicsBody != nil else { return }
        birlesmeyiBaslat(a, b)
    }

    private func birlesmeyiBaslat(_ a: SKBtcFallTop, _ b: SKBtcFallTop) {
        for t in [a, b] {
            t.birlesiyor = true
            t.birlesmeBas = t.position
            t.physicsBody = nil
            t.halkaGoster(false, hareketiAzalt: hareketiAzalt)
        }
        if let i = secilenler.firstIndex(of: a) { secilenler.remove(at: i) }
        if let i = secilenler.firstIndex(of: b) { secilenler.remove(at: i) }
        let merkez = CGPoint(x: (a.position.x + b.position.x) / 2, y: (a.position.y + b.position.y) / 2)
        birlesmeler.append((a, b, Self.birlesmeSuresi, merkez))
    }

    private func birlesmeyiBitir(_ j: Int) {
        let b = birlesmeler.remove(at: j)
        kaldir(b.a)
        kaldir(b.b)
        let yeni = b.a.kademe + 1
        dogur(kademe: yeni, konum: b.merkez)
        dinleyici?.sahneBirlesti(kademe: b.a.kademe)
        SKBtcFallSesi.ortak.birlesme()
        puanUcur(SKBtcFallKurali.kademePuani(yeni), b.merkez, kademe: yeni)
    }

    // MARK: - Doğum · kaldırma · efekt

    private func eldekiniDogur() {
        guard canli, eldeki == nil else { return }
        let t = SKBtcFallTop(kademe: eldekiKademe())
        t.position = CGPoint(x: 0, y: dunya.dogumY * Self.ptm)
        t.zPosition = 30
        kok.addChild(t)
        t.dogumBaslat()
        eldeki = t
        if let x = parmak { eldekiniTasi(x) }
        dinleyici?.sahneElDegisti()
    }

    /// Üst kademe doğar (Unity `SpwanNextTierItem`): parçacık + dinamik + 0,25 sn büyüme.
    private func dogur(kademe: Int, konum: CGPoint) {
        let t = SKBtcFallTop(kademe: kademe)
        t.position = konum
        kok.addChild(t)
        t.dogumBaslat()
        t.dinamikYap(dogumda: true)
        if secilenGuc != nil, t.secilebilir { t.halkaGoster(true, hareketiAzalt: hareketiAzalt) }
        toplar.append(t)
        patlat(kademe: kademe, konum: konum)
    }

    private func kaldir(_ t: SKBtcFallTop) {
        if let i = toplar.firstIndex(of: t) { toplar.remove(at: i) }
        if let i = secilenler.firstIndex(of: t) { secilenler.remove(at: i) }
        t.removeFromParent()
    }

    /// Parçacık patlaması (Unity `Particle.Play`): adet clamp(10 × ölçek, 10, 40),
    /// boy 0,15–0,3 × ölçek, kaynak yarıçapı 0,4 × ölçek, renk tierColor × 1,2.
    private func patlat(kademe: Int, konum: CGPoint) {
        let s = SKBtcFallVarlik.olcek[SKBtcFallVarlik.i(kademe)], p = Self.ptm
        let e = SKEmitterNode()
        e.name = "parcacik"
        e.particleTexture = Self.parcacikDokusu
        let adet = Int(min(40, max(10, (10 * s).rounded())))
        e.numParticlesToEmit = adet
        e.particleBirthRate = CGFloat(adet) * 1000
        e.particleLifetime = 0.6
        e.particleSpeed = 3.75 * p
        e.particleSpeedRange = 2.5 * p
        e.emissionAngleRange = 2 * .pi
        e.particlePositionRange = CGVector(dx: 0.8 * s * p, dy: 0.8 * s * p)
        e.particleScale = 0.225 * s * p / 16
        e.particleScaleRange = 0.15 * s * p / 16
        e.particleScaleSpeed = -0.225 * s * p / 16 / 0.6
        e.particleAlphaSpeed = -1 / 0.6
        e.yAcceleration = -6 * p
        let r = SKBtcFallVarlik.renk(kademe)
        var (rr, gg, bb, aa) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        r.getRed(&rr, green: &gg, blue: &bb, alpha: &aa)
        e.particleColor = UIColor(red: min(1, rr * 1.2), green: min(1, gg * 1.2), blue: min(1, bb * 1.2), alpha: aa)
        e.particleColorBlendFactor = 1
        e.position = konum
        e.zPosition = 50
        kok.addChild(e)
        e.run(.sequence([.wait(forDuration: 0.8), .removeFromParent()]))
    }

    /// Uçan puan (Unity `FloatingScoreText`): ±30 px sapma, 0,3 sn OutBack büyü,
    /// 0,8 sn InBack skora uç, 0,2 sn sön → skor sayacı. + kamera sarsıntısı.
    private func puanUcur(_ puan: Int, _ konum: CGPoint, kademe: Int) {
        guard puan > 0 else { return }
        sars(yogunluk: CGFloat(kademe) / 10)
        // Düz `text` + yazı adı: `attributedText` her etikette metni yeniden dizip
        // ölçüyordu (perf ölçümü 2026-10-01, birleşme başına bir etiket).
        let l = SKLabelNode(fontNamed: Self.puanYaziAdi)
        l.fontSize = 0.42 * Self.ptm
        l.fontColor = metinRengi
        l.text = "+\(puan)"
        l.verticalAlignmentMode = .center
        let h = 30 / max(1, (view?.bounds.height ?? 600)) * size.height
        l.position = CGPoint(x: konum.x + CGFloat.random(in: -h...h), y: konum.y + CGFloat.random(in: -h...h))
        l.zPosition = 60
        l.setScale(0)
        kok.addChild(l)
        let hedef = CGPoint(x: -size.width * 0.38, y: (SKBtcFallDunya.pencereUst - 0.2) * Self.ptm)
        let buyu = SKAction.scale(to: 1, duration: 0.3)
        buyu.timingFunction = { Float(Self.outBack(CGFloat($0))) }
        let uc = SKAction.move(to: hedef, duration: 0.8)
        uc.timingFunction = { Float(Self.inBack(CGFloat($0))) }
        l.run(.sequence([
            .group([buyu, uc]),
            .scale(to: 0, duration: 0.2),
            .run { [weak self] in self?.dinleyici?.sahnePuanVardi() },
            .removeFromParent(),
        ]))
    }

    private static let puanYaziAdi = puanYazisi(20).fontName

    static func puanYazisi(_ boy: CGFloat) -> UIFont {
        switch TemaYonetici.yazi.govde {
        case .sfMono: return .monospacedDigitSystemFont(ofSize: boy, weight: .bold)
        case .inter: return UIFont(name: "Inter18pt-Bold", size: boy) ?? .systemFont(ofSize: boy, weight: .bold)
        case .sistem: return .systemFont(ofSize: boy, weight: .bold)
        }
    }

    /// Kamera sarsıntısı (Unity `CameraShaker`: süre 0,15 + 0,2·i, konum 0,25·i,
    /// dönüş 2,5·i·0,5°, titreşim 15, sönerek). Hareketi azalt açıksa yok.
    private func sars(yogunluk i: CGFloat) {
        guard !hareketiAzalt else { return }
        let sure = 0.15 + 0.2 * i
        let guc = 0.25 * i * Self.ptm, donus = 2.5 * i * 0.5 * .pi / 180
        let merkez = CGPoint(x: 0, y: (SKBtcFallDunya.pencereAlt + SKBtcFallDunya.pencereUst) / 2 * Self.ptm)
        kamera.removeAction(forKey: Self.sarsAnahtari)
        kamera.position = merkez
        kamera.zRotation = 0
        let adim = sure / 15
        var dizi: [SKAction] = []
        for n in 0..<15 {
            let sonum = 1 - CGFloat(n) / 15
            let hedef = CGPoint(x: merkez.x + CGFloat.random(in: -guc...guc) * sonum,
                                y: merkez.y + CGFloat.random(in: -guc...guc) * sonum)
            dizi.append(.group([.move(to: hedef, duration: adim),
                                .rotate(toAngle: CGFloat.random(in: -donus...donus) * sonum, duration: adim)]))
        }
        dizi.append(.group([.move(to: merkez, duration: adim), .rotate(toAngle: 0, duration: adim)]))
        kamera.run(.sequence(dizi), withKey: Self.sarsAnahtari)
    }

    static func outBack(_ t: CGFloat) -> CGFloat {
        let c1: CGFloat = 1.70158, c3 = c1 + 1, x = min(1, max(0, t)) - 1
        return 1 + c3 * x * x * x + c1 * x * x
    }

    static func inBack(_ t: CGFloat) -> CGFloat {
        let c1: CGFloat = 1.70158, c3 = c1 + 1, x = min(1, max(0, t))
        return c3 * x * x * x - c1 * x * x
    }
}

// MARK: - Top

final class SKBtcFallTop: SKSpriteNode {
    let kademe: Int
    var birlesiyor = false
    var birlesmeBas: CGPoint = .zero
    private(set) var dogumKalan: TimeInterval = 0
    private var govdeOlcegi: CGFloat = 0
    private var halka: SKSpriteNode?
    private var nabizli = false

    init(kademe: Int) {
        self.kademe = kademe
        let boy = SKBtcFallVarlik.cizimBoyu(kademe) * SKBtcFallSahnesi.ptm
        super.init(texture: SKBtcFallVarlik.dokular[SKBtcFallVarlik.i(kademe)], color: .clear,
                   size: CGSize(width: boy, height: boy))
        zPosition = 10 + CGFloat(kademe)
    }

    required init?(coder: NSCoder) { fatalError("kod ile kurulur") }

    /// Bırakılmış, birleşmeyen, tepe olmayan (Unity `!IsItemBehind && !IsMaxTier`).
    var secilebilir: Bool { physicsBody != nil && !birlesiyor && kademe < SKBtcFallKurali.tepeKademe }

    func dogumBaslat() {
        dogumKalan = 0.25
        setScale(0.0001)
    }

    func dogumIlerle(_ dt: TimeInterval, sure: TimeInterval) {
        dogumKalan = max(0, dogumKalan - dt)
        let s = max(0.0001, SKBtcFallSahnesi.outBack(CGFloat(1 - dogumKalan / sure)))
        setScale(s)
        // Çarpıştırıcı sprite'la büyür (Unity ölçeği), ama her karede değil:
        // ölçek %8 değiştikçe ve son karede (gövde kurulumu temas listesini
        // sıfırlar — her karede kurmak birleşme/ses temaslarını çoğaltıyordu).
        if physicsBody != nil, dogumKalan == 0 || abs(s - govdeOlcegi) >= 0.08 { govdeKur(olcek: s) }
    }

    /// Dinamik gövde (Unity `DropItem`).
    func dinamikYap(dogumda: Bool) {
        govdeKur(olcek: dogumda ? max(0.0001, xScale) : 1)
    }

    private func govdeKur(olcek: CGFloat) {
        govdeOlcegi = olcek
        let eski = physicsBody
        let b = SKPhysicsBody(circleOfRadius: max(0.5, SKBtcFallVarlik.yaricap(kademe) * SKBtcFallSahnesi.ptm * olcek))
        b.mass = SKBtcFallVarlik.kutle(kademe)
        b.friction = 0.4
        b.restitution = 0
        b.linearDamping = 0
        b.angularDamping = 0.05
        b.usesPreciseCollisionDetection = true
        b.allowsRotation = true
        b.categoryBitMask = 1 << 0
        b.collisionBitMask = (1 << 0) | (1 << 1)
        b.contactTestBitMask = (1 << 0) | (1 << 1)
        if let eski {
            b.velocity = eski.velocity
            b.angularVelocity = eski.angularVelocity
        }
        physicsBody = b
    }

    /// Seçim halkası: 1,6 × çarpıştırıcı, arkada, 0,98 ↔ 1,02 / 0,4 sn nabız.
    func halkaGoster(_ acik: Bool, hareketiAzalt: Bool) {
        halka?.removeFromParent()
        halka = nil
        guard acik, secilebilir else { return }
        let r = SKBtcFallVarlik.yaricap(kademe) * 1.6 * SKBtcFallSahnesi.ptm
        let h = SKSpriteNode(texture: SKBtcFallSahnesi.halkaDokusu, size: CGSize(width: 2 * r, height: 2 * r))
        h.color = SKBtcFallVarlik.secimRengi
        h.colorBlendFactor = 1
        h.zPosition = -0.5
        addChild(h)
        nabizli = !hareketiAzalt
        halka = h
    }

    /// Nabız: 0,98 ↔ 1,02, 0,4 sn InOutSine yoyo (Unity `PlayPulseAnimation`).
    /// Sahnenin kendi karesinden sürülür (sonsuz eylem yok; `SKView` durunca durur).
    func nabiz(_ t: TimeInterval) {
        guard nabizli, let h = halka else { return }
        let faz = (t / 0.4).truncatingRemainder(dividingBy: 2)
        let k = faz < 1 ? faz : 2 - faz
        h.setScale(0.98 + 0.04 * CGFloat(0.5 - 0.5 * cos(.pi * k)))
    }

    /// Seçildi: yeşil, nabız durur (Unity `ShowSelectionOutline(true)`).
    func secildi() {
        guard let h = halka else { return }
        nabizli = false
        h.setScale(1)
        h.color = SKBtcFallVarlik.secildiRengi
    }
}

#if DEBUG
/// DEBUG kare ölçeri: 10 sn'de bir kare aralığı (ort · p95 · en kötü), sahnenin
/// `update` süresi ve fizik adımı süresi (update sonu → didSimulatePhysics).
/// Simülatör/makine yükünden bağımsız olarak OYUNUN KENDİ kare maliyetini söyler.
struct SKBtcFallKareOlcer {
    private var araliklar: [Double] = []
    private var updateMs: [Double] = []
    private var fizikMs: [Double] = []
    private var updateBas: CFTimeInterval = 0
    private var updateSon: CFTimeInterval = 0
    private var pencereBas: CFTimeInterval = 0
    private var top = 0

    mutating func kare(dt: TimeInterval, an: CFTimeInterval, toplar: Int) {
        updateBas = an
        top = toplar
        if dt > 0 { araliklar.append(dt * 1000) }
        if pencereBas == 0 { pencereBas = an }
        if an - pencereBas >= 10, !araliklar.isEmpty { yaz(an) }
    }

    mutating func updateBitti(_ an: CFTimeInterval) {
        updateSon = an
        updateMs.append((an - updateBas) * 1000)
    }

    mutating func fizikBitti(_ an: CFTimeInterval) {
        if updateSon > 0 { fizikMs.append((an - updateSon) * 1000) }
    }

    private mutating func yaz(_ an: CFTimeInterval) {
        func p95(_ d: [Double]) -> Double { d.sorted()[min(d.count - 1, Int(Double(d.count) * 0.95))] }
        func ort(_ d: [Double]) -> Double { d.isEmpty ? 0 : d.reduce(0, +) / Double(d.count) }
        let f = String(format: "%.2f", ort(fizikMs)), fp = String(format: "%.2f", fizikMs.isEmpty ? 0 : p95(fizikMs))
        print("[skBTC] kare \(araliklar.count)/10s · aralık ort \(String(format: "%.1f", ort(araliklar))) p95 \(String(format: "%.1f", p95(araliklar))) max \(String(format: "%.1f", araliklar.max() ?? 0)) ms · update ort \(String(format: "%.2f", ort(updateMs))) p95 \(String(format: "%.2f", p95(updateMs))) ms · fizik ort \(f) p95 \(fp) ms · top \(top)")
        araliklar.removeAll(keepingCapacity: true)
        updateMs.removeAll(keepingCapacity: true)
        fizikMs.removeAll(keepingCapacity: true)
        pencereBas = an
    }
}
#endif
