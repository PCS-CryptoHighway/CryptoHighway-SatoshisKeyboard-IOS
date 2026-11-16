#!/usr/bin/env python3
"""X331 AJAN T3 — mutasyon koşusu (2026-11-16) · tools/numbers/x331_cekmece_cip_guard.py

`CryptoHighway/SK/{Kabuk,Ekranlar}`in GEÇİCİ kopyası bozulur; nöbet `SK_X331_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x331_cekmece_cip_guard.py"
DUR = "CryptoHighway/SK/Kabuk/SKKabukDurumu.swift"
CEK = "CryptoHighway/SK/Kabuk/SKCekmece.swift"
ICE = "CryptoHighway/SK/Kabuk/SKCekmeceIcerigi.swift"
KKB = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
RAY = "CryptoHighway/SK/Ekranlar/SKRayKoku.swift"

CIP_KOLU = ("            if cip != nil {\n"
            "                // X331: dünya içi çip ŞİMDİ (sekme gizliyken) — bekletilirse sayfanın görevi iptal kalır.\n"
            "                bekleyenAcilis = nil\n"
            "                ac()\n"
            "            } else {\n"
            "                // İtme sekme değişince (doğru yığın).\n"
            "                bekleyenAcilis = ac\n"
            "            }\n")

MUTANTLAR = [
    ("C1 çip sekmeyle aynı işlemde bekletilir (eski hâl)", DUR, CIP_KOLU, "            bekleyenAcilis = ac\n", "C"),
    ("C2 çip bir tur ertelenir", DUR, "                bekleyenAcilis = nil\n                ac()\n            } else {",
     "                bekleyenAcilis = nil\n                DispatchQueue.main.async { ac() }\n            } else {", "C"),
    ("C3 çip bekleyen kapanışa konur", DUR, "                bekleyenAcilis = nil\n                ac()\n            } else {",
     "                bekleyenAcilis = ac\n            } else {", "C"),
    ("C4 çip hiç seçilmez", DUR, "                bekleyenAcilis = nil\n                ac()\n            } else {",
     "                bekleyenAcilis = nil\n            } else {", "C"),
    ("I1 itme sekmeyi beklemez", DUR, "                // İtme sekme değişince (doğru yığın).\n                bekleyenAcilis = ac\n",
     "                // İtme sekme değişince (doğru yığın).\n                ac()\n", "I"),
    ("I2 dünya isteği gitmez", DUR, "            }\n            dunyaIste(dunya)\n        } else {", "            }\n        } else {", "I"),
    ("I3 bekleyen açılış ertelenir", DUR, "        bekleyenAcilis = nil\n        ac?()\n    }",
     "        bekleyenAcilis = nil\n        DispatchQueue.main.async { ac?() }\n    }", "I"),
    ("I4 aynı dünyada açılış bekletilir", DUR, "        } else {\n            bekleyenAcilis = nil\n            ac()\n        }\n    }",
     "        } else {\n            bekleyenAcilis = ac\n        }\n    }", "I"),
    ("K1 çekmece satırı kendi dünyasında açılmaz", CEK,
     "kapat({ durum.raydaAc(yol, dunya: sahip.dunya, pil: sahip.pil, router: router) })", "kapat({ yol.yurut(router) })", "K"),
    ("K2 bekleyen açılış sekmeden önce koşar", KKB,
     "            secim.wrappedValue = d\n            durum.dunyaIstegiAlindi()\n",
     "            durum.bekleyenAcilisiKos()\n            secim.wrappedValue = d\n            durum.dunyaIstegiAlindi()\n", "K"),
    ("A1 başka sekmeden aynı çipte sayaç artmaz (denetim öncesi)", DUR,
     "                if baskaSekme, acikCip == cip.ad { self?.cipAcilisi[dunya, default: 0] += 1 }\n", "", "A"),
    ("A5 aynı sekmede de sayaç artar (302e495d hâli)", DUR,
     "if baskaSekme, acikCip == cip.ad { self?.cipAcilisi", "if acikCip == cip.ad { self?.cipAcilisi", "A"),
    ("A6 sekme koşulu ters", DUR,
     "        let baskaSekme = router.activeTab != dunya.yigin\n", "        let baskaSekme = router.activeTab == dunya.yigin\n", "A"),
    ("A2 açık çip sec'ten önce okunmaz", DUR,
     "        let acikCip = rayCipi[dunya]\n        // X331 ikinci denetim",
     "        // X331 ikinci denetim", "A"),
    ("A3 kök sayaç kimliği almaz", KKB, "                .id(durum.cipAcilisi[dunya, default: 0])\n", "", "A"),
    ("A4 sayaçta kayma sıfırlanmaz", KKB,
     "        .onChange(of: durum.cipAcilisi[dunya]) { _, _ in\n            SKUstKayma.icin(dunya).yaz(0)\n",
     "        .onChange(of: durum.cipAcilisi[dunya]) { _, _ in\n", "A"),
    ("R1 dünya satırı pilsiz döner", ICE, "if let d = satir.dunya { return (d, satir.pil) }", "if let d = satir.dunya { return (d, nil) }", "R"),
    ("R2 çekmece rayları okumaz", CEK, "let cipler = dunya.ray(secenek.anahtar)", "let cipler = [SKCip]()", "R"),
    ("V1 Train kökleri kümesi okunamaz", RAY, "static let trainKokleri: Set<SKYol>", "static let trainKokleriX: Set<SKYol>", "V1"),
    ("KONTROL yorum satırı", DUR, "                // İtme sekme değişince (doğru yığın).\n",
     "                // İtme sekme değişince (doğru yığın).\n                // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X331_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=120)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x331-mut-") as d:
        kopya = Path(d)
        (kopya / "CryptoHighway/SK").mkdir(parents=True)
        for alt in ("Kabuk", "Ekranlar"):
            shutil.copytree(KOK / "CryptoHighway/SK" / alt, kopya / "CryptoHighway/SK" / alt)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
