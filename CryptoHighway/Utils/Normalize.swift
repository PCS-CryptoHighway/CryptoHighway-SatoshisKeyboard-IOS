import UIKit

public enum ContentAreaMode { case safe, full }

@MainActor // ← TÜM type ana aktöre izole
public struct Normalize {
    private static let baseWidth: CGFloat  = 393
    private static let baseHeight: CGFloat = 852
    private static var mode: ContentAreaMode = .safe

    public static func configure(contentArea: ContentAreaMode) {
        self.mode = contentArea
        cached = nil       // mod değişti → ölçek yeniden türetilir
        sizeThisTurn = nil // ...ve ölçü de (mod, usable size'ı DEĞİŞTİRİR)
    }

    // ══ ÖLÇEK ÖNBELLEĞİ (2026-08-12, §4.11-T6) ═══════════════════════════
    //
    // `scale` = `min(scaleWidth, scaleHeight)` idi ve İKİSİ DE ayrı ayrı
    // `currentUsableSize()` çağırıyordu: yani her `normalize()` çağrısı
    // sahne→pencere→bounds+insets zincirini İKİ KEZ yürüyordu. Bu fonksiyonun
    // repoda ~6.900 çağrı YERİ var ve çoğu sıcak view gövdelerinde.
    //
    // Önbellek ANAHTARLIDIR (kör değil) — `AppLocale.swift:51-54` emsali:
    // girdi (ölçü + mod) değişince farklı girdi kullanılır, bayat kalmaz.
    // Böylece dönme/split-view/mod değişimi doğru sonucu verir.
    //
    // Buradaki kazanç iki taramanın bire inmesi + bölme/`min` işlemlerinin
    // memoize edilmesidir. (Eskiden burada "sahne taraması hâlâ çağrı başına
    // koşuyor, o adım YAPILMADI" notu vardı — 2026-08-13'te kapatıldı,
    // aşağıya bak.)
    // Piksel farkı SIFIR: aynı girdiden aynı sayı üretilir.
    private struct ScaleKey: Equatable {
        let size: CGSize
        let mode: ContentAreaMode
    }
    private static var cached: (key: ScaleKey, w: CGFloat, h: CGFloat, s: CGFloat)?

    private static func scales() -> (w: CGFloat, h: CGFloat, s: CGFloat) {
        let size = currentUsableSize()
        let key = ScaleKey(size: size, mode: mode)
        if let c = cached, c.key == key { return (c.w, c.h, c.s) }
        let w = size.width / baseWidth
        let h = size.height / baseHeight
        let s = min(w, h)
        cached = (key, w, h, s)
        return (w, h, s)
    }

    // ══ SAHNE TARAMASI: ÇAĞRI BAŞINA → KARE BAŞINA (2026-08-13, §4.11-T6/2) ══
    //
    // Yukarıdaki önbellek bölme/`min` işlemlerini memoize etti ama dosyanın
    // kendi dürüst notu şunu yazıyordu: *"`currentUsableSize()` çağrı başına
    // HÂLÂ BİR KEZ koşar."* Bu, repoda **6.700 çağrı yeri** olan bir
    // fonksiyonda her seferinde şu zinciri yürümek demekti:
    //   connectedScenes → compactMap → first → windows.first{isKeyWindow}
    //   → bounds → safeAreaInsets
    // Tek bir SwiftUI gövde geçişinde bu binlerce kez koşuyordu.
    //
    // ÇÖZÜM VE NEDEN GÜVENLİ: ölçü, YALNIZCA İÇİNDE BULUNULAN RUNLOOP
    // TURU boyunca saklanır. İlk okuyuş `DispatchQueue.main.async` ile bir
    // temizlik planlar; o kapanış BİR SONRAKİ tura düşer. Yani ölçü her
    // karede yeniden okunur — **bugünkü davranışla birebir aynı** — ama tur
    // içinde bir kez okunur.
    //
    // Bayat ölçü İMKÂNSIZ: dönme, split-view, safe-area değişimi... hepsi
    // en geç bir sonraki turda yeni değeri görür. Süreli/bildirimli bir
    // geçersizleştirme BİLEREK kullanılmadı — o yol, kaçırılan tek bir
    // bildirimde sessizce yanlış layout üretirdi. Burada en kötü ihtimal
    // "bir kare eski", ki bugün de öyle (gövde geçişleri arasında ölçü
    // değişirse zaten sonraki karede toparlanır).
    //
    // Piksel farkı SIFIR. Uygulama iPhone-only + portrait-kilitli
    // (`TARGETED_DEVICE_FAMILY = 1`, `UIInterfaceOrientationPortrait`) —
    // yani ölçü pratikte yalnız açılışta oturuyor; bu kazanç saf kâr.
    private static var sizeThisTurn: CGSize?

