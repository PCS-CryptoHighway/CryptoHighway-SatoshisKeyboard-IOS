#!/usr/bin/env python3
"""X547 DEFTER SAYFA + #539 ARALIK — mutasyon koşusu (2026-11-27) · tools/numbers/x547_defter_sayfa_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X547_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir (`TABAN` 142fd1f7d, `git show`). Depoya YAZILMAZ.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x547_defter_sayfa_guard.py"
D = "CryptoHighway/SK/Train/SKDefter.swift"
S = "CryptoHighway/SK/Train/SKDefterSunum.swift"
O = "CryptoHighway/SK/Train/SKDersOynatici.swift"
T = "CryptoHighway/SK/Train/SKTurDurumu.swift"
A = "CryptoHighway/View/Main/Activity/ActivityView.swift"
DOSYALAR = [D, S, O, T, A]
TABAN = "142fd1f7d"
IFADE = "grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler)"

MUTANTLAR = [
    ("M1 sayfa boyu 200 (fiilen hepsi)", S, "static let sayfaBoyu = 10", "static let sayfaBoyu = 200", "S"),
    ("M2 sayfa kuralı toplamı döndürür", S, "min(max(toplam, 0), max(acikSayfa, 1) * sayfaBoyu)", "max(toplam, 0)", "S"),
    ("M3 sayfa 0'da hiç tur yok", S, "max(acikSayfa, 1) * sayfaBoyu", "acikSayfa * sayfaBoyu", "S"),
    ("M4 defter bütün turları kurar", D, "ForEach(gorunen) { tur in", "ForEach(sirali) { tur in", "D"),
    ("M5 görünen sayfa kuralsız", D, "let gorunen = Array(sirali.prefix(SKDefterSunum.gorunenTurSayisi(toplam: sirali.count, acikSayfa: acikSayfa)))",
     "let gorunen = Array(sirali)", "D"),
    ("M6 tuş sayfa eklemez", D, "SKDefterDahaTusu { acikSayfa += 1 }", "SKDefterDahaTusu { }", "D"),
    ("M7 tuş hepsini açar", D, "SKDefterDahaTusu { acikSayfa += 1 }", "SKDefterDahaTusu { acikSayfa = 999 }", "D"),
    ("M8 açılış 5 sayfa", D, "@State private var acikSayfa = 1", "@State private var acikSayfa = 5", "D"),
    ("M9 tuş hiç çıkmaz", D, "if gorunen.count < sirali.count {", "if false {", "D"),
    ("M10 sayfa görünüşte sıfırlanır", D, "            SKDefterDahaTusu { acikSayfa += 1 }",
     "            SKDefterDahaTusu { acikSayfa += 1 }.onAppear { acikSayfa = 1 }", "D"),
    ("M11 kart içinde tembel yığın", D, "                VStack(alignment: .leading, spacing: normalizeHeight(8)) {\n                    ForEach(gorunen)",
     "                LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {\n                    ForEach(gorunen)", "D"),
    ("M12 eski tur üstte", D, "let sirali = turlar.sorted { $0.sira > $1.sira }", "let sirali = turlar.sorted { $0.sira < $1.sira }", "E"),
    ("M13 tuş başka söz", D, 'AppLocale.t("activity.sade.more", value: "MORE")', 'AppLocale.t("More", value: "More")', "E"),
    ("M14 tuş başka renk", D, ".foregroundStyle(Color.rdlVurgu)", ".foregroundStyle(Color.rdlSoluk)", "E"),
    ("M15 tuş dokunma tabanı yok", D, ".frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)", ".frame(maxWidth: .infinity)", "E"),
    ("M16b tuş hareketsiz açar", D, "withAnimation(RDLMotion.honest(RDLMotion.panel)) { ac() }", "ac()", "E"),
    ("M16 emsal anahtarı değişti", A, 'AppLocale.t("activity.sade.more", value: "MORE")', 'AppLocale.t("activity.sade.dahasi", value: "MORE")', "E"),
    ("M17 oynatıcı defter aralığı geçirmez", O, ",\n                     " + IFADE + ")", ")", "A"),
    ("M18 defter aralığı başka kaynaktan", O, ",\n                     " + IFADE + ")",
     ",\n                     grafikAraligi: SKTrainGrafikSunum.aralik(ders.sabitler))", "A"),
    ("M19 girdi turun aralığını yazar", D, "aralik: grafikAraligi ?? tur.aralik,", "aralik: tur.aralik,", "A"),
    ("M20 tur görünümü aralığı kullanmaz", D, "SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi)", "SKDefterTurGirdisi(tur)", "A"),
    ("M21 defter aralığı aktarmaz", D, "kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi)", "kararSuresiMs: kararSuresiMs, grafikAraligi: nil)", "A"),
    ("M22 şerit başka ifade", T, "aralik: grafikAraligi ?? tur.aralik", "aralik: tur.aralik", "A"),
    ("M23 defter dosyası okunamaz", D, None, None, "V"),
]

KONTROLLER = [
    ("K1 yorum satırı eklendi", D, "    @State private var acikSayfa = 1", "    // not: ForEach(sirali) eski hâl\n    @State private var acikSayfa = 1"),
    ("K2 tuşa haptik dışı satır", D, "            hapticFeedback()\n", "            hapticFeedback()\n            _ = 0\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], env=dict(os.environ, SK_X547_KOK=str(kok)),
                       capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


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
    sonuc: list[bool] = []
    with tempfile.TemporaryDirectory(prefix="x547-mut-") as t:
        d = Path(t)
        for f in DOSYALAR:
            (d / f).parent.mkdir(parents=True, exist_ok=True)
            (d / f).write_text((KOK / f).read_text(encoding="utf-8"), encoding="utf-8")
        yedek = {f: (d / f).read_text(encoding="utf-8") for f in DOSYALAR}

        def geri() -> None:
            for f, s in yedek.items():
                (d / f).write_text(s, encoding="utf-8")

        rc, out = kos(d)
        print(f"{'✅' if rc == 0 else '🔴'} TEMİZ kopya exit={rc}  {out.strip()[:110]}")
        sonuc.append(rc == 0)
        # M0: düzeltme geri alındı (taban dosyaları)
        for f in DOSYALAR:
            r = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{f}"], capture_output=True, text=True, timeout=30)
            (d / f).write_text(r.stdout, encoding="utf-8")
        rc, out = kos(d)
        print(f"{'✅' if rc == 1 else '🔴'} M0 düzeltme geri alındı ({TABAN}) → exit={rc}")
        sonuc.append(rc == 1)
        geri()
        for ad, dosya, eski, yeni, yasa in MUTANTLAR:
            if not bozul(d, dosya, eski, yeni):
                print(f"🔴 {ad}: çapa bulunamadı (mutasyon uygulanamadı)")
                sonuc.append(False)
                geri()
                continue
            rc, out = kos(d)
            ok = rc == 1 and (f"{yasa}: " in out or f"   {yasa}  " in out)
            print(f"{'✅' if ok else '🔴'} {ad} → exit={rc} ({yasa})  {out.splitlines()[1].strip()[:100] if len(out.splitlines()) > 1 else ''}")
            sonuc.append(ok)
            if dosya == D and eski is None:
                (d / D).write_text(yedek[D], encoding="utf-8")
            geri()
        for ad, dosya, eski, yeni in KONTROLLER:
            if not bozul(d, dosya, eski, yeni):
                print(f"🔴 {ad}: çapa bulunamadı")
                sonuc.append(False)
                geri()
                continue
            rc, out = kos(d)
            print(f"{'✅' if rc == 0 else '🔴'} {ad} → exit={rc} (kontrol)")
            sonuc.append(rc == 0)
            geri()
    print(f"TOPLAM {sum(sonuc)}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())  # keşif deseni bilerek yok: bu dosya nöbet değil
