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
MAGAZA = "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"
LIDER = "CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift"
YENI = "CryptoHighway/SK/Kabuk/X348Mutant.swift"

KAPI = "            if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { itmeYutuldu(); return }\n"
KUR = "        buTurKurulanSure = mySession\n        turSonunuKur()\n"
TUR_SONU_KAPI = "        guard !itildi, !isLoadingDestination, let kurulan, curtainArmedSession == kurulan else { return }\n"
TUR_SONU = TUR_SONU_KAPI + "        curtainArmedSession = nil\n    }\n"
ESKI_TUR_SONU_KAPI = "        guard !itildi, let kurulan, curtainArmedSession == kurulan else { return }\n"
AG = """        let capMs = max(durationMs + 1000, 1500)
        let son = DispatchTime.now() + .milliseconds(capMs)
        emniyetSonu = son
        DispatchQueue.main.asyncAfter(deadline: son) { [weak self] in
            guard let self, self.isLoadingDestination else { return }
            if let sonraki = self.emniyetSonu, sonraki > son { return }
            self.isLoadingDestination = false
        }
"""
ESKI_AG = """        let capMs = max(durationMs + 1000, 1500)
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(capMs)) { [weak self] in
            guard let self, self.loadingSession == session else { return }
            self.isLoadingDestination = false
        }
"""
SONUS = "            try? await Task.sleep(nanoseconds: UInt64(durationMs) * 1_000_000)\n"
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
     "        if sekme == activeTab, eski != activePathFor(sekme) { dokunusSesi() }\n        turSonunuKur()\n",
     "        if sekme == activeTab, eski != activePathFor(sekme) { dokunusSesi() }\n", "G"),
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
    ("M12 tur sonu itme olsa da düşürür", ROUTER, TUR_SONU_KAPI, TUR_SONU_KAPI.replace("guard !itildi, ", "guard "), "T"),
    ("M13 tur sonu önceki turun süresini de düşürür", ROUTER, TUR_SONU_KAPI,
     "        guard !itildi, !isLoadingDestination, buTurKurulanSure == nil else { return }\n", "T"),
    ("M14 tur sonu açık perdeyi de kapatır (extendLoading perdesi)", ROUTER, TUR_SONU,
     TUR_SONU.replace("        curtainArmedSession = nil\n", "        curtainArmedSession = nil\n        isLoadingDestination = false\n"), "T"),
    ("M15 tur sonu görüntüyü boşaltmaz", ROUTER, "        turBasiYiginlari.removeAll()\n", "", "T"),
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
    ("M26 yığına yönlendiricinin dışından eklenir", None, None, DIS_EKLEYEN, "C"),
    ("M27 yığın yönlendiricinin dışından atanır", None, None, DIS_ATAYAN, "C"),
    ("M28 lobi tuşu kuyruk okunmadan açık (eski hâl)", LOBI, TUS, "                .disabled(vm.yukleniyor)\n", "L"),
    ("M29 lobi tuşu hiç kapanmaz", LOBI, TUS, "", "L"),
    ("M30 kuyrukBilinmiyor hatayı tanımaz (çıkmaz)", LOBI, BILINMIYOR,
     "    private var kuyrukBilinmiyor: Bool { vm.queue == nil }\n", "L"),
    ("M31 kuyrukBilinmiyor hep yanlış", LOBI, BILINMIYOR, "    private var kuyrukBilinmiyor: Bool { false }\n", "L"),
    # ── D2 · denetim tur 12 madde 2: açık perde kilitli kalamaz ──
    ("M32 tur sonu açık perdede de süreyi düşürür (D2 kilidi, fde5818c hâli)", ROUTER, TUR_SONU_KAPI, ESKI_TUR_SONU_KAPI, "T"),
    ("M33 emniyet ağı yeniden oturuma bağlı (fde5818c hâli)", ROUTER, AG, ESKI_AG, "A"),
    ("M34 emniyet ağı kurulmaz", ROUTER, AG, "", "A"),
    ("M35 eski ağ daha geç ağı beklemeden kapatır (yeni perdeye dokunur)", ROUTER,
     "            if let sonraki = self.emniyetSonu, sonraki > son { return }\n", "", "A"),
    ("M36 son tarih yazılmaz", ROUTER, "        emniyetSonu = son\n", "", "A"),
    ("M37 son tarih ikinci yerde de yazılır (dismissNavLoading siler)", ROUTER,
     "    func dismissNavLoading() {\n", "    func dismissNavLoading() {\n        emniyetSonu = nil\n", "A"),
    ("M38 YÜRÜTME: dalın fde5818c hâli birlikte (tur sonu + oturum ağı) — koşum kilidi yakalar", ROUTER, None, None, "Y"),
    ("M39 YÜRÜTME: sönüş görevi 10 kat geç (metin yasası görmez)", ROUTER, SONUS,
     SONUS.replace("1_000_000", "10_000_000"), "Y"),
    ("M40 YÜRÜTME: perde 120 değil 1200 ms sonra açılır (metin yasası görmez)", ROUTER,
     "deadline: .now() + .milliseconds(120)", "deadline: .now() + .milliseconds(1200)", "Y"),
    # ── D2 · denetim tur 12 madde 7: yutulan dokunuşta ses yok ──
    ("M41 ses yeniden kapıdan ÖNCE çalar (fde5818c hâli)", ROUTER, "        bekleyenSes = true\n",
     "        SFXManager.shared.play(.tap, haptic: .light)\n", "S"),
    ("M42 çift itme kapısı sesi düşürmez", ROUTER, KAPI, KAPI.replace("{ itmeYutuldu(); return }", "{ return }"), "S"),
    ("M43 yığın değişince ses çalmaz (yalnız tur sonunda: gecikir)", ROUTER,
     "        if sekme == activeTab, eski != activePathFor(sekme) { dokunusSesi() }\n", "", "S"),
    ("M45 tur sonu yedek sesi çalmaz (sekme / dünya geçişi sessiz kalır)", ROUTER,
     "        if gorunenDegisti || !gorunmeyenDegisti { dokunusSesi() } else { itmeYutuldu() }\n",
     "        if gorunenDegisti { dokunusSesi() } else { itmeYutuldu() }\n", "S"),
    ("M46 çalan ses sırayı boşaltmaz (ikinci ses)", ROUTER,
     "        guard bekleyenSes else { return }\n        bekleyenSes = false\n", "        guard bekleyenSes else { return }\n", "S"),
    ("M47 itmeYutuldu sesi düşürmez", ROUTER, "    private func itmeYutuldu() {\n        bekleyenSes = false\n",
     "    private func itmeYutuldu() {\n        _ = bekleyenSes\n", "S"),
    # ── D2 · denetim tur 12 madde 1: Mağaza üstteyken sekme yerinde ──
    ("M48 Mağaza üstteyken aynı rota yine yutulur (fde5818c hâli)", ROUTER,
     "        if case .purchase = activePath.last { yerindeIste(.purchase(tab: tab)); return }\n", "", "M"),
    ("M49 Mağaza üstteyken yine ikinci kopya itilir (taban hâli: istek yazılır, dönülmez)", ROUTER,
     "{ yerindeIste(.purchase(tab: tab)); return }", "{ yerindeIste(.purchase(tab: tab)) }", "M"),
    ("M50 istek sırasız (tüketilmeyen eski istek yenisini yutar)", ROUTER,
     "struct YerindeIstek: Equatable { let ekran: Screen; let sira: Int }", "struct YerindeIstek: Equatable { let ekran: Screen }", "M"),
    ("M51 Mağaza isteği tüketmez", MAGAZA, "            router.yerindeIstek = nil\n", "", "M"),
    ("M52 görünmeyen kopya da yanıtlar", MAGAZA, "            guard let istek, ekranda, case let .purchase(sekme) = istek.ekran else { return }\n",
     "            guard let istek, case let .purchase(sekme) = istek.ekran else { return }\n", "M"),
    ("M53 aynı sekmede de titreşir", MAGAZA, "            guard selectedTab != sekme else { return }\n", "", "M"),
    ("M55 yerinde istek şeridin hissini atlar (titreşimsiz)", MAGAZA, "        hapticFeedback()\n        withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {\n            selectedTab = tab\n",
     "        withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {\n            selectedTab = tab\n", "M"),
    ("M56 SK Item Terminal üstteyken ses düşmez", ROUTER, "            if activePath.last == .newTerminal { itmeYutuldu() }   // zaten üstte: itme yok, ses düşer\n", "", "S"),
    ("M54 Mağaza görünürlüğü hiç düşmez", MAGAZA, "            gorunurluk -= 1\n", "", "M"),
    ("M71 Mağaza görünürlüğü yeniden bayrak (sırasız çiftte yutar)", MAGAZA, "            gorunurluk -= 1\n", "            gorunurluk = 0\n", "M"),
    # ── orkestra D2 devamı: Liderlik Tablosu yerinde · görünmeyen yığın ──
    ("M57 Liderlik üstteyken aynı rota yine yutulur (ba461545 hâli)", ROUTER,
     "        if activePath.last == .leaderBoard(context: context) { yerindeIste(.leaderBoard(context: context)); return }\n", "", "M"),
    ("M58 Liderlik isteği başka bağlamın tahtasını da sıfırlar", LIDER,
     "                guard let istek, ekranda, istek.ekran == .leaderBoard(context: context) else { return }\n",
     "                guard let istek, ekranda else { return }\n", "M"),
    ("M59 Liderlik isteği tüketmez", LIDER, "                router.yerindeIstek = nil\n", "", "M"),
    ("M60 başa dönüş dönemi bırakır", LIDER, "            period = .daily\n", "", "M"),
    ("M61 başa dönüş filtreyi uygulamaz (liste eski tahtada kalır)", LIDER,
     "            cryptoIconVisibility = false\n        }\n        applyFilters()\n", "            cryptoIconVisibility = false\n        }\n", "M"),
    ("M62 giriş modülü ilkModul'den okunmaz (iki kaynak)", LIDER, "            module = Self.ilkModul(context)\n", "            module = .lfa\n", "M"),
    ("M63 Liderlik görünürlüğü hiç düşmez", LIDER, "                gorunurluk -= 1\n", "", "M"),
    ("M72 Liderlik görünürlüğü yeniden bayrak", LIDER, "    private var ekranda: Bool { gorunurluk > 0 }\n", "    @State private var ekranda = true\n", "M"),
    ("M64 VERİ: görünmeyen yığına itme yine itme sayılır (perde 450 ms, ba461545 hâli)", ROUTER,
     "$0.key == activeTab && Self.itmeMi(", "Self.itmeMi(", "T"),
    ("M65 YÜRÜTME: görünmeyen yığına itme perde açar (metin dışı: koşum yakalar)", ROUTER,
     "$0.key == activeTab && Self.itmeMi(", "($0.key == activeTab || true) && Self.itmeMi(", "Y"),
    ("M66 görünmeyen yığın değişince ses çalar", ROUTER, "        if sekme == activeTab, eski != activePathFor(sekme) { dokunusSesi() }\n",
     "        if eski != activePathFor(sekme) { dokunusSesi() }\n", "S"),
    # ── orkestra D2 son tur: Classic Item Terminal görünen yığına ──
    ("M25 Classic yine görünmeyen yığına iter (180c3abd hâli)", ROUTER, "        if activePath.last == .newTerminal { itmeYutuldu() }   // zaten üstte: itme yok, ses düşer\n        if activePath.last != .newTerminal { activePath.append(.newTerminal) }\n    }\n", "        if selectedBottomTab == .main {\n            if mainPath.last != .newTerminal { mainPath.append(.newTerminal) } else { itmeYutuldu() }\n        } else {\n            if streakPath.last != .newTerminal { streakPath.append(.newTerminal) } else { itmeYutuldu() }\n        }\n    }\n", "V"),
    ("M44 Classic «zaten üstte» satırı sesi düşürmez", ROUTER,
     "        if activePath.last == .newTerminal { itmeYutuldu() }   // zaten üstte: itme yok, ses düşer\n        if activePath.last != .newTerminal { activePath.append(.newTerminal) }\n    }\n",
     "        if activePath.last != .newTerminal { activePath.append(.newTerminal) }\n    }\n", "S"),
    ("M67 Classic Item Terminal itilmez", ROUTER,
     "        if activePath.last != .newTerminal { activePath.append(.newTerminal) }\n    }\n", "    }\n", "V"),
    ("M68 başka bir push adı verilmiş yığına yazar (pushSettings proPath'e)", ROUTER,
     "        triggerNavLoading()\n        activePath.append(.settings)\n", "        triggerNavLoading()\n        proPath.append(.settings)\n", "V"),
    # ── delta denetimi: sekme değiştiren dalın sesi · sanal saat ──
    ("M69 Classic sekme geçişi sesi düşer (b796325c hâli)", ROUTER,
     "        if selectedBottomTab != .main || activeTab != .main { dokunusSesi() }\n", "", "S"),
    ("M70 sekme geçişi sesi koşulsuz (Activity kökünde çift ses)", ROUTER,
     "        if selectedBottomTab != .main || activeTab != .main { dokunusSesi() }\n",
     "        if true || selectedBottomTab != .main { dokunusSesi() }\n        bekleyenSes = true\n", "S"),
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
            elif eski is None:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if TUR_SONU_KAPI not in t or AG not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                p.write_text(t.replace(TUR_SONU_KAPI, ESKI_TUR_SONU_KAPI, 1).replace(AG, ESKI_AG, 1)
                             .replace("session _: Int", "session: Int", 1), encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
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
