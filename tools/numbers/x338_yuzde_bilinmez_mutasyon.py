#!/usr/bin/env python3
"""X338 BİLİNMEYEN YÜZDE — mutasyon koşusu (2026-11-16) · tools/numbers/x338_yuzde_bilinmez_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X338_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x338_yuzde_bilinmez_guard.py"
DEPO = "CryptoHighway/ViewModel/MarketVM/PriceStore.swift"
YOKLAMA = "CryptoHighway/Service/RealTime/PriceTickService.swift"
SAYFA = "CryptoHighway/Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift"
SATIR = "CryptoHighway/Components/CryptoMarket/FavoritesCoins.swift"
YENI_OKUYUCU = "CryptoHighway/Components/CryptoMarket/X338MutantOkuyucu.swift"

OKUYUCU = '''import SwiftUI
struct X338MutantOkuyucu: View {
    var body: some View { Text("\\(PriceStore.shared.tickers["BTC"]?.changePercent ?? 1)") }
}
'''

MUTANTLAR = [
    ("M1 WS yazarı bilinmeyeni 0 yapar (eski kusur)", DEPO,
     "eski: next[sym]?.changePercent))", "eski: next[sym]?.changePercent ?? 0))", "S"),
    ("M2 yedek yazar bilinmeyeni 0 yapar", DEPO,
     "pct: yuzde24(sym, fiyat: o.price, eski: next[sym]?.changePercent)", "pct: yuzde24(sym, fiyat: o.price, eski: next[sym]?.changePercent ?? 0)", "S"),
    ("M3 manualUpdate 0 yazar", DEPO, "let currentPct = tickers[symbol]?.changePercent ", "let currentPct = tickers[symbol]?.changePercent ?? 0 ", "S"),
    ("M4 tip zorunlu Double", DEPO, "    var changePercent: Double?\n", "    var changePercent: Double\n", "T"),
    ("M5 yuzde24 bilinmeyende 0 döner", DEPO, "return turetilen.isFinite ? turetilen : nil", "return turetilen.isFinite ? turetilen : 0", "Y"),
    ("M6 yuzde24 açılıştan türetmez", DEPO,
     "        return SK24SaatDegisim.yuzde(referans: gun24Acilis[sym], canli: fiyat, gelenYuzde: eski)\n",
     "        return eski\n", "Y"),
    ("M7 sayfa yüzdeyi okutmaz (Fun › Piyasa'da yoklama yok)", SAYFA, "            PriceTickService.shared.yuzdeleriOku()\n", "", "K"),
    ("M8 okutucu boş", YOKLAMA, "    func yuzdeleriOku() {\n        yuzdeTazele()\n    }", "    func yuzdeleriOku() {\n    }", "K"),
    ("M9 satır bilinmeyende sıfır basar", SAYFA, '} ?? "—"', '} ?? formattedPnl(0, dil: AppLocale.paraDili)', "K"),
    ("M10 «—» yeşil", SATIR, 'pnl == "—" ? Color.rdlSoluk : ', "", "K"),
    ("M11 sınıflanmamış yeni okuyucu", None, None, OKUYUCU, "S"),
    ("KONTROL yorum satırı", DEPO, "    /// X338: yüzde hiç bilinmiyorsa", "    /// X338 · kontrol: yüzde hiç bilinmiyorsa", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X338_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x338-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI_OKUYUCU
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
