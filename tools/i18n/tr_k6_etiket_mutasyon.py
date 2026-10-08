#!/usr/bin/env python3
"""
TR K6 ETİKET NÖBETİ — MUTASYON KANITI (elle koşulur)

Kaynağın APFS kopyasına (cp -c) birer kusur yazılır, nöbet o kopyada koşar;
her mutasyonda nöbet KIRMIZI (1) ya da ÖLÇÜLEMEDİ (2) olmalı, kopyasız taban
YEŞİL (0) olmalı.
  M0 taban                                   → 🟢
  M1 tabloda olmayan Text("…") etiketi       → 🔴 Y1
  M2 GradientButton title: düz İngilizce     → 🔴 Y1
  M3 .holoFrame(label: "…") düz dize         → 🔴 Y2
  M4 Text("\\(x)%") sonek yüzde               → 🔴 Y3
  M5 String(format: "%.1f%%") biçim          → 🔴 Y3
  M6 Text(verbatim: "\\(n)h") tek harf saat   → 🔴 Y4
  M7 title.contains("Daily") dallanması      → 🔴 Y5
  M8 TR tablosu boşalır                      → ⚪ vakum

Koşu: python3 tools/i18n/tr_k6_etiket_mutasyon.py
"""
import os
import shutil
import subprocess
import tempfile

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
NOBET = os.path.join(KOK, "tools", "i18n", "tr_k6_etiket_guard.py")
HEDEF = "View/Onboarding/Onboarding.swift"
EK = "\n// mutasyon\nstruct TRK6Mutasyon: View {\n    var body: some View {\n        VStack {\n%s\n        }\n    }\n}\n"


def kos(kaynak):
    r = subprocess.run(["python3", NOBET], env={**os.environ, "TR_K6_KAYNAK": kaynak},
                       capture_output=True, text=True)
    return r.returncode, r.stdout.strip().splitlines()[0] if r.stdout.strip() else ""


def main():
    mutasyonlar = [
        ("M1 tablosuz Text etiketi", 'Text("ZZQX FRESH LABEL")', 1),
        ("M2 GradientButton düz title", 'GradientButton(\n    title: "Zzqx Proceed Now",\n    gradientColors: []) {}', 1),
        ("M3 holoFrame düz label", 'Color.clear.holoFrame(accent: .cyan, label: "ZZQX")', 1),
        ("M4 sonek yüzde", 'Text("\\(42)%")', 1),
        ("M5 %% biçimi", 'Text(String(format: "%.1f%%", 4.2))', 1),
        ("M6 tek harf saat", 'Text(verbatim: "\\(4)h")', 1),
        ("M7 İngilizce başlığa dal", 'Text("x".contains("Daily") ? "a" : "b")', 1),
    ]
    bozuk = 0
    with tempfile.TemporaryDirectory() as tmp:
        taban = os.path.join(tmp, "CryptoHighway")
        subprocess.run(["cp", "-c", "-R", os.path.join(KOK, "CryptoHighway"), taban], check=True)
        kod, satir = kos(taban)
        print(f"{'🟢' if kod == 0 else '🔴'} M0 taban → {kod}  {satir}")
        bozuk += kod != 0
        hedef = os.path.join(taban, HEDEF)
        with open(hedef, encoding="utf-8") as f:
            ozgun = f.read()
        # #Preview'dan sonrası ölçülmez → ek dosyanın başına (import'tan sonra) girer
        for ad, govde, beklenen in mutasyonlar:
            with open(hedef, "w", encoding="utf-8") as f:
                f.write(ozgun.replace("import SwiftUI\n", "import SwiftUI\n" + EK % govde, 1))
            kod, satir = kos(taban)
            ok = kod == beklenen
            bozuk += not ok
            print(f"{'🔴✓' if ok else '❌'} {ad} → {kod}  {satir}")
        with open(hedef, "w", encoding="utf-8") as f:
            f.write(ozgun)
        tablo = os.path.join(taban, "Localization", "tr.lproj", "Localizable.strings")
        shutil.copy(tablo, tablo + ".yedek")
        open(tablo, "w").close()
        kod, satir = kos(taban)
        ok = kod == 2
        bozuk += not ok
        print(f"{'⚪✓' if ok else '❌'} M8 TR tablosu boş → {kod}  {satir}")
    print("SONUÇ:", "8/8 mutasyon yakalandı, taban yeşil" if bozuk == 0 else f"{bozuk} BOZUK")
    return 0 if bozuk == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
