"""
`x461_cevrimdisi_donus_guard` mutasyon sınavı (sk-orkestra #461).

Kaynağı GEÇİCİ bir kopyaya alır (yalnız `CryptoHighway/` `.swift` dosyaları + nöbet; çalışma ağacına yazmaz), her
mutasyonu tek tek uygular ve nöbetin KIRMIZI (1) döndüğünü ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol
mutantları YEŞİL kalmalı. Çapa tek değilse «KURULAMADI» (sayılmaz, sınav düşer).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = "tools/numbers/x461_cevrimdisi_donus_guard.py"
K = "CryptoHighway/Coordinators/AppCoordinator.swift"
N = "CryptoHighway/Service/NetworkMonitor.swift"
Y = "CryptoHighway/Service/CevrimdisiDonusYoklamasi.swift"
B = "CryptoHighway/View/Main/MaintenanceView/MaintenanceView.swift"

MUTASYONLAR = [
    ("M1 perde yoklamayı başlatmaz (19 dk olayı geri)", K,
     "        cevrimdisiYoklama.baslat(\n", "        _ = cevrimdisiYoklama\n        _ = (\n"),
    ("M2 perde kalkınca döngü sürer", K,
     "        cevrimdisiYoklama.durdur()\n", ""),
    ("M3 kanıt bayrağı dönmez (soket kapalı kalır)", K,
     "        NetworkMonitor.shared.yoklamaUlasti()\n        restorePreviousView()", "        restorePreviousView()"),
    ("M4 «Tekrar dene» eski hâline: bayrağa dokunmaz", K,
     "            self.baglantiKanitlandi()", "            self.restorePreviousView()"),
    ("M5 yol bildirimi hemen denemez", K,
     "                guard let self, self.isShowingNoInternet else { return }\n                self.cevrimdisiYoklama.hemenDene()\n            }\n            .store(in: &cancellables)\n\n        // #461: arkadayken",
     "                guard let self, self.isShowingNoInternet else { return }\n            }\n            .store(in: &cancellables)\n\n        // #461: arkadayken"),
    ("M6 arkada yoklama sürer", K,
     ".sink { [weak self] _ in self?.cevrimdisiYoklama.askiyaAl() }", ".sink { _ in }"),
    ("M7 yol işleyicisi duyurmaz", N,
     "            DispatchQueue.main.async { self.yolGuncellendi.send() }\n", ""),
    ("M8 geri çekilmesiz: sabit 1 sn", Y,
     "        WSGeriCekilme.gecikme(deneme: deneme, tavan: tavan)", "        _ = WSGeriCekilme.self; return 1"),
    ("M9 tavan 120 sn (çağrı kaçar)", Y,
     "    static let tavan: TimeInterval = 30", "    static let tavan: TimeInterval = 120"),
    ("M10 sıkı döngü: uyku yoklamadan sonra", Y,
     "                try? await Task.sleep(nanoseconds: UInt64(bekle * 1_000_000_000))\n                if Task.isCancelled { return }\n                if await yokla() {",
     "                if await yokla() {"),
    ("M11 «Tekrar dene» düğmesi gider", B,
     'title: AppLocale.t("common.tryAgain"),', 'title: "",'),
    ("M12 öne gelişte tazeleyen ekran dönüşü dinlemez (Train kökü)", "CryptoHighway/SK/Train/SKTrainKoku.swift",
     ".onReceive(SKBaglantiDonusu.donus)", ".onReceive(NotificationCenter.default.publisher(for: .init(\"x\")))"),
    ("M13 ders oynatıcı (P03 çağrı) ikizinin gövdesi ayrışır", "CryptoHighway/SK/Train/SKDersOynatici.swift",
     "        .onReceive(SKBaglantiDonusu.donus) { _ in\n            // Öne geliş: ritim yeniden kurulur (eski görev iptal; tek döngü).\n            onde = true\n            ritim += 1\n",
     "        .onReceive(SKBaglantiDonusu.donus) { _ in\n            // Öne geliş: ritim yeniden kurulur (eski görev iptal; tek döngü).\n            onde = true\n"),
    ("M14 sunum kapısı dönüş gözcüsü gider", "CryptoHighway/SK/Sunum/SKSunumPenceresi.swift",
     "forName: .skBaglantiDondu, object: nil", "forName: .init(\"x\"), object: nil"),
    ("M15 duyuru arkada da gider", N,
     "isConnected && !oldValue && UIApplication.shared.applicationState == .active", "isConnected && !oldValue"),
    ("M16 duyuru hiç gitmez", N,
     "                NotificationCenter.default.post(name: .skBaglantiDondu, object: nil)\n", ""),
    ("M17 prova Release'e sızar", K,
     "        #if DEBUG\n        // #461 prova", "        #if true\n        // #461 prova"),
    ("M18 ikinci tam sayfa çevrimdışı perde (rol)", "CryptoHighway/SK/Train/SKTrainKoku.swift",
     "import SwiftUI\n", "import SwiftUI\nprivate let x461Perde = AppLocale.t(\"maintenance.offline.title\")\n"),
    ("M19 yoklama kaynağı probe değil", K,
     "            probeConnectivity { tek.dondur($0) }", "            tek.dondur(false)"),
    ("M21 çıplak continuation (ikinci resume ölümcül)", K,
     "            let tek = TekAtisDevami(devam)\n            probeConnectivity { tek.dondur($0) }",
     "            probeConnectivity { devam.resume(returning: $0) }"),
    ("M20 bayrak yoklamada dönmez", N,
     "        if !isConnected { isConnected = true }", "        _ = isConnected"),
]
KONTROLLER = [
    ("K1 yorumda ikizsiz öne geliş bloğu", "CryptoHighway/SK/Train/SKTrainKoku.swift",
     "import SwiftUI\n", "import SwiftUI\n// .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in kok.yokla() }\n"),
    ("K2 öne gelişte yalnız bayrak yazan ekran (tazeleme yok)", "CryptoHighway/SK/Train/SKTrainKoku.swift",
     "import SwiftUI\n", "import SwiftUI\nprivate struct X461K: View { @State var onde = false\n var body: some View { Color.clear.onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in onde = true } } }\n"),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / NOBET)], env={**os.environ, "SK_X461_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=400).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        golge = Path(g)
        shutil.copytree(KOK / "CryptoHighway", golge / "CryptoHighway",
                        ignore=lambda d, ad: [a for a in ad if not (a.endswith(".swift") or (Path(d) / a).is_dir())])
        (golge / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / NOBET, golge / NOBET)
        if kos(golge) != 0:
            print("🔴 KURULAMADI: mutasyonsuz kopya yeşil değil")
            return 2
        olen, kurulamadi = 0, 0
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(golge, rel, eski, yeni)
            if asil is None:
                print(f"   ⚠ KURULAMADI {ad}")
                kurulamadi += 1
                continue
            rc = kos(golge)
            (golge / rel).write_text(asil, encoding="utf-8")
            if rc == 1:
                olen += 1
                print(f"   ✓ {ad}")
            else:
                print(f"   ✕ YAŞADI (rc={rc}) {ad}")
        kontrol_ok = 0
        for ad, rel, eski, yeni in KONTROLLER:
            asil = uygula(golge, rel, eski, yeni)
            if asil is None:
                print(f"   ⚠ KURULAMADI {ad}")
                kurulamadi += 1
                continue
            rc = kos(golge)
            (golge / rel).write_text(asil, encoding="utf-8")
            if rc == 0:
                kontrol_ok += 1
                print(f"   ✓ yeşil kaldı {ad}")
            else:
                print(f"   ✕ KONTROL KIRMIZI (rc={rc}) {ad}")
        print(f"MUTASYON {olen}/{len(MUTASYONLAR)} öldü · kontrol {kontrol_ok}/{len(KONTROLLER)} yeşil · kurulamadı {kurulamadi}")
        return 0 if olen == len(MUTASYONLAR) and kontrol_ok == len(KONTROLLER) and kurulamadi == 0 else 1


# Mutasyon koşusu nöbet DEĞİLDİR (kaynağı değiştirir): kuyruk tek parça yazılmaz (emsal odul_seridi_mutasyon).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
