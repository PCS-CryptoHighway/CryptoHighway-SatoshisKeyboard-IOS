#!/usr/bin/env python3
"""KARE KONTRASTI — okunabilirliği TEORİDEN değil GERÇEK KAREDEN ölç.

Bir metnin `opacity(0.35)` yazması onun ekranda ne kadar göründüğünü
SÖYLEMEZ: altındaki zemin, üstüne binen degrade, kartın dolgusu ve cihazın
renk profili hepsi araya girer. Tek dürüst ölçü, oyuncunun gördüğü
PİKSELDİR.

Bu araç bir PNG karesinden dikdörtgen bir bölge alır ve WCAG kontrast
oranını hesaplar:

    oran = (L_açık + 0.05) / (L_koyu + 0.05)      1.0 … 21.0
    WCAG AA: normal metin ≥ 4.5 · iri metin (≥18pt ya da ≥14pt kalın) ≥ 3.0

MÜREKKEP/KÂĞIT AYRIMI — iddia değil ÖLÇÜM:
  kâğıt   = bölgenin MEDYAN parlaklığı (zemin çoğunluktadır)
  mürekkep= metin zeminden AÇIKSA 95. yüzdelik, KOYUYSA 5. yüzdelik
  Hangisi olduğu, medyanın iki uca uzaklığıyla belirlenir.

⚠ SINIR, YAZILI: kenar yumuşatma (antialias) yüzünden ince bir metnin
  "en açık pikseli" tam renk olmayabilir; bu ölçüm gerçek kontrastın bir
  ÜST SINIRIDIR. Yani "4.5'in altında" demek GÜVENLİDİR; "üstünde" demek
  dikkat ister.

Kullanım:
    python3 tools/numbers/kare_kontrasti.py <png> <x0> <y0> <x1> <y1>
    (koordinatlar 0-1 arası ORAN ya da tam sayı piksel)
"""
import struct
import sys
import zlib
from pathlib import Path


def png_oku(yol: Path):
    """Basit PNG çözücü — 8-bit RGB/RGBA, interlace YOK."""
    ham = yol.read_bytes()
    if ham[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("PNG değil")
    i = 8
    en, boy, derinlik, renk_tipi, interlace = 0, 0, 0, 0, 0
    veri = bytearray()
    while i < len(ham):
        uzunluk = struct.unpack(">I", ham[i:i + 4])[0]
        tip = ham[i + 4:i + 8]
        govde = ham[i + 8:i + 8 + uzunluk]
        if tip == b"IHDR":
            en, boy, derinlik, renk_tipi, _, _, interlace = struct.unpack(
                ">IIBBBBB", govde)
        elif tip == b"IDAT":
            veri += govde
        elif tip == b"IEND":
            break
        i += 12 + uzunluk
    if derinlik != 8 or interlace != 0 or renk_tipi not in (2, 6):
        raise ValueError(f"desteklenmeyen PNG (derinlik {derinlik} "
                         f"tip {renk_tipi} interlace {interlace})")
    kanal = 3 if renk_tipi == 2 else 4
    çiğ = zlib.decompress(bytes(veri))
    satir_uz = en * kanal
    çıktı = bytearray(boy * satir_uz)
    onceki = bytearray(satir_uz)
    p = 0
    for y in range(boy):
        filtre = çiğ[p]
        p += 1
        satir = bytearray(çiğ[p:p + satir_uz])
        p += satir_uz
        if filtre == 1:
            for x in range(kanal, satir_uz):
                satir[x] = (satir[x] + satir[x - kanal]) & 0xFF
        elif filtre == 2:
            for x in range(satir_uz):
                satir[x] = (satir[x] + onceki[x]) & 0xFF
        elif filtre == 3:
            for x in range(satir_uz):
                sol = satir[x - kanal] if x >= kanal else 0
                satir[x] = (satir[x] + ((sol + onceki[x]) >> 1)) & 0xFF
        elif filtre == 4:
            for x in range(satir_uz):
                a = satir[x - kanal] if x >= kanal else 0
                b = onceki[x]
                c = onceki[x - kanal] if x >= kanal else 0
                pp = a + b - c
                pa, pb, pc = abs(pp - a), abs(pp - b), abs(pp - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                satir[x] = (satir[x] + pr) & 0xFF
        çıktı[y * satir_uz:(y + 1) * satir_uz] = satir
        onceki = satir
    return en, boy, kanal, çıktı


def parlaklik(r, g, b):
    """WCAG bağıl parlaklık."""
    def kanal(c):
        c /= 255.0
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * kanal(r) + 0.7152 * kanal(g) + 0.0722 * kanal(b)


def main() -> int:
    if len(sys.argv) != 6:
        print(__doc__)
        return 2
    yol = Path(sys.argv[1])
    en, boy, kanal, pix = png_oku(yol)

    def koord(s, tavan):
        f = float(s)
        return int(round(f * tavan)) if 0 <= f <= 1 else int(f)

    x0, y0 = koord(sys.argv[2], en), koord(sys.argv[3], boy)
    x1, y1 = koord(sys.argv[4], en), koord(sys.argv[5], boy)
    x0, x1 = max(0, min(x0, x1)), min(en, max(x0, x1))
    y0, y1 = max(0, min(y0, y1)), min(boy, max(y0, y1))

    L = []
    for y in range(y0, y1):
        taban = y * en * kanal
        for x in range(x0, x1):
            o = taban + x * kanal
            L.append(parlaklik(pix[o], pix[o + 1], pix[o + 2]))
    if not L:
        print("🔴 BÖLGE BOŞ — ölçüm yok (bu 'temiz' değil KÖRLÜKTÜR).")
        return 1
    L.sort()
    n = len(L)
    medyan = L[n // 2]
    p05, p95 = L[int(n * 0.05)], L[int(n * 0.95)]
    # mürekkep hangi uçta: medyan hangisine UZAKSA
    if (p95 - medyan) >= (medyan - p05):
        murekkep, kagit, yon = p95, medyan, "metin zeminden AÇIK"
    else:
        murekkep, kagit, yon = p05, medyan, "metin zeminden KOYU"
    acik, koyu = max(murekkep, kagit), min(murekkep, kagit)
    oran = (acik + 0.05) / (koyu + 0.05)

    print(f"ⓘ KARE KONTRASTI — {yol.name}  ({en}×{boy})")
    print(f"   bölge  x {x0}–{x1}  ·  y {y0}–{y1}   ({n} piksel)")
    print(f"   {yon}")
    print(f"   kâğıt (medyan) L={kagit:.4f}   mürekkep L={murekkep:.4f}")
    print(f"\n   KONTRAST ORANI  {oran:.2f} : 1")
    print(f"   WCAG AA normal metin ≥ 4.5   ·   iri metin ≥ 3.0")
    if oran < 3.0:
        print(f"   🔴 3.0'ın ALTINDA — iri metin eşiğini bile geçmiyor.")
    elif oran < 4.5:
        print(f"   🟡 3.0–4.5 arası — yalnız İRİ metin için geçerli.")
    else:
        print(f"   ✅ 4.5 üstü.")
    print("\n   ⚠ Kenar yumuşatma yüzünden bu bir ÜST SINIRDIR: 'altında'")
    print("     demek güvenli, 'üstünde' demek dikkat ister.")
    return 0


# ⚠ BU BİR NÖBET DEĞİL, bir OKUMA aletidir: argüman ister.
#   Keşif deseni (`sys.exit(main())`) BİLEREK kırıldı — yoksa
#   `nobetler.sh` onu nöbet sanıp argümansız koşar ve kırmızı yanar.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
