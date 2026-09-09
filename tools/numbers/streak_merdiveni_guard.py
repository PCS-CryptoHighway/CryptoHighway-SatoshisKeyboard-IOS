#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""STREAK MERDİVENİ TEK KAYNAK — eğitim, kanondan TÜRER (indeks:1.12).

🔴 KUSUR: `StreakTutorialSheet` DÖRT metal basamak öğretiyordu —
Bronze/Silver/Gold/Diamond. Oyunda öyle bir ad YOK: merdiven `StreakTier`
T1…T7'dir (adları yok, renkleri var) ve tek kaynak
`StreakTier.milestones = [7, 30, 90, 365, 730, 1280]`.

İki katmanlı bir yanlış öğretiydi:
  · Oyuncu, oyunun HİÇBİR yerinde geçmeyen dört ad öğreniyordu.
  · ALTI gerçek eşiğin ÜÇÜ (7 · 90 · 730) eğitimde HİÇ GEÇMİYORDU — yani
    oyuncu ilk haftasını, ilk çeyreğini ve ikinci yılını bilmiyordu.
  · Ve "Bronze — Day 1+" bir eşik bile değildi: giriş basamağı 0-6 gündür,
    ilk ADIM 7'dedir.

⚠ VE BU KALEMİ ÖLÇERKEN NEREDEYSE YANLIŞ BİR MANŞET YAZDIM: `StreakTier`
enum'unun TEPESİNDEKİ satır yorumları `// 76+ days` diyor; onlara bakıp
"eğitim 1280 diyor ama gerçek 76" diye yazacaktım. Aynı dosyanın KANON
bölümü o yorumları ZATEN bayat ilan etmiş ("StreakTier yorumunda bayat
[2,3,6,11,26,76]") ve canlı `forStreak` gerçekten 7/30/90/365/730/1280
kullanıyor. Yorum kodu taklit etti ([[feedback_yorum_kodu_taklit_eder]]).

Dört yasa:
  Y1  TAŞIYICI: eğitim satırları `StreakTier.milestones` dizisinden
      TÜRETİLİR — elle yazılmış bir liste, kanon değiştiği gün sessizce
      bayatlar ([[feedback_hatirlamak_mekanizma_degil]]).
  Y2  Her eşiğin İKİ dilde karşılığı VAR (`streak.tut.frames.day.<gün>`).
  Y3  Metal adlar (bronze/silver/gold/diamond) tabloda KALMAZ — ölü anahtar
      bir gün geri çağrılır.
  Y4  VAKUM: `milestones` okunamaz ya da boşsa KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
BADGE = KOK / "CryptoHighway/NewComponents/Common/StreakBadge.swift"
SHEET = KOK / "CryptoHighway/View/Main/Streak/StreakTutorialSheet.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
METAL = ("bronze", "silver", "gold", "diamond")


def main() -> int:
    for p in (BADGE, SHEET, *TABLOLAR.values()):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p.name)
            return 2

    m = re.search(r"milestones\s*:\s*\[Int\]\s*=\s*\[([^\]]+)\]",
                  BADGE.read_text(encoding="utf-8"))
    if not m:
        print("🔴 VAKUM: `StreakTier.milestones` bulunamadı — kapı ölçemez.")
        return 2
    esikler = [int(x) for x in re.findall(r"\d+", m.group(1))]
    if not esikler:
        print("🔴 VAKUM: `milestones` BOŞ — boş kümede her iddia doğrudur.")
        return 2

    sheet = SHEET.read_text(encoding="utf-8")
    ihlal = []

    # ═══ Y1 · TAŞIYICI — eğitim kanondan TÜRER ═══════════════════════════
    if not re.search(r"StreakTier\.milestones\s*\.\s*map", sheet):
        ihlal.append(
            "Eğitim satırları `StreakTier.milestones`ten TÜRETİLMİYOR — elle "
            "yazılmış bir liste, kanon değiştiği gün sessizce bayatlar ve "
            "oyuncuya var olmayan bir merdiven öğretir.")

    # ═══ Y2 · her eşik İKİ dilde ═════════════════════════════════════════
    tablolar = {}
    for dil, p in TABLOLAR.items():
        t = {}
        for satir in p.read_text(encoding="utf-8").splitlines():
            mm = STRINGS.match(satir)
            if mm:
                t.setdefault(mm.group(1), mm.group(2))
        if len(t) < 500:
            print("🔴 VAKUM: %s tablosu %d anahtar — çok az." % (dil, len(t)))
            return 2
        tablolar[dil] = t
        for g in esikler:
            a = "streak.tut.frames.day.%d" % g
            if not t.get(a):
                ihlal.append(
                    "`%s` %s tablosunda YOK — %d. gün eşiği KANONDA var ama "
                    "eğitimde adı yok; oyuncu o basamağın varlığını bilmez."
                    % (a, dil.upper(), g))

    # ═══ Y3 · metal adlar kalmaz ═════════════════════════════════════════
    for dil, t in tablolar.items():
        for metal in METAL:
            a = "streak.tut.frames.%s" % metal
            if a in t:
                ihlal.append(
                    "`%s` %s tablosunda HÂLÂ duruyor — oyunda öyle bir "
                    "basamak adı YOK (merdiven T1…T7); ölü anahtar bir gün "
                    "geri çağrılır." % (a, dil.upper()))

    if ihlal:
        print("🔴 STREAK MERDİVENİ AYRIŞIK — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ STREAK MERDİVENİ TEK KAYNAK — eğitim `StreakTier.milestones`ten "
          "türüyor · %d eşiğin (%s) hepsi 2 dilde · metal ad kalıntısı yok"
          % (len(esikler), " · ".join(str(g) for g in esikler)))
    return 0


sys.exit(main())
