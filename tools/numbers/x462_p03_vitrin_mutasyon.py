#!/usr/bin/env python3
"""
`x462_p03_vitrin_guard` mutasyon sınavı (#462).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz; `CryptoHighway/` APFS klonu + nöbetin okuduğu araçlar), her
mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız
yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI». S1 (Server) mutantları Server kökünü ister; öteki mutantlar
`SK_X462_SUNUCUSUZ=1` ile koşar.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
V = "CryptoHighway/SK/Train/SKP03Vitrini.swift"
G = "CryptoHighway/SK/Train/SKP03VitrinFiksturu.swift"
K = "CryptoHighway/Coordinators/AppCoordinator.swift"
J = "tools/numbers/sk_p03_vitrin_fikstur.json"
BASKA = "CryptoHighway/SK/Train/SKP16Vitrini.swift"
ARAC = ("tools/numbers/x462_p03_vitrin_guard.py", "tools/numbers/sk_p03_vitrin_uret.ts", "tools/numbers/sk_p03_vitrin_zod.ts",
        J, "tools/ortak/sunucu_kok.py", "tools/ortak/sunucu_koprusu.sh")

KOK_IF = "        if SKP03Vitrini.acik {\n"
# (ad, dosya, eski, yeni, sunucu gerekir)
MUTASYONLAR = [
    ("M1 vitrin dosyası DEBUG dışında", V, "#if DEBUG\nimport SwiftUI", "import SwiftUI", False),
    ("M2 vitrin dosyasının sonu DEBUG dışında", V, "    }\n}\n#endif\n", "    }\n}\n#endif\nstruct SKP03VitrinSizinti {}\n", False),
    ("M3 gömü dosyası DEBUG dışında", G, "#if DEBUG\nenum", "enum", False),
    ("M4 vitrin içinde #else (yarısı Release)", V, "    private static let acilis = Date()", "    #else\n    private static let acilis = Date()", False),
    ("M5 kök DEBUG bloğunun dışına taşınır", K, KOK_IF, "        #endif\n        #if DEBUG\n        #endif\n" + KOK_IF, False),
    ("M6 kök silinir", K, KOK_IF, "        if false {\n", False),
    ("M7 başka dosya vitrini çağırır", BASKA, "struct SKP16Vitrini: View {", "struct SKP16Vitrini: View {\n    let p03 = SKP03Vitrini()", False),
    ("M8 gömü JSON'dan ayrışır", G, '"_not": "#462', '"_not": "#463', False),
    ("M9 hâl düşer (fikstürden karne)", J, '"karne": {\n   "id"', '"karneX": {\n   "id"', False),
    ("M10 vitrin gerçek çağrı kartını çizmez", V, "SKKalipCagri(baglam: b)", "SKKalipIskeleti()", False),
    ("M11 vitrin karne çizmez", V, "SKKarne(sefer: b.sefer", "SKKarneYok(sefer: b.sefer", False),
    ("M12 vitrin defteri çizmez", V, "SKDefter(turlar: b.sefer.turlar)", "EmptyView()", False),
    ("M13 vitrin fikstüre alan uydurur", V, '                tur["gorunurDurum"] = .nesne(g)', '                tur["netP1x"] = .sayi(500)\n                tur["gorunurDurum"] = .nesne(g)', False),
    ("M14 vitrin son karar anını kaydırmaz", V, '                g["sonKararMs"] = .sayi(', '                _ = (', False),
    ("M15 vitrin 549 kurgu önizlemesini kullanır", V, "        return SKKalipBaglami(ders: ders, sefer: sefer,", "        _ = SKP03Onizleme.hal\n        return SKKalipBaglami(ders: ders, sefer: sefer,", False),
    ("M16 hâl adı vitrinde yok", V, '"cagri", "bekle", "girildi", "cikti", "karne"]', '"cagri", "bekle", "cikti", "karne"]', False),
    # Server: JSON ve gömü birlikte elle değişir (F1 yeşil kalır) → üretici başka bayt verir.
    ("M17 fikstür elle değişir (Server üreticisi yakalar)", (J, G), '"ucretP1x": 100', '"ucretP1x": 90', True),
    ("M18 fikstür Server şemasını bozar", (J, G), '"secim": "BEKLE"', '"secim": "BEKLE_X"', True),
]
KONTROL = ("K0 kontrol: yalnız yorum", V, "#if DEBUG\nimport SwiftUI", "#if DEBUG\n// kontrol\nimport SwiftUI", False)


def kopya() -> Path:
    t = Path(tempfile.mkdtemp(prefix="x462-"))
    subprocess.run(["cp", "-cR", str(KOK / "CryptoHighway"), str(t / "CryptoHighway")], check=True)
    for a in ARAC:
        (t / a).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / a, t / a)
    return t


def kos(t: Path, sunucu: bool) -> int:
    env = dict(os.environ, SK_X462_KOK=str(t))
    if not sunucu:
        env["SK_X462_SUNUCUSUZ"] = "1"
    r = subprocess.run([sys.executable, str(t / "tools/numbers/x462_p03_vitrin_guard.py")], env=env, capture_output=True,
                       text=True, timeout=600)
    return r.returncode


def uygula(t: Path, dosya, eski: str, yeni: str) -> bool:
    for d in (dosya if isinstance(dosya, tuple) else (dosya,)):
        p = t / d
        m = p.read_text(encoding="utf-8")
        if m.count(eski) < 1 or (d != J and d != G and m.count(eski) != 1):
            return False
        p.write_text(m.replace(eski, yeni, 1 if d not in (J, G) else 1), encoding="utf-8")
    return True


def main() -> int:
    t = kopya()
    try:
        if kos(t, False) != 0 or kos(t, True) != 0:
            print("🔴 mutasyonsuz kopya KIRMIZI — sınav kurulamadı")
            return 2
        shutil.rmtree(t)
        olu, sag, kur = 0, [], []
        for ad, dosya, eski, yeni, sunucu in MUTASYONLAR + [KONTROL]:
            t = kopya()
            if not uygula(t, dosya, eski, yeni):
                kur.append(ad)
                shutil.rmtree(t)
                continue
            rc = kos(t, sunucu)
            shutil.rmtree(t)
            if ad.startswith("K0"):
                if rc != 0:
                    sag.append(ad + " (kontrol KIRMIZI)")
                continue
            if rc != 0:
                olu += 1
            else:
                sag.append(ad)
        t = Path(tempfile.mkdtemp(prefix="x462-bos-"))
    finally:
        shutil.rmtree(t, ignore_errors=True)
    toplam = len(MUTASYONLAR)
    for a in kur:
        print(f"   KURULAMADI: {a}")
    for a in sag:
        print(f"   SAĞ: {a}")
    durum = "✅" if olu == toplam and not sag and not kur else "🔴"
    print(f"{durum} x462_p03_vitrin_mutasyon {olu}/{toplam} öldü + kontrol yeşil" if durum == "✅" else
          f"{durum} x462_p03_vitrin_mutasyon {olu}/{toplam}")
    return 0 if durum == "✅" else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
