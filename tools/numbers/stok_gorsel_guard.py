#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — STOK/3B GÖRSEL (G-serisi · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader (2026-09-13): *"o kadar kopuk ki görsel deneyim."*

`Ayarlar`ın yükseltme kartında parlak, 3B render edilmiş, mor+altın bir
stok hediye kutusu duruyordu; `Bakım` ekranında gradyanlı bir stok alet
kutusu. Oyun ise DÜZ, KOYU, mono/piksel bir dünya. Bir görsel de bir
CÜMLEDİR: yabancı stil yabancı RENK de taşır.

🔴 VE BEN BU BORCU "ÖLÇÜLEMEZ" DİYE YAZMIŞTIM (21.185):
   *"görsel stil kaynaktan sayılamaz, kare kare bakmak gerekir"*.
   YANLIŞTI. Kaynaktan sayılamaz ama **PİKSELDEN sayılabilir** — ve
   saf-Python PNG çözücü `kare_uyumu_guard`da zaten duruyordu.
   ⇒ "Ölçülemez" bir sonuç değil, bir ARAÇ EKSİKLİĞİ beyanıdır.

═══ İMZA — üç ölçü, tahmin değil ══════════════════════════════════════════
  ① RENK SAYISI  gradyan + spekular ışık binlerce ton üretir; düz bir
                 piksel/vektör varlık onlarca ton taşır.
  ② YUMUŞAK KENAR  3B gölge geniş bir YARI SAYDAM halka bırakır
                 (0 < alfa < 255 oranı yüksek). Düz varlıkta alfa
                 çoğunlukla 0 ya da 255'tir.
  ③ DOYGUNLUK    stok emoji görselleri yüksek doygunlukta geniş alan taşır.

⚠ BU BİR STİL YARGISI DEĞİL BİR ŞÜPHE LİSTESİDİR. Araç KARAR VERMEZ,
  ADAY GÖSTERİR; hüküm GÖZLE bakılarak verilir. Nitekim ilk taramada
  `mineriftcolored.png` 🔴 çıktı ve BAKINCA aklandı: düz koyu bir glif,
  yüksek "yarı saydam" oranı bir 3B gölge değil oyunun KENDİ nane
  parıltısıydı. Eşik tek başına hüküm veremez.

═══ YASALAR ════════════════════════════════════════════════════════════════
  S1  EKRANDA STOK GÖRSEL ARTMAZ. Swift'ten REFERANS VERİLEN ve şüphe
      puanı ≥ `SUPHE_ESIGI` olan varlık sayısı `EKRAN_TABANI`nı aşamaz.
      ⚠ Kullanılmayan varlık bu sayıya GİRMEZ: ağaçta duran bir dosya
        oyuncuya görünmez (ve 21.137 silmeyi yasaklıyor).

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Okunan PNG sayısı `TARAMA_TABANI`nın altına düşerse tarama
      DARALMIŞTIR → kırmızı. ("0 şüpheli" ile "hiç okumadım" aynı şekle
      sahip olamaz.)
  V2  ÇIPA: `gift-box.png` ağaçta duruyor ve BİLİNEN bir stok görseldir
      (3356 ton · %76,7 doygunluk). Şüphe puanı eşiği geçmezse ölçüm
      kördür — çünkü o dosya tam da yakalanması gereken şeydir.
  V3  REFERANS TARAMASI AYAKTA. Swift'te bulunan dize sayısı
      `REFERANS_TABANI`ın altına düşerse "ekranda değil" hükmü dayanaksız
      kalır ve S1 SAHTE bir sıfır üretir. Bu kapıyı bir MUTASYON doğurdu:
      taramayı daralttığımda nöbet kırmızı yanmıyor, sessizce yeşil
      kalıyordu.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · JPEG/PDF/SVG varlıklar taranmaz; yalnız PNG.
  · Bir varlığın EKRANDA NE KADAR BÜYÜK göründüğü ölçülmez — 16pt bir
    rozet ile 104pt bir kahraman aynı sayılır.
  · Referans taraması Swift'te GEÇEN her dizeyi adaydır sayar. Fazladan
    sayabilir (bir varlık adı yorumda/anahtarda geçebilir) ama EKSİK
    saymaz — ilk hâli `Image("ad")` arıyordu ve
    `Image(x ?? (k ? "mineriftcolored" : "minerift"))` biçimini GÖRMÜYORDU.
    Mandal o körlük sayesinde 0 görünüyordu; sayı ürünün değil ARACIN hâliydi.
  · Paletli PNG (`ct=3`) desteği SONRADAN eklendi: 84 varlığın 23'ü
    okunamıyordu ve bu ölçümü olduğundan temiz gösteriyordu.
