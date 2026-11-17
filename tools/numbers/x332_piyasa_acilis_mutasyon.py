#!/usr/bin/env python3
"""X332 PİYASA AÇILIŞI — mutasyon koşusu (2026-11-16) · tools/numbers/x332_piyasa_acilis_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X332_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x332_piyasa_acilis_guard.py"
M = "CryptoHighway/View/Main/Market/Market.swift"
VM = "CryptoHighway/ViewModel/MarketViewModel.swift"
BOLUM = "CryptoHighway/Components/Market/MarketChartSection.swift"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
BOSTA = "CryptoHighway/Components/Common/SKBosta.swift"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"

# X400: başlık + skor Piyasa'nın BAŞI (`VStack`) içinde — girinti bir kademe derin.
K1_AC = "                        if kademe >= 1 {   // X332 kademe 1 — skor\n"
K2_AC = "                    if kademe >= 2 {   // X332 kademe 2 — kaydırma + beyan şeridi + emir kontrolleri\n"
K3_VURUS = "                if kademe >= 3 {   // X332 kademe 3 — vuruş katmanı (tetiklenene dek görünmez; emir kontrolleri 2. kademede)\n"
K3_DEFTER = "                    if kademe >= 3 {   // X332 kademe 3 — kıvrımın altı (açılışta beyan şeridinin altında başlar)\n"
BASLA = "        if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }\n"
DEVIR = "            if kademe == 1, hasAppeared { marketVM.grafigiDevret() }\n"
VERI = "            if kademe == Self.sonKademe, hasAppeared { ilkVeriyiIste() }\n"
DONUS = "        if kademe >= Self.sonKademe { ilkVeriyiIste() }\n"
SINYAL = "        router.dismissNavLoading()\n"
YER = "                        Color.clear.frame(maxHeight: .infinity)\n"
SKOR = K1_AC + "                        ScoreHeading()\n                        }   // X332 kademe 1\n"

MUTANTLAR = [
    ("M1 kaydırma + emir kontrolleri ilk turda kurulur", M, K2_AC, K2_AC.replace("if kademe >= 2 {", "if true {"), "K"),
    ("M2 defter kaydırmayla aynı kademede kurulur", M, K3_DEFTER, K3_DEFTER.replace("kademe >= 3", "kademe >= 2"), "K"),
    ("M3 vuruş katmanı ilk turda kurulur", M, K3_VURUS, K3_VURUS.replace("kademe >= 3", "kademe >= 0"), "K"),
    ("M4 kademe atlaması uyku beklemeyen async'e döner", M, "        SKBosta.calistir {\n", "        DispatchQueue.main.async {\n", "K"),
    ("M5 kuruluş her görünüşte yeniden başlar", M, BASLA, "        kademeIlerlet()\n", "K"),
    ("M6 son kademe 2'ye iner (defter hiç gelmez)", M, "    private static let sonKademe = 3\n", "    private static let sonKademe = 2\n", "K"),
    ("M7 sayaç her görünüşte sıfırlanır", M, BASLA, "        kademe = 0\n" + BASLA, "K"),
    ("M8 son kademede durma koşulu kalkar", M, "        guard kademe < Self.sonKademe else { return }\n", "", "K"),
    ("M9 zemin kademe 1'e ertelenir", M, "                DoctrineAtmosphere(worn:", "                if kademe >= 1 { EmptyView() }\n                DoctrineAtmosphere(worn:", "K"),
    ("M10 skor ilk turda kurulur (yayınları itme turuna düşer)", M, SKOR, "                        ScoreHeading()\n", "K"),
    ("M11 kademe 0 yer tutucusu düşer (başlık ortaya kayar)", M, YER, "                        EmptyView()\n", "K"),
    ("M12 kademe 0 yer tutucusu içerik taşır", M, YER, YER + "                        ProgressView()\n", "K"),
    ("M13 kaydırma kademe bloğunun dışından da çağrılır", M, K1_AC,
     "                    ScrollViewReader { p in mainScrollView(proxy: p) }\n" + K1_AC, "K"),
    ("M14 defter kademe bloğunun dışına sızar", M, "                    }   // X332 kademe 3\n                }\n",
     "                    }   // X332 kademe 3\n                    listContent\n                }\n", "K"),
    ("M15 kuruluş `hasAppeared` kapısının arkasına düşer", M, BASLA + "        guard !hasAppeared else { return }\n",
     "        guard !hasAppeared else { return }\n" + BASLA, "K"),
    ("M35 skor kaydırmayla aynı kademeye iner", M, K1_AC, K1_AC.replace("kademe >= 1", "kademe >= 2"), "K"),
    ("M36 başlık kademe 1'e iner", M, "                        Header(pageName: \"CryptoMarket\") {\n                            router.pushProfile(context: .terminal)\n                        }\n\n" + K1_AC,
     K1_AC + "                        Header(pageName: \"CryptoMarket\") {\n                            router.pushProfile(context: .terminal)\n                        }\n\n", "K"),
    ("M16 mumlar devredilmez (grafik önceki ekranın mumlarıyla kurulur)", M, DEVIR, "", "D"),
    ("M17 devir kademeden SONRA (bölüm önce kurulur)", M, DEVIR + "            kademe += 1\n",
     "            kademe += 1\n" + DEVIR, "D"),
    ("M18 devir kapanmış ekranda da koşar", M, "if kademe == 1, hasAppeared {", "if kademe == 1 {", "D"),
    ("M37 devir skor kademesinde (grafik bölümü kurulurken mumlar yerinde)", M, "if kademe == 1, hasAppeared {", "if kademe == 0, hasAppeared {", "D"),
    ("M19 devir mumları bırakmaz", VM, "        if !candles.isEmpty { candles = [] }\n        if canliTikUygulandi", "        if canliTikUygulandi", "D"),
    ("M20 devir yükleniyor hâline geçmez (bölüm «veri yok» ile doğar)", VM, "        if !isLoading { isLoading = true }\n", "", "D"),
    ("M21 devir eski isteğin yanıtını düşürmez", VM, "        grafikIstekNo += 1\n        if !isLoading { isLoading = true }\n",
     "        if !isLoading { isLoading = true }\n", "D"),
    ("M22 devir kendi isteğini atar (çift istek)", VM, "        if !isLoading { isLoading = true }\n",
     "        if !isLoading { isLoading = true }\n        loadTickerStats(for: symbol)\n", "D"),
    ("M23 bölüm isteği atmaz", BOLUM, "        .task(id: \"\\(selectedSymbol)|\\(selectedTime)\") {\n            startFetching()\n        }\n", "", "D"),
    ("M24 `start` mumları silmez (devrin dayanağı)", VM, "        self.candles = []\n", "", "D"),
    ("M38 ilk açılışın istekleri itme turuna döner", M, DONUS, "        ilkVeriyiIste()\n", "V"),
    ("M39 ilk açılışın istekleri hiç atılmaz", M, VERI, "", "V"),
    ("M40 dönüşte istek atılmaz", M, DONUS, "", "V"),
    ("M41 favori isteği düşer", M, "        favoritesVM.refreshFavorites()\n    }\n", "    }\n", "V"),
    ("M42 açık pozisyon isteği düşer", M, "            positionsVM.refreshPositions(targetStatus: \"OPEN\", mode: \"MARKET\")\n", "", "V"),
    ("M43 istekler kapanmış ekranda da atılır", M, "if kademe == Self.sonKademe, hasAppeared {", "if kademe == Self.sonKademe {", "V"),
    ("M44 0,5 sn sonraki kapalı pozisyon isteği düşer", M,
     "                positionsVM.refreshPositions(\n                    targetStatus: \"CLOSED\",\n                    mode: \"MARKET\"\n                )\n", "", "V"),
    ("M45 istekler ilk içerik kademesinde atılır", M, "if kademe == Self.sonKademe, hasAppeared {", "if kademe == 1, hasAppeared {", "V"),
    ("M25 hazır sinyali düşer (perde hazır ekranı örter)", M, SINYAL, "", "H"),
    ("M26 hazır sinyali `hasAppeared` kapısının arkasına düşer", M, SINYAL, "", "H"),
    ("M27 yönlendirici perde süresini iptal etmez", ROUTER, "    func dismissNavLoading() {\n        curtainArmedSession = nil\n",
     "    func dismissNavLoading() {\n", "H"),
    ("M28 beyan şeridi düşer (eksiltme)", M, "                        TradingDisclaimerFooter()\n", "                        EmptyView()\n", "E"),
    ("M29 «Tümünü Kapat» düğmesi düşer (eksiltme)", "CryptoHighway/View/Main/Market/PiyasaKapatTuslari.swift", "            closeButton(direction: nil, text: AppLocale.t(\"market.close.all\"))\n", "", "E"),
    ("M29b kapatma tuşları Piyasa'dan düşer (eksiltme)", M, "            PiyasaKapatTuslari { yon, bitti in kapat(direction: yon, bitti: bitti) }\n", "", "E"),
    ("M30 kaldıraç uyarısı sayfası düşer (eksiltme)", M, "            .sheet(isPresented: $vm.showLeverageWarning) {", "            .background {", "E"),
    ("M31 aralık çipleri düşer (eksiltme)", M, "                TimeButtons(\n", "                AralikYok(\n", "E"),
    ("M32 SKBosta uykuyu beklemeden koşar", BOSTA, "            } else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {",
     "            } else {", "B"),
    ("M33 SKBosta işi iki kez koşabilir", BOSTA, "            guard !kutu.bitti else { return }\n", "", "B"),
    ("M34 ölçüm iskelesi repoya sızar", KOORD, "        let router = MainFlowRouter()\n",
     "        let router = MainFlowRouter()\n        _ = ProcessInfo.processInfo.arguments.contains(\"-sk_x332_piyasa\")\n", "İ"),
    ("KONTROL yorum satırı", M, "    private static let sonKademe = 3\n", "    private static let sonKademe = 3\n    // kontrol\n", None),
]
# M26: sinyal kapının arkasına taşınır (silme + ekleme iki adım; aşağıda özel işlenir).
M26_EKLE = ("        guard !hasAppeared else { return }\n", "        guard !hasAppeared else { return }\n" + SINYAL)


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X332_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x332-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            m = t.replace(eski, yeni, 1)
            if ad.startswith("M26 "):
                if M26_EKLE[0] not in m:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                m = m.replace(M26_EKLE[0], M26_EKLE[1], 1)
            p.write_text(m, encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
