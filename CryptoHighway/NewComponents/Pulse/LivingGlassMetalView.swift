//
//  LivingGlassMetalView.swift
//  CryptoHighway
//
//  LIVING GLASS — ANA THREAD'DEN İNDİ (iOS Item Terminal perf onarımı, 2026-10-02).
//  ------------------------------------------------------------------
//  ÖLÇÜM (Time Profiler + `sample`, Item Terminal OFFERS, sim): ana
//  thread'in ~%46'sı `RBLayer display` → `_MTLCommandBuffer
//  waitUntilScheduled` + `SurfacePool::wait_image_queue` idi — SwiftUI'ın
//  `Rectangle().fill(ShaderLibrary…)` yolu (RenderBox) her tikte shader'ı
//  ANA THREAD ÜSTÜNDE kodlayıp GPU'nun planlamasını BEKLİYOR. Zemin bir
//  dokudur; ana thread'in beklemesi için hiçbir sebep yok.
//
//  Çözüm: AYNI shader (`LivingGlass.metal › livingGlass`, tek satırı
//  değişmedi), AYNI argümanlar, AYNI 30 fps tavanı ve Frame Rate Limit
//  bağı, AYNI render scale — ama `CAMetalLayer` üstünde, KENDİ arka
//  iş parçacığındaki `CADisplayLink` ile çizilir. Ana thread yalnız
//  parametre değişimini (energy · tint · duraklama · ölçek) iletir.
//  Görsel eksiltme YOK: fragment sarmalayıcı `livingGlass`i aynı
//  `position/bounds` koordinatlarıyla çağırır (`LivingGlass.metal › lg_fragment`).
//
//  Duraklama (ambientOn kapalı ya da Reduce Motion): saat durur, breath 0.5
//  ile TEK statik kare çizilir — `LivingGlassLayer`ın eski `paused`
//  davranışı birebir.
//
//  PIPELINE ÖN-ISITMA (iOS Blok 355 · Ö2-a, 2026-10-16).
//  ------------------------------------------------------------------
//  ÖLÇÜM (Blok 301, System Trace, imzalı Release, sim, 2 koşu × EN/TR):
//  Pro dünyasına ilk dokunuşta ana thread 191–224 ms
//  `MTLCompilerScheduler::buildRequest` → `kevent_id` bekliyordu — her
//  `LivingGlassRenderer.init()` `makeRenderPipelineState(descriptor:)`i
//  SENKRON ve görünümün kurulduğu ANA THREAD'de çağırıyordu (shader
//  derlemesi; sim'de açılışlar arası önbellek yok). Çözüm: aynı library +
//  aynı iki function + aynı descriptor TEK yerde (`LivingGlassPipeline`),
//  uygulama açılışından sonra ARKA iş parçacığında BİR kez derlenir
//  (`isit()`, `AppCoordinator.handleDataFinished`); görünüm hazırı alır.
//  Hazır değilse bugünkü davranış: çağıranın thread'inde derlenir. Görsel
//  fark yok, yükleme göstergesi yok, shader tek satırı değişmedi.
//

import SwiftUI
import UIKit
import Metal
import QuartzCore
#if DEBUG
import OSLog
#endif

/// Shader'a giden argümanlar — `livingGlass(position, bounds, time, energy,
/// breath, tint, tint2)` ile bire bir (sıra ve anlam).
private struct LGUniforms {
    var bounds: SIMD4<Float>
    var time: Float
    var energy: Float
    var breath: Float
    var pad: Float = 0
    var tint: SIMD4<Float>
    var tint2: SIMD4<Float>
}

/// Ana thread'den çiziciye giden ayarlar (kilit altında okunur/yazılır).
struct LivingGlassParams: Equatable {
    var energy: Float
    var tint: SIMD4<Float>
    var tint2: SIMD4<Float>
    /// 0 = native; tavan `min(30, maxFPS)` (eski `ambientMinInterval` kanonu).
    var maxFPS: Int
    var paused: Bool
}

/// `CAMetalLayer` taşıyan görünüm — ölçü/ölçek ana thread'de, çizim arkada.
final class LivingGlassMetalView: UIView {
    override class var layerClass: AnyClass { CAMetalLayer.self }
    private var metalLayer: CAMetalLayer { layer as! CAMetalLayer }
    private let renderer: LivingGlassRenderer?
    /// Render Scale (Graphics ayarı): iç çözünürlük = nokta × ekran ölçeği × s.
    var renderScale: CGFloat = 1.0 { didSet { if renderScale != oldValue { setNeedsLayout() } } }

