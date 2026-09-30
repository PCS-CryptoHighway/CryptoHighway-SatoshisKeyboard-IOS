//
//  SKSunucuKesfi.swift
//  CryptoHighway
//
//  2026-09-28 · dal `sk-bonjour` — TestFlight derlemesi yerel sunucuyu
//  ADIYLA DEĞİL, SERVİS TÜRÜYLE bulur.
//
//  ═══ ÖLÇÜLEN KUSUR ══════════════════════════════════════════════════════
//  TF 2001–2008 Mac'in o günkü Wi-Fi adresini ikiliye gömdü (`SKAPIBase`).
//  Modem adresi başka cihaza verdi (ORKESTRA-ARSIV 09-24 10:1x: .104 artık
//  başka bir cihaz) ve telefondaki build OFFLINE açıldı; modemde sabit adres
//  yapılamıyor. Her IP değişimi = yeni build.
//
//  ═══ ÇARE ═══════════════════════════════════════════════════════════════
//  Sunucu (`Server/src/core/process/bonjour-yayini.ts`, `SK_BONJOUR_ENABLED`
//  ile, yalnız dev) yerel ağda `_skgame._tcp` türünde "SK Dev Server" adıyla
//  yayın yapar. Burada `NWBrowser` o türü arar, adı tutan servisi TCP ile
//  IPv4'e çözer ve `APIConfig.adres` o IP'yi kullanır. Sıra TEK kuralda
//  (`SKSunucuKesfiKurali.etkin`): keşif → gömülü adres → OFFLINE.
//
//  ═══ ANONİMLİK ══════════════════════════════════════════════════════════
//  Mac'in makine adı (`….local`) kişisel ad taşıyabilir: ne koda ne ikiliye
//  girer, çözülen şey IP'dir. Servis türü tek kaynakta: Info.plist
//  `NSBonjourServices` (iOS'un yerel ağ izni de onu okur).
//
//  ═══ APP STORE DERLEMESİ ARAMAZ ═════════════════════════════════════════
//  Keşif yalnız `SKBonjourKesfi = YES` derlemede koşar (Debug + testflight.sh).
//  Release varsayılanı NO: tarayıcı kurulmaz, yerel ağ izni sorulmaz.
//
//  Nöbet: `tools/numbers/sunucu_kesfi_guard.py` (+ probe, mutasyon).
//

import Foundation
import Network
import UIKit

extension Notification.Name {
    /// Keşif yeni (ya da değişen) bir sunucu adresi buldu. `object` = `URL`.
    static let skSunucuAdresiDegisti = Notification.Name("sk.sunucuAdresiDegisti")
}

final class SKSunucuKesfi {
    static let shared = SKSunucuKesfi()

    enum Durum: Equatable {
        /// Derlemede keşif kapalı (App Store) ya da servis türü okunamadı.
        case kapali
        case araniyor
        case bulundu(URL)
        /// Oyuncu yerel ağ iznini vermedi — dürüst OFFLINE (gömülü adres de düşer).
        case izinYok
        case hata(String)
    }

    /// Derleme anahtarı: Info.plist `SKBonjourKesfi` = `$(SK_BONJOUR_KESFI)`.
    static let acik = SKSunucuKesfiKurali.acikMi(
        Bundle.main.object(forInfoDictionaryKey: "SKBonjourKesfi"))
    /// Servis türü: Info.plist `NSBonjourServices` (tek kaynak).
    static let servisTuru = SKSunucuKesfiKurali.servisTuru(
        Bundle.main.object(forInfoDictionaryKey: "NSBonjourServices"))

    /// Açılış kapısının tavanı: ilk ağ çağrıları keşfi en çok bu kadar bekler
    /// (splash videosunun arkasında). Bulunamazsa gömülü adresle devam edilir.
    static let acilisTavani: TimeInterval = 1.5
    /// Tek bir TCP çözümünün tavanı — asılı bağlantı kuyrukta kalmaz.
    static let cozumTavani: TimeInterval = 4

    static let loopbackSerbest: Bool = {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }()

    private let kuyruk = DispatchQueue(label: "sk.sunucuKesfi", qos: .userInitiated)
    private let kilit = NSLock()
    private var _bulunan: URL?
    private var _durum: Durum = .kapali
    private var bekleyenler: [() -> Void] = []
    // Yalnız `kuyruk`ta dokunulur:
    private var tarayici: NWBrowser?
    private var servisler: [NWEndpoint] = []
    private var cozumler: [String: NWConnection] = [:]
    private var oneGelisGozcusu: NSObjectProtocol?

    private init() {}

    /// Bu oturumda keşifle bulunan taban (`nil` = henüz yok / kapalı).
    var bulunan: URL? { kilit.withLock { _bulunan } }
    var durum: Durum { kilit.withLock { _durum } }

