#!/usr/bin/env python3
"""X256 PRO PERF — mutasyon koşusu (2026-11-14) · tools/numbers/x256_pro_perf_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X256_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x256_pro_perf_guard.py"
ISILTI = "CryptoHighway/Components/Common/SKTikIsiltisi.swift"
DEGER = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
KART = "CryptoHighway/NewComponents/Crypto/ProCoinCard.swift"
TUCCAR = "CryptoHighway/NewComponents/Terminal/TerminalMerchantsCard.swift"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
IKON = "CryptoHighway/NewComponents/Crypto/CoinIconView.swift"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"
BOSTA = "CryptoHighway/Components/Common/SKBosta.swift"

MUTANTLAR = [
    ("M1 CoinValue fiyat ışıltısı renkli gölgeye döner", DEGER,
     "                    .skTikIsiltisi(tickColor, guc: 0.38, yaricap: normalize(6), flash: tickFlash)\n                    // X417 ölçü kopyası",
     "                    .shadow(color: tickColor.opacity(0.38 * tickFlash), radius: normalize(6))\n                    // X417 ölçü kopyası", "G"),
    ("M2 ProCoinCard ışıltısı renkli gölgeye döner", KART, ".skTikIsiltisi(tickColor, guc: 0.45, yaricap: normalize(4), flash: tickFlash)",
     ".shadow(color: tickColor.opacity(0.45 * tickFlash), radius: normalize(4))", "G"),
    ("M3 Merchants kartı ışıltısı renkli gölgeye döner", TUCCAR, ".skTikIsiltisi(tickColor, guc: 0.5, yaricap: normalize(5), flash: tickFlash)",
     ".shadow(color: tickColor.opacity(0.5 * tickFlash), radius: normalize(5))", "G"),
    ("M4 SKTikIsiltisi gölge alfasını flash ile çarpar", ISILTI, ".shadow(color: renk.opacity(guc), radius: yaricap)\n                .opacity(flash)",
     ".shadow(color: renk.opacity(guc * flash), radius: yaricap)", "G"),
    ("M5 başka ekranda tikle değişen renkli gölge doğar", IKON, "            .resizable()\n",
     "            .resizable()\n            .shadow(color: Color.brandCyan.opacity(0.4 * flash), radius: 4)\n", "G"),
    ("M6 ortam ilk turda kurulur", PRO, "            if zeminHazir {\n                FocusChamberEnvironment(phase: heaterPhase)",
     "            if true {\n                FocusChamberEnvironment(phase: heaterPhase)", "T"),
    ("M7 defter ilk turda kurulur", PRO, "                        if altHazir {\n", "                        if true || altHazir {\n", "T"),
    ("M8 kademe atlaması uyku beklemeyen async'e döner", PRO, "        SKBosta.calistir {\n            kademe += 1",
     "        DispatchQueue.main.async {\n            kademe += 1", "T"),
    ("M9 görsel ana thread'de çözülür", IKON, "            .backgroundDecode()\n", "", "D"),
    ("M10 ölçüm iskelesi repoya sızar", KOORD, "        let router = MainFlowRouter()\n",
     "        let router = MainFlowRouter()\n        _ = ProcessInfo.processInfo.arguments.contains(\"-sk_x256_sekme\")\n", "İ"),
    ("M11 CoinValue fiyat rakamı kart katmanına döner", DEGER,
     "                    .animation(.easeInOut(duration: 0.3), value: price)\n                    .skKendiKatmani()",
     "                    .animation(.easeInOut(duration: 0.3), value: price)", "K"),
    ("M12 ProCoinCard değişim rakamı kart katmanına döner", KART,
     "                            .animation(RDLMotion.honest(RDLMotion.reveal), value: dayChangePct)\n                            .skKendiKatmani()",
     "                            .animation(RDLMotion.honest(RDLMotion.reveal), value: dayChangePct)", "K"),
    ("M13 fiyat kartı ilk turda kurulur", PRO, "                        if kademe >= 1 {   // X256 kademe 1 — fiyat kartı",
     "                        if true {   // X256 kademe 1 — fiyat kartı", "T"),
    ("M14 fiyat kartı tembel yığına geri döner", PRO,
     "                    VStack(spacing: 0) {\n\n                        Color.clear.frame(height: 1).id(\"top\")",
     "                    LazyVStack(spacing: 0) {\n\n                        Color.clear.frame(height: 1).id(\"top\")", "L"),
    ("M15 SKBosta uykuyu beklemeden koşar", BOSTA, "            } else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {",
     "            } else {", "T"),
    ("M16 ortam ilk içerik kademesinde açılır", PRO, "if kademe == 3 { zeminHazir = true }", "if kademe == 1 { zeminHazir = true }", "T"),
    ("M17 beyan defterden önce çizilir", PRO, "                    if altHazir {\n                    TradingDisclaimerFooter()",
     "                    if true {\n                    TradingDisclaimerFooter()", "T"),
    ("KONTROL yorum satırı", ISILTI, "struct SKTikIsiltisi: ViewModifier {\n", "struct SKTikIsiltisi: ViewModifier {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X256_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x256-mut-") as d:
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
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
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
