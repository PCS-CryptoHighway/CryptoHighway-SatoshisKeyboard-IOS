"""
SIGNAL ÖLÜ KONTROL NÖBETİ (2026-09-22, M1-B düzeltme · denetim #24)

`Signal` ekranının pozisyon satırı `onOpenMarket`i çağırır. Varsayılanı `{}`
olduğu için onu vermeyen her kurulum DOKUNULABİLİR GÖRÜNEN AMA SUSAN bir
kontrol üretir — CH bunu 2026-08-11'de router'da kapatmıştı; SK'nin Signal
kökü (`onOpenMarket: {}`) ve Activity'nin gömülü Signal'i (varsayılan) geri
getirdi.

Ölçer: `CryptoHighway/**` içinde her `Signal(` kurulumu `onOpenMarket:`
verir ve verdiği kapanış boş (`{}`) değildir. Yorumlar sökülür.
Mutasyon: `python3 tools/numbers/signal_olu_kontrol_guard.py --mutasyon`
(bir kurulumdan argümanı söker, kırmızıyı gösterir, geri yükler).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

UYG = KOK / "CryptoHighway"
KURULUM = re.compile(r"(?<![\w.])Signal\(")


def argumanlar(metin: str, bas: int) -> str:
    derinlik, i = 0, bas
    while i < len(metin):
        c = metin[i]
        if c == "(":
            derinlik += 1
        elif c == ")":
            derinlik -= 1
            if derinlik == 0:
                return metin[bas:i + 1]
        i += 1
    return metin[bas:]


def onizlemesiz(kod: str) -> str:
    """`#Preview { … }` bloklarını satır sayısı korunarak boşaltır — önizleme
    oyuncuya ulaşmaz (ilk hâl onu da ihlal saydı: Signal.swift:104)."""
    while True:
        i = kod.find("#Preview")
        if i < 0:
            return kod
        j = kod.find("{", i)
        if j < 0:
            return kod
        d, k = 0, j
        while k < len(kod):
            if kod[k] == "{":
                d += 1
            elif kod[k] == "}":
                d -= 1
                if d == 0:
                    break
            k += 1
        blok = kod[i:k + 1]
        kod = kod[:i] + re.sub(r"[^\n]", " ", blok) + kod[k + 1:]


def tara() -> tuple[int, list[str]]:
    sayi, hata = 0, []
    for f in sorted(UYG.rglob("*.swift")):
        kod = onizlemesiz(yorumsuz(f.read_text(encoding="utf-8", errors="ignore")))
        for m in KURULUM.finditer(kod):
            onu = kod[max(0, m.start() - 20):m.start()]
            if re.search(r"(struct|init|func)\s*$", onu):
                continue
            arg = argumanlar(kod, m.end() - 1)
            sayi += 1
            satir = kod.count("\n", 0, m.start()) + 1
            if "onOpenMarket:" not in arg:
                hata.append(f"{f.relative_to(KOK)}:{satir} `onOpenMarket` verilmemiş (varsayılan `{{}}` = ölü kontrol)")
            elif re.search(r"onOpenMarket:\s*\{\s*\}", arg):
                hata.append(f"{f.relative_to(KOK)}:{satir} `onOpenMarket: {{}}` — ölü kontrol")
    return sayi, hata


def main() -> int:
    sayi, hata = tara()
    if sayi == 0:
        print("🔴 VAKUM — hiç `Signal(` kurulumu bulunamadı; desen ya da yol kaydı.")
        return 1
    if hata:
        print("🔴 SIGNAL ÖLÜ KONTROL — pozisyona dokunmak hiçbir yere gitmiyor:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SIGNAL ÖLÜ KONTROL YOK: {sayi} `Signal(` kurulumunun hepsi `onOpenMarket` ile bir yere gidiyor")
    return 0


if __name__ == "__main__" and "--mutasyon" in sys.argv:
    hedef = UYG / "SK/Kabuk/SKDunyaKoku.swift"
    asil = hedef.read_text(encoding="utf-8")
    eski = "Signal(onOpenMarket: { router.navigateToTerminal(.signal) })"
    try:
        hedef.write_text(asil.replace(eski, "Signal(onOpenMarket: {})"), encoding="utf-8")
        rc = main()
    finally:
        hedef.write_text(asil, encoding="utf-8")
    print("── MUTASYON", "YEŞİL (kırmızı yandı)" if rc else "🔴 (yeşil kaldı)")
    raise SystemExit(0 if rc else 1)

sys.exit(main())
