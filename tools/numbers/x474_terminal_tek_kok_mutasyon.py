#!/usr/bin/env python3
"""X474 TERMINAL TEK KÖK — mutasyon koşusu (2026-11-23) · tools/numbers/x474_terminal_tek_kok_guard.py

Nöbetin okuduğu Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X474_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir
(`SKDunyaKoku` + `SKTerminalKoku` taban 5168837ea'daki iki-dal düzeni, `git show` ile). Depoya YAZILMAZ.
Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x474_terminal_tek_kok_guard.py"
DUNYA = "CryptoHighway/SK/Kabuk/SKDunyaKoku.swift"
TERM = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
ROZET = "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift"
AMB = "CryptoHighway/Utils/AmbientBreath.swift"
LEGEND = "CryptoHighway/SK/Ekranlar/SKLegendKoku.swift"
EMIR = "CryptoHighway/SK/Terminal/SKEmirPaneli.swift"
DOSYALAR = [DUNYA, TERM, ROZET, AMB, LEGEND, EMIR]
KOT = '.task(id: "\\(durum.kotasyonAnahtari)|\\(mod.rawValue)|\\(servis.acik == true)") { await kotasyonIste() }'
TABAN = "5168837ea"

DAL = "        case (.terminal, let deger) where SKMod(rawValue: deger) != nil:\n"
KUR = "            SKTerminalKoku(mod: SKMod(rawValue: deger) ?? .fun)\n"
AJAN = "                ajanAcik = yeni == .fun\n"
TEPE = "                withTransaction(t) { okuyucu.scrollTo(Self.tepe, anchor: .top) }\n            }\n            .onChange(of: tekrarBasis)"

MUTANTLAR = [
    ("M1 ranked için ayrı dal geri", DUNYA, DAL + KUR,
     '        case (.terminal, "ranked"):\n            SKTerminalKoku(mod: .ranked)\n' + DAL + KUR, "T1"),
    ("M2 fun için literal dal (tek kurulumla)", DUNYA, DAL, '        case (.terminal, "fun"):\n' + DAL, "T2"),
    ("M3 tek dal kaldırıldı", DUNYA, DAL, '        case (.terminal, _):\n', "T2"),
    ("M4 mod değişimi gözlenmiyor", TERM, ".onChange(of: mod) { _, yeni in", ".onChange(of: tepeye) { _, yeni in", "T3"),
    ("M5 SK·AI paneli moda göre kurulmuyor", TERM, AJAN, "                _ = yeni\n", "T3"),
    ("M6 tepeye dönüş yok", TERM, TEPE,
     "                _ = t\n            }\n            .onChange(of: tekrarBasis)", "T3"),
    ("M7 init doğuşu değişti", TERM, "_ajanAcik = State(initialValue: mod == .fun)",
     "_ajanAcik = State(initialValue: true)", "T4"),
    ("M8 Ranked kulvarı silindi", TERM, "                    if mod == .ranked { SKKulvarPaneli().id(Self.kulvar) }\n",
     "", "T4"),
    ("M9 rozet anahtarı değişti", ROZET, 'var nabizAnahtari = "sk.terminal.canli"',
     'var nabizAnahtari = "sk.terminal.canli.\\(UUID())"', "T5"),
    ("M10 assert gevşetildi", AMB, "(activeKeys[key] ?? 0) <= 1,", "(activeKeys[key] ?? 0) <= 2,", "T5"),
    ("M11 başka dosyada ikinci kök", LEGEND, "struct SKLegendKoku: View {",
     "struct SKLegendKoku: View {\n    var x: some View { SKTerminalKoku(mod: .fun) }", "T1"),
    ("M13 kotasyon görevinden mod çıktı (RET hâli)", EMIR, KOT,
     '.task(id: "\\(durum.kotasyonAnahtari)|\\(servis.acik == true)") { await kotasyonIste() }', "T6"),
    ("M14 mod değişimi kotasyonu düşürmüyor", TERM, "                durum.kotasyonDustu()\n", "", "T6"),
    ("M15 mod değişimi kotasyon bandını silmiyor", TERM, "                durum.kotasyonBandiniSil()\n", "", "T6"),
    ("M16 moda bağlı görünümde modsuz ikinci görev", EMIR, KOT,
     KOT + '\n        .task(id: "\\(durum.sembol)") { await kotasyonIste() }', "T6"),
    ("M17 moda bağlı görünümde çıplak görev", EMIR, KOT, KOT + "\n        .task { await kotasyonIste() }", "T6"),
    ("M18 SKEmirPaneli okunamaz", EMIR, None, None, "V1"),
    ("M12 SKDunyaKoku okunamaz", DUNYA, None, None, "V1"),
]

KONTROLLER = [
    ("K1 eski dal yorumda anılır", DUNYA, DAL, '        // case (.terminal, "fun"): eski iki dal\n' + DAL),
    ("K2 kurulum satırında ek boşluk", DUNYA, KUR, KUR.replace(".fun)", ".fun)  ")),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X474_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski: str | None, yeni: str | None) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    sonuc = []
    with tempfile.TemporaryDirectory(prefix="x474-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        sonuc.append(("K0 temiz kopya yeşil", rc == 0, f"rc={rc}"))

        # M0 — düzeltme geri alınır: tabandaki iki dosya.
        m0 = Path(t) / "m0"
        kopya(m0)
        try:
            for dosya in (DUNYA, TERM):
                eski = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{dosya}"], capture_output=True,
                                      text=True, timeout=30, check=True).stdout
                (m0 / dosya).write_text(eski, encoding="utf-8")
            rc, out = kos(m0)
            sonuc.append(("M0 düzeltme geri alındı (taban iki dal)", rc == 1 and "🔴 T1" in out and "🔴 T3" in out,
                          f"rc={rc}"))
        except (subprocess.SubprocessError, OSError) as e:
            sonuc.append(("M0 düzeltme geri alındı (taban iki dal)", False, f"taban okunamadı: {e}"))

        for i, (ad, dosya, eski_, yeni) in enumerate((m[0], m[1], m[2], m[3]) for m in MUTANTLAR):
            beklenen = MUTANTLAR[i][4]
            d = Path(t) / f"m{i + 1}"
            kopya(d)
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, out = kos(d)
            isaret = "⚪ V1" if beklenen == "V1" else f"🔴 {beklenen}"
            hedef_rc = 2 if beklenen == "V1" else 1
            sonuc.append((ad, rc == hedef_rc and isaret in out, f"rc={rc}"))

        for ad, dosya, eski_, yeni in KONTROLLER:
            d = Path(t) / ("k" + ad[1])
            kopya(d)
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, _ = kos(d)
            sonuc.append((ad, rc == 0, f"rc={rc}"))

    ok = sum(1 for _, b, _ in sonuc if b)
    for ad, b, n in sonuc:
        print(f"  {'✓' if b else '✕'} {ad} ({n})", flush=True)
    print(f"X474 mutasyon: {ok}/{len(sonuc)}")
    return 0 if ok == len(sonuc) else 1


# Nöbet keşif desenini taşımaz (kuyruk iki satır; emsal odul_seridi_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
