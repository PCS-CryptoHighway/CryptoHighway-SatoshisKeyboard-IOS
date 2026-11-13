#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X160 (Terminal pozisyon/işlem listesi uçuştaki canlı olayı ezmez)

Her mutant bir kuralı bozar ya da ESKİ hâli (d3294306: yanıt listeyi baştan yazar, defter yok) geri getirir;
`sk_terminal_liste_x160_guard` onunla ölmek zorundadır (çıkış 1). Davranış mutantı DERLENMELİ: «probe derlenmedi» ile
ölen mutant sayılmaz. Dosyanın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_terminal_liste_x160_guard.py"
TER = "CryptoHighway/SK/Terminal/SKTerminalServisi.swift"

MUTANTLAR = [
    # ── G · sarmalayıcı ──
    ("M1 eski hâl: yenile pozisyonları baştan yazar", TER,
     "            acikPozisyonlar = SKCanliListe.pozisyonlar(pl.open, olaylar: olaylarSonra(bas), id: \\.id)\n",
     "            acikPozisyonlar = pl.open\n"),
    ("M2 eski hâl: yenile işlemleri baştan yazar", TER,
     "            islemler = SKCanliListe.islemler(ts.items, olaylar: olaylarSonra(bas), id: \\.id)\n",
     "            islemler = ts.items\n"),
    ("M3 eski hâl: pozisyonlar() baştan yazar", TER,
     "        acikPozisyonlar = SKCanliListe.pozisyonlar(l.open, olaylar: olaylarSonra(bas), id: \\.id)\n",
     "        acikPozisyonlar = l.open\n"),
    ("M4 eski hâl: islemler() baştan yazar", TER,
     "islemler = SKCanliListe.islemler(s.items, olaylar: olaylarSonra(bas), id: \\.id);", "islemler = s.items;"),
    ("M5 pozisyonlar() olayları yanıt anından alır (uçuştakiler kaçar)", TER,
     "        acikPozisyonlar = SKCanliListe.pozisyonlar(l.open, olaylar: olaylarSonra(bas), id: \\.id)\n",
     "        acikPozisyonlar = SKCanliListe.pozisyonlar(l.open, olaylar: olaylarSonra(olaySirasi), id: \\.id)\n"),
    ("M6 yenile sırayı yanıttan sonra alır", TER,
     "        defer { yukleniyor = false }\n        let bas = olaySirasi\n        do {\n",
     "        defer { yukleniyor = false }\n        do {\n"),
    ("M7 olaylarSonra isteğin kendi sırasını da alır", TER, "olaylar.filter { $0.sira > bas }", "olaylar.filter { $0.sira >= bas }"),
    ("M8 sıra yazımdan sonra artar", TER, "        olaySirasi += 1\n        olaylar.append((olaySirasi, o))\n",
     "        olaylar.append((olaySirasi, o))\n        olaySirasi += 1\n"),
    ("M9 defter kırpılmaz", TER,
     "        if olaylar.count > SKCanliListe.defterTavani { olaylar.removeFirst(olaylar.count - SKCanliListe.defterTavani) }\n", ""),
    # ── R · rol yasası ──
    ("M10 açılış deftere yazılmaz", TER, "        olayYaz(.acildi(p))\n", ""),
    ("M11 tetik deftere yazılmaz", TER, "        olayYaz(.guncellendi(p))\n", ""),
    ("M12 kapanış cevabı deftere yazılmaz", TER, "        olayYaz(.kapandi(id: id, islem: t))\n", ""),
    ("M13 WS karnesi deftere yazılmaz", TER, "        olayYaz(.kapandi(id: k.id, islem: k))\n", ""),
    ("M14 gözcü 409 deftere yazılmaz", TER, "            olayYaz(.kapandi(id: id, islem: nil))\n", ""),
    # ── D · davranış ──
    ("M15 kapanış pozisyonu düşürmez", TER, "                l.removeAll { id($0) == k }\n", "                _ = k\n"),
    ("M16 açılış çift ekler", TER, "                if !l.contains(where: { id($0) == id(p) }) { l.insert(p, at: 0) }\n",
     "                l.insert(p, at: 0)\n"),
    ("M17 tetik kapanmış pozisyonu geri getirir", TER,
     "                if let i = l.firstIndex(where: { id($0) == id(p) }) { l[i] = p }\n",
     "                if let i = l.firstIndex(where: { id($0) == id(p) }) { l[i] = p } else { l.append(p) }\n"),
    ("M18 tetik bayat yanıtı ezmez", TER, "                if let i = l.firstIndex(where: { id($0) == id(p) }) { l[i] = p }\n",
     "                _ = p\n"),
    ("M19 işlem sona eklenir (en yeni altta)", TER,
     "            if case .kapandi(_, let t?) = o, !l.contains(where: { id($0) == id(t) }) { l.insert(t, at: 0) }\n",
     "            if case .kapandi(_, let t?) = o, !l.contains(where: { id($0) == id(t) }) { l.append(t) }\n"),
    ("M20 işlem çift eklenir", TER,
     "            if case .kapandi(_, let t?) = o, !l.contains(where: { id($0) == id(t) }) { l.insert(t, at: 0) }\n",
     "            if case .kapandi(_, let t?) = o { l.insert(t, at: 0) }\n"),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in (TER,):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r, _ = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r, cikti = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            if "probe derlenmedi" in cikti:
                print(f"🔴 {ad}: mutant DERLENMEDİ (ölü sayılmaz)")
                kotu += 1
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
