#!/usr/bin/env python3
"""
ENVANTER GÖVDE NÖBETİ — sayaç gövdesiz yazılamaz (2026-08-25)

═══ KAPATILAN KUSUR ══════════════════════════════════════════════════════════
`autenticity-envanter-2026-08-16.json` bu külliyatın en büyük tek belgesi ve
"2.748 kalem koda karşı damgalandı" iddiasını taşıyor. Ölçüldü (2026-08-25):

    sayaç toplamı : 2767
    gövdeli kalem :  970
    ⇒ GÖVDESİZ    : 1797

RULE (797) · CLOSED (973) · STALE (199) sınıflarının gövdesi **hiç
yazılmamış**; READER 209↔206 ve OPEN 435↔471 ayrışıyor.

Bu, bu deponun en pahalı kayıtlı kusur sınıfı ([[feedback-vakum-basari]] +
[[feedback-ham-sayi-yaniltir]]): **bir sayı, karşılığı olmadan da yazılabilir**
— ve yazıldığı anda plan onu gerçek sanıp üstüne hüküm kurar. Planın kendi
kaydı: *"797 RULE kalemini kullan" demiştim. Yapılamaz — diskteki gövde: 0.
Taranacak şey yok.*

⚠ VE BU BİR "DÜZELTİLECEK SAYI" DEĞİL: gövdeleri üretmek 1.797 kalemlik ayrı
bir iştir. Nöbetin işi farkı KAPATMAK değil, **BÜYÜMESİNİ ENGELLEMEK** ve
dosyanın kendi sınırını görünür tutmak.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. `_olcum` bloğu DURMALI — dosyanın kendi sınır beyanı. Silinirse bir
   sonraki okuyucu `sayimlar`ı gövde sanır ve olmayan kalemler üstüne
   hüküm kurar (bu tam olarak yaşandı).
2. GÖVDESİZ SAYI CIRCIRI: fark ARTAMAZ. Yeni bir sayaç gövdesiz eklenirse
   ya da mevcut gövde silinirse KIRMIZI. Düşerse `_olcum` AYNI COMMIT'te
   güncellenir (C8/C9 cırcırının deseni).
3. `_olcum` içindeki sayılar DOSYANIN GERÇEĞİYLE tutmalı — beyan da
   bayatlayabilir; beyanın kendisi ölçülür.

⚠ KAPSAM DÜRÜSTLÜĞÜ: bu nöbet gövdeli kalemlerin İÇERİĞİNİ denetlemez,
yalnız sayaç↔gövde ilişkisini. Gövdeli ama YANLIŞ bir kalem buradan geçer.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ENV = Path.home() / '.claude' / 'plans' / 'autenticity-envanter-2026-08-16.json'

# Cırcır tabanı — 2026-08-25 ölçümü. ARTAMAZ.
TABAN_GOVDESIZ = 1797


def main() -> int:
    if not ENV.exists():
        print(f'🔴 ENVANTER YOK: {ENV}\n'
              '   Külliyatın en büyük belgesi — sessizce kaybolmuş olamaz.')
        return 1

    try:
        j = json.loads(ENV.read_text(encoding='utf-8'))
    except json.JSONDecodeError as e:
        print(f'🔴 ENVANTER BOZUK JSON: {e}')
        return 1

    ihlal: list = []

    say = j.get('sayimlar', {})
    govde = {k: len(v) for k, v in j.items() if isinstance(v, list)}
    ts = sum(v for v in say.values() if isinstance(v, int))
    tg = sum(govde.values())
    gecerli_fark = ts - tg

    # ── VAKUM KORUMASI: boş/kırpılmış dosya her testi geçer.
    if ts == 0 or not govde:
        print(f'🔴 VAKUM: sayaç toplamı {ts}, gövde anahtarı {len(govde)}.\n'
              '   Dosya kırpılmış ya da şema değişmiş — nöbet KOŞMADI sayılır.')
        return 1

    # ── 1 · sınır beyanı duruyor mu
    olcum = j.get('_olcum')
    if not isinstance(olcum, dict) or not str(olcum.get('uyari', '')).strip():
        ihlal.append(
            '`_olcum` sınır beyanı YOK ya da boş.\n'
            '       Silinirse bir sonraki okuyucu `sayimlar`ı GÖVDE sanır ve\n'
            '       olmayan kalemler üstüne hüküm kurar — bu tam olarak yaşandı\n'
            '       ("797 RULE kalemini tara" denmişti, diskteki gövde 0\'dı).'
        )

    # ── 2 · cırcır: gövdesiz sayı ARTAMAZ
    if gecerli_fark > TABAN_GOVDESIZ:
        ihlal.append(
            f'GÖVDESİZ SAYI ARTTI: {gecerli_fark} > taban {TABAN_GOVDESIZ}.\n'
            f'       (sayaç {ts} · gövde {tg})\n'
            '       Yeni bir sayaç gövdesiz eklenmiş ya da mevcut gövde\n'
            '       silinmiş. Hiçbir sayı, karşılığında gövde olmadan yazılmaz.'
        )

    # ── 3 · beyan dosyanın gerçeğiyle tutuyor mu (beyan da bayatlar)
    if isinstance(olcum, dict):
        for alan, gercek in (('sayacToplami', ts), ('govdeToplami', tg),
                             ('govdesizKalem', gecerli_fark)):
            beyan = olcum.get(alan)
            if beyan != gercek:
                ihlal.append(
                    f'`_olcum.{alan}` BAYAT: beyan {beyan}, gerçek {gercek}.\n'
                    '       Sınır beyanının kendisi de ölçülür — bayat beyan,\n'
                    '       beyansızlıktan daha tehlikelidir çünkü GÜVEN verir.'
                )

    if ihlal:
        print('🔴 ENVANTER GÖVDE KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ ENVANTER GÖVDE TEMİZ (sayaç {ts} · gövde {tg} · '
          f'gövdesiz {gecerli_fark} ≤ taban {TABAN_GOVDESIZ} · sınır beyanı yerinde)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
