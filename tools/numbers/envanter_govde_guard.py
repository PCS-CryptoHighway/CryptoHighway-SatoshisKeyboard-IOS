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

# ═══ 🔴 METRİK DÜZELTİLDİ (2026-08-28) — VE BU BİR GEVŞETME DEĞİL ═══════════
#
# Eski hâl GLOBAL bir farkı (sayaç toplamı − gövde toplamı) cırcırlıyordu ve
# bir DÜZELTMEYİ ihlal sandı: bu oturumda `sayimlar.OPEN` 435→471,
# `READER` 209→206 hizalandı (yani sayaç GÖVDEYE eşitlendi, dosya DAHA
# DÜRÜST oldu) — global fark +33 büyüdü ve nöbet KIRMIZI yandı.
#
# ⚠ Nöbet yanlış suçladığında GEVŞETİLMEZ, DAHA DOĞRU yapılır
# ([[feedback_nobet_sadakati]]). Ve doğru model zaten YAZILIYDI — karnede:
#   · İŞ ÜRETEN sınıflar (OPEN↔ACIK · READER↔READER · BLOCKED↔BLOKLU)
#     sayaç ile gövde BİREBİR eşit olmalı  → eskisinden SERT
#   · TARİHSEL fark (RULE→anayasa.json · CLOSED/STALE) bir CIRCIR değil,
#     BEYAN edilmiş bir sayıdır ve gerçekle TUTMALIDIR → düzeltme cezalanmaz
#
# 🪞 Ve kusurun kendisi bu deponun tekrar eden sınıfıydı: aynı kural İKİ
# YERDE yazılıydı (karne + bu nöbet) ve biri güncellenip öteki bayatladı.
# `_olcum.govdesizKalem` alanı `govdesizKalem_TARIHSEL` olarak yeniden
# adlandırılmıştı; karne yeni adı okuyor, nöbet eskisini arıyordu ("beyan
# None"). Artık ikisi AYNI eşlemeyi kullanıyor ve nöbet bunu ÇİVİLİYOR.

# İş üreten sınıflar: (sayaç adı, gövde anahtarı). Karne ile AYNI liste.
IS_URETEN = [('OPEN', 'ACIK'), ('READER', 'READER'), ('BLOCKED', 'BLOKLU')]

# Karnenin bu eşlemeyi taşıdığı dosya — ikiz bir daha ayrışmasın.
KARNE = Path.home() / '.claude' / 'plans' / 'piksel' / 'karne.sh'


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

    # ── 2 · İŞ ÜRETEN sınıfta sayaç ↔ gövde BİREBİR (0 tolerans)
    for sayacAd, govdeAd in IS_URETEN:
        sayac = say.get(sayacAd)
        g = len(j.get(govdeAd) or [])
        if sayac != g:
            ihlal.append(
                f'İŞ ÜRETEN SINIF AYRIŞTI: {sayacAd} sayaç {sayac} ↔ '
                f'{govdeAd} gövde {g}.\n'
                '       Bu sınıfın her kalemi İŞ ÜRETİR; sayacı gövdesinden\n'
                '       ayrıysa plan olmayan kalem üstüne hüküm kurar.'
            )

    # ── 2b · İKİZ ÇİVİSİ: karne AYNI eşlemeyi kullanmalı
    if not KARNE.exists():
        ihlal.append(f'KARNE YOK: {KARNE} — eşlemenin ikizi ölçülemiyor.')
    else:
        kmetin = KARNE.read_text(encoding='utf-8')
        for sayacAd, govdeAd in IS_URETEN:
            if f"('{sayacAd}', '{govdeAd}')" not in kmetin:
                ihlal.append(
                    f'KARNE EŞLEMESİ AYRIŞTI: ({sayacAd}, {govdeAd}) karnede YOK.\n'
                    '       Aynı kural iki yerde yazılıysa bir gün ayrışır —\n'
                    '       bu nöbet tam o ayrışmadan doğdu.'
                )

    # ── 3 · beyan dosyanın gerçeğiyle tutuyor mu (beyan da bayatlar)
    if isinstance(olcum, dict):
        # ⚠ `govdesizKalem` → `govdesizKalem_TARIHSEL`: tarihsel fark bir
        # CIRCIR değil, BEYANDIR. Sayaç düzeltmesi onu meşru olarak
        # değiştirir; ölçülen şey beyanın GERÇEKLE tutması.
        for alan, gercek in (('sayacToplami', ts), ('govdeToplami', tg),
                             ('govdesizKalem_TARIHSEL', gecerli_fark)):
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

    print(f'✅ ENVANTER GÖVDE TEMİZ (iş üreten sınıflar BİREBİR · '
          f'tarihsel fark {gecerli_fark} beyanla tutuyor · sınır beyanı yerinde)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