    override init(frame: CGRect) {
        renderer = LivingGlassRenderer()
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear
        metalLayer.isOpaque = false
        metalLayer.pixelFormat = .bgra8Unorm
        metalLayer.framebufferOnly = true
        metalLayer.contentsGravity = .resize
        metalLayer.magnificationFilter = .linear
        metalLayer.device = renderer?.device
        renderer?.attach(layer: metalLayer)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let scale = window?.screen.scale ?? UIScreen.main.scale
        let s = max(0.5, min(1.0, renderScale))
        let size = CGSize(width: max(1, bounds.width * scale * s).rounded(),
                          height: max(1, bounds.height * scale * s).rounded())
        if metalLayer.drawableSize != size {
            metalLayer.drawableSize = size
            renderer?.setDrawableSize(size)
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        renderer?.setVisible(window != nil)
    }

    func apply(_ p: LivingGlassParams) { renderer?.setParams(p) }
}

/// Paylaşılan pipeline tekili (Blok 355 · Ö2-a): library + `lg_vertex` +
/// `lg_fragment` + `MTLRenderPipelineState` BİR kez derlenir; her
/// `LivingGlassRenderer` hazırı alır. Görünüm kurmaz, `onAppear`/`.task`
/// ateşlemez, ekrana hiçbir şey çizmez.
final class LivingGlassPipeline {
    static let shared = LivingGlassPipeline()
    let device: MTLDevice? = MTLCreateSystemDefaultDevice()
    private let lock = NSLock()
    private var state: MTLRenderPipelineState?
    #if DEBUG
    /// Kanıt sayacı: derleme kaç kez koştu (beklenen 1).
    private(set) var derlemeSayisi = 0
    #endif

    private init() {}

    /// Açılış sonrası ön-ısıtma: arka kuyrukta bir kez derler; ana thread'e
    /// dokunmaz, beklemez.
    func isit() {
        DispatchQueue.global(qos: .utility).async { [self] in
            _ = pipelineState()
        }
    }

    /// Hazır pipeline; yoksa burada (çağıranın thread'inde) derlenir.
    /// Kilit derleme boyunca tutulur → ikinci çağıran yeniden derlemez,
    /// hazırı bekler (en kötü hâl bugünkü süre, daha fazlası değil).
    func pipelineState() -> MTLRenderPipelineState? {
        lock.lock(); defer { lock.unlock() }
        if let s = state {
            #if DEBUG
            Self.gunluk.notice("pipeline HAZIR · main=\(Thread.isMainThread) · derleme \(self.derlemeSayisi)")
            #endif
            return s
        }
        state = derle()
        #if DEBUG
        Self.gunluk.notice("pipeline DERLENDİ · main=\(Thread.isMainThread) · sonuç \(self.state == nil ? "nil" : "ok") · derleme \(self.derlemeSayisi)")
        #endif
        return state
    }

    #if DEBUG
    /// DEBUG kanıt günlüğü (`log stream --predicate 'subsystem == "sk.lg"'`).
    private static let gunluk = Logger(subsystem: "sk.lg", category: "pipeline")
    #endif

