"""
`x459_tost_baslik_guard` mutasyon sınavı (#459).

Kaynağı GEÇİCİ bir kopyaya alır (yalnız `.swift` + `Localization` + defter; çalışma ağacına yazmaz), her
mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol
mutantları (yorum içi literal · `#Preview` içi literal) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
DEF = "tools/i18n/x459_onaysiz_tr.txt"
LS = "CryptoHighway/Model/LFAStore.swift"
SV = "CryptoHighway/ViewModel/SignalViewModel.swift"
VT = "CryptoHighway/Components/Animations/SKX459PopVitrini.swift"
AC = "CryptoHighway/Coordinators/AppCoordinator.swift"
VT_IF = "        if SKX459PopVitrini.acik {\n"

MUTASYONLAR = [
    ("M1 ONE reddi başlığı sabit İngilizceye döner", LS,
     '"title": AppLocale.t("lfa.action.rejected.title"),', '"title": "Action Rejected",'),
    ("M2 Equip başlığı sabit literal", "CryptoHighway/ViewModel/LFAViewModel.swift",
     '"title": AppLocale.t("lfa.equip.failed"), "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": RenkHex.hataMercan]\n                    )\n                }\n            } receiveValue: { [weak self] _ in\n                // Tier\'a',
     None),
    ("M3 Quantum Reforge başlığı sabit literal", "CryptoHighway/ViewModel/RefinementViewModel.swift",
     '"title": AppLocale.t("errors.refinement.unavailableTitle"),', '"title": "Quantum Reforge Unavailable",'),
    ("M4 Showcase başlığı sabit literal", "CryptoHighway/ViewModel/ShowcaseViewModel.swift",
     '"title": AppLocale.t("showcase.save.failTitle")', '"title": "Showcase Failed"'),
    ("M5 Signal başlığı ada literal atanır (T2)", SV,
     'title = AppLocale.t("signal.execute.following.title")', 'title = "Following"'),
    ("M6 Signal gövdesi sunucunun TR message'ına döner", SV,
     'message = AppLocale.t("signal.execute.soldAll.body")', 'message = result.message ?? AppLocale.t("signal.execute.soldAll.body")'),
    ("M7 sunucu bildirimi yedek başlığı «Notification»", "CryptoHighway/Service/RealTime/RealTimeService.swift",
     'payload["title"] as? String ?? AppLocale.t("notif.fallback.title")', 'payload["title"] as? String ?? "Notification"'),
    ("M8 parametreli tost çağrısı literal başlık (T2 çağıran)", "CryptoHighway/ViewModel/HighwayPassViewModel.swift",
     '                        title: AppLocale.t("pass.none.title"),\n                        message: AppLocale.t("pass.none.one")',
     '                        title: "Nothing to claim",\n                        message: AppLocale.t("pass.none.one")'),
    ("M9 tost gövdesi sabit literal (T3)", "CryptoHighway/SK/Kabuk/SKRaySatiri.swift",
     '"message": SKKabukMetin.t("kabuk.kapi.ipucu"),', '"message": "Opens later",'),
    ("M10 TR bayt sessizce değişir", TR,
     '"lfa.action.rejected.title" = "Hamle reddedildi";', '"lfa.action.rejected.title" = "Action Rejected";'),
    ("M11 EN anahtar silinir", EN,
     '"lfa.action.rejected.title" = "Action Rejected";\n', ''),
    ("M12 defter satırı düşer", DEF,
     "\tlfa.equip.failed\t", "\tlfa.equip.failedX\t"),
    ("M14 Signal kutlama pop'u sabit İngilizceye döner (T6 demet)", SV,
     'celebration = (AppLocale.t("signal.pop.applied.hero"), AppLocale.t("signal.pop.applied.sub"))',
     'celebration = ("STREAK EXECUTED", "POSITIONS OPENED")'),
    ("M15 başka pop yükü literal hero alır (T6)", "CryptoHighway/View/Main/Profile/ProfileSubViews/ShowcaseManagement.swift",
     'heroText: AppLocale.t("showcase.set.hero")', 'heroText: "SHOWCASE SET"'),
    ("M16 pop istisnası bayatlar (FOUNDER anahtara geçer, liste kalır)", "CryptoHighway/View/MainTabView.swift",
     '                heroText: "FOUNDER",\n                subtitle: AppLocale.t("founder.hero.subtitle"),\n                header:',
     '                heroText: AppLocale.t("founder.hero.header"),\n                subtitle: AppLocale.t("founder.hero.subtitle"),\n                header:'),
    ("M17 TR pop baytı sessizce değişir", TR,
     '"signal.pop.applied.hero" = "STREAK UYGULANDI";', '"signal.pop.applied.hero" = "STREAK EXECUTED";'),
    ("M13 MantraVault istisnası bayatlar (başlık değişir, istisna listede kalır)", "CryptoHighway/Utils/MantraVault.swift",
     '"title": "Mantra earned",', '"title": AppLocale.t("lfa.action.rejected.title"),'),
    # T7 — #459 pop vitrini (Debug ölçüm kökü)
    ("M18 vitrin dosyası DEBUG dışında", VT, "#if DEBUG\nimport SwiftUI", "import SwiftUI"),
    ("M19 vitrin dosyasında #else (yarısı Release)", VT, "    @StateObject private var lfa = LFAStore()",
     "    #else\n    @StateObject private var lfa = LFAStore()"),
    ("M20 vitrin dosyasının sonu DEBUG dışında", VT, "    }\n}\n#endif\n", "    }\n}\n#endif\nstruct SKX459Sizinti {}\n"),
    ("M21 kök DEBUG bloğunun dışına taşınır", AC, VT_IF, "        #endif\n        #if DEBUG\n        #endif\n" + VT_IF),
    ("M22 kök silinir", AC, VT_IF, "        if false {\n"),
    ("M23 başka dosya vitrini çağırır", "CryptoHighway/SK/Train/SKP16Vitrini.swift", "struct SKP16Vitrini: View {",
     "struct SKP16Vitrini: View {\n    let x459 = SKX459PopVitrini()"),
    ("M24 vitrin host yolunu atlar (elle RealizePopView)", VT, "            .overlay(alignment: .center) { RealizePopHost() }",
     "            .overlay(alignment: .center) { RealizePopView(spec: RealizeSpec.fromPayload(Self.yuk(Self.hal))) }"),
    ("M25 vitrin bildirimi göndermez", VT, "NotificationCenter.default.post(name: .realizePop, object: Self.yuk(Self.hal))",
     "_ = Self.yuk(Self.hal)"),
    ("M26 vitrin büyüklüğü Signal'den ayrışır", VT, "            magnitude: .medium,\n            tone: .gain,\n            sound: .silent,\n            duration: Self.ekrandaKalma",
     "            magnitude: .strong,\n            tone: .gain,\n            sound: .silent,\n            duration: Self.ekrandaKalma"),
    ("M27 vitrin taşındı anahtarı Signal'den ayrışır", VT, 'hal == "tasindi" ? "rotated" : "applied"', 'hal == "tasindi" ? "scaled" : "applied"'),
    ("M28 Signal ROTATED dalı başka anahtara geçer (vitrin bayatlar)", SV,
     'case "ROTATED_TO_NEW_SIGNAL":       celebration = (AppLocale.t("signal.pop.rotated.hero"), AppLocale.t("signal.pop.rotated.sub"))',
     'case "ROTATED_TO_NEW_SIGNAL":       celebration = (AppLocale.t("signal.pop.reopened.hero"), AppLocale.t("signal.pop.rotated.sub"))'),
    ("M29 Signal pop yükü büyür (vitrin bayatlar)", SV,
     "                    magnitude: .medium,\n                    tone: .gain,\n                    sound: .silent\n",
     "                    magnitude: .massive,\n                    tone: .gain,\n                    sound: .silent\n"),
    ("M30 vitrin süresi kısalır (kare yakalanamaz)", VT, "static let ekrandaKalma: TimeInterval = 3600", "static let ekrandaKalma: TimeInterval = 1"),
    ("M31 vitrin süresi elden düşer (varsayılan 1,4 sn)", VT, "            sound: .silent,\n            duration: Self.ekrandaKalma\n", "            sound: .silent\n"),
]
KONTROLLER = [
    ("K1 yalnız yorumda literal başlık", LS,
     '"title": AppLocale.t("lfa.action.rejected.title"),', '// "title": "Action Rejected",\n                        "title": AppLocale.t("lfa.action.rejected.title"),'),
    ("K3 vitrinde yalnız yorum", VT, "#if DEBUG\nimport SwiftUI", "#if DEBUG\n// kontrol\nimport SwiftUI"),
    ("K2 #Preview içinde literal başlık", "CryptoHighway/NewComponents/Common/ToastMessageView.swift",
     'title: AppLocale.t("lfa.action.rejected.title"),', 'title: "Action Rejected",'),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/i18n/x459_tost_baslik_guard.py")],
                          env={**os.environ, "SK_X459_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300).returncode


def uygula(kok: Path, rel: str, eski: str, yeni):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    if yeni is None:  # M2: ilk Equip çağrısının başlığını literale çevir
        yeni = eski.replace('AppLocale.t("lfa.equip.failed")', '"Equip Failed"', 1)
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=lambda d, ad: [a for a in ad if not (a.endswith((".swift", ".strings"))
                                                                    or (Path(d) / a).is_dir())])
        (gecici / "tools/i18n").mkdir(parents=True)
        for f in ("x459_tost_baslik_guard.py", "x459_onaysiz_tr.txt"):
            shutil.copy2(KOK / "tools/i18n" / f, gecici / "tools/i18n" / f)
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
        for ad, rel, eski, yeni in KONTROLLER:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI")
                continue
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (yanlış alarm)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + {len(KONTROLLER)} kontrol yeşil: "
              f"her mutasyon x459_tost_baslik_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/i18n/x459_tost_baslik_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
