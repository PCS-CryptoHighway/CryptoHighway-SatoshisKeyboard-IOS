//
//  SKMergeFallProbu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL kare kapısı (I5-c) — DEBUG-ONLY
//
//  🔴 `-sk_mf_oto <n>` — oyunun "orta" ve "bitiş" karesi bir oyun ister; oyun
//  DOKUNUŞ ister ve bu Mac'te simülatöre dokunuş sürülemiyor (`xcode-select`
//  CommandLineTools, proje `CLAUDE.md` §9; panel izni yok). Emsal `-sk_yol`,
//  `-sk_tekrar_probe`: kapı oyuncunun dokunuşunun çağırdığı KODUN KENDİSİNİ
//  çağırır — `SKMergeFallOyunu.basla()` ve `sutunaDokun(_:)`. Sunucu gerçek,
//  tohum gerçek, fiyat canlı; skor yine sunucunun replay'i. Kayıt oynatma
//  DEĞİL: hamleler o anki tahtadan seçilir (aşağıdaki kural), önceden yazılı
//  bir defter yok.
//
//  · n > 0: n kapak bırakır, sonra durur (oyun canlı kalır — "orta" karesi).
//  · n == 0: kutu taşana dek bırakır.
//  · n < 0: kutu taşana dek, EN DOLU sütuna bırakır — "bitiş" karesi
//    dakikalar değil saniyeler sürsün (akıllı kural 1044 kapak oynadı).
//  Sütun kuralı: kapağın düşeceği yerde aynı kademeden komşu varsa oraya
//  (önce ALT, sonra yanlar); yoksa en alçak sütun.
//
//  ⚠ RELEASE'te gövdesi BOŞTUR.
//

import SwiftUI

extension View {
    func skMergeFallProbu(_ oyun: SKMergeFallOyunu) -> some View {
        #if DEBUG
        return task { await SKMergeFallProbu.kos(oyun) }
        #else
        return self
        #endif
    }
}

#if DEBUG
@MainActor
enum SKMergeFallProbu {
    /// Dokunuş aralığı — insan temposu, satır adımından uzun değil.
    static let aralikMs = 650

    static func kos(_ oyun: SKMergeFallOyunu) async {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_mf_oto"), ix + 1 < a.count, let n = Int(a[ix + 1]) else { return }
        // Canlı fiyat + sunucu hazır olana dek bekle (en çok 30 sn).
        for _ in 0..<60 where !oyun.baslatilabilir {
            try? await Task.sleep(for: .milliseconds(500))
        }
        oyun.basla()
        for _ in 0..<20 where oyun.asama != .canli {
            try? await Task.sleep(for: .milliseconds(250))
        }
        var birakilan = 0
        while oyun.asama == .canli, n <= 0 || birakilan < n {
            try? await Task.sleep(for: .milliseconds(aralikMs))
            guard oyun.akiyor, let d = oyun.defter, let p = d.parca else { continue }
            oyun.sutunaDokun(n < 0 ? enDolu(d) : sutunSec(d, kademe: p.kademe))
            birakilan += 1
        }
        print("[skMF] probe bitti: \(birakilan) kapak · aşama \(oyun.asama)")
    }

    static func enDolu(_ d: SKMergeFallDefter) -> Int {
        (0..<SKMergeFall.sutun).min { SKMergeFall.inisSatiri(d.hucreler, sutun: $0) < SKMergeFall.inisSatiri(d.hucreler, sutun: $1) } ?? 0
    }

    static func sutunSec(_ d: SKMergeFallDefter, kademe: Int) -> Int {
        var enIyi = 0
        var enIyiPuan = Int.min
        for c in 0..<SKMergeFall.sutun {
            let r = SKMergeFall.inisSatiri(d.hucreler, sutun: c)
            guard r >= 0 else { continue }
            var puan = r  // alçak sütun (büyük r) önde
            func es(_ cc: Int, _ rr: Int) -> Bool {
                guard cc >= 0, cc < SKMergeFall.sutun, rr >= 0, rr < SKMergeFall.satir else { return false }
                return d.hucreler[SKMergeFall.hucreIndeksi(sutun: cc, satir: rr)]?.kademe == kademe
            }
            if es(c, r + 1) { puan += 100 }
            if es(c - 1, r) || es(c + 1, r) { puan += 50 }
            if puan > enIyiPuan { enIyiPuan = puan; enIyi = c }
        }
        return enIyi
    }
}
#endif
