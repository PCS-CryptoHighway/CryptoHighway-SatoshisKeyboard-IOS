#!/usr/bin/env python3
"""x260_bildirim_konu_etiketi_mutasyon — nöbetin her denetimi kendi kusurunu yakalar mı.

Bellekte mutant kurar (dosyaya yazmaz); her mutantta nöbet 🔴 vermeli.
"""
import importlib.util
import os
import sys

BURA = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("g", os.path.join(BURA, "x260_bildirim_konu_etiketi_guard.py"))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)


def kur():
    kat = {d: g.katalog(p) for d, p in g.KAT.items()}
    cagri = {os.path.relpath(p, g.KOK): g.oku(p) for p in g.CAGRI}
    return g.oku(g.TUR), cagri, kat


def main():
    tur, cagri, kat = kur()
    temel, _, _ = g.denetle(tur, cagri, kat)
    if temel:
        print("🔴 taban kırmızı, mutasyon koşulmaz:", temel)
        return 1
    ilk = sorted(cagri)[0]
    mutantlar = {
        "M1 B1 ham item.topic geri": (tur, {**cagri, ilk: cagri[ilk].replace("NotificationType.satirEtiketi(item.topic)", "item.topic", 1)}, kat),
        "M2 B2 trade anahtarı düştü": (tur.replace('metin = AppLocale.t("settings.notif.topic.trade")', 'metin = "Trade"', 1), cagri, kat),
        "M3 B2 signal anahtarı düştü": (tur.replace('metin = AppLocale.t("notif.topic.signal")', 'metin = "SIGNAL"', 1), cagri, kat),
        "M4 B3 TR değeri EN": (tur, cagri, {**kat, "tr": {**kat["tr"], "settings.notif.topic.system": kat["en"]["settings.notif.topic.system"]}}),
        "M5 B3 TR anahtarı yok": (tur, cagri, {**kat, "tr": {k: v for k, v in kat["tr"].items() if k != "settings.notif.topic.social"}}),
        "M6 B4 .kod büyütme": (tur.replace("return metin.buyukHarf(.dil)", "return metin.buyukHarf(.kod)", 1), cagri, kat),
        "M7 B2 fonksiyon adı değişti": (tur.replace("static func satirEtiketi(", "static func etiket(", 1), cagri, kat),
    }
    yakalanan = 0
    for ad, (t, c, k) in mutantlar.items():
        if t == tur and c == cagri and k == kat:
            print(f"  ⚪ {ad}: KURULAMADI")
            continue
        kirmizi, _, _ = g.denetle(t, c, k)
        if kirmizi:
            yakalanan += 1
            print(f"  ✅ {ad}")
        else:
            print(f"  🔴 {ad}: yakalanmadı")
    print(f"MUTASYON {yakalanan}/{len(mutantlar)}")
    return 0 if yakalanan == len(mutantlar) else 1


# Mutasyon betiği nöbet değildir: kuyruk keşif desenini taşımaz (nobetler.sh emsali odul_seridi).
# Elle koşum:  python3 tools/i18n/x260_bildirim_konu_etiketi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
