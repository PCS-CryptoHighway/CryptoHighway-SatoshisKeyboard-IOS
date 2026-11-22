#!/usr/bin/env python3
"""
`x467_p03_donmus_kart_guard` mutasyon sınavı (#467).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
K = "CryptoHighway/SK/Train/Kalip/SKKalipCagri.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
J = "tools/numbers/sk_p03_vitrin_fikstur.json"
DOSYALAR = (K, EN, TR, J, "tools/numbers/x467_p03_donmus_kart_guard.py")

MUTASYONLAR = [
    ("M1 biten çağrının kartı düşer (eski davranış)", K, "if let t = puanlanan ?? donmus {", "if let t = puanlanan {"),
    ("M2 donmuş kart en eski bitenden", K, "private var donmus: SKTrainTurDTO? { bitenler.first }", "private var donmus: SKTrainTurDTO? { bitenler.last }"),
    ("M3 bitenler VOID'i de alır", K, '.filter { $0.kalip == .cagri && $0.sonuc?["tuttu"].flatMap(Self.mantik) != nil }', ".filter { $0.kalip == .cagri && $0.durum.bittiMi }"),
    ("M4 bitenler en yeni önce değil", K, ".sorted { $0.sira > $1.sira }", ".sorted { $0.sira < $1.sira }"),
    ("M5 donmuş rozet «AÇIK» der", K, "        if Self.sonuclandi(t), let tuttu = t.sonuc?[\"tuttu\"].flatMap(Self.mantik) {", "        if false, let tuttu = t.sonuc?[\"tuttu\"].flatMap(Self.mantik) {"),
    ("M6 rozet sonucu tek renkte", K, "renk: SKTrainRolSunum.bolgeSonucRengi(tuttu: tuttu))\n        }\n        guard t.durum == .bekliyor", "renk: .rdlSoluk)\n        }\n        guard t.durum == .bekliyor"),
    ("M7 donmuş kartta PUANLANIYOR 5/5", K, "if !sonuclandi, let n = g.puanlanan, let m = g.puanMumu {", "if let n = g.puanlanan, let m = g.puanMumu {"),
    ("M8 ücret istemci sabitiyle", K, "dolumUcretleri: t.dolumlar.map(\\.ucretP1x),", "dolumUcretleri: t.dolumlar.map { _ in 100 },"),
    ("M9 donmuş anı istemci saatinden", K, 'if sonuclandi, let ms = t.sonuc?["acildiMs"]?.sayi {', "if sonuclandi, let ms = Optional(Date().timeIntervalSince1970 * 1000) {"),
    ("M10 an süren kartta da", K, 'if sonuclandi, let ms = t.sonuc?["acildiMs"]?.sayi {', 'if let ms = t.sonuc?["acildiMs"]?.sayi {'),
    ("M11 tek kapı VOID'i sonuçlanmış sayar", K, 't.durum.bittiMi && t.sonuc?["tuttu"].flatMap(mantik) != nil', "t.durum.bittiMi"),
    ("M12 donmuş kart karar kartının yanında", K, "            if let t = kararBekleyen {\n", "            if let t = kararBekleyen ?? donmus {\n"),
    ("M13 TR söz katalogdan düşer", TR, '"sk.train.p03.geriDondu" =', '"sk.train.p03.geriDonduX" ='),
    ("M14 vitrin cikti hâlinde süren çağrı", J, '"durum": "KAPANDI"', '"durum": "ACIK"'),
]
KONTROL = ("K0 kontrol: yalnız yorum", K, "    private var donmus: SKTrainTurDTO? { bitenler.first }", "    // kontrol\n    private var donmus: SKTrainTurDTO? { bitenler.first }")


def kopya() -> Path:
    t = Path(tempfile.mkdtemp(prefix="x467-"))
    for d in DOSYALAR:
        (t / d).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, t / d)
    return t


def kos(t: Path) -> int:
    r = subprocess.run([sys.executable, str(t / "tools/numbers/x467_p03_donmus_kart_guard.py")],
                       env=dict(os.environ, SK_X467_KOK=str(t)), capture_output=True, text=True, timeout=120)
    return r.returncode


def main() -> int:
    t = kopya()
    try:
        if kos(t) != 0:
            print("🔴 mutasyonsuz kopya KIRMIZI — sınav kurulamadı")
            return 2
    finally:
        shutil.rmtree(t, ignore_errors=True)
    olu, sag, kur = 0, [], []
    for ad, dosya, eski, yeni in MUTASYONLAR + [KONTROL]:
        t = kopya()
        try:
            p = t / dosya
            m = p.read_text(encoding="utf-8")
            if (dosya == J and eski not in m) or (dosya != J and m.count(eski) != 1):
                kur.append(ad)
                continue
            p.write_text(m.replace(eski, yeni) if dosya == J else m.replace(eski, yeni, 1), encoding="utf-8")
            rc = kos(t)
        finally:
            shutil.rmtree(t, ignore_errors=True)
        if ad.startswith("K0"):
            if rc != 0:
                sag.append(ad + " (kontrol KIRMIZI)")
        elif rc != 0:
            olu += 1
        else:
            sag.append(ad)
    for a in kur:
        print(f"   KURULAMADI: {a}")
    for a in sag:
        print(f"   SAĞ: {a}")
    ok = olu == len(MUTASYONLAR) and not sag and not kur
    print(f"{'✅' if ok else '🔴'} x467_p03_donmus_kart_mutasyon {olu}/{len(MUTASYONLAR)}" + (" öldü + kontrol yeşil" if ok else ""))
    return 0 if ok else 1


if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
