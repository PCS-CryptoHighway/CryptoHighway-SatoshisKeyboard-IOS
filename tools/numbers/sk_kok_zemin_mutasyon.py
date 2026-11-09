#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — `sk_kok_zemin_guard` zeminsiz kökü gerçekten görüyor mu (X79).

Her mutant kaynağın GEÇİCİ kopyasında bir kuralı bozar; nöbet `SK_KOK_ZEMIN_KOK=<kopya>`
ile koşar ve KIRMIZI yanmak zorundadır. Depoya yazılmaz. (Nöbet değildir.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_kok_zemin_guard.py"
PAKET = "CryptoHighway/SK/Paket/SKPaketlerKoku.swift"
YON = "CryptoHighway/Routing/MainFlowRouter.swift"
DUN = "CryptoHighway/SK/Kabuk/SKDunyaKoku.swift"
ISK = "CryptoHighway/SK/Ekranlar/SKM3KokIskeleti.swift"
SAY = "CryptoHighway/SK/Ekranlar/SKKabukSayfasi.swift"
YOL = "CryptoHighway/SK/Train/SKYollar.swift"
Z = ".skM3KokZemini()"
YENI = "\nstruct SKYeniKok: View {\n    var id = 0\n    var body: some View { ScrollView { EmptyView() } }\n}\n"
PAKET_YON = "case .skPaketlerKoku: SKPaketlerKoku()"
DUNYA_KOK = "SKLegendKoku()"

# (ad, dosya, eski, yeni, ek dosya + ek metin)
MUTANTLAR = [
    ("M1 Packs zemini silinir", PAKET, "        " + Z + "\n", "", None),
    ("M2 Packs zemini yoruma alınır", PAKET, "        " + Z + "\n", "        // " + Z + "\n", None),
    ("M3 Packs zemini saydamlaşır", PAKET, "        " + Z + "\n", "        .background(Color.rdlZemin.opacity(0.5))\n", None),
    ("M4 parametreli kök zemin kaybeder", YOL, Z, "", None),
    ("M5 yönlendiriciye zeminsiz yeni kök", YON, PAKET_YON, PAKET_YON + "\n            case .dayLedger: SKYeniKok(id: 1)", (PAKET, YENI)),
    ("M6 dünyaya zeminsiz yeni kök", DUN, DUNYA_KOK, "SKYeniKok()", (PAKET, YENI)),
    ("M7 skM3KokZemini boşalır", ISK, "self.background(Color.rdlZemin)", "self", None),
    ("M8 kabuk sayfası zemini düşer", SAY, "            " + Z + "\n", "", None),
    ("M9 yönlendiricide destinationView kayar", YON, "func destinationView", "func hedefGorunumu", None),
    ("M10 çağrılan kökün struct'ı yok", PAKET, "struct SKPaketlerKoku: View", "struct SKPaketlerKokuX: View", None),
]


def kos(kopya: Path) -> tuple[int, str]:
    r = subprocess.run(
        [sys.executable, str(NOBET)],
        env=dict(os.environ, SK_KOK_ZEMIN_KOK=str(kopya)),
        capture_output=True,
        text=True,
    )
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="sk-kok-zemin-") as td:
        kopya = Path(td)
        shutil.copytree(KOK / "CryptoHighway/SK", kopya / "CryptoHighway/SK")
        shutil.copytree(KOK / "CryptoHighway/Routing", kopya / "CryptoHighway/Routing")
        rc, cikti = kos(kopya)
        if rc != 0:
            print(f"🔴 KONTROL kırmızı, sınav geçersiz: {cikti}")
            return 1
        print(f"✅ KONTROL yeşil: {cikti}")
        kacan = 0
        for ad, dosya, eski, yeni, ek in MUTANTLAR:
            hedef = kopya / dosya
            asil = hedef.read_text(encoding="utf-8")
            if eski not in asil:
                print(f"🔴 {ad}: çapa yok, mutant uygulanmadı")
                kacan += 1
                continue
            hedef.write_text(asil.replace(eski, yeni), encoding="utf-8")
            ek_yol = kopya / ek[0] if ek else None
            ek_asil = ek_yol.read_text(encoding="utf-8") if ek_yol else None
            if ek_yol:
                ek_yol.write_text(ek_asil + ek[1], encoding="utf-8")
            rc, cikti = kos(kopya)
            hedef.write_text(asil, encoding="utf-8")
            if ek_yol:
                ek_yol.write_text(ek_asil, encoding="utf-8")
            if rc == 0 or "Traceback" in cikti:
                print(f"🔴 KAÇTI {ad}: rc={rc} {cikti[-200:]}")
                kacan += 1
            else:
                print(f"✅ öldü {ad}: {cikti.splitlines()[0][:90]}")
        rc, cikti = kos(kopya)
        if rc != 0:
            print("🔴 son kontrol kırmızı: kopya geri dönmedi")
            return 1
    print(f"{'🔴' if kacan else '✅'} {len(MUTANTLAR) - kacan}/{len(MUTANTLAR)} mutant öldü")
    return 1 if kacan else 0


raise SystemExit(main())
