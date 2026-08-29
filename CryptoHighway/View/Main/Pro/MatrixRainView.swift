import SwiftUI

/// Matrix yağmuru — 2026-07-17 refactor v2: TAMAMEN durumsuz (stateless).
///
/// v1 `@State configs + .onAppear(setupColumns)` kullanıyordu; UIHosting
/// yükleme perdesinde onAppear→state→Canvas zinciri kopuk kaldı ve yağmur
/// HİÇ çizilmedi (simülatörde cfg:0 ile kanıtlandı). v2'de kolon
/// konfigürasyonları her karede kolon index'inden DETERMİNİSTİK hash ile
/// türetilir — saf zaman+boyut fonksiyonu, lifecycle bağımlılığı sıfır.
/// Maliyet: ~21 kolon × birkaç hash / kare = önemsiz (120Hz bütçesi).
///
/// Kolonların yarısı "THE READER ON THE KEYBOARD" cümlesini yukarıdan
/// aşağıya OKUNUR sırada, harfleri kolona yapışık (scramble'sız) akıtır;
/// diğer yarısı katakana/kripto glifleriyle klasik matrix dokusu verir.
struct MatrixRainView: View {
    private struct ColumnConfig {
        let x: CGFloat
        let initialOffset: CGFloat
        let speed: CGFloat // pt/sn
        let trailLength: Int
        let baseOpacity: Double
        let fontSize: CGFloat
        let seed: Int
        /// Marka kolonu: rastgele glif yerine marka cümlesini akıtır.
        let isBrand: Bool
        /// Cümlenin kolon içindeki başlangıç kaydırması.
        let phraseOffset: Int
    }

    /// Marka akışı — baş karakter parlak; kolonu takip eden okur.
    private static let brandPhrase: [String] =
        "THE READER ON THE KEYBOARD ".map { String($0) }

    /// Kolonlarda akıtılacak cümle — DEFAULT marka cümlesi (mevcut her kullanım
    /// bit-for-bit aynı kalır; ReaderLoadingView piksel-parite). Görsel Devrim
    /// K15-a: UYANIŞ perdesi taban mantrayı bu kanonik yağmur diliyle akıtır —
    /// "siyah ekranda çıkan yazı muhteşem" hükmü bu motoru kanon yaptı.
    var phrase: [String] = MatrixRainView.brandPhrase

    private static let matrixChars: [String] = {
        var chars: [String] = []
        for scalar in 0x30A0...0x30FF {
            if let u = Unicode.Scalar(scalar) {
                chars.append(String(u))
            }
        }
        chars += (0...9).map { String($0) }
        chars += ["$", "₿", "Ξ", "{", "}", "<", ">", "/", "=", ";", "#", "@", "&", "%"]
        return chars
    }()

    // Graphics ayarı — Render Scale: tam-ekran Canvas'ın İÇ çözünürlüğü.
    // Kompozisyon world-koordinatta (orijinal mantıksal boyut) kurulur, context
    // scale ile s×'te rasterize edilir, scaleEffect geriye büyütür → piksel
    // sayısı s² oranında düşer, kolon dizilimi/hızı birebir aynı kalır.
    @AppStorage(EffectsSettings.kRenderScale) private var renderScale: Double = 1.0

