#!/usr/bin/env python3
"""X482 HAP ANLIK — mutasyon koşusu (2026-11-23) · tools/numbers/x482_hap_anlik_guard.py

Nöbetin okuduğu Swift dosyasının GEÇİCİ kopyası bozulur; nöbet `SK_X482_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir
(`SKRaySatiri` taban 2a4d4c9c6, `git show` ile). Depoya YAZILMAZ. Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x482_hap_anlik_guard.py"
RAY = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
DOSYALAR = [RAY]
TABAN = "2a4d4c9c6"

HAFIF = "        withTransaction(t) { hapSecimi = anahtar }\n"
IPTAL = "        hapUygulama?.cancel()\n"
UYKU = "            try? await Task.sleep(for: Self.hapErteleme)\n"
GUARD = "            guard !Task.isCancelled else { return }\n"
UYGULA = "            pilUygula(anahtar)\n"
SIFIR = "            hapSecimi = nil\n"
ANIM = "                        .transaction { $0.animation = nil }\n"

MUTANTLAR = [
    ("M1 hap yine kabuğun değerini çiziyor", RAY, "let secili = secenek.anahtar == gorunenPil",
     "let secili = secenek.anahtar == pilDegeri", "H1"),
    ("M2 gorunenPil yerel seçimi yok sayıyor", RAY, "private var gorunenPil: String { hapSecimi ?? pilDegeri }",
     "private var gorunenPil: String { pilDegeri }", "H1"),
    ("M3 hafif seçim yazılmıyor", RAY, HAFIF, "        _ = t\n", "H2"),
    ("M4 hafif seçim animasyonlu", RAY, "        t.disablesAnimations = true\n", "", "H2"),
    ("M5 ağır yarı dokunuşun karesinde (doğrudan)", RAY, IPTAL, IPTAL + "        pilUygula(anahtar)\n", "H2"),
    ("M6 durum.sec doğrudan pilSec'te", RAY, HAFIF, HAFIF + "        durum.sec(dunya, anahtar)\n", "H2"),
    ("M7 önceki bekleyen iptal edilmiyor", RAY, IPTAL, "", "H3"),
    ("M8 bekleme yok", RAY, UYKU, "", "H3"),
    ("M9 iptal edilen görev düşmüyor", RAY, GUARD, "", "H3"),
    ("M10 yerel seçim uygulamadan önce düşüyor", RAY, UYGULA + "            // Kabuk artık",
     "            hapSecimi = nil\n" + UYGULA + "            // Kabuk artık", "H3"),
    ("M11 uygulama çağrılmıyor", RAY, UYGULA, "", "H3"),
    ("M12 rayın köküne gidiş silindi", RAY, "        if let ilk = dunya.ray(anahtar).first {\n            cipGit(ilk)\n        }\n",
     "", "H4"),
    ("M13 Pro piyasa dalı silindi", RAY, "            durum.sec(.pro, anahtar)\n            return\n", "            return\n",
     "H4"),
    ("M14 seçim animasyonu geri", RAY, ANIM, "", "H5"),
    ("M15 erteleme uzadı", RAY, ".milliseconds(80)", ".milliseconds(900)", "H5"),
    ("M17 çip seçimi animasyonu geri", RAY, "                .transaction { $0.animation = nil }\n        }\n        .buttonStyle(.plain)\n        .disabled(!hazir)",
     "        }\n        .buttonStyle(.plain)\n        .disabled(!hazir)", "H5"),
    ("M16 SKRaySatiri okunamaz", RAY, None, None, "V1"),
]

KONTROLLER = [
    ("K1 eski çağrı yorumda anılır", RAY, IPTAL, IPTAL + "        // eskiden: durum.sec(dunya, anahtar) doğrudan\n"),
    ("K2 erteleme sınırda", RAY, ".milliseconds(80)", ".milliseconds(150)"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X482_KOK=str(kok))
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
    with tempfile.TemporaryDirectory(prefix="x482-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        sonuc.append(("K0 temiz kopya yeşil", rc == 0, f"rc={rc}"))

        # M0 — düzeltme geri alınır: tabandaki `SKRaySatiri`.
        m0 = Path(t) / "m0"
        kopya(m0)
        try:
            eski = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{RAY}"], capture_output=True,
                                  text=True, timeout=30, check=True).stdout
            (m0 / RAY).write_text(eski, encoding="utf-8")
            rc, out = kos(m0)
            # Tabanda `pilUygula` yok: gövde bulunamaz → ölçülemedi (yeşil sayılmaz).
            sonuc.append(("M0 düzeltme geri alındı (taban 2a4d4c9c6)", rc != 0, f"rc={rc}"))
        except (subprocess.SubprocessError, OSError) as e:
            sonuc.append(("M0 düzeltme geri alındı (taban 2a4d4c9c6)", False, f"taban okunamadı: {e}"))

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
    print(f"X482 mutasyon: {ok}/{len(sonuc)}")
    return 0 if ok == len(sonuc) else 1


# Nöbet keşif desenini taşımaz (kuyruk iki satır; emsal odul_seridi_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
