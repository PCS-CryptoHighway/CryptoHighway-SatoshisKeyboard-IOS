#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — SÜREKLİ KARE (her kare çalışan işin kapısı olmak ZORUNDA)

═══ NEDEN VAR — BİR HİPOTEZ ÇÜRÜDÜ VE ÇÜRÜMESİ DEĞERLİ ÇIKTI ═══════════════
Perf tabanı (2026-09-10 · build 360) kapının iki yarısını da kırmızı veriyor:

    min fps  107        (kapı ≥ 110)   ✗
    hitch    14,5 ms/s  (kapı ≤ 5)     ✗

"Saniyede ~15 ms SÜREKLİ küçük takılma" bir imzadır: durmayan bir şeyin
imzası. Doğal şüpheli `TimelineView(.animation)` — mount olduğu sürece HER
KARE yeniden değerlendirilir. Depoda 21 tane var; "işte sebep bu" demek
kolaydı.

🔴 ÖLÇÜM HİPOTEZİ ÇÜRÜTTÜ (2026-09-15): 21'in HEPSİ zaten kapılı.
     8'i  `.countdown(...)`   — saniye kadansı, kare değil
     13'ü `.animation(...)`   — ve hepsinde `minimumInterval:` TAVANI ya da
                                `paused:` KAPISI var; beşi kanonun kendi
                                yardımcısını çağırıyor
                                (`EffectsSettings.ambientMinInterval`)
   Aynı şey `repeatForever` için de doğru: 13 isabet, hepsi yaşam döngüsü
   kapısı olan dosyalarda.

⇒ Bu nöbet bir kusuru KAPATMAK için değil, TUTAN bir disiplini DONDURMAK
  için doğdu. Çünkü 21.217'nin dersi burada da geçerli: bir kural yalnız
  alışkanlıkla yaşıyorsa, o bölüme SONRADAN giren onu bilmez. Bugün %100;
  yarın eklenecek tek bir kapısız `TimelineView(.animation)` sessizce
  girerdi ve kimse sormazdı.

⚠ VE BU NÖBET TAKILMAYI ÇÖZDÜĞÜNÜ İDDİA ETMEZ. Kalan sebep HENÜZ
  ADLANDIRILMADI ve tahminle adlandırılmayacak (hüküm 21.223): HUD'un
  `hitchNerede` kanalı takılma ANINDAKİ yüzeyi kaydediyor; adresi sonraki
  gerçek oyun oturumunun otomatik örnekleri verecek.

═══ YASALAR ════════════════════════════════════════════════════════════════
  S1  KARE KADANSI KAPISIZ OLAMAZ. Her `TimelineView(.animation(...))`
      çağrısı ya `minimumInterval:` (tavan) ya `paused:` (kapı) taşımalı.
      Çıplak `TimelineView(.animation)` YASAKTIR: 120Hz panelde sınırsız
      yeniden çizim, hiçbir ANa ait olmayan kalıcı bir pil vergisidir.
      ⚠ `.countdown` / `.periodic` bu yasanın KONUSU DEĞİL: ikisi de kendi
        kadansını taşır (saniye · sabit aralık), kare hızına bağlı değildir.
  S2  SONSUZ DÖNGÜNÜN EVİ KAPILI OLMALI. `repeatForever` geçen her dosya
      bir yaşam döngüsü kapısı (`onDisappear` · `.task` · `cancel` ·
      `paused`/`isActive` · `scenePhase`) taşımalı.
      ⚠ KÖR NOKTA, YAZILI: kapı DOSYA düzeyinde aranır, ÇAĞRI düzeyinde
        değil. Aynı dosyada kapılı bir döngü ile kapısız bir döngü varsa bu
        araç ikisini de aklar. Çağrı düzeyi ayrı bir alet ister.

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
  V1  TARAMA BOŞ OLAMAZ. En az `TABAN_TIMELINE` adet `TimelineView` ve
      `TABAN_TEKRAR` adet `repeatForever` görülmeli; sıfır bir temizlik
      değil KÖRLÜKTÜR ([[feedback_vakum_basari]]).
  V2  ÇIPA. Kapısız bir `TimelineView(.animation)` metni YAKALANMALI, tavanlı
      olan AKLANMALI. İki ayrı kapı: görmezse kör, ikisini de görürse
      ayırt etmiyor.

Koşum:
    python3 tools/numbers/surekli_kare_guard.py
    python3 tools/numbers/surekli_kare_guard.py --rapor
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"

TABAN_TIMELINE = 15
TABAN_TEKRAR = 7   # X379 (2026-11-17): FocusChamberEnvironment'ın üç repeatForever'ı Core Animation'a taşındı — 10 → 7

# `TimelineView(` açılışından itibaren dengeli parantez içindeki argüman.
TIMELINE = re.compile(r'TimelineView\s*\(')
TEKRAR = re.compile(r'repeatForever')
# 🔴 ALT DİZE TUZAĞI (hüküm 21.190 · bu oturumda ÜÇÜNCÜ kez): sınırsız
#    arama `zZonDisappear`ı da `onDisappear` sayıyordu — yani kapı SÖKÜLSE
#    bile nöbet onu görmeye devam ederdi. Mutasyon bunu yakaladı; sınırlar
#    `\b` ile çivilendi.
KAPI = re.compile(r'\bonDisappear\b|\.task\s*[({]|\bcancel\(\)'
                  r'|\bAnyCancellable\b|\bpaused\s*:|\bisActive\b'
                  r'|\bscenePhase\b')