    var body: some View {
        GeometryReader { geo in
            let s = CGFloat(Swift.max(0.5, Swift.min(1.0, renderScale)))
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                // world = orijinal mantıksal boyut; tüm çizim world'de yapılır.
                let world = CGSize(width: size.width / s, height: size.height / s)
                context.scaleBy(x: s, y: s)
                // Sürekli dünya saati (saatlik mod — CGFloat hassasiyeti için
                // küçük tutulur; perde 700ms görünür, sıçrama fark edilmez).
                let elapsed = CGFloat(
                    timeline.date.timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: 3600)
                )
                // Matrix dokusunda karakter değişim temposu: ~2 adım/sn.
                let charStep = Int(elapsed * 2)

                let columnCount = max(1, Int(world.width / 18))
                for i in 0..<columnCount {
                    let config = Self.config(for: i, columnCount: columnCount, size: world)
                    let trailHeight = CGFloat(config.trailLength) * config.fontSize * 1.2
                    // Sarmal döngü: ekran + kuyruk + tampon kadar yol alıp başa döner.
                    let cycle = world.height + trailHeight + 300
                    let headY = -trailHeight
                        + (config.initialOffset + config.speed * elapsed)
                            .truncatingRemainder(dividingBy: cycle)

                    for index in 0..<config.trailLength {
                        let charY = headY - CGFloat(index) * config.fontSize * 1.2
                        guard charY > -config.fontSize && charY < world.height + config.fontSize else { continue }

                        // Marka kolonları cümleyi SABİT dizilimle taşır (harfler
                        // kolonla birlikte düşer, karışmaz); trail index yukarı
                        // doğru arttığı için phraseOffset - index eşlemesi
                        // ekranda yukarıdan aşağıya doğru okunur sırayı verir.
                        let char: String
                        if config.isBrand, !phrase.isEmpty {
                            let idx = ((config.phraseOffset - index) % phrase.count + phrase.count) % phrase.count
                            char = phrase[idx]
                        } else {
                            let charIdx = Self.pseudoRandom(config.seed, index, charStep)
                                % Self.matrixChars.count
                            char = Self.matrixChars[charIdx]
                        }

                        let text: Text
                        if index == 0 {
                            text = Text(char)
                                .font(.system(size: config.fontSize, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        } else if config.isBrand {
                            // Cümle kuyruk boyunca OKUNUR kalmalı — yavaş solma,
                            // yüksek taban.
                            let fade = max(0.5, config.baseOpacity - Double(index) * 0.012)
                            text = Text(char)
                                .font(.system(size: config.fontSize, weight: .semibold, design: .monospaced))
                                .foregroundColor(Color.brandTunes400.opacity(fade))
                        } else {
                            let fade = max(0.05, config.baseOpacity - Double(index) * 0.06)
                            text = Text(char)
                                .font(.system(size: config.fontSize, weight: .medium, design: .monospaced))
                                .foregroundColor(Color.brandTunes400.opacity(fade))
                        }

                        context.draw(
                            context.resolve(text),
                            at: CGPoint(x: config.x, y: charY),
                            anchor: .center
                        )
                    }
                }
            }
            }
            .frame(width: geo.size.width * s, height: geo.size.height * s)
            .scaleEffect(1.0 / s, anchor: .topLeading)
        }
    }

    /// Kolon konfigürasyonu — index'ten deterministik türetilir; her karede
    /// aynı sonucu verir (state'siz süreklilik).
    private static func config(for i: Int, columnCount: Int, size: CGSize) -> ColumnConfig {
        // [0,1) aralığında deterministik "rastgele" — salt başına bağımsız.
        func rand01(_ salt: Int) -> Double {
            Double(pseudoRandom(i, salt, 0)) / Double(0x7FFF_FFFF)
        }

        // Çift kolon = marka cümlesi (okunur akış), tek = matrix dokusu.
        let isBrand = i % 2 == 0
        return ColumnConfig(
            x: (CGFloat(i) + 0.5) * (size.width / CGFloat(columnCount))
                + CGFloat(rand01(1) * 8 - 4),
            initialOffset: CGFloat(rand01(2)) * size.height * 2,
            // Marka kolonları OKUNACAK kadar yavaş; matrix dokusu hızlı.
            speed: isBrand
                ? 45 + CGFloat(rand01(3)) * 55
                : 90 + CGFloat(rand01(3)) * 150,
            // Cümle 27 karakter — marka kuyruğu uzun tutulur ki cümlenin
            // büyük kısmı aynı anda ekranda olsun.
            trailLength: isBrand
                ? 16 + Int(rand01(4) * 11)
                : 8 + Int(rand01(4) * 12),
            baseOpacity: isBrand
                ? 0.75 + rand01(5) * 0.2
                : 0.35 + rand01(5) * 0.35,
            fontSize: isBrand
                ? 13 + CGFloat(rand01(6)) * 4
                : 10 + CGFloat(rand01(6)) * 5,
            seed: pseudoRandom(i, 7, 0),
            isBrand: isBrand,
            phraseOffset: pseudoRandom(i, 8, 0) % brandPhrase.count
        )
    }

    /// Hızlı deterministik karma — allocation'sız, frame başına ucuz.
    private static func pseudoRandom(_ a: Int, _ b: Int, _ c: Int) -> Int {
        var h = UInt64(bitPattern: Int64(a)) &* 0x9E3779B97F4A7C15
        h ^= UInt64(bitPattern: Int64(b)) &* 0xBF58476D1CE4E5B9
        h ^= UInt64(bitPattern: Int64(c)) &* 0x94D049BB133111EB
        h = (h ^ (h >> 31)) &* 0xBF58476D1CE4E5B9
        return Int(truncatingIfNeeded: h >> 33) & 0x7FFF_FFFF
    }
}
