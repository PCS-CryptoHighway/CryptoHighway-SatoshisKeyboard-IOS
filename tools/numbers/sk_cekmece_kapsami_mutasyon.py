#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_cekmece_kapsami_guard.py (M3 I4-K, 2026-09-28)

Her mutasyon KENDİ yasasını kırmalıdır; yeşil kalan mutasyon nöbetin kör
olduğunu söyler. Dosyalar yedeklenir, her mutasyondan sonra geri konur.
⚠ Nöbet DEĞİLDİR (kaynağı yazar; süite paralel giremez).
"""
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
DOSYA = {"yol": KABUK / "SKYol.swift", "cek": KABUK / "SKCekmeceIcerigi.swift",
         "kok": KABUK / "SKDunyaKoku.swift"}
NOBET = Path(__file__).with_name("sk_cekmece_kapsami_guard.py")

MUTASYONLAR = [
    ("K1 çekmece satırı söküldü (DAY LEDGER)", "C1", "cek",
     '            .init(ad: "DAY LEDGER",   hedef: .yol(.dayLedger)),\n', ''),
    ("K2 hiçbir yere bağlanmayan yeni SKYol", "C1", "yol",
     "    case inviteGift\n", "    case inviteGift\n    case yetim\n"),
    ("K3 yorumdaki bağ sayılmaz (TRANSPARENCY yoruma)", "C1", "cek",
     '        .init(ad: "TRANSPARENCY",    hedef: .yol(.transparency)),\n',
     '        // .init(ad: "TRANSPARENCY",    hedef: .yol(.transparency)),\n'),
    ("K4 skFazlasi sırası bozuldu", "C3", "cek",
     '        .init(ad: "LFK",             hedef: .yol(.lfk)),\n'
     '        .init(ad: "TOKEN LAUNCH",    hedef: .yol(.tokenLaunch)),\n',
     '        .init(ad: "TOKEN LAUNCH",    hedef: .yol(.tokenLaunch)),\n'
     '        .init(ad: "LFK",             hedef: .yol(.lfk)),\n'),
    ("K5 M3 çekmece satırı henuzYok'a döndü", "C4", "cek",
     '        .init(ad: "INVITE & GIFT",   hedef: .yol(.inviteGift)),\n',
     '        .init(ad: "INVITE & GIFT",   hedef: .henuzYok("M3")),\n'),
    ("K6 dünya kökü çizimi söküldü (Dōjō)", "C1b", "kok",
     "            LFAPlayView()\n", "            EmptyView()\n"),
    ("K7 M4 çekmece satırı henuzYok'a döndü (MERGE FALL)", "C5", "cek",
     '        .init(ad: "MERGE FALL",      hedef: .yol(.mergeFall)),\n',
     '        .init(ad: "MERGE FALL",      hedef: .henuzYok("M4")),\n'),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    yedek = {k: f.read_text(encoding="utf-8") for k, f in DOSYA.items()}
    satirlar, gecen = [], 0
    try:
        kod, _ = kos()
        if kod != 0:
            print("🔴 başlangıç ölçümü kırmızı — sınav anlamsız")
            return 1
        for ad, yasa, hedef, eski, yeni in MUTASYONLAR:
            metin = yedek[hedef]
            if metin.count(eski) != 1:
                satirlar.append(f"🔴 {ad:48s} → İDDİA TUTMADI ({metin.count(eski)} eşleşme)")
                continue
            DOSYA[hedef].write_text(metin.replace(eski, yeni), encoding="utf-8")
            kod, cikti = kos()
            if kod != 0 and f"{yasa} ·" in cikti:
                gecen += 1
                satirlar.append(f"🟢 {ad:48s} → {yasa} kırıldı")
            else:
                satirlar.append(f"🔴 {ad:48s} → {yasa} KIRILMADI (nöbet kör)")
            DOSYA[hedef].write_text(metin, encoding="utf-8")
    finally:
        for k, f in DOSYA.items():
            f.write_text(yedek[k], encoding="utf-8")
    kod, son = kos()
    print("═══ MUTASYON KARNESİ — sk_cekmece_kapsami_guard ═══\n")
    print("\n".join(satirlar))
    print(f"ⓘ kapanış ölçümü → {'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    return 0 if gecen == len(MUTASYONLAR) and kod == 0 else 1


_kod = main()
sys.exit(_kod)
