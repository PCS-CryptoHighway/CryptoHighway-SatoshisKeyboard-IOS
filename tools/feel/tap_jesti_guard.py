#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""TAP JESTİ SAYISI — `.onTapGesture` büyüyemez (indeks:12.2).

`.onTapGesture`in `Button`a göre eksiği SOMUTTUR ve üç tanedir:
  · basılı-durum (pressed state) üretmez — parmak dokunur, ekran kımıldamaz;
  · `.buttonStyle` merdivenine KATILMAZ (bu depoda birincil `LFAPressStyle`
    0.92 < ikincil `ScaleButtonStyle` 0.95);
  · VoiceOver'a bir DÜĞME olarak görünmez, dolayısıyla erişilebilirlik
    ağacında bir kumanda değil bir metindir.

⚠ AMA HEPSİ `Button`A ÇEVRİLEMEZ ve bunu iddia etmek yanlış olurdu. Ölçüm
(2026-09-09, YORUM SOYULARAK — 85 isabet; soyulmadan 93 görünüyordu ve
farkın tamamı bir AÇIKLAMA satırındaki `.onTapGesture` sözüydü):
    3   ÖLÜ dosyada (`i18n:[ÖLÜ]` mühürlü) — çevirmek ölü kodu tamir eder
   22   ARKA PLAN / KLAVYE — tam-ekran zemin (`Color.black…ignoresSafeArea`)
        ya da boşluğa dokunup klavye kapatma. Bir `Button` tam-ekran zemin
        OLAMAZ; olsaydı VoiceOver ekranın tamamını bir düğme sanardı.
   60   KUMANDA ADAYI — `Button`a çevrilebilir, her biri bir yüzey kararı.

⚠ BU KAPI SAYIYI SIFIRLAMAZ, BÜYÜTMEZ. Dönüşüm iç içe jest, layout ve
`contentShape` riski taşır; kapının işi yeni `.onTapGesture`in SESSİZCE
eklenmemesidir.

⚠ VE BU, `dokunus_hissi_guard`IN İKİZİ DEĞİLDİR — kasıtlı olarak BAŞKA bir
şeyi ölçer. O nöbet HİS sorar ("dokunuş cevap veriyor mu"), bu nöbet YAPI
sorar ("bu bir kumanda mı, öyleyse kumanda gibi mi davranıyor"). Aynı
gerçeği iki nöbetle ölçmek onları ayrıştırır ([[feedback_arac_kapsami]]);
bu yüzden ikisinin sayıları da ayrı ve gerekçeleri ayrı.

Üç yasa:
  Y1  Toplam `.onTapGesture` sayısı tabanı AŞAMAZ.
  Y2  Düşerse taban AYNI COMMIT'te güncellenir.
  Y3  VAKUM: taranan dosya 0 ya da taban okunamazsa KIRMIZI.
"""
import os
import re
import sys
from pathlib import Path


def _yorum_bosalt(kaynak: str) -> str:
    """Yorumları BOŞLUĞA çevirir; satır sayısı KORUNUR.

    🔴 ZORUNLU (2026-09-09): bu nöbet 65 kumanda adayı sayıyordu,
    kardeşi `tap_a11y_guard` ise 60. Farkın TAMAMI bir AÇIKLAMA
    satırındaki `.onTapGesture` sözüydü. Aynı popülasyonu iki nöbetin
    farklı sayması ikisini de değersizleştirir.
    """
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

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABAN_DOSYA = Path(__file__).with_name("tap_jesti_taban.txt")
ARKA_PLAN = re.compile(
    r"Color\.black|\.ignoresSafeArea\(|Color\.clear|"
    r"fieldFocused\s*=\s*false|focused\s*=\s*false|"
    r"hideKeyboard|dismissKeyboard|endEditing")
OLU = re.compile(r"i18n:\[ÖLÜ\]")


def tara():
    arka, olu_d, kumanda, dosya = 0, 0, 0, 0
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            dosya += 1
            p = os.path.join(kok, d)
            metin = open(p, encoding="utf-8", errors="replace").read()
            satirlar = _yorum_bosalt(metin).split("\n")
            olu_dosya = bool(OLU.search(metin[:2000]))
            for i, s in enumerate(satirlar):
                if ".onTapGesture" not in s:
                    continue
                pencere = "\n".join(satirlar[max(0, i - 6):i + 4])
                if olu_dosya:
                    olu_d += 1
                elif ARKA_PLAN.search(pencere):
                    arka += 1
                else:
                    kumanda += 1
    return dosya, arka, olu_d, kumanda


def main() -> int:
    if not TABAN_DOSYA.exists():
        print("🔴 VAKUM: taban dosyası yok — %s" % TABAN_DOSYA.name)
        return 2
    try:
        taban = int(TABAN_DOSYA.read_text(encoding="utf-8").split("\n")[0])
    except ValueError:
        print("🔴 VAKUM: taban okunamadı — ilk satır SAYI olmalı.")
        return 2

    dosya, arka, olu_d, kumanda = tara()
    if dosya == 0:
        print("🔴 VAKUM: hiç Swift dosyası taranmadı — boş kümede her iddia "
              "doğrudur.")
        return 2
    toplam = arka + olu_d + kumanda
    if toplam == 0:
        print("🔴 VAKUM: hiç `.onTapGesture` bulunamadı — desen şüpheli.")
        return 2

    if toplam > taban:
        print("🔴 TAP JESTİ BÜYÜDÜ: %d > taban %d — yeni bir `.onTapGesture` "
              "eklendi. Bir KUMANDA ise `Button` olmalı: basılı-durum, "
              "merdiven ve VoiceOver düğme rolü onunla gelir."
              % (toplam, taban))
        return 1
    if toplam < taban:
        print("🔴 TAP JESTİ DÜŞTÜ (%d→%d) — kazanç KİLİTLENMEDİ. "
              "`tap_jesti_taban.txt` AYNI COMMIT'te %d yapılmalı, "
              "gerekçesiyle." % (taban, toplam, toplam))
        return 1

    print("✅ TAP JESTİ: %d ≤ taban %d · %d dosya tarandı" % (toplam, taban,
                                                             dosya))
    print("   · %d ÖLÜ dosyada · %d ARKA PLAN/klavye (Button OLAMAZ) · "
          "%d KUMANDA adayı" % (olu_d, arka, kumanda))
    return 0


sys.exit(main())
