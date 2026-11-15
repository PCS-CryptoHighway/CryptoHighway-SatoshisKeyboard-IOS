#!/usr/bin/env python3
"""x260b_kabuk_soz_mutasyon — x260b_kabuk_soz_guard her kusuru yakalar mı.

Bellekte mutant kurar (dosyaya yazmaz); her mutantta nöbet 🔴 vermeli.
"""
import importlib.util
import os
import sys

BURA = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("g", os.path.join(BURA, "x260b_kabuk_soz_guard.py"))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)


def degistir(kat, dil, anahtar, deger):
    yeni = {d: dict(c) for d, c in kat.items()}
    if deger is None:
        yeni[dil].pop(anahtar, None)
    else:
        yeni[dil][anahtar] = deger
    return yeni


def main():
    kat = {d: g.katalog(p) for d, p in g.KAT.items()}
    cek = g.oku(g.CEKMECE)
    temel, _ = g.denetle(kat, cek)
    if temel:
        print("🔴 taban kırmızı, mutasyon koşulmaz:", temel)
        return 1
    mutantlar = {
        "M1 F1/F2 EN FUN · FUN geri": (degistir(kat, "en", "sk.bolum.terminal.fun", "FUN · FUN"), cek),
        "M2 F1/F2 TR FUN · FUN geri": (degistir(kat, "tr", "sk.bolum.terminal.fun", "FUN · FUN"), cek),
        "M3 F1 başka bölümde tekrar": (degistir(kat, "tr", "sk.bolum.train.lessons", "TRAIN · TRAIN"), cek),
        "M4 F2 RANKED başlığı bozuldu": (degistir(kat, "en", "sk.bolum.terminal.ranked", "RANKED"), cek),
        "M5 F1 kod tek ad dalı düştü": (kat, cek.replace("dunyaAdi.buyukHarf(.kod) == secenek.etiket.buyukHarf(.kod)", "false", 1)),
        "M6 S1 TR STORE geri": (degistir(kat, "tr", "sk.bolum.store", "STORE"), cek),
        "M7 S1 EN çevrildi": (degistir(kat, "en", "sk.bolum.store", "MAĞAZA"), cek),
        "M8 S1 dayanak söz yok": (degistir(kat, "tr", "purchase.guide.a11y", "Satın alma nasıl çalışır"), cek),
        "M9 K1 TR henüz geri": (degistir(kat, "tr", "sk.terminal.kapali", "Terminal bu sunucuda henüz açık değil."), cek),
        "M10 K1 EN yet geri": (degistir(kat, "en", "sk.terminal.kapali", "The terminal is not open on this server yet."), cek),
        "M11 K1 etiket ayrıştı": (degistir(kat, "tr", "sk.m3.durum.kapali", "BU SUNUCUDA KAPALI"), cek),
        "M12 K1 cümle eksik": (degistir(kat, "en", "sk.terminal.kapali", None), cek),
    }
    yakalanan = 0
    for ad, (k, c) in mutantlar.items():
        if k == kat and c == cek:
            print(f"  ⚪ {ad}: KURULAMADI")
            continue
        bulgu, _ = g.denetle(k, c)
        if bulgu:
            yakalanan += 1
            print(f"  ✅ {ad}")
        else:
            print(f"  🔴 {ad}: yakalanmadı")
    print(f"MUTASYON {yakalanan}/{len(mutantlar)}")
    return 0 if yakalanan == len(mutantlar) else 1


# Mutasyon betiği nöbet değildir: kuyruk keşif desenini taşımaz (nobetler.sh emsali odul_seridi).
# Elle koşum:  python3 tools/i18n/x260b_kabuk_soz_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
