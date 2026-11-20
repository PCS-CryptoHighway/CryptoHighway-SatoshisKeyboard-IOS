#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_train_bolge_536i_guard` gerçekten görüyor mu (Blok 536-i, KARAR 140 aynası)

Her mutant bir kuralı bozar ya da ESKİ hâli (845273ad: `void` bilinmez, `train:` ders şablonunda aranır) geri getirir;
YALNIZ bu nöbetle ölmek zorundadır (D davranış · S saf · K katalog · C çağıran). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya` + TurkceSayiEki + fikstür) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_train_bolge_536i_guard.py"
FX = "tools/numbers/sk_train_bolge_536i_fikstur.json"
T = "CryptoHighway/SK/Train/"
MOD, KAR, SUN, BOL = T + "SKTrainModelleri.swift", T + "SKKarne.swift", T + "SKBolgeSunum.swift", T + "Kalip/SKKalipBolge.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
INFO = "CryptoHighway/SK/Bilgi/icerik/train.icerik.json"

MUTANTLAR = [
    # ── D (swiftc fikstür) ──
    ("D1 void bölge düşer (eski compactMap kaybı)", MOD, 'case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d),\n                  let turns',
     'case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d).flatMap({ $0 == .void ? nil : $0 }),\n                  let turns'),
    ("D2 void sözü SINANMADI", MOD, 'case .void: return ("sk.train.p04.durum.void", "VOID · NO DATA")',
     'case .void: return ("sk.train.p04.durum.expired", "NOT TESTED")'),
    ("D3 void rolü zarar", SUN, "case .void: return SKDefterSunum.durumRolu(.void)", "case .void: return .zarar"),
    ("D4 void aktif (bant çizilir)", MOD, "var aktif: Bool { self == .wait || self == .eval }", "var aktif: Bool { self != .held }"),
    ("D5 katalogda yoksa ders şablonu", KAR, "return katalog(k, d.map { Self.bicim($0, dil: dil) })",
     "return katalog(k, d.map { Self.bicim($0, dil: dil) }) ?? sablonlar[anahtar]"),
    ("D6 belirteç sırası sözlükten", MOD, 'let sirali = (0..<degerler.count).compactMap { degerler["p\\($0 + 1)"] }',
     "let sirali = degerler.sorted { $0.key > $1.key }.map(\\.value)"),
    ("D7 kesintili pN kabul", MOD, "return sirali.count == degerler.count ? sirali : nil", "return sirali"),
    ("D8 önek yanlış", MOD, 'return "sk.train." + anahtar.dropFirst', 'return "sk." + anahtar.dropFirst'),
    ("D9 train: ders şablonunda aranır (eski)", KAR, "        if let k = katalogAnahtari {", "        if let k = katalogAnahtari, false {"),
    # ── S ──
    ("S1 SKBolgeSunum SwiftUI", SUN, "import Foundation", "import Foundation\nimport SwiftUI"),
    # ── K ──
    ("K1 ⓘ VOID satırı yok (eski)", INFO, " If the price record for a minute is missing: VOID, no points.", ""),
    ("K2 TR olay.void satırı yok", TR, '"sk.train.p04.olay.void" = "%@: bir dakikanın fiyat kaydı yok. VOID, puan yok.";\n', ""),
    ("K3 fikstür alanı eksik", FX, '"bestAtr": null, "tutmaEsigi": 64220', '"tutmaEsigi": 64220'),
    # ── C ──
    ("C1 durumRengi elle", BOL, "        d.rol.renk\n", "        d == .void ? .rdlSoluk : d.rol.renk\n"),
    ("C2 durumMetni elle", BOL, "        AppLocale.t(d.metinAnahtari.0, value: d.metinAnahtari.1)\n",
     '        d == .void ? "VOID" : AppLocale.t(d.metinAnahtari.0, value: d.metinAnahtari.1)\n'),
    ("C3 olay satırı katalogsuz", BOL, "if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {",
     "if let olay = z.olay?.metin(baglam.ders.sonucCumleleri, katalog: { _, _ in nil }) {"),
    ("C4 katalogdan anahtarı basar", KAR, "        guard sablon != anahtar else { return nil }\n", ""),
    ("C5 karne rengi elle", BOL, "SKDefterIzgarasi.Hucre(metin: SKKalipBolge.durumMetni(s.st), renk: SKKalipBolge.durumRengi(s.st), rozet: .cerceve)",
     "SKDefterIzgarasi.Hucre(metin: SKKalipBolge.durumMetni(s.st), renk: .rdlSoluk, rozet: .cerceve)"),
    ("C6 karne void düşer", BOL, "let st = SKTrainBolgeDurumu(rawValue: d), let turns = h[\"turns\"].sayi else { return nil }",
     "let st = SKTrainBolgeDurumu(rawValue: d), st != .void, let turns = h[\"turns\"].sayi else { return nil }"),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in ("CryptoHighway/Utils/TurkceSayiEki.swift", FX):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r = kos(td)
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
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
