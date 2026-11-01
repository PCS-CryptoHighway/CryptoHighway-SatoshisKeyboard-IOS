#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KANON DIŞI HAM HEX (G2 · kaynakta renk üyeliği)

═══ NEDEN VAR — BİR NÖBETİN GÖRMEDİĞİ ═══════════════════════════════════════
`kanon_hex_guard` iyi bir kapı ama **tek bir kusuru** arıyor: kanonda OLAN
bir rengin ham kopyasını (`Color(hex: "F59E0B")` yerine `.brandAmber`).
Aradığı liste kanonun KENDİSİ olduğu için, kanonda HİÇ OLMAYAN bir renk
onun gözüne HİÇ GÖRÜNMEZ.

    Color(hex: "35464E")   ← ne Color.swift'te ne KimlikRenkleri'nde
                             HİÇBİR KAPIYA TAKILMIYORDU

Yani iki ayrı kusur vardı ve yalnız biri mandallıydı:
  ① kanon rengini HAM yazmak      → `kanon_hex_guard` (mandal 0)  ✅
  ② kanonda OLMAYAN renk UYDURMAK → HİÇBİR KAPI YOK               🔴

⚠ İkincisi daha ağırdır: birincisi bir KOPYADIR (renk hâlâ doğru),
  ikincisi paletin DIŞINA çıkmaktır. G2 (kanon üyeliği) PİKSELDE
  ölçülüyordu (`kare_uyumu_guard`) ama KAYNAKTA ölçülmüyordu.

═══ ÖLÇÜM (2026-09-14) ═════════════════════════════════════════════════════
    36 kanon hex'i · **72 ayrı kanon DIŞI hex · 101 kullanım**
    (`UpgradeBadge`in `35464E`i düzeltildikten sonra 71 · 100)

⚠ BU BİR SÜPÜRGE DEĞİL BİR MANDALDIR. 71'in hepsi kusur DEĞİL: bazıları
  meşru — atmosfer gradyanları (`DoctrineAtmosphere` 0C0800/060400),
  madalya metalleri (`C0C0C0` gümüş · `CD7F32` bronz), kademe çerçeveleri.
  Hangisinin kanona gireceği GÖRSEL bir karardır ve 100 sahayı kör
  dönüştürmek, bu oturumda 270 satır silen kuralın aynısı olurdu.
  ⇒ Mandal alfabenin BÜYÜMESİNİ engeller; küçültmek serbesttir ve
    nöbet düşen sayıyı kendisi kilitler.

═══ YASALAR ════════════════════════════════════════════════════════════════
  K1  KANON DIŞI HEX ARTMAZ. `hex:` bağlamında geçen, kanonda bulunmayan
      AYRI hex sayısı `TABAN`ı aşamaz. Düşerse taban otomatik kilitlenir.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Kanon hex sayısı `KANON_TABANI`nın altına düşerse palet okunamamıştır;
      o zaman "kanon dışı 0" bir ölçüm değil bir KÖRLÜKTÜR (her renk
      "kanonda yok" ya da hiçbiri sayılmaz).
  V2  Taranan `hex:` satırı `SATIR_TABANI`nın altına düşerse tarama
      DARALMIŞTIR.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Yalnız `hex:` geçen satırlara bakar. `UIColor(red:green:blue:)` ya da
    Asset Catalog'daki bir colorset GÖRÜNMEZ (onun için `olu_colorset_guard`).
  · Bir rengin DOĞRU olduğunu söylemez; kanona ÜYE olup olmadığını sayar.
  · 3 haneli kısa hex (`#FFF`) taranmaz.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
COLOR = KAYNAK / "Extensions&Enums/Color.swift"
KIMLIK = KAYNAK / "Extensions&Enums/KimlikRenkleri.swift"
# M1-C3 (2026-09-24): klavye malzemesi — prototipin `tierPalette.ts` +
# `keyboard.css` renkleri, `SKTema` emsalinde DİZE tablosu. Kanondur:
# `sk_cekirdek_guard` onu prototiple alan alan eşler.
MALZEME = KAYNAK / "SK/Cekirdek/SKKlavyeMalzemesi.swift"
TABAN_DOSYASI = Path(__file__).resolve().parent / "kanon_disi_hex_taban.txt"

KANON_TABANI = 20       # ÖLÇÜLDÜ: 36 kanon hex'i var
SATIR_TABANI = 60       # ÖLÇÜLDÜ: `hex:` geçen satır sayısı bunun üstünde

HAM = re.compile(r'"#?([0-9A-Fa-f]{6})"')


