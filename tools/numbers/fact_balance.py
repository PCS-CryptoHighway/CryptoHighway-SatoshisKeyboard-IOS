#!/usr/bin/env python3
"""
FACT-BALANCE NÖBETİ — bakiye asla kısaltılmaz (2026-08-21)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`TrueScale.swift` şunu yazıyor (SAYI POLİTİKASI §7b.2, LEDGER LINE):

    "bakiye · fiyat/kotasyon · PnL · maliyet · kullanıcı girdisi · bakiyeye
     yazılan ödül · dışa aktarılan kayıt · güvenlik · uyarı · borç → hepsi
     FACT'tir; ASLA ölçeklenmez, ASLA gizlenmez, ASLA kısaltılmaz."

Kural YAZILIYDI ama UYGULANMIYORDU: 2026-08-21 ölçümünde bakiye gösteren
YEDİ yerde `formatToShortNumber` çağrılıyordu (HeaderView ×2 · ScoreHeading ×2
· ProfileItem ×2 · Profile ×1). Oyuncu "1.9M Gold" görüyordu; o rakamla bir
şey satın alabilir mi bilemezdi.

⚠ İLK SAYIMIM 5'Tİ, GERÇEK 7 — grep filtresi iki bağlamı kaçırmıştı. Bu
nöbet o yüzden var: elle sayım eksilir, nöbet eksilmez.

═══ NE YAPAR ════════════════════════════════════════════════════════════════
Swift kaynağında `formatToShortNumber(...)` çağrılarını tarar ve argümanı bir
BAKİYE alanına dokunuyorsa (p1xBalance / availableQuantity / goldBalance …)
ihlal sayar. Yorum satırları sökülür — kuralı ANLATAN satır ihlal değildir.

Çıkış kodu: ihlal varsa 1, yoksa 0.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"

# Bakiye taşıyan alan adları — bir `formatToShortNumber` çağrısı bunlardan
# birine dokunuyorsa FACT-BALANCE ihlalidir.
BAKIYE_ALANLARI = (
    "p1xBalance",
    "availableQuantity",
    "goldBalance",
    "balance",
)

CAGRI = re.compile(r"formatToShortNumber\s*\(([^()]*(?:\([^()]*\)[^()]*)*)\)")


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — kuralı ANLATAN satır ihlal sayılmasın."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # Tırnak içindeki "//" (URL vb.) yorum değildir.
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def tara() -> list[tuple[str, int, str]]:
    ihlaller: list[tuple[str, int, str]] = []
    for yol in KOK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        if "formatToShortNumber" not in ham:
            continue
        kod = kodu_ayikla(ham)
        # Satır numarasını korumak için satır satır bak.
        for no, satir in enumerate(kod.split("\n"), 1):
            for m in CAGRI.finditer(satir):
                arg = m.group(1)
                if any(a in arg for a in BAKIYE_ALANLARI):
                    ihlaller.append(
                        (str(yol.relative_to(KOK.parent)), no, satir.strip()[:110])
                    )
    return ihlaller


def main() -> int:
    # 🔴 VAKUM KORUMASI: hiç dosya taranmadıysa "temiz" demek YALANDIR.
    swift_sayisi = sum(
        1
        for y in KOK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    )
    print(f"taranan .swift dosyası: {swift_sayisi}")
    if swift_sayisi < 100:
        print("🔴 VAKUM: beklenenden az dosya tarandı — sonuç güvenilmez.")
        return 1

    # Dedektör kör mü? Üç şey birden sınanır — biri bile kayarsa nöbet
    # sessizce "temiz" demeye başlar ve bu, nöbetin OLMAMASINDAN kötüdür.
    ornek_ihlal = 'let x = formatToShortNumber(wallet.p1xBalance)'
    ornek_kod = kodu_ayikla(ornek_ihlal)
    ornek_yorum = kodu_ayikla('// ' + ornek_ihlal)
    if "formatToShortNumber" not in ornek_kod or "formatToShortNumber" in ornek_yorum:
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk — tarama geçersiz.")
        return 1
    # ⚠ BU KONTROL BİR MUTASYON TURUNDAN DOĞDU: `BAKIYE_ALANLARI` listesini
    # boşaltan mutasyon nöbeti YEŞİL bıraktı. Dedektörün "ne aradığı" da
    # doğrulanmalı, yalnız "nasıl baktığı" değil.
    if not any(a in ornek_ihlal for a in BAKIYE_ALANLARI):
        print("🔴 DEDEKTÖR KÖR: BAKIYE_ALANLARI bilinen bir bakiyeyi tanımıyor.")
        return 1
    if not CAGRI.search(ornek_ihlal):
        print("🔴 DEDEKTÖR KÖR: çağrı deseni eşleşmiyor.")
        return 1

    ihlaller = tara()
    if not ihlaller:
        print("✅ FACT-BALANCE temiz — bakiye hiçbir yerde kısaltılmıyor.")
        return 0

    print(f"\n🔴 FACT-BALANCE İHLALİ: {len(ihlaller)}")
    print("   Kural (TrueScale.swift §7b.2): bakiye ASLA kısaltılmaz.")
    print("   Düzeltme: TrueScale.exact(Int) / TrueScale.exactAmount(String?)\n")
    for dosya, no, satir in ihlaller:
        print(f"   {dosya}:{no}")
        print(f"      {satir}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