    #if DEBUG
    /// K4 375 pt ölçümü (`SKP10GenislikOlcumu`, yalnız `-sk_p10_375`): ImageRenderer çizimi boyunca ölçeği 375 pt'lik
    /// cihazın kullanılabilir alanından türetir (canlı hesap açmadan, bu sim'de). `nil` = gerçek pencere. Release'te yok.
    static var olcumBoyutu: CGSize?
    #endif

    private static func currentUsableSize() -> CGSize {
        #if DEBUG
        if let o = olcumBoyutu { return o }
        #endif
        if let s = sizeThisTurn { return s }
        let computed = computeUsableSize()
        sizeThisTurn = computed
        // Tur sonunda düşer → sonraki kare taze okur.
        DispatchQueue.main.async { sizeThisTurn = nil }
        return computed
    }

    // ══ PENCERE ÖNBELLEĞİ (543-b, 2026-11-01, ölçüldü) ═════════════════════
    //
    // Kare başına tarama bile animasyonlu yüzeylerde pahalı çıktı: 548 P02
    // oynatıcı yığınında 20 fps nabzın her karesinde `computeUsableSize`
    // ~5–6 ms/s (`connectedScenes` Set köprüsü + `compactMap` + `windows`
    // dizisi her turda yeniden). Pencere NESNESİ açılışta oturur; değişen
    // yalnız ölçüsüdür. Zayıf referans saklanır, `bounds` + `safeAreaInsets`
    // her turda TAZE okunur (davranış aynı). Saklanan pencere artık anahtar
    // değilse ya da sahnesinden düştüyse tarama aynen yeniden koşar.
    private static weak var anahtarPencere: UIWindow?

    private static func keyWindow() -> UIWindow? {
        if let w = anahtarPencere, w.isKeyWindow, w.windowScene != nil { return w }
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        let w = scene?.windows.first { $0.isKeyWindow }
        anahtarPencere = w
        return w
    }

    private static func computeUsableSize() -> CGSize {
        let window = keyWindow()
        let bounds = window?.bounds.size ?? UIScreen.main.bounds.size
        let insets = window?.safeAreaInsets ?? .zero

        switch mode {
        case .safe:
            return .init(width: bounds.width,
                         height: bounds.height - (insets.top + insets.bottom))
        case .full:
            return bounds
        }
    }

    /// X60-547d · ölçeğin dayandığı kullanılabilir genişlik (pt). DEBUG genişlik probunu da (`olcumBoyutu`)
    /// izler — 375 ölçümü gerçek 375'le aynı kararı verir.
    public static var kullanilabilirGenislik: CGFloat { currentUsableSize().width }

    public static func normalizeHorizontal(_ size: CGFloat) -> CGFloat { size * scales().w }
    public static func normalizeVertical(_ size: CGFloat) -> CGFloat { size * scales().h }
    public static func normalize(_ size: CGFloat) -> CGFloat { size * scales().s }
}

// Global kısayollar da ana aktörde çağrılsın:
@MainActor public func normalize(_ size: CGFloat) -> CGFloat { Normalize.normalize(size) }
@MainActor public func normalizeWidth(_ size: CGFloat) -> CGFloat { Normalize.normalizeHorizontal(size) }
@MainActor public func normalizeHeight(_ size: CGFloat) -> CGFloat { Normalize.normalizeVertical(size) }
