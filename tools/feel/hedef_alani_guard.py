#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""HEDEF ALANI — dokunulabilir her şey ≥44pt (indeks:12.4).

Apple HIG'in en eski sayısı: bir parmak 44pt'den küçük bir hedefi
güvenilir biçimde vuramaz. Bu bir CİLA kalemi değil bir KAYIP kalemidir —
ıskalanan bir kapatma tuşu oyuncuyu ekranda tutar, ıskalanan bir iptal
tuşu emri açık bırakır.

🔴 VE BU SAYI ÜÇ KEZ SINIFLANDIRILDI, ÇÜNKÜ HAM HÂLİ YANILTIYORDU:
  ham 40 → "44'ten küçük frame, yakınında bir tetik var"
   −6     SÜS ŞEKLİ: `ScoreHeading:89` 1×30 bir AYRAÇ ÇİZGİSİYDİ, tetik
          değil. Pencerede bir `Button` olması onu tetik yapmaz.
   −14    PADDING ya da EZEN FRAME ile 44'e ULAŞAN: glif 16pt olabilir ama
          zincirdeki SONRAKİ `.frame(44)` hedef alanını ezer (SwiftUI'da
          son frame kazanır). İlk frame'e bakan bir dedektör, bir satır
          altında düzeltilmiş bir hedefi HÂLÂ küçük sanır — ve YANLIŞ
          KIRMIZI da kırık bir kapıdır.
  = 21    gerçek şüpheli.
Gürültülü bir kapı, kapı olmamaktan kötüdür ([[feedback_ham_sayi_yaniltir]]).

⚠ SINIR DÜRÜSTÇE — bu bir ŞÜPHELİ sayacıdır, bir KUSUR sayacı değil:
  · SwiftUI'da kapsayıcının `.padding`i de alanı büyütür; dedektör yalnız
    zincire yakın 6 satıra bakar.
  · Şüphelilerin bir kısmı MÜHÜRLÜ-ÖLÜ tiptir (`ArrowLeft` başlığında
    "his:[YOK] — tip ÇAĞRISIZ" yazıyor) — ölü kodu tamir etmek kazanç değil.
  · `View/Main/Game/LFAGame.swift` BİLEREK dokunulmadı: LFA mekaniği ve tap
    yüzeyi DONUK, iki revert geçmişi var.
Bu yüzden kapının işi sayıyı SIFIRLAMAK değil, ARTMASINI engellemektir.

Üç yasa:
  Y1  Şüpheli sayısı tabanı AŞAMAZ (mandal — yalnız düşer).
  Y2  Sayı DÜŞTÜYSE taban AYNI COMMIT'te güncellenir; kilitlenmeyen kazancı
      bir sonraki tur sessizce geri verir.
  Y3  VAKUM: taranan dosya 0 ya da taban okunamazsa KIRMIZI.
