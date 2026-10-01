#!/usr/bin/env python3
"""
`sk_sunum_guard` mutasyonu — her bozulma KIRMIZI olmalı, kontrol yeşil.
Gerçek dosyaya dokunmaz: `CryptoHighway/**.swift` geçici dizine kopyalanır,
nöbet `SK_SUNUM_KOK` ile kopyaya bakar.

  M1 S1 · `jestiBagla` kapısı sökülür → jest herkese bağlanır
  M2 S1 · `panelAc` kapısı sökülür → panel yetkisiz kurulur
  M3 S7 · kural: `acik:false` cevabı da yetki sayılır
  M4 S7 · kural: üretim kontrolü sökülür → saat/zorla üretimde çizilir
  M5 S7 · kural: prob sunucu gücü de verir
  M6 S7 · gecikme yüzdeliği yukarı yuvarlar (web formülünden sapar)
  M7 S2 · saat düğmeleri kapısız çizilir
  M8 S2 · `SKSunumDurumu.zorla` kendi kapısını sormaz
  M9 S3 · `-skSunum` probu Release'e taşar
  M10 S4 · oyuncu yüzeyine sunum kancası sızar (SKKokKabuk)
  M11 S5 · panel metni dil kataloğuna gider (`Text(` verbatim değil)
  M12 S6 · `SKOyunSaati` `/sk/time` yerine cihaz saatine döner
  M13 S5b · bölüm başlığı TR kasasına düşer ("FİRST MİNUTE")

Elle koşum:  python3 tools/numbers/sk_sunum_mutasyon.py
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_sunum_guard.py"
KAYNAK = KOK / "CryptoHighway"

# (ad, dosya [CryptoHighway'e göre], eski, yeni)
MUTASYONLAR = [
    ("M1 jest kapısız", "SK/Sunum/SKSunumPenceresi.swift",
     "        guard SKSunumKurali.panelAcilir(SKSunumDurumu.ortak.hal, probe: SKSunumProbu.acik),\n"
     "              jest == nil, let w = anaPencere else { return }",
     "        guard jest == nil, let w = anaPencere else { return }"),
    ("M2 panel kapısız", "SK/Sunum/SKSunumPenceresi.swift",
     "        guard SKSunumKurali.panelAcilir(SKSunumDurumu.ortak.hal, probe: SKSunumProbu.acik),\n"
     "              panelPenceresi == nil, let ana = anaPencere, let sahne = ana.windowScene else {",
     "        guard panelPenceresi == nil, let ana = anaPencere, let sahne = ana.windowScene else {"),
    ("M3 acik:false yetki", "SK/Sunum/SKSunumKurali.swift",
     "case .cevap(let d): return d.acik ? .acik(yetki(d)) : .kapali",
     "case .cevap(let d): return .acik(yetki(d))"),
    ("M4 üretimde saat", "SK/Sunum/SKSunumKurali.swift",
     "return !sunucuKapali && y.ortam != .production && y.kumHavuzu",
     "return !sunucuKapali && y.kumHavuzu"),
    ("M5 prob sunucu gücü verir", "SK/Sunum/SKSunumKurali.swift",
     "        if g.uretimDisi {\n            guard case .acik(let y) = h",
     "        if g.uretimDisi {\n            if probe { return true }\n            guard case .acik(let y) = h"),
    ("M6 yüzdelik sapar", "SK/Sunum/SKGirdiGecikmesi.swift",
     "Int((p / 100 * Double(sirali.count)).rounded(.down))",
     "Int((p / 100 * Double(sirali.count)).rounded(.up))"),
    ("M7 saat kapısız", "SK/Sunum/SKSunumPaneli.swift",
     "            if durum.cizilir(.saat) {", "            if true {"),
    ("M8 zorla servis kapısız", "SK/Sunum/SKSunumDurumu.swift",
     "        guard cizilir(.zorla), yetki?.zorlaTurleri",
     "        guard yetki?.zorlaTurleri"),
    ("M9 prob Release'te", "SK/Sunum/SKSunumPenceresi.swift",
     "        #if DEBUG\n        return ProcessInfo.processInfo.arguments.contains(\"-skSunum\")\n"
     "        #else\n        return false\n        #endif",
     "        return ProcessInfo.processInfo.arguments.contains(\"-skSunum\")"),
    ("M10 kanca sızdı", "SK/Kabuk/SKKokKabuk.swift",
     "import SwiftUI\n", "import SwiftUI\nprivate let skSunumSizinti = SKSunumKapisi.ortak\n"),
    ("M11 katalog metni", "SK/Sunum/SKSunumPaneli.swift",
     "Text(verbatim: SKSunumMetni.baslik.buyukHarf(.kod))", "Text(SKSunumMetni.baslik.buyukHarf(.kod))"),
    ("M12 saat kopuk", "SK/Sunum/SKOyunSaati.swift",
     'Endpoint(path: "/sk/time", method: .GET)', 'Endpoint(path: "/sk/bootstrap", method: .GET)'),
    ("M13 kasa yerelli", "SK/Sunum/SKSunumPaneli.swift",
     "        Text(verbatim: metin.buyukHarf(.kod))\n            .rdlYazi(.etiket)",
     "        Text(verbatim: metin)\n            .rdlYazi(.etiket)"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_SUNUM_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    sonuc = []
    with tempfile.TemporaryDirectory(prefix="sk-sunum-mut-") as d:
        kopya = Path(d) / "CryptoHighway"
        for p in KAYNAK.rglob("*.swift"):
            hedef = kopya / p.relative_to(KAYNAK)
            hedef.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(p, hedef)
        kontrol = kos(kopya)
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, dosya, eski, yeni in MUTASYONLAR:
            yol = kopya / dosya
            ham = yol.read_text(encoding="utf-8")
            if ham.count(eski) != 1:
                print(f"{ad}: ÇIPA {ham.count(eski)} kez — mutasyon uygulanamadı 🔴")
                sonuc.append(False)
                continue
            yol.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            k = kos(kopya)
            yol.write_text(ham, encoding="utf-8")
            print(f"{ad}: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'}")
            sonuc.append(k == 1)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} kırmızı · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
