#!/usr/bin/env python3
"""X354 · X355 · X357 — mutasyon koşusu (2026-11-16) · tools/numbers/x354_piyasa_donus_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X354_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x354_piyasa_donus_guard.py"
VM = "CryptoHighway/ViewModel/MarketViewModel.swift"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
DETAY = "CryptoHighway/View/Main/Pro/CoinDetailView.swift"
KONTROL = "CryptoHighway/Components/Market/MarketBottomControls.swift"
SERIT = "CryptoHighway/NewComponents/Terminal/MarketProvenanceLine.swift"
GRAFIK = "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"
YENI = "CryptoHighway/Components/Market/X354YeniOkuyucu.swift"
EKSEN = "CryptoHighway/NewComponents/Crypto/SKGrafikEksenBicimi.swift"
MARKET = "CryptoHighway/View/Main/Market/Market.swift"
BOLUM = "CryptoHighway/Components/Market/MarketChartSection.swift"

SAHIP_DENETIM = "        if let sahip, grafikSahibi != sahip { return }\n"
KES = "        cancellables.removeAll()\n"
# X401: X372 kesmeye uçuş kaydının düşmesini ekledi (`grafikUcusu = nil`); çapa onu da taşır (M1 «çapa yok»du).
STOP_YENI = ("    func stop(sahip: String? = nil) {\n" + SAHIP_DENETIM + "        isStarted = false\n" + KES +
             "        grafikUcusu = nil   // X372: kesilen isteğin bitişi gelmez — uçuş kaydı da düşer\n"
             "        if isLoading { isLoading = false }\n        if isLoadingTickers { isLoadingTickers = false }\n    }\n")
STOP_ESKI = ("    nonisolated func stop(sahip: String? = nil) {\n        Task { @MainActor [weak self] in\n"
             "            self?.isStarted = false\n            self?.cancellables.removeAll()\n        }\n    }\n")
ISTE = "            if lfaVM.badgeSlots.isEmpty { lfaVM.fetchAllBadgeSlots() }\n"   # X358 tur 13 § 8: .task'ta yeniden deneme döngüsü de var
OKUYUCU = """import SwiftUI

