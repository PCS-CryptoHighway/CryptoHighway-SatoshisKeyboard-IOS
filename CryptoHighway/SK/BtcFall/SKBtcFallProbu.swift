//
//  SKBtcFallProbu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL kare kapısı (I5-e) — DEBUG-ONLY
//
//  🔴 `-sk_btcfall_oto <n>` — "orta" ve "bitiş" kareleri bir koşu ister; koşu
//  DOKUNUŞ ister ve bu Mac'te simülatöre dokunuş sürülemiyor (`xcode-select`
//  CommandLineTools, proje `CLAUDE.md` §9). Emsal `-sk_mf_oto` (I5-c): kapı
//  oyuncunun dokunuşunun çağırdığı KODUN KENDİSİNİ çağırır —
//  `SKBtcFallOyunu.basla()`, `SKBtcFallSahnesi.eldekiniTasi(_:)` + `birak()`,
//  `SKBtcFallOyunu.gucTusu(_:)` + `SKBtcFallSahnesi.secimeDokun(_:)`. Sunucu
//  gerçek, tohum gerçek, fizik gerçek; skor yine sunucunun denetimi. Kayıt
//  oynatma DEĞİL: nişan o anki tahtadan seçilir, yazılı defter yok.
//
//  · n > 0: n top bırakır, sonra durur (koşu canlı kalır — "orta" karesi).
//  · n == 0: kutu taşana dek bırakır (aynı kademeli topun üstüne nişan).
//  · n < 0: kutu taşana dek, hep SOL kenara bırakır — "bitiş" saniyeler sürsün.
//  `-sk_btcfall_guc`: 6. düşürmeden sonra stok varsa dört gücü birer kez
//  kullanır (5 sn beklemeye uyarak).
//
//  ⚠ RELEASE'te gövdesi BOŞTUR.
//

import SwiftUI

extension View {
    func skBtcFallProbu(_ oyun: SKBtcFallOyunu) -> some View {
        #if DEBUG
        return task { await SKBtcFallProbu.kos(oyun) }
        #else
        return self
        #endif
    }
}

#if DEBUG
@MainActor
enum SKBtcFallProbu {
    /// Bırakma aralığı — insan temposu, yeni top aralığından (0,65 sn) uzun.
    static let aralikMs = 800

    static func kos(_ oyun: SKBtcFallOyunu) async {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_btcfall_oto"), ix + 1 < a.count, let n = Int(a[ix + 1]) else { return }
        let gucler = a.contains("-sk_btcfall_guc")
        print("[skBTC] doku belleği \(String(format: "%.2f", SKBtcFallVarlik.dokuBellegiMB)) MB")
        for _ in 0..<60 where !oyun.baslatilabilir && oyun.asama != .canli {
            try? await Task.sleep(for: .milliseconds(500))
        }
        if oyun.asama != .canli { oyun.basla() }
        for _ in 0..<40 where oyun.asama != .canli {
            try? await Task.sleep(for: .milliseconds(250))
        }
        var birakilan = 0
        var kalanGuc = gucler ? SKBtcFallGucu.allCases : []
        let s = oyun.sahne
        while oyun.asama == .canli, n <= 0 || birakilan < n {
            try? await Task.sleep(for: .milliseconds(aralikMs))
            if birakilan >= 6, let g = kalanGuc.first {
                if await gucKullan(g, oyun) { kalanGuc.removeFirst() }
                continue
            }
            guard s.birakilabilir, let e = s.eldeki else { continue }
            s.eldekiniTasi(n < 0 ? s.eldekiSinir.lowerBound : nisan(s, kademe: e.kademe))
            s.birak()
            birakilan += 1
        }
        print("[skBTC] probe bitti: \(birakilan) top · aşama \(oyun.asama)")
    }

    /// Aynı kademeli en yüksek topun üstü; yoksa en alçak yer.
    private static func nisan(_ s: SKBtcFallSahnesi, kademe: Int) -> CGFloat {
        let aday = s.toplar.filter { $0.kademe == kademe && !$0.birlesiyor }.max { $0.position.y < $1.position.y }
        if let aday { return aday.position.x }
        let sinir = s.eldekiSinir
        let dilim = (sinir.upperBound - sinir.lowerBound) / 6
        let sutunlar = (0...6).map { sinir.lowerBound + CGFloat($0) * dilim }
        return sutunlar.min { yukseklik(s, $0) < yukseklik(s, $1) } ?? 0
    }

    private static func yukseklik(_ s: SKBtcFallSahnesi, _ x: CGFloat) -> CGFloat {
        s.toplar.filter { abs($0.position.x - x) < SKBtcFallVarlik.yaricap($0.kademe) * SKBtcFallSahnesi.ptm }
            .map(\.position.y).max() ?? -.infinity
    }

    private static func gucKullan(_ g: SKBtcFallGucu, _ oyun: SKBtcFallOyunu) async -> Bool {
        guard oyun.kalanStok(g) > 0 else { return true }
        guard oyun.gucKullanilabilir(g) else { return false }
        oyun.gucTusu(g)
        // Her dokunuştan ÖNCE güncel konum okunur: toplar fizikle kayar
        // (ilk yazım listeyi baştan alıyordu → ikinci dokunuş ıskaladı, ölçüldü).
        for _ in 0..<SKBtcFallSahnesi.hedefSayisi(g) {
            try? await Task.sleep(for: .milliseconds(300))
            guard oyun.secilenGuc == g, let k = oyun.sahne.secilebilirler.first else { break }
            oyun.sahne.secimeDokun(k.konum)
        }
        if oyun.secilenGuc == g { oyun.gucTusu(g) }   // hedef yoksa vazgeç (tuşa yeniden basmak)
        print("[skBTC] güç \(g.rawValue) kullanıldı · kalan \(oyun.kalanStok(g))")
        return true
    }
}
#endif
