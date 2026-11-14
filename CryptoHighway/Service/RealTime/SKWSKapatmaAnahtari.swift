//
//  SKWSKapatmaAnahtari.swift
//  CryptoHighway · istemci WS kapatma anahtarı — ölçüm aracı (X233 · YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  X227 yedek fiyat kipinin iki hâli simde kareye alınamıyordu: «uygulamanın soketi kopuk, Server canlı» (fiyat
//  `/market/prices.olcum` yedeğinden, rozet LIVE) ve «Server akışı ölü» (olcum'da coin yok → OFFLINE). Canlı 3000'in
//  akışı kapatılamaz; uçak kipi yedek isteği de keser. Bu anahtar yalnız İSTEMCİ soketini açtırmaz:
//  `-sk_ws_kapali` başlatma argümanıyla `RealTimeService.connectInternal` görev kurmadan döner (durum `.disconnected`
//  kalır, geri çekilme döngüsü kurulmaz). REST, yedek yoklama ve Server'ın kendi akışı aynen sürer.
//  Kalıcı yazım yok (UserDefaults değil, yalnız argüman). Release'te bu dosya boştur; nöbet: `x233_ws_anahtari_guard`.
//

#if DEBUG
import Foundation

enum SKWSKapatmaAnahtari {
    /// `-sk_ws_kapali` başlatma argümanı verildiyse istemci soketi hiç açılmaz.
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_ws_kapali") }
}
#endif
