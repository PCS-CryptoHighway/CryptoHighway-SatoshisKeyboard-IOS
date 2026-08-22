#!/usr/bin/env python3
"""
ÇARPAN ↔ YÜZDE NÖBETİ — `× 100` bir birim dönüşümü değildir (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`DailyChallengeView` şunu basıyordu:

    Text("+\\(Int(modifier.bonusMultiplier * 100))%")

Ama `bonusMultiplier` sunucuda EK-YÜZDE değil ÇARPAN:

    rewardP1x = round(DAILY_REWARD_BASE_P1X * bonusMultiplier)

Yani 0.5 "+%50 bonus" değil, taban ödülün YARISI. Ölçüldü (base 100 P1X):

    FIRE_ONLY   0.5  →  50 P1X   ekranda "+50%"
    NO_DASH     0.75 →  75 P1X   ekranda "+75%"
    BOSS_RUSH   1.0  → 100 P1X   ekranda "+100%"
    PRECISION   1.0  → 100 P1X   ekranda "+100%"
    STREAK_DAY  0.75 →  75 P1X   ekranda "+75%"

Yedi modifier'ın BEŞİ taban ödülün altında ya da eşit — ama hepsi ALTIN
renkli bir "+" rozetiyle bonus vaat ediyordu.

═══ NEDEN GENELLENEBİLİR ════════════════════════════════════════════════════
`x * 100` yazmak bir sayıyı yüzdeye çevirmez; yalnız ÖLÇEĞİNİ yüzle çarpar.
Dönüşümün doğru olması için kaynağın gerçekten bir ORAN (0..1 aralığında,
"toplamın ne kadarı") olması gerekir. Kaynak bir ÇARPAN ise (1.0 = nötr),
doğru yüzde `(x - 1) * 100`'dür ve işaret negatif olabilir.

Bu nöbet `Multiplier`/`Carpan` adı taşıyan bir alanın `* 100` ile yüzde diye
basılmasını yakalar.

⚠ KAPSAM SINIRI AÇIKÇA YAZILIR: yalnız ADI çarpan olduğunu söyleyen alanlar
görülür. Adı nötr olan (`rate`, `factor`, `scale`) bir çarpan bu nöbetten
kaçar — bulunmayan her şey temiz DEĞİLDİR.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

# Adı "çarpan" diyen alanlar.
CARPAN_ADI = re.compile(r"\b(\w*[Mm]ultiplier|\w*[Cc]arpan)\b")

# `<çarpan> * 100` ya da `100 * <çarpan>` — yüzdeye çevirme girişimi.
YUZDE_CEVIRME = re.compile(
    r"(\w*(?:[Mm]ultiplier|[Cc]arpan))\s*\*\s*100\b|\b100\s*\*\s*(\w*(?:[Mm]ultiplier|[Cc]arpan))\b"
)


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


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def main() -> int:
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası görüldü — yol yanlış.")
        return 1
    if kodu_ayikla("// let x = m * 100").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1

    # 🔴 VAKUM: dedektör bilinen POZİTİFİ yakalıyor mu? (sentetik kaynak)
    sentetik = 'Text("+\\(Int(modifier.bonusMultiplier * 100))%")'
    if not YUZDE_CEVIRME.search(sentetik):
        print("🔴 DEDEKTÖR KÖR: bilinen kusur deseni yakalanamadı.")
        return 1
    # Ve bilinen NEGATİFİ elemeli (çarpan olmayan bir alan).
    if YUZDE_CEVIRME.search("let pct = Int(ratio * 100)"):
        print("🔴 DEDEKTÖR GEVŞEK: çarpan olmayan adı da yakalıyor.")
        return 1

    ihlaller: list[str] = []
    taranan = 0
    carpan_alani_gorulen = 0

    for y in dosyalar:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        taranan += 1
        if CARPAN_ADI.search(kod):
            carpan_alani_gorulen += 1
        for m in YUZDE_CEVIRME.finditer(kod):
            ad = m.group(1) or m.group(2)
            satir_no = kod[: m.start()].count("\n") + 1
            ihlaller.append(
                f"{y.name}:{satir_no} → `{ad} * 100` — adı ÇARPAN diyen bir alan "
                f"yüzdeye çevriliyor. Çarpanda 1.0 nötrdür; doğru yüzde "
                f"`({ad} - 1) * 100`'dür ve işareti NEGATİF olabilir. "
                f"`* 100` ölçeği yüzle çarpar, birimi dönüştürmez."
            )

    # 🔴 VAKUM: hiç çarpan alanı görülmediyse tarama boşa koşmuştur.
    if carpan_alani_gorulen == 0:
        print("🔴 VAKUM: hiçbir dosyada 'Multiplier/Carpan' adı görülmedi — desen bozuk.")
        return 1

    if ihlaller:
        print(f"🔴 ÇARPAN↔YÜZDE İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ ÇARPAN↔YÜZDE TEMİZ")
    print(f"   · {taranan} Swift dosyası tarandı · {carpan_alani_gorulen}'ünde çarpan adı var")
    print("   · Hiçbiri `* 100` ile yüzde diye basılmıyor")
    print("   ⚠ KAPSAM: yalnız ADI çarpan diyen alanlar görülür; `rate`/`factor`/")
    print("     `scale` gibi nötr adlı bir çarpan bu nöbetten KAÇAR.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
