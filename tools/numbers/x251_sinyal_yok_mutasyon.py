#!/usr/bin/env python3
"""X251 «SİNYAL YOK» HATA DEĞİLDİR — mutasyon koşusu (2026-11-14) · tools/numbers/x251_sinyal_yok_guard.py

İlgili Swift + Localizable dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X251_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya
YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x251_sinyal_yok_guard.py"
VM = "CryptoHighway/ViewModel/SignalViewModel.swift"
EK = "CryptoHighway/View/Main/Signal/Signal.swift"
OL = "CryptoHighway/Components/Signal/Probabilities.swift"
TR = "CryptoHighway/Components/Signal/TrendChart.swift"
EN_S = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR_S = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
DOSYALAR = (VM, EK, OL, TR, EN_S, TR_S)

MUTANTLAR = [
    # Y1 · üç hâl
    ("M1 sinyalYokMu her sunucu hatasında true", VM, "if case APIError.server(status: 404, message: _) = error { return true }",
     "if case APIError.server(status: _, message: _) = error { return true }", "Y1"),
    ("M2 hata dalı 404'ü ayırmaz", VM, "                    if Self.sinyalYokMu(error) {", "                    if false {", "Y1"),
    ("M3 sinyal yok dalı eski sinyali bırakır", VM, "                        self.signalData = nil\n", "", "Y1"),
    ("M4 sinyal yok dalı hata da yazar", VM, "                        self.signalYok = true\n",
     "                        self.signalYok = true\n                        self.signalError = \"x\"\n", "Y1"),
    ("M5 gerçek hata signalYok'u sıfırlamaz", VM, "                    self.signalYok = false\n", "", "Y1"),
    ("M6 değer gelince signalYok kalır", VM, "                self?.signalYok = false\n", "", "Y1"),
    ("M7 sinyalYokMu 5xx'i de sayar", VM, "        if case APIError.server(status: 404, message: _) = error { return true }\n",
     "        if case APIError.server(status: 404, message: _) = error { return true }\n        if case APIError.server(status: 500, message: _) = error { return true }\n", "Y1"),
    # Y2 · sunum
    ("M8 sinyal yok dalı yok", EK, "                } else if signalVM.signalYok {", "                } else if false {", "Y2"),
    ("M9 sinyal yok dalı hata kırmızısı", EK, "                        action: { onOpenMarket() }\n                    )",
     "                        action: { onOpenMarket() },\n                        isError: true\n                    )", "Y2"),
    ("M10 sinyal yok dalı BİLİNMİYOR", EK, "                        title: AppLocale.t(\"No signals yet\"),",
     "                        title: ZeroLaw.unknown,", "Y2"),
    ("M11 uydurma söz", EK, "                        title: AppLocale.t(\"No signals yet\"),",
     "                        title: AppLocale.t(\"signal.none.today\"),", "Y2"),
    ("M12 sinyal yok dalı RE-READ", EK, "                        subtitle: AppLocale.t(\"signal.current.empty.reason\"),\n",
     "                        subtitle: AppLocale.t(\"signal.current.empty.reason\"),\n                        retry: { signalVM.getCurrentSignal(forceRefresh: true) },\n", "Y2"),
    # Y3 · söz mevcut
    ("M13 TR söz yok", TR_S, "\"No signals yet\" = \"Henüz sinyal yok\";\n", "", "Y3"),
    ("M14 EN söz yok", EN_S, "\"No signals yet\" = \"No signals yet\";\n", "", "Y3"),
    # Y4 · sayı/hüküm
    ("M15 makro hüküm yine ?? 0", OL, "Text(verbatim: Self.makroHukmu(signalVM.signalData?.mtpiValue))",
     "Text(LocalizedStringKey(Self.macroVerdictKey(signalVM.signalData?.mtpiValue ?? 0)))", "Y4"),
    ("M16 MTPI yine sıfır", OL, "Text(verbatim: Self.endeksMetni(signalVM.signalData?.mtpiValue))",
     "Text(\"\\(formattedPrice(mtpi, dil: AppLocale.paraDili))\")", "Y4"),
    ("M17 LTPI ?? 0", OL, "Text(verbatim: Self.endeksMetni(signalVM.signalData?.ltpiValue))",
     "Text(verbatim: Self.endeksMetni(signalVM.signalData?.ltpiValue ?? 0))", "Y4"),
    ("M18 veriYok sıfır", OL, "    static let veriYok = \"—\"", "    static let veriYok = \"0\"", "Y4"),
    ("M19 endeksMetni nil'de 0 basar", OL, "        guard let deger else { return veriYok }",
     "        guard let deger else { return formattedPrice(0, dil: AppLocale.paraDili) }", "Y4"),
    # Y5 · iğne
    ("M20 trend ?? 0", EK, "TrendChart(trendValue: signalVM.signalData?.trendValue)",
     "TrendChart(trendValue: signalVM.signalData?.trendValue ?? 0)", "Y5"),
    ("M21 dolgu koşulsuz", TR, "            if let trendValue {\n", "            let trendValue = trendValue ?? 0\n            do {\n", "Y5"),
    # V1
    ("M22 VM yok", VM, None, None, "V1"),
    ("M23 sinyalYokMu adı değişir", VM, "static func sinyalYokMu(", "static func yokMu(", "V1"),
]

KONTROLLER = [
    ("K1 yorumda ?? 0", OL, "    static let veriYok = \"—\"\n",
     "    static let veriYok = \"—\"\n    // eski: Text(LocalizedStringKey(Self.macroVerdictKey(x ?? 0)))\n"),
    ("K2 renk hesabında ?? 0 (metin değil)", OL, "                    let mtpi = signalVM.signalData?.mtpiValue ?? 0\n                    HStack {",
     "                    let mtpi = signalVM.signalData?.mtpiValue ?? 0\n                    let _ = mtpi\n                    HStack {"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X251_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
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
    with tempfile.TemporaryDirectory(prefix="x251-mut-") as t:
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
    print(f"X251 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
