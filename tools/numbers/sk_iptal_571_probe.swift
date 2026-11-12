//
//  sk_iptal_571_probe.swift — `sk_iptal_571_guard` D1 yasası (Blok 571 · 566 kökü)
//
//  Nöbet `CryptoHighway/SK/**` içindeki HER `ilkDeger` kopyasını kaynaktan keser, `ilkDeger_N` adıyla aşağıdaki
//  kopya işaretinin yerine ve tabloya koyar; bu dosya swiftc'de derlenip koşar. Ağ yok: yayıncılar Combine'ın kendi
//  `Just` · `Empty` · `Fail` · gecikmeli `Just`idir (iptal davranışı gerçek `AsyncThrowingPublisher`dan ölçülür).
//

import Combine
import Foundation

// KOPYALAR

typealias Kopya = (String, (AnyPublisher<Int, Error>) async throws -> Int)

let KOPYALAR: [Kopya] = [
// TABLO
]

@main
enum Probe {
    static var iddia = 0
    static var kirmizi = 0

    static func dogrula(_ kosul: Bool, _ satir: String) {
        iddia += 1
        if !kosul {
            kirmizi += 1
            print("D1 \(satir)")
        }
    }

    /// Hata ne: `iptal` · `URLError <kod>` · `değer <n>` · başka.
    static func sonuc(_ is_: @escaping () async throws -> Int, iptalEt: Bool) async -> String {
        let t = Task { () -> String in
            do { return "değer \(try await is_())" }
            catch is CancellationError { return "iptal" }
            catch let u as URLError { return "URLError \(u.code.rawValue)" }
            catch { return "başka \(type(of: error))" }
        }
        if iptalEt {
            try? await Task.sleep(for: .milliseconds(100))
            t.cancel()
        }
        return await t.value
    }

    static func main() async {
        for (ad, f) in KOPYALAR {
            let deger = await sonuc({ try await f(Just(7).setFailureType(to: Error.self).eraseToAnyPublisher()) }, iptalEt: false)
            dogrula(deger == "değer 7", "\(ad): değer gelen akış değerini döndürmeli (\(deger))")

            let bos = await sonuc({ try await f(Empty(completeImmediately: true).eraseToAnyPublisher()) }, iptalEt: false)
            dogrula(bos == "URLError \(URLError.cannotParseResponse.rawValue)",
                    "\(ad): iptalsiz boş akış yine -1017 olmalı — davranış değişmemeli (\(bos))")

            let ag = await sonuc({ try await f(Fail(error: URLError(.notConnectedToInternet)).eraseToAnyPublisher()) }, iptalEt: false)
            dogrula(ag == "URLError \(URLError.notConnectedToInternet.rawValue)",
                    "\(ad): gerçek ağ hatası olduğu gibi geçmeli — OFFLINE gerçek ağda kalır (\(ag))")

            let gec = Just(7).delay(for: .seconds(3), scheduler: DispatchQueue.global())
                .setFailureType(to: Error.self).eraseToAnyPublisher()
            let iptal = await sonuc({ try await f(gec) }, iptalEt: true)
            dogrula(iptal == "iptal", "\(ad): iptal edilen görev CancellationError vermeli, -1017 (OFFLINE) değil (\(iptal))")
        }
        dogrula(KOPYALAR.count >= 14, "kopya tablosu \(KOPYALAR.count) < 14")
        print("HUKUM iddia=\(iddia) kirmizi=\(kirmizi)")
    }
}
