#!/usr/bin/env python3
"""EKONOMİ METNİNDEKİ SAYI, SUNUCUDAKİ SABİTLE AYNI MI? (PK-ekonomi-09)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
Premium abonelik açıklaması İKİ DİLDE birden şu vaadi veriyor:
    TR "…Teslim etmediği şey streak — o hâlâ direksiyonda 14 GÜN."
    EN "…What it does not hand over is the streak — that is still 14 DAYS…"

Bu bir SÜS DEĞİL, PARAYLA İLGİLİ BİR OLGU İDDİASIDIR: ödeme yapan oyuncuya
"streak'i satın alamazsın, yine 14 gün çalışacaksın" deniyor. Sayı sunucuda
TEK bir sabitte yaşıyor:

    src/features/mission/mission.progress.service.ts
        const PAID_TIER_RECOVERY_STREAK = 14
        → `paidTier === 3 && currentStreak >= PAID_TIER_RECOVERY_STREAK`

Sabit bir gün 10'a ya da 21'e çekilirse EN ve TR AYNI ANDA YALANA döner ve
hiçbir kapı bakmaz. Ayarlanabilir bir sayının kopyası, ayarlandığı an yalan
olur ([[feedback_dolu_alan_dogru_deger_degil]] — dolu alan doğru değer değil).

⚠ NİYE METNİ DİNAMİKLEŞTİRMEDİM: sayı istemciye HİÇBİR uçtan gelmiyor; onu
  akıtmak yeni bir API alanı + iki tablo değişikliği demek. Bugünkü kusur
  "metin dinamik değil" DEĞİL, "SESSİZCE YALANA DÖNEBİLİR". Kapı o sessizliği
  kaldırır: sabit değişirse build KIRILIR ve metin ELDE güncellenir.
  Alet gerçek kusuru ölçmeli, hayal edileni değil.

⚠ SEMBOLLE ÇAPALANDI, SATIRLA DEĞİL: sabit `PAID_TIER_RECOVERY_STREAK` adıyla
  aranır. Satır numarası sessizce kayar ([[feedback_satir_referansi_curur]]).

⚠ SUNUCU BULUNAMAZSA KIRMIZI, ATLAMA YOK: "ölçemedim" ile "doğru" aynı şekle
  sahip olamaz ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = Path(__file__).resolve().parent.parent.parent
SUNUCU_ADAYLARI = ortak_adaylar("ev")
SUNUCU_DOSYA = "src/features/mission/mission.progress.service.ts"
SABIT = "PAID_TIER_RECOVERY_STREAK"
ANAHTAR = "subs.premium.desc"
TABLOLAR = {
    "en": IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

SABIT_RE = re.compile(rf"\b{SABIT}\s*=\s*(\d+)")
# `"anahtar" = "değer";` — kaçışlı tırnak destekli.
SATIR_RE = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')


def sunucu_sabiti():
    for kok in SUNUCU_ADAYLARI:
        p = kok / SUNUCU_DOSYA
        if p.exists():
            m = SABIT_RE.search(p.read_text(encoding="utf-8"))
            if m:
                return int(m.group(1)), str(p)
            return None, f"{p} (sabit `{SABIT}` YOK)"
    return None, "sunucu deposu bulunamadı"


def metindeki_sayilar(deger: str):
    """Değerdeki TÜM tam sayılar — hangisi olduğunu VARSAYMAK yerine hepsi."""
    return [int(x) for x in re.findall(r"\b(\d+)\b", deger)]


def tablo_degeri(yol: Path):
    if not yol.exists():
        return None
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = SATIR_RE.match(satir)
        if m and m.group(1) == ANAHTAR:
            return m.group(2)
    return None


def main() -> int:
    if "--kendini-sina" in sys.argv:
        hata = 0
        if metindeki_sayilar("…hâlâ direksiyonda 14 gün.") != [14]:
            print("🔴 ÖZ-SINAV: sayı çıkarımı 14'ü bulamadı")
            hata = 1
        if metindeki_sayilar("hiç sayı yok") != []:
            print("🔴 ÖZ-SINAV: sayısız metinden sayı uydurdu")
            hata = 1
        if metindeki_sayilar("10 gün, 3 kez") != [10, 3]:
            print("🔴 ÖZ-SINAV: çoklu sayıyı eksik çıkardı")
            hata = 1
        if not SABIT_RE.search("const PAID_TIER_RECOVERY_STREAK = 14;"):
            print("🔴 ÖZ-SINAV: sabit deseni tutmadı")
            hata = 1
        if SABIT_RE.search("// PAID_TIER_RECOVERY_STREAK eskiden 7 idi"):
            print("🔴 ÖZ-SINAV: YORUMDAKİ sabiti gerçek sandı")
            hata = 1
        if not hata:
            print("✅ ÖZ-SINAV: sayı çıkarımı 3/3 · sabit deseni 1/1 · yorum tuzağı 1/1")
        return hata

    sabit, kaynak = sunucu_sabiti()
    if sabit is None:
        print(f"🔴 VAKUM: sunucu sabiti OKUNAMADI → {kaynak}")
        print("   'Ölçemedim' ile 'doğru' aynı şekle sahip olamaz — kapı KIRMIZI.")
        return 1

    kusur = []
    for lang, yol in TABLOLAR.items():
        deger = tablo_degeri(yol)
        if deger is None:
            kusur.append(f"`{ANAHTAR}` {lang} tablosunda YOK — vaat kayboldu ya da "
                         "anahtar yeniden adlandırıldı")
            continue
        sayilar = metindeki_sayilar(deger)
        if not sayilar:
            kusur.append(f"{lang}: metinde HİÇ SAYI YOK — vaat sayısızlaştı: {deger[:60]!r}")
        elif sabit not in sayilar:
            kusur.append(f"{lang}: metin {sayilar} diyor, SUNUCU {sabit} — "
                         f"vaat YALAN: {deger[:70]!r}")

    if kusur:
        print(f"🔴 EKONOMİ SAYISI AYRIŞTI — {len(kusur)} KUSUR (sunucu: {sabit})")
        for k in kusur:
            print(f"   · {k}")
        print(f"   kaynak: {kaynak}")
        return 1
    print(f"✅ EKONOMİ SAYISI TUTUYOR — sunucu {SABIT}={sabit} · "
          f"`{ANAHTAR}` EN+TR ikisinde de {sabit} geçiyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
