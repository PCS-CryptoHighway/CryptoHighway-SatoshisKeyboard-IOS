#!/usr/bin/env python3
"""X403 METİN BOYU — mutasyon koşusu (2026-11-17) · tools/numbers/x403_metin_boyu_guard.py

İlgili dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X403_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya
YAZILMAZ. Karne: `x403_metin_boyu_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x403_metin_boyu_guard.py"
NOBET_ADI = "x403_metin_boyu"
UYG = KOK / "CryptoHighway"
IKI = "SK/Bilgi/SKIkiKatman.swift"
FONT = "Extensions&Enums/Font.swift"
NP = "NewComponents/Terminal/TerminalNumpad.swift"
SD = "SceneDelegate.swift"
AC = "Coordinators/AppCoordinator.swift"
LG = "NewComponents/Pulse/LivingGlassLayer.swift"
SP = "SK/Sunum/SKSunumPenceresi.swift"
SINIR = "SKMetinSozlesmesi.enBuyukMetinBoyu"

MUTANTLAR = [
    # S1
    ("M1 sınır xxxL", IKI, "= .accessibilityMedium", "= .extraExtraExtraLarge", "S1"),
    ("M2 sınır AX3", IKI, "= .accessibilityMedium", "= .accessibilityExtraLarge", "S1"),
    ("M3 ikinci sabit", NP, "    // Data\n", "    static let enBuyukMetinBoyu = 1\n    // Data\n", "S1"),
    # S2
    ("M4 ana pencere sınırsız", SD, "        SKMetinSozlesmesi.pencereSiniri(window)", "", "S2"),
    ("M5 uyanış perdesi sınırsız", AC, "        SKMetinSozlesmesi.pencereSiniri(perde)", "", "S2"),
    ("M6 cam perdesi sınırsız", LG, "        SKMetinSozlesmesi.pencereSiniri(perde)", "", "S2"),
    ("M7 sunum paneli sınırsız", SP, "        SKMetinSozlesmesi.pencereSiniri(w)", "", "S2"),
    ("M8 literal sınır", SD, "        SKMetinSozlesmesi.pencereSiniri(window)",
     "        SKMetinSozlesmesi.pencereSiniri(window); window.maximumContentSizeCategory = .accessibilityLarge", "S2"),
    ("M9 sınır başka pencereye", SP, "        SKMetinSozlesmesi.pencereSiniri(w)",
     "        let w2 = UIWindow(windowScene: sahne)\n        SKMetinSozlesmesi.pencereSiniri(w2)", "S2"),
    ("M10 yeni pencere sitesi", SD, "        self.window = window\n",
     "        self.window = window\n        let ek = UIWindow(windowScene: windowScene)\n"
     "        SKMetinSozlesmesi.pencereSiniri(ek)\n", "S2"),
    ("M10b trait yazılmaz", IKI, "        sinirliTraitYaz(pencere)\n    }\n\n    private static func", "    }\n\n    private static func", "S2"),
    ("M10c trait oyuncu boyunu kısmaz", IKI, "traitOverrides.preferredContentSizeCategory = min(UIApplication.shared.preferredContentSizeCategory, enBuyukMetinBoyu)",
     "traitOverrides.preferredContentSizeCategory = UIApplication.shared.preferredContentSizeCategory", "S2"),
    ("M10d gözcü yok", IKI, "        _ = boyGozcusu\n", "", "S2"),
    ("M10e trait sözleşme dışında", SD, "        SKMetinSozlesmesi.pencereSiniri(window)",
     "        SKMetinSozlesmesi.pencereSiniri(window); window.traitOverrides.preferredContentSizeCategory = .large", "S2"),
    # S4 · SwiftUI kökleri
    ("M36 splash kökü sınırsız", AC, "UIHostingController(rootView: splash.skMetinBoyuSiniri())", "UIHostingController(rootView: splash)", "S4"),
    ("M37 ortakOrtam sınırsız", AC, "            .id(dil)\n            .skMetinBoyuSiniri()   // Onay 294 · 1.a: SwiftUI kökünde AX1 sınırı\n",
     "            .id(dil)\n", "S4"),
    ("M38 sunum paneli sınırsız", SP, "SKSunumKapisi.ortak.vurusaAtla?(v) }).skMetinBoyuSiniri())", "SKSunumKapisi.ortak.vurusaAtla?(v) }))", "S4"),
    ("M39 SwiftUI sınırı literal", IKI, "dynamicTypeSize(...SKMetinSozlesmesi.enBuyukDinamikTip)", "dynamicTypeSize(...DynamicTypeSize.accessibility3)", "S4"),
    ("M40 SwiftUI sınırı başka sabitten", IKI, "DynamicTypeSize(enBuyukMetinBoyu) ?? .accessibility1", "DynamicTypeSize.xxxLarge", "S4"),
    ("M41 yeni sınırsız üretim kökü", LG, "        let perde = UIWindow(windowScene: sahne)\n",
     "        _ = UIHostingController(rootView: Text(\"x\"))\n        let perde = UIWindow(windowScene: sahne)\n", "S4"),
    ("M42 uyanış perdesi kökü sınırsız", LG, "            pencere = nil\n        }).skMetinBoyuSiniri())", "            pencere = nil\n        }))", "S4"),
    # S3
    ("M11 mono sınırsız", FONT, "        let olcek = sinirliOlcek(size, style)\n        return .system(size: olcek, weight: weight, design: .monospaced)",
     "        let olcek = UIFontMetrics(forTextStyle: uiStili(style)).scaledValue(for: size)\n        return .system(size: olcek, weight: weight, design: .monospaced)", "S3"),
    ("M12 sınır min değil max", FONT, "min(UIApplication.shared.preferredContentSizeCategory, ",
     "max(UIApplication.shared.preferredContentSizeCategory, ", "S3"),
    ("M13 sınırlı kategori kullanılmaz", FONT,
     "compatibleWith: UITraitCollection(preferredContentSizeCategory: kategori)",
     "compatibleWith: UITraitCollection(preferredContentSizeCategory: UIApplication.shared.preferredContentSizeCategory)", "S3"),
    # N1
    ("M14 LazyVGrid geri döner", NP,
     "        Grid(horizontalSpacing: normalizeWidth(8), verticalSpacing: normalizeHeight(8)) {",
     "        LazyVGrid(columns: [GridItem(.flexible())], spacing: normalizeHeight(8)) {", "N1"),
    ("M15 aralık değişir", NP, "verticalSpacing: normalizeHeight(8))", "verticalSpacing: normalizeHeight(4))", "N1"),
    ("M16 eşit sütun düşer", NP, ".frame(maxWidth: .infinity, minHeight: 44)", ".frame(minHeight: 44)", "N1"),
    ("M17b Grid dikeyde esner", NP, "        .fixedSize(horizontal: false, vertical: true)\n", "", "N1"),
    ("M17c Grid yatayda da sabit", NP, ".fixedSize(horizontal: false, vertical: true)", ".fixedSize()", "N1"),
    ("M17 44 pt taban düşer", NP, ".frame(maxWidth: .infinity, minHeight: 44)", ".frame(maxWidth: .infinity, minHeight: 36)", "N1"),
    # N2
    ("M18 etiket başına minimumScaleFactor", NP, "                            tusYazisi(str, oran: eylemOrani)\n                                .lineLimit(1)\n",
     "                            tusYazisi(str, oran: eylemOrani)\n                                .lineLimit(1)\n                                .minimumScaleFactor(0.5)\n", "N2"),
    ("M19 etiket oranı almaz", NP, "tusYazisi(str, oran: eylemOrani)", "tusYazisi(str, oran: 1)", "N2"),
    ("M20 aralık oranla küçülmez", NP, ".tracking(isActionBtn(str) ? 1.2 * oran : 0)", ".tracking(isActionBtn(str) ? 1.2 : 0)", "N2"),
    ("M21 tek satır düşer", NP, "                            tusYazisi(str, oran: eylemOrani)\n                                .lineLimit(1)\n",
     "                            tusYazisi(str, oran: eylemOrani)\n", "N2"),
    ("M22 doğal en ölçekli kopyadan", NP, "                                    tusYazisi(str, oran: 1)\n", "                                    tusYazisi(str, oran: eylemOrani)\n", "N2"),
    ("M23 doğal en kısıtlı kopyadan", NP, "                                        .fixedSize()\n                                        .hidden()",
     "                                        .hidden()", "N2"),
    ("M24 en geniş değil son etiket", NP, "value = max(value, nextValue())", "value = nextValue()", "N2"),
    ("M25 yuva ölçülmez", NP, "isActionBtn(str) { eylemYuva = en }", "isActionBtn(str) { _ = en }", "N2"),
    ("M26 rakam da küçülür", NP, "                            tusYazisi(str, oran: 1)\n\n", "                            tusYazisi(str, oran: eylemOrani)\n\n", "N2"),
    ("M27 basamak sabit yazılır", NP, "return SKMetinSozlesmesi.seritBasamaklari.first",
     "return [1, 0.92, 0.84, SKMetinSozlesmesi.asgariOlcek].first", "N2"),
    ("M28 taban 0,6", NP, "?? SKMetinSozlesmesi.asgariOlcek\n", "?? 0.6\n", "N2"),
    ("M29 eylem puntosu değişir", NP, "normalize(isActionBtn(str) ? 13 : 32) * oran", "normalize(isActionBtn(str) ? 11 : 32) * oran", "N2"),
    # N3
    ("M30 sınırda sığan atlanır", NP, "{ dogal * $0 <= yuva }", "{ dogal * $0 < yuva }", "N3"),
    ("M31 ölçü yokken taban", NP, "guard dogal > 0, yuva > 0 else { return 1 }",
     "guard dogal > 0, yuva > 0 else { return SKMetinSozlesmesi.asgariOlcek }", "N3"),
    ("M32 en küçük sığan seçilir", NP, "seritBasamaklari.first { dogal * $0 <= yuva }",
     "seritBasamaklari.last { dogal * $0 <= yuva }", "N3"),
    # I1 · J1
    ("M43 Lv çok satır", "Components/Signal/SignalStreakBar.swift", ".rdlYazi(.satirMetni).bold().skTekSatir()", ".rdlYazi(.satirMetni).bold()", "I1"),
    ("M44 seviye adı çok satır", "Components/Signal/SignalStreakBar.swift", ".rdlYazi(.etiket).skTekSatir()", ".rdlYazi(.etiket)", "I1"),
    ("M45 eski yorum geri", FONT, "    /// `inter()` de büyür:", "    /// `inter()` sabit puntodur; büyür:", "J1"),
    ("M46 düzeltme notu silinir", "tools/numbers/dinamik_tip_guard.py", "⚠ DÜZELTME (Onay 294 · 1.j", "⚠ (", "J1"),
    # #516: taban mandalı düştükçe (1976 → … → bbadec946 1813 → 3c2b9f7d8 1812) sabit sayı çapası bayatlıyordu;
    # çapa artık «ilk satırdaki sayı, hangisi olursa» (RE:) — mutant aynı: taban 1980'i aşar → J1.
    ("M47 taban değişir", "tools/numbers/dinamik_tip_taban.txt", "RE:\\A\\d+\\n(?=# dinamik_tip_guard tabanı)", "1981\n", "J1"),
    # V1
    ("M33 Font.swift yok", FONT, None, None, "V1"),
    ("M34 ölçek bloğu işaretsiz", NP, "    // NUMPAD-EYLEM-OLCEK:SON\n", "", "V1"),
    ("M35 sınır bloğu işaretsiz", IKI, "// METIN-BOYU-SINIRI:SON", "", "V1"),
]

KONTROLLER = [
    ("K1 yorumda LazyVGrid", NP, "    // NUMPAD-GRID:SON\n", "    // eski: LazyVGrid(columns: columns) · GridItem(.flexible())\n    // NUMPAD-GRID:SON\n"),
    ("K2 FPS penceresi sınırsız kalır", "Components/Settings/FPSCounterHUD.swift", "PLACEHOLDER", "PLACEHOLDER"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X403_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    # S1 / S2 bütün uygulama ağacını tarar → yalnız .swift kaynaklar kopyalanır.
    for p in UYG.rglob("*.swift"):
        q = hedef / "CryptoHighway" / p.relative_to(UYG)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)
    for ad in ("dinamik_tip_guard.py", "dinamik_tip_taban.txt"):
        q = hedef / "tools/numbers" / ad
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / "tools/numbers" / ad, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = (kok / dosya) if dosya.startswith("tools/") else (kok / "CryptoHighway" / dosya)
    if eski is None:
        p.unlink()
        return True
    if eski == "PLACEHOLDER":
        return p.exists()
    s = p.read_text(encoding="utf-8")
    if eski.startswith("RE:"):  # #516: değişen sayıya bağlanmayan çapa (tek eşleşme şart)
        if len(re.findall(eski[3:], s)) != 1:
            return False
        p.write_text(re.sub(eski[3:], lambda _: yeni, s, count=1), encoding="utf-8")
        return True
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

    with tempfile.TemporaryDirectory(prefix="x403-mut-") as t:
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
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            yaz(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, _ = kos(d)
            yaz(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})")
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    yaz(f"{NOBET_ADI} mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x403_metin_boyu_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
