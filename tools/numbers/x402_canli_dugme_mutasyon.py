"""
X402 MUTASYONU — `x402_canli_dugme_guard` düzeltmenin geri alınışını yakalıyor mu?

Kaynağa YAZMAZ: iki dosya geçici ağaca kopyalanır, mutasyon orada uygulanır, nöbet `SK_X402_KOK` ile oraya bakar.
Beklenen: kontrol yeşil (0), her mutasyon kırmızı (1), yorum mutasyonu (K) yeşil. 2 yakalandı SAYILMAZ.

Koşu: `python3 tools/numbers/x402_canli_dugme_mutasyon.py`
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
NOBET = BURASI / "x402_canli_dugme_guard.py"
KAYNAK = BURASI.parents[1] / "CryptoHighway"
sys.path.insert(0, str(BURASI))
from x402_canli_dugme_guard import DOSYA  # noqa: E402

MUTASYONLAR = [
    ("M1 bant sayılmaz", "eksen", "return (grafikEni - cizimEni) + pay", "return pay", 1),
    ("M2 pay sayılmaz", "eksen", "return (grafikEni - cizimEni) + pay", "return (grafikEni - cizimEni)", 1),
    ("M3 ölçü kapısı yok", "eksen", "cizimEni > 0, cizimEni <= grafikEni else", "cizimEni > 0 else", 1),
    ("M4 eski düz pay", "grafik",
     "                        .padding(.top, 8)\n                        .padding(.trailing, CGFloat(SKGrafikEksenIsaretleri.canliDugmeSagPayi(\n"
     "                            grafikEni: Double(normalizeWidth(360)), cizimEni: Double(cizimAlaniEni))))\n",
     "                        .padding(8)\n", 1),
    ("M5 yanlış grafik eni", "grafik", "grafikEni: Double(normalizeWidth(360)), cizimEni",
     "grafikEni: Double(normalizeWidth(320)), cizimEni", 1),
    ("M6 en ölçülmez", "grafik",
     "                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { w in\n"
     "                        if abs(w - cizimAlaniEni) >= 1 { cizimAlaniEni = w }\n                    }\n", "", 1),
    ("M7 en kapısız", "grafik", "if abs(w - cizimAlaniEni) >= 1 { cizimAlaniEni = w }", "cizimAlaniEni = w", 1),
    ("K yorum değişir (yeşil kalmalı)", "eksen", "/// Ölçü yoksa (ilk kare) yalnız pay — bir sonraki ölçümde yerine oturur.",
     "/// Ölçü yoksa yalnız pay.", 0),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X402_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    sonuc: list[bool] = []
    with tempfile.TemporaryDirectory(prefix="sk-x402-mut-") as d:
        kok = Path(d) / "CryptoHighway"
        for rel in DOSYA.values():
            (kok / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KAYNAK / rel, kok / rel)
        kontrol = kos(kok)
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, dosya, eski, yeni, bek in MUTASYONLAR:
            yol = kok / DOSYA[dosya]
            ham = yol.read_text(encoding="utf-8")
            if ham.count(eski) != 1:
                print(f"{ad}: ÇIPA {ham.count(eski)} kez — uygulanamadı 🔴")
                sonuc.append(False)
                continue
            yol.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            c = kos(kok)
            yol.write_text(ham, encoding="utf-8")
            print(f"{ad}: çıkış {c} {'✅' if c == bek else '🔴'}")
            sonuc.append(c == bek)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


# Filo bu dosyayı `sys.exit(main())` deseniyle nöbet sanar; mutasyon kaynağı kopyada oyar,
# filoda koşmaz (emsal `tools/numbers/odul_seridi_mutasyon.py`).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
