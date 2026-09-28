//
//  SKSesCalar.swift
//  CryptoHighway · Satoshi's Keyboard (M1-C4)
//
//  SENTEZ SESİN ÇALARI — `.caf` yok, 16 ses bellekte üretilir
//  ========================================================
//
//  Prototipin `fx/audio.ts` çalma yarısı: `unlockAudio` · `play(name, {gain,
//  rate})` · ana kazanç 0,8 · sessiz. Üretim yarısı çekirdekte
//  (`SKSesSentezi`, prototiple örnek örnek eşli); bu dosya yalnız
//  `AVAudioEngine`e bağlar.
//
//  ═══ PROTOTİPTEN SAPMA — BİLEREK, YAZILI ══════════════════════════════════
//  · Prototip kiti İLK DOKUNUŞTA üretir (tarayıcı sesi dokunuşsuz açmaz).
//    iOS'ta bu kural yok; üretim (~11 sn'lik ses, 48 kHz) ilk dokunuşun
//    karesine binmesin diye kit uyanış belirince ARKA PLANDA hazırlanır
//    (`hazirla()`), motor ilk çalışta açılır.
//  · Sessiz anahtarı: prototipin `muted`ı yerine CH'nin KENDİ ses ayarı
//    (`SFXManager.sfxEnabled`, Ayarlar › Ses). İki ayrı "ses kapalı" olmaz.
//  · Oturum: `AppDelegate`in `.ambient` + `mixWithOthers`ı — telefonun sessiz
//    düğmesi uyanışı da susturur, oyuncunun müziği kesilmez.
//
//  ═══ SES YOLU ═════════════════════════════════════════════════════════════
//  ses başına: `AVAudioPlayerNode` → `AVAudioUnitVarispeed` (prototipin
//  `playbackRate`i: perde + süre birlikte) → ana mikser (0,8). Aynı anda
//  en çok `sesSayisi` ses; dolunca en eski ses kesilip yeniden kullanılır.
//
//  ⚠ KULAKLA DOĞRULANMADI: simülatör sesi bu oturumdan dinlenemez; kanıt
//    motorun açıldığı ve çalış çağrılarının kaydıdır (DEBUG konsolu).
//

import AVFoundation
import Foundation

@MainActor
final class SKSesCalar {
    static let ortak = SKSesCalar()

    /// Prototipin `master.gain.value = 0.8`i.
    static let anaKazanc: Float = 0.8
    /// Prototipin varsayılan perdesi: `0.94 + Math.random() * 0.12`.
    static let perdeTabani = 0.94
    static let perdeOynakligi = 0.12
    /// Aynı anda çalabilen ses sayısı (AI satırının tıkları + tick + kalp).
    static let sesSayisi = 8
    static let ornekHizi = 48_000.0

    private let motor = AVAudioEngine()
    private var sesler: [(oynatici: AVAudioPlayerNode, perde: AVAudioUnitVarispeed)] = []
    private var sira = 0
    private var tamponlar: [SKSes: AVAudioPCMBuffer] = [:]
    private var hazirlaniyor = false
    private var gurultu = SKSistemGurultusu()
    /// E2E 09-28 C10: motor bir kez açılınca IOThread + AQConverter boş terminalde
    /// de CPU alıyordu (30 s'de 136 örnek). Son çalıştan `bostaSn` sonra motor
    /// DURAKLAR (`pause`); bir sonraki `cal` yeniden açar (`motoruAc`). En uzun
    /// kit sesi 1,5 s'nin altında; 8 s her kuyruğu bitirir.
    static let bostaSn: Double = 8
    private var bostaBekcisi: Task<Void, Never>?

    /// Kiti arka planda üretir (bir kez). Uyanış kökü belirince çağrılır.
    func hazirla() {
        guard tamponlar.isEmpty, !hazirlaniyor else { return }
        hazirlaniyor = true
        let hiz = Self.ornekHizi
        Task.detached(priority: .utility) {
            var g = SKSistemGurultusu()
            let kit = SKSesSentezi.kitiUret(sampleRate: hiz, gurultu: &g)
            await MainActor.run { SKSesCalar.ortak.kitiYukle(kit) }
        }
    }

