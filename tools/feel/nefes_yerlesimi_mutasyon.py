#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `nefes_yerlesimi_guard` Y4/Y5 (547 iniş D1, 2026-11-01) gerçekten görüyor mu

Her mutant «ekranın tek nabzı» kuralını bozar; nöbet onunla ölmek zorundadır (çıkış 1). Kaynak
(`CryptoHighway/`) ve nöbet GEÇİCİ bir kopyaya alınır, nöbet kopyanın kökünden koşar. Depoya
YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = "tools/feel/nefes_yerlesimi_guard.py"
P01 = "CryptoHighway/SK/Train/SKP01Parcalari.swift"
TPS = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
OYN = "CryptoHighway/SK/Train/SKDersOynatici.swift"
ROZ = "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift"
TER = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
ES = "                    AmbientNabizEsi(surucu: \"train.oynatici.nabiz\", period: SKCanliRozeti.trainNabizPeriyodu, renk: .rdlVeri,\n"
IZ = ES
IKINCI = '                    AmbientBreath(screenKey: "train.p01.iz.nabiz", period: 1.4) { f in daire(iz).opacity(f) }\n' + ES
IZINLI = '    "sk.klavye.karne",       # DEBUG karne kancası `-skKlavyeKademe`\n'

# (ad, [(dosya, eski, yeni), …])
MUTANTLAR = [
    ("N1 aynı ekranda ikinci AmbientBreath (78610961 hâli: dize anahtarı izinli kümede)",
     [(P01, IZ, IKINCI), (NOBET, IZINLI, IZINLI + '    "train.p01.iz.nabiz",\n')]),
    ("N2 aynı ekranda ikinci AmbientBreath, değişkenli anahtar", [(P01, IZ,
     "                    AmbientBreath(screenKey: Self.anahtar, period: 1.4) { f in daire(iz).opacity(f) }\n" + ES)]),
    ("N3 aynı ekranda ikinci nabızlı LIVE rozeti", [(TPS, "                p01CanliFiyat\n",
     '                p01CanliFiyat\n                SKCanliRozeti(durum: .canli, nabiz: true, nabizAnahtari: "train.oynatici.nabiz")\n')]),
    ("N4 rozet izinsiz anahtarla", [(OYN, 'nabizAnahtari: "train.oynatici.nabiz",', 'nabizAnahtari: "train.p01.iz.nabiz",')]),
    # Çapa durum ifadesinden bağımsız (I-P09a `kalipCanli ?? d` yaptı); nabız bayrağı + anahtar birlikte.
    ("N5 Train ekranı nabzını kaybeder", [(OYN, 'nabiz: true, nabizAnahtari: "train.oynatici.nabiz",',
     'nabiz: false, nabizAnahtari: "train.oynatici.nabiz",')]),
    # 543-b: rozet nabzı `AmbientNabiz` katman kipinde; ikinci sürücü aynı adla sayılır.
    ("N6 rozet sürücüsü iki kez", [(ROZ, "                    AmbientNabiz(screenKey: nabizAnahtari,",
     "                    AmbientNabiz(screenKey: nabizAnahtari, renk: .rdlVeri)\n                    AmbientNabiz(screenKey: nabizAnahtari,")]),
    ("N7 rozet anahtarı değişkenden", [(OYN, 'nabizAnahtari: "train.oynatici.nabiz",', "nabizAnahtari: anahtar,")]),
    # ── 547-b: tek sürücü + en çok bir eş, ortak periyot ──
    ("N9 eş farklı periyotta", [(P01, ES, ES.replace("SKCanliRozeti.trainNabizPeriyodu", "SKCanliRozeti.nabizPeriyodu"))]),
    ("N10 Train rozeti ortak periyottan çıktı", [(OYN, ", periyot: SKCanliRozeti.trainNabizPeriyodu)", ")")]),
    ("N11 ikinci eş (iki tüketiciden fazla)", [(P01, ES, ES.replace("renk: .rdlVeri,\n", "renk: .rdlVeri)\n") + ES)]),
    ("N12 eş kendi sürücüsüne döndü (ikinci AmbientGate kaydı)", [(P01, ES,
     '                    AmbientNabiz(screenKey: "train.p01.iz.nabiz", period: 1.4, renk: .rdlVeri)\n' + ES)]),
    ("N13 eş Train dışında", [(TER, "SKCanliRozeti(durum: durum, nabiz: true)",
     "SKCanliRozeti(durum: durum, nabiz: true); AmbientNabizEsi(period: SKCanliRozeti.trainNabizPeriyodu, renk: .rdlVeri)")]),
    # ── 547-b d1: eş sürücüsünü izler (OFFLINE'da atmaz) ──
    ("N14 OFFLINE'da eş atar (eş kapısı sürücüyü okumuyor)", [("CryptoHighway/Utils/AmbientNabizEsi.swift",
     "\n            && durum.atan.contains(surucu)\n", "\n")]),
    ("N15 OFFLINE'da eş atar (sürücü deftere yazmıyor)", [("CryptoHighway/Utils/AmbientNabiz.swift",
     "            .onChange(of: nabizAcik, initial: true) { _, a in AmbientNabizDurumu.ortak.bildir(screenKey, atiyor: a) }\n", "")]),
    ("N16 eş başka sürücüyü izler", [(P01, 'surucu: "train.oynatici.nabiz"', 'surucu: "sk.terminal.canli"')]),
    ("N8 Terminal rozeti izinsiz varsayılan dışı anahtar", [(TER, "SKCanliRozeti(durum: durum, nabiz: true)",
     'SKCanliRozeti(durum: durum, nabiz: true, nabizAnahtari: "sk.terminal.ikinci")')]),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(td / NOBET)], capture_output=True, text=True).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        shutil.copytree(KOK / "CryptoHighway", td / "CryptoHighway")
        (td / NOBET).parent.mkdir(parents=True)
        shutil.copy2(KOK / NOBET, td / NOBET)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, degisim in MUTANTLAR:
            asil = {d: (td / d).read_text(encoding="utf-8") for d, _, _ in degisim}
            yeni = dict(asil)
            capa = True
            for d, eski, ye in degisim:
                if yeni[d].count(eski) != 1:
                    print(f"🔴 {ad}: ÇAPA {yeni[d].count(eski)} (1 olmalı) — {d}")
                    capa = False
                    break
                yeni[d] = yeni[d].replace(eski, ye, 1)
            if not capa:
                kotu += 1
                continue
            try:
                for d, m in yeni.items():
                    (td / d).write_text(m, encoding="utf-8")
                r = kos(td)
            finally:
                for d, m in asil.items():
                    (td / d).write_text(m, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
