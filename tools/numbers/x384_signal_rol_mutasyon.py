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
    ("M10 ikinci signalArrow kopyası", OL, "    var body: some View {\n        let b = SKMetinSozlesmesi.seritBasamaklari",
     "    private var ok2: some View { Image(\"signalArrow\") }\n    var body: some View {\n        let b = SKMetinSozlesmesi.seritBasamaklari", "E5"),
    # B1 · ortak oran
    ("M13 Medium kendi boyunda", OL,
     "Text(AppLocale.t(\"Medium\"))\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n",
     "Text(AppLocale.t(\"Medium\"))\n                    .rdlYazi(.kartBasligi)\n", "B1"),
    ("M14 makro başlık yalnız kendi ölçeğiyle", OL,
     "Text(AppLocale.t(\"Macro\\nEnvironment\"))\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n",
     "Text(AppLocale.t(\"Macro\\nEnvironment\"))\n                    .rdlYazi(.kartBasligi)\n", "B1"),
    # B2 · merdiven
    # B3 · davranış
    # B4 · ölçü
    # Onay 294 · 1.g (X403): ViewThatFits adayları (eski M15–M23 · M36 ortakBaslikOlcegi + ölçü kopyasını vuruyordu, kod kalktı)
    ("M40 aday sabit oranla", OL, "yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3])",
     "yanYana(1); yanYana(0.92); yanYana(0.84); yanYana(0.76)", "B2"),
    ("M41 alt alta aday düşer", OL, "altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3])", "altAlta(b[0])", "B2"),
    ("M42 son çare düşer", OL, "            altAlta(1, olcekli: true)\n", "", "B2"),
    ("M43 alt alta önce denenir", OL, "yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3])\n            altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3])",
     "altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3])\n            yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3])", "B2"),
    ("M44 merdiven sabit yazılır", OL, "let b = SKMetinSozlesmesi.seritBasamaklari", "let b: [CGFloat] = [1, 0.92, 0.84, 0.76]", "B2"),
    ("M45 yan yana eşit üçte bir", OL, "        HStack(spacing: 8) {\n            makroKarti(oran)", "        SKEsitIkiliDuzen(aralik: 8) {\n            makroKarti(oran)", "B3"),
    ("M46 orta kart başka oran", OL, "            ortaKarti(oran)\n            uzunKarti(oran)", "            ortaKarti(1)\n            uzunKarti(oran)", "B3"),
    ("M47 son çare ölçeksiz", OL, "uzunKarti(oran).minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)", "uzunKarti(oran)", "B3"),
    ("M48 makro kendi ölçeğine döner", OL, "                    .multilineTextAlignment(.center)\n                    .lineLimit(2)",
     "                    .multilineTextAlignment(.center)\n                    .minimumScaleFactor(0.6)\n                    .lineLimit(2)", "B4"),
    ("M49 kart oranı sabit", OL, "private func uzunKarti(_ baslikOlcegi: CGFloat) -> some View {",
     "private func uzunKarti(_ oran: CGFloat) -> some View {\n        let baslikOlcegi: CGFloat = 1", "B4"),
    ("M58 yatay uç uzun biçime döner", TR, "                Text(verbatim: SKSayi.sayi(1.0, hane: 0, dil: AppLocale.paraDili))\n                    .fixedSize()",
     "                Text(verbatim: SKSayi.sayi(1.0, hane: 1, dil: AppLocale.paraDili))\n                    .fixedSize()", "E7"),
    ("M59 dikey uç uzun biçime döner", OL, "Text(verbatim: SKSayi.sayi(-1.0, hane: 0, dil: AppLocale.paraDili))\n                                .rdlYazi",
     "Text(verbatim: SKSayi.sayi(-1.0, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi", "E7"),
    ("M60 ara sayı kısaltılır", OL, "Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni).skTekSatir()",
     "Text(verbatim: SKSayi.sayi(0.5, hane: 0, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni).skTekSatir()", "E7"),
    ("M61 orta 0 çıplak Text(\"0\")'a döner (#475)", OL, "Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni).skTekSatir()",
     "Text(\"0\")\n                                .rdlYazi(.satirMetni).skTekSatir()", "V1"),
    ("M62 orta 0 ondalıklı yazılır (#475)", OL, "Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))\n                                .rdlYazi",
     "Text(verbatim: SKSayi.sayi(0.0, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi", "E7"),
    ("M50 dizilim bloğu işaretsiz", OL, "    // UFUK-DIZILIM:SON\n", "", "V1"),
    ("M51 uzun ufuk etiketi satır eniyle", OL, "                    .skSozcukIdeali(AppLocale.t(\"signal.trendProbability\"))\n                Rectangle()\n                    .frame(height: 1)\n                    .foregroundStyle(Color.rdlMetin.opacity(0.1))\n                    .padding(.vertical, normalizeHeight(16))\n\n                ZStack(alignment: .center)",
     "                Rectangle()\n                    .frame(height: 1)\n                    .foregroundStyle(Color.rdlMetin.opacity(0.1))\n                    .padding(.vertical, normalizeHeight(16))\n\n                ZStack(alignment: .center)", "B5"),
    ("M52 makro hüküm satır eniyle", OL, "                    .skSozcukIdeali(Self.makroHukmu(signalVM.signalData?.mtpiValue))\n", "", "B5"),
    ("M53 ideal satır eni", OL, 'joined(separator: "\\n")', 'joined(separator: " ")', "B5"),
    ("M54 somut öneride ideal", OL, "guard proposal.width == nil else { return ana.sizeThatFits(proposal) }", "_ = proposal", "B5"),
    ("M57 son aralık ideale girer", OL, "SKSozcukIdealDuzeni(sonAralik: RDLYaziRolu.etiket.araliki)", "SKSozcukIdealDuzeni(sonAralik: 0)", "B5"),
    ("M56 halka idealden çıkarılır", OL, "    // SOZCUK-IDEALI:SON\n" if False else "\n// SOZCUK-IDEALI:SON\n", "\nprivate struct X: Layout { func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize { CGSize(width: 0, height: b.height) } }\n// SOZCUK-IDEALI:SON\n", "B5"),
    ("M55 ForEach ölçü", OL, "\n// SOZCUK-IDEALI:SON\n", "\nprivate var _x: some View { ForEach(0..<1) { _ in EmptyView() } }\n// SOZCUK-IDEALI:SON\n", "B5"),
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
    ("M37 Medium kendi boyunu yazar", OL,
     "Text(AppLocale.t(\"Medium\"))\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n",
     "Text(AppLocale.t(\"Medium\"))\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n                    .font(.headline)\n", "B1"),
    ("M39 piksel payı düşer", TR, "ucDogal * $0 / 2 + piksel <= kart / 2", "ucDogal * $0 / 2 <= kart / 2", "E6"),
    ("M38 eksen ölçek bloğu işaretsiz", TR, "    // X384-OLCEK:SON\n", "", "V1"),
    # V1
    ("M11 svg yok", SVG, None, None, "V1"),
    ("M12 TrendChart yok", TR, None, None, "V1"),
    ("M24 SKMetinSozlesmesi yok", IKI, None, None, "V1"),
]

KONTROLLER = [
    ("K3 yorumda sabit oran", OL, "    // UFUK-DIZILIM:SON\n", "    // eski: .minimumScaleFactor(0.6) yalnız makroda\n    // UFUK-DIZILIM:SON\n"),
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