    private func kitiYukle(_ kit: [SKSes: [Float]]) {
        guard let bicim = AVAudioFormat(standardFormatWithSampleRate: Self.ornekHizi, channels: 1) else { return }
        for (ses, ornekler) in kit {
            guard let t = AVAudioPCMBuffer(pcmFormat: bicim, frameCapacity: AVAudioFrameCount(ornekler.count)),
                  let kanal = t.floatChannelData?[0] else { continue }
            t.frameLength = AVAudioFrameCount(ornekler.count)
            ornekler.withUnsafeBufferPointer { kanal.update(from: $0.baseAddress!, count: ornekler.count) }
            tamponlar[ses] = t
        }
        hazirlaniyor = false
        #if DEBUG
        print("[skSes] kit hazır: \(tamponlar.count) ses")
        #endif
    }

    /// Prototipin `play(name, { gain, rate })`i. Kit hazır değilse, ayar
    /// kapalıysa ya da motor açılamazsa SESSİZCE düşer (prototip de öyle).
    func cal(_ ses: SKSes, kazanc: Float = 1, perde: Double? = nil) {
        guard SFXManager.shared.sfxEnabled, let tampon = tamponlar[ses], motoruAc() else { return }
        let s = sesler[sira]
        sira = (sira + 1) % sesler.count
        s.oynatici.stop()
        s.oynatici.volume = kazanc
        s.perde.rate = Float(perde ?? (Self.perdeTabani + gurultu.sonraki() * Self.perdeOynakligi))
        s.oynatici.scheduleBuffer(tampon, at: nil, options: [])
        s.oynatici.play()
        bostaBekcisiniKur()
        #if DEBUG
        print("[skSes] \(ses.rawValue) kazanç=\(kazanc) perde=\(String(format: "%.2f", s.perde.rate))")
        #endif
    }

    /// C10: son çalıştan `bostaSn` sonra motoru duraklatır; her çalış sayacı sıfırlar.
    private func bostaBekcisiniKur() {
        bostaBekcisi?.cancel()
        bostaBekcisi = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.bostaSn))
            guard !Task.isCancelled, let self, self.motor.isRunning else { return }
            self.motor.pause()
            #if DEBUG
            print("[skSes] motor boşta · duraklatıldı")
            #endif
        }
    }

    /// Motoru ilk çalışta kurar; kesinti/yapılandırma değişikliğinden sonra
    /// yeniden açar. Açılamazsa `false`.
    private func motoruAc() -> Bool {
        if sesler.isEmpty {
            guard let bicim = AVAudioFormat(standardFormatWithSampleRate: Self.ornekHizi, channels: 1) else { return false }
            for _ in 0..<Self.sesSayisi {
                let o = AVAudioPlayerNode(), p = AVAudioUnitVarispeed()
                motor.attach(o)
                motor.attach(p)
                motor.connect(o, to: p, format: bicim)
                motor.connect(p, to: motor.mainMixerNode, format: bicim)
                sesler.append((o, p))
            }
            motor.mainMixerNode.outputVolume = Self.anaKazanc
        }
        if motor.isRunning { return true }
        // ⚠ BİLEREK SESSİZ (prototip `if (!ctx) return` · `SFXManager`in
        //   `try? AVAudioPlayer` havuzu): açılamayan motor bir tık sesini
        //   düşürür, oyuncuya uyarı göstermez. `yutan_dusus_guard` `try?`yi
        //   SAYMAZ — bu kör nokta DURUM.md › C4b'de yazılı.
        try? motor.start()
        #if DEBUG
        if !motor.isRunning { print("[skSes] motor açılamadı") }
        #endif
        return motor.isRunning
    }
}
