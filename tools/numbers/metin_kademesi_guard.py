"""METİN KADEMESİ NÖBETİ — adsız α yalnız AZALIR (hüküm 21.255).

🔴 NİYE VAR
`Color.swift`e üç kademe eklendi (`metinBirincil` · `metinIkincil` ·
`metinUcuncul`) çünkü ölçüm şunu gösterdi: 250 taşıyıcı ihlalin %94'ü yalnız
DÖRT α değerindeydi. Yani adı olmayan tek bir karar 250 kez elle yazılmıştı.

Ama BİR AD TEK BAŞINA HİÇBİR ŞEY DEĞİŞTİRMEZ. Kapı olmazsa yarın 251. yer
yine `.opacity(0.4)` diye yazılır ve kademe ölü doğar.
("hatırlamak mekanizma değildir" — kapsamı elle yazmak yerine MANDALLA)

YASA
  Y0 VAKUM   Ölçülen yüzey sayısı tabanın çok altındaysa nöbet KÖRDÜR.
  Y1 MANDAL  Taşıyıcı metne uygulanan ADSIZ düşük α sayısı yalnız DÜŞER.
             Taban `metin_kademesi_taban.txt`. Hedef: 0.

⚠ NE DEĞİLDİR: bu nöbet bir α'nın DOĞRU olduğunu söylemez. Yalnız ADSIZ
  olanları sayar. Adlandırılmış kademeler (`metinIkincil` vb.) sayılmaz —
  onların değeri tek yerde durur ve orada tartışılır.

⚠ SAYILMAYANLAR ve NİYE:
  · ŞEKİL dolgusu (`RoundedRectangle().foregroundStyle(...)`) — metin değil
  · GÖLGE kopyası (oyma tekniği, `.offset` ile arkada) — taşıyıcı öndeki
  · İKON (`Image(systemName:)`) — WCAG'de metin değil
  · kasten sönük KİLİTLİ/devre dışı durum — WCAG muaf tutar
  Dördü de 21.252-254'te ölçülerek ayrıldı; burada tekrar ayrılır.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"
TABAN = Path(__file__).with_name("metin_kademesi_taban.txt")

YORUM = ("//", "///", "*")
TABAN_ALFA = 0.5  # bunun altı bir metin kademesi DEĞİLDİR (21.255)

KAP = re.compile(
    r'\.(?:foregroundStyle|foregroundColor|tint)\s*\(\s*'
    r'(?:Color\s*\.\s*)?\.?(\w+)\s*\.opacity\(\s*(0?\.\d+)\s*\)'
)
SEKIL = re.compile(
    r'\b(?:RoundedRectangle|Rectangle|Circle|Capsule|Ellipse|Path|'
    r'UnevenRoundedRectangle|ContainerRelativeShape)\s*[\(\{]|'
    r'\.(?:background|overlay|fill|mask|strokeBorder)\s*\('
)
METIN = re.compile(r'\b(?:Text|Label|TextField|SecureField|TextEditor)\s*\(|'
                   r'\.font\s*\(|\bImage\s*\(\s*systemName')
IKON = re.compile(r'\bImage\s*\(\s*systemName')
GOLGE = re.compile(r'\.offset\s*\(')
KOYU = {"black", "colorBlack", "deepNavy", "inkOnAccent", "colorTabBar"}
SONUK = re.compile(
    r'(?:locked|isLocked|kilitli|disabled|isDisabled|unavailable|'
    r'comingSoon|yakinda|forging|coming|inactive|pasif|placeholder|'
    r'notOwned|unowned|sahipDegil|unforged|dovulmemis)', re.IGNORECASE
)


def alici_metin_mi(sat: list[str], i: int) -> bool:
    for j in range(max(0, i - 2), min(len(sat), i + 1)):
        if IKON.search(sat[j]):
            return False
    s = sat[i]
    if SEKIL.search(s):
        return False
    if METIN.search(s):
        return True
    for j in range(i - 1, max(-1, i - 7), -1):
        if sat[j].strip().startswith(YORUM):
            continue
        if SEKIL.search(sat[j]):
            return False
        if METIN.search(sat[j]):
            return True
    return False


def elenir_mi(sat: list[str], i: int, jeton: str) -> bool:
    if jeton in KOYU:
        for j in range(max(0, i - 1), min(len(sat), i + 2)):
            if GOLGE.search(sat[j]):
                return True
    for j in range(max(0, i - 8), min(len(sat), i + 3)):
        if sat[j].strip().startswith(YORUM):
            continue
        if SONUK.search(sat[j]):
            return True
    return False


def say() -> tuple[int, int, list[str]]:
    dosyalar = sorted(AGAC.rglob("*.swift"))
    yuzey = 0
    adsiz: list[str] = []
    for p in dosyalar:
        sat = p.read_text(encoding="utf-8", errors="ignore").split("\n")
        yol = str(p.relative_to(KOK))
        for i, s in enumerate(sat):
            if s.strip().startswith(YORUM) or ".opacity(" not in s:
                continue
            for m in KAP.finditer(s):
                jeton, a = m.group(1), float(m.group(2))
                if not alici_metin_mi(sat, i):
                    continue
                yuzey += 1
                if a >= TABAN_ALFA:
                    continue
                if elenir_mi(sat, i, jeton):
                    continue
                adsiz.append(f"{yol}:{i + 1}  .{jeton}.opacity({a})")
    return len(dosyalar), yuzey, adsiz


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    dosya, yuzey, adsiz = say()

    # ── Y0 VAKUM: konu yoksa hüküm de yok
    if dosya < 300 or yuzey < 200:
        print(f"🔴 Y0 VAKUM — {dosya} dosya · {yuzey} metin yüzeyi.")
        print("   Bu bir 'temiz' DEĞİL bir ÖLÇEMEYİŞTİR: ağaç ya da desen bozuk.")
        return 1

    if not TABAN.exists():
        TABAN.write_text(f"{len(adsiz)}\n", encoding="utf-8")
        print(f"ⓘ TABAN KURULDU: {len(adsiz)}")
        return 0
    taban = int(TABAN.read_text(encoding="utf-8").strip().split()[0])

    print(f"ⓘ METİN KADEMESİ — {dosya} dosya · {yuzey} metin yüzeyi tarandı")
    print(f"   adsız α < {TABAN_ALFA} (taşıyıcı metinde): {len(adsiz)}  [taban {taban}]")
    print(f"   kanon kademe: metinBirincil 19.20 · metinIkincil 7.62 · "
          f"metinUcuncul 5.30")

    # ── Y1 MANDAL: yalnız DÜŞER
    if len(adsiz) > taban:
        print(f"\n🔴 Y1 MANDAL KIRILDI: {len(adsiz)} > taban {taban} — "
              f"{len(adsiz) - taban} YENİ adsız α.")
        for x in adsiz[:10]:
            print(f"      {x}")
        print("   Çare: `.colorTextDark.opacity(0.4)` yerine `.metinIkincil`.")
        return 1
    if len(adsiz) < taban:
        TABAN.write_text(f"{len(adsiz)}\n", encoding="utf-8")
        print(f"\n✅ MANDAL DÜŞTÜ: {taban} → {len(adsiz)}  (taban tazelendi)")
        return 0
    print(f"\n✅ METİN KADEMESİ MANDALI TUTUYOR: {len(adsiz)} = taban {taban}")
    print("   ⚠ Bu yeşil 'metin okunuyor' DEMEZ — 'adsız α ARTMADI' der.")
    return 0


sys.exit(main())
