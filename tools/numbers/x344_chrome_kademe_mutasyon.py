#!/usr/bin/env python3
"""X344 CHROME KADEME — mutasyon koşusu (2026-11-16) · tools/numbers/x344_chrome_kademe_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X344_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x344_chrome_kademe_guard.py"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
AYAR = "CryptoHighway/View/Main/Settings/Settings.swift"
LIDER = "CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift"
LAZER = "CryptoHighway/View/Main/Game/LFALaserView.swift"

CUBUK_DALI = "                    if skCubukIcerikte {\n                        SKCamCubuk(dunya: .pro, etkinCip: \"PRO\")"
SERIT_DALI = "                    if !skKabukIcinde {\n                        // X60 · ⓘ başlığın kardeşi (bindirme seri dilimini örtüyordu).\n                        HeaderView(avatarUrl:"
K1 = "                    if kademe >= 1 {   // X256 kademe 1 — başlık + coin kartı\n"
PRO_CUBUK = "                        SKCamCubuk(dunya: .pro, etkinCip: \"PRO\")\n"
PRO_CUBUK_BLOK = ("                    if skCubukIcerikte {\n" + PRO_CUBUK +
                  "                            // X97 #4 (X60-C #3 emsali, aynı ölçü): çubuk öteki dünyalardan 9,1 pt aşağıdaydı,\n"
                  "                            // sekme değişince zıplıyordu. İşaret ilk çocuk kalır, çubuk payı geri alır.\n"
                  "                            .padding(.top, -Self.tepeIsaretiPayi)\n"
                  "                    }\n")

# (ad, dosya, [(eski, yeni), …], beklenen yasa)
MUTANTLAR = [
    ("M1 çubuk + ray 1. kademeye geri döner (aday 79c36e7e'nin hâli)", PRO,
     [(CUBUK_DALI, "                    if kademe >= 1 {\n" + CUBUK_DALI),
      (K1, "                    }\n" + K1)], "P"),
    ("M2 yalnız SK çubuğu kademe bloğuna sarılır", PRO,
     [(PRO_CUBUK_BLOK, "                    if kademe >= 1 {\n" + PRO_CUBUK_BLOK + "                    }\n")], "P"),
    ("M3 Classic üst şeridi kademe bloğuna sarılır", PRO,
     [(SERIT_DALI, "                    if kademe >= 1 {\n" + SERIT_DALI),
      ("                            .padding(.top, -Self.tepeIsaretiPayi)\n                    }\n\n" + K1,
       "                            .padding(.top, -Self.tepeIsaretiPayi)\n                    }\n                    }\n\n" + K1)], "P"),
    ("M4 çubuk ortam bayrağına bağlanır (3. kademe)", PRO,
     [(PRO_CUBUK_BLOK, "                    if zeminHazir {\n" + PRO_CUBUK_BLOK + "                    }\n")], "P"),
    ("M5 çubuk defter bayrağına bağlanır (son kademe)", PRO,
     [(PRO_CUBUK_BLOK, "                    if altHazir {\n" + PRO_CUBUK_BLOK + "                    }\n")], "P"),
    ("M6 çubuk grafik bayrağına bağlanır", PRO,
     [(PRO_CUBUK_BLOK, "                    if proGrafikHazir {\n" + PRO_CUBUK_BLOK + "                    }\n")], "P"),
    ("M7 çubuk kademe eşiği başka yazımla (`kademe > 0`)", PRO,
     [(PRO_CUBUK_BLOK, "                    if kademe > 0 {\n" + PRO_CUBUK_BLOK + "                    }\n")], "P"),
    ("M8 çubuk koşulun içine çekilir (`if skCubukIcerikte, kademe >= 1`)", PRO,
     [("                    if skCubukIcerikte {\n" + PRO_CUBUK, "                    if skCubukIcerikte, kademe >= 1 {\n" + PRO_CUBUK)], "P"),
    ("M9 çubuk Pro kökünden silinir", PRO, [(PRO_CUBUK_BLOK, "")], "P"),
    ("M10 çubuk içeriğin ALTINA iner (ilk kademe bloğundan sonra)", PRO,
     [(PRO_CUBUK_BLOK, ""),
      ("                    }   // X256 kademe 1\n\n                    // X256 — fiyat kartı, aksiyonlar",
       "                    }   // X256 kademe 1\n" + PRO_CUBUK_BLOK + "\n                    // X256 — fiyat kartı, aksiyonlar")], "P"),
    ("M11 çubuk tepe işaretinin önüne geçer", PRO,
     [(PRO_CUBUK_BLOK, ""),
      ("                    Color.clear.frame(height: 1).id(Self.sayfaTepesi)\n",
       PRO_CUBUK_BLOK + "                    Color.clear.frame(height: 1).id(Self.sayfaTepesi)\n")], "P"),
    ("M12 çubuk dalı koşulsuz çizilir (kabuk inset'iyle çift çubuk)", PRO,
     [("                    if skCubukIcerikte {\n" + PRO_CUBUK, "                    if true {\n" + PRO_CUBUK)], "P"),
    ("M13 başlık + coin kartı 0. kademeye çekilir (X256'nın kazanımı gider)", PRO,
     [(K1, "                    if true {   // X256 kademe 1 — başlık + coin kartı\n")], "P"),
    ("M14 ikinci bir Pro çubuğu kademe bloğunda doğar", PRO,
     [(K1, K1 + "                    if skCubukIcerikte { SKCamCubuk(dunya: .pro, etkinCip: \"PRO\") }\n")], "P"),
    ("M15 rol: Ayarlar'ın üst şeridi kademe bloğuna girer", AYAR,
     [("                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n\n                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n",
       "                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? \"\")\n")], "R"),
    ("M16 rol: Ayarlar'ın kıvrım altı bloğunda SK çubuğu doğar", AYAR,
     [("                if kademe >= 2 {   // X277 kademe 2 — kıvrımın altı\n",
       "                if kademe >= 2 {   // X277 kademe 2 — kıvrımın altı\n                SKCamCubuk(dunya: .pro, etkinCip: nil)\n")], "R"),
    ("M17 rol: sıralama sayfasının çubuğu kademeye bağlanır", LIDER,
     [("                    if skCubukIcerikte {\n                        SKCamCubuk(dunya: skSeciliDunya, etkinCip: nil)\n                    }\n",
       "                    if kademe >= 1 {\n                    if skCubukIcerikte {\n                        SKCamCubuk(dunya: skSeciliDunya, etkinCip: nil)\n                    }\n                    }\n")], "R"),
    ("M18 rol: yapışkan içerik kabı (çubuk + ray + kart) kademeye bağlanır", LAZER,
     [("                    LFAYapiskanIcerik(mod: .laser) {", "                    if kademe >= 1 { EmptyView() }\n                    if kademe >= 1 { LFAYapiskanIcerik(mod: .laser) { EmptyView() } }\n                    LFAYapiskanIcerik(mod: .laser) {")], "R"),
    ("M19 rol: ray satırı tek başına kademeli blokta", AYAR,
     [("                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n",
       "                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n                VStack { SKRaySatiri(dunya: .pro, etkinCip: nil) }\n")], "R"),
    ("KONTROL yorum satırı (kademe bloğunun içinde çubuğu ANAN yorum)", PRO,
     [(K1, K1 + "                    // kontrol: SKCamCubuk(dunya: .pro, etkinCip: \"PRO\") artık bu bloğun dışında\n")], None),
    ("KONTROL dize içinde ayraç + çubuk adı", AYAR,
     [("                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n",
       "                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları\n                let _ = \"} SKCamCubuk \\(1 + 1) {\"\n")], None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X344_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x344-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, degisimler, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            eksik = [e for e, _ in degisimler if t.count(e) != 1]
            if eksik:
                print(f"🔴 {ad}: çapa yok ya da tek değil ({dosya}): {eksik[0][:70]!r}")
                continue
            y = t
            for eski, yeni in degisimler:
                y = y.replace(eski, yeni, 1)
            p.write_text(y, encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
