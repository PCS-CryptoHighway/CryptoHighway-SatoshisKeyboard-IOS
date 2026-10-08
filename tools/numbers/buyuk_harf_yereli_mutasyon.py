#!/usr/bin/env python3
"""
BÜYÜK HARF YERELİ — mutasyon sınavı (sk-dil-tarama, 2026-09-30)
  nöbet: tools/numbers/buyuk_harf_yereli_guard.py

  M1 · örs vuruşunda kademe adı yine `.uppercased()`             → B1 kırmızı
  M2 · bir görünüm yine çıplak `.textCase(.uppercase)`           → B2 kırmızı
  M3 · bir görünüm `localizedUppercase` (cihaz yereli)           → B2 kırmızı
  M4 · `rdlYazi` kasası uygulama yerelini ortama koymaz          → B3 kırmızı (EN'de TRİAL)
  M5 · `.dil` kipi cihaz yereline bağlanır                       → B3 kırmızı
  M6 · `UygulamaDili.yerel` sabit "tr"                             → B3 kırmızı
  M8 · İngilizce ham literal `.buyukHarf(.dil)` (TR'de PRİMAL)  → B4 kırmızı (sk-tr-terim-buyuk)
  M7 · süpürge geri alınır (yardımcı çağrıları sökülür)          → VAKUM
  KONTROL · `.uppercased()` yalnız YORUMDA anılır                → yeşil

Yedek DİSKTE (`tools/numbers/.mutasyon-buyuk-harf/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
SRC = IOS / "CryptoHighway"
YARDIMCI = SRC / "Utils/BuyukHarf.swift"
RDL = SRC / "Extensions&Enums/RDLYazi.swift"
VURUS = SRC / "SK/Ors/SKOrsVurusu.swift"
GORUNUM = SRC / "Components/Settings/SettingsSectionTitle.swift"
NOBET = IOS / "tools/numbers/buyuk_harf_yereli_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-buyuk-harf"
DOSYALAR = [YARDIMCI, RDL, VURUS, GORUNUM]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, (satirlar[-1] if satirlar else "").strip()[:110]


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    ("M1 çıplak uppercased", VURUS, "SKOrsMetin.kademeAdi(nesne.tier).buyukHarf(.kod)",
     "SKOrsMetin.kademeAdi(nesne.tier).uppercased()"),
    ("M2 çıplak textCase", GORUNUM, ".appBuyukHarf()", ".textCase(.uppercase)"),
    ("M3 localizedUppercase", VURUS, "SKOrsMetin.kademeAdi(nesne.tier).buyukHarf(.kod)",
     "SKOrsMetin.kademeAdi(nesne.tier).localizedUppercase"),
    ("M4 rdlYazi yerelsiz", RDL, "            .environment(\\.locale, AppLocale.locale)\n", ""),
    ("M5 .dil cihaz yereli", YARDIMCI, "kip == .dil ? UygulamaDili.yerel : UygulamaDili.kodYereli",
     "kip == .dil ? Locale.current : UygulamaDili.kodYereli"),
    ("M6 locale sabit tr", YARDIMCI, "let y = Locale(identifier: c)", 'let y = Locale(identifier: "tr")'),
    ("M8 EN literal .dil", VURUS, "SKOrsMetin.kademeAdi(nesne.tier).buyukHarf(.kod)",
     '"Primal Ancient".buyukHarf(.dil)'),
]


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {p: YEDEK / f"{p.parent.name}-{p.name}.orijinal" for p in DOSYALAR}
    for p, o in orj.items():
        shutil.copyfile(p, o)
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print(f"TABAN  rc={rc}  {sat}")
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    sonuc = []

    def olc(ad, beklenen_kirmizi=True):
        rc, sat = kos()
        ok = (rc != 0) if beklenen_kirmizi else (rc == 0)
        sonuc.append(ok)
        print(f"{'✓' if ok else '✕'} {ad}: rc={rc}  {sat}")

    def geri():
        for p, o in orj.items():
            shutil.copyfile(o, p)

    # M7 yalnız bellekte değil diskte de sökülür: bütün `buyukHarf(.kod)`
    # çağrılarını `lowercased()`a çevirmek sayımı sıfırlar; ağaç geri konur.
    vakum_dosyalari = [p for p in SRC.rglob("*.swift") if ".buyukHarf(.kod)" in p.read_text(encoding="utf-8")]
    vakum_yedek = {p: p.read_bytes() for p in vakum_dosyalari}
    try:
        for ad, p, eski, yeni in MUTASYONLAR:
            degis(p, eski, yeni)
            olc(ad)
            geri()
        for p in vakum_dosyalari:
            p.write_text(p.read_text(encoding="utf-8").replace(".buyukHarf(.kod)", ".lowercased()"), encoding="utf-8")
        olc(f"M7 süpürge geri alındı ({len(vakum_dosyalari)} dosya)")
        for p, b in vakum_yedek.items():
            p.write_bytes(b)
        degis(VURUS, "SKOrsMetin.kademeAdi(nesne.tier).buyukHarf(.kod)",
              "SKOrsMetin.kademeAdi(nesne.tier).buyukHarf(.kod) // eskiden: .uppercased()")
        olc("KONTROL yorumda uppercased()", beklenen_kirmizi=False)
    finally:
        geri()
        for p, b in vakum_yedek.items():
            p.write_bytes(b)
    bozuk = [p.name for p in DOSYALAR if sha(p) != ilk[p]]
    bozuk += [p.name for p, b in vakum_yedek.items() if p.read_bytes() != b]
    if bozuk:
        print("🔴 KAYNAK GERİ KONMADI:", bozuk)
        return 2
    n = sum(sonuc)
    print(f"MUTASYON {n}/{len(sonuc)} doğru · kaynak SHA birebir")
    return 0 if n == len(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
