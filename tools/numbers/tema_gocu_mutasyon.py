#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — `tema_gocu_guard` gerçekten ısırıyor mu (X95).

Kaynağın `.swift` + `.colorset` GEÇİCİ kopyasında her mutant bir kuralı bozar;
nöbet `TEMA_GOCU_KOK=<kopya>` ile koşar. "ölmeli" mutant KIRMIZI, "yaşamalı"
mutant (sahte pozitif sınavı) YEŞİL kalmak zorundadır; "olmeli:G5" G5 ile ölür,
"g5yok" `etkinTema` dalındaki asset için G5 susar (G3 mandalı yine sayar). Depoya yazılmaz.
(Nöbet değildir.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/tema_gocu_guard.py"
YON = "CryptoHighway/Extensions&Enums/TemaYonetici.swift"
KAB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
DAY = "CryptoHighway/Components/DayLedger/DayLedgerView.swift"
TABAN = "tools/numbers/tema_kor_taban.tsv"
ZEMIN = "            .background(Color.rdlZemin.ignoresSafeArea())\n"
GOVDE = "    var body: some View {\n"
SET = "CryptoHighway/View/Main/Settings/Settings.swift"
HDR = "CryptoHighway/Components/Common/Header.swift"
BTN = "CryptoHighway/Components/Common/CustomButton.swift"
MENU = "CryptoHighway/Components/MainTab/SideMenuView.swift"
TRM = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
CMK = "CryptoHighway/Components/CryptoMarket/ChartErrorView.swift"
GIR = "CryptoHighway/View/Auth/CreateAccount/StartView.swift"
SIG = "CryptoHighway/Components/Signal/RingChart.swift"
SHT = "CryptoHighway/NewComponents/Sheets/SelectPairSheet.swift"
SLK = "CryptoHighway/Components/Silkroad/InsufficientBalanceSheet.swift"
OAU = "CryptoHighway/Components/AccountInfo/OAuthReauthSheet.swift"
MTV = "CryptoHighway/View/MainTabView.swift"
PRC = "CryptoHighway/ViewModel/MarketVM/PriceStore.swift"
GOVDE2 = "    var body: some View {\n"

# (ad, dosya, eski, yeni, beklenen: "olmeli" | "yasamali")
MUTANTLAR = [
    ("M1 varsayılan .pro'ya döner", YON, "varsayilanTema: SKTema = .varsayilan", "varsayilanTema: SKTema = .pro", "olmeli"),
    ("M2 itilen ekran zemini silinir", KAB, ZEMIN, "", "olmeli"),
    ("M3 itilen ekran zemini saydamlaşır", KAB, ZEMIN, "            .background(Color.rdlZemin.opacity(0.4))\n", "olmeli"),
    ("M4 itilen ekran zemini yoruma alınır", KAB, ZEMIN, "            // .background(Color.rdlZemin.ignoresSafeArea())\n", "olmeli"),
    ("M5 mevcut dosyaya hex literal", DAY, GOVDE, GOVDE + "        let _ = Color(hex: \"112233\")\n", "olmeli"),
    ("M6 mevcut dosyaya asset rengi", DAY, GOVDE, GOVDE + "        let _ = Color.colorTextDark\n", "olmeli"),
    ("M7 mevcut dosyaya .black zemin", DAY, GOVDE, GOVDE + "        let _ = Color.black\n", "olmeli"),
    ("M8 mevcut dosyaya kör zemin kökü", DAY, GOVDE, GOVDE + "        let _ = StarfieldBackdrop.self\n", "olmeli"),
    ("M9 yorumdaki hex sayılmaz", DAY, GOVDE, GOVDE + "        // Color(hex: \"112233\")\n", "yasamali"),
    ("M10 font ağırlığı .black sayılmaz", DAY, GOVDE, GOVDE + "        let _ = Font.system(size: 9, weight: .black)\n", "yasamali"),
    ("M11 rdl rolü sayılmaz", DAY, GOVDE, GOVDE + "        let _ = Color.rdlZemin\n", "yasamali"),
    ("M14 T1: View/Main'e colorError geri döner", SET, "Color.rdlVurgu", "Color.colorError", "olmeli:G5"),
    ("M15 T1: View/Main'e kısa .brand geri döner", SET, "Color.rdlVurgu", ".brand", "olmeli:G5"),
    ("M16 T1: etkinTema dalındaki asset serbest", SET, GOVDE2, GOVDE2 + "        let _ = TemaYonetici.ortak.etkinTema == .pro ? Color.colorError : Color.rdlZararCH\n", "g5yok"),
    ("M17 T4: başlık çizgisi colorBorder'a döner", HDR, "Color.rdlCizgiCH", ".colorBorder", "olmeli:G5"),
    ("M18 T4: ortak bileşene colorTextDark döner", BTN, "Color.rdlMetin", "Color.colorTextDark", "olmeli:G5"),
    ("M19 T4: Classic çekmecesi istisna", MENU, GOVDE, GOVDE + "        let _ = Color.colorTextDark\n", "g5yok"),
    ("M20 T2: Terminal bileşenine colorPrimary1 döner", TRM, "Color.rdlKazancCH", ".colorPrimary1", "olmeli:G5"),
    ("M21 T2: CryptoMarket'e colorTextDark döner", CMK, "Color.rdlMetin", "Color.colorTextDark", "olmeli:G5"),
    ("M22 T3: giriş CTA zemini .brand'e döner", GIR, "bgColor: Color.rdlVurgu", "bgColor: .brand", "olmeli:G5"),
    ("M23 T3: Signal halkasına colorError döner", SIG, "Color.rdlZararCH", ".colorError", "olmeli:G5"),
    ("M24 T3: Sheets'e colorTextMutedDark döner", SHT, "Color.rdlSolukAcik", "Color.colorTextMutedDark", "olmeli:G5"),
    ("M25 T5: Silkroad'a colorError döner", SLK, "Color.rdlZararCH", ".colorError", "olmeli:G5"),
    ("M26 T5: ViewModel'e colorPrimary1 döner (G5 bütün kaynak)", PRC, "Color.rdlKazancCH", ".colorPrimary1", "olmeli:G5"),
    ("M27 T5: satır istisnası yalnız o satırı kapsar", OAU, "Color.rdlZararCH", ".colorError", "olmeli:G5"),
    ("M28 T5: OAuth Google zemini istisna", OAU, GOVDE2, GOVDE2 + "        let _ = Text(\"\").background(.colorTextDark)\n", "g5yok"),
    ("M29 T5: Classic sekme kabuğu istisna", MTV, GOVDE2, GOVDE2 + "        let _ = Color.colorTextDark\n", "g5yok"),
]
YENI_DOSYA = "CryptoHighway/SK/X95Yeni.swift"


def kos(kopya: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], env=dict(os.environ, TEMA_GOCU_KOK=str(kopya)),
                       capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="tema-gocu-") as td:
        kopya = Path(td)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=lambda d, ns: [n for n in ns if not (n.endswith(".swift") or n.endswith(".colorset")
                                                                   or n.endswith(".xcassets") or (Path(d) / n).is_dir())])
        (kopya / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / TABAN, kopya / TABAN)
        rc, cikti = kos(kopya)
        if rc != 0:
            print(f"🔴 KONTROL kırmızı, sınav geçersiz: {cikti[-300:]}")
            return 1
        print(f"✅ KONTROL yeşil: {cikti.splitlines()[-1][:110]}")
        kacan = 0
        sinavlar = list(MUTANTLAR) + [("M12 tabanda olmayan yeni dosyada sabit renk", None, None, None, "olmeli"),
                                      ("M13 taban dosyası yok", None, None, None, "olmeli")]
        for ad, dosya, eski, yeni, beklenen in sinavlar:
            geri = []
            if ad.startswith("M12"):
                y = kopya / YENI_DOSYA
                y.write_text("import SwiftUI\nlet x95 = Color.brandGold\n", encoding="utf-8")
                geri.append(lambda y=y: y.unlink())
            elif ad.startswith("M13"):
                t = kopya / TABAN
                icerik = t.read_text(encoding="utf-8")
                t.unlink()
                geri.append(lambda t=t, i=icerik: t.write_text(i, encoding="utf-8"))
            else:
                h = kopya / dosya
                asil = h.read_text(encoding="utf-8")
                if eski not in asil:
                    print(f"🔴 {ad}: çapa yok, mutant uygulanmadı")
                    kacan += 1
                    continue
                h.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                geri.append(lambda h=h, a=asil: h.write_text(a, encoding="utf-8"))
            rc, cikti = kos(kopya)
            for g in geri:
                g()
            ilk = cikti.splitlines()[0][:100] if cikti else ""
            if "Traceback" in cikti:
                print(f"🔴 ÇÖKTÜ {ad}: {cikti[-200:]}")
                kacan += 1
            elif beklenen == "g5yok":
                ok = " G5 " not in cikti
                print(f"{'✅' if ok else '🔴 YANLIŞ'} G5 susar {ad}: {ilk}")
                kacan += 0 if ok else 1
            elif beklenen == "olmeli:G5":
                ok = rc != 0 and " G5 " in cikti
                print(f"{'✅ öldü (G5)' if ok else '🔴 YANLIŞ'} {ad}: {ilk}")
                kacan += 0 if ok else 1
            elif (beklenen == "olmeli") == (rc != 0):
                print(f"✅ {'öldü' if rc else 'yaşadı'} {ad}: {ilk}")
            else:
                print(f"🔴 YANLIŞ {ad}: beklenen {beklenen}, rc={rc} · {ilk}")
                kacan += 1
        rc, _ = kos(kopya)
        if rc != 0:
            print("🔴 son kontrol kırmızı: kopya geri dönmedi")
            return 1
    n = len(MUTANTLAR) + 2
    print(f"{'🔴' if kacan else '✅'} {n - kacan}/{n} sınav doğru")
    return 1 if kacan else 0


raise SystemExit(main())