    /// `AppDelegate` açılışta bir kez çağırır; tekrarı zararsızdır.
    func baslat() {
        guard Self.acik, let tur = Self.servisTuru else { return }
        kuyruk.async { [self] in
            guard tarayici == nil else { return }
            let parametre = NWParameters()
            parametre.includePeerToPeer = false
            let t = NWBrowser(for: .bonjour(type: tur, domain: "local."), using: parametre)
            t.stateUpdateHandler = { [weak self] in self?.tarayiciDurumu($0) }
            t.browseResultsChangedHandler = { [weak self] sonuclar, _ in self?.sonuclar(sonuclar) }
            tarayici = t
            yaz(.araniyor)
            t.start(queue: kuyruk)
        }
        // Adres oturum arasında değişmiş olabilir (DHCP): öne gelişte yeniden çöz.
        oneGelisGozcusu = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification, object: nil, queue: nil
        ) { [weak self] _ in
            guard let self else { return }
            self.kuyruk.async { self.servisler.forEach(self.coz) }
        }
    }

    /// Açılış kapısı — keşif kapalıysa ya da adres zaten bulunduysa `devam`
    /// SENKRON koşar (davranış bugünküyle aynı). Açıksa en çok `tavan` bekler;
    /// bulunur bulunmaz ya da tavan dolunca ana kuyrukta BİR KEZ koşar.
    func bekle(tavan: TimeInterval = SKSunucuKesfi.acilisTavani, _ devam: @escaping () -> Void) {
        guard Self.acik, Self.servisTuru != nil, bulunan == nil else { devam(); return }
        var kostu = false
        let birKez: () -> Void = {
            dispatchPrecondition(condition: .onQueue(.main))
            guard !kostu else { return }
            kostu = true
            devam()
        }
        kilit.withLock { bekleyenler.append { DispatchQueue.main.async(execute: birKez) } }
        DispatchQueue.main.asyncAfter(deadline: .now() + tavan, execute: birKez)
    }

    // MARK: - Tarayıcı (yalnız `kuyruk`)

    private func tarayiciDurumu(_ s: NWBrowser.State) {
        switch s {
        case .failed(let e), .waiting(let e):
            if case .dns(let kod) = e, kod == DNSServiceErrorType(kDNSServiceErr_PolicyDenied) {
                yaz(.izinYok)
            } else if bulunan == nil {
                yaz(.hata("\(e)"))
            }
            #if DEBUG
            print("[skKesif] tarayıcı: \(e)")
            #endif
        default:
            break
        }
    }

    private func sonuclar(_ s: Set<NWBrowser.Result>) {
        servisler = s.compactMap { r in
            guard case let .service(ad, _, _, _) = r.endpoint, ad == SKSunucuKesfiKurali.servisAdi
            else { return nil }
            return r.endpoint
        }
        servisler.forEach(coz)
    }

    /// Servisi IPv4 + porta çözer: kısa bir TCP bağlantısı açılır, yolun uzak
    /// ucundan IP okunur, bağlantı kapatılır. Ad (`….local`) hiç saklanmaz.
    private func coz(_ uc: NWEndpoint) {
        let anahtar = "\(uc)"
        guard cozumler[anahtar] == nil else { return }
        let parametre = NWParameters.tcp
        if let ip = parametre.defaultProtocolStack.internetProtocol as? NWProtocolIP.Options {
            ip.version = .v4
        }
        let baglanti = NWConnection(to: uc, using: parametre)
        cozumler[anahtar] = baglanti
        baglanti.stateUpdateHandler = { [weak self, weak baglanti] st in
            guard let self, let baglanti else { return }
            switch st {
            case .ready:
                if case let .hostPort(host, port)? = baglanti.currentPath?.remoteEndpoint,
                   case let .ipv4(a) = host,
                   let url = SKSunucuKesfiKurali.adres(
                       ipv4: [UInt8](a.rawValue), port: port.rawValue,
                       loopbackSerbest: Self.loopbackSerbest) {
                    self.bulundu(url)
                } else {
                    #if DEBUG
                    print("[skKesif] çözülen uç kabul edilmedi (özel ağ IPv4 değil)")
                    #endif
                }
                self.birak(anahtar)
            case .failed, .waiting:
                self.birak(anahtar)
            default:
                break
            }
        }
        baglanti.start(queue: kuyruk)
        kuyruk.asyncAfter(deadline: .now() + Self.cozumTavani) { [weak self] in
            self?.birak(anahtar)
        }
    }

    private func birak(_ anahtar: String) {
        cozumler.removeValue(forKey: anahtar)?.cancel()
    }

    private func bulundu(_ url: URL) {
        let (degisti, bekleyen): (Bool, [() -> Void]) = kilit.withLock {
            let d = _bulunan != url
            _bulunan = url
            _durum = .bulundu(url)
            let b = bekleyenler
            bekleyenler = []
            return (d, b)
        }
        bekleyen.forEach { $0() }
        guard degisti else { return }
        #if DEBUG
        print("[skKesif] bulundu: \(url.absoluteString)")
        #endif
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .skSunucuAdresiDegisti, object: url)
        }
    }

    private func yaz(_ d: Durum) {
        kilit.withLock { _durum = d }
    }
}
