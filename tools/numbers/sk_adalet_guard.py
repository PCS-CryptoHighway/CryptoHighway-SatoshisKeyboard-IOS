#!/usr/bin/env python3
"""
SK ADALET — Verify istemcide hesaplanır, sunucunun "doğru" demesine güvenilmez
(M2 · I3-a, 2026-09-28 · M2-MIMARI-NOTU §5 · §7.4 · §9 D5)

═══ HÜKÜM ═══════════════════════════════════════════════════════════════════
Quantum Reforge'un SK zarı commit-reveal'dır: sunucu tohumunun hash'ini vuruştan
ÖNCE yayımlar, tohum dönünce açığa çıkarır. Oyuncunun kanıtı, açığa çıkan tohumla
her atışın BU TELEFONDA yeniden hesaplanmasıdır (`SKZar.atisDogru`). Sunucudan
gelen bir `verified: true` alanına dayanan "Verify" kanıt değil, iddiadır —
not §9 D5: "kara kutu rol/kilit olmaz".

═══ DENETİM ══════════════════════════════════════════════════════════════════
 A1 · `SK/Ors/SKAdaletKarti.swift` Verify'ı `SKZar.atisDogru(` ile hesaplar
      (yorum dışı kod satırında).
 A2 · Sayaç yalnız o çağrının sonucuyla artar: `tutan += 1` satırının hemen
      üstündeki koşul `SKZar.atisDogru(` içerir; başka yerde `tutan` artmaz.
 A3 · `SK/Ors/**` DTO'larında sunucu kararı alanı YOK: `verified` · `valid` ·
      `isValid` · `fair` · `isFair` · `matches` · `dogru` adlı Bool alanı
      (`let|var <ad>: Bool`) kırmızı.
 A4 · Çekirdek körleşmemiş: `SKZar.atisDogru` gövdesi hem hash'i
      (`sha256Hex(sunucuTohumu) == hash`) hem atışı (`atisBps(`) karşılaştırır
      ve sabit `true` taşımaz (`true || …` kısa devresi de körlüktür).
 A5 · Vakum: SK/Ors klasörü ve en az 1 DTO dosyası (`Decodable`) var.

MUTASYON: tools/numbers/sk_adalet_mutasyon.py (M1–M4 kırmızı, KONTROL yeşil).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ORS = KOK / "CryptoHighway/SK/Ors"
ADALET = ORS / "SKAdaletKarti.swift"
ZAR = KOK / "CryptoHighway/SK/Cekirdek/SKZar.swift"

KARAR_ALANI = re.compile(
    r"\b(?:let|var)\s+(verified|valid|isValid|fair|isFair|matches|dogru|isVerified)\s*:\s*Bool\b")


def yorumsuz(metin: str) -> list:
    """Satır listesi; `//` sonrası atılır (dize içi `//` bu dosyalarda yok)."""
    return [s.split("//", 1)[0] for s in metin.splitlines()]


def main() -> int:
    hatalar = []
    if not ORS.is_dir() or not ADALET.exists():
        print(f"🔴 A5 · VAKUM — {ORS.relative_to(KOK)} ya da SKAdaletKarti.swift yok")
        return 1
    swiftler = sorted(ORS.rglob("*.swift"))
    dto_dosyasi = [p for p in swiftler if "Decodable" in p.read_text(encoding="utf-8")]
    if not dto_dosyasi:
        print("🔴 A5 · VAKUM — SK/Ors'ta Decodable DTO yok: A3 kör")
        return 1

    satirlar = yorumsuz(ADALET.read_text(encoding="utf-8"))
    cagri = [i for i, s in enumerate(satirlar) if "SKZar.atisDogru(" in s]
    if not cagri:
        hatalar.append("A1 · SKAdaletKarti Verify'ı SKZar.atisDogru ile hesaplamıyor")

    artis = [i for i, s in enumerate(satirlar) if re.search(r"\btutan\s*\+=", s)]
    if not artis:
        hatalar.append("A2 · `tutan +=` yok — rapor neyi sayıyor?")
    for i in artis:
        pencere = " ".join(satirlar[max(0, i - 3):i])
        if "SKZar.atisDogru(" not in pencere:
            hatalar.append(f"A2 · SKAdaletKarti.swift:{i + 1} `tutan` atisDogru koşulu dışında artıyor")

    for p in swiftler:
        for n, s in enumerate(yorumsuz(p.read_text(encoding="utf-8")), 1):
            m = KARAR_ALANI.search(s)
            if m:
                hatalar.append(f"A3 · {p.relative_to(KOK)}:{n} sunucu karar alanı `{m.group(1)}: Bool`")

    zar = " ".join(yorumsuz(ZAR.read_text(encoding="utf-8")))
    govde = re.search(r"static func atisDogru\(.*?\)\s*->\s*Bool\s*\{(.*?)\n?\s*\}", zar, re.S)
    if not govde or "sha256Hex(sunucuTohumu) == hash" not in govde.group(1) or "atisBps(" not in govde.group(1) \
            or re.search(r"\btrue\b", govde.group(1)):
        hatalar.append("A4 · SKZar.atisDogru gövdesi hash + atış karşılaştırmasını taşımıyor (körleşmiş)")

    if hatalar:
        for h in hatalar:
            print(f"  · {h}")
        print(f"🔴 SK ADALET — {len(hatalar)} ihlal: Verify istemcide hesaplanmıyor ya da sunucuya güveniyor")
        return 1
    print(f"✅ SK ADALET — Verify yerelde (SKZar.atisDogru, {len(cagri)} çağrı) · "
          f"{len(swiftler)} dosyada sunucu karar alanı 0")
    return 0


sys.exit(main())
