#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""TAP JESTİ VOICEOVER'A DÜĞME DER (indeks:12.2 · erişilebilirlik yarısı).

`.onTapGesture`in `Button`a göre üç eksiğinden biri ERİŞİLEBİLİRLİKTİR:
VoiceOver o görünümü bir DÜĞME olarak duyurmaz, bir METİN olarak duyurur.
Kör bir oyuncu ekranda gezinirken o şeyin DOKUNULABİLİR olduğunu ANLAMAZ.

🔴 ÖLÇÜLDÜ (2026-09-09): 60 kumanda-şeklinde tap jestinin **60'ı** düğme
rolü taşımıyordu. Sıfır kapsama.

⚠ NİYE `Button`A ÇEVİRMEK DEĞİL: 60 dönüşüm iç içe jest, layout ve
`contentShape` riski taşır. `.accessibilityAddTraits(.isButton)` layout'a,
jeste ve hit-test'e SIFIR dokunur — yani 12.2'nin ERİŞİLEBİLİRLİK yarısı
kapanır, BASILI-DURUM yarısı per-site kararı olarak kalır. Yarısını kapatıp
tamamını iddia etmemek için bu ayrım kapının adında ve hükümde yazılıdır.

Dört yasa:
  Y1  TAŞIYICI: arka-plan olmayan, ölü olmayan, mühürsüz her
      `.onTapGesture` `.isButton` taşır.
  Y2  MÜHÜR: taşımayan her jest `a11y:[YOK] — <gerekçe>` mührü taşır.
      Gerekçesiz mühür geçersizdir. (Bugün 2 mühür: LFA'nın TAP YÜZEYİ —
      bir düğme değil oyunun kendisi, mekaniği DONUK; ve `LinearDotsSlider`
      — bir KAYDIRICI, doğru trait `.isAdjustable`.)
  Y3  ÇİFT YOK: aynı jeste iki kez trait eklenemez. (Bu gerçekten oldu:
      ikinci geçişim ilkinin eklediğini GÖREMEDİ çünkü "var mı" sorgusu
      SABİT 9 satıra bakıyordu ve trait blok KAPANIŞININ ardındaydı.
      Sabit pencere bu oturumda ÜÇÜNCÜ kez kör çıktı.)
  Y4  VAKUM: yorumlar SOYULUR (bir AÇIKLAMA satırındaki `.onTapGesture`
      sözü jest değildir — bu yamacımı bir kez kırdı) ve hiç jest
      bulunamazsa KIRMIZI.
"""
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ARKA_PLAN = re.compile(
    r"Color\.black|\.ignoresSafeArea\(|Color\.clear|"
    r"fieldFocused\s*=\s*false|focused\s*=\s*false|"
    r"hideKeyboard|dismissKeyboard|endEditing")
OLU = re.compile(r"i18n:\[ÖLÜ\]")
# 15.4 (2026-09-10): bir KAYDIRICI "düğme" değil AYARLANABİLİR'dir —
# `.accessibilityAdjustableAction` de bir duyurudur (`.isAdjustable` trait'ini
# kendisi ekler). `LinearDotsSlider` bugüne kadar `a11y:[YOK]` mührüyle
# duruyordu; mühür yerine uygulama geldi, nöbet onu "düğme demiyor" diye
# yakmamalı. (Kaçış eylemi ve mandal: tools/numbers/voiceover_kumanda_guard.py)
TRAIT = re.compile(r"accessibilityAddTraits\(\s*\.isButton|accessibilityAdjustableAction")
MUHUR = re.compile(r"a11y:\[YOK\]\s*—\s*\S")


def yorum_bosalt(kaynak: str) -> str:
    """Yorumları BOŞLUĞA çevirir; satır sayısı ve uzunluk KORUNUR."""
    ch = list(kaynak)
    i, n = 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        c = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, ch[i], ch[i + 1] = "blok", " ", " "
                i += 2
                continue
            if iki == "//":
                durum, ch[i], ch[i + 1] = "satir", " ", " "
                i += 2
                continue
            if c == '"':
                durum, tirnak = "dize", c
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                ch[i] = ch[i + 1] = " "
                durum, i = "normal", i + 2
                continue
            if c != "\n":
                ch[i] = " "
            i += 1
            continue
        if durum == "satir":
            if c == "\n":
                durum = "normal"
            else:
                ch[i] = " "
            i += 1
            continue
        if c == "\\":
            i += 2
            continue
        if c == tirnak:
            durum = "normal"
        i += 1
    return "".join(ch)


def main() -> int:
    if not KAYNAK.is_dir():
        print("🔴 VAKUM: kaynak dizini yok.")
        return 2
    kapali, muhurlu, acik, cift, toplam = 0, 0, [], [], 0
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            p = os.path.join(kok, d)
            ham = open(p, encoding="utf-8", errors="replace").read()
            if OLU.search(ham[:2000]) or ".onTapGesture" not in ham:
                continue
            HAM = ham.split("\n")
            KOD = yorum_bosalt(ham).split("\n")
            rel = os.path.relpath(p, str(KOK))
            for i, s in enumerate(KOD):
                if ".onTapGesture" not in s:
                    continue
                if ARKA_PLAN.search("\n".join(KOD[max(0, i - 6):i + 4])):
                    continue
                toplam += 1
                d_, son = 0, None
                for j in range(i, len(KOD)):
                    d_ += KOD[j].count("{") - KOD[j].count("}")
                    if j > i and d_ == 0:
                        son = j
                        break
                blok = "\n".join(KOD[i:(son + 4) if son else i + 9])
                n_trait = len(TRAIT.findall(blok))
                if n_trait > 1:
                    cift.append("%s:%d" % (rel, i + 1))
                if n_trait >= 1:
                    kapali += 1
                elif MUHUR.search("\n".join(HAM[max(0, i - 3):i + 1])):
                    muhurlu += 1
                else:
                    acik.append("%s:%d" % (rel, i + 1))

    if toplam == 0:
        print("🔴 VAKUM: hiç kumanda-şeklinde tap jesti bulunamadı — desen "
              "şüpheli.")
        return 2

    ihlal = []
    for a in acik:
        ihlal.append(
            "%s — `.onTapGesture` VoiceOver'a DÜĞME demiyor ve `a11y:[YOK]` "
            "mührü de yok. Kör oyuncu bunun dokunulabilir olduğunu anlamaz."
            % a)
    for c in cift:
        ihlal.append(
            "%s — AYNI jeste İKİ trait: VoiceOver duyurusu bozulur." % c)

    if ihlal:
        print("🔴 TAP JESTİ ERİŞİLEMEZ — %d kusur" % len(ihlal))
        for i in ihlal[:12]:
            print("  ✕ " + i)
        return 1

    print("✅ TAP JESTİ DÜĞME ROLÜ TAŞIYOR — %d kumanda jesti · %d'i "
          "`.isButton` · %d'i gerekçeli `a11y:[YOK]` mührü · çift 0"
          % (toplam, kapali, muhurlu))
    print("   ⚠ Bu kapı 12.2'nin ERİŞİLEBİLİRLİK yarısıdır; BASILI-DURUM "
          "yarısı (`Button`a çevirme) per-site kararı olarak açık.")
    return 0


sys.exit(main())
