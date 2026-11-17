#!/usr/bin/env python3
"""X412 CANLI BOY — mutasyon koşusu (2026-11-17) · tools/numbers/x412_canli_boy_guard.py

İlgili dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X412_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya
YAZILMAZ. Karne: `x412_canli_boy_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x412_canli_boy_guard.py"
UYG = KOK / "CryptoHighway"
RDL = "Extensions&Enums/RDLYazi.swift"
IKI = "SK/Bilgi/SKIkiKatman.swift"
NAV = "SK/Kabuk/SKAltNavigator.swift"
UST = "SK/Kabuk/SKUstBar.swift"
PM = "NewComponents/Common/PulseMark.swift"
SB = "Components/Signal/SignalStreakBar.swift"
OKUR = "    @Environment(\\.dynamicTypeSize) private var dinamikTip\n"

MUTANTLAR = [
    # C1
    ("M1 uygulayıcı boyu okumaz", RDL, OKUR, "", "C1"),
    ("M2 uygulayıcı başka ortam okur", RDL, OKUR, "    @Environment(\\.colorScheme) private var dinamikTip\n", "C1"),
    # C2 · doğrudan çağıranlar (her aileden bir örnek + iç içe + yardımcı)
    ("M3 SeferView okumaz", "Components/Sefer/SeferView.swift", OKUR, "", "C2"),
    ("M4 LineDepthRail okumaz", "Components/Identity/LineDepthRail.swift", OKUR, "", "C2"),
    ("M5 iç tip BareChainNotu okumaz", "Components/LFAGame/BareChain/BareChainSatiri.swift",
     "private struct BareChainNotu: View {\n    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.\n" + OKUR,
     "private struct BareChainNotu: View {\n", "C2"),
    ("M6 yardımcı çağıran SKMfKapak okumaz", "SK/MergeFall/SKMergeFallKuyusu.swift",
     "struct SKMfKapak: View {\n    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.\n" + OKUR,
     "struct SKMfKapak: View {\n", "C2"),
    ("M7 yeni çağıran görünüm okumaz", "SK/Kabuk/SKAltNavigator.swift",
     "/// X412 · alt sekme adlarının ortak oranı",
     "struct X412Yeni: View {\n    var body: some View { Text(\"x\").font(.monoOlcekli(10)) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    ("M8 yeni yardımcı enum'u okumayan çağıran", "SK/Kabuk/SKAltNavigator.swift",
     "/// X412 · alt sekme adlarının ortak oranı",
     "enum X412Yardimci {\n    static func harf() -> Text { Text(\"x\").font(.sistemOlcekli(10)) }\n}\n"
     "struct X412Cizen: View {\n    var body: some View { X412Yardimci.harf() }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    ("M9 ViewModifier okumaz", "SK/Kabuk/SKAltNavigator.swift",
     "/// X412 · alt sekme adlarının ortak oranı",
     "struct X412Mod: ViewModifier {\n    func body(content: Content) -> some View { content.font(.glifOlcekli(10)) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    ("M10 yorumdaki okuma sayılmaz", "Components/Sefer/SeferView.swift", OKUR,
     "    // @Environment(\\.dynamicTypeSize) private var dinamikTip\n", "C2"),
    # T1
    ("M11 ortak oran yok (eski hâl)", NAV, "                    .environment(\\.skYaziOlcegi, etiketOrani)\n", "", "T1"),
    ("M12 etiket başına küçülme", NAV, "                    .environment(\\.skYaziOlcegi, etiketOrani)\n",
     "                    .minimumScaleFactor(0.5)\n", "T1"),
    ("M13 oran rolün içinde", NAV,
     "                    .rdlYazi(.satirMetni)\n                    .environment(\\.skYaziOlcegi, etiketOrani)\n",
     "                    .environment(\\.skYaziOlcegi, etiketOrani)\n                    .rdlYazi(.satirMetni)\n", "T1"),
    ("M14 ölçü kopyası çizilir", NAV, "                            .hidden()\n", "", "T1"),
    ("M15 ölçü kopyası kısıtlı", NAV, "                            .fixedSize()\n", "", "T1"),
    ("M16 ölçü kopyası oranlı", NAV, ".environment(\\.skYaziOlcegi, 1)", ".environment(\\.skYaziOlcegi, etiketOrani)", "T1"),
    ("M17 en geniş değil en dar ad", NAV,
     "static var defaultValue: CGFloat = 0\n    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }",
     "static var defaultValue: CGFloat = 0\n    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }", "T1"),
    ("M18 hücre eni ölçülmez", NAV, "        .onPreferenceChange(SKSekmeHucreEni.self) { etiketYuva = $0 }\n", "", "T1"),
    ("M19 sabit oran", NAV, "SKMetinSozlesmesi.ortakOran(dogal: etiketDogal, yuva: etiketYuva)", "0.76", "T1"),
    ("M20 tek satır düştü", NAV,
     "                    .environment(\\.skYaziOlcegi, etiketOrani)\n                    .lineLimit(1)\n",
     "                    .environment(\\.skYaziOlcegi, etiketOrani)\n", "T1"),
    ("M20b ada ayrı minimumScaleFactor (skTekSatir)", NAV,
     "                    .environment(\\.skYaziOlcegi, etiketOrani)\n                    .lineLimit(1)\n",
     "                    .environment(\\.skYaziOlcegi, etiketOrani)\n                    .skTekSatir()\n", "T1"),
    # T2
    ("M21 son basamak seçilir", IKI, "return seritBasamaklari.first { dogal * $0 <= yuva } ?? asgariOlcek",
     "return seritBasamaklari.last { dogal * $0 <= yuva } ?? asgariOlcek", "T2"),
    ("M22 sığmayınca 1", IKI, "return seritBasamaklari.first { dogal * $0 <= yuva } ?? asgariOlcek",
     "return seritBasamaklari.first { dogal * $0 <= yuva } ?? 1", "T2"),
    ("M23 ölçüsüz taban", IKI, "        guard dogal > 0, yuva > 0 else { return 1 }\n        return seritBasamaklari",
     "        guard dogal > 0, yuva > 0 else { return asgariOlcek }\n        return seritBasamaklari", "T2"),
    ("M24 kesin küçük", IKI, "first { dogal * $0 <= yuva }", "first { dogal * $0 < yuva }", "T2"),
    # S1
    ("M29 merdivensiz (eski hâl)", SB, "            SKSigmaMerdiveni {\n", "            Group {\n", "S1"),
    ("M30 alt alta yok", SB, "                VStack(alignment: .leading, spacing: normalizeHeight(8)) {",
     "                HStack(spacing: normalizeHeight(8)) {", "S1"),
    ("M31 çip düştü", SB, "                    streakPill\n                    levelBadge\n                    xpPill\n",
     "                    streakPill\n                    xpPill\n", "S1"),
    ("M32 öncelik yok", SB, "            .layoutPriority(1)\n", "", "S1"),
    # Z1
    ("M25 zil rozeti kesilir", UST,
     "                .fixedSize()\n                .monospacedDigit()",
     "                .monospacedDigit()", "Z1"),
    ("M26 PulseMark kesilir", PM,
     "                    .fixedSize()\n                    .foregroundStyle(kind == .claim",
     "                    .foregroundStyle(kind == .claim", "Z1"),
    # C2 · 37. denetim kör noktaları
    ("M40 extension gövdesinde okumayan çağıran", NAV, "/// X412 · alt sekme adlarının ortak oranı",
     "struct X412Ext: View {\n    var body: some View { x }\n}\nextension X412Ext {\n"
     "    var x: some View { Text(\"x\").font(.monoOlcekli(10)) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    ("M41 çok satırlı uyum", NAV, "/// X412 · alt sekme adlarının ortak oranı",
     "struct X412Cok:\n    View {\n    var body: some View { Text(\"x\").font(.sistemOlcekli(10)) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    ("M42 rdlEtiket çağıran okumaz", NAV, "/// X412 · alt sekme adlarının ortak oranı",
     "struct X412Etk: View {\n    var body: some View { Text(\"x\").font(.rdlEtiket(10)) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    ("M43 extension View içinde ölçekli font", NAV, "/// X412 · alt sekme adlarının ortak oranı",
     "extension View {\n    func x412() -> some View { self.font(.glifOlcekli(10)) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı", "C2"),
    # Z2 · KARAR (d)
    ("M44 rozet oranı yok", UST, "                .environment(\\.skYaziOlcegi, rozetGlifOrani)\n", "", "Z2"),
    ("M45 oran rolün içinde", UST, "                .rdlYazi(.rozet)\n                .environment(\\.skYaziOlcegi, rozetGlifOrani)\n",
     "                .environment(\\.skYaziOlcegi, rozetGlifOrani)\n                .rdlYazi(.rozet)\n", "Z2"),
    ("M46 sabit oran", UST, "                .environment(\\.skYaziOlcegi, rozetGlifOrani)\n",
     "                .environment(\\.skYaziOlcegi, 0.6)\n", "Z2"),
    ("M47 ters oran", UST, "        return tasarim / olcekli\n", "        return olcekli / tasarim\n", "Z2"),
    ("M48 ölçüsüz 0", UST, "        guard tasarim > 0, olcekli > 0 else { return 1 }\n", "        guard tasarim > 0, olcekli > 0 else { return 0 }\n", "Z2"),
    ("M49 başka rolün stili", UST, "Font.sinirliOlcek(p, RDLYaziRolu.rozet.stil)", "Font.sinirliOlcek(p, .largeTitle)", "Z2"),
    ("M50 SKUstBar boyu okumaz", UST, "    @Environment(\\.dynamicTypeSize) private var dinamikTip\n    // ZIL-ROZET-ORANI:BAS", "    // ZIL-ROZET-ORANI:BAS", "Z2"),
    # V1
    ("M27 RDLYazi yok", RDL, None, None, "V1"),
    ("M28 ORTAK-ORAN bloğu yok", IKI, "    // ORTAK-ORAN:BAS\n", "", "V1"),
]

KONTROLLER = [
    ("K1 okunan ortam yorumla birlikte kalır", "Components/Sefer/SeferView.swift", OKUR,
     OKUR + "    // not: metin boyu\n"),
    ("K2 çağırmayan görünüm okumasa da yeşil", NAV, "/// X412 · alt sekme adlarının ortak oranı",
     "struct X412Duz: View {\n    var body: some View { Text(\"x\").rdlYazi(.satirMetni) }\n}\n\n/// X412 · alt sekme adlarının ortak oranı"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X412_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for p in UYG.rglob("*.swift"):
        q = hedef / "CryptoHighway" / p.relative_to(UYG)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / "CryptoHighway" / dosya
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
    satirlar = []

    def yaz(s: str) -> None:
        print(s, flush=True)
        satirlar.append(s)

    with tempfile.TemporaryDirectory(prefix="x412-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        yaz(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, out = kos(d)
            beklenen_rc = 2 if beklenen == "V1" else 1
            isaret = "⚪ V1" if beklenen == "V1" else f"🔴 {beklenen}"
            basari = rc == beklenen_rc and isaret in out
            yaz(f"  {'✓' if basari else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {beklenen_rc})")
            ok += basari
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, _ = kos(d)
            yaz(f"  {'✓' if rc == 0 else '✕'} {ad} (rc={rc}, beklenen 0)")
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    yaz(f"SONUÇ {ok}/{toplam}")
    (KOK / "tools/numbers/x412_canli_boy_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
