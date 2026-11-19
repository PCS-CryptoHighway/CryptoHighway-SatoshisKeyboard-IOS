"""
X361 MUTASYONU — `x361_ogretmen_sozu_guard` her düzeltmenin geri alınışını yakalıyor mu?

Kaynağa YAZMAZ: nöbetin okuduğu üç dosya geçici ağaca kopyalanır, mutasyon orada uygulanır, nöbet
`SK_X361_KOK` ile oraya bakar. Beklenen: kontrol yeşil (0), her mutasyon kırmızı (1); yorum
mutasyonu (K) yeşil kalır. 2 (ÖLÇÜLEMEDİ) yakalandı SAYILMAZ.

Koşu: `python3 tools/numbers/x361_ogretmen_sozu_mutasyon.py`
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
NOBET = BURASI / "x361_ogretmen_sozu_guard.py"
KAYNAK = BURASI.parents[1] / "CryptoHighway"
sys.path.insert(0, str(BURASI))
from x361_ogretmen_sozu_guard import DOSYA  # noqa: E402

# (ad, dosya, eski, yeni, beklenen çıkış)
MUTASYONLAR = [
    ("M1 P13 ayrı kümeden düşer", "satir", '["P01", "P11", "P12", "P13"]', '["P01", "P11", "P12"]', 1),
    ("M2 P10 soluk kümeden düşer", "satir", '["P03", "P10", "P15", "P16", "P18"]', '["P03", "P15", "P16", "P18"]', 1),
    ("M3 tek kutu satır başına kutu", "satir", "case .tekKutu: return [Kutu(metin: ilk, paragraflar: kalan)]",
     "case .tekKutu: return metinler.map { Kutu(metin: $0) }", 1),
    ("M4 soluk kalanı düşürür", "satir", 'kalan.isEmpty ? nil : kalan.joined(separator: "\\n")', "kalan.first", 1),
    ("M5 bilinmeyen ders ayrı kutu", "satir", "        return .tekKutu\n    }", "        return .ayriKutular\n    }", 1),
    ("M6 paragraflar çizilmez", "satir",
     "            ForEach(Array(paragraflar.enumerated()), id: \\.offset) { _, p in\n"
     "                Text(verbatim: p).padding(.top, normalizeHeight(Self.paragrafAraligi))\n            }\n", "", 1),
    ("M7 paragraf aralığı 8", "satir", "static let paragrafAraligi: CGFloat = 6", "static let paragrafAraligi: CGFloat = 8", 1),
    ("M8 görünüm satır başına kutu", "karne",
     "ForEach(Array(SKOgretmenSozu.kutular(metinler, bicim: bicim).enumerated()), id: \\.offset) { _, k in\n"
     "                SKKarakterSatiri(metin: k.metin, ikinci: k.soluk, paragraflar: k.paragraflar)",
     "ForEach(Array(metinler.enumerated()), id: \\.offset) { _, m in\n                SKKarakterSatiri(metin: m)", 1),
    ("M9 karne biçimi vermez", "karne",
     "                    .environment(\\.skOgretmenSozBicimi, SKOgretmenSozu.bicim(dersId: ders.kart.id))\n", "", 1),
    ("M10 P06 rozeti cyan", "p06", 'value: "YOUR PICK"), renk: .rdlAmber)', 'value: "YOUR PICK"), renk: .rdlVurgu)', 1),
    ("M11 P14 rozeti cyan", "p06", "SKRozet(metin: rozet, renk: .rdlAmber)", "SKRozet(metin: rozet, renk: .rdlVurgu)", 1),
    ("M12 ikinci soluk değil", "satir", "Text(verbatim: ikinci).foregroundStyle(Color.rdlSoluk)", "Text(verbatim: ikinci)", 1),
    ("K yorum değişir (yeşil kalmalı)", "satir", "/// 12 ayrı kutu tek sözü 12 söz gibi gösteriyordu (P06 kare 5).",
     "/// 12 ayrı kutu tek sözü 12 söz gibi gösteriyordu.", 0),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X361_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    sonuc: list[bool] = []
    with tempfile.TemporaryDirectory(prefix="sk-x361-mut-") as d:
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
            ok = c == bek
            print(f"{ad}: çıkış {c} {'✅' if ok else '🔴'}")
            sonuc.append(ok)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


# Filo bu dosyayı `sys.exit(main())` deseniyle nöbet sanar; mutasyon kaynağı kopyada oyar,
# filoda koşmaz (emsal `tools/numbers/odul_seridi_mutasyon.py`).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
