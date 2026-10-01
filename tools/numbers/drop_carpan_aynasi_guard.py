#!/usr/bin/env python3
"""
DROP ÇARPANI AYNASI — iki depo aynı formülü söylemeli (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucu (`lfa.waterfall.ts#applyComboBonus`):

    base * cappedCombo * 0.0001 + base      ≡   base × (1 + combo × 0.0001)

iOS aynası (`DropMultiplierLockedOverlayHost#computeComboMul`):

    max(1, combo * 0.0001)                  ← `+ base` terimi DÜŞMÜŞ

Sonuç: DROP LOCKED banner'ı HER ZAMAN düşük gösteriyordu.

    combo   5.000 → gerçek 1,5×   ekranda 1×
    combo  10.000 → gerçek 2×     ekranda 1×
    combo  20.000 → gerçek 3×     ekranda 2×
    combo 100.000 → gerçek 11×    ekranda 10×

10.000'in altındaki HER combo için banner sabit "1×" diyordu — combo
biriktirmenin drop'a etkisi hiç görünmüyordu, oysa tam o an ödüllendiriliyordu.

⚠ Bu dosya 2026-05-05'te bir kez düzeltilmişti (`streakMul` yalanı); o tur
`+ base` terimi gözden kaçtı. Aynı aynanın iki ayrı kırığı.

═══ NÖBETİN YÖNTEMİ ═════════════════════════════════════════════════════════
Formül YENİDEN YAZILMAZ (kendi formülüne test yazmak, kodun kendi hatasını
onaylamaktır). Bunun yerine iki kaynaktan KATSAYI çıkarılır ve karşılaştırılır;
ayrıca iOS tarafında "+1" taban teriminin varlığı yapısal olarak aranır.

⚠ KAPSAM: yalnız bu tek ayna denetlenir. Başka bir formül aynası varsa bu
nöbet onu görmez.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
IOS_DOSYA = (
    IOS_KOK / "CryptoHighway" / "Components" / "LFAGame" / "DropMultiplierLockedOverlayHost.swift"
)
SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]


def kodu_ayikla(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def govde(kod: str, imza: str) -> str | None:
    i = kod.find(imza)
    if i < 0:
        return None
    a = kod.find("{", i)
    if a < 0:
        return None
    d = 0
    for j in range(a, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[a : j + 1]
    return None


def main() -> int:
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / "src").is_dir()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — ayna denetlenemez.")
        return 1
    ts = sunucu / "src" / "features" / "lfa" / "lfa.waterfall.ts"
    if not ts.exists() or not IOS_DOSYA.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {ts.name if not ts.exists() else IOS_DOSYA.name} yok.")
        return 1

    if kodu_ayikla("// base * combo * 0.0001 + base").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1

    sunucu_kod = kodu_ayikla(ts.read_text(encoding="utf-8"))
    ios_kod = kodu_ayikla(IOS_DOSYA.read_text(encoding="utf-8"))

    # ── SUNUCU katsayısı
    m = re.search(r"applyComboBonus\s*=\s*\([^)]*\)[^=]*=>\s*([^;]+);", sunucu_kod)
    if not m:
        print("🔴 ÖLÇÜLEMEDİ: `applyComboBonus` bulunamadı — yeniden adlandırıldıysa nöbet güncellenmeli.")
        return 1
    sunucu_ifade = m.group(1)
    sunucu_kats = re.findall(r"0\.0+1\b|\d*\.\d+", sunucu_ifade)
    # `+ base` terimi (yani "1 +" karşılığı) sunucuda var mı?
    sunucu_taban_var = bool(re.search(r"\+\s*base\b", sunucu_ifade))

    # ── iOS katsayısı
    g = govde(ios_kod, "private func computeComboMul")
    if g is None:
        print("🔴 ÖLÇÜLEMEDİ: `computeComboMul` bulunamadı.")
        return 1
    # Son `return` satırı — asıl formül.
    donusler = re.findall(r"return\s+([^\n]+)", g)
    if not donusler:
        print("🔴 ÖLÇÜLEMEDİ: `computeComboMul` gövdesinde `return` yok.")
        return 1
    ios_ifade = donusler[-1]
    ios_kats = re.findall(r"0\.0+1\b|\d*\.\d+", ios_ifade)
    ios_taban_var = bool(re.search(r"\b1\s*\+|\+\s*1\b", ios_ifade))

    ihlaller: list[str] = []

    # 🔴 VAKUM: katsayı gerçekten okundu mu (boş liste her karşılaştırmayı geçirir).
    if not sunucu_kats:
        ihlaller.append(f"Sunucu ifadesinden katsayı ÇIKARILAMADI: `{sunucu_ifade.strip()[:70]}`")
    if not ios_kats:
        ihlaller.append(f"iOS ifadesinden katsayı ÇIKARILAMADI: `{ios_ifade.strip()[:70]}`")

    if sunucu_kats and ios_kats and sunucu_kats[0] != ios_kats[0]:
        ihlaller.append(
            f"KATSAYI AYRIŞIYOR — sunucu `{sunucu_kats[0]}`, iOS `{ios_kats[0]}`. "
            "Drop çarpanı banner'ı sunucunun uyguladığından farklı bir sayı gösterir."
        )

    if sunucu_taban_var and not ios_taban_var:
        ihlaller.append(
            "TABAN TERİMİ DÜŞMÜŞ — sunucu `… + base` uyguluyor (yani çarpan "
            "`1 + combo×k`), iOS aynasında `1 +` YOK. Banner her zaman 1 EKSİK "
            "gösterir ve düşük combo'da combo'nun etkisi hiç görünmez."
        )

    if ihlaller:
        print(f"🔴 DROP ÇARPANI AYNASI BOZUK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print(f"\n   sunucu: {sunucu_ifade.strip()[:90]}")
        print(f"   iOS   : {ios_ifade.strip()[:90]}")
        return 1

    print("✅ DROP ÇARPANI AYNASI TEMİZ")
    print(f"   · katsayı iki tarafta da {sunucu_kats[0]}")
    print(f"   · taban terimi ({'var' if sunucu_taban_var else 'yok'}) iki tarafta da tutarlı")
    print("   ⚠ KAPSAM: yalnız BU ayna denetlenir; başka formül aynaları görülmez.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
