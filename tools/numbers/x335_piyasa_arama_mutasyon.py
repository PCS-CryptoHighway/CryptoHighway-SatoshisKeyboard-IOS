#!/usr/bin/env python3
"""X335 PİYASA ARAMASI — mutasyon koşusu (2026-11-16) · tools/numbers/x335_piyasa_arama_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X335_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x335_piyasa_arama_guard.py"
VM = "CryptoHighway/ViewModel/SymbolSearchViewModel.swift"
SAYFA = "CryptoHighway/Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
YENI_OKUYUCU = "CryptoHighway/Components/CryptoMarket/X335MutantOkuyucu.swift"

OKUYUCU = '''import SwiftUI
struct X335MutantOkuyucu: View {
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    var body: some View { Text("\\(symbolSearchVM.topCoins.count)") }
}
'''

CAGRI = "        loadTopCoins()\n    }\n\n    func search"

MUTANTLAR = [
    ("M1 loadIfNeeded loadTopCoins'i çağırmaz (eski kusur)", VM, CAGRI, "    }\n\n    func search", "Y"),
    ("M2 loadTopCoins boş liste yazar", VM, "        topCoins = allSymbols\n", "        topCoins = []\n", "Y"),
    ("M3 yükleme bayrağı inmez", VM, "        topCoins = allSymbols\n        isLoadingTopCoins = false\n",
     "        topCoins = allSymbols\n", "Y"),
    ("M4 arama süzmez", VM, "            results = allSymbols.filter {", "            results = allSymbols\n            _ = allSymbols.filter {", "Y"),
    ("M5 çağrı aramaya kayar", VM, CAGRI + "(_ query: String) {",
     "    }\n\n    func search(_ query: String) {\n        loadTopCoins()", "R"),
    ("M6 sayfa açılışta yüklemez", SAYFA, "            symbolSearchVM.loadIfNeeded()\n", "", "K"),
    ("M7 «New» başka listeyi okur", SAYFA, "isSearchEmpty ? symbolSearchVM.topCoins : symbolSearchVM.results",
     "isSearchEmpty ? symbolSearchVM.allSymbols : symbolSearchVM.results", "K"),
    ("M8 sınıflanmamış yeni okuyucu", None, None, OKUYUCU, "R"),
    ("M9 Favoriler yüklenirken «favori yok» der", SAYFA, "if allFavCoins.isEmpty && favoritesVM.isLoading {",
     "if allFavCoins.isEmpty && favoritesVM.isLoading && false {", "F"),
    ("M10 Favoriler hatayı yutar", SAYFA, "EmptySearch(text: hata)", "EmptySearch(text: AppLocale.t(\"market.empty.noFavorites\"))", "F"),
    ("M11 Favoriler yüklenirken boş hâl çizer", SAYFA, "favoritesVM.isLoading {\n                            yuklemeCarki",
     "favoritesVM.isLoading {\n                            EmptySearch(text: \"\")", "F"),
    ("M12 sekme «New» geri döner", SAYFA, 'items: ["market.tab.favorites", "All"]', 'items: ["market.tab.favorites", "New"]', "S"),
    ("M13 eşleşmeyen favori araması «favori yok» der", SAYFA,
     '                            EmptySearch(text: AppLocale.t("market.empty.noMatch"))\n                                .padding(.top, normalizeHeight(24))\n                        } else {\n                            LazyVStack(spacing: normalizeHeight(8)) {\n                                ForEach(backendCoins',
     '                            EmptySearch(text: AppLocale.t("market.empty.noFavorites"))\n                                .padding(.top, normalizeHeight(24))\n                        } else {\n                            LazyVStack(spacing: normalizeHeight(8)) {\n                                ForEach(backendCoins', "S"),
    ("M14 «All» boş hâli literale döner", SAYFA,
     'EmptySearch(text: isSearchEmpty ? AppLocale.t("market.search.loading") : AppLocale.t("market.empty.noMatch"))',
     'EmptySearch(text: isSearchEmpty ? "Loading markets..." : "No results!")', "S"),
    ("M15 TR eşleşme baytı kayar", TR, '"market.empty.noMatch" = "Eşleşen yok!";', '"market.empty.noMatch" = "Eşleşen Yok!";', "S"),
    ("M16 EN yükleme ASCII üç nokta", EN, '"market.search.loading" = "Loading markets\u2026";', '"market.search.loading" = "Loading markets...";', "S"),
    ("M17 TR favoriler anahtarı düşer", TR, '"market.tab.favorites" = "Favoriler";\n', '', "S"),
    ("M18 sekme literal «Favorites»e döner", SAYFA, 'items: ["market.tab.favorites", "All"]', 'items: ["Favorites", "All"]', "S"),
    ("KONTROL yorum satırı", VM, "    // Desteklenen semboller", "    // Desteklenen semboller · kontrol", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X335_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_kaynak(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith((".swift", ".strings"))]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x335-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_kaynak)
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