    private func derle() -> MTLRenderPipelineState? {
        guard let dev = device, let lib = dev.makeDefaultLibrary(),
              let vf = lib.makeFunction(name: "lg_vertex"),
              let ff = lib.makeFunction(name: "lg_fragment"),
              let gf = lib.makeFunction(name: "livingGlass") else { return nil }
        let d = MTLRenderPipelineDescriptor()
        d.vertexFunction = vf
        d.fragmentFunction = ff
        // Blok 355 bulgusu (DEBUG günlüğü, sim): `lg_fragment`in çağırdığı
        // `livingGlass` `[[stitchable]]` = visible function; pipeline'a
        // BAĞLANMADAN derleme "unresolved visible function reference:
        // livingGlass" ile düşüyordu → 10-02'den beri pipeline nil, zemin hiç
        // çizilmiyordu. Aynı shader, tek satırı değişmedi; yalnız bağlanır.
        let bag = MTLLinkedFunctions()
        bag.functions = [gf]
        d.fragmentLinkedFunctions = bag
        d.colorAttachments[0].pixelFormat = .bgra8Unorm
        // Premultiplied kaynak (shader `half4(acc, a)` premultiplied döner)
        // → CA ile aynı bileşim.
        d.colorAttachments[0].isBlendingEnabled = false
        #if DEBUG
        derlemeSayisi += 1
        #endif
        // Release yolu 10-02'deki gibi `try?` (yeni sessiz dal yok,
        // `yutan_dusus_guard` mandalı 17); DEBUG'da hata metni geliştirici
        // günlüğüne (355 kök bulgusu böyle okundu).
        let derleme = { try dev.makeRenderPipelineState(descriptor: d) }
        #if DEBUG
        let sonuc = Result(catching: derleme)
        if case .failure(let hata) = sonuc {
            Self.gunluk.error("makeRenderPipelineState HATA: \(String(describing: hata))")
        }
        return try? sonuc.get()
        #else
        return try? derleme()
        #endif
    }
}

/// Arka iş parçacığı çizici: kendi `Thread` + `RunLoop` + `CADisplayLink`.
/// Ana thread hiçbir kareyi beklemez.
final class LivingGlassRenderer: NSObject {
    let device: MTLDevice?
    private let queue: MTLCommandQueue?
    private let pipeline: MTLRenderPipelineState?
    private weak var metalLayer: CAMetalLayer?

    private let lock = NSLock()
    private var params = LivingGlassParams(energy: 0.5, tint: .zero, tint2: .zero, maxFPS: 0, paused: false)
    private var drawableSize = CGSize(width: 1, height: 1)
    private var visible = false
    private var inBackground = false
    private var staticFrameDrawn = false

    private var thread: Thread?
    private var link: CADisplayLink?

