#!/usr/bin/env python3
"""CANLI DİL — MANDAL. Oyuncunun gördüğü metinde "simulated / simülasyon /
simüle" ailesi yalnız AZALIR.

═══ NİYE VAR (M1-E · E-0, 2026-09-28) ═════════════════════════════════════
Plan §0.3 KARAR: *"Canlı dil (SIMULATED ailesi bitti): para çipleri VIRTUAL $
… disclaimer başlığı 'Live Data · Virtual $' … cümlelerde simulated/demo →
in-game."* E-0 süpürmesi rozetleri (`sim.badge` EN "VIRTUAL $" · TR "SANAL $"),
filigranı, koç metinlerini ve katalog cümlelerini taşıdı. Kalanlar sahipli:

  · `OrdersCard` · `PositionsCard` · `TradesCard` — panoya kazınan sicil
    ("· SIMULATED — CryptoHighway"); E-0'da değişiklik izni alınamadı → Reader.
  · `DisclaimerViewModel` `tradingFooter` + `priceTag` — sunucu
    `disclaimer.config.ts` aynası (`disclaimer_ayna_guard`); iki taraf birlikte
    değişir → E-S.
  · `TermsOfUseSheet` · `PrivacyPolicySheet` — hukuki metin → Reader.
  · "never a simulated or replayed …" (disclaimer gövdesi) — olumsuzlama;
    kelime KURALIN KENDİSİDİR (sahte/tekrar oynatma yok), dil borcu değildir.

Ölçü: Swift'te yorum dışı "…" literali içinde, `.strings`/`.stringsdict`'te
yalnız DEĞER tarafında `simulat|simülas|simüle` (büyük/küçük harf duyarsız).
Tanımlayıcılar (`simulatedChartWatermark`, `a11y.simulated` anahtarı) sayılmaz.

C1 · Sayı ≤ TABAN (aşağıda, gerekçeli). Düşerse taban aynı commit'te iner.
C2 · VAKUM: katalog ve kaynak okunamadıysa KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SWIFT = KOK / "CryptoHighway"
KATALOG = [KOK / f"CryptoHighway/Localization/{d}.lproj/{a}"
           for d in ("en", "tr") for a in ("Localizable.strings", "Localizable.stringsdict")]

# 2026-09-28 ölçümü: 3 pano sicili + 4 disclaimer yedeği (tradingFooter/priceTag × EN/TR)
# + 2 olumsuzlama (disclaimer gövdesi EN/TR) + hukuki metin (Terms 2, Privacy 2).
TABAN = 4    # dil-rol 10-06: disclaimer yedeği Server `sk-canli-dil`e eşitlendi (6 satır düştü); kalan Terms 2 + Privacy 2 (hukuki, Reader)

ANAHTAR = re.compile(r"^[a-z0-9]+(?:\.[A-Za-z0-9]+)+$")
AILE = re.compile(r"simulat|simülas|simüle", re.I)
LITERAL = re.compile(r'"((?:[^"\\]|\\.)*)"')
STRINGS_DEGER = re.compile(r'^\s*"(?:[^"\\]|\\.)*"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
DICT_DEGER = re.compile(r"<string>([^<]*)</string>")


def swift_isabetleri() -> list[str]:
    out = []
    for p in sorted(SWIFT.rglob("*.swift")):
        for i, satir in enumerate(p.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if satir.lstrip().startswith("//"):
                continue
            kod = satir
            # satır içi yorumu at (literal içindeki // korunur: yalnız son tırnaktan sonrası)
            son = kod.rfind('"')
            yorum = kod.find("//", son + 1 if son >= 0 else 0)
            if yorum >= 0:
                kod = kod[:yorum]
            for m in LITERAL.finditer(kod):
                if ANAHTAR.match(m.group(1)):
                    continue  # katalog anahtarı (`a11y.simulated`) — ad, metin değil
                if AILE.search(m.group(1)):
                    out.append(f"{p.relative_to(KOK)}:{i}")
                    break
    return out


def katalog_isabetleri() -> list[str]:
    out = []
    for p in KATALOG:
        s = p.read_text(encoding="utf-8")
        rx = DICT_DEGER if p.suffix == ".stringsdict" else STRINGS_DEGER
        for m in rx.finditer(s):
            if AILE.search(m.group(1)):
                out.append(f"{p.relative_to(KOK)}:{s[:m.start()].count(chr(10)) + 1}")
    return out


def main() -> int:
    eksik = [p for p in KATALOG if not p.exists()]
    swiftler = sum(1 for _ in SWIFT.rglob("*.swift")) if SWIFT.exists() else 0
    if eksik or swiftler < 500:
        print(f"🔴 C2 · VAKUM — katalog eksik {len(eksik)} · Swift {swiftler} (en az 500): ölçülemedi.")
        return 1
    isabet = swift_isabetleri() + katalog_isabetleri()
    if len(isabet) > TABAN:
        for x in isabet:
            print(f"  · {x}")
        print(f"🔴 C1 · CANLI DİL MANDALI KIRILDI — {len(isabet)} > taban {TABAN}: 'simulated/simüle' "
              f"oyuncu metnine geri döndü. Plan §0.3: VIRTUAL $ · LIVE DATA · IN-GAME.")
        return 1
    if len(isabet) < TABAN:
        for x in isabet:
            print(f"  · {x}")
        print(f"🔴 C1 · TABAN BAYAT — {len(isabet)} < taban {TABAN}; borç eridi, aynı commit'te "
              f"TABAN = {len(isabet)} (tools/numbers/canli_dil_guard.py).")
        return 1
    print(f"✅ CANLI DİL MANDALI TUTUYOR — eski 'simulated' ailesi {len(isabet)} satır = taban {TABAN} "
          f"(sahipli: hukuki metin — Terms 2 · Privacy 2, Reader)")
    return 0


sys.exit(main())
