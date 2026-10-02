#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KÖKEN MÜHRÜ MUTASYON KOŞUCUSU (2026-09-10)

Her mutasyon KENDİ yasasını kırar; KONTROL hiçbirini kırmaz.
Nöbet: tools/numbers/koken_muhru_guard.py

═══ 🔴 YEDEK ÖNCE DİSKE ══════════════════════════════════════════════════════
`finally` ÖLDÜRÜLEN süreçte KOŞMAZ. Bu yüzden dosyaların orijinali, tek bir
mutasyon uygulanmadan ÖNCE `reports/koken-muhru-mutasyon-<tarih>/orijinal/`
altına yazılır. Süreç ortada ölürse kaynak oradan elle geri konur — ve
koşucu her açılışında önce "ortada kalmış mutasyon var mı" diye sorar.

Kullanım:
    python3 tools/numbers/koken_muhru_mutasyon.py          # tümü
    python3 tools/numbers/koken_muhru_mutasyon.py --kurtar # yarım kalanı geri koy
"""
from __future__ import annotations

import subprocess
import sys
from datetime import date
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
NOBET = IOS_KOK / "tools/numbers/koken_muhru_guard.py"

MUHUR = IOS_KOK / "CryptoHighway/Components/Inventory/KokenMuhru.swift"
SATIR = IOS_KOK / "CryptoHighway/Components/Inventory/InventoryPageItem.swift"

DOKUNULAN = (MUHUR, SATIR)

YEDEK_KOK = IOS_KOK / "reports" / f"koken-muhru-mutasyon-{date.today().isoformat()}"
ORIJINAL = YEDEK_KOK / "orijinal"

# (ad, yasa, dosya, eski, yeni)
MUTASYONLAR = [
    (
        "MB1", "YASA-2 (kafes tek yerde)", MUHUR,
        "KazanimIzi.coz(acquisition).rozetBasar",
        '(acquisition ?? "").hasPrefix("EARNED_")',
    ),
    (
        "MB2", "YASA-5 (iç içe düğme yok)", MUHUR,
        ".accessibilityLabel(Text(sesliSoz))",
        ".onTapGesture { }",
    ),
    (
        "MB3", "YASA-4 (ölü mühür yok)", SATIR,
        "                        KokenMuhru(acquisition: acquisition)",
        "                        // KokenMuhru(acquisition: acquisition)",
    ),
    (
        "MB4", "YASA-6 (sessiz delik yok)", SATIR,
        "if KokenMuhru.gorunur(acquisition) {",
        "if acquisition != nil {",
    ),
    (
        "MB5", "YASA-7 (aile çapası canlı)", MUHUR,
        ":: acquisition: targetItem.acquisition",
        ":: acquisition: targetItem.acquisitionYOK",
    ),
    (
        "MB6", "YASA-3 (satın alan aşağılanmaz)", MUHUR,
        # çapa 2026-10-02: mühür metni `Color.brandGold` → `Color.rdlAltinMetin` (okunur altın)
        ".foregroundStyle(Color.rdlAltinMetin)",
        ".foregroundStyle(Color.rdlAltinMetin).strikethrough()",
    ),
]

# 🔴 ÇAPA BİR YORUMA DA UYUYORDU (2026-09-10).
# Eski çapa çıplak mantra dizesiydi ve dosyada İKİ kez geçiyor: `:17` bir
# BAŞLIK YORUMU, `:135` gerçek sabit. Koşucu "çapa 2 kez geçiyor" deyip
# kontrolü UYGULAYAMADI — yani altı mutasyon ısırdığı hâlde kapının GENEL
# ALARM olmadığı kanıtlanmadan kaldı. Kontrolsüz bir mutasyon karnesi yarım
# bir karnedir: kırmızıyı gösterir, YEŞİLİN anlamını göstermez.
# Çapa artık KOD BAĞLAMINI taşıyor; yorum satırı eşleşemez.
KONTROL = (
    "KONTROL", "hiçbiri", MUHUR,
    'MANTRA_AILE = "TWO OF THE SAME NAME. ONLY ONE CARRIES THE RECORD."',
    'MANTRA_AILE = "TWO OF ONE NAME. ONE OF THEM REMEMBERS THE ROAD."',
)


def nobeti_kos() -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(IOS_KOK)
    )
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
    """Yedek diskte VAR ve kaynaktan FARKLI ise: yarım kalmış mutasyon."""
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
        print(f"   Geri koy: python3 {NOBET.parent / 'koken_muhru_mutasyon.py'} --kurtar")
        return 1

    kod, cikti = nobeti_kos()
    if kod != 0:
        print("🔴 M0 KIRMIZI — mutasyon koşulmadan önce taban yeşil OLMALI.")
        print(cikti)
        return 1

    satirlar = [f"KÖKEN MÜHRÜ — MUTASYON KARNESİ ({date.today().isoformat()})", ""]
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
            satirlar.append("      mantra metni değişti — hiçbir yasa kırılmadı, nöbet metne değil KURALA bakıyor")
        else:
            ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("·")), cikti.splitlines()[0] if cikti else "")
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


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI (2026-09-10): bu betik KAYNAĞI
# DEĞİŞTİRİR; `tools/nobetler.sh` deseni taşıyan her .py dosyasını nöbet
# sayıp PARALEL koşar ve bu betik öteki nöbetlerin okuduğu ağacı oyardı
# (TestFlight 347 kapısı: EN sözlüğü mutasyondayken 0 anahtar okundu).
# nobetler.sh artık `*_mutasyon.py` deseni taşırsa KIRMIZI yanar.
# Elle koşum:  python3 tools/numbers/koken_muhru_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
