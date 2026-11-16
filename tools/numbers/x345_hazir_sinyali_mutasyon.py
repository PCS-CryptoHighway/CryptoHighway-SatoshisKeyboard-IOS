#!/usr/bin/env python3
"""X345 HAZIR SİNYALİ — mutasyon koşusu (2026-11-16) · tools/numbers/x345_hazir_sinyali_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X345_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x345_hazir_sinyali_guard.py"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
BASLIK = "CryptoHighway/Components/Common/PageTitleModifier.swift"
SKKABUK = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
YENI = "CryptoHighway/SK/Kabuk/X345Mutant.swift"

SINYAL = "        .onAppear { [weak self] in self?.hedefGorundu() }\n"
TABLO_SONU = "            case .skTrainIlerleme: SKTrainIlerleme()\n            }\n        }\n"
HG = """    func hedefGorundu() {
        guard curtainArmedSession != nil else { return }
        curtainArmedSession = nil
        guard isLoadingDestination else { return }
        loadingDismissTask?.cancel()
        isLoadingDestination = false
    }
"""

ATLAYAN_BAGLAMA = '''import SwiftUI
extension View {
    func x345MutantHedefler(router: MainFlowRouter) -> some View {
        navigationDestination(for: MainFlowRouter.Screen.self) { ekran in
            Text("\\(String(describing: ekran))")
        }
    }
}
'''
DIS_KURAN = '''import SwiftUI
struct X345Mutant: View {
    @EnvironmentObject private var router: MainFlowRouter
    var body: some View { Button("x") { router.triggerNavLoading() } }
}
'''
YENI_CAGIRAN = '''import SwiftUI
struct X345Mutant: View {
    @EnvironmentObject private var router: MainFlowRouter
    var body: some View { router.destinationView(for: .settings) }
}
'''
PERDE_ISTEYEN = '''import SwiftUI
struct X345Mutant: View {
    @EnvironmentObject private var router: MainFlowRouter
    var body: some View { Color.clear.onAppear { router.extendLoading() } }
}
'''

# (ad, dosya | None = yeni dosya, eski, yeni, beklenen yasa | None = kontrol)
MUTANTLAR = [
    ("M1 tablodan sinyal düşer", ROUTER, SINYAL, "", "K"),
    ("M2 sinyal tek dala iner (Group'ta değil)", ROUTER, "M2", None, "K"),
    ("M2b yerinde değişim sinyali düşer", ROUTER,
     "        .onChange(of: screen) { [weak self] _, _ in self?.hedefGorundu() }\n", "", "K"),
    ("M2c yerinde değişim sinyali başka değeri izler", ROUTER,
     "        .onChange(of: screen) { [weak self] _, _ in self?.hedefGorundu() }\n",
     "        .onChange(of: self.pageTitle) { [weak self] _, _ in self?.hedefGorundu() }\n", "K"),
    ("M3 sinyal eski sözleşmeyi çağırır (yayınlı)", ROUTER, SINYAL,
     "        .onAppear { [weak self] in self?.dismissNavLoading() }\n", "K"),
    ("M4 yeni hedef tablonun ÖNÜNDE çizilir", ROUTER,
     "    func destinationView(for screen: Screen) -> some View {\n        Group {\n",
     "    func destinationView(for screen: Screen) -> some View {\n        if case .settings = screen { Settings() } else {\n        Group {\n", "K"),
    ("M5 switch default alır", ROUTER, "            case .skTrainIlerleme: SKTrainIlerleme()\n            }\n",
     "            case .skTrainIlerleme: SKTrainIlerleme()\n            default: EmptyView()\n            }\n", "K"),
    ("M6 Screen'e tabloda olmayan durum", ROUTER, "        case skTrainIlerleme\n    }\n",
     "        case skTrainIlerleme\n        case x345Mutant\n    }\n", "K"),
    ("M7 Group'un içinde switch'in yanında ikinci görünüm", ROUTER, TABLO_SONU,
     "            case .skTrainIlerleme: SKTrainIlerleme()\n            }\n            EmptyView()\n        }\n", "K"),
    ("M8 hedefGorundu ilk kapıyı kaybeder (bilerek açılan perdeyi kapatır)", ROUTER, HG,
     HG.replace("        guard curtainArmedSession != nil else { return }\n", ""), "S"),
    ("M9 hedefGorundu perde kapalıyken de yayın yapar", ROUTER, HG,
     HG.replace("        guard isLoadingDestination else { return }\n", ""), "S"),
    ("M10 hedefGorundu süreyi düşürmez", ROUTER, HG,
     HG.replace("        curtainArmedSession = nil\n", ""), "S"),
    ("M11 hedefGorundu açık perdeyi kapatmaz", ROUTER, HG,
     HG.replace("        isLoadingDestination = false\n", ""), "S"),
    ("M12 hedefGorundu sönüş görevini iptal etmez", ROUTER, HG,
     HG.replace("        loadingDismissTask?.cancel()\n", ""), "S"),
    ("M13 hedefGorundu başlığa da yazar", ROUTER, HG,
     HG.replace("        isLoadingDestination = false\n", "        isLoadingDestination = false\n        pageTitle = \"\"\n"), "S"),
    ("M14 extendLoading süreyi düşürmez", ROUTER,
     "        loadingSession += 1\n        curtainArmedSession = nil\n        showCurtainNow(durationMs: durationMs, session: loadingSession)\n",
     "        loadingSession += 1\n        showCurtainNow(durationMs: durationMs, session: loadingSession)\n", "S"),
    ("M15 triggerNavLoading süre kurmaz", ROUTER, "        curtainArmedSession = mySession\n", "", "S"),
    ("M16 dismissNavLoading perdeyi kapatmaz", ROUTER,
     "        curtainArmedSession = nil\n        loadingDismissTask?.cancel()\n        isLoadingDestination = false\n    }\n\n    /// X345",
     "        curtainArmedSession = nil\n        loadingDismissTask?.cancel()\n    }\n\n    /// X345", "S"),
    ("M17 başlık değiştiricisi sinyali bırakır", BASLIK, "            router.dismissNavLoading()\n", "", "T"),
    ("M18 SK bağlaması tabloyu atlar", SKKABUK, "            router.destinationView(for: ekran)\n",
     "            Text(\"\\(String(describing: ekran))\")\n", "B"),
    ("M19 tabloyu atlayan üçüncü bağlama doğar", None, None, ATLAYAN_BAGLAMA, "B"),
    ("M20 sınıflanmamış yeni çağıran", None, None, YENI_CAGIRAN, "B"),
    ("M21 süre yönlendiricinin dışından kurulur", None, None, DIS_KURAN, "A"),
    ("M22 yeni itmesiz kuruluş (pushSettings itmez)", ROUTER,
     "    func pushSettings() {\n        triggerNavLoading()\n        activePath.append(.settings)\n    }\n",
     "    func pushSettings() {\n        triggerNavLoading()\n    }\n", "A"),
    ("M23 yeni koşullu itme (pushWallet kuruluştan sonra sınar)", ROUTER,
     "        triggerNavLoading()\n        activePath.append(.wallet)\n",
     "        triggerNavLoading()\n        if activePath.count < 3 { activePath.append(.wallet) }\n", "A"),
    ("M24 açık istisna kapanır (navigateToTerminal süre kurmaz)", ROUTER,
     "        terminalDeeplink = tab\n        triggerNavLoading()\n", "        terminalDeeplink = tab\n", "A"),
    ("M25 gerekçesiz perde isteyen hedef", None, None, PERDE_ISTEYEN, "M"),
    ("KONTROL yorum satırı", ROUTER, "    /// X345 — HAZIR SİNYALİNİN KÖKÜ", "    /// X345 — HAZIR SİNYALİNİN KÖKÜ · kontrol", None),
]

def m2(t: str) -> str | None:
    """M2: sinyali `Group`un zincirinden alıp tek dala indirir (öteki 93 hedef sinyalsiz kalır)."""
    i = t.find(TABLO_SONU)
    j = t.find(SINYAL, i)
    if i < 0 or j < 0:
        return None
    return (t[:i] + "            case .skTrainIlerleme: SKTrainIlerleme()\n"
            "                    .onAppear { [weak self] in self?.hedefGorundu() }\n            }\n        }\n"
            + t[i + len(TABLO_SONU):j] + t[j + len(SINYAL):])


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X345_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x345-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if eski == "M2":
                p = kopya / ROUTER
                t = p.read_text(encoding="utf-8")
                bozuk = m2(t)
                if bozuk is None:
                    print(f"🔴 {ad}: çapa yok ({ROUTER})")
                    continue
                p.write_text(bozuk, encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            elif dosya is None:
                p = kopya / YENI
                p.write_text(yeni, encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
            else:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
