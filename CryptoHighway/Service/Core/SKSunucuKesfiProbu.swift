//
//  SKSunucuKesfiProbu.swift
//  CryptoHighway
//
//  2026-09-28 · dal `sk-bonjour` — `-sk_kesif_probe`: sunucu keşfinin KARE
//  KANITI. Yalnız DEBUG; Release ikilisinde bu dosyadan tek sembol yok.
//
//  NE ÖLÇER: gerçek `APIConfig.adres` (keşif → gömülü → nil sırası) ve o
//  adrese gerçek bir istek (`GET /app-disclaimer`, bayraksız uç, önbelleksiz, 3 sn). Her
//  saniye yeniden. `AppCoordinator.probeConnectivity` ile aynı ölçüt: HERHANGİ
//  bir HTTP cevabı = sunucu var; cevap yoksa OFFLINE. Sahte durum yok.
//  Oyuncu ekranı değildir (inşaatçı notu oyuncuya ulaşmaz): kökü yalnız bu
//  argümanla kurulur, faz gözlemcisi ve oturum KURULMAZ.
//

#if DEBUG
import SwiftUI

enum SKSunucuKesfiProbuKapisi {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_kesif_probe") }
}

struct SKSunucuKesfiProbu: View {
    @State private var durum: SKSunucuKesfi.Durum = .kapali
    @State private var etkin: URL?
    @State private var kaynak = "—"
    @State private var yanit = "…"
    @State private var canli: Bool?
    // X419 (#183) — `@State`: düz `let` iken struct her yeniden kurulumda yeni yayıncı doğurur,
    // `.onReceive` yeniden abone olur ve tik dolmayabilir (TopNavigatorBar'da 100 sn'de 0 tik ölçüldü).
    @State private var saat = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(verbatim: "PROBE").rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)
            HStack(spacing: 8) {
                Circle().fill(renk).frame(width: 10, height: 10)
                Text(baslik).rdlYazi(.buyukDeger).foregroundStyle(renk)
            }
            satir("BONJOUR", SKSunucuKesfi.acik ? "on · \(SKSunucuKesfi.servisTuru ?? "—")" : "off (build)")
            satir("SERVICE", SKSunucuKesfiKurali.servisAdi)
            satir("DISCOVERY", durumMetni)
            satir("SOURCE", kaynak)
            satir("ACTIVE BASE", etkin?.absoluteString ?? "none")
            satir("EMBEDDED", APIConfig.gomuluAdres?.absoluteString ?? "none")
            satir("REQUEST", yanit)
            Spacer()
        }
        .padding(24)
        .padding(.top, 48)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.rdlZemin.ignoresSafeArea())
        .onReceive(saat) { _ in olc() }
        .onAppear { olc() }
    }

    private var renk: Color {
        switch canli {
        case .some(true): return .rdlVeri
        case .some(false): return .rdlZarar
        case .none: return .rdlSoluk
        }
    }

    private var baslik: String {
        switch canli {
        case .some(true): return "SERVER · ONLINE"
        case .some(false): return "SERVER · OFFLINE"
        case .none: return "SERVER · …"
        }
    }

    private var durumMetni: String {
        switch durum {
        case .kapali: return "off"
        case .araniyor: return "searching"
        case .bulundu(let u): return "found · \(u.absoluteString)"
        case .izinYok: return "permission-denied"
        case .hata(let h): return "error · \(h)"
        }
    }

    private func satir(_ ad: String, _ deger: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(ad).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)
            Text(deger).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
        }
    }

    private func olc() {
        durum = SKSunucuKesfi.shared.durum
        etkin = APIConfig.adres
        kaynak = SKSunucuKesfi.shared.bulunan != nil
            ? "Bonjour discovery"
            : (APIConfig.gomuluAdres != nil ? "embedded SKAPIBase" : "none")
        guard let taban = etkin else {
            canli = false
            yanit = "no address"
            return
        }
        let istek = URLRequest(
            url: taban.appendingPathComponent("app-disclaimer"),
            cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
            timeoutInterval: 3)
        URLSession.shared.dataTask(with: istek) { _, cevap, hata in
            let h = cevap as? HTTPURLResponse
            let metin = h.map { "GET /app-disclaimer → HTTP \($0.statusCode)" }
                ?? "no response · \((hata as? URLError)?.code.rawValue ?? 0)"
            DispatchQueue.main.async {
                canli = h != nil
                yanit = metin
            }
        }.resume()
    }
}
#endif
