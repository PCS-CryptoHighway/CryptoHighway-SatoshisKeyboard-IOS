#!/usr/bin/env python3
"""X400 PİYASA DOKUNUŞU — mutasyon koşusu (2026-11-17) · tools/numbers/x400_piyasa_dokunus_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X400_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Karne: `x400_piyasa_dokunus_karnesi.txt`.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x400_piyasa_dokunus_guard.py"
SATIR = "CryptoHighway/Components/CryptoMarket/FavoritesCoins.swift"
SAYFA = "CryptoHighway/Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift"
PIYASA = "CryptoHighway/View/Main/Market/Market.swift"
KABUK = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
YON = "CryptoHighway/Routing/MainFlowRouter.swift"
YENI_SAYFA = "CryptoHighway/Components/CryptoMarket/X400MutantSayfa.swift"
YENI_EKRAN = "CryptoHighway/View/Main/X400MutantEkran.swift"

SECIMSIZ = '''import SwiftUI
struct X400MutantSayfa: View {
    var body: some View { SearchAndFavoritesSheet(searchSelection: .constant(0), searchText: .constant("")) }
}
'''
BASLIKLI = '''import SwiftUI
struct X400MutantEkran: View {
    var body: some View { VStack { Header(pageName: "X400"); ScrollView { Text("x") } } }
}
'''
SEC_SAT = ("            Button {\n                hapticFeedback()   // üç duyu: göz + parmak (emsal Pro coin listesi)\n"
           "                onSelect()\n")
FAV_KAP = ("                                        isFavorite: true,\n                                        favoritesVM: favoritesVM,\n"
           "                                        onSelect: onSelect\n")

# (ad, [(dosya, eski, yeni)], beklenen yasa) — dosya None: yeni dosya `eski` yoluna `yeni` içerikle yazılır.
MUTANTLAR = [
    ("M1 satır seçim alanı sarmaz (eski kusur: ad · fiyat dokunuşsuz)", [(SATIR, "            secimAlani {\n", "            Group {\n")], "S"),
    ("M2 düğme seçimi çağırmaz", [(SATIR, SEC_SAT, SEC_SAT.replace("                onSelect()\n", ""))], "S"),
    ("M3 düğme varsayılan biçimde (satır mavi/soluk)", [(SATIR, "            .buttonStyle(.plain)\n", "")], "S"),
    ("M4 boşluk dokunmaz", [(SATIR, "icerik().contentShape(Rectangle())", "icerik()")], "S"),
    ("M5 seçim sessiz", [(SATIR, "                hapticFeedback()   // üç duyu: göz + parmak (emsal Pro coin listesi)\n", "")], "S"),
    ("M6 kap seçimi iletmez", [(SAYFA, "            onSelect: onSelect.map { sec in { sec(shortSymbol) } },\n", "")], "S"),
    ("M7 Favoriler sekmesi seçimsiz", [(SAYFA, FAV_KAP, FAV_KAP.replace(",\n                                        onSelect: onSelect\n", "\n"))], "S"),
    ("M8 Piyasa seçilen coini yazmaz", [(PIYASA, "vm.selectedSymbol = kisa", "_ = kisa")], "S"),
    ("M9 Piyasa seçimden sonra sayfayı açık bırakır",
     [(PIYASA, "                        vm.selectedSymbol = kisa\n                        vm.searchFavorite = false\n",
       "                        vm.selectedSymbol = kisa\n")], "S"),
    ("M10 yeni seçimsiz sayfa çağrısı", [(None, YENI_SAYFA, SECIMSIZ)], "R"),
    ("M11 tablo Piyasa'yı düşürür", [(KABUK, "        case .market: return true\n", "        case .market: return false\n")], "K"),
    ("M12 yönlendirme sabitliği yazmaz",
     [(KABUK, "                .environment(\\.skUstCubukSabit, ekran.skUstCubukSabit)\n", "")], "K"),
    ("M13 kabuk sabitliği okuyucuya geçirmez",
     [(KABUK, "kayma: kayma, ustKaymaYaz: !ustCubukSabit))", "kayma: kayma, ustKaymaYaz: true))")], "K"),
    ("M14 okuyucu itilen kanalı kapısız yazar",
     [(KABUK, "if let kayma { if ustKaymaYaz { kayma.yaz(olcu.ofset) }; return }", "if let kayma { kayma.yaz(olcu.ofset); return }")], "K"),
    ("M15 kapsülün küçülmesi düşer",
     [(KABUK, "                        NavigatorKuculmesi.skKabuk.kaydirdi(olcu.ofset)\n", "")], "K"),
    ("M16 yeni başlıklı rota tabloda yok",
     [(None, YENI_EKRAN, BASLIKLI), (YON, "            case .wallet: Wallet()", "            case .wallet: X400MutantEkran()")], "K"),
    ("KONTROL yorum satırı", [(SATIR, "// Generic yapı:", "// Generic yapı (kontrol):")], None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X400_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_kaynak(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x400-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_kaynak)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, duzen, beklenen in MUTANTLAR:
            geri: list[tuple[Path, str | None]] = []
            capa = True
            for dosya, eski, yeni in duzen:
                if dosya is None:
                    p = kopya / eski
                    geri.append((p, None))
                    p.write_text(yeni, encoding="utf-8")
                    continue
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    capa = False
                    break
                geri.append((p, t))
                p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            if capa:
                k, c = kos(kopya)
            for p, t in reversed(geri):
                if t is None:
                    p.unlink()
                else:
                    p.write_text(t, encoding="utf-8")
            if not capa:
                continue
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
