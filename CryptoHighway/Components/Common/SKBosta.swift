//
//  SKBosta.swift
//  CryptoHighway
//
//  X256 (TF 2017 öncesi) — "ana thread GERÇEKTEN boşa düşünce çalıştır".
//
//  Neden `DispatchQueue.main.async` değil — ÖLÇÜLDÜ (`X256-kare/deney3…7`, probe: uykudan uykuya kesintisiz
//  meşgul aralık): Pro'nun ilk açılışı `async` atlamalarıyla üç tura bölünmüştü ama turlar ARDIŞIK koşuyordu
//  (aralarında uyku yok) → Instruments aynı 375–445 ms'yi tek takılma sayıyordu. `async` sıradaki turda koşar;
//  run loop o arada uyumaz, dokunuş ve kare araya giremez.
//
//  Bu yardımcı işi, ana run loop en az `enAzUyku` kadar uyuduktan (yani bekleyen iş kalmayıp kare ekrana
//  gittikten) SONRAKİ uyanışta koşar. Uyku hiç gelmezse (sürekli iş) `enGec` sonra yine koşar: iş kaybolmaz.
//

import Foundation
import QuartzCore

enum SKBosta {
    /// Bu kadar uyku "boşa düştü" sayılır (bir karenin üçte biri; tik animasyonu kareleri arasındaki boşluk ≈ 9 ms).
    static let enAzUyku: CFTimeInterval = 0.005
    /// Uyku hiç gelmezse işin koşacağı en geç an.
    static let enGec: TimeInterval = 0.3

    private final class Kutu {
        var gozcu: CFRunLoopObserver?
        var uykuBasi: CFTimeInterval = 0
        var bitti = false
    }

    /// Ana thread'den çağrılır. `isi` tam bir kez, ana thread'de koşar.
    static func calistir(_ isi: @escaping () -> Void) {
        dispatchPrecondition(condition: .onQueue(.main))
        let kutu = Kutu()
        let kos = {
            guard !kutu.bitti else { return }
            kutu.bitti = true
            if let g = kutu.gozcu { CFRunLoopRemoveObserver(CFRunLoopGetMain(), g, .commonModes) }
            kutu.gozcu = nil
            isi()
        }
        let etkinlik = CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.afterWaiting.rawValue
        kutu.gozcu = CFRunLoopObserverCreateWithHandler(nil, etkinlik, true, CFIndex.max - 1) { _, etkinlik in
            let simdi = CACurrentMediaTime()
            if etkinlik == .beforeWaiting {
                kutu.uykuBasi = simdi
            } else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {
                kos()
            }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), kutu.gozcu, .commonModes)
        DispatchQueue.main.asyncAfter(deadline: .now() + enGec) { kos() }
    }
}
