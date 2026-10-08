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
  M9  Text("%\\(n)") sabit TR önek yüzde      → 🔴 Y6
  M10 ? "HOLD THE LINE" : "…" dilsiz başlık  → 🔴 Y7
  M11 "\\(x) NEAR THE TOP" enterpolasyon     → 🔴 Y7
  M12 OrderHub'a düz İngilizce cümle         → 🔴 Y8
  M13 Y7 tabanında artık olmayan satır       → 🔴 Y7 taban bayat
  M14 Y7 tabanı yok                          → ⚪ ölçülemedi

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


def kos(kaynak, taban=None):
    env = {**os.environ, "TR_K6_KAYNAK": kaynak}
    if taban:
        env["TR_K6_Y7_TABAN"] = taban
    r = subprocess.run(["python3", NOBET], env=env,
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
        ("M9 önek yüzde", 'Text(verbatim: "%\\(12)")', 1),
        ("M10 dilsiz üçlü başlık", 'Text(true ? "HOLD THE LINE" : "x")', 1),
        ("M11 enterpolasyon soneki", 'Text(verbatim: "\\(1) NEAR THE TOP")', 1),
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
        # M12 — tam yerel ekrana düz İngilizce cümle
        hub = os.path.join(taban, "View/Main/OrderHubView.swift")
        with open(hub, encoding="utf-8") as f:
            hub_ozgun = f.read()
        with open(hub, "w", encoding="utf-8") as f:
            f.write(hub_ozgun.replace("import SwiftUI\n", "import SwiftUI\n" + EK % 'Text(verbatim: "Close the gap now")', 1))
        kod, satir = kos(taban)
        ok = kod == 1
        bozuk += not ok
        print(f"{'🔴✓' if ok else '❌'} M12 OrderHub düz cümle → {kod}  {satir}")
        with open(hub, "w", encoding="utf-8") as f:
            f.write(hub_ozgun)
        # M13 — tabanda olup kaynakta olmayan satır (mandal yalnız daralır)
        y7 = os.path.join(KOK, "tools", "i18n", "tr_k6_y7_taban.txt")
        bayat = os.path.join(tmp, "y7_bayat.txt")
        with open(y7, encoding="utf-8") as f, open(bayat, "w", encoding="utf-8") as g:
            g.write(f.read() + "View/Main/OrderHubView.swift\tBORÇ\tText(\"ZZQX GONE\")\n")
        kod, satir = kos(taban, bayat)
        ok = kod == 1
        bozuk += not ok
        print(f"{'🔴✓' if ok else '❌'} M13 Y7 taban bayat → {kod}  {satir}")
        # M14 — taban yok
        kod, satir = kos(taban, os.path.join(tmp, "yok.txt"))
        ok = kod == 2
        bozuk += not ok
        print(f"{'⚪✓' if ok else '❌'} M14 Y7 tabanı yok → {kod}  {satir}")
        tablo = os.path.join(taban, "Localization", "tr.lproj", "Localizable.strings")
        shutil.copy(tablo, tablo + ".yedek")
        open(tablo, "w").close()
        kod, satir = kos(taban)
        ok = kod == 2
        bozuk += not ok
        print(f"{'⚪✓' if ok else '❌'} M8 TR tablosu boş → {kod}  {satir}")
    print("SONUÇ:", "14/14 mutasyon yakalandı, taban yeşil" if bozuk == 0 else f"{bozuk} BOZUK")
    return 0 if bozuk == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
