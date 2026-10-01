//
//  SKBtcFallSesi.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL ses seti (I5-e)
//
//  Unity `SoundEffects/*`, özgün dosyalar birebir kopya (`Resources/BtcFall/*.mp3|wav`;
//  `.caf`a çevrilmedi — yeni ses varlığı değil, `harcama_yok_guard` `.caf` sayar). Unity'de BAĞLI
//  olanlar çalar, AYNEN:
//   · çarpışma — `CollisionSoundData` 3 klipten rastgele (`MergeItem`);
//   · birleşme — `MergeSoundData` = Merge-2 (`MergeResolver`);
//   · skor     — `ScoreCounterSoundData` = ScoreCounter, 0,05 sn bekleme
//                (`GameHud.SOUND_COOLDOWN`).
//  Drop/Spawn kodda yorumda (`DropperController` · `SpawnManager.PlaySoundEffect`)
//  → çalmaz; Merge-1 ve ScoreCounter-2 hiçbir SO'ya bağlı değil → çalmaz.
//  Dosyaları pakette durur (kopya eksiksiz).
//
//  Neden `SFXManager` değil: o yalnız kendi `ActionSound` listesini çalar ve
//  dosyası bu dilimin değil. Bu havuz onun "ses açık" ayarına (`sfxEnabled`)
//  ve mevcut `.ambient` oturumuna uyar; oturumu kendisi kurmaz.
//

import AVFoundation
import Foundation

@MainActor
final class SKBtcFallSesi {
    static let ortak = SKBtcFallSesi()

    private var carpismalar: [[AVAudioPlayer]] = []
    private var birlesmeSesi: [AVAudioPlayer] = []
    private var skorSesi: [AVAudioPlayer] = []
    private var sonSkor: CFTimeInterval = 0
    private var hazir = false

    private static func havuz(_ ad: String, uzanti: String = "mp3", ses: Int = 3) -> [AVAudioPlayer] {
        guard let url = Bundle.main.url(forResource: ad, withExtension: uzanti) else { return [] }
        return (0..<ses).compactMap { _ in
            let p = try? AVAudioPlayer(contentsOf: url)
            p?.prepareToPlay()
            return p
        }
    }

    func hazirla() {
        guard !hazir else { return }
        hazir = true
        carpismalar = ["btcfall_collision_1", "btcfall_collision_2", "btcfall_collision_3"].map { Self.havuz($0) }
        birlesmeSesi = Self.havuz("btcfall_merge_2", ses: 4)
        skorSesi = Self.havuz("btcfall_score_1", ses: 2)
    }

    private func cal(_ h: [AVAudioPlayer]) {
        guard SFXManager.shared.sfxEnabled else { return }
        guard let p = h.first(where: { !$0.isPlaying }) ?? h.first else { return }
        p.currentTime = 0
        p.play()
    }

    func carpisma() {
        guard let h = carpismalar.randomElement() else { return }
        cal(h)
    }

    func birlesme() { cal(birlesmeSesi) }

    func skor() {
        let simdi = CACurrentMediaTime()
        guard simdi - sonSkor >= 0.05 else { return }
        sonSkor = simdi
        cal(skorSesi)
    }
}