CIPA_KAPISIZ = 'TimelineView(.animation) { ctx in Text("x") }'
CIPA_TAVANLI = 'TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { ctx in Text("x") }'


def kod_suz(metin: str) -> str:
    """Yorum ve dizeleri BOŞLUKLA değiştirir — konum korunur.

    ⚠ Bu dosyanın KENDİ başlığı `TimelineView(.animation)` örneğini
      ALINTILIYOR; yorumu koda saymak kuralı anlatan cümleyi ihlal sanmaktır
      ([[feedback_yorum_kodu_taklit_eder]]).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    return re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: " " * len(m.group(0)), metin)


def argüman(metin: str, acilis: int) -> str:
    """`TimelineView(` açılışından dengeli kapanışa kadarki metin."""
    derinlik = 0
    for i in range(acilis, min(len(metin), acilis + 4000)):
        if metin[i] == "(":
            derinlik += 1
        elif metin[i] == ")":
            derinlik -= 1
            if derinlik == 0:
                return metin[acilis:i + 1]
    return metin[acilis:acilis + 400]


def tara(metin: str) -> tuple[list[str], int, int]:
    """(kapısız argümanlar, timeline sayısı, repeatForever sayısı)."""
    kod = kod_suz(metin)
    kapisiz: list[str] = []
    n = 0
    for m in TIMELINE.finditer(kod):
        n += 1
        arg = argüman(kod, m.start() + len("TimelineView"))
        if ".animation" not in arg:
            continue           # `.countdown` / `.periodic` — kendi kadansı
        if "minimumInterval:" in arg or "paused:" in arg:
            continue
        kapisiz.append(" ".join(arg.split())[:70])
    return kapisiz, n, len(TEKRAR.findall(kod))


def main() -> int:
    rapor = "--rapor" in sys.argv

    # V2 — ÇIPA
    c_kapisiz, _, _ = tara(CIPA_KAPISIZ)
    if not c_kapisiz:
        print("🔴 VAKUM V2a — ÇIPADAKİ KAPISIZ TimelineView GÖRÜLMEDİ. Araç kör.")
        return 1
    c_tavanli, _, _ = tara(CIPA_TAVANLI)
    if c_tavanli:
        print("🔴 VAKUM V2b — TAVANLI ÇIPA İHLAL SAYILDI. Araç ayırt etmiyor.")
        return 1

    toplam_tl = toplam_tekrar = 0
    s1: list[tuple[str, str]] = []
    s2: list[str] = []
    for yol in sorted(KAYNAK.rglob("*.swift")):
        try:
            metin = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if "TimelineView" not in metin and "repeatForever" not in metin:
            continue
        kapisiz, n_tl, n_tekrar = tara(metin)
        toplam_tl += n_tl
        toplam_tekrar += n_tekrar
        rel = str(yol.relative_to(KOK))
        for arg in kapisiz:
            s1.append((rel, arg))
        if n_tekrar and not KAPI.search(kod_suz(metin)):
            s2.append(rel)

    if toplam_tl < TABAN_TIMELINE or toplam_tekrar < TABAN_TEKRAR:
        print(f"🔴 VAKUM V1 — tarama daralmış: {toplam_tl} TimelineView "
              f"(zemin {TABAN_TIMELINE}) · {toplam_tekrar} repeatForever "
              f"(zemin {TABAN_TEKRAR}). '0 ihlal' KÖRLÜK olurdu.")
        return 1

    print(f"ⓘ SÜREKLİ KARE: {toplam_tl} TimelineView · {toplam_tekrar} repeatForever")
    print("ⓘ ÇIPA: kapısız görüldü ✓ · tavanlı aklandı ✓")
    if rapor:
        print("   ⓘ `.countdown` / `.periodic` bu yasanın konusu DEĞİL "
              "(kendi kadansını taşır).")

    hata = 0
    for rel, arg in s1:
        print(f"🔴 S1 KAPISIZ KARE KADANSI — {rel}")
        print(f"     {arg}")
        print("     `minimumInterval:` tavanı ya da `paused:` kapısı ŞART: "
              "120Hz panelde sınırsız yeniden çizim kalıcı pil vergisidir.")
        hata = 1
    for rel in s2:
        print(f"🔴 S2 KAPISIZ SONSUZ DÖNGÜ — {rel}")
        print("     `repeatForever` var ama dosyada yaşam döngüsü kapısı yok; "
              "ekran kapandıktan sonra da döner.")
        hata = 1

    if not hata:
        print("🟢 S1/S2 — her kare-kadanslı çizim kapılı, her sonsuz döngünün evi kapılı.")
        print("   ⚠ Bu yeşil TAKILMANIN ÇÖZÜLDÜĞÜ anlamına GELMEZ: perf kapısı hâlâ")
        print("     kırmızı (min 107 · hitch 14,5) ve kalan sebep HENÜZ ADLANDIRILMADI.")
        print("     Adresi HUD'un `hitchNerede` kanalı verecek (hüküm 21.223).")
    return hata


sys.exit(main())
