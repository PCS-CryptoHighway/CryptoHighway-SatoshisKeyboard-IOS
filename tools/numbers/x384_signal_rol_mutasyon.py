#!/usr/bin/env python3
"""X384 + X385 SIGNAL ROL — mutasyon koşusu (2026-11-17) · tools/numbers/x384_signal_rol_guard.py

İlgili dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X384_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya
YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x384_signal_rol_guard.py"
TR = "CryptoHighway/Components/Signal/TrendChart.swift"
OL = "CryptoHighway/Components/Signal/Probabilities.swift"
SVG = "CryptoHighway/Assets.xcassets/Images/signal/signalArrow.imageset/signalArrow.svg"
IKI = "CryptoHighway/SK/Bilgi/SKIkiKatman.swift"
DOSYALAR = [TR, OL, SVG, IKI]

MUTANTLAR = [
    # E1 · kendi başına küçülme
    ("M1 kaba skTekSatir geri döner", TR, "            .rdlYazi(.satirMetni)\n            .foregroundStyle(",
     "            .rdlYazi(.satirMetni)\n            .skTekSatir()\n            .foregroundStyle(", "E1"),
    ("M2 tek sayıya minimumScaleFactor", TR, "                    .fixedSize().offset(x: 1 * Self.eksenAdimi)",
     "                    .fixedSize().offset(x: 1 * Self.eksenAdimi).minimumScaleFactor(0.76)", "E1"),
    # E2 · beş sayı çentikte
    ("M3 -1,0 fixedSize'sız", TR, "                    .fixedSize().offset(x: -2 * Self.eksenAdimi)",
     "                    .offset(x: -2 * Self.eksenAdimi)", "E2"),
    ("M4 -1,0 yanlış çentikte", TR, "                    .fixedSize().offset(x: -2 * Self.eksenAdimi)",
     "                    .fixedSize().offset(x: -1 * Self.eksenAdimi)", "E2"),
    ("M5 boşluk dolgulu sıfır", TR, 'Text(verbatim: "0")', 'Text(verbatim: "0    ")', "E2"),
    ("M6 eski 64 pt satır", TR, "            ZStack {\n                // Eksen sayıları",
     "            HStack(spacing: normalizeWidth(64)) {\n                // Eksen sayıları", "E2"),
    # E3 · adım = çentik
    ("M7 adım normalize aralığa döner", TR, "static let eksenAdimi: CGFloat = 80", "static let eksenAdimi: CGFloat = 64", "E3"),
    # E4 · aynı rol
    ("M8 eksen etiket rolüne", TR, "            .rdlYazi(.satirMetni)\n            .foregroundStyle(",
     "            .rdlYazi(.etiket)\n            .foregroundStyle(", "E4"),
    ("M9 onaylı dikey eksen başka rol", OL,
     "Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni)",
     "Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi(.rozet)", "E4"),
    # E5 · tek bileşen
    ("M10 ikinci signalArrow kopyası", OL, "    var body: some View {\n        HStack {",
     "    private var ok2: some View { Image(\"signalArrow\") }\n    var body: some View {\n        HStack {", "E5"),
    # B1 · ortak oran
    ("M13 Medium kendi boyunda", OL,
     "Text(\"Medium\")\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n",
     "Text(\"Medium\")\n                    .rdlYazi(.kartBasligi)\n", "B1"),
    ("M14 makro başlık yalnız kendi ölçeğiyle", OL,
     "Text(\"Macro\\nEnvironment\")\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n",
     "Text(\"Macro\\nEnvironment\")\n                    .rdlYazi(.kartBasligi)\n", "B1"),
    # B2 · merdiven
    ("M15 basamaklar sabit yazılır", OL, "return SKMetinSozlesmesi.seritBasamaklari.first",
     "return [1, 0.92, 0.84, SKMetinSozlesmesi.asgariOlcek].first", "B2"),
    ("M16 taban 0,6'ya iner", OL, "?? SKMetinSozlesmesi.asgariOlcek\n", "?? 0.6\n", "B2"),
    # B3 · davranış
    ("M17 sınırda sığan basamak atlanır", OL, "{ dogal * $0 <= yuva }", "{ dogal * $0 < yuva }", "B3"),
    ("M18 ölçü yokken taban", OL, "guard dogal > 0, yuva > 0 else { return 1 }",
     "guard dogal > 0, yuva > 0 else { return SKMetinSozlesmesi.asgariOlcek }", "B3"),
    ("M19 en küçük sığan basamak seçilir", OL, "SKMetinSozlesmesi.seritBasamaklari.first { dogal * $0 <= yuva }",
     "SKMetinSozlesmesi.seritBasamaklari.last { dogal * $0 <= yuva }", "B3"),
    # B4 · ölçü
    ("M20 yuva ölçülmez", OL, ".onGeometryChange(for: CGFloat.self) { $0.size.width } action: { makroYuva = $0 }",
     ".onGeometryChange(for: CGFloat.self) { $0.size.height } action: { _ = $0 }", "B4"),
    ("M21 doğal genişlik ölçekli kopyadan", OL, "                            .environment(\\.skYaziOlcegi, 1)\n",
     "                            .environment(\\.skYaziOlcegi, baslikOlcegi)\n", "B4"),
    ("M22 doğal genişlik kısıtlı kopyadan", OL, "                            .fixedSize()\n                            .hidden()",
     "                            .hidden()", "B4"),
    # denetim tur 20 · 13 (a)(b) + şart 1
    ("M25 kap yan yana HStack", TR, "            ZStack {\n                // Eksen sayıları",
     "            HStack(spacing: 0) {\n                // Eksen sayıları", "E2"),
    ("M26 tek sayıya scaleEffect", TR, "                    .fixedSize().offset(x: 2 * Self.eksenAdimi)",
     "                    .fixedSize().offset(x: 2 * Self.eksenAdimi).scaleEffect(0.8)", "E1"),
    ("M27 tek sayıya skYaziOlcegi", TR, "                    .fixedSize().offset(x: 2 * Self.eksenAdimi)",
     "                    .fixedSize().offset(x: 2 * Self.eksenAdimi).environment(\\.skYaziOlcegi, 0.84)", "E1"),
    ("M28 tek sayıya .font", TR, "                Text(verbatim: \"0\")\n                    .fixedSize()",
     "                Text(verbatim: \"0\")\n                    .font(.footnote).fixedSize()", "E1"),
    ("M29 ok görseli ölçeklenir", TR, "            Image(\"signalArrow\")\n",
     "            Image(\"signalArrow\").resizable().frame(width: normalizeWidth(323))\n", "E3"),
    ("M30 ortak oran kalkar", TR, "            .environment(\\.skYaziOlcegi, eksenOlcegi)", "", "E6"),
    ("M31 eksen oranı sabit", TR, "return SKMetinSozlesmesi.seritBasamaklari.first { 2 * eksenAdimi",
     "return [1, 0.92, 0.84, 0.76].first { 2 * eksenAdimi", "E6"),
    ("M32 sınırda sığan basamak atlanır", TR, "ucDogal * $0 / 2 + piksel <= kart / 2", "ucDogal * $0 / 2 + piksel < kart / 2", "E6"),
    ("M33 yarı en yerine tam en", TR, "ucDogal * $0 / 2 + piksel <= kart / 2", "ucDogal * $0 + piksel <= kart / 2", "E6"),
    ("M34 kart eni ölçülmez", TR, "action: { kartGenisligi = $0 }", "action: { _ = $0 }", "E6"),
    ("M35 uç doğal en ölçekli kopyadan", TR, "                .environment(\\.skYaziOlcegi, 1)\n                .fixedSize()",
     "                .environment(\\.skYaziOlcegi, eksenOlcegi)\n                .fixedSize()", "E6"),
    ("M36 makro yuva tam genişlik değil", OL, "                    .frame(maxWidth: .infinity)\n                    .onGeometryChange",
     "                    .onGeometryChange", "B4"),
    ("M37 Medium kendi boyunu yazar", OL,
     "Text(\"Medium\")\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n",
     "Text(\"Medium\")\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n                    .font(.headline)\n", "B1"),
    ("M39 piksel payı düşer", TR, "ucDogal * $0 / 2 + piksel <= kart / 2", "ucDogal * $0 / 2 <= kart / 2", "E6"),
    ("M38 eksen ölçek bloğu işaretsiz", TR, "    // X384-OLCEK:SON\n", "", "V1"),
    # V1
    ("M11 svg yok", SVG, None, None, "V1"),
    ("M12 TrendChart yok", TR, None, None, "V1"),
    ("M23 ölçek bloğu işaretsiz", OL, "    // X385-OLCEK:SON\n", "", "V1"),
    ("M24 SKMetinSozlesmesi yok", IKI, None, None, "V1"),
]

KONTROLLER = [
    ("K2 yorumda sabit oran", OL, "    // X385-OLCEK:SON\n", "    // eski: .minimumScaleFactor(0.6) yalnız makroda\n    // X385-OLCEK:SON\n"),
    ("K1 yorumda eski skTekSatir", TR, "            // X384: tek satır `fixedSize` ile; kendi başına küçülen sayı yok.\n",
     "            // X384: tek satır `fixedSize` ile; eski `.skTekSatir()` / `.minimumScaleFactor(` kalktı.\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X384_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x384-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, _ = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X384 + X385 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
