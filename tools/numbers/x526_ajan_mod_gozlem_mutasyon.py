#!/usr/bin/env python3
"""X526 AJAN MOD GÖZLEMİ — mutasyon koşusu (2026-11-26) · tools/numbers/x526_ajan_mod_gozlem_guard.py

Nöbetin okuduğu üç Swift dosyasının GEÇİCİ kopyası bozulur; nöbet `SK_X526_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir
(üç dosya taban 75ab249bb, `git show` ile). Depoya YAZILMAZ. Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x526_ajan_mod_gozlem_guard.py"
DUNYA = "CryptoHighway/SK/Terminal/SKAjanDunyasi.swift"
DURUM = "CryptoHighway/SK/Kabuk/SKKabukDurumu.swift"
AJAN = "CryptoHighway/SK/Terminal/SKAjanDurumu.swift"
DOSYALAR = [DUNYA, DURUM, AJAN]
TABAN = "75ab249bb"

GOZLEM = "    @ObservedObject private var dilim = SKKabukDilimi.mod\n"
PANEL = "        SKAjanPaneli(mod: dilim.mod, tamEkran: true, acik: .constant(true))\n"
KOK_KULLANIM = "                    SKAjanDunyaPaneli()\n"
DILIM = "    static let mod: SKKabukDilimi = SKKabukDilimi(SKKabukDurumu.ortak.$mod)\n"
TEK = "    var mod: SKMod { SKKabukDurumu.ortak.mod }\n"
MOD_YAZ = "            mod = SKMod(rawValue: deger) ?? mod\n"
TERMINAL_DAL = "        } else if dunya == .terminal {\n"
SEC_BAS = "    func sec(_ dunya: SKDunya, _ deger: String) {\n"
SEC_GOVDE = (SEC_BAS + "        guard dunya.pil(proCoin: proCoin).secenekler.contains(where: { $0.anahtar == deger }) else { return }\n"
             "        // Pil rayı değiştirir ve o rayın KÖKÜNE gider (M0 `pill click`):\n"
             "        // eski rayın açık çipi yeni rayda yoktur, seçim düşer.\n"
             "        rayCipi[dunya] = nil\n"
             "        if dunya == .pro {\n"
             "            // Piyasa seçimi: coin değişmez, Pro o coinin öteki piyasasını okur.\n"
             "            if proPiyasa != deger { proPiyasa = deger }\n"
             + TERMINAL_DAL + MOD_YAZ)
UC = '"' * 3  # üç tırnak kaynakta yazılmaz (kod-suz.awk docstring sayar, #527)
SEC_SON = "            yaz(dunya, deger)\n        }\n    }\n"
AJAN_SEC = "            SKKabukDurumu.ortak.sec(.terminal, hedef.rawValue)\n"

MUTANTLAR = [
    ("M1 panel yine gözlemsiz okuyor", DUNYA, PANEL,
     "        SKAjanPaneli(mod: SKKabukDurumu.ortak.mod, tamEkran: true, acik: .constant(true))\n", "A1"),
    ("M2 kök paneli gözlemsiz kuruyor (eski satır)", DUNYA, KOK_KULLANIM,
     "                    SKAjanPaneli(mod: SKKabukDurumu.ortak.mod, tamEkran: true, acik: .constant(true))\n", "A1"),
    ("M3 panel sabit modla kuruluyor", DUNYA, PANEL,
     "        SKAjanPaneli(mod: .fun, tamEkran: true, acik: .constant(true))\n", "A1"),
    ("M4 yaprak dilim gözlemiyor (düz değişken)", DUNYA, GOZLEM, "    private var dilim = SKKabukDilimi.mod\n", "A2"),
    ("M5 yaprak bütün kabuğu gözlüyor", DUNYA, GOZLEM,
     GOZLEM + "    @ObservedObject private var durum = SKKabukDurumu.ortak\n", "A2"),
    ("M6 yaprak terminal dünya dilimini gözlüyor", DUNYA, GOZLEM,
     "    @ObservedObject private var dilim = SKKabukDilimi.dunya(.terminal)\n", "A2"),
    ("M7 yaprak silindi, kök kullanmıyor", DUNYA, KOK_KULLANIM, "", "A2"),
    ("M8 yaprak tam ekran değil", DUNYA, PANEL, "        SKAjanPaneli(mod: dilim.mod, tamEkran: false, acik: .constant(true))\n", "A2"),
    ("M9 kök kendisi gözlüyor", DUNYA, "    @Environment(\\.skTepeye) private var tepeye\n",
     "    @Environment(\\.skTepeye) private var tepeye\n    @ObservedObject private var dilim = SKKabukDilimi.mod\n", "A3"),
    ("M10 kök paneli kendisi kuruyor (dilimle)", DUNYA, KOK_KULLANIM,
     KOK_KULLANIM + "                    SKAjanPaneli(mod: dilim.mod, tamEkran: true, acik: .constant(true))\n", "A3"),
    ("M11 mod dilimi başka alanı izliyor", DURUM, DILIM,
     "    static let mod: SKKabukDilimi = SKKabukDilimi(SKKabukDurumu.ortak.$proPiyasa)\n", "A4"),
    ("M12 mod dilimi silindi", DURUM, DILIM, "", "A4"),
    ("M13 dilimin mod alanı sabit", DURUM, TEK, "    var mod: SKMod { .fun }\n", "A4"),
    ("M14 ajan modu başka dünyaya yazıyor", AJAN, AJAN_SEC,
     "            SKKabukDurumu.ortak.sec(.signal, hedef.rawValue)\n", "A5"),
    ("M15 SKAjanDunyasi okunamaz", DUNYA, None, None, "V1"),
    ("M16 uygula bulunamaz", AJAN, "    private func uygula(", "    private func uygulaX(", "V1"),
    ("M17 sec(.terminal) mod yazımı silindi (#530)", DURUM, MOD_YAZ, "", "A6"),
    ("M18 sec mod yazımı blok yorumda", DURUM, MOD_YAZ, "            /* mod = SKMod(rawValue: deger) ?? mod */\n", "A6"),
    ("M19 sec mod yazımı satır yorumunda", DURUM, MOD_YAZ, "            // mod = SKMod(rawValue: deger) ?? mod\n", "A6"),
    ("M20 sec terminal dalı başka alana yazıyor", DURUM, MOD_YAZ, "            altPil[dunya] = deger\n", "A6"),
    ("M21 sec terminal dalı silindi (else'e düşer)", DURUM, TERMINAL_DAL + MOD_YAZ, "", "A6"),
    ("M22 sec modu sabit yazıyor", DURUM, MOD_YAZ, "            mod = .fun\n", "A6"),
    ("M23 ajan .mod eyleminin sec çağrısı silindi (#530)", AJAN, AJAN_SEC, "", "A5"),
    ("M24 sec bulunamaz", DURUM, "    func sec(_ dunya: SKDunya, _ deger: String) {",
     "    func secX(_ dunya: SKDunya, _ deger: String) {", "V1"),
    ("M25 satır silindi, gövdede dalı taşıyan dize (#530 denetçi)", DURUM, MOD_YAZ,
     '            let _ = "} else if dunya == .terminal { mod = SKMod(rawValue: deger) ?? mod }"\n', "A6"),
    ("M26 satır silindi, önde blok yorumda eski sec (#530 denetçi)", DURUM, SEC_GOVDE,
     "    /*\n" + SEC_BAS + "        if x {\n        } else if dunya == .terminal {\n" + MOD_YAZ + "        }\n    }\n    */\n"
     + SEC_GOVDE.replace(MOD_YAZ, ""), "A6"),
    ("M27 satır silindi, gövdede ham dizede dal", DURUM, MOD_YAZ,
     '            let _ = #"} else if dunya == .terminal { mod = SKMod(rawValue: deger) ?? mod }"#\n', "A6"),
    ("M28 dal sonunda mod üzerine yazılıyor", DURUM, SEC_SON,
     "            yaz(dunya, deger)\n        }\n        if dunya == .terminal { mod = .fun }\n    }\n", "A6"),
    ("M29 sec başında return", DURUM, SEC_BAS, SEC_BAS + "        return\n", "A6"),
    ("M30 ikinci sec tanımı", DURUM, SEC_BAS, "    func sec(_ dunya: SKDunya, _ deger: String) { _ = 0 }\n" + SEC_BAS, "A6"),
]

KONTROLLER = [
    ("K1 eski okuma yorumda anılır", DUNYA, GOZLEM,
     "    // eskiden: SKAjanPaneli(mod: SKKabukDurumu.ortak.mod, …)\n" + GOZLEM),
    ("K2 yaprak ek erişim taşır", DUNYA, PANEL, PANEL.replace("        SKAjanPaneli", "        let _ = dilim.mod\n        return SKAjanPaneli")),
    ("K3 sec mod yazımı satır sonu yorumu taşır", DURUM, MOD_YAZ, "            mod = SKMod(rawValue: deger) ?? mod // ajan + pil\n"),
    ("K4 sec mod yazımı ayrı blok yorumla anılır", DURUM, MOD_YAZ, "            /* ajan + pil */\n" + MOD_YAZ),
    ("K5 sec önünde iç içe yorum + araya koymalı dize (süslü ayraçlarla)", DURUM, SEC_BAS,
     '    /* dış /* iç } */ { */\n    private var _k5: String { "\\(1 == 1 ? "}" : "{") \\("(") }" }\n' + SEC_BAS),
    ("K6 sec önünde ham ve çok satırlı dize (tırnak + süslü)", DURUM, SEC_BAS,
     '    private var _k6: String { ##"a "# } { b"## + #"\\(x) " }"# }\n'
     "    private var _k6b: String {\n        " + UC + "\n        } { \" \\\\ {\n        " + UC + "\n    }\n" + SEC_BAS),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X526_KOK=str(kok))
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
    with tempfile.TemporaryDirectory(prefix="x526-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        sonuc.append(("K0 temiz kopya yeşil", rc == 0, f"rc={rc}"))

        m0 = Path(t) / "m0"
        kopya(m0)
        try:
            for d in DOSYALAR:
                eski = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{d}"], capture_output=True,
                                      text=True, timeout=30, check=True).stdout
                (m0 / d).write_text(eski, encoding="utf-8")
            rc, out = kos(m0)
            sonuc.append((f"M0 düzeltme geri alındı (taban {TABAN})",
                          rc == 1 and all(f"🔴 {k}" in out for k in ("A1", "A2", "A3", "A4")), f"rc={rc}"))
        except (subprocess.SubprocessError, OSError) as e:
            sonuc.append((f"M0 düzeltme geri alındı (taban {TABAN})", False, f"taban okunamadı: {e}"))

        for i, (ad, dosya, eski_, yeni, beklenen) in enumerate(MUTANTLAR):
            d = Path(t) / f"m{i + 1}"
            kopya(d)
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, out = kos(d)
            isaret = "⚪ V1" if beklenen == "V1" else f"🔴 {beklenen}"
            hedef_rc = 2 if beklenen == "V1" else 1
            sonuc.append((ad, rc == hedef_rc and isaret in out, f"rc={rc}"))

        for j, (ad, dosya, eski_, yeni) in enumerate(KONTROLLER):
            d = Path(t) / f"k{j + 1}"
            kopya(d)
            if not bozul(d, dosya, eski_, yeni):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, _ = kos(d)
            sonuc.append((ad, rc == 0, f"rc={rc}"))

    ok = sum(1 for _, b, _ in sonuc if b)
    for ad, b, n in sonuc:
        print(f"  {'✓' if b else '✕'} {ad} ({n})", flush=True)
    print(f"X526 mutasyon: {ok}/{len(sonuc)}")
    return 0 if ok == len(sonuc) else 1


# Nöbet keşif desenini taşımaz (kuyruk iki satır; emsal odul_seridi_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
