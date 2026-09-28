#!/usr/bin/env python3
"""
SK ADALET — mutasyon sınavı (M2 · I3-a, 2026-09-28)
  nöbet: tools/numbers/sk_adalet_guard.py

  M1 · Verify çağrısı sunucu bool'una döner (atisDogru sökülür)  → A1 kırmızı
  M2 · `tutan` koşulsuz artar (her açık atış "tutuyor")          → A2 kırmızı
  M3 · Atış DTO'suna `let verified: Bool` girer                   → A3 kırmızı
  M4 · Çekirdek körleşir: atisDogru `return true`                 → A4 kırmızı
  KONTROL · yasak alan adını anan bir YORUM eklenir               → yeşil

Yedek DİSKTE (`tools/numbers/.mutasyon-sk-adalet/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
ADALET = IOS / "CryptoHighway/SK/Ors/SKAdaletKarti.swift"
SERVIS = IOS / "CryptoHighway/SK/Ors/SKOrsServisi.swift"
ZAR = IOS / "CryptoHighway/SK/Cekirdek/SKZar.swift"
NOBET = IOS / "tools/numbers/sk_adalet_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-sk-adalet"
DOSYALAR = [ADALET, SERVIS, ZAR]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, " | ".join(s.strip() for s in satirlar[-2:])


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    ("M1 sunucu bool'u", ADALET,
     "if SKZar.atisDogru(sunucuTohumu: tohum, hash: a.seedHash,\n                               oyuncuTohumu: a.clientSeed, nonce: a.nonce, bps: a.bps) {",
     "if a.serverSeed != nil || tohum.isEmpty == false {"),
    ("M2 koşulsuz sayaç", ADALET,
     "            denetlenen += 1\n",
     "            denetlenen += 1\n            tutan += 1\n"),
    ("M3 karar alanı", SERVIS,
     "    let seedHash: String\n    let serverSeed: String?\n",
     "    let seedHash: String\n    let serverSeed: String?\n    let verified: Bool\n"),
    ("M4 çekirdek kör", ZAR,
     "        sha256Hex(sunucuTohumu) == hash\n",
     "        true || sha256Hex(sunucuTohumu) == hash\n"),
]


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {p: YEDEK / (p.name + ".orijinal") for p in DOSYALAR}
    for p, o in orj.items():
        shutil.copyfile(p, o)
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print(f"TABAN  rc={rc}  {sat}")
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    sonuc = []
    try:
        for ad, p, eski, yeni in MUTASYONLAR:
            degis(p, eski, yeni)
            rc, sat = kos()
            ok = rc != 0
            sonuc.append(ok)
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc}  {sat}")
            shutil.copyfile(orj[p], p)
        # KONTROL: yasak adı yalnız YORUMDA anmak kırmızı yakmamalı.
        degis(SERVIS, "    let serverSeed: String?\n", "    let serverSeed: String?\n    // let verified: Bool — YOK (sk_adalet_guard)\n")
        rc, sat = kos()
        ok = rc == 0
        sonuc.append(ok)
        print(f"{'✓' if ok else '✕'} KONTROL yorum: rc={rc}  {sat}")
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
