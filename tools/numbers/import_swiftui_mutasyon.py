#!/usr/bin/env python3
"""MUTASYON — `import_swiftui_guard` gerçekten kırmızı yanıyor mu? (yardımcı; nöbet değil)

  M1 · altı dosyadan birine `import SwiftUI` geri konur → KIRMIZI.
  M2 · TERS SIRA: `rdl_token_guard.py`de "RenkHex.swift" anılmaz → KIRMIZI.
  M3 · `RenkHex.swift`e `import SwiftUI` girer → KIRMIZI.
Her mutasyondan sonra dosya birebir geri yüklenir; sonda YEŞİL olmalı.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GUARD = KOK / "tools/numbers/import_swiftui_guard.py"
VM = KOK / "CryptoHighway/ViewModel/LFAViewModel.swift"
RTG = KOK / "tools/numbers/rdl_token_guard.py"
TASIYICI = KOK / "CryptoHighway/Extensions&Enums/RenkHex.swift"


def kos() -> int:
    return subprocess.run([sys.executable, str(GUARD)], capture_output=True).returncode


def main() -> int:
    vm, rtg, tas = (p.read_text(encoding="utf-8") for p in (VM, RTG, TASIYICI))
    sonuc = []
    try:
        VM.write_text("import SwiftUI\n" + vm, encoding="utf-8")
        sonuc.append(("M1 ViewModel'e import SwiftUI", kos() == 1))
        VM.write_text(vm, encoding="utf-8")

        RTG.write_text(rtg.replace("RenkHex.swift", "RenkHex.swif_"), encoding="utf-8")
        sonuc.append(("M2 ters sıra (nöbet listesi taşıyıcıyı anmıyor)", kos() == 1))
        RTG.write_text(rtg, encoding="utf-8")

        TASIYICI.write_text(tas.replace("import Foundation", "import Foundation\nimport SwiftUI"), encoding="utf-8")
        sonuc.append(("M3 taşıyıcıya import SwiftUI", kos() == 1))
        TASIYICI.write_text(tas, encoding="utf-8")
    finally:
        VM.write_text(vm, encoding="utf-8")
        RTG.write_text(rtg, encoding="utf-8")
        TASIYICI.write_text(tas, encoding="utf-8")
    sonuc.append(("geri yükleme → yeşil", kos() == 0))
    for ad, ok in sonuc:
        print(f"  {'✅' if ok else '🔴'} {ad}")
    kirmizi = sum(1 for _, ok in sonuc if not ok)
    print(f"{'✅' if not kirmizi else '🔴'} import_swiftui mutasyonu: {len(sonuc) - kirmizi}/{len(sonuc)}")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    raise SystemExit(main())
