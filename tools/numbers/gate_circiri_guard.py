#!/usr/bin/env python3
"""
GATE CIRCIRI — GEREK-0120 (2026-08-24)

═══ KURAL ═══════════════════════════════════════════════════════════════════
    "Kapsama bir GÜÇ GRADYANI olmalı, KAPI değil; hiçbir fazda mevcut bir
     yüzey geri alınamaz veya yeni bir gate eklenemez."

═══ NİYE CIRCIR, NİYE YASAK DEĞİL ═══════════════════════════════════════════
Bugün üç gate var ve üçü de MEŞRU — hepsi *hiç açılmamış* yüzeyleri karanlıkta
tutuyor (`friendsSurfaceEnabled` · `rewardsSurfaceEnabled` · `orderTpSlEnabled`),
yani oyuncudan bir şey GERİ ALMIYORLAR. Kuralın yasakladığı şey bu değil.

Yasakladığı şey ŞU: bugün oyuncunun elinde olan bir yüzeyin yarın bir bayrağın
arkasına alınması. Bu, oyuncunun kazandığı bir şeyi geri almaktır ve
*"kapsama bir gradyandır, kapı değil"* cümlesinin tam karşıtıdır. Ve sessiz
olur: `= false` tek karakterlik bir düzenlemedir, hiçbir test kırılmaz, hiçbir
ekran hata vermez — yüzey yalnızca **yok olur**.

Bu yüzden kapı bir CIRCIR: gate sayısı tabandan ARTAMAZ. Yeni bir gate
gerçekten gerekiyorsa (yeni ve hiç açılmamış bir yüzey için) taban AYNI
COMMIT'te ve gerekçesiyle güncellenir — yani ucuz değil, kayda geçer.

⚠ Circir düşerse de söyler: bir gate KALDIRILDIYSA yüzey açılmış olabilir
(iyi haber) ya da yüzey SİLİNMİŞ olabilir (kuralın ihlali). İkisi aynı sayıyı
üretir, o yüzden düşüş sessiz geçilmez — taban güncellenirken hangisi olduğu
yazılır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GATE = KOK / 'CryptoHighway/Utils/FeatureGate.swift'
TABAN = Path(__file__).resolve().parent / 'gate_circiri_taban.txt'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    if not GATE.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {GATE.name} YOK — gate dosyası taşınmış olabilir')
        return 1

    ham = io.open(GATE, encoding='utf-8').read()
    s = yorum_maskele(ham)

    # Yalnız BOOL bayraklar sayılır; `static let x = 3` bir eşiktir, gate değil.
    kapilar = re.findall(r'static\s+(?:let|var)\s+(\w+)\s*(?::\s*Bool\s*)?=\s*(true|false)\b', s)
    adlar = [a for a, _ in kapilar]

    # 🔴 VAKUM: hiç bulunamadıysa desen değişmiştir; "temiz" DENMEZ.
    if not adlar:
        print('🔴 ÖLÇÜLEMEDİ: FeatureGate\'te tek bool bayrak bulunamadı — desen değişmiş')
        return 1

    if not TABAN.is_file():
        io.open(TABAN, 'w', encoding='utf-8').write(f'{len(adlar)}\n')
        print(f'ⓘ TABAN KURULDU: {len(adlar)} gate ({", ".join(adlar)})')
        return 0
    try:
        taban = int(io.open(TABAN, encoding='utf-8').read().strip().split()[0])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    n = len(adlar)
    if n > taban:
        print(f'🔴 GATE CIRCIRI KIRILDI: {n} gate > taban {taban} — YENİ KAPI EKLENDİ')
        print(f'   mevcut: {", ".join(adlar)}')
        print('   ⚠ GEREK-0120: kapsama bir GRADYANDIR, kapı değil. Bugün oyuncunun')
        print('     elinde olan bir yüzey yarın bir bayrağın arkasına ALINAMAZ —')
        print('     bu, kazanılmış bir şeyi geri almaktır ve `= false` tek karakterlik')
        print('     bir düzenlemedir: hiçbir test kırılmaz, yüzey yalnızca YOK OLUR.')
        print('   ⇒ Yeni gate GERÇEKTEN hiç açılmamış bir yüzey içinse tabanı AYNI')
        print('     COMMIT\'te ve gerekçesiyle güncelle. Ucuz değil, kayda geçer.')
        return 1

    if n < taban:
        print(f'✅ GATE CIRCIRI: {n} gate < taban {taban} — DÜŞTÜ.')
        print(f'   mevcut: {", ".join(adlar)}')
        print('   ⚠ Tabanı AYNI COMMIT\'te güncelle ve HANGİSİ olduğunu yaz:')
        print('     yüzey AÇILDI mı (gradyan ilerledi) yoksa SİLİNDİ mi (kural ihlali)?')
        print('     İkisi aynı sayıyı üretir; sessiz geçilmez.')
        return 0

    print(f'✅ GATE CIRCIRI TEMİZ ({n} gate = taban {taban} · {", ".join(adlar)})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
