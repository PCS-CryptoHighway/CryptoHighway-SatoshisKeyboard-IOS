#!/usr/bin/env python3
"""X337 CÜZDAN ŞERİTLERİ TAM CENT — mutasyon koşusu (2026-11-16) · tools/numbers/x337_cuzdan_cent_guard.py

Nöbetin okuduğu iki dosyanın GEÇİCİ kopyası bozulur; nöbet `SK_X337_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x337_cuzdan_cent_guard.py"
MODEL = "CryptoHighway/Model/UserWallet.swift"
GORUNUM = "CryptoHighway/View/Main/Profile/ProfileSubViews/Wallet.swift"

MUTANTLAR = [
    ("M1 pay iki ondalıklı P1X'e yuvarlanır (eski gövde)", MODEL,
     "NSDecimalRound(&sonuc, &ham, 0, .down)", "NSDecimalRound(&sonuc, &ham, 2, .down)", "C1"),
    ("M2 pay en yakına yuvarlanır (tavanın üstü)", MODEL,
     "NSDecimalRound(&sonuc, &ham, 0, .down)", "NSDecimalRound(&sonuc, &ham, 0, .plain)", "C2"),
    ("M3 pay yukarı yuvarlanır", MODEL,
     "NSDecimalRound(&sonuc, &ham, 0, .down)", "NSDecimalRound(&sonuc, &ham, 0, .up)", "C2"),
    ("M4 sinyal şeridi ayrı çarpım (%90)", MODEL,
     "        totalBalanceDecimal - marketPoolAllocationDecimal\n", "        totalBalanceDecimal * 9 / 10\n", "C3"),
    ("M5 Barbell kapalıyken pazar payı kalır", MODEL,
     "    var marketPoolAllocationDecimal: Decimal {\n        guard isBarbellActive else { return 0 }\n",
     "    var marketPoolAllocationDecimal: Decimal {\n", "C5"),
    ("M6 kapanış sayfası Double paya döner", GORUNUM,
     "                    Text(P1XSymbol.dolar(pazarGosterim, dil: AppLocale.paraDili))\n                        .font(.inter(normalize(14), weight: .bold))",
     "                    Text(P1XSymbol.dolar(userVM.wallet?.marketPoolAllocation ?? 0, dil: AppLocale.paraDili))\n                        .font(.inter(normalize(14), weight: .bold))",
     "G1"),
    ("M7 şerit kaynağı Double paya döner", GORUNUM,
     "        userVM.wallet?.marketPoolAllocationDecimal ?? 0\n",
     "        Decimal(userVM.wallet?.marketPoolAllocation ?? 0)\n", "G1"),
    ("M8 üçüncü yer havuz boyu basar", GORUNUM,
     "    private var pazarGosterim: Decimal {",
     "    private var ucuncu: String { P1XSymbol.dolar(pazarGosterim, dil: AppLocale.paraDili) }\n    private var pazarGosterim: Decimal {",
     "G1"),
    ("M9 yedek tavan yuvarlamasız `× 0.1`e döner", MODEL,
     "            return NSDecimalNumber(decimal: tamP1xPayi(yuzde: Self.sunucuPazarYuzdesi)).doubleValue\n",
     "            return totalBalanceDouble * 0.1\n", "C6"),
    ("M10 yedek tavan tablo payını okur (sunucu sabit %10)", MODEL,
     "            return NSDecimalNumber(decimal: tamP1xPayi(yuzde: Self.sunucuPazarYuzdesi)).doubleValue\n",
     "            return NSDecimalNumber(decimal: marketPoolAllocationDecimal).doubleValue\n", "C6"),
    ("M11 sunucunun tavanı okunmaz", MODEL,
     "        if let sunucu = marketAvailableP1x, let v = Double(sunucu) { return v }\n", "", "C6"),
    ("M12 sunucu payı sabiti %11", MODEL,
     "    private static let sunucuPazarYuzdesi = 10\n", "    private static let sunucuPazarYuzdesi = 11\n", "C6"),
    ("M13 Barbell kapalıyken yedek tavan %10", MODEL,
     "        }\n        return totalBalanceDouble\n    }",
     "        }\n        return NSDecimalNumber(decimal: tamP1xPayi(yuzde: Self.sunucuPazarYuzdesi)).doubleValue\n    }", "C6"),
    ("KONTROL yorum satırı", MODEL, "    /// MARKET havuzu — AŞAĞI yuvarlanır", "    /// MARKET havuzu — AŞAĞI yuvarlanır · kontrol", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X337_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x337-mut-") as d:
        kopya = Path(d)
        for yol in (MODEL, GORUNUM):
            (kopya / yol).parent.mkdir(parents=True, exist_ok=True)
            (kopya / yol).write_text((KOK / yol).read_text(encoding="utf-8"), encoding="utf-8")
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:120] if c else ''}")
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
            ok = (k == 0) if beklenen is None else (k == 1 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