def yorumsuz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def kanon_oku() -> set[str]:
    k: set[str] = set()
    for p in (COLOR, KIMLIK):
        if not p.exists():
            continue
        cs = p.read_text(encoding="utf-8")
        for hx in re.findall(r'Color\(hex:\s*"#?([0-9A-Fa-f]{6})"\)', cs):
            k.add(hx.upper())
        for hx in re.findall(r'=\s*"#?([0-9A-Fa-f]{6})"', cs):
            k.add(hx.upper())
    if MALZEME.exists():
        for hx in re.findall(r'\w+:\s*"([0-9A-Fa-f]{6})"', MALZEME.read_text(encoding="utf-8")):
            k.add(hx.upper())
    return k


def taban_oku() -> int | None:
    if not TABAN_DOSYASI.exists():
        return None
    for satir in TABAN_DOSYASI.read_text(encoding="utf-8").splitlines():
        satir = satir.strip()
        if satir and not satir.startswith("#"):
            return int(satir)
    return None


def taban_yaz(n: int, not_: str) -> None:
    TABAN_DOSYASI.write_text(
        f"{n}\n"
        "# KANON DIŞI HAM HEX MANDALI — kaynakta kanona ÜYE OLMAYAN renk.\n"
        "# Bu sayı ARTAMAZ. Düşürmek serbest ve teşvik edilir: nöbet düşen\n"
        "# sayıyı kendisi kilitler.\n"
        f"# {not_}\n",
        encoding="utf-8")


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    rapor = "--rapor" in sys.argv
    kanon = kanon_oku()

    # ── V1 ───────────────────────────────────────────────────────────────
    if len(kanon) < KANON_TABANI:
        print(f"🔴 VAKUM V1 — yalnız {len(kanon)} kanon hex'i okundu "
              f"(taban {KANON_TABANI}); palet okunamadı.")
        print("   'Kanon dışı 0' burada bir ölçüm değil bir KÖRLÜKTÜR.")
        return 1

    disari: dict[str, int] = {}
    yer: dict[str, str] = {}
    satir_sayisi = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p.resolve() in (COLOR.resolve(), KIMLIK.resolve()):
            continue
        try:
            t = yorumsuz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        for i, satir in enumerate(t.split("\n"), 1):
            if "hex:" not in satir:
                continue
            satir_sayisi += 1
            for hx in HAM.findall(satir):
                H = hx.upper()
                if H in kanon:
                    continue
                disari[H] = disari.get(H, 0) + 1
                yer.setdefault(H, f"{p.relative_to(KAYNAK)}:{i}")

    # ── V2 ───────────────────────────────────────────────────────────────
    if satir_sayisi < SATIR_TABANI:
        print(f"🔴 VAKUM V2 — yalnız {satir_sayisi} `hex:` satırı tarandı "
              f"(taban {SATIR_TABANI}); tarama DARALMIŞ.")
        return 1

    n = len(disari)
    taban = taban_oku()
    print(f"ⓘ KANON DIŞI HEX: {len(kanon)} kanon · **{n} ayrı kanon DIŞI** · "
          f"{sum(disari.values())} kullanım · {satir_sayisi} satır tarandı")
    print("   ⚠ Bu bir SÜPÜRGE DEĞİL bir MANDALDIR: bazıları meşru")
    print("     (atmosfer gradyanı · madalya metali · kademe çerçevesi).")
    print("     Hangisinin kanona gireceği GÖRSEL bir karardır.")
    if rapor:
        for h, k in sorted(disari.items(), key=lambda kv: -kv[1]):
            print(f"   #{h}  ×{k:<3}  {yer[h]}")

    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/kanon_disi_hex_guard.py --ilk-olcum")
            return 1
        taban_yaz(n, "İlk ölçüm 2026-09-14.")
        print(f"ⓘ taban yazıldı: {n} (ilk ölçüm)")
        return 0
    if n > taban:
        print(f"🔴 K1 KANON DIŞI HEX ARTTI: {n} > taban {taban}")
        # ⚠ BURADA ÖLÜ BİR SATIR VARDI ve MUTASYON ONU ÇÖKERTTİ:
        #   `[h for h in disari if h not in (taban_oku() and [])]`
        #   `taban_oku()` 0 döndüğünde `0 and []` → `0` olur ve
        #   `h not in 0` bir TypeError atar. Hiçbir işe yaramayan bir
        #   satır, mandal kırıldığı AN nöbeti çökertiyordu — yani kapı
        #   tam ihtiyaç duyulduğu anda sesini kaybediyordu.
        #   (Ölü kod zararsız değildir: sessizce en kötü anı seçer.)
        for h, k in sorted(disari.items(), key=lambda kv: -kv[1])[:10]:
            print(f"   #{h}  ×{k}  {yer[h]}")
        print("   Renk TOKEN'dan gelir; kanonda olmayan bir hex bir karardır,")
        print("   bir kaçamak değil — kanona YAZILIR ya da token'a çevrilir.")
        return 1
    if n < taban:
        taban_yaz(n, f"MANDAL: {taban} → {n} — kendiliğinden kilitlendi.")
        print(f"🟢 MANDAL SIKILDI: {taban} → {n}")
    return 0


sys.exit(main())
