#!/usr/bin/env python3
"""X265 YAPIŞKAN KARTLI İTİLEN SAYFADA ÇUBUK İÇERİKTE — mutasyon koşusu (2026-11-15) · tools/numbers/x265_yapiskan_cubuk_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X265_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x265_yapiskan_cubuk_guard.py"
KAB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
KRT = "CryptoHighway/Components/LFAGame/LFAPairSelectCard.swift"
STR = "CryptoHighway/View/Main/Streak/StreakHubView.swift"
TUT = "CryptoHighway/View/Main/Tutorials/TutorialHubView.swift"
LID = "CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift"
OYN = "CryptoHighway/View/Main/Game/LFAPlayView.swift"
RAY = "CryptoHighway/SK/Ekranlar/SKRayKoku.swift"
KOKK = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
RAYS = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"

MUTANTLAR = [
    # C1
    ("M1 tablo Streak'i unutur", KAB, "case .streakHub, .lfaCoreSettings, .lfaLaser, .tutorials: return true",
     "case .lfaCoreSettings, .lfaLaser, .tutorials: return true", "C1"),
    ("M2 LeaderBoard her bağlamda", KAB, "case .leaderBoard(let context): return context == .lfa",
     "case .leaderBoard: return true", "C1"),
    ("M3 tablo her ekranı sayar", KAB, "        default: return false\n        }\n    }\n\n    /// KARAR 161 (g)",
     "        default: return true\n        }\n    }\n\n    /// KARAR 161 (g)", "C1"),
    # C1 · X400 (27. denetim şart 1 a): Piyasa tabloda; üye kümesi tam
    ("M3b tablo Piyasa'yı düşürür", KAB, "        case .market: return true\n", "", "C1"),
    ("M3c tabloya fazladan ekran girer", KAB, "        case .market: return true\n",
     "        case .market: return true\n        case .wallet: return true\n", "C1"),
    # C2
    ("M4 kabuk ortama yazmaz", KAB, "            .environment(\\.skCubukIcerikte, cubukIcerikte)\n            // Kökün seçili çipi yığına sızmasın",
     "            // Kökün seçili çipi yığına sızmasın", "C2"),
    ("M5 içerikte modda iki çubuk", KAB, "                if !cubukIcerikte { SKItilenUstCam(dunya: dunya, kayma: kayma, etkinCip: etkinCip) }",
     "                SKItilenUstCam(dunya: dunya, kayma: kayma, etkinCip: etkinCip)", "C2"),
    ("M6 saat şeridi bindirilmez", KAB, "            .overlay(alignment: .top) {\n                if cubukIcerikte { SKSaatSeridi() }\n            }\n", "", "C2"),
    ("M7 rota tabloyu geçirmez", KAB, ".modifier(SKItilenKabuk(dunya: dunya, cubukIcerikte: ekran.skCubukIcerikte,",
     ".modifier(SKItilenKabuk(dunya: dunya,", "C2"),
    # C3
    ("M8 Streak kartı yine kabın üstünde", STR, "                ScrollViewReader { proxy in",
     "                LFAModeStickyHeader(currentMode: .hub)\n\n                ScrollViewReader { proxy in", "C3"),
    ("M9 Tutorials sarmalayıcısız", TUT, "LFAYapiskanIcerik(mod: .information) {", "Group {", "C3"),
    ("M10 LeaderBoard çubuksuz", LID, "                        SKCamCubuk(dunya: skSeciliDunya, etkinCip: nil)\n", "", "C3"),
    # C4
    ("M11 kart sabitlenmez", KRT, "LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])", "LazyVStack(spacing: 0)", "C4"),
    ("M12 çubuk kartın altında", KRT,
     "            if cubukIcerikte {\n                // Dünya kökünde rayın seçili çipi; itilen ekranda `nil` (çipsiz ray,\n                // `SKItilenUstCam` ile aynı) — `skEtkinCip`i kabuk yazar.\n                SKCamCubuk(dunya: dunya, etkinCip: etkinCip)\n            }\n            Section {",
     "            Section {\n                if cubukIcerikte {\n                    SKCamCubuk(dunya: dunya, etkinCip: etkinCip)\n                }", "C4"),
    ("M13 içerikte modda çubuk yok", KRT, "                SKCamCubuk(dunya: dunya, etkinCip: etkinCip)\n", "", "C4"),
    ("M13b çubuk çipsiz (kökte seçili çip kaybolur)", KRT, "SKCamCubuk(dunya: dunya, etkinCip: etkinCip)",
     "SKCamCubuk(dunya: dunya, etkinCip: nil)", "C4"),
    # C6
    ("M17 kök çipi saymaz", KOKK, "\n                              || SKRayKoku.cubukIcerikte(dunya: dunya, pilDegeri: pilDegeri,\n                                                         cip: durum.rayCipi[dunya]))",
     ")", "C6"),
    ("M18 çip tablosu koşulsuz true", RAY, "        return ekran.skCubukIcerikte\n", "        return true\n", "C6"),
    ("M19 kök çipi ortama yazmaz", KAB, "            .environment(\\.skEtkinCip, etkinCip)\n            .modifier(SKKaydirmaOkuyucu(dunya: dunya))\n", "            .modifier(SKKaydirmaOkuyucu(dunya: dunya))\n", "C6"),
    # KARAR 161 g · X289: itilen kabuk kendi çipini yazar (çekmecede nil)
    ("M20 itilen ekrana kökün çipi sızar", KAB, "            .environment(\\.skEtkinCip, etkinCip)\n            // EKRAN ZEMİNİ", "            .environment(\\.skEtkinCip, nil)\n            // EKRAN ZEMİNİ", "C6"),
    ("M20b rota itilen çipi geçirmez", KAB, ",\n                                        etkinCip: ekran.skItilenCipi))", "))", "C6"),
    # C7
    ("M21 ray seçili çipe kaymaz", RAYS, "            if let etkinCip { ray.scrollTo(etkinCip, anchor: nil) }\n", "", "C7"),
    ("M22 çip kimliksiz", RAYS, "                        cipDugmesi(cip)\n                            .id(cip.id)\n", "                        cipDugmesi(cip)\n", "C7"),  # X321 Y4: çipler pil bloğundan ayrı yığında (girinti +4)
    ("M23 çip ortaya kayar (kök ilk çipte oynar)", RAYS, "ray.scrollTo(etkinCip, anchor: nil)", "ray.scrollTo(etkinCip, anchor: .center)", "C7"),
    # C5
    ("M14 başka sayfada çıplak kart", OYN, "LFAModeStickyHeader(currentMode: .core, chrome: .lintel)",
     "LFAModeStickyHeader(currentMode: .core)", "C5"),
    # V1
    ("M15 genelleme yok", KRT, "struct LFAYapiskanIcerik<Icerik: View>: View {", "struct LFAYapiskanIcerikEski<Icerik: View>: View {", "V1"),
    ("M16b çip işlevi yok", RAY, "static func cubukIcerikte(dunya: SKDunya, pilDegeri: String, cip: String?) -> Bool {",
     "static func cubukIcerikteEski(dunya: SKDunya, pilDegeri: String, cip: String?) -> Bool {", "V1"),
    ("M16 tablo yok", KAB, "    var skCubukIcerikte: Bool {\n        switch self {", "    var skCubukIcerikteEski: Bool {\n        switch self {", "V1"),
]

KONTROLLER = [
    ("K1 yorumda çıplak kart", STR, "                ScrollViewReader { proxy in",
     "                // eski: LFAModeStickyHeader(currentMode: .hub)\n                ScrollViewReader { proxy in"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X265_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x265-mut-") as t:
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
    print(f"X265 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
