#!/usr/bin/env python3
"""
YUTAN DÜŞÜŞ — mutasyon karnesi (A7, 2026-09-15).

Her mutasyon ya bir KUSUR enjekte eder (nöbet KIRMIZI yanmalı) ya da
MASUM bir değişiklik yapar (YEŞİL kalmalı). Beklenen sonucu vermeyen
mutasyon, o yasanın kanıtsız olduğunu söyler.

⚠ Bu dosya nöbet keşif desenini KULLANMAZ (koşucu nöbet değildir).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/yutan_dusus_guard.py"
AGAC = KOK / "CryptoHighway"
KONUSAN = AGAC / "View/Main/Profile/ProfileSubViews/Trade.swift"
SESSIZ = AGAC / "Service/RealTime/RealTimeService.swift"
# Mutasyon enjeksiyonu için sade bir ViewModel.
HEDEF = AGAC / "ViewModel/FavoritesViewModel.swift"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


# ═══ A · NÖBETİN KENDİ YASALARI ═════════════════════════════════════════
YASALAR = [
    ("tasima-korlugu",
     r"\bthrow\b|return\s+\.failure",
     r"ZZZthrowZZZ|return\s+\.zzzfailure",
     "KIRMIZI", "② YUKARI TAŞIMA yolu silinirse taşıyıcılar sessiz sayılır"),

    ("okunan-kanal-korlugu",
     "        return onbellek[ad]",
     "        return False",
     "KIRMIZI", "③ OKUNAN KANALA YAZMA yolu silinirse ViewModeller sessiz sayılır"),

    ("gorunur-kapsam-sil",
     '''if "/View/" in str(p) or "/Components/" in str(p)''',
     '''if "/ZZZ/" in str(p) or "/ZZZComponents/" in str(p)''',
     "KIRMIZI", "③ 'görünür dosya' kümesi boşalırsa hiçbir kanal okunmuş sayılmaz"),

    ("mandal-gevset",
     "TABAN = 18", "TABAN = 999",
     "YESIL", "KONTROL: mandal gevşetmek sayıyı gizler — nöbet susar"),

    ("konusan-vakumu",
     "KONUSAN_TABANI = 34", "KONUSAN_TABANI = 9999",
     "KIRMIZI", "vakum: konuşan dal sayısı tabanın altına düşerse kalıp çürümüştür"),
]


# ═══ B · AĞACA ENJEKTE EDİLEN KUSURLAR ══════════════════════════════════
def _enjekte(dosya: Path, capa: str, govde: str) -> tuple[int, str]:
    ham = dosya.read_text(encoding="utf-8")
    if capa not in ham:
        raise RuntimeError(f"çıpa yok: {capa[:40]}")
    dosya.write_text(ham.replace(capa, capa + govde, 1), encoding="utf-8")
    try:
        return kos()
    finally:
        dosya.write_text(ham, encoding="utf-8")


CAPA = "final class FavoritesViewModel: ObservableObject {"

SESSIZ_DAL = """
    func mutasyonSessizDusus() {
        do { try mutasyonIs() } catch { }
    }
    private func mutasyonIs() throws { }
"""

KONUSAN_SES = """
    func mutasyonSesliDusus() {
        do { try mutasyonIs2() } catch {
            SFXManager.shared.play(.error, haptic: .warning)
        }
    }
    private func mutasyonIs2() throws { }
"""

KONUSAN_KANAL = """
    func mutasyonKanalliDusus() {
        do { try mutasyonIs3() } catch {
            self.errorMessage = "\\(error)"
        }
    }
    private func mutasyonIs3() throws { }
"""

KONUSAN_TASIMA = """
    func mutasyonTasiyanDusus() throws {
        do { try mutasyonIs4() } catch {
            throw error
        }
    }
    private func mutasyonIs4() throws { }
"""

GUNLUK_SESSIZ = """
    func mutasyonGunlukDusus() {
        do { try mutasyonIs5() } catch {
            #if DEBUG
            print("mutasyon: \\(error)")
            #endif
        }
    }
    private func mutasyonIs5() throws { }