struct X354YeniOkuyucu: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    var body: some View { Text(lfaVM.isKeyboardEquipped ? "a" : "b") }
}
"""

MUTANTLAR = [
    # S — sahipli kesme
    ("M1 kesme eski hâline döner (nonisolated + ertelenmiş Task)", VM, STOP_YENI, STOP_ESKI, "S"),
    ("M2 sahip denetimi kalkar (her kesme son isteği siler)", VM, SAHIP_DENETIM, "", "S"),
    ("M3 sahip denetimi kesmeden sonra", VM, SAHIP_DENETIM + "        isStarted = false\n" + KES,
     "        isStarted = false\n" + KES + SAHIP_DENETIM, "S"),
    ("M4 kesilen grafik isteğinin bekleme bayrağı havada kalır", VM, "        if isLoading { isLoading = false }\n        if isLoadingTickers", "        if isLoadingTickers", "S"),
    ("M5 kesilen liste isteğinin bayrağı havada kalır (`fetchAllTickers` kapısı kilitli)", VM,
     "        if isLoadingTickers { isLoadingTickers = false }\n    }\n", "    }\n", "S"),
    ("M6 `start` sahibi yazmaz", VM, "        grafikSahibi = sahip   // X354\n", "", "S"),
    ("M7 `start` sahibi sayaçtan önce yazar", VM, "        grafikIstekNo += 1\n        grafikSahibi = sahip   // X354\n",
     "        grafikSahibi = sahip   // X354\n        grafikIstekNo += 1\n", "S"),
    ("M8 devir sahibi bırakmaz", VM, "        grafikSahibi = nil   // X354: devralan", "        // grafikSahibi = nil   // X354: devralan", "S"),
    ("M9 `start` sahip almaz", VM, "        forceRefresh: Bool = false,\n        sahip: String? = nil\n", "        forceRefresh: Bool = false\n", "S"),
    ("M10 kesme bir sonraki tura ertelenir", VM, KES, "        DispatchQueue.main.async { self.cancellables.removeAll() }\n", "S"),
    # C — çağrılar
    ("M11 Pro'nun çıkışı sahipsiz keser", PRO, "                .onDisappear {\n                    marketVM.stop(sahip: \"pro\")\n",
     "                .onDisappear {\n                    marketVM.stop()\n", "C"),
    ("M12 Pro'nun açılış isteği sahipsiz", PRO, "                        interval: selectedInterval,\n                        sahip: \"pro\"   // X354\n                    )\n                    handleRefresh",
     "                        interval: selectedInterval\n                    )\n                    handleRefresh", "C"),
    ("M13 CoinDetail Pro'nun sahibini paylaşır", DETAY, "sahip: \"coinDetay\"", "sahip: \"pro\"", "C"),
    ("M14 CoinDetail'in kesmesi başka sahip", DETAY, "marketVM.stop(sahip: \"coinDetay\")", "marketVM.stop(sahip: \"detay\")", "C"),
    # K — klavye hâli
    ("M15 Piyasa yuva hâlini istemez (soğuk «KLAVYE YOK»)", KONTROL, ISTE, "", "K"),
    ("M16 Pro şeridi yuva hâlini istemez", SERIT, "            if lfaVM.badgeSlots.isEmpty { lfaVM.fetchAllBadgeSlots() }\n", "", "K"),
    ("M17 yeni okuyucu istemeden okur", None, None, OKUYUCU, "K"),
    # E — eksen sözü
    # X401: söz ve işaretler görünen pencereden; anlamsal ölçüm `x401_grafik_emir_guard` G (swiftc), burada bağlantı.
    ("M18 eksen sözü sabit saat (pencereden bağımsız)", GRAFIK, "let xLabelFormat: Date.FormatStyle = eksenBicimi(eksen.cozunurluk)",
     "let xLabelFormat: Date.FormatStyle = .HHmm24", "E"),
    ("M19 gün adımı saat basar", GRAFIK, "    case .gun: return .ddMMM", "    case .gun: return .HHmm24", "E"),
    ("M20 ay adımı gün basar (aynı ay yinelenir)", GRAFIK, "    case .ay: return .MMMYYYY", "    case .ay: return .ddMMM", "E"),
    ("M21 işaretler pencereyi eşit böler (eski fixedTicks)", GRAFIK, "let ticks: [Date] = eksen.anlar",
     "let ticks: [Date] = fixedTicks(start: domainStart, end: domainEnd, count: 6)", "E"),
    ("M22 gün biçimi saat basar", EKSEN, "Date.FormatStyle.dateTime.day().month(.abbreviated).locale(yerel(kimlik))",
     "Date.FormatStyle.dateTime.hour().minute().locale(yerel(kimlik))", "E"),
    ("M24 X360: saat biçimi uygulama dili yerine cihaz bölgesi", GRAFIK, "        SKGrafikEksenBicimi.saat(SKEksenJS.yerel(AppLocale.paraDili))",
     "        .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)", "E"),
    # C — X358 · tur 10 delta 2: Piyasa kendi sahibiyle keser
    ("M25 Piyasa bölümü sahipsiz kurulur (stop kendi isteğini bulamaz)", MARKET,
     ',\n                    // X354 sahiplik yolu: ekrandan çıkınca yalnız kendi isteğini keser (`handleOnDisappear`)\n                    sahip: "piyasa"\n', "\n", "C"),
    ("M26 bölüm sahibi start'a iletmez", BOLUM, "            forceRefresh: true,\n            sahip: sahip\n", "            forceRefresh: true\n", "C"),
    ("M27 Piyasa bölümü Pro'nun adını alır (iki dosya tek sahip)", MARKET, '                    sahip: "piyasa"\n                )', '                    sahip: "pro"\n                )', "C"),
    ("M23 eksen sabit saat biçimi okur", GRAFIK, "AxisValueLabel { Text(verbatim: xLabelFormat.format(d)).fixedSize() }", "AxisValueLabel { Text(verbatim: Date.FormatStyle.HHmm24.format(d)) }", "E"),
    # KONTROL
    ("KONTROL kesmede yorum satırı", VM, SAHIP_DENETIM, SAHIP_DENETIM + "        // kontrol\n", None),
    ("KONTROL Pro sahibi her yerde yeniden adlanır", PRO, None, ("\"pro\"", "\"proKok\""), None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X354_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x354-mut-") as d:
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
                if eski is None:
                    a, b = yeni
                    if a not in t:
                        print(f"🔴 {ad}: çapa yok ({dosya})")
                        continue
                    p.write_text(t.replace(a, b), encoding="utf-8")
                else:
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
