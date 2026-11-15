#!/usr/bin/env python3
"""X287 PİYASALAR ROZETİ ŞERİDİ ANLATIR (KARAR 161 c) — mutasyon koşusu (2026-11-15) · tools/numbers/x287_serit_rozeti_guard.py

`CryptoHighway` Swift + strings dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X287R_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu
`raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x287_serit_rozeti_guard.py"
L = "CryptoHighway/SK/Terminal/SKPazarListesi.swift"
R = "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift"
K = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
B = "CryptoHighway/SK/Terminal/SKTerminalBesleme.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    # S1 · saf kural
    ("M1 sessiz coin canlı sayılmaz", L, "$0 == .canli || $0 == .sonIslem }.count", "$0 == .canli }.count", "S1"),
    ("M2 sayı yerine 1", L, "if cevrimdisi > 0 { return .cevrimdisi(cevrimdisi) }", "if cevrimdisi > 0 { return .cevrimdisi(1) }", "S1"),
    ("M3 tek canlı yeter", L, "canli == durumlar.count ? .canli : .baglaniyor", "canli > 0 ? .canli : .baglaniyor", "S1"),
    ("M4 boş liste canlı", L, "!durumlar.isEmpty && canli == durumlar.count", "canli == durumlar.count", "S1"),
    ("M5 çevrimdışı önceliksiz", L, "        if cevrimdisi > 0 { return .cevrimdisi(cevrimdisi) }\n        let canli",
     "        let canli", "S1"),
    # B1 · şerit
    ("M6 rozet yine seçili coin", L, "                SKPazarSeritRozeti(semboller: Self.semboller)\n",
     "                SKTerminalBeslemeOkuyucu(sembol: durum.sembol) { d, _, _ in\n                    SKCanliRozeti(durum: d)\n                }\n", "B1"),
    ("M7 ⓘ feed gider", L, '                SKBilgiDugmesi(kimlik: "terminal.feed")\n', "", "B1"),
    ("M8 çip yaşı gider", L, "SKGecenSure.kisa(Double(yasMs ?? 0) / 1000, dil: AppLocale.paraDili)", "\"\"", "B1"),
    # B2 · aynı hesap
    ("M9 şerit soketi okumaz", B, "                    adresVar: APIConfig.adres != nil, soket: soket, tikVar: tik != nil,\n",
     "                    adresVar: APIConfig.adres != nil, soket: .connected, tikVar: tik != nil,\n", "B2"),
    ("M10 sayılı rozet yerine düz OFFLINE", L, "SKCanliRozeti(durum: .cevrimdisi, cevrimdisiSayisi: n)", "SKCanliRozeti(durum: .cevrimdisi)", "B2"),
    ("M11 yalnız ilk coin", B, "let durumlar = semboller.map {", "let durumlar = semboller.prefix(1).map {", "B2"),
    # G1 · grafik başlığı
    ("M12 grafik başlığı şeride geçer", K, "SKCanliRozeti(durum: durum, nabiz: true)", "SKPazarSeritRozeti(semboller: SKPazarListesi.semboller)", "G1"),
    # L1 · söz
    ("M13 EN söz uydurulur", EN, '"sk.rozet.cevrimdisiSayisi" = "%@ OFFLINE";', '"sk.rozet.cevrimdisiSayisi" = "%@ DOWN";', "L1"),
    ("M14 TR söz yanlış", TR, '"sk.rozet.cevrimdisiSayisi" = "%@ ÇEVRİMDIŞI";', '"sk.rozet.cevrimdisiSayisi" = "%@ KOPUK";', "L1"),
    ("M15 TR anahtarı yok", TR, '"sk.rozet.cevrimdisiSayisi" = "%@ ÇEVRİMDIŞI";\n', "", "L1"),
    ("M16 rozet sayıyı basmaz", R, 'Text(cevrimdisiSayisi.map { AppLocale.t("sk.rozet.cevrimdisiSayisi", SKSayi.sayi(Double($0), hane: 0, dil: AppLocale.paraDili)) }\n                 ?? ',
     "Text(", "L1"),
    ("M17 sayılı rozet soluk", R, "                .foregroundStyle(Color.rdlAmber)\n", "                .foregroundStyle(Color.rdlSoluk)\n", "L1"),
    ("M20 rozet kendi zamanlayıcısı", L, "        SKTerminalSeritOkuyucu(semboller: semboller) { durumlar in\n",
     "        TimelineView(.periodic(from: .now, by: 1)) { _ in EmptyView() }\n        SKTerminalSeritOkuyucu(semboller: semboller) { durumlar in\n", "B2"),
    # V1
    ("M18 liste dosyası yok", L, None, None, "V1"),
    ("M19 saf blok işareti gider", L, "// SERIT-ROZETI-SAF:BAS\n", "", "V1"),
]

KONTROLLER = [
    ("K1 yorumda eski okuyucu", L, "                // X287 (KARAR 161 c): rozet dört coinin hâlinden (seçili coin değil).\n",
     "                // eski: SKTerminalBeslemeOkuyucu(sembol: durum.sembol)\n"),
]

def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X287R_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=900).returncode


def kopya(hedef: Path) -> None:
    for p in [*(KOK / "CryptoHighway").rglob("*.swift"), *(KOK / "CryptoHighway" / "Localization").rglob("Localizable.strings")]:
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    if eski == "":
        if p.exists():
            return False
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(yeni, encoding="utf-8")
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x287r-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            print(f"  {'✓' if rc == istenen else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += rc == istenen
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"MUTASYON {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
