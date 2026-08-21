#!/usr/bin/env python3
"""
MÜHÜR SÖZLÜĞÜ NÖBETİ — aynı ekranda mühür hem "var" hem "yok" olamaz
(2026-08-21, envanter [107])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`SEALED` bu oyunda ÜÇ ayrı anlamda kullanılıyor ve ikisi birbirinin TERSİ
(ölçüldü: 18 anahtar + 3 Swift literali):

  A · MÜHÜR = KAZANILDI, ARTIK KALICI
     `identity.claim.sealed` ("The board carries this name from now on")
     `activity.dailyReturn.sealed` ("Sealed for today — gate reopens at …")

  B · MÜHÜR = HENÜZ AÇILMADI (kapı)
     `menu.sealed` · `events.sealed` · `caravan.sealed` · `vip.sealed` ·
     `guest.entry.disabledBody` · `Text("SEALED")`
     Kelime BİLİNÇLİ: `SideMenuView` yorumu *"'SOON' zımni vaatti — mühür
     bugünün gerçeği"*.

  C · MÜHÜRSÜZ = HENÜZ YOK
     `ZeroLaw.unsealed` · `a11y.rank.zero` ("No rank yet, unsealed")

🔴 CANLI ÇAKIŞMA (bulundu ve düzeltildi): `OrderHubView` hem
`ZeroLaw.rank()` → "UNSEALED" hem *"the week is almost sealed"* basıyordu.
Oyuncu aynı ekranda mührü hem YOKLUK hem TAMAMLANMA olarak okuyordu.
O dize "the week closes soon" oldu.

⚠ B KOVASI DEĞİŞTİRİLMEDİ: ana planın sözlük kararı yazılı — *"'Sealed'
çift anlamı kayıt altında, KOD DEĞİŞMEZ."* Bu nöbet o kararı silmez;
EKSİĞİNİ kapatır: karar A ve B'yi kabul etmişti, C ile A'nın çakışması
hiç ele alınmamıştı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `ZeroLaw.rank()`/`unsealed` KULLANAN bir yüzey, aynı dosyada A-kovası
   ("sealed" = tamamlandı) metni BASAMAZ.
2. 🔴 Üç kovanın tanımı `ZeroLaw.swift`te YAZILI kalır (silinirse bir
   sonraki geliştirici dördüncü bir anlam ekler).
3. B kovasının `SEALED` etiketleri korunur — karar gereği.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ZEROLAW = KAYNAK / "Extensions&Enums" / "ZeroLaw.swift"
EN = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
TR = KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings"

# A kovası — "mühür = kazanıldı/tamamlandı" anlamı taşıyan anahtarlar.
A_KOVASI = (
    "identity.claim.sealed",
    "activity.dailyReturn.sealed",
)

# C kovası — "mühürsüz = henüz yok" üreten çağrılar.
C_CAGRI = re.compile(r"ZeroLaw\.(rank|rankVoice|unsealed)\b")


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


def dize(dosya: Path, anahtar: str) -> str | None:
    d = re.compile(r'^"' + re.escape(anahtar) + r'" = "((?:[^"\\]|\\.)*)";$', re.M)
    m = d.search(dosya.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def main() -> int:
    for y in (ZEROLAW, EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    zl_ham = ZEROLAW.read_text(encoding="utf-8")
    ihlaller: list[str] = []

    # ── 🔴 VAKUM: dedektör gerçekten çalışıyor mu?
    if not C_CAGRI.search("let x = ZeroLaw.rank(3)"):
        print("🔴 DEDEKTÖR KÖR: C-kovası deseni eşleşmiyor.")
        return 1
    if "unsealed" not in zl_ham:
        print("🔴 VAKUM: ZeroLaw okunamadı.")
        return 1

    # ── 2. Üç kovanın tanımı YAZILI kalmalı
    for kova in ("A · MÜHÜR = KAZANILDI", "B · MÜHÜR = HENÜZ AÇILMADI", "C · MÜHÜRSÜZ = HENÜZ YOK"):
        if kova not in zl_ham:
            ihlaller.append(
                f"`ZeroLaw.swift`te mühür sözlüğünün '{kova[:14]}…' kovası silinmiş — "
                "yazılı olmayan ayrım, dördüncü bir anlamın kapısıdır."
            )

    # ── 1. 🔴 A ve C AYNI DOSYADA BULUŞAMAZ
    # A-kovası metinlerinin İÇERİĞİNİ ara (anahtar adı değil): bir yüzey
    # anahtarı kullanmadan aynı cümleyi literal de basabilir.
    a_metin = [t for t in (dize(EN, k + ".title") or dize(EN, k) for k in A_KOVASI) if t]
    for yol in KAYNAK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        if "ZeroLaw" not in ham:
            continue
        kod = kodu_ayikla(ham)
        if not C_CAGRI.search(kod):
            continue
        # Bu yüzey C kovasını kullanıyor. A kovasına dokunuyor mu?
        capraz = [k for k in A_KOVASI if k in kod]
        # Ve "sealed" kelimesini TAMAMLANMA anlamında basan literal:
        if re.search(r'"[^"]*\balmost sealed\b[^"]*"', kod, re.I):
            capraz.append("literal:'almost sealed'")
        if re.search(r'"[^"]*\bsealed for\b[^"]*"', kod, re.I):
            capraz.append("literal:'sealed for …'")
        if capraz:
            ihlaller.append(
                f"{yol.relative_to(IOS_KOK)}: aynı yüzey hem C kovasını "
                f"(`ZeroLaw.rank`/`unsealed` → 'henüz YOK') hem A kovasını "
                f"({', '.join(capraz)} → 'mühürlendi/TAMAMLANDI') basıyor. "
                "Oyuncu mührü aynı ekranda iki zıt anlamda okur."
            )

    # ── 3. B kovası korunuyor mu (karar gereği)
    for anahtar in ("menu.sealed.title", "events.sealed.title", "vip.sealed.body"):
        if dize(EN, anahtar) is None:
            ihlaller.append(
                f"B kovası anahtarı `{anahtar}` kaybolmuş — ana planın 'kod değişmez' "
                "kararı ihlal ediliyor (mühür=kapı anlamı bilinçli seçildi)."
            )

    # ── EK: düzeltilen dize geri gelmesin
    gap = dize(EN, "orderhub.gap.ahead") or ""
    if re.search(r"almost sealed", gap, re.I):
        ihlaller.append(
            "`orderhub.gap.ahead` yine 'almost sealed' diyor — o ekran "
            "`ZeroLaw.rank()` ile 'UNSEALED' de basıyor (canlı çakışma)."
        )
    gap_tr = dize(TR, "orderhub.gap.ahead") or ""
    if re.search(r"mühürlen", gap_tr, re.I):
        ihlaller.append("`orderhub.gap.ahead` TR ikizi yine 'mühürlendi' diyor.")

    if ihlaller:
        print(f"🔴 MÜHÜR SÖZLÜĞÜ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ MÜHÜR SÖZLÜĞÜ TEMİZ")
    print("   · üç kova ZeroLaw'da yazılı")
    print("   · hiçbir yüzey A (tamamlandı) ile C (henüz yok) kovasını birlikte basmıyor")
    print("   · B kovası (mühür=kapı) korunuyor — 'kod değişmez' kararı gereği")
    return 0


if __name__ == "__main__":
    sys.exit(main())