"""


def sessiz_dal():
    kod, c = _enjekte(HEDEF, CAPA, SESSIZ_DAL)
    return kod != 0 and "MANDALI KIRILDI" in c


def gunluk_sessiz():
    kod, c = _enjekte(HEDEF, CAPA, GUNLUK_SESSIZ)
    return kod != 0 and "MANDALI KIRILDI" in c


def sesli_dal():
    kod, _ = _enjekte(HEDEF, CAPA, KONUSAN_SES)
    return kod == 0


def kanalli_dal():
    kod, _ = _enjekte(HEDEF, CAPA, KONUSAN_KANAL)
    return kod == 0


def tasiyan_dal():
    kod, _ = _enjekte(HEDEF, CAPA, KONUSAN_TASIMA)
    return kod == 0


def capa_konusan_kaybi():
    """Bilinen KONUŞAN çıpa giderse vakum söylemeli."""
    yedek = KONUSAN.with_suffix(".swift.mutasyon-yedek")
    KONUSAN.rename(yedek)
    try:
        kod, c = kos()
        return kod != 0 and "vakum çıpası düştü" in c
    finally:
        yedek.rename(KONUSAN)


def capa_sessiz_kaybi():
    """Bilinen SESSİZ çıpa giderse vakum söylemeli."""
    yedek = SESSIZ.with_suffix(".swift.mutasyon-yedek")
    SESSIZ.rename(yedek)
    try:
        kod, c = kos()
        return kod != 0 and "vakum çıpası düştü" in c
    finally:
        yedek.rename(SESSIZ)


def ses_korlugu():
    """① yolunu kör et — AMA önce SES-ONLY bir dal enjekte et.

    ⚠ İlk yazımda bu mutasyon YALNIZ kalıbı köreltiyordu ve KAÇTI. Sebep
      nöbetin körlüğü değildi: ağaçtaki ses taşıyan düşüş dallarının
      hemen hepsi AYNI ZAMANDA toast atıyor ya da okunan bir kanala
      yazıyor — yani ses körelse de "konuşan" kalıyorlar. Mutasyon
      GÖZLENEMİYORDU. `sahte_veri_mutasyon`daki `esik` dersinin aynısı:
      gözlenemeyen mutasyon kanıt değildir. Düzeltme: örneği kendi enjekte et.
    """
    ham = NOBET.read_text(encoding="utf-8")
    capa = "    r\"SFXManager|HapticManager|hapticFeedback\\(|playEnhanced|\""
    if capa not in ham:
        return False
    NOBET.write_text(
        ham.replace(capa, "    r\"ZZZSFX|ZZZHaptic|zzzhapticFeedback\\(|ZZZplayEnhanced|\"", 1),
        encoding="utf-8")
    try:
        kod, c = _enjekte(HEDEF, CAPA, KONUSAN_SES)
        return kod != 0 and "MANDALI KIRILDI" in c
    finally:
        NOBET.write_text(ham, encoding="utf-8")


AGAC_MUTASYONLARI = [
    ("ses-korlugu", ses_korlugu, "KIRMIZI",
     "① ALGILANAN EYLEM tanınmazsa ses-only dal sessiz sayılır"),
    ("sessiz-dal", sessiz_dal, "KIRMIZI", "boş `catch { }` yeni sessiz düşüştür"),
    ("gunluk-sessiz", gunluk_sessiz, "KIRMIZI", "`#if DEBUG print` konuşma sayılmaz"),
    ("capa-konusan", capa_konusan_kaybi, "KIRMIZI", "konuşan çıpa düşünce SUSMAZ"),
    ("capa-sessiz", capa_sessiz_kaybi, "KIRMIZI", "sessiz çıpa düşünce SUSMAZ"),
    ("k:sesli-dal", sesli_dal, "YESIL", "KONTROL: ses+haptik ① yoludur"),
    ("k:kanalli-dal", kanalli_dal, "YESIL", "KONTROL: okunan kanala yazma ③ yoludur"),
    ("k:tasiyan-dal", tasiyan_dal, "YESIL", "KONTROL: `throw` ② yoludur"),
]


def main() -> int:
    kod0, _ = kos()
    print("═══ YUTAN DÜŞÜŞ — MUTASYON KARNESİ ═══")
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
