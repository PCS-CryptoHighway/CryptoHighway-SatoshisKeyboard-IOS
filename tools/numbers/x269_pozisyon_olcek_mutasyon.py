#!/usr/bin/env python3
"""x269_pozisyon_olcek_mutasyon — x269_pozisyon_olcek_guard her kusuru yakalar mı.

Bellekte mutant kurar (dosyaya yazmaz); her mutantta nöbet 🔴 vermeli.
"""
import importlib.util
import os
import sys

BURA = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("g", os.path.join(BURA, "x269_pozisyon_olcek_guard.py"))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)

TERM = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
DUEL = "CryptoHighway/SK/Arena/SKArenaDuelEkrani.swift"
ROY = "CryptoHighway/SK/Arena/SKArenaRoyaleEkrani.swift"
LSA = "CryptoHighway/SK/Lsa/SKLsaEkrani.swift"
P02 = "CryptoHighway/SK/Train/SKP02Parcalari.swift"


def main():
    ch = g.oku(g.CH)
    sk = g.kaynaklar()
    temel, _, _ = g.denetle(ch, sk)
    if temel:
        print("🔴 taban kırmızı, mutasyon koşulmaz:", temel)
        return 1

    def c(a, b):
        return (ch.replace(a, b, 1), sk)

    def s(yol, a, b):
        return (ch, {**sk, yol: sk[yol].replace(a, b, 1)})

    mutantlar = {
        "M1 P1 varsayılan false": c("    var olcegeGirer = true\n", "    var olcegeGirer = false\n"),
        "M2 P1 bayrak yok": c("    var olcegeGirer = true\n", ""),
        "M3 P2 süzgeç düştü (544-b eski)": c("olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))", "olcegiKapsa(istenen.map(\\.fiyat))"),
        "M4 P3 çizim süzüldü": c("            for spec in istenen {\n", "            for spec in istenen where spec.olcegeGirer {\n"),
        "M5 P3 secenekler gizler": c("lineVisible: true, axisLabelVisible: eksenEtiketi", "lineVisible: olcegeGirer, axisLabelVisible: eksenEtiketi"),
        "M6 P4 Terminal LIQ geri": s(TERM, 'value: "LIQ"), olcegeGirer: false))', 'value: "LIQ")))'),
        "M7 P4 Terminal TRAIL geri": s(TERM, 'baslik: "TRAIL", olcegeGirer: false))', 'baslik: "TRAIL"))'),
        "M8 P4 Terminal TP geri": s(TERM, 'baslik: "TP", olcegeGirer: false)) }', 'baslik: "TP")) }'),
        "M9 P4 Düello LIQ geri": s(DUEL, 'value: "LIQ"), olcegeGirer: false),', 'value: "LIQ")),'),
        "M10 P4 Royale ENTRY geri": s(ROY, 'value: "ENTRY"), olcegeGirer: false),', 'value: "ENTRY")),'),
        "M11 P4 LSA LIQ geri": s(LSA, 'value: "LIQ"), olcegeGirer: false))', 'value: "LIQ")))'),
        "M12 P4 pozisyon çizgisi kayboldu": s(LSA, 'id: "lsa.entry"', 'id: "lsa.giris"'),
        "M13 P5 Train çizgisi ölçekten çıktı": s(P02, "stil: .kesik, baslik: AppLocale.t($0.2))", "stil: .kesik, baslik: AppLocale.t($0.2), olcegeGirer: false)"),
        "M14 P5 form TP ölçekten çıktı": s(TERM, 'stil: .kesik, baslik: "TP"))\n', 'stil: .kesik, baslik: "TP", olcegeGirer: false))\n'),
        "M15 P6 oran en düşük merkezde (eski)": c("guard let seri = anaSeri, let c = c0 else", "guard let seri = anaSeri, let c = merkezler.min() else"),
        "M16 P6 ölçek dışı merkez karışır": c("return gecerli(olcekte).min() ?? gecerli(olcekDisi).min()", "return (gecerli(olcekte) + gecerli(olcekDisi)).min()"),
        "M17 P6 sonsuz fiyat merkez olur": c("{ $0.filter { $0.isFinite && $0 > 0 } }", "{ $0.filter { $0 > 0 } }"),
        "M18 P6 ölçek dışı yedek düştü": c("return gecerli(olcekte).min() ?? gecerli(olcekDisi).min()", "return gecerli(olcekte).min()"),
        "M19 P6 çağrı ölçek dışını ölçekte sayar": c("olcekte: [canli].compactMap { $0 } + etiketli.filter(\\.olcegeGirer).map(\\.fiyat)", "olcekte: [canli].compactMap { $0 } + etiketli.map(\\.fiyat)"),
    }
    yakalanan = 0
    for ad, (m_ch, m_sk) in mutantlar.items():
        if m_ch == ch and m_sk == sk:
            print(f"  ⚪ {ad}: KURULAMADI")
            continue
        bulgu, _, _ = g.denetle(m_ch, m_sk)
        if m_ch != ch:
            bulgu += g.saf_kos(m_ch)[0]
        if bulgu:
            yakalanan += 1
            print(f"  ✅ {ad}")
        else:
            print(f"  🔴 {ad}: yakalanmadı")
    print(f"MUTASYON {yakalanan}/{len(mutantlar)}")
    return 0 if yakalanan == len(mutantlar) else 1


# Mutasyon betiği nöbet değildir: kuyruk keşif desenini taşımaz (nobetler.sh emsali odul_seridi).
# Elle koşum:  python3 tools/numbers/x269_pozisyon_olcek_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
