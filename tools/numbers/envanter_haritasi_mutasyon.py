#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ENVANTER HARİTASI MUTASYON KOŞUCUSU (2026-09-10)

Her mutasyon KENDİ yasasını kırar; KONTROL hiçbirini kırmaz.
Nöbet: tools/numbers/envanter_haritasi_guard.py

═══ 🔴 YEDEK ÖNCE DİSKE ══════════════════════════════════════════════════════
`finally` ÖLDÜRÜLEN süreçte KOŞMAZ. Dokunulan dosyaların orijinali, tek bir
mutasyon uygulanmadan ÖNCE `reports/envanter-haritasi-mutasyon-<tarih>/orijinal/`
altına yazılır. Süreç ortada ölürse `--kurtar` geri koyar; koşucu her
açılışında önce "ortada kalmış mutasyon var mı" diye sorar.

Her mutasyon DERLENEBİLİR bir değişikliktir (tip bozan mutasyon kanıt değil):
  MH1 `.notr` dalı `Color.brandGold` döner            → Y5
  MH2 `Array(kart.kanallar.reversed())`                → Y6
  MH3 `.frame(minHeight: 32, …)`                       → Y10
  MH4 kanal adı `"LFA Drop"` literalinden              → Y2
  MH5 `// harita.oku()`                                → Y11
  MH6 `withAnimation(.easeInOut(duration: 0.3)) {…}`   → Y9
  MH7 `"RANK_SLICES"`                                  → Y3
  MH8 `enYedek` "NOT HELD" → "NOT OWNED"               → Y8
  KONTROL mantra cümlesi değişir                       → yeşil KALIR

Kullanım:
    python3 tools/numbers/envanter_haritasi_mutasyon.py          # tümü
    python3 tools/numbers/envanter_haritasi_mutasyon.py --kurtar # yarım kalanı geri koy
