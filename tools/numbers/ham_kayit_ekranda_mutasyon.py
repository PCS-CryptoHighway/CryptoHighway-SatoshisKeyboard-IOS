#!/usr/bin/env python3
"""
HAM KAYIT EKRANDA — mutasyon karnesi (A5, 2026-09-15).

⚠ Bu dosya nöbet keşif desenini KULLANMAZ (koşucu nöbet değildir).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/ham_kayit_ekranda_guard.py"
AGAC = KOK / "CryptoHighway"
CIPA = AGAC / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
HEDEF = AGAC / "View/Main/Market/Market.swift"
CAPA = "struct Market: View {"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


# ═══ A · NÖBETİN KENDİ YASALARI ═════════════════════════════════════════
YASALAR = [
    ("alan-sozlugu-daralt",
     # Blok 306: çıpa `rawValue` hattına taşındı → daraltma o hattı da söker.
     '|enumName|rawValue|identifier)"',
     '|zzzenumName|zzzrawValue|zzzidentifier)"',
     "KIRMIZI", "vakum: bilinen ham bağlamayı GERÇEK dosyada arar"),

    ("mandal-gevset",
     "TABAN = 4", "TABAN = 999",
     "YESIL", "KONTROL: mandal gevşetmek sayıyı gizler — nöbet susar"),

    ("donusturucu-korlugu",
     r'Text\(\s*([A-Za-z_][\w.?!\[\]]*\.',
     r'Text\(\s*[^)]*?([A-Za-z_][\w.?!\[\]]*\.',
     "KIRMIZI", "dönüştürücülü çağrı ham sayılırsa vakum susmaz"),
]


# ═══ B · AĞACA ENJEKTE EDİLEN KUSURLAR ══════════════════════════════════
def _enjekte(govde: str) -> tuple[int, str]:
    ham = HEDEF.read_text(encoding="utf-8")
    if CAPA not in ham:
        raise RuntimeError("çıpa yok: " + CAPA)
    HEDEF.write_text(ham.replace(CAPA, CAPA + govde, 1), encoding="utf-8")
    try:
        return kos()
    finally:
        HEDEF.write_text(ham, encoding="utf-8")


HAM_BAGLAMA = """
    private var mutasyonHamKayit: some View { Text(order.status) }
"""
DONUSTURULMUS = """
    private var mutasyonCevrili: some View { Text(gorunen(order.status)) }
"""
SOZLUKTEN = """
    private var mutasyonSozlukten: some View { Text(AppLocale.t(order.key)) }
"""


def ham_baglama():
    kod, c = _enjekte(HAM_BAGLAMA)
    return kod != 0 and "MANDALI KIRILDI" in c


def donusturulmus():
    kod, _ = _enjekte(DONUSTURULMUS)
    return kod == 0


def sozlukten():
    kod, _ = _enjekte(SOZLUKTEN)
    return kod == 0


def capa_kaybi():
    yedek = CIPA.with_suffix(".swift.mutasyon-yedek")
    CIPA.rename(yedek)
    try:
        kod, c = kos()
        return kod != 0 and "vakum çıpası düştü" in c
    finally:
        yedek.rename(CIPA)


AGAC_MUTASYONLARI = [
    ("ham-baglama", ham_baglama, "KIRMIZI", "yeni ham bağlama mandalı kırar"),
    ("capa-kaybi", capa_kaybi, "KIRMIZI", "vakum çıpası düşünce SUSMAZ, söyler"),
    ("k:donusturulmus", donusturulmus, "YESIL", "KONTROL: dönüştürücülü çağrı masum"),
    ("k:sozlukten", sozlukten, "YESIL", "KONTROL: sözlükten okuyan çağrı masum"),
]


def main() -> int:
    kod0, _ = kos()
    print("═══ HAM KAYIT EKRANDA — MUTASYON KARNESİ ═══")
    print()
    print(f"M0 (dokunulmamış ağaç) : {'🟢 yeşil' if kod0 == 0 else '🔴 KIRMIZI'}")
    if kod0 != 0:
        print("   M0 yeşil değil — mutasyon kanıtı anlamsız.")
        return 1
    print()

    tuttu = toplam = 0

    for ad, eski, yeni, beklenen, yasa in YASALAR:
        toplam += 1
        ham = NOBET.read_text(encoding="utf-8")
        if eski not in ham:
            print(f"  ✕ {ad:22} ÇIPA YOK — uygulanamadı")
            continue
        NOBET.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
        try:
            kod, _ = kos()
        finally:
            NOBET.write_text(ham, encoding="utf-8")
        oldu = (kod != 0) if beklenen == "KIRMIZI" else (kod == 0)
        tuttu += oldu
        print(f"  {'✓' if oldu else '✕'} {ad:22} {beklenen:8} → "
              f"{'tuttu' if oldu else 'KAÇTI':6} ({yasa})")

    for ad, fn, beklenen, yasa in AGAC_MUTASYONLARI:
        toplam += 1
        try:
            oldu = fn()
        except Exception as e:                       # noqa: BLE001
            oldu, yasa = False, f"HATA: {e}"
        tuttu += oldu
        print(f"  {'✓' if oldu else '✕'} {ad:22} {beklenen:8} → "
              f"{'tuttu' if oldu else 'KAÇTI':6} ({yasa})")

    print()
    print(f"SONUÇ: {tuttu}/{toplam}")
    kod1, _ = kos()
    print(f"Geri alma doğrulaması  : {'🟢 ağaç eski hâlinde' if kod1 == 0 else '🔴 AĞAÇ BOZUK'}")
    return 0 if (tuttu == toplam and kod1 == 0) else 1


_kod = main()
sys.exit(_kod)
