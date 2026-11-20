#!/usr/bin/env python3
"""x283_ders_basligi_mutasyon — x283_ders_basligi_guard her kusuru yakalar mı (bellekte mutant; dosyaya yazmaz)."""
import importlib.util
import os
import sys

BURA = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("g", os.path.join(BURA, "x283_ders_basligi_guard.py"))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)


def main():
    k = {a: g.oku(a) for a in g.DOSYA}
    if g.denetle(k):
        print("🔴 taban kırmızı, mutasyon koşulmaz:", g.denetle(k))
        return 1

    def m(ad, a, b):
        return {**k, ad: k[ad].replace(a, b, 1)}

    mutantlar = {
        "M1 kart başlığı yine rozetli": m("kart", "SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true) {", "SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true, rozet: turRozeti) {"),
        "M2 kartta rozet satırı yok": m("kart", "                HStack(spacing: normalizeWidth(8)) {\n                    turRozeti\n                    Spacer(minLength: 0)\n                }\n", ""),
        "M3 oynatıcı başlığı yine rozetli": m("oyn", "SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true) {",
                                              "SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true, rozet: SKRozet(metin: ders.kart.tur.metin)) {"),
        "M4 oynatıcıda rozet satırı yok": m("oyn", "                    SKRozet(metin: ders.kart.tur.metin, renk: .rdlAmber, bicim: .cerceve)\n", ""),
        "M5 kök emsali bozuldu": m("kok", "SKRozet(metin: Self.turAdi(d.tur), renk: .rdlAmber)", "SKRozet(metin: Self.turAdi(d.tur), renk: .rdlSoluk)"),
        "M6 ölçer rozetli ölçer": m("olc", "SKYuzeyKarti(baslik: d.baslik, bilgi: SKDersOynatici.bilgiKimligi(d.id)) { EmptyView() }",
                                    "SKYuzeyKarti(baslik: d.baslik, bilgi: SKDersOynatici.bilgiKimligi(d.id), rozet: SKRozet(metin: d.tur.metin)) { EmptyView() }"),
        "M7 ölçer DEBUG dışı": m("olc", "#if DEBUG\n", ""),
    }
    yakalanan = 0
    for ad, mk in mutantlar.items():
        if mk == k:
            print(f"  ⚪ {ad}: KURULAMADI")
            continue
        if g.denetle(mk):
            yakalanan += 1
            print(f"  ✅ {ad}")
        else:
            print(f"  🔴 {ad}: yakalanmadı")
    print(f"MUTASYON {yakalanan}/{len(mutantlar)}")
    return 0 if yakalanan == len(mutantlar) else 1


# Mutasyon betiği nöbet değildir: kuyruk keşif desenini taşımaz (nobetler.sh emsali odul_seridi).
# Elle koşum:  python3 tools/numbers/x283_ders_basligi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
