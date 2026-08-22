#!/usr/bin/env python3
"""
ÇIPLAK PRINT NÖBETİ — GEREK-1262 (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`anayasa.json` GEREK-1262: *"Production kodda çıplak `print` bulunamaz;
`#if DEBUG` ile sarılmalı."* İhlalin görünüşü: **cihaz konsoluna iş verisi
sızar.** Bir `print(user)` ya da `print(response)` satırı, Release derlemede
de çalışır ve bakiye/token/e-posta gibi veriyi cihaz loglarına yazar — sızıntı
sessizdir, hiçbir ekranda görünmez.

Ölçüldü (2026-08-23): **bugün 0 ihlal.** Yani bu nöbet borç kapatmıyor,
KAZANIMI KİLİTLİYOR. Sıfırdayken konan kapı ucuzdur; borç birikince konan
kapı ya gürültülü olur ya hiç konmaz.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `#if DEBUG` DIŞINDA hiçbir `print(` çağrısı yok.
2. ⓘ Yorum satırındaki `print(` sayılmaz — bir yorum kodu taklit edebilir
   ([[feedback-yokluk-iddiasi]]: aynı sınıf bir guard'ın sınırını 47 satır
   kaydırmıştı).
3. ⓘ Dize içindeki `print(` sayılmaz (`"use print( here)"` gibi).

⚠ KAPSAM: yalnız `CryptoHighway/**/*.swift` (üretim hedefi). `tools/`,
`build/` ve `#Preview` blokları dışarıdadır — `#Preview` gövdesi Release'e
derlenmez.

⚠ NEDEN `os_log`/`logger` ÖNERİLMİYOR: bu depoda üretim tarafı zaten sessiz;
kural "logla ama düzgün logla" değil, "üretimde konsola yazma". Bir ihlal
bulunursa doğru düzeltme ya `#if DEBUG` ile sarmak ya satırı SİLMEKTİR.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

DEBUG_BLOK = re.compile(r"#if\s+DEBUG(.*?)#endif", re.S)
PREVIEW_BLOK = re.compile(r"#Preview\s*(?:\([^)]*\))?\s*\{")
PRINT = re.compile(r"(?<![\w.])print\s*\(")


def maskele(src: str) -> str:
    """Yorumların ve dizelerin İÇİNİ boşlukla doldur; uzunluğu KORU.

    Uzunluk korunmalı: satır numarası `src[:pos].count("\\n")` ile
    hesaplanıyor ve maskeleme offsetleri kaydırırsa rapor yanlış satırı
    gösterir — bulgu doğru, adresi yanlış olur.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == '"':
            j = i + 1
            while j < n:
                if src[j] == "\\":
                    j += 2
                    continue
                if src[j] == '"' or src[j] == "\n":
                    break
                j += 1
            for k in range(i, min(j + 1, n)):
                if src[k] != "\n":
                    out[k] = " "
            i = j + 1
        elif c == "/" and i + 1 < n and src[i + 1] == "/":
            while i < n and src[i] != "\n":
                out[i] = " "
                i += 1
        elif c == "/" and i + 1 < n and src[i + 1] == "*":
            derin = 1
            out[i] = out[i + 1] = " "
            i += 2
            while i < n and derin:
                if src.startswith("/*", i):
                    derin += 1
                    out[i] = out[i + 1] = " "
                    i += 2
                    continue
                if src.startswith("*/", i):
                    derin -= 1
                    out[i] = out[i + 1] = " "
                    i += 2
                    continue
                if src[i] != "\n":
                    out[i] = " "
                i += 1
        else:
            i += 1
    return "".join(out)


def blok_araliklari(kod: str) -> list[tuple[int, int]]:
    """`#if DEBUG…#endif` ve `#Preview { … }` aralıkları (Release'e girmez)."""
    araliklar = [(m.start(), m.end()) for m in DEBUG_BLOK.finditer(kod)]
    for m in PREVIEW_BLOK.finditer(kod):
        # Süslü parantez dengesiyle blok sonunu bul.
        d, i = 0, m.end() - 1
        while i < len(kod):
            if kod[i] == "{":
                d += 1
            elif kod[i] == "}":
                d -= 1
                if d == 0:
                    araliklar.append((m.start(), i + 1))
                    break
            i += 1
    return araliklar


def main() -> int:
    if not KAYNAK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK} yok — yol yanlış.")
        return 1

    dosyalar = [p for p in KAYNAK.rglob("*.swift") if "/build/" not in str(p)]

    # 🔴 VAKUM 1: hiç dosya taranmadıysa "0 ihlal" iyi haber DEĞİLDİR.
    if len(dosyalar) < 100:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası bulundu — tarama yola çıkmamış.")
        return 1

    # 🔴 VAKUM 2: dedektör körlüğü. Maskeleyici gövdeyi de yutuyorsa nöbet sağır.
    if PRINT.search(maskele('let a = 1  // print(secret)')):
        print("🔴 DEDEKTÖR KÖR: yorum içindeki print kod sayılıyor.")
        return 1
    if not PRINT.search(maskele('print(secret)')):
        print("🔴 DEDEKTÖR KÖR: gerçek print çağrısı görülmüyor.")
        return 1

    ihlaller: list[str] = []
    debug_sarili = 0
    for p in dosyalar:
        try:
            ham = p.read_text(encoding="utf-8")
        except OSError:
            continue
        if "print(" not in ham:
            continue
        kod = maskele(ham)
        araliklar = blok_araliklari(kod)
        for m in PRINT.finditer(kod):
            if any(a <= m.start() < b for a, b in araliklar):
                debug_sarili += 1
                continue
            satir = kod[: m.start()].count("\n") + 1
            metin = ham.split("\n")[satir - 1].strip()
            ihlaller.append(f"{p.relative_to(IOS_KOK)}:{satir}  {metin[:80]}")

    if ihlaller:
        print(f"🔴 ÇIPLAK PRINT: {len(ihlaller)} — Release'de cihaz konsoluna yazar\n")
        for i in ihlaller[:20]:
            print(f"   ✕ {i}")
        if len(ihlaller) > 20:
            print(f"   … +{len(ihlaller) - 20} tane daha")
        print("\n   Düzeltme: `#if DEBUG` ile sar ya da satırı SİL.")
        return 1

    print("✅ ÇIPLAK PRINT YOK")
    print(f"   · {len(dosyalar)} Swift dosyası tarandı")
    print(f"   · `#if DEBUG`/`#Preview` içinde bulunan ve MEŞRU sayılan: {debug_sarili}")
    print("   · yorum ve dize içindeki `print(` sayılmadı (dedektör körlüğü ölçüldü)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
