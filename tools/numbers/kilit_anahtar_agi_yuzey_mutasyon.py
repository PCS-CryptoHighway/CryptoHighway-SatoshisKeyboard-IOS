#!/usr/bin/env python3
"""
THE WAY IN YÜZEYİ — mutasyon koşusu (indeks:21.10, 2026-09-12)
  nöbet: tools/numbers/kilit_anahtar_agi_yuzey_guard.py

  MW1 · çekirdeğe SwiftUI sızar (saflık ölür)          → Y1 kırmızı
  MW2 · eşik görünümde ÇIPLAK yazılır                  → Y2 kırmızı
  MW3 · crypto yuvası indeksi çıplak yazılır           → Y2 kırmızı
  MW4 ★ üçüncü yuva kapısı ActivityView'den sökülür    → Y3 kırmızı
  MW5 ★ terminal kapısı CryptoView'den sökülür         → Y3 kırmızı
  MW6 · klavye filtresi kaldırılır (first)             → Y4 kırmızı
  MW7 · sahte ilerleme sözlüğü sızar (`chance`)        → Y5 kırmızı
  MW8 · geri sayım sızar (`Timer`)                     → Y6 kırmızı
  MW9 · mağaza kapısı eklenir                          → Y7 kırmızı
  MW10 · ham hareket token'ı sızar                     → Y8 kırmızı
  MW11 · TR tablosundan anahtar silinir                → Y9 kırmızı
  MW12 · çözücü `AppLocale.t`ye düşer                  → Y10 kırmızı
  KONTROL · `badgeSlot(forSlot: cryptoYuvasi)` ADLI kalır → yeşil

⚠ KONTROL ilk yazımın yalancı-kırmızısını çiviler: `forSlot: 3` bir EŞİK
  değil bir ADRESTİR; nöbet ikisini karıştırıyordu.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HEDEFLER = {
    "cekirdek": IOS / "CryptoHighway/Components/KeyNetwork/KeyNetworkKapisi.swift",
    "gorunum": IOS / "CryptoHighway/Components/KeyNetwork/KeyNetworkSerit.swift",
    "metin": IOS / "CryptoHighway/Components/KeyNetwork/KeyNetworkMetin.swift",
    "activity": IOS / "CryptoHighway/View/Main/Activity/ActivityView.swift",
    "crypto": IOS / "CryptoHighway/View/Main/Terminal/CryptoView.swift",
    "tr": IOS / "CryptoHighway/Localization/tr.lproj/KeyNetwork.strings",
}
NOBET = IOS / "tools/numbers/kilit_anahtar_agi_yuzey_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-kilit-anahtar-agi"
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    c = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, c[0] if c else ""


def degis(ad, eski, yeni):
    h = HEDEFLER[ad]
    s = h.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok (%s): %r" % (ad, eski[:60])
    h.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def geri():
    for ad, yol in HEDEFLER.items():
        shutil.copyfile(YEDEK / (yol.name + "." + ad + ".orijinal"), yol)


def main():
    for ad, yol in HEDEFLER.items():
        shutil.copyfile(yol, YEDEK / (yol.name + "." + ad + ".orijinal"))
    ilk = {ad: sha(yol) for ad, yol in HEDEFLER.items()}
    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 34, rc, sat[:84]))
    if rc != 0:
        print("🔴 M0 yeşil değil — mutasyon koşulmaz.")
        geri()
        return 1
    sonuc = []

    def adim(ad, uygula, bekle_kirmizi=True):
        geri()
        uygula()
        rc, sat = kos()
        geri()
        ok = (rc != 0) == bekle_kirmizi
        print("%s %-46s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if bekle_kirmizi else "0", sat[:60]))
        sonuc.append(ok)

    adim("MW1 · çekirdeğe SwiftUI sızar", lambda: degis(
        "cekirdek", "import Foundation", "import Foundation\nimport SwiftUI"))
    adim("MW2 · eşik görünümde çıplak", lambda: degis(
        "gorunum", "private var kapi: KeyNetworkKapi {",
        "private var cıplakEsik: Bool { (lfaVM.badgeStatus?.equippedCount ?? 0) >= 3 }\n"
        "    private var kapi: KeyNetworkKapi {"))
    adim("MW3 · yuva indeksi çıplak", lambda: degis(
        "gorunum", "lfaVM.badgeSlot(forSlot: cryptoYuvasi)?", "lfaVM.badgeSlot(forSlot: 3)?"))
    adim("MW4 ★ üçüncü yuva kapısı sökülür", lambda: degis(
        "activity", "                    KeyNetworkSerit(kimlik: .ucuncuYuva)\n", ""))
    adim("MW5 ★ terminal kapısı sökülür", lambda: degis(
        "crypto", "                        KeyNetworkSerit(kimlik: .terminal)\n", ""))
    adim("MW6 · klavye filtresi kalkar", lambda: degis(
        "gorunum", "equippedItems.contains { $0.itemCode == klavyeKodu }",
        "equippedItems.first != nil"))
    adim("MW7 · sahte ilerleme sözlüğü sızar", lambda: degis(
        "gorunum", "    private var erisimEtiketi: String {",
        "    private var chanceText: String { \"\" }\n    private var erisimEtiketi: String {"))
    adim("MW8 · geri sayım sızar", lambda: degis(
        "gorunum", "    private var erisimEtiketi: String {",
        "    private var sayac2: Timer? { nil }\n    private var erisimEtiketi: String {"))
    adim("MW9 · mağaza kapısı eklenir", lambda: degis(
        "gorunum", "        .onAppear { varildi = true }",
        "        .onAppear { varildi = true; router.pushPurchase() }"))
    adim("MW10 · ham hareket token'ı sızar", lambda: degis(
        "gorunum", "RDLMotion.honest(RDLMotion.reveal)", ".easeInOut(duration: 0.3)"))
    adim("MW11 · TR tablosundan anahtar silinir", lambda: degis(
        "tr", '"wayin.lore"', '"wayin.loreSILINDI"'))
    adim("MW12 · çözücü AppLocale.t'ye düşer", lambda: degis(
        "gorunum", 'KeyNetworkMetin.t(kapi.durumAnahtari)', 'AppLocale.t(kapi.durumAnahtari)'))
    adim("KONTROL · yuva ADLI kalır", lambda: degis(
        "gorunum", "    private let cryptoYuvasi = 3",
        "    private let cryptoYuvasi = 3  // slot adresi, eşik DEĞİL"),
        bekle_kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(yol) == ilk[ad] for ad, yol in HEDEFLER.items())
    print("\nGERİ → M0 exit=%s · altı dosya da bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ — elle koşum:
#   python3 tools/numbers/kilit_anahtar_agi_yuzey_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
