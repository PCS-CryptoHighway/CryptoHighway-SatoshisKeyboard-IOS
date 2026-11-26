#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #434 · Train zamanı oyun saatinden (`/sk/time` ile hizalanan `SKOyunSaati.ortak`).

#432 denetimi (denetci-3): `SKTrainZaman.saat = SKSaat()` hiç hizalanmıyordu → Train sayaçları (tur başlığı · P03 /
P16 / P18 kartları · #432 pencere kapısı) cihaz saatini okuyordu; cihaz ileriyse kapı sunucu hâlâ kabul ederken kapanırdı.

  S1 TEK SAAT — `SKTrainZaman.saat` = `SKOyunSaati.ortak.trainSaat` (#500: aynı `/sk/time` hizalamasının duvar anı,
     `epochMs − saatOfsetMs`; davranışı `x500_train_duvar_saati_guard`); `SKTrainZaman` gövdesinde `SKSaat()` kurulmaz.
  S2 ŞİMDİ — `SKTrainZaman.simdi` `saat.simdiEpochMs(cihazEpochMs:)` ile (oyun saati farkı uygulanır).
  S3 İKİNCİ SAAT YOK — `CryptoHighway/SK/Train/**` içinde çıplak `SKSaat()` kurulmaz (Train kendi saatini doğurmaz).
  S4 HİZALAMA VAR — oyuncu yolunda `SKIlerlemeServisi` `SKOyunSaati.ortak.hizala()` çağırır (sunum paneli sayılmaz).
  S5 NOT — `SKTurDurumu.swift` başı «hizalama bağlı değil» demiyor; oyun saatini anlatıyor.
  V  VAKUM — okunamayan dosya = 🔴.

Koşum: python3 tools/numbers/x434_train_saat_guard.py · Mutasyon: `x434_train_saat_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X434_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
TUR = U / "SK/Train/SKTurDurumu.swift"
TRAIN = U / "SK/Train"


def govde(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def kodsuz_yorum(s: str) -> str:
    return "\n".join(l.split("//", 1)[0] for l in s.splitlines())


def main() -> int:
    hata: list[str] = []
    try:
        t = TUR.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1
    z = govde(t, "enum SKTrainZaman {")
    if not z:
        hata.append("V `enum SKTrainZaman` yok")
    else:
        if "@MainActor static var saat: SKSaat { SKOyunSaati.ortak.trainSaat }" not in z:
            hata.append("S1 `SKTrainZaman.saat` oyun saatinin Train saati (`SKOyunSaati.ortak.trainSaat`) değil")
        if "SKSaat()" in kodsuz_yorum(z):
            hata.append("S1 `SKTrainZaman` çıplak `SKSaat()` kuruyor (hizalanmayan ikinci saat)")
        simdi = govde(z, "static func simdi(_ cihaz: Date) -> Date {")
        if "saat.simdiEpochMs(cihazEpochMs:" not in simdi:
            hata.append("S2 `simdi` oyun saatinin farkını uygulamıyor (`saat.simdiEpochMs`)")

    dosyalar = list(TRAIN.rglob("*.swift"))
    if len(dosyalar) < 30:
        hata.append(f"V Train dosyası az okundu ({len(dosyalar)})")
    for f in dosyalar:
        if "SKSaat()" in kodsuz_yorum(f.read_text(encoding="utf-8", errors="replace")):
            hata.append(f"S3 {f.relative_to(KOK)} çıplak `SKSaat()` kuruyor")

    # Oyuncunun yolundaki hizalama `SKIlerlemeServisi`nde (sunum paneli `SKSunum*` geliştirici aracıdır, sayılmaz).
    try:
        ilerleme = kodsuz_yorum((U / "SK/Servis/SKIlerlemeServisi.swift").read_text(encoding="utf-8"))
    except OSError as e:
        ilerleme = ""
        hata.append(f"V SKIlerlemeServisi okunamadı: {e}")
    hizala = ilerleme.count("SKOyunSaati.ortak.hizala()")
    if hizala < 1:
        hata.append("S4 oyuncu yolunda (`SKIlerlemeServisi`) `SKOyunSaati.ortak.hizala()` yok — oyun saati cihaz saati kalır")

    bas = t.split("import SwiftUI", 1)[0]
    if "hizalaması bugün" in bas or "hiçbir yerde bağlı değil" in bas or "OYUN SAATİ" not in bas:
        hata.append("S5 `SKTurDurumu.swift` başı oyun saatini anlatmıyor (eski «hizalama bağlı değil» notu)")

    if hata:
        print("🔴 x434_train_saat_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x434_train_saat_guard — S1 Train saati SKOyunSaati.ortak.trainSaat · S2 simdi farkı uygular · "
          f"S3 {len(dosyalar)} Train dosyasında çıplak SKSaat() 0 · S4 oyuncu yolunda hizala() {hizala} · S5 not güncel")
    return 0


if __name__ == "__main__":
    sys.exit(main())
