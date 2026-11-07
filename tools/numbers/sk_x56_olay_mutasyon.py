#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X56 tp-sl-tur tur olayı tostu (`sk_x56_olay_guard`) gerçekten görüyor mu

Her mutant bir yasayı bozar (model · kablo · taze olay · tek ses · hareket kapısı · ayna · saf davranış); nöbet onunla ölmek
zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_x56_olay_guard.py"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
MOD = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
OLAY = "CryptoHighway/SK/Train/SKTpSlOlay.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    ("M1 olay alanı okunmuyor", MOD, 'olay = h["olay"].flatMap(SKCumleSatiri.init)', "olay = nil"),
    ("M2 tost grafikte değil", KAL, ".overlay(alignment: .top) { SKTrainToast(icerik: $toast).padding(.top, normalizeHeight(12)) }", ""),
    ("M3 ilk görünüş izi kurmuyor", KAL, ".onAppear { oncekiOlayIzi = olayIzi }", ".onAppear { }"),
    ("M4 arka planda iz düşmüyor", KAL, "        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in\n            oncekiOlayIzi = nil\n        }\n", ""),
    ("M5 olay değişimi dinlenmiyor", KAL, ".onChange(of: olayIzi) { _, yeni in olayiSoyle(yeni) }", ""),
    ("M6 yeni sefer izi sıfırlamıyor", KAL, "            oncekiOlayIzi = nil\n            toast = nil\n        }", "        }"),
    ("M7 metin istemcide kuruluyor", KAL, "let metin = taze.olay?.metin(baglam.ders.sonucCumleleri)", "let metin = taze.olay?.anahtar"),
    ("M8 hareket kapısı yok", KAL, "RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: SKTpSlOlay.tostKimligi(taze), metin: metin) }",
     "toast = SKTrainToastIcerigi(id: SKTpSlOlay.tostKimligi(taze), metin: metin)"),
    ("M9 kalıp da ses çalıyor (çift ses)", KAL, "        RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: SKTpSlOlay.tostKimligi(taze), metin: metin) }\n",
     "        RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: SKTpSlOlay.tostKimligi(taze), metin: metin) }\n        SFXManager.shared.play(.dismiss, haptic: .light)\n"),
    ("M10 taze olay seçici başka", KAL, "SKTpSlOlay.tazeOlay(eski: oncekiOlayIzi, yeni: yeni)", "yeni.last"),
    ("M11 ilk okuma tost çıkarır", OLAY, "guard let eski else { return nil }", "let eski = eski ?? []"),
    ("M12 aynı olay ikinci kez", OLAY, "onceki[$0.turId] != true", "true"),
    ("M13 ilk tur seçilir (son değil)", OLAY, "return yeni.last { $0.olay != nil && onceki[$0.turId] != true }",
     "return yeni.first { $0.olay != nil && onceki[$0.turId] != true }"),
    ("M14 tost kimliği anahtarsız", OLAY, 'iz.turId + "·" + (iz.olay?.anahtar ?? "")', "iz.turId"),
    ("M15 izler kalıbı süzmüyor", OLAY, "turlar.filter { $0.kalip == .tpSlTur }.map", "turlar.map"),
    ("M16 EN ayna eksik", EN, '"sk.train.p11.olay.tpVurduEksi" = ', '"sk.train.p11.olay.tpVurduEksiX" = '),
    ("M18 375 tost fikstürü elle düzenlenir", "CryptoHighway/SK/Train/SKTpSlOlayGenislikFiksturu.swift", '"deger":-5201', '"deger":-5200'),
    ("M19 375 ölçümü tostu atlar", "CryptoHighway/SK/Train/SKP11GenislikOlcumu.swift", " + SKTpSlOlayGenislikParcalari.parcalar()", ""),
    ("M17 TR ayna eksik", TR, '"sk.train.p01.olay.void" = ', '"sk.train.p01.olay.voidX" = '),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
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


# Mutasyon betiği nöbet DEĞİL (süit keşif desenini taşımaz). Elle koşum: python3 tools/numbers/sk_x56_olay_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
