#!/usr/bin/env python3
"""x281_acilan_tur_mutasyon — x281_acilan_tur_guard her kusuru yakalar mı.

Bellekte mutant kurar (dosyaya yazmaz); her mutantta nöbet 🔴 vermeli. Taban: ölçüm izi yok sayılır (A5 ayrı mutant).
"""
import importlib.util
import os
import sys

BURA = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("g", os.path.join(BURA, "x281_acilan_tur_guard.py"))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)


def main():
    oyn, mod = g.oku(g.OYN), g.oku(g.MOD)
    temel = g.denetle(oyn, mod, []) + g.saf_kos(oyn)
    if temel:
        print("🔴 taban kırmızı, mutasyon koşulmaz:", temel)
        return 1

    def o(a, b):
        return (oyn.replace(a, b, 1), mod, [])

    def m(a, b):
        return (oyn, mod.replace(a, b, 1), [])

    mutantlar = {
        "M1 A1 çağrı düştü (eski: yalnız GET)": o("            acilanTuruYaz(tur, seferId: s.id)\n", ""),
        "M2 A1 çağrı GET'ten sonra": o("            acilanTuruYaz(tur, seferId: s.id)\n            await tazele(s.id)\n",
                                       "            await tazele(s.id)\n            acilanTuruYaz(tur, seferId: s.id)\n"),
        "M3 A1 kararVer de yazar": o("            kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)\n",
                                     "            kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)\n            acilanTuruYaz(tur, seferId: s.id)\n"),
        "M4 A2 sefer kimliği denetlenmez": o("guard let s = sefer, s.id == seferId, s.durum == .acik,", "guard let s = sefer, s.durum == .acik,"),
        "M5 A2 biten sefere ekler": o("guard let s = sefer, s.id == seferId, s.durum == .acik,", "guard let s = sefer, s.id == seferId,"),
        "M6 A2 bitmiş tur da yazılır": o("bitti: tur.durum.bittiMi) else { return }", "bitti: false) else { return }"),
        "M7 A2 X162 sırası atlandı": o('        sira.basla("sefer")\n        let guncel', "        let guncel"),
        "M8 A2 reveal ikinci yerde": o("            RDLMotion.akici(RDLMotion.reveal) { sefer = s }\n        } catch {\n            let h = SKTrainHatasi.sinifla(error)\n            hataYaz(h, .sefer)",
                                       "            RDLMotion.akici(RDLMotion.reveal) { sefer = guncel }\n        } catch {\n            let h = SKTrainHatasi.sinifla(error)\n            hataYaz(h, .sefer)"),
        "M9 A3 kopya alan kaybeder (araKarne)": m("karne: karne, araKarne: araKarne,", "karne: karne, araKarne: nil,"),
        "M10 A3 kopya eski turları yazar": m("turlar: yeniTurlar,", "turlar: turlar,"),
        "M11 A3 turlar var oldu": m("    let turlar: [SKTrainTurDTO]\n", "    var turlar: [SKTrainTurDTO]\n"),
        "M12 A4 bitmiş tur eklenir": o("guard !bitti, !turlar.contains", "guard !turlar.contains"),
        "M13 A4 listede olan yeniden eklenir": o("guard !bitti, !turlar.contains(where: { $0.id == yeni.id }) else", "guard !bitti else"),
        "M14 A4 başa ekler (sıra bozulur)": o("return turlar + [yeni]", "return [yeni] + turlar"),
        "M15 A5 ölçüm damgası kaldı": (oyn, mod, ["CryptoHighway/SK/Train/SKDersOynatici.swift"]),
    }
    yakalanan = 0
    for ad, (m_oyn, m_mod, m_iz) in mutantlar.items():
        if m_oyn == oyn and m_mod == mod and not m_iz:
            print(f"  ⚪ {ad}: KURULAMADI")
            continue
        bulgu = g.denetle(m_oyn, m_mod, m_iz)
        if m_oyn != oyn:
            bulgu += g.saf_kos(m_oyn)
        if bulgu:
            yakalanan += 1
            print(f"  ✅ {ad}")
        else:
            print(f"  🔴 {ad}: yakalanmadı")
    print(f"MUTASYON {yakalanan}/{len(mutantlar)}")
    return 0 if yakalanan == len(mutantlar) else 1


# Mutasyon betiği nöbet değildir: kuyruk keşif desenini taşımaz (nobetler.sh emsali odul_seridi).
# Elle koşum:  python3 tools/numbers/x281_acilan_tur_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
