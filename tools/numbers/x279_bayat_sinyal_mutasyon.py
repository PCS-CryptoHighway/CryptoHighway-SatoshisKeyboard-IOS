#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — x279_bayat_sinyal_guard.py (sk-orkestra #279, 2026-11-19)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
RTS = UYG / "Service/RealTime/RealTimeService.swift"
REPO = UYG / "Service/Repository/SignalRepository.swift"
VM = UYG / "ViewModel/SignalViewModel.swift"
NOBET = Path(__file__).with_name("x279_bayat_sinyal_guard.py")

MUTASYONLAR = [
    ("M1 kare dinlenmez", "Y1", RTS, 'case "signal:update":', 'case "signal:update-eski":'),
    ("M2 kare yayılmaz", "Y1", RTS,
     "DispatchQueue.main.async { self.signalUpdates.send(u) }", "_ = u"),
    ("M3 forward yok", "Y2", RTS,
     "public var signalUpdates: PassthroughSubject<SignalUpdate, Never> { service.signalUpdates }",
     "var signalGuncellemeleri: PassthroughSubject<SignalUpdate, Never> { service.signalUpdates }"),
    ("M4 abonelik yok", "Y3", VM,
     ".sink { [weak self] _ in self?.sinyalDegisti() }\n            .store(in: &cancellables)\n        // WS",
     ".sink { _ in }\n            .store(in: &cancellables)\n        // WS"),
    ("M5 önbellek düşmez", "Y3", VM,
     "        SignalRepository.shared.invalidateCurrent()\n        getCurrentSignal(", "        getCurrentSignal("),
    ("M6 TTL 24 saate döner", "Y4", REPO,
     "static let signalTTL: TimeInterval = 5 * 60", "static let signalTTL: TimeInterval = 24 * 60 * 60"),
    ("M7 TTL 10 dk", "Y4", REPO,
     "static let signalTTL: TimeInterval = 5 * 60", "static let signalTTL: TimeInterval = 10 * 60"),
    ("M8 yeniden bağlanma tazelemesi yok", "Y5", VM, "            .dropFirst()\n", ""),
    ("M9 sessiz değil", "Y6", VM, "forceRefresh: true, sessiz: true", "forceRefresh: true"),
    ("M10 kart varken yükleme açılır", "Y6", VM,
     "let kartKalir = sessiz && signalData != nil", "let kartKalir = false && signalData != nil"),
    ("M11 sessiz hata kartı siler", "Y6", VM, "                    if kartKalir { return }\n", ""),
    ("M12 tanınmayan kind çeker", "D", RTS,
     '              ["CREATED", "UPDATED"].contains(env.payload.kind),\n', ""),
    ("M13 boş kimlik çeker", "D", RTS,
     "              !env.payload.signalId.trimmingCharacters(in: .whitespaces).isEmpty\n",
     "              true\n"),
    ("M14 zarf kesilemez", "V1", RTS,
     "struct SignalUpdateEnvelope: Decodable {", "struct SignalUpdateZarfi: Decodable {"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=1200)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/sk_kok_durum_mutasyon.py`).
_kod = main()
sys.exit(_kod)