"""

from __future__ import annotations

import re
import struct
import sys
import zlib
from itertools import accumulate
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
VARLIK = KAYNAK / "Assets.xcassets"
CIPA_ADI = "gift-box.png"

SUPHE_ESIGI = 4
EKRAN_TABANI = 1        # ÖLÇÜLDÜ 2026-09-14, iki söküm SONRASI.
                        # `gift-box` ve `equipment` ekrandan çıktı.
                        # KALAN TEK ADAY: `mineriftcolored.png` (puan 4) —
                        # ve o GÖZLE AKLANDI: düz koyu bir glif, yüksek
                        # yarı-saydamlık bir 3B gölge DEĞİL oyunun KENDİ
                        # nane parıltısı. Eşik hüküm vermez, aday gösterir.
                        # ⚠ Taban 0 yazmak, onu ARACIN KÖRLÜĞÜNE dayanarak
                        #   "yok" saymak olurdu.
TARAMA_TABANI = 100     # ÖLÇÜLDÜ 2026-10-27 (Blok 511): 100 PNG'nin 100'ü
                        # çözülüyor (RGBA 77 · paletli 23). Eski 70, 84 PNG
                        # varken yazılmıştı ve varlık eklendikçe gerçeğin
                        # ALTINDA kaldı: palet desteği sökülünce 77 okunuyor,
                        # 77 ≥ 70 → mutant KAÇIYORDU (4/5). Varlık silinirse
                        # (eksiltme yasak) taban bilerek aynı commit'te iner.
REFERANS_TABANI = 4000  # 🔴 ÜÇÜNCÜ VAKUM KAPISI, ölçüldü: Swift'te 6110 dize.
                        # MUTASYON BİR BOŞLUK GÖSTERDİ: referans taraması
                        # daralınca her varlık "ekranda değil" sayılıyor,
                        # S1 sıfır buluyor ve nöbet SESSİZCE YEŞİL kalıyordu
                        # (exit 0). Bir mandalın sıfırı, ancak sayımın
                        # AYAKTA olduğu kanıtlanırsa iyi haberdir.


_BAYT = (0xFF).__and__


def png_oku(yol: Path) -> tuple[int, int, bytes, int]:
    """8-bit RGB / RGBA / PALETLİ, interlace'siz PNG → (w, h, piksel, bpp).

    ⚠ PALET DESTEĞİ SONRADAN EKLENDİ: ilk taramada 84 varlığın **23'ü**
      `ct=3` (paletli) diye okunamadı ve bir KÖR NOKTA olarak duruyordu.
      Kör nokta bırakmak, ölçümü olduğundan temiz gösterir.
    """
    d = yol.read_bytes()
    if d[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("PNG değil")
    i, w, h, veri = 8, 0, 0, bytearray()
    ct = 6
    palet = b""
    trns = b""
    while i + 8 <= len(d):
        ln = struct.unpack(">I", d[i:i + 4])[0]
        typ = d[i + 4:i + 8]
        govde = d[i + 8:i + 8 + ln]
        if typ == b"IHDR":
            w, h, bd, ct, _cm, _fl, il = struct.unpack(">IIBBBBB", govde[:13])
            if bd != 8 or ct not in (2, 3, 6) or il != 0:
                raise ValueError(f"bd={bd} ct={ct} il={il}")
        elif typ == b"PLTE":
            palet = govde
        elif typ == b"tRNS":
            trns = govde
        elif typ == b"IDAT":
            veri += govde
        elif typ == b"IEND":
            break
        i += 12 + ln
    if w == 0 or not veri:
        raise ValueError("IHDR/IDAT yok")

    bpp = {2: 3, 3: 1, 6: 4}[ct]
    ham = zlib.decompress(bytes(veri))
    uzunluk = w * bpp
    cikti = bytearray(h * uzunluk)
    onceki = bytearray(uzunluk)
    m7 = int.from_bytes(b"\x7f" * uzunluk, "big")
    m8 = int.from_bytes(b"\x80" * uzunluk, "big")
    p = 0
    for y in range(h):
        f = ham[p]; p += 1
        satir = bytearray(ham[p:p + uzunluk]); p += uzunluk
        # Blok 505: Sub ve Up yorumlayıcı döngüsünden çıktı (pre-push'un en
        # yavaş nöbetleriydi). Sub = kanal başına önek toplamı mod 256
        # (`accumulate` + `& 0xFF`, C'de); Up = iki satırın bayt bayt toplamı,
        # taşmasız SWAR: alt 7 bit toplanır, üst bit XOR ile kurulur. Sonuç
        # eski döngüyle bayt bayt aynı (bütün varlıklarda karşılaştırıldı).
        if f == 1:
            for kanal in range(bpp):
                satir[kanal::bpp] = bytes(map(_BAYT, accumulate(satir[kanal::bpp])))
        elif f == 2:
            xs, ys = int.from_bytes(satir, "big"), int.from_bytes(onceki, "big")
            satir = bytearray(
                (((xs & m7) + (ys & m7)) ^ ((xs ^ ys) & m8)).to_bytes(uzunluk, "big"))
        elif f == 3:
            for x in range(uzunluk):
                sol = satir[x - bpp] if x >= bpp else 0
                satir[x] = (satir[x] + ((sol + onceki[x]) >> 1)) & 0xFF
        elif f == 4:
            for x in range(min(bpp, uzunluk)):   # sol/sol-üst 0 → öngörü = üst
                satir[x] = (satir[x] + onceki[x]) & 0xFF
            # Blok 505: `x >= bpp` sınavı döngü dışına alındı, `abs` yerel; Paeth
            # öngörüsü (PNG §9.4) aynı, yalnız yorumlayıcı yükü azaldı.
            _abs = abs
            for x in range(bpp, uzunluk):
                a = satir[x - bpp]
                b = onceki[x]
                c = onceki[x - bpp]
                pa, pb, pc = _abs(b - c), _abs(a - c), _abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                satir[x] = (satir[x] + pr) & 0xFF
        elif f != 0:
            raise ValueError(f"filtre {f}")
        cikti[y * uzunluk:(y + 1) * uzunluk] = satir
        onceki = satir

    if ct == 3:                       # PALET → RGBA8 aç
        if not palet:
            raise ValueError("paletli ama PLTE yok")
        rgba = bytearray(w * h * 4)
        for k in range(w * h):
            idx = cikti[k]
            o = idx * 3
            rgba[k * 4] = palet[o]
            rgba[k * 4 + 1] = palet[o + 1]
            rgba[k * 4 + 2] = palet[o + 2]
            rgba[k * 4 + 3] = trns[idx] if idx < len(trns) else 255
        return w, h, bytes(rgba), 4
    return w, h, bytes(cikti), bpp


def suphe(yol: Path) -> tuple[int, dict]:
    w, h, px, bpp = png_oku(yol)
    renk: set = set()
    yari = gorunur = doygun = n = 0
    adim = max(1, (w * h) // 40000)
    for i in range(0, w * h, adim):
        o = i * bpp
        r, g, b = px[o], px[o + 1], px[o + 2]
        a = px[o + 3] if bpp == 4 else 255
        n += 1
        if 8 < a < 248:
            yari += 1
        if a > 8:
            gorunur += 1
            renk.add((r >> 2, g >> 2, b >> 2))
            enb, enk = max(r, g, b), min(r, g, b)
            if enb > 90 and (enb - enk) / max(1, enb) > 0.45:
                doygun += 1
    yari_y = 100 * yari / max(1, n)
    doy_y = 100 * doygun / max(1, gorunur)
    puan = 0
    if len(renk) > 600:
        puan += 2
    elif len(renk) > 250:
        puan += 1
    if yari_y > 18:
        puan += 2
    elif yari_y > 10:
        puan += 1
    if doy_y > 35:
        puan += 1
    return puan, {"renk": len(renk), "yari": yari_y, "doygun": doy_y,
                  "w": w, "h": h}


def kullanilanlar() -> set[str]:
    """Swift'te ADI GEÇEN varlıklar.

    🔴 İLK HÂLİ `Image\("ad"\)` ARIYORDU ve bir körlük taşıyordu:

        Image(selectedBodyImageName ?? (imageColored ? "mineriftcolored" : "minerift"))

    Ad bir İFADENİN içinde kuruluyor; desen eşleşmiyor ve varlık
    "ekranda değil" sayılıyordu. Mandal o körlük sayesinde 0 görünüyordu —
    yani sayı ürünün değil ARACIN hâliydi (bu oturumda üçüncü kez).
    ⇒ Artık Swift'te GEÇEN her dize adayıdır. Daha gevşek ama DÜRÜST:
      fazladan sayar, eksik saymaz.
    """
    adlar: set[str] = set()
    desen = re.compile(r'"([A-Za-z0-9_][\w .\-]{1,60})"')
    for p in KAYNAK.rglob("*.swift"):
        try:
            t = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
        adlar |= set(desen.findall(t))
    return adlar


def main() -> int:
    rapor = "--rapor" in sys.argv
    kullanilan = kullanilanlar()

    okundu = 0
    okunamadi: list[str] = []
    supheli_ekranda: list[str] = []
    supheli_atil: list[str] = []
    cipa_puani = -1

    for p in sorted(VARLIK.rglob("*.png")):
        try:
            puan, m = suphe(p)
        except Exception as e:
            okunamadi.append(f"{p.name}: {str(e)[:40]}")
            continue
        okundu += 1
        if p.name == CIPA_ADI:
            cipa_puani = puan
        if m["w"] * m["h"] < 1024 or puan < SUPHE_ESIGI:
            continue
        ad = p.parent.stem                      # <ad>.imageset
        satir = (f"{p.relative_to(VARLIK)}  puan {puan} · "
                 f"{m['renk']} ton · yarı %{m['yari']:.1f} · "
                 f"doygun %{m['doygun']:.1f}")
        (supheli_ekranda if ad in kullanilan else supheli_atil).append(satir)

    print(f"ⓘ STOK/3B GÖRSEL: {okundu} PNG okundu (taban {TARAMA_TABANI}) · "
          f"okunamayan {len(okunamadi)}")
    print(f"   şüphe eşiği {SUPHE_ESIGI} · EKRANDA referans verilen şüpheli: "
          f"{len(supheli_ekranda)} (taban {EKRAN_TABANI})")
    print(f"   ağaçta duran ama EKRANDA OLMAYAN şüpheli: {len(supheli_atil)} "
          f"(sayıya girmez — 21.137 silmeyi yasaklıyor)")
    print(f"   çıpa `{CIPA_ADI}` puanı: {cipa_puani} · "
          f"referans taraması {len(kullanilan)} dize (taban {REFERANS_TABANI})")
    print("   ⚠ Bu bir STİL YARGISI değil bir ŞÜPHE listesidir; hüküm GÖZLE")
    print("     verilir (ilk taramada `mineriftcolored` 🔴 çıkıp AKLANMIŞTI:")
    print("     yüksek yarı-saydamlık 3B gölge değil oyunun nane parıltısıydı).")
    if rapor:
        for s in supheli_ekranda + supheli_atil:
            print(f"   · {s}")
        for s in okunamadi[:10]:
            print(f"   ⚠ okunamadı: {s}")

    # ── V1 ───────────────────────────────────────────────────────────────
    # 🔴 V1a OKUNAMAYAN = KÖR NOKTA (Blok 511): ağaçta duran bir PNG'yi
    #   çözemeyen tarama, sayı tabanı ne olursa olsun daralmıştır. Taban
    #   tek başına yetmedi — varlık eklendikçe gerçeğin altında kalıyordu.
    if okunamadi:
        print(f"🔴 VAKUM V1 — {len(okunamadi)} PNG okunamadı ({okundu} okundu); "
              f"okunamayan varlık 'şüpheli değil' sayılırdı.")
        for s in okunamadi[:6]:
            print(f"   ⚠ {s}")
        return 1
    if okundu < TARAMA_TABANI:
        print(f"🔴 VAKUM V1 — yalnız {okundu} PNG okundu (taban {TARAMA_TABANI}); "
              f"tarama DARALMIŞ.")
        for s in okunamadi[:6]:
            print(f"   ⚠ {s}")
        return 1

    # ── V2 ───────────────────────────────────────────────────────────────
    if cipa_puani < SUPHE_ESIGI - 1:
        print(f"🔴 VAKUM V2 — ÇIPA `{CIPA_ADI}` şüphe puanı {cipa_puani}, "
              f"beklenen ≥ {SUPHE_ESIGI - 1}. Ölçüm kör.")
        return 1

    # ── V3 ───────────────────────────────────────────────────────────────
    if len(kullanilan) < REFERANS_TABANI:
        print(f"🔴 VAKUM V3 — referans taraması yalnız {len(kullanilan)} dize "
              f"buldu (taban {REFERANS_TABANI}); 'ekranda değil' hükmü "
              f"DAYANAKSIZ.")
        print("   Bir mandalın sıfırı, ancak sayım AYAKTAYSA iyi haberdir.")
        return 1

    # ── S1 ───────────────────────────────────────────────────────────────
    if len(supheli_ekranda) > EKRAN_TABANI:
        print(f"🔴 S1 EKRANDA STOK GÖRSEL: {len(supheli_ekranda)} > {EKRAN_TABANI}")
        for s in supheli_ekranda:
            print(f"   · {s}")
        print("   Bir görsel de bir CÜMLEDİR: yabancı stil yabancı RENK taşır.")
        print("   Çözüm SİLMEK değil, oyunun kabına + glif diline çevirmektir.")
        return 1

    return 0


sys.exit(main())
