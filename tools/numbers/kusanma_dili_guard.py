#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KUŞANMA KARARI TEK DİLDE (PK-gorsel-30).

Oyuncunun bir slotunu FEDA ETTİĞİ an, oyunun en somut kayıp kararıdır.
O diyalog `ItemStageView`de yaşıyor ve KARIŞIK DİLLİYDİ: başlık + üç slot
satırı HAM İNGİLİZCE, ama aynı diyaloğun İPTAL tuşu ZATEN
`AppLocale.t("common.cancel")` çağırıyordu. Yani Türkçe oyuncu hangi
eşyasını çıkaracağına üç İngilizce satıra bakarak karar veriyordu.
`AppLocale.swift`in kendi başlığı dersi yazıyor: *"karışık dilli tek panel,
o yüzeyin bütün dürüstlük kredisini harcar."*

⚠ Kalemin ifadesi ("altı `dialog` yüzeyi hiçbir görsel gereğin kapsamında
değil") bir ÇATI iddiaydı; ölçüm somut olanı buldu: kuşanma/söküm kararının
yüzeyi. Görsel GEREK yerine DİL BÜTÜNLÜĞÜ çivilendi, çünkü ölçülen kusur
oydu — uydurma bir kapsam yazmak yerine bulunanı kapatmak.

Dört yasa:
  Y1  TAŞIYICI: `confirmationDialog` başlığı HAM literal olamaz.
  Y2  Diyalog gövdesindeki `Button` etiketleri HAM literal olamaz.
  Y3  Anahtarlar İKİ dilde de VAR.
  Y4  VAKUM: dosya/tablo okunamaz ya da diyalog gövdesi ayrıştırılamazsa
      KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
VIEW = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
ANAHTARLAR = ["equip.slotSwap.title", "equip.slotSwap.row",
              "equip.slotSwap.empty"]


def _yorum_soy(kaynak: str) -> str:
    """Yorumları siler — bu dosyanın ikizi olan gerekçe yorumu yasaklı
    biçimi ALINTILIYOR ([[feedback_yorum_kodu_taklit_eder]])."""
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


def main() -> int:
    if not VIEW.exists():
        print("🔴 VAKUM: `ItemStageView.swift` yok.")
        return 2
    kod = _yorum_soy(VIEW.read_text(encoding="utf-8"))
    ihlal = []

    # ═══ Y1 · diyalog başlığı ham olamaz ═════════════════════════════════
    for m in re.finditer(r"\.confirmationDialog\(\s*\n?\s*\"([^\"]+)\"", kod):
        ihlal.append(
            "`confirmationDialog` başlığı HAM literal: \"%s\" — oyuncunun bir "
            "eşyasını feda ettiği an, okuduğu dilde olmalı." % m.group(1)[:50])

    # ═══ Y2 · diyalog gövdesindeki Button etiketleri ═════════════════════
    m_dlg = re.search(r"\.confirmationDialog\((?P<g>.{0,1400}?)\n        \}",
                      kod, re.S)
    if not m_dlg:
        print("🔴 VAKUM: slot diyaloğu gövdesi ayrıştırılamadı — kapı ölçemez.")
        return 2
    for m in re.finditer(r'Button\(\s*"([^"]+)"', m_dlg.group("g")):
        ihlal.append(
            "Slot diyaloğunda HAM `Button(\"%s\")` — aynı diyaloğun İPTAL tuşu "
            "çeviriliyken bu satırların İngilizce kalması, tek panelde iki dil "
            "demektir." % m.group(1)[:40])

    # ═══ Y3 · anahtarlar iki dilde ═══════════════════════════════════════
    for dil, p in TABLOLAR.items():
        if not p.exists():
            print("🔴 VAKUM: %s tablosu yok." % dil)
            return 2
        tablo = {}
        for satir in p.read_text(encoding="utf-8").splitlines():
            mm = STRINGS.match(satir)
            if mm:
                tablo.setdefault(mm.group(1), mm.group(2))
        if len(tablo) < 500:
            print("🔴 VAKUM: %s tablosu %d anahtar — çok az." % (dil, len(tablo)))
            return 2
        for a in ANAHTARLAR:
            if not tablo.get(a):
                ihlal.append("`%s` %s tablosunda YOK." % (a, dil.upper()))

    if ihlal:
        print("🔴 KUŞANMA KARARI KARIŞIK DİLLİ — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ KUŞANMA KARARI TEK DİLDE — diyalog başlığı ve slot satırları "
          "anahtardan geliyor · %d anahtar iki dilde" % len(ANAHTARLAR))
    return 0


sys.exit(main())