    override init() {
        // Blok 355: pipeline paylaşılan tekilden (açılışta ısıtıldıysa hazır;
        // değilse burada derlenir — eski davranış). Komut kuyruğu görünüm başına.
        let paylasilan = LivingGlassPipeline.shared
        device = paylasilan.device
        queue = device?.makeCommandQueue()
        pipeline = paylasilan.pipelineState()
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(enteredBackground),
                                               name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(becameActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    deinit {
        // `CADisplayLink` hedefi (self) tutar: buraya ancak link kapanıp
        // thread durduktan sonra gelinir; `perform(on:)` çağrılmaz.
        NotificationCenter.default.removeObserver(self)
        thread?.cancel()
    }

    func attach(layer: CAMetalLayer) { metalLayer = layer }

    func setParams(_ p: LivingGlassParams) {
        lock.lock()
        let changed = p != params
        params = p
        if changed { staticFrameDrawn = false }
        lock.unlock()
        if changed { reschedule() }
    }

    func setDrawableSize(_ s: CGSize) {
        lock.lock(); drawableSize = s; staticFrameDrawn = false; lock.unlock()
        reschedule()
    }

    func setVisible(_ v: Bool) {
        lock.lock(); visible = v; lock.unlock()
        reschedule()
    }

    @objc private func enteredBackground() {
        lock.lock(); inBackground = true; lock.unlock()
        reschedule()
    }

    @objc private func becameActive() {
        lock.lock(); inBackground = false; staticFrameDrawn = false; lock.unlock()
        reschedule()
    }

    // MARK: - Saat

    /// Görünür + ön planda ise saat kurulur; duraklamada tek kare çizilip saat
    /// durdurulur. Çağrı ana thread'den gelir; kurulum arka thread'e atılır.
    private func reschedule() {
        lock.lock()
        let run = visible && !inBackground
        let fps = params.paused ? 0 : effectiveFPS(params.maxFPS)
        lock.unlock()
        guard run else { stopThread(); return }
        startThreadIfNeeded()
        perform(#selector(configureLink(_:)), on: thread!, with: NSNumber(value: fps), waitUntilDone: false)
    }

    /// Eski kanon: `ambientMinInterval(maxFPS:, floor: 1/30)` → tavan 30,
    /// kullanıcının Frame Rate Limit'i daha düşükse o.
    private func effectiveFPS(_ maxFPS: Int) -> Int {
        maxFPS > 0 ? min(30, maxFPS) : 30
    }

    private func startThreadIfNeeded() {
        guard thread == nil else { return }
        let t = Thread { [weak self] in
            guard self != nil else { return }
            // Runloop'u canlı tut — link bu runloop'a eklenir.
            let rl = RunLoop.current
            rl.add(Port(), forMode: .default)
            while !Thread.current.isCancelled {
                rl.run(mode: .default, before: .distantFuture)
            }
        }
        t.name = "LivingGlassRenderer"
        t.qualityOfService = .userInteractive
        thread = t
        t.start()
    }

    private func stopThread() {
        guard let t = thread else { return }
        perform(#selector(tearDown), on: t, with: nil, waitUntilDone: false)
        thread = nil
    }

    @objc private func tearDown() {
        link?.invalidate(); link = nil
        Thread.current.cancel()
        // Runloop'u uyandır ki döngü `isCancelled`ı görsün.
        CFRunLoopStop(CFRunLoopGetCurrent())
    }

    /// Arka thread'de: fps 0 → saat durur, tek statik kare; aksi hâlde link.
    @objc private func configureLink(_ fpsBox: NSNumber) {
        let fps = fpsBox.intValue
        if fps <= 0 {
            link?.invalidate(); link = nil
            lock.lock(); let drawn = staticFrameDrawn; lock.unlock()
            if !drawn { draw() }
            return
        }
        if link == nil {
            let l = CADisplayLink(target: self, selector: #selector(tick))
            l.add(to: .current, forMode: .default)
            link = l
        }
        link?.preferredFrameRateRange = CAFrameRateRange(minimum: Float(fps), maximum: Float(fps), preferred: Float(fps))
    }

    @objc private func tick() { draw() }

    // MARK: - Çizim (arka thread)

    private func draw() {
        guard let queue, let pipeline, let layer = metalLayer else { return }
        lock.lock()
        let p = params
        let size = drawableSize
        lock.unlock()
        guard size.width >= 1, size.height >= 1, let drawable = layer.nextDrawable() else { return }

        // `LivingGlassLayer`ın eski saatiyle aynı: referans tarihten saniye,
        // nefes RDL kanonu (breathPeriod 4 s); duraklamada breath 0.5.
        let t = Date().timeIntervalSinceReferenceDate
        let breath = 0.5 + 0.5 * sin(t * (2 * .pi / RDLMotion.breathPeriod))
        var u = LGUniforms(
            bounds: SIMD4<Float>(0, 0, Float(size.width), Float(size.height)),
            time: Float(t.truncatingRemainder(dividingBy: 86_400)),
            energy: p.energy,
            breath: Float(p.paused ? 0.5 : breath),
            tint: p.tint, tint2: p.tint2)

        let rp = MTLRenderPassDescriptor()
        rp.colorAttachments[0].texture = drawable.texture
        rp.colorAttachments[0].loadAction = .clear
        rp.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        rp.colorAttachments[0].storeAction = .store
        guard let cb = queue.makeCommandBuffer(),
              let enc = cb.makeRenderCommandEncoder(descriptor: rp) else { return }
        enc.setRenderPipelineState(pipeline)
        enc.setFragmentBytes(&u, length: MemoryLayout<LGUniforms>.stride, index: 0)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        enc.endEncoding()
        cb.present(drawable)
        cb.commit()
        lock.lock(); staticFrameDrawn = true; lock.unlock()
    }
}

// MARK: - SwiftUI köprüsü

/// `LivingGlassLayer`ın gövdesi: eski `Rectangle().fill(ShaderLibrary…)`
/// yerine aynı argümanlarla `LivingGlassMetalView`.
struct LivingGlassMetalBridge: UIViewRepresentable {
    var params: LivingGlassParams
    var renderScale: Double

    func makeUIView(context: Context) -> LivingGlassMetalView {
        let v = LivingGlassMetalView(frame: .zero)
        v.renderScale = CGFloat(renderScale)
        v.apply(params)
        return v
    }

    func updateUIView(_ v: LivingGlassMetalView, context: Context) {
        v.renderScale = CGFloat(renderScale)
        v.apply(params)
    }
}

extension SIMD4<Float> {
    /// SwiftUI `Color` → shader renk argümanı (sRGB bileşenler, premultiplied değil).
    static func lgColor(_ c: Color) -> SIMD4<Float> {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(c).getRed(&r, green: &g, blue: &b, alpha: &a)
        return SIMD4<Float>(Float(r), Float(g), Float(b), Float(a))
    }
}
