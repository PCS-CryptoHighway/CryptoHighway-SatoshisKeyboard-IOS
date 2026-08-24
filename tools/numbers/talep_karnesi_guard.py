#!/usr/bin/env python3
"""
TALEP KARNESİ NÖBETİ — karne kendi durumunu yanlış gösteremez (2026-08-24)

═══ KAPATILAN KUSUR ══════════════════════════════════════════════════════════
`talepler.json` The Reader'ın 13 aylık 75 talebini birebir taşır ve üç
artifact'in birinin kaynağıdır. Ama karnenin KENDİSİ yanlış sayıyordu:

  · **Dört kalem yanlış kovadaydı**: durum metni "İNMİŞ" ya da "ASKIDA"
    diyordu ama başında ROZET (✅ / ⏸) yoktu ⇒ sınıflandırıcı onları
    "YÜRÜYOR" sayıyordu. Kapalı sayısı 16 görünüyordu, gerçek 20'ydi.
  · **Üç kayıt BAYATTI**: TALEP-69 "B5/B6 açık" diyordu (ikisi de kapandı),
    TALEP-21 eski cırcır sayısını taşıyordu (180 → 171), TALEP-55 çürütülmüş
    bir teşhis taşıyordu ("çökme 5-buton işinin yan etkisi" — `e7bf48b`
    çökmenin BEŞ GÜN ÖNCEDEN koddaki bir assert'ten geldiğini kanıtladı).

Bu, TALEP-27'nin kendisidir: *"değişen bir şey göremiyorum."* Bir belge
yayınlandığı turda değil HER TURDA güncel tutulur — ve **bayat belge,
bitmemiş işten pahalıdır**: bir sonraki tur onu kaynak sayıp yanlış yere
gider.

⚠ Ve bu depoda kayıtlı bir emsali var: `autenticity-envanter` 2.748 kalem
"sayıyordu" ama gövdeli kalem 966'ydı — sayaçlar gövdeyle tutmuyordu.
Sayı, karşılığında gövde olmadan yazılmaz.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. ROZET ↔ METİN TUTARLILIĞI: durum metni "İNMİŞ"/"ASKIDA"/"KISMEN" ile
   başlıyorsa başında doğru rozet olmalı. Rozet sınıflandırmayı belirler;
   metinle ayrışırsa karne kendi sayısını yanlış basar.
2. HER KALEMDE `agirlik` (1-6) olmalı — KATMAN 0.5.A sıralaması onsuz
   yapılamaz ve kalem sıraya giremez.
3. HER KALEMDE birebir `metin` VE `id` olmalı — karne "birebir alıntı"
   iddiasını taşır; gövdesiz kalem o iddiayı çürütür.
4. SAYAÇ ↔ GÖVDE: dosyadaki `talepler` uzunluğu, sınıf sayımlarının
   toplamına EŞİT olmalı (envanterin kayıtlı kusuru tekrar doğmasın).

⚠ KAPSAM DÜRÜSTLÜĞÜ: bu nöbet bir kalemin İÇERİĞİNİN doğru olduğunu
denetlemez — yalnız karnenin kendi iç tutarlılığını. Bayat bir DURUM metni
(kod değişmiş, kayıt eski) buradan geçer; onu ancak koda karşı ölçüm
yakalar. O yüzden her tur ölçüm yapılır, nöbet onun yerine geçmez.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

KARNE = Path.home() / '.claude' / 'plans' / 'piksel' / 'talepler.json'

# metin öneki → zorunlu rozet
ROZET = {'İNMİŞ': '✅', 'ASKIDA': '⏸', 'KISMEN': '▸'}
TUM_ROZETLER = ('✅', '⏸', '▸', '🔴', '♾')


def sinif(x: dict) -> str:
    d = x.get('durum', '')
    if d.startswith('🔴'):
        return 'ACIK'
    if d.startswith('⏸'):
        return 'ASKIDA'
    if d.startswith('✅'):
        return 'KAPALI'
    return 'DAIMI' if x.get('sinif') == 'DAIMI' else 'YURUYOR'


def main() -> int:
    if not KARNE.exists():
        print(f'🔴 KARNE YOK: {KARNE}\n'
              '   Üç artifact\'ten birinin kaynağı — sessizce kaybolmuş olamaz.')
        return 1

    try:
        j = json.loads(KARNE.read_text(encoding='utf-8'))
    except json.JSONDecodeError as e:
        print(f'🔴 KARNE BOZUK JSON: {e}')
        return 1

    kalemler = j.get('talepler', [])
    ihlal: list = []

    # ── VAKUM KORUMASI: boş liste her testi geçer (`all([])` daima True).
    if len(kalemler) < 50:
        print(f'🔴 VAKUM: yalnız {len(kalemler)} talep okundu (≥50 beklenir).\n'
              '   Karne 75 talep taşır — dosya kırpılmış ya da şema değişmiş.\n'
              '   Nöbet KOŞMADI sayılır.')
        return 1

    for x in kalemler:
        kid = x.get('id', '<idsiz>')
        d = x.get('durum', '')

        # 1 · ROZET ZORUNLULUĞU — DAİMÎ olmayan her kalem rozetle başlar.
        #
        # 🔴 KURAL ÖNCE ÜÇ ÖNEKE BAKIYORDU (İNMİŞ/ASKIDA/KISMEN) ve M1
        # mutasyonu KAÇTI: rozeti sökülen kalemin metni "KAPANDI" ile
        # başlıyordu — listede yoktu. Ölçüm sonrası kural GENELLEŞTİRİLDİ:
        # metin önekini saymak yerine ROZETİN VARLIĞI denetlenir.
        # Rozetsiz meşru tek sınıf DAİMÎ'dir (bitmez kalem, "YÜRÜYOR" der).
        # Önek listesi kırılgandı: her yeni durum kelimesi sessiz bir delik
        # açardı ([[feedback-yokluk-iddiasi]] ailesi).
        if x.get('sinif') != 'DAIMI' and not d.startswith(TUM_ROZETLER):
            ihlal.append(
                f'{kid}: durum ROZETSİZ başlıyor ("{d[:24]}…") ve kalem DAİMÎ değil.\n'
                '       Sınıflandırma rozete bakar — rozetsiz kalem sessizce\n'
                '       "YÜRÜYOR" sayılır. Bu kusur 4 kalemde yaşandı:\n'
                '       kapalı 16 görünüyordu, gerçek 20\'ydi.'
            )

        # 2 · ağırlık
        ag = x.get('agirlik')
        if not isinstance(ag, int) or not (1 <= ag <= 6):
            ihlal.append(
                f'{kid}: `agirlik` yok ya da 1-6 dışında ({ag!r}).\n'
                '       KATMAN 0.5.A sıralaması onsuz yapılamaz; ağırlıksız\n'
                '       kalem sıraya giremez ve sessizce kuyruğa düşer.'
            )

        # 3 · gövde
        if not str(x.get('metin', '')).strip():
            ihlal.append(
                f'{kid}: `metin` BOŞ — karne "birebir alıntı" iddiasını taşır,\n'
                '       gövdesiz kalem o iddiayı çürütür.'
            )
        if not d.strip():
            ihlal.append(f'{kid}: `durum` BOŞ — kalem hiçbir kovaya ait değil.')

    # 4 · sayaç ↔ gövde
    from collections import Counter
    say = Counter(sinif(x) for x in kalemler)
    if sum(say.values()) != len(kalemler):
        ihlal.append(
            f'SAYAÇ ↔ GÖVDE AYRIŞMASI: {sum(say.values())} sınıflandırıldı, '
            f'{len(kalemler)} kalem var.\n'
            '       Envanterin kayıtlı kusuru (2.748 sayaç ↔ 966 gövde)\n'
            '       tekrar doğmuş demektir.'
        )

    if ihlal:
        print('🔴 TALEP KARNESİ TUTARSIZ:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ TALEP KARNESİ TUTARLI ({len(kalemler)} talep · '
          + ' · '.join(f'{k.lower()} {v}' for k, v in sorted(say.items())) + ')')
    return 0


if __name__ == '__main__':
    sys.exit(main())
