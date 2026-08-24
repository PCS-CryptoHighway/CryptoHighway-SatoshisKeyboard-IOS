#!/usr/bin/env python3
"""
SICAK YOL CIRCIRI — 120 Hz bütçesini yiyen yerler büyüyemez (2026-08-24)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Release ölçümü KAPI-1'i kapalı gösterdi (min fps medyan 97 / eşik 110 ·
hitch medyan 62,7 ms/s / eşik 5). Sebebin ADRESİ henüz gelmedi ama iki
kaynak sınıfı ölçüldü ve sınıflandırıldı:

  `.shadow(`  174 toplam  →  **26'sı SICAK YOLDA** (10 dosya)
              LFAPlayView tek başına 11 — saniyede 30 tap alan yüzey.
              Her shadow GPU'da ayrı bir offscreen geçiş açar.

  `TimelineView` 49 toplam → dekoratif+kapısız görünen 8'in gerçek ihlali ~1:
              3'ü `everyMinute` (dakikada bir, maliyet ihmal edilebilir),
              3'ü geçici (perde/tören), 1'i SEALED (FightArena flag kapalı).
              ⇒ Ham sayı yanılttı; preset yalan söylemiyor.

═══ NİYE CIRCIR, NİYE DÖNÜŞÜM ═══════════════════════════════════════════════
26 shadow'u gradient'e çevirmek GÖRSEL bir değişikliktir ve bu depoda kuralı
yazılı: piksel diff kapısı (Δ>2/255 oranı >%0,1 → RET) + cihazda önce/sonra
karesi. Reader şu an cihazda DEĞİL ⇒ kanıt alınamaz ⇒ dönüşüm YAPILMADI.

Yapılabilen ve kalıcı olan: **sıcak yol büyüyemez.** Adres geldiğinde
elimizde hedefli bir liste olacak; o zamana kadar liste UZAMAYACAK.

⚠ "Sıcak yol" TANIMLI bir kümedir (aşağıda). Yeni bir dosya bu kümeye
girerse listeye EKLENİR — kapsam sessizce dar kalmasın.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / 'CryptoHighway'
TABAN = Path(__file__).resolve().parent / 'sicak_yol_taban.txt'

# SICAK YOL — saniyede onlarca kez çizilen ya da her geçişte kurulan yüzeyler.
# LFA tap zinciri + her ekranda duran chrome.
SICAK = (
    'LFAPlayView', 'LFAButton', 'InstantComboView', 'OnegetsuOverlay',
    'LFASlashFX', 'FocusChamberEnvironment',
    'HeaderView', 'TopNavigatorBar', 'CustomTabBar', 'MainTabView',
)


def maske(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    if not KAYNAK.is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: {KAYNAK} YOK')
        return 1

    shadow = 0
    bulunan: set[str] = set()
    detay: list[tuple[str, int]] = []
    for kok, _, fs in os.walk(KAYNAK):
        if '/build/' in kok:
            continue
        for f in sorted(fs):
            if not f.endswith('.swift'):
                continue
            ad = f[:-6]
            if ad not in SICAK:
                continue
            bulunan.add(ad)
            try:
                s = maske(io.open(Path(kok) / f, encoding='utf-8', errors='ignore').read())
            except Exception:
                continue
            n = len(re.findall(r'\.shadow\(', s))
            shadow += n
            if n:
                detay.append((ad, n))

    # 🔴 VAKUM: sıcak yol dosyaları bulunamadıysa iddia boşluğa bakar.
    eksik = set(SICAK) - bulunan
    if eksik:
        print(f'🔴 ÖLÇÜLEMEDİ: sıcak yol dosyası BULUNAMADI — {", ".join(sorted(eksik))}')
        print('   Yeniden adlandırıldıysa bu nöbetin kapsamı SESSİZCE daraldı.')
        return 1

    if not TABAN.is_file():
        io.open(TABAN, 'w', encoding='utf-8').write(f'{shadow}\n')
        print(f'ⓘ TABAN KURULDU: sıcak yolda {shadow} shadow ({len(detay)} dosya)')
        return 0
    try:
        taban = int(io.open(TABAN, encoding='utf-8').read().strip().split()[0])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    if shadow > taban:
        print(f'🔴 SICAK YOL BÜYÜDÜ: {shadow} shadow > taban {taban}')
        for ad, n in sorted(detay, key=lambda x: -x[1]):
            print(f'   {n:>3}  {ad}')
        print('   ⚠ Her `.shadow(` GPU\'da AYRI bir offscreen geçiş açar ve bu yüzeyler')
        print('     saniyede onlarca kez çizilir. Release ölçümü: min fps medyan 97')
        print('     (eşik 110) · hitch medyan 62,7 ms/s (eşik 5) — KAPI-1 zaten KAPALI.')
        print('   ⇒ Gölge gerekiyorsa `RadialGradient` katmanı kullan (aynı görüntü,')
        print('     tek geçiş) ya da metin gölgesini 4 yönlü offset `Text` ile üret.')
        return 1

    dus = f' — DÜŞTÜ ({taban}→{shadow}), tabanı AYNI COMMIT\'te güncelle' if shadow < taban else ''
    print(f'✅ SICAK YOL TEMİZ ({shadow} shadow ≤ taban {taban} · '
          f'{len(SICAK)} yüzey tarandı){dus}')
    print('   ⓘ Bu bir CIRCIRDIR: dönüşümü zorlamaz, BÜYÜMEYİ durdurur.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
