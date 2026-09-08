#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""VİTRİNİN SÖZLEŞMESİ — ne SATMADIĞIMIZ, kararın alındığı YERDE yazılı.

Kaynak: TALEP-44 #18 (*"Ekonominin tek cümlelik sözleşmesi vitrinde"*) —
43-ekran emsal analizinin çıkardığı ilke. Emsalde bakiye ile kazanma yolu
arasında sıfır mesafe var; bizde ise en önemli sözümüz bir DOKUNUŞ
ARKASINDAYDI.

🔴 ÖLÇÜM (2026-09-08): sözleşme VARDI — `guide.p1x.i2` *"P1X CANNOT be
purchased with real money"* — ama *"Subscriptions Guide"* modalının içinde.
Yani oyuncunun ödeme kararını verdiği ekranda görünmüyordu. Bir sözleşme,
kararın ALINDIĞI yerde okunmazsa sözleşme değildir.

⚠ VE BU BİR SATIŞ ARACI DEĞİL BİR SINIRDIR. Cümle ne satmadığımızı söyler;
E-05'in (*"ödeme butonunun üstünde baskı aracı olmaz"*) tam tersi yönde
çalışır. Nöbet bu yönü de korur: satırın kıtlık/aciliyet diline kayması
KIRMIZIDIR.

Beş yasa:
  Y1  VİTRİNDE: `PurchaseScreen` sözleşme satırını DOĞRUDAN çiziyor
      (modal/sheet içinde değil) ve dize tablodan geliyor.
  Y2  SINIR CÜMLESİ: satır ne satılMADIĞINI söyler — 'cannot be bought' /
      'satın alınamaz' çekirdeği korunur.
  Y3  ULAŞILABİLİRLİK: 'reachable through gameplay' / 'oynayarak
      ulaşılabilir' — pay-to-win'in yapısal imkânsızlığı beyan edilir.
  Y4  BASKI YOK: kıtlık · aciliyet · geri sayım dili YASAK (E-05 + D-5).
  Y5  REHBER YERİNDE: kısa satır uzun sözleşmenin YERİNE GEÇMEZ —
      `guide.p1x.i2` hâlâ var. Özet, kaynağı silmez.

⚠ VAKUM: tablo/dosya okunamazsa KIRMIZI ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EKRAN = "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"
TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
ANAHTAR = "purchase.economy.contract"
REHBER = "guide.p1x.i2"

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
CIZIM = re.compile(r'Text\(AppLocale\.t\("' + re.escape(ANAHTAR) + r'"\)\)')
SINIR = {"en": re.compile(r"cannot be bought|cannot be purchased", re.I),
         "tr": re.compile(r"satın alınamaz", re.I)}
ULASIM = {"en": re.compile(r"reachable through gameplay", re.I),
          "tr": re.compile(r"oynayarak ulaşılabilir", re.I)}
BASKI = re.compile(
    r"\b(hurry|last chance|only \d+ left|expires in|limited time|act now|"
    r"son şans|acele|tükeniyor|kalan süre|sınırlı süre)\b", re.I)


def _yorum_soy(kaynak: str) -> str:
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _tablo(yol: Path) -> dict:
    out = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def _sheet_govdeleri(kod: str):
    """`.sheet{…}` / `.fullScreenCover{…}` gövdeleri — sözleşme BURADA
    çizilirse 'vitrinde' değil 'dokunuş arkasında' demektir."""
    araliklar = []
    for m in re.finditer(r"\.(?:sheet|fullScreenCover)\s*[({]", kod):
        bas = kod.find("{", m.start())
        if bas == -1:
            continue
        d = 0
        for j in range(bas, len(kod)):
            if kod[j] == "{":
                d += 1
            elif kod[j] == "}":
                d -= 1
                if d == 0:
                    araliklar.append((bas, j))
                    break
    return araliklar


def main() -> int:
    p = KOK / EKRAN
    if not p.exists():
        print(f"🔴 VAKUM: vitrin dosyası yok — {EKRAN}")
        return 2
    kod = _yorum_soy(p.read_text(encoding="utf-8"))

    tablolar = {a: _tablo(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · VİTRİNDE ÇİZİLİYOR, MODALDA DEĞİL ══════════════════════════
    cizimler = list(CIZIM.finditer(kod))
    if not cizimler:
        ihlal.append(
            f"Vitrin sözleşmesi ÇİZİLMİYOR (`{ANAHTAR}` yok) — oyuncu ödeme "
            "kararını, ne satmadığımızı bilmeden veriyor. Sözleşme bir "
            "dokunuş arkasındaysa sözleşme değildir.")
    else:
        sheetler = _sheet_govdeleri(kod)
        for c in cizimler:
            if any(b < c.start() < s for b, s in sheetler):
                ihlal.append(
                    "Sözleşme satırı bir `.sheet`/`.fullScreenCover` İÇİNDE "
                    "çiziliyor — yani yine dokunuş arkasında. Kusurun kendisi "
                    "buydu.")

    # ═══ Y2/Y3 · SINIR + ULAŞILABİLİRLİK ═════════════════════════════════
    for dil, t in tablolar.items():
        deger = t.get(ANAHTAR)
        if not deger:
            ihlal.append(f"`{ANAHTAR}` {dil.upper()} tablosunda YOK.")
            continue
        if not SINIR[dil].search(deger):
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} cümlesi ne satılMADIĞINI "
                f"SÖYLEMİYOR: '{deger}'. Sözleşmenin çekirdeği P1X'in "
                "satılamaz olmasıdır — o düşerse geriye bir reklam kalır.")
        if not ULASIM[dil].search(deger):
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} cümlesi ULAŞILABİLİRLİĞİ "
                f"söylemiyor: '{deger}'. Pay-to-win'in yapısal imkânsızlığı "
                "beyan edilmezse söz yarım kalır.")
        if BASKI.search(deger):
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} cümlesinde kıtlık/aciliyet dili "
                f"var: '{deger}'. Bu satır bir SINIR; satış aracına "
                "çevrilemez (E-05).")

    # ═══ Y5 · REHBER YERİNDE ═════════════════════════════════════════════
    for dil, t in tablolar.items():
        if not t.get(REHBER):
            ihlal.append(
                f"`{REHBER}` {dil.upper()} tablosunda YOK — kısa satır uzun "
                "sözleşmenin YERİNE GEÇMİŞ. Özet, kaynağı silmez.")

    if ihlal:
        print("🔴 VİTRİN SÖZLEŞMESİ KIRIK")
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print(f"✅ Vitrin sözleşmesi yerinde: `{ANAHTAR}` PurchaseScreen'de "
          f"doğrudan çiziliyor (modal DIŞI) · 2 dilde de sınır + "
          f"ulaşılabilirlik cümlesi var · baskı dili 0 · rehber (`{REHBER}`) "
          "korunuyor")
    return 0


sys.exit(main())
