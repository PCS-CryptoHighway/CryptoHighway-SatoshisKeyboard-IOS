"""
`x136_son_islem_guard` mutasyon sınavı (#136 · KARAR 169).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
Üç `sonIslem` anahtarının EN + TR baytı ayrı ayrı mutasyonla sınanır (Server'da poz/yayma yalnız sayımla korunuyordu).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
POZ = "CryptoHighway/SK/Terminal/SKPozisyonPaneli.swift"
YAY = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
P14 = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYaymaP14.swift"
CEK = "CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift"
DOSYALAR = (EN, TR, POZ, YAY, P14, CEK, "tools/numbers/x136_son_islem_guard.py", "tools/numbers/x136_son_islem_probe.swift")

MUTASYONLAR = [
    ("M1 EN poz.sonIslem baytı", EN, '"sk.terminal.poz.sonIslem" = "Last trade · CLOSE waits for a fresh price";',
     '"sk.terminal.poz.sonIslem" = "Last trade · CLOSE waits";'),
    ("M2 TR poz.sonIslem baytı", TR, '"sk.terminal.poz.sonIslem" = "Son işlem · KAPAT taze fiyatı bekliyor";',
     '"sk.terminal.poz.sonIslem" = "Son işlem · KAPAT bekliyor";'),
    ("M3 EN yayma.sonIslem baytı", EN, '"sk.train.yayma.sonIslem" = "LAST TRADE: START waits for a fresh price.";',
     '"sk.train.yayma.sonIslem" = "OFFLINE: START waits for a fresh price.";'),
    ("M4 TR yayma.sonIslem baytı (okurun düzelttiği tekrar geri döner)", TR,
     '"sk.train.yayma.sonIslem" = "SON İŞLEM: BAŞLAT taze fiyatı bekliyor.";',
     '"sk.train.yayma.sonIslem" = "SON İŞLEM: taze fiyat bekleniyor, BAŞLAT bekliyor.";'),
    ("M5 EN p14.kur.sonIslem baytı", EN,
     '"sk.train.p14.kur.sonIslem" = "LAST TRADE: waiting for a fresh price, START is locked.";',
     '"sk.train.p14.kur.sonIslem" = "LAST TRADE: START is locked.";'),
    ("M6 TR p14.kur.sonIslem baytı", TR, '"sk.train.p14.kur.sonIslem" = "SON İŞLEM: taze fiyat bekleniyor, BAŞLAT kilitli.";',
     '"sk.train.p14.kur.sonIslem" = "SON İŞLEM: BAŞLAT kilitli.";'),
    ("M7 eski TR OFFLINE satırı silinir (eksiltme)", TR, '"sk.train.yayma.cevrimdisi" =', '"sk.train.yayma.cevrimdisiX" ='),
    ("M8 pozisyon kapısı hep OFFLINE der", POZ, "kilitSonIslem(durumSonIslem: d == .sonIslem, veriTamam: true)",
     "kilitSonIslem(durumSonIslem: false, veriTamam: true)"),
    ("M9 yayma kapısı önizlemeyi yok sayar", YAY, "veriTamam: !onizlemeCevrimdisi(sembol))", "veriTamam: true)"),
    ("M10 P14 kapısı önizleme hatasını yok sayar", P14, "veriTamam: !onizlemeHatali && ", "veriTamam: "),
    ("M14 P14 «son işlem» dalı silinir (hep OFFLINE)", P14,
     "if durum == .sonIslem, SKTerminalTazelik.kilitSonIslem(durumSonIslem: true, veriTamam: !onizlemeHatali",
     "if false, SKTerminalTazelik.kilitSonIslem(durumSonIslem: true, veriTamam: !onizlemeHatali"),
    ("M15 yayma eski OFFLINE satırı silinir (eksiltme)", YAY,
     'if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.train.yayma.cevrimdisi"',
     'if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.train.yayma.secimYok"'),
    ("M11 P14 Swift yedeği EN baytından ayrılır", P14,
     'value: "LAST TRADE: waiting for a fresh price, START is locked.")', 'value: "LAST TRADE")'),
    ("M12 çekirdek veriyi yok sayar (sessiz + eksik önizleme → «son işlem»)", CEK, "        durumSonIslem && veriTamam\n",
     "        durumSonIslem\n"),
    ("M13 çekirdek her zaman «son işlem»", CEK, "        durumSonIslem && veriTamam\n", "        true\n"),
]
KONTROL = ("K yalnız yorum değişir", POZ, "// KARAR 169 (#136): akış canlı, sembol sessizse söz «son işlem»",
           "// KARAR 169 (#136) yorum: akış canlı, sembol sessizse söz «son işlem»")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x136_son_islem_guard.py")],
                          env={**os.environ, "SK_X136_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for rel in DOSYALAR:
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x136_son_islem_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x136_son_islem_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
