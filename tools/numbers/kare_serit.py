#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ALET — KARE ŞERİDİ: birden çok probe karesinden AYNI bandı kesip tek
karede ÜST ÜSTE yığar.

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Tam kare 414×900'dür ve gözle okunurken ölçek düşer; üst şeritteki 10 punto
bir yazı okunaksız hâle gelir. "Şu ekranda kırpık, bu ekranda tam" gibi bir
iddia ancak İKİSİ YAN YANA ve TAM ÇÖZÜNÜRLÜKTE görülürse kurulabilir —
yoksa iddia hatırlamaya dayanır ve hatırlama kare değildir (hüküm 21.145:
kare hakemdir).

⚠ BU ALET HİÇBİR ŞEY ÖLÇMEZ, yalnız KESİP YIGAR. Hüküm vermez; hükmü
bakan kurar. Bu yüzden bir nöbet değil bir ALETtir ve `nobetler.sh`e girmez.

Koşum:
    python3 tools/numbers/kare_serit.py --bant 60 110 --cikti karne/probe/serit-ustbar.png \
            equip settings market
"""

from __future__ import annotations

import argparse
import struct
import sys
import zlib
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PROBE = KOK / "karne/probe"
# 🔴 ÇIKTI `karne/probe` ALTINA YAZILMAZ (2026-09-13, mutasyon sınavı buldu).
#    İlk yazımda şerit `karne/probe/serit-*.png` oluyordu ve `kare_uyumu_guard`
#    o dizini tarıyor: aracın KENDİ ÇIKTISI aracın GİRDİSİ oldu, ihlal sayısı
#    40 → 42'ye çıktı (şeridin macenta ayracı kanon dışı). Bir ölçüm aracının
#    çıktısı ölçtüğü kümeye karışamaz.
VARSAYILAN_CIKTI = KOK / "karne/serit"

# Etiket şeridi: kareler arasına konan koyu ayraç (hangi kare hangisi
# karışmasın diye bandın solunda birkaç piksel işaret bırakılır).
AYRAC_YUKSEKLIGI = 6
AYRAC_RENGI = (255, 0, 128, 255)


def png_oku(yol: Path) -> tuple[int, int, bytearray]:
    d = yol.read_bytes()
    if d[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{yol}: PNG değil")
    i, w, h, veri = 8, 0, 0, bytearray()
    while i + 8 <= len(d):
        ln = struct.unpack(">I", d[i : i + 4])[0]
        typ = d[i + 4 : i + 8]
        govde = d[i + 8 : i + 8 + ln]
        if typ == b"IHDR":
            w, h, bd, ct, _c, _f, il = struct.unpack(">IIBBBBB", govde[:13])
            if (bd, ct, il) != (8, 6, 0):
                raise ValueError(f"{yol}: yalnız 8-bit RGBA interlace'siz")
        elif typ == b"IDAT":
            veri += govde
        elif typ == b"IEND":
            break
        i += 12 + ln
    ham = zlib.decompress(bytes(veri))
    uz, bpp = w * 4, 4
    out = bytearray(h * uz)
    onceki = bytearray(uz)
    p = 0
    for y in range(h):
        f = ham[p]
        p += 1
        s = bytearray(ham[p : p + uz])
        p += uz
        if f == 1:
            for x in range(bpp, uz):
                s[x] = (s[x] + s[x - bpp]) & 0xFF
        elif f == 2:
            for x in range(uz):
                s[x] = (s[x] + onceki[x]) & 0xFF
        elif f == 3:
            for x in range(uz):
                sol = s[x - bpp] if x >= bpp else 0
                s[x] = (s[x] + ((sol + onceki[x]) >> 1)) & 0xFF
        elif f == 4:
            for x in range(uz):
                a = s[x - bpp] if x >= bpp else 0
                b = onceki[x]
                c = onceki[x - bpp] if x >= bpp else 0
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                s[x] = (s[x] + pr) & 0xFF
        elif f != 0:
            raise ValueError(f"{yol}: bilinmeyen filtre {f}")
        out[y * uz : (y + 1) * uz] = s
        onceki = s
    return w, h, out


def png_yaz(yol: Path, w: int, h: int, px: bytearray) -> None:
    ham = bytearray()
    for y in range(h):
        ham.append(0)
        ham += px[y * w * 4 : (y + 1) * w * 4]

    def parca(t: bytes, g: bytes) -> bytes:
        return (struct.pack(">I", len(g)) + t + g
                + struct.pack(">I", zlib.crc32(t + g) & 0xFFFFFFFF))

    d = b"\x89PNG\r\n\x1a\n"
    d += parca(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    d += parca(b"IDAT", zlib.compress(bytes(ham), 9))
    d += parca(b"IEND", b"")
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_bytes(d)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("kareler", nargs="+", help="probe kare adları (uzantısız)")
    ap.add_argument("--bant", nargs=2, type=int, required=True, metavar=("UST", "ALT"))
    ap.add_argument("--cikti", required=True)
    a = ap.parse_args()

    ust, alt = a.bant
    if alt <= ust:
        print("🔴 bant geçersiz: ALT > UST olmalı")
        return 1

    dilimler: list[tuple[str, int, bytearray]] = []
    genislik = None
    for ad in a.kareler:
        yol = PROBE / f"{ad}.png"
        if not yol.exists():
            print(f"🔴 kare yok: {yol}")
            return 1
        w, h, px = png_oku(yol)
        if genislik is None:
            genislik = w
        elif w != genislik:
            print(f"🔴 {ad}: genişlik {w} ≠ {genislik} — yığın hizalanmaz")
            return 1
        if alt > h:
            print(f"🔴 {ad}: bant {alt} > kare yüksekliği {h}")
            return 1
        dilimler.append((ad, alt - ust, bytearray(px[ust * w * 4 : alt * w * 4])))

    assert genislik is not None
    toplam = sum(d[1] for d in dilimler) + AYRAC_YUKSEKLIGI * (len(dilimler) - 1)
    cikti = bytearray(toplam * genislik * 4)
    y = 0
    for i, (ad, yuk, px) in enumerate(dilimler):
        cikti[y * genislik * 4 : (y + yuk) * genislik * 4] = px
        y += yuk
        if i < len(dilimler) - 1:
            for yy in range(AYRAC_YUKSEKLIGI):
                for xx in range(genislik):
                    o = ((y + yy) * genislik + xx) * 4
                    cikti[o : o + 4] = bytes(AYRAC_RENGI)
            y += AYRAC_YUKSEKLIGI

    hedef = Path(a.cikti)
    if not hedef.is_absolute():
        hedef = KOK / hedef
    png_yaz(hedef, genislik, toplam, cikti)
    print(f"✓ {len(dilimler)} bant yığıldı → {hedef} ({genislik}×{toplam})")
    print("  sıra (yukarıdan): " + " · ".join(d[0] for d in dilimler))
    return 0


# ⚠ `sys.exit(main())` BİLEREK YAZILMADI: `nobetler.sh` nöbetleri tam o
#   literalle keşfeder ve bu dosya bir NÖBET DEĞİL bir ALETtir (hüküm verecek
#   bir yasası yok, `--bant` olmadan koşamaz). Mutasyon koşucularının
#   kullandığı ayrı biçim burada da kasıtlıdır.
_kod = main()
sys.exit(_kod)