"""
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABAN_DOSYA = Path(__file__).with_name("hedef_alani_taban.txt")
FRAME = re.compile(
    r"\.frame\(\s*width:\s*(?:normalize\w*\()?\s*(\d+(?:\.\d+)?)\s*\)?\s*,"
    r"\s*height:\s*(?:normalize\w*\()?\s*(\d+(?:\.\d+)?)\s*\)?\s*\)")
TETIK = re.compile(r"\bButton\s*[\({]|\.onTapGesture")
SUS = re.compile(r"^\s*(Rectangle|Divider|Capsule|RoundedRectangle|Circle)\s*\(")
ICERIK = re.compile(r"^\s*(Image|Text)\s*\(")
PADDING = re.compile(
    r"\.padding\(\s*(?:\.\w+\s*,\s*)?(?:normalize\w*\()?\s*(\d+(?:\.\d+)?)")
ESIK = 44.0
# X60-F2: dokunma kutusu belirteçle de yazılır (`RDLOlcu.dokunmaTabani`). Değer
# tahmin edilmez, tanımından okunur; okunamazsa belirteç ezen frame SAYILMAZ
# (şüpheli olarak kalır — sessiz yeşil yok).
_OLCU = KAYNAK / "Extensions&Enums" / "RDLOlcu.swift"
_m = re.search(r"static let dokunmaTabani:\s*CGFloat\s*=\s*(\d+(?:\.\d+)?)",
               _OLCU.read_text(encoding="utf-8")) if _OLCU.exists() else None
DOKUNMA_TABANI = float(_m.group(1)) if _m else None
FRAME_TABAN = re.compile(
    r"\.frame\(\s*width:\s*RDLOlcu\.dokunmaTabani\s*,\s*height:\s*RDLOlcu\.dokunmaTabani\s*\)")


def ezen_frame_mi(satir: str) -> bool:
    mm = FRAME.search(satir)
    if mm:
        return float(mm.group(1)) >= ESIK and float(mm.group(2)) >= ESIK
    return (DOKUNMA_TABANI is not None and DOKUNMA_TABANI >= ESIK
            and FRAME_TABAN.search(satir) is not None)


def tara():
    gercek, susdan, genis, dosya = [], 0, 0, 0
    for kok, _, dosyalar in os.walk(KAYNAK):
        for d in dosyalar:
            if not d.endswith(".swift"):
                continue
            dosya += 1
            p = os.path.join(kok, d)
            satirlar = open(p, encoding="utf-8",
                            errors="replace").read().split("\n")
            for i, sat in enumerate(satirlar):
                m = FRAME.search(sat)
                if not m:
                    continue
                w, h = float(m.group(1)), float(m.group(2))
                if w >= ESIK and h >= ESIK:
                    continue
                pencere = "\n".join(satirlar[max(0, i - 8):i + 3])
                if not TETIK.search(pencere):
                    continue
                kok_satiri = None
                for j in range(i, max(0, i - 8) - 1, -1):
                    if SUS.match(satirlar[j]) or ICERIK.match(satirlar[j]):
                        kok_satiri = satirlar[j]
                        break
                if kok_satiri is None or SUS.match(kok_satiri):
                    susdan += 1
                    continue
                ezildi = False
                for k in range(i + 1, min(len(satirlar), i + 7)):
                    if ezen_frame_mi(satirlar[k]):
                        ezildi = True
                        break
                if ezildi:
                    genis += 1
                    continue
                ek = 0.0
                for k in range(i + 1, min(len(satirlar), i + 7)):
                    pm = PADDING.search(satirlar[k])
                    if pm:
                        ek += float(pm.group(1)) * 2
                if w + ek >= ESIK and h + ek >= ESIK:
                    genis += 1
                    continue
                gercek.append((os.path.relpath(p, str(KOK)), i + 1, w, h))
    return dosya, gercek, susdan, genis


def main() -> int:
    if not TABAN_DOSYA.exists():
        print("🔴 VAKUM: taban dosyası yok — %s" % TABAN_DOSYA.name)
        return 2
    try:
        taban = int(TABAN_DOSYA.read_text(encoding="utf-8").split("\n")[0])
    except ValueError:
        print("🔴 VAKUM: taban okunamadı — ilk satır SAYI olmalı.")
        return 2

    dosya, gercek, susdan, genis = tara()
    if dosya == 0:
        print("🔴 VAKUM: hiç Swift dosyası taranmadı — boş kümede her iddia "
              "doğrudur.")
        return 2

    n = len(gercek)
    if n > taban:
        print("🔴 HEDEF ALANI: %d şüpheli > taban %d — YENİ KÜÇÜK HEDEF "
              "EKLENDİ" % (n, taban))
        for yol, sat, w, h in sorted(gercek)[:10]:
            print("   · %s:%d  %gx%g" % (yol, sat, w, h))
        return 1
    if n < taban:
        print("🔴 HEDEF ALANI DÜŞTÜ (%d→%d) — kazanç KİLİTLENMEDİ. "
              "`hedef_alani_taban.txt` AYNI COMMIT'te %d yapılmalı, "
              "gerekçesiyle." % (taban, n, n))
        return 1

    print("✅ HEDEF ALANI: %d şüpheli ≤ taban %d · %d dosya tarandı"
          % (n, taban, dosya))
    print("   · elenen: %d süs şekli (ayraç/çerçeve) + %d padding/ezen frame "
          "ile 44'e ulaşan" % (susdan, genis))
    return 0


sys.exit(main())
