"""
`x434_train_saat_guard` mutasyon sınavı (#434).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
T = "CryptoHighway/SK/Train/SKTurDurumu.swift"
K = "CryptoHighway/SK/Train/Kalip/SKKalipCagri.swift"
I = "CryptoHighway/SK/Servis/SKIlerlemeServisi.swift"
DOSYALAR = None  # bütün CryptoHighway/SK ağacı kopyalanır (S3/S4 taraması)

MUTASYONLAR = [
    ("M1 Train yeniden çıplak saat kurar", T, "    @MainActor static var saat: SKSaat { SKOyunSaati.ortak.trainSaat }\n", "    static let saat = SKSaat()\n"),
    ("M2 simdi cihaz saatini doğrudan döner", T, "        let ms = saat.simdiEpochMs(cihazEpochMs: Int64(cihaz.timeIntervalSince1970 * 1000))\n        return Date(timeIntervalSince1970: TimeInterval(ms) / 1000)", "        return cihaz"),
    ("M3 bir Train dosyası ikinci saat doğurur", K, "    static func pencereKapandi(bitis: Date?, simdi: Date) -> Bool {", "    static let yerelSaat = SKSaat()\n    static func pencereKapandi(bitis: Date?, simdi: Date) -> Bool {"),
    ("M4 hizalama çağrısı kalkar (ilerleme servisi)", I, "Task { await SKOyunSaati.ortak.hizala() }", "Task { }"),
    ("M5 eski «hizalama bağlı değil» notu döner", T, "//  · Saat = OYUN SAATİ (#434)", "//  · Saat `SKSaat` (duvar saati): uygulamada `GET /sk/time` hizalaması bugün"),
]
KONTROL = ("K yalnız yorum değişir", T, "    /// #434 · Oyun saati:", "    /// #434 · oyun saati:")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x434_train_saat_guard.py")],
                          env={**os.environ, "SK_X434_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway/SK", gecici / "CryptoHighway/SK")
        (gecici / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / "tools/numbers/x434_train_saat_guard.py", gecici / "tools/numbers/x434_train_saat_guard.py")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x434_train_saat_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x434_train_saat_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