"""
from __future__ import annotations

import subprocess
import sys
from datetime import date
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
NOBET = IOS_KOK / "tools/numbers/envanter_haritasi_guard.py"

KART = IOS_KOK / "CryptoHighway/Components/Inventory/HaritaKarti.swift"
METIN = IOS_KOK / "CryptoHighway/Components/Inventory/HaritaMetin.swift"
MODEL = IOS_KOK / "CryptoHighway/Model/EnvanterHaritasi.swift"
LISTE = IOS_KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift"

DOKUNULAN = (KART, METIN, MODEL, LISTE)

YEDEK_KOK = IOS_KOK / "reports" / f"envanter-haritasi-mutasyon-{date.today().isoformat()}"
ORIJINAL = YEDEK_KOK / "orijinal"

# (ad, yasa, dosya, eski, yeni)
MUTASYONLAR = [
    (
        "MH1", "Y5 (kazanılan ≠ satın alınan)", KART,
        # #518: 63c4faf89 (T5 tema rolleri) nötr metin rengi `colorTextDark` → `rdlMetin`; kural Y5 aynı dal.
        "        case .notr:      return Color.rdlMetin.dimmed()\n",
        "        case .notr:      return Color.brandGold\n",
    ),
    (
        "MH2", "Y6 (sıra sunucunundur)", KART,
        "HaritaBolumuHesap.katlanan(kart.kanallar, acik: acik)",
        "HaritaBolumuHesap.katlanan(Array(kart.kanallar.reversed()), acik: acik)",
    ),
    (
        "MH3", "Y10 (hedef 44)", KART,
        "        .frame(minHeight: 44, alignment: .leading)\n        .contentShape(Rectangle())",
        "        .frame(minHeight: 32, alignment: .leading)\n        .contentShape(Rectangle())",
    ),
    (
        "MH4", "Y2 (kanal metni sunucunun)", KART,
        "        let ham = HaritaDil.tr ? kanal.adTr : kanal.ad\n",
        '        let ham = "LFA Drop"\n',
    ),
    (
        "MH5", "Y11 (ölü harita yok)", LISTE,
        "            harita.oku()\n",
        "            // harita.oku()\n",
    ),
    (
        "MH6", "Y9 (ölçülmemiş hareket girmez)", KART,
        "            hapticFeedback()\n            acik.toggle()\n",
        "            hapticFeedback()\n            withAnimation(.easeInOut(duration: 0.3)) { acik.toggle() }\n",
    ),
    (
        "MH7", "Y3 (iki birlik aynada)", MODEL,
        'case rankSlice       = "RANK_SLICE"',
        'case rankSlice       = "RANK_SLICES"',
    ),
    (
        "MH8", "Y8 (metin aynası)", METIN,
        '        "harita.card.unheld": "NOT HELD",\n',
        '        "harita.card.unheld": "NOT OWNED",\n',
    ),
]

# Çapa KOD bağlamı taşır (yorum satırı eşleşemez) — koken_muhru dersi.
KONTROL = (
    "KONTROL", "hiçbiri", METIN,
    'static let MANTRA_YURUYUS = "THE ROAD IS NAMED. THE WALK IS YOURS."',
    'static let MANTRA_YURUYUS = "THE ROAD IS NAMED. THE STEPS ARE YOURS."',
)


def nobeti_kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(IOS_KOK))
    return p.returncode, (p.stdout + p.stderr).strip()


def yedekle() -> None:
    ORIJINAL.mkdir(parents=True, exist_ok=True)
    for yol in DOKUNULAN:
        (ORIJINAL / yol.name).write_text(yol.read_text(encoding="utf-8"), encoding="utf-8")


def geri_koy() -> None:
    for yol in DOKUNULAN:
        yedek = ORIJINAL / yol.name
        if yedek.is_file():
            yol.write_text(yedek.read_text(encoding="utf-8"), encoding="utf-8")


def kirli_mi() -> bool:
    if not ORIJINAL.is_dir():
        return False
    for yol in DOKUNULAN:
        yedek = ORIJINAL / yol.name
        if yedek.is_file() and yedek.read_text(encoding="utf-8") != yol.read_text(encoding="utf-8"):
            return True
    return False


def main() -> int:
    if "--kurtar" in sys.argv:
        if not ORIJINAL.is_dir():
            print(f"🔴 yedek yok: {ORIJINAL}")
            return 1
        geri_koy()
        print(f"✅ kaynak geri kondu: {ORIJINAL}")
        return 0

    if kirli_mi():
        print("🔴 YARIM KALMIŞ MUTASYON — kaynak yedekten farklı.")
        print(f"   Geri koy: python3 {Path(__file__).name} --kurtar")
        return 1

    kod, cikti = nobeti_kos()
    if kod != 0:
        print("🔴 M0 KIRMIZI — mutasyon koşulmadan önce taban yeşil OLMALI.")
        print(cikti)
        return 1

    satirlar = [f"ENVANTER HARİTASI — MUTASYON KARNESİ ({date.today().isoformat()})", ""]
    satirlar.append(f"M0 (taban)  → ✅ yeşil · {cikti.splitlines()[0]}")
    satirlar.append("")

    yedekle()
    basarisiz = 0

    for ad, yasa, yol, eski, yeni in [*MUTASYONLAR, KONTROL]:
        kaynak = yol.read_text(encoding="utf-8")
        if kaynak.count(eski) != 1:
            satirlar.append(f"{ad} → 🔴 UYGULANAMADI: çapa {kaynak.count(eski)} kez geçiyor ({yol.name})")
            satirlar.append("      (sıfırıncı soru: mutasyon gerçekten uygulandı mı?)")
            basarisiz += 1
            continue

        yol.write_text(kaynak.replace(eski, yeni, 1), encoding="utf-8")
        kod, cikti = nobeti_kos()
        geri_koy()

        kontrol_mu = ad == "KONTROL"
        beklenen = 0 if kontrol_mu else 1
        tamam = kod == beklenen

        if kontrol_mu:
            satirlar.append(f"{ad} ({yasa}) → {'✅' if tamam else '🔴'} nöbet {'yeşil KALDI' if kod == 0 else 'kırmızı yandı'}")
            satirlar.append("      mantra cümlesi değişti — hiçbir yasa kırılmadı, nöbet metne değil KURALA bakıyor")
        else:
            ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("·")),
                       cikti.splitlines()[0] if cikti else "")
            satirlar.append(f"{ad} {yasa} → {'✅' if tamam else '🔴'} nöbet {'KIRMIZI' if kod else 'yeşil kaldı'}")
            satirlar.append(f"      {ilk}")

        if not tamam:
            basarisiz += 1
        satirlar.append("")

    kod, cikti = nobeti_kos()
    satirlar.append(f"M0 (geri koyma sonrası) → {'✅ yeşil' if kod == 0 else '🔴 KIRMIZI — kaynak geri konmadı!'}")
    if kod != 0:
        basarisiz += 1
        satirlar.append(cikti)

    karne = "\n".join(satirlar)
    YEDEK_KOK.mkdir(parents=True, exist_ok=True)
    (YEDEK_KOK / "karne.txt").write_text(karne + "\n", encoding="utf-8")
    print(karne)
    print(f"\nyedek + karne: {YEDEK_KOK}")

    if basarisiz:
        print(f"\n🔴 {basarisiz} mutasyon beklendiği gibi davranmadı.")
        return 1
    print(f"\n✅ {len(MUTASYONLAR)} mutasyon + 1 kontrol — hepsi beklendiği gibi.")
    return 0


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR;
# `tools/nobetler.sh` deseni taşıyan her .py dosyasını nöbet sayıp PARALEL
# koşar ve bu betik öteki nöbetlerin okuduğu ağacı oyardı.
# Elle koşum:  python3 tools/numbers/envanter_haritasi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
