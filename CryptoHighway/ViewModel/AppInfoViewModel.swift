//
//  AppInfoViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.12.2025.
//

import Combine
import Foundation
import UIKit

/// SEMANTİK SÜRÜM KARŞILAŞTIRMASI — saf mantık, UIKit/Combine bağımlılığı YOK.
///
/// ═══ KAPATILAN KUSUR (2026-08-22 · PK-guvenlik-02) ═══════════════════════
/// Sunucu `/app-info/IOS` ucundan `minVersion` gönderiyordu ve model alanı
/// (`AppInfoService.swift` SEMBOL `let minVersion: String`) yıllardır
/// duruyordu — ama zincir İKİ YERDEN birden kopuktu:
///   1. `AppInfoViewModel.getAppInfo()` HİÇBİR YERDEN çağrılmıyordu
///      (`grep -rn 'getAppInfo(' → yalnız tanım + servis çağrısı),
///   2. çağrılsa bile `minVersion` hiçbir yerde OKUNMUYORDU.
/// Yani sahadaki bozuk bir build'i durduracak TEK mekanizma ölüydü.
///
/// ═══ NEDEN STRING KARŞILAŞTIRMASI DEĞİL ══════════════════════════════════
/// `"1.10.0" < "1.9.0"` sözlük sırasına göre DOĞRUDUR ("1" < "9"). Yani
/// onuncu minor sürüm dokuzuncudan küçük sayılırdı ve iki yönde birden
/// yanılırdı: gerçekten eski bir build kapıdan geçer, güncel oyuncular
/// topluca kilitlenirdi. Karşılaştırma bileşen bileşen SAYISALDIR.
///
/// ═══ FAIL-OPEN ═══════════════════════════════════════════════════════════
/// Şüphede DAİMA `false`. Sunucuda bir seed hatası (`minVersion: ""`,
/// `"latest"`, `"1.2.3-beta"`) tüm oyuncuları ekrandan atmaz — kapı KAPALI
/// kalır. Bir zorla-güncelleme kolunun yanlış tetiklenmesi, hiç tetiklenmemesinden
/// pahalıdır.
///
/// ⚠ Bu blok tek başına derlenip KOŞULUYOR: `tools/numbers/min_version_zinciri_guard.py`
/// enum'ı kaynaktan söker, `swiftc` ile derler ve "1.9.0 < 1.10.0" dahil sekiz
/// vakayı çalıştırır. Bağımlılık eklenirse nöbet kırmızıya döner — kasıtlıdır.
enum SemanticVersion {

    /// `"1.10.2"` → `[1, 10, 2]`. Eksik bileşen 0 sayılır (`"2.0"` → `[2, 0, 0]`).
    /// Sayı olmayan, negatif, boş ya da 3'ten fazla bileşenli girdi `nil` döner —
    /// çağıran bunu FAIL-OPEN olarak yorumlar.
    static func components(_ raw: String?) -> [Int]? {
        guard let raw, !raw.isEmpty else { return nil }
        let parcalar = raw.split(separator: ".", omittingEmptySubsequences: false)
        guard !parcalar.isEmpty, parcalar.count <= 3 else { return nil }
        var sayilar: [Int] = []
        for parca in parcalar {
            guard let n = Int(parca), n >= 0 else { return nil }
            sayilar.append(n)
        }
        while sayilar.count < 3 { sayilar.append(0) }
        return sayilar
    }

    /// `current` sürümü `required`ın ALTINDA mı?
    /// İkisinden biri okunamıyorsa `false` (FAIL-OPEN).
    static func isBelow(_ current: String?, _ required: String?) -> Bool {
        guard let simdi = components(current),
              let gereken = components(required) else { return false }
        for i in 0..<3 where simdi[i] != gereken[i] {
            return simdi[i] < gereken[i]
        }
        return false
    }
}

final class AppInfoViewModel: ObservableObject {

    @Published var getAppInfoLoading: Bool = false
    @Published var getAppInfoError: String? = nil
    @Published var appInfo: AppInfo?

    var localAppVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            ?? "Unknown"
    }

    var localBuildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    }

    /// Sürüm satırının TEK gösterim kaynağı: "1.2 (241)".
    /// The Reader'ın bulgusu (2026-08-14): Settings yalnız "1.2" basıyordu —
    /// telefona hangi build'in geldiği AYIRT EDİLEMİYORDU; build ritminin
    /// ("telefona attım, bak") doğrulama zinciri kördü. Build numarası artık
    /// her zaman görünür; Debug kurulumlar "· dev" eki taşır ki kablodan
    /// atılan yerel build ile TestFlight build'i karışmasın.
    var localVersionDisplay: String {
        #if DEBUG
        return "\(localAppVersion) (\(localBuildNumber)) · dev"
        #else
        return "\(localAppVersion) (\(localBuildNumber))"
        #endif
    }

    var localPlatformName: String {
        UIDevice.current.systemName
    }

    /// Sunucunun dayattığı asgari sürümün ALTINDA mıyız? Zorla-güncelleme
    /// perdesinin TEK karar noktası (`AppCoordinator` SEMBOL `enforceMinVersionGate`).
    ///
    /// `appInfo` daha gelmediyse `nil`dir → `false`. Yani ağ cevabı gelmeden
    /// kimse ekrandan atılmaz; kapı ancak sunucu AÇIKÇA daha yüksek ve
    /// AYRIŞTIRILABİLİR bir sürüm söylediğinde kapanır (FAIL-OPEN).
    var isBelowMinVersion: Bool {
        SemanticVersion.isBelow(localAppVersion, appInfo?.minVersion)
    }

    private var cancellables = Set<AnyCancellable>()

    //MARK: Get App Info
    func getAppInfo(onSuccess: (() -> Void)? = nil) {
        getAppInfoLoading = true
        getAppInfoError = nil

        AppInfoService.shared.getAppInfo()
            .mapError { $0 as Error }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.getAppInfoLoading = false
                self.getAppInfoError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.getAppInfoError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.appInfo = resp.data
            }
            .store(in: &cancellables)
    }
}
