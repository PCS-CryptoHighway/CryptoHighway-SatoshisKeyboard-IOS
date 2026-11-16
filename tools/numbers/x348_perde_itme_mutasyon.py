#!/usr/bin/env python3
"""X348 PERDE SÜRESİ İTMEYE BAĞLI + ÇİFT İTME — mutasyon koşusu (2026-11-16) · tools/numbers/x348_perde_itme_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X348_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x348_perde_itme_guard.py"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
LOBI = "CryptoHighway/View/Main/Clash/ClashLobbyView.swift"
YENI = "CryptoHighway/SK/Kabuk/X348Mutant.swift"

KAPI = "            if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { return }\n"
KUR = "        buTurKurulanSure = mySession\n        turSonunuKur()\n"
TUR_SONU = """    private func turSonu() {
        turSonuKurulu = false
        let itildi = turBasiYiginlari.contains { Self.itmeMi(eski: $0.value, yeni: activePathFor($0.key)) }
        turBasiYiginlari.removeAll()
        let kurulan = buTurKurulanSure
        buTurKurulanSure = nil
        guard !itildi, let kurulan, curtainArmedSession == kurulan else { return }
        curtainArmedSession = nil
    }
"""
ITME_MI = "        return !(yeni.count <= eski.count && eski[yeni.count - 1] == uc)\n"
AYNI = "        guard let uc = eski.last, yeni.count == eski.count + 1, yeni.last == uc else { return false }\n"
TUS = "                .disabled(vm.yukleniyor || kuyrukBilinmiyor)\n"
BILINMIYOR = "    private var kuyrukBilinmiyor: Bool { vm.queue == nil && vm.hata == nil }\n"

DIS_EKLEYEN = '''import SwiftUI
struct X348Mutant: View {
    @EnvironmentObject private var router: MainFlowRouter
    var body: some View { Button("x") { router.mainPath.append(.settings) } }
}
'''
DIS_ATAYAN = '''import SwiftUI
struct X348Mutant: View {
    @EnvironmentObject private var router: MainFlowRouter
    var body: some View { Button("x") { router.streakPath = [.settings] } }
}
'''

# (ad, dosya | None = yeni dosya, eski, yeni, beklenen yasa | None = kontrol)
MUTANTLAR = [
    ("M1 mainPath gözcüsü düşer", ROUTER, "            yiginYazildi(.main, eski: oldValue)\n", "", "G"),
    ("M2 streakPath gözcüsü düşer", ROUTER,
     "    @Published var streakPath: [Screen] = [] { didSet { yiginYazildi(.streak, eski: oldValue) } }\n",
     "    @Published var streakPath: [Screen] = []\n", "G"),
    ("M3 proPath gözcüsü yanlış sekmeyi yazar", ROUTER, "yiginYazildi(.pro, eski: oldValue)", "yiginYazildi(.main, eski: oldValue)", "G"),
    ("M4 gözcüsüz altıncı yığın doğar", ROUTER,
     "    @Published var proPath: [Screen] = [] {", "    @Published var x348Path: [Screen] = []\n    @Published var proPath: [Screen] = [] {", "G"),
    ("M5 tur başı görüntüsü her yazımda ezilir", ROUTER,
     "        if turBasiYiginlari[sekme] == nil { turBasiYiginlari[sekme] = eski }\n", "        turBasiYiginlari[sekme] = eski\n", "G"),
    ("M6 yığın yazımı tur sonunu kurmaz", ROUTER,
     "        if turBasiYiginlari[sekme] == nil { turBasiYiginlari[sekme] = eski }\n        turSonunuKur()\n",
     "        if turBasiYiginlari[sekme] == nil { turBasiYiginlari[sekme] = eski }\n", "G"),
    ("M7 süre kurulur, tur sonu kurulmaz (itmesiz dal perdeyi açar)", ROUTER, KUR, "        buTurKurulanSure = mySession\n", "T"),
    ("M8 süre kurulur, tur işareti yazılmaz", ROUTER, KUR, "        turSonunuKur()\n", "T"),
    ("M9 tur sonu 120 ms'lik bloktan SONRA kurulur", ROUTER,
     KUR + "        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(120)) { [weak self] in\n"
     "            guard let self, self.curtainArmedSession == mySession else { return }\n"
     "            self.showCurtainNow(durationMs: durationMs, session: mySession)\n        }\n",
     "        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(120)) { [weak self] in\n"
     "            guard let self, self.curtainArmedSession == mySession else { return }\n"
     "            self.showCurtainNow(durationMs: durationMs, session: mySession)\n        }\n" + KUR, "T"),
    ("M10 tur sonu gecikmeli koşar (perdeden sonra)", ROUTER,
     "        DispatchQueue.main.async { [weak self] in self?.turSonu() }\n",
     "        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.turSonu() }\n", "T"),
    ("M11 tur sonu süreyi düşürmez", ROUTER, TUR_SONU, TUR_SONU.replace("        curtainArmedSession = nil\n", ""), "T"),
    ("M12 tur sonu itme olsa da düşürür", ROUTER, TUR_SONU,
     TUR_SONU.replace("guard !itildi, let kurulan,", "guard let kurulan,"), "T"),
    ("M13 tur sonu önceki turun süresini de düşürür", ROUTER, TUR_SONU,
     TUR_SONU.replace("guard !itildi, let kurulan, curtainArmedSession == kurulan else { return }", "guard !itildi, kurulan != nil else { return }"), "T"),
    ("M14 tur sonu açık perdeyi de kapatır (extendLoading perdesi)", ROUTER, TUR_SONU,
     TUR_SONU.replace("        curtainArmedSession = nil\n", "        curtainArmedSession = nil\n        isLoadingDestination = false\n"), "T"),
    ("M15 tur sonu görüntüyü boşaltmaz", ROUTER, TUR_SONU, TUR_SONU.replace("        turBasiYiginlari.removeAll()\n", ""), "T"),
    ("M16 itmeMi yığın değişmese de itme sayar", ROUTER, ITME_MI, "        return true\n", "T"),
    ("M17 itmeMi derinliği sınamaz (boşalt + aynı hedef itme sayılır)", ROUTER, ITME_MI, "        return eski.last != uc || yeni.count != eski.count\n", "T"),
    ("M18 ikinci kuruluş doğar (pushSettings süreyi kendi kurar)", ROUTER,
     "    func pushSettings() {\n        triggerNavLoading()\n",
     "    func pushSettings() {\n        triggerNavLoading()\n        curtainArmedSession = loadingSession\n", "K"),
    ("M19 perde tur sonunu atlayarak açılır", ROUTER,
     "    func pushSettings() {\n        triggerNavLoading()\n",
     "    func pushSettings() {\n        showCurtainNow(durationMs: 450, session: loadingSession)\n        triggerNavLoading()\n", "K"),
    ("M20 çift itme kapısı düşer", ROUTER, KAPI, "", "C"),
    ("M21 çift itme kapısı ilk deyim değil (önce yazar)", ROUTER,
     KAPI + "            switch activeTab {\n            case .activity: activityPath = newValue\n",
     "            if activeTab == .activity { activityPath = newValue }\n" + KAPI
     + "            switch activeTab {\n            case .activity: activityPath = newValue\n", "C"),
    ("M22 ustuneAyniEkran boyu sınamaz", ROUTER, AYNI,
     "        guard let uc = eski.last, yeni.last == uc else { return false }\n", "C"),
    ("M23 ustuneAyniEkran hiç yutmaz", ROUTER, "        return yeni.dropLast().elementsEqual(eski)\n", "        return false\n", "C"),
    ("M24 yönlendirici kapıyı atlayarak ekler (pushWallet mainPath'e)", ROUTER,
     "        triggerNavLoading()\n        activePath.append(.wallet)\n", "        triggerNavLoading()\n        mainPath.append(.wallet)\n", "C"),
    ("M25 Classic Item Terminal koruması düşer", ROUTER,
     "            if mainPath.last != .newTerminal { mainPath.append(.newTerminal) }\n", "            mainPath.append(.newTerminal)\n", "C"),
    ("M26 yığına yönlendiricinin dışından eklenir", None, None, DIS_EKLEYEN, "C"),
    ("M27 yığın yönlendiricinin dışından atanır", None, None, DIS_ATAYAN, "C"),
    ("M28 lobi tuşu kuyruk okunmadan açık (eski hâl)", LOBI, TUS, "                .disabled(vm.yukleniyor)\n", "L"),
    ("M29 lobi tuşu hiç kapanmaz", LOBI, TUS, "", "L"),
    ("M30 kuyrukBilinmiyor hatayı tanımaz (çıkmaz)", LOBI, BILINMIYOR,
     "    private var kuyrukBilinmiyor: Bool { vm.queue == nil }\n", "L"),
    ("M31 kuyrukBilinmiyor hep yanlış", LOBI, BILINMIYOR, "    private var kuyrukBilinmiyor: Bool { false }\n", "L"),
    ("KONTROL yorum satırı", ROUTER, "    // MARK: - X348 · TUR SONU YASASI", "    // MARK: - X348 · TUR SONU YASASI · kontrol", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X348_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x348-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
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
