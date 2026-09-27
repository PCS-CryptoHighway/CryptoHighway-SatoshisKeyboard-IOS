#!/usr/bin/env python3
"""
TELEMETRİ GÖNDERİMİ — mutasyon sınavı (2026-09-28)
  nöbet: tools/numbers/telemetri_gonderim_guard.py

  M1 · Funnel `send()` başlığı sökülür                        → F1 kırmızı
  M2 · Funnel aralığı 3 → 0 (hız sınırı yok)                  → F3 kırmızı
  M3 · Auth aralığı 6 → 1 (toplam 80/dk > 30)                 → F3 kırmızı
  M4 · `enqueue` körlemesine `removeFirst`e döner              → F4 kırmızı
  M5 · `restoreOutcome` para kümesinden düşer                  → F4 kırmızı
  M6 · `restore_outcome`tan `sync_err` alanı sökülür           → F5 kırmızı
  M7 · `unfinishedScan` emit'i `toplam > 0` korumasının ardına → F6 kırmızı
  M8 · kural: `buda` `<=` → `<` (pencereden çıkış geç)         → T tablo kırmızı
  M9 · kural: `siradaki` FIFO'ya döner (para öne alınmaz)      → T tablo kırmızı
  KONTROL · yasak adları anan bir YORUM eklenir                → yeşil

Yedek DİSKTE (`tools/numbers/.mutasyon-telemetri-gonderim/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
FUN = IOS / "CryptoHighway/Service/FunnelTelemetry.swift"
AUT = IOS / "CryptoHighway/Service/AuthTelemetry.swift"
IAP = IOS / "CryptoHighway/Service/IAPManager.swift"
KURAL = IOS / "CryptoHighway/Service/TelemetriKurallari.swift"
NOBET = IOS / "tools/numbers/telemetri_gonderim_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-telemetri-gonderim"
DOSYALAR = [FUN, AUT, IAP, KURAL]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, " | ".join(s.strip() for s in satirlar[:3])


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {p: YEDEK / (p.name + ".orijinal") for p in DOSYALAR}
    for p, o in orj.items():
        shutil.copyfile(p, o)
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print(f"TABAN  rc={rc}  {sat}")
    if rc != 0:
        print("taban yeşil değil; mutasyon anlamsız")
        return 2

    vakalar = [
        ("M1 Funnel başlık sökülür", FUN,
         "request.setValue(AuthTelemetry.installId, forHTTPHeaderField: AuthTelemetry.installIdBasligi)", "", "F1"),
        ("M2 Funnel aralık 0", FUN, "gonderimAralik: TimeInterval = 3", "gonderimAralik: TimeInterval = 0", "F3"),
        ("M3 Auth aralık 1", AUT, "gonderimAralik: TimeInterval = 6", "gonderimAralik: TimeInterval = 1", "F3"),
        ("M4 enqueue körlemesine", FUN,
         "TelemetriKuyrugu.ekle(pending, data, tavan: Self.maxQueued, korunur: Self.paraSatiri)",
         "{ var p = pending; p.append(data); if p.count > Self.maxQueued { p.removeFirst(p.count - Self.maxQueued) }; return p }()",
         "F4"),
        ("M5 restoreOutcome kümeden düşer", FUN,
         "case .restoreOutcome, .unfinishedDelivered, .unfinishedNotDelivered, .unfinishedScan:",
         "case .unfinishedDelivered, .unfinishedNotDelivered, .unfinishedScan:", "F4"),
        ("M6 sync_err sökülür", IAP, '"sync_err": RestoreOlcu.syncHatasi(syncHatasi),', "", "F5"),
        ("M7 unfinishedScan korumanın ardına", IAP,
         "        FunnelTelemetry.shared.emit(.unfinishedScan, props: [",
         "        guard ozet.toplam > 0 else { return }\n        FunnelTelemetry.shared.emit(.unfinishedScan, props: [", "F6"),
        ("M8 kural buda geç", KURAL, "gonderimler.removeAll { $0 <= esik }", "gonderimler.removeAll { $0 < esik }", "T TABLO"),
        ("M9 kural siradaki FIFO", KURAL, "return kuyruk.firstIndex(where: korunur) ?? 0", "return 0", "T TABLO"),
    ]
    sonuc = []
    try:
        for ad, dosya, eski, yeni, bekl in vakalar:
            degis(dosya, eski, yeni)
            rc, sat = kos()
            shutil.copyfile(orj[dosya], dosya)
            ok = rc == 1 and bekl in sat
            sonuc.append(ok)
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} bekl={bekl} · {sat[:150]}")
        # KONTROL: yorum eklemek nöbeti kırmızıya düşürmez
        degis(FUN, "import Foundation\n",
              "import Foundation\n// mutasyon kontrol: sentThisSession maxPerSession removeFirst( yorumda\n")
        rc, sat = kos()
        shutil.copyfile(orj[FUN], FUN)
        ok = rc == 0
        sonuc.append(ok)
        print(f"{'✓' if ok else '✕'} KONTROL yorum: rc={rc}")
    finally:
        for p, o in orj.items():
            shutil.copyfile(o, p)
    bozuk = [p.name for p in DOSYALAR if sha(p) != ilk[p]]
    if bozuk:
        print("🔴 KAYNAK GERİ KONMADI:", bozuk)
        return 2
    n = sum(sonuc)
    print(f"MUTASYON {n}/{len(sonuc)} yakalandı · kaynak SHA birebir")
    return 0 if n == len(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
