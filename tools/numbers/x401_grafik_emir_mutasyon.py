#!/usr/bin/env python3
"""X401 — mutasyon koşusu (2026-11-17) · tools/numbers/x401_grafik_emir_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X401_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ; karne `x401_grafik_emir_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x401_grafik_emir_guard.py"
KARNE = KOK / "tools/numbers/x401_grafik_emir_karnesi.txt"
ISARET = "CryptoHighway/NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
BICIM = "CryptoHighway/NewComponents/Crypto/SKGrafikEksenBicimi.swift"
TUS = "CryptoHighway/NewComponents/Terminal/LongShortSheet/SKEmirTusuGorunumu.swift"
EMIR = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
GIRDI = "CryptoHighway/Components/CryptoMarket/SKTutarGirdisi.swift"
LIMIT = "CryptoHighway/Components/CryptoMarket/LeverageLimitMarket.swift"

ESKI_OPAK = '            .opacity((usdAmountInput == "0" || keyboardMissing) ? 0.5 : 1)\n'
YENI_OPAK_BAS = "            .opacity(SKEmirTusuGorunumu.soluk(\n"

MUTANTLAR = [
    # G — eksen
    ("M1 saniye adımları yok (2 dk pencere dakika söz)", ISARET,
     "        .saniye(1), .saniye(2), .saniye(5), .saniye(10), .saniye(15), .saniye(30),\n", "", "G"),
    ("M2 saniye adımı dakika sözüyle basılır", ISARET, "            if n < 60 { return .saniye }", "            if n < 1 { return .saniye }", "G"),
    ("M3 1 günden uzun pencerede saat adımı tarihsiz", ISARET, "            return pencere > 86_400 ? .gunSaat : .dakika",
     "            return .dakika", "G"),
    ("M4 pencerenin dışına işaret (sağ uç açık değil)", ISARET, "            while k * Double(n) <= sonY, sonuc.count < tavan {",
     "            while k * Double(n) <= sonY + Double(n), sonuc.count < tavan {", "G"),
    ("M5 işaret sınırı 8 (sıkışık eksen)", ISARET, "    static let enCok = 5\n", "    static let enCok = 8\n", "G"),
    ("M6 gün adımı hizasız (her gün işaret)", ISARET, "                if sira % n == 0 { sonuc.append(gun) }", "                sonuc.append(gun)", "G"),
    ("M7 saniye sözü saniyesiz", BICIM, ".minute(.twoDigits).second(.twoDigits).locale(yerel(kimlik))",
     ".minute(.twoDigits).locale(yerel(kimlik))", "G"),
    ("M8 gün + saat sözü gün ve ay taşımaz", BICIM, "Date.FormatStyle.dateTime.day().month(.abbreviated).hour(",
     "Date.FormatStyle.dateTime.hour(", "G"),
    ("M9 sol uç da işaret alır (yarı açık değil)", ISARET, "            var k = (basY / Double(n)).rounded(.down) + 1",
     "            var k = (basY / Double(n)).rounded(.down)", "G"),
    # B — emir tuşu görünümü
    ("M10 eşit tutar da soluk", TUS, "        return tutarP1x > serbestP1x", "        return tutarP1x >= serbestP1x", "B"),
    ("M11 bilinmeyen bakiye «aştı» sayılır", TUS,
     "        guard let serbestP1x, serbestP1x.isFinite, tutarP1x.isFinite else { return false }",
     "        guard let serbestP1x, serbestP1x.isFinite, tutarP1x.isFinite else { return true }", "B"),
    ("M12 soluk kural bakiyeyi okumaz", TUS, "        tutarSifir || klavyeYok || bakiyeyiAsiyor(tutarP1x: tutarP1x, serbestP1x: serbestP1x)",
     "        tutarSifir || klavyeYok", "B"),
    ("M13 sayfa eski opaklık satırına döner (bakiye aşımında parlak)", EMIR, None, "OPAK", "B"),
    ("M14 tuş bakiye aşımında kapanır (görünüm yerine davranış)", EMIR, "            .disabled(marketFiyatBekleniyor)\n",
     "            .disabled(marketFiyatBekleniyor || usdAmountInput == \"0\")\n", "B"),
    ("M15 tavan yerine toplam bakiye", EMIR, "                serbestP1x: userVM.wallet?.marketAvailableBalance\n",
     "                serbestP1x: userVM.wallet.flatMap { Double($0.usdBalance) }\n", "B"),
    # T — teminat girdisi
    ("M16 dilin ayracı çevrilmez", GIRDI, "Double(kirpik.replacingOccurrences(of: ondalik, with: \".\"))", "Double(kirpik)", "T"),
    ("M17 kutu çıplak Double'a döner", LIMIT, "if let num = SKTutarGirdisi.sayi(newValue, ondalik: AppLocale.paraDili.ondalik),",
     "if let num = Double(newValue),", "T"),
    ("M18 ayraç sabit virgül (EN noktası okunmaz)", LIMIT, "SKTutarGirdisi.sayi(newValue, ondalik: AppLocale.paraDili.ondalik)",
     "SKTutarGirdisi.sayi(newValue, ondalik: \",\")", "T"),
    ("M19 boş kutu 0 yazar (kaydırıcı sıfıra)", GIRDI, "        guard !kirpik.isEmpty else { return nil }", "        guard !kirpik.isEmpty else { return 0 }", "T"),
    # KONTROL
    ("KONTROL eksen dosyasına yorum", ISARET, "    static let enCok = 5\n", "    // kontrol\n    static let enCok = 5\n", None),
    ("KONTROL girdi dosyasına yorum", GIRDI, "        guard !kirpik.isEmpty else { return nil }\n",
     "        // kontrol\n        guard !kirpik.isEmpty else { return nil }\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X401_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def opak_eski(t: str) -> str:
    i = t.find(YENI_OPAK_BAS)
    if i < 0:
        return t
    j = t.find(") ? 0.5 : 1)\n", i)
    return t[:i] + ESKI_OPAK + t[j + len(") ? 0.5 : 1)\n"):]


def main() -> int:
    tamam = 0
    satirlar: list[str] = []
    with tempfile.TemporaryDirectory(prefix="sk-x401-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        satirlar.append(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        print(satirlar[-1])
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski is None:
                m = opak_eski(t)
                if m == t:
                    satirlar.append(f"🔴 {ad}: çapa yok ({dosya})")
                    print(satirlar[-1])
                    continue
            else:
                if eski not in t:
                    satirlar.append(f"🔴 {ad}: çapa yok ({dosya})")
                    print(satirlar[-1])
                    continue
                m = t.replace(eski, yeni, 1)
            p.write_text(m, encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:110] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            satirlar.append(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
            print(satirlar[-1])
    satirlar.append(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    print(satirlar[-1])
    KARNE.write_text("X401 mutasyon karnesi (x401_grafik_emir_mutasyon.py)\n" + "\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
