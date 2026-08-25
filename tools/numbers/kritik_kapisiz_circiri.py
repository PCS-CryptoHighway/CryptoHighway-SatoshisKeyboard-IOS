#!/usr/bin/env python3
"""
KRİTİK KAPISIZ CIRCIRI — anayasanın en ağır boşluğu büyüyemez (2026-08-25)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`piksel/kapi-dogrulama.json` derin denetimi 468 kuralı işledi ve **46'sını
KRİTİK ve KAPISIZ** işaretledi: bunlar oyunun en ağır kurallarıdır
(compliance 26 · ekonomi 18 · güvenlik 2) ve hiçbirini denetleyen bir kapı
yoktu.

Bir liste tek başına iş üretmez — üretmesi için **yön** gerekir. Bu deponun
kayıtlı cevabı cırcırdır (C8/C9 dil borcu · dokunuş hissi · ölü-bileşen
muafiyeti): *sayı ARTAMAZ; düştükçe taban AYNI COMMIT'te güncellenir.*

⚠ VE BU CIRCIRIN TABANI ÖLÇÜMLE DÜŞTÜ, ELLE DEĞİL: 46'nın 14'ünün kapısı
zaten vardı ya da bu turda yazıldı ⇒ **32**. Bu düşüşün bir kısmı gerçek iş,
bir kısmı BAYAT KAYIT düzeltmesiydi — ikisi taban dosyasında ayrı ayrı yazılı.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. `kritikKapisiz` listesindeki kurallardan **kapıda anılmayanların sayısı**
   tabandan büyük olamaz.
2. Düşerse: taban AYNI COMMIT'te güncellenir (yoksa cırcır gevşer ve bir
   sonraki artış görünmez).
3. Liste kaybolamaz / kırpılamaz — vakum kapısı.

⚠ KAPSAM DÜRÜSTLÜĞÜ — İKİ SINIR, ikisi de yazılı:
  · "Kapıda anılıyor" ≠ "çivilenmiş". Bu cırcır BİR ADAY LİSTESİNİ küçültür,
    kanıt üretmez. Tek geçerli kanıt mutasyondur — `anayasa-kapi-olcumu`nun
    kendi kaydı bunu bir vakayla gösteriyor (GEREK-0272 sembol eşleşmesiyle
    "kapılı" sayılmıştı; mutasyonda 90 nöbetin hiçbiri kırmızı yanmadı).
  · Sayı yalnız `kritikKapisiz` listesini ölçer — anayasanın 3.691 kuralının
    tamamını DEĞİL. Kapsam `anayasa_kapi_kaydi_guard`ta ayrıca basılır.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import importlib.util
import json
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PLANLAR = Path.home() / '.claude' / 'plans' / 'piksel'
KAPI_DOG = PLANLAR / 'kapi-dogrulama.json'
ANAYASA = PLANLAR / 'anayasa.json'
TABAN = Path(__file__).resolve().parent / 'kritik_kapisiz_taban.txt'


def _tara():
    """`anayasa_kapi_kaydi_guard`ın tarayıcısını YENİDEN YAZMADAN kullan.

    🔴 Kopyalamak yasak: iki tarayıcı iki gerçek üretir ve bu deponun kayıtlı
    kusurudur (mühür yedi lehçede yazılmıştı, üç nöbet üç ayrı sözlük
    kullanıyordu). Tek kaynak, tek tanım.
    """
    yol = Path(__file__).resolve().parent / 'anayasa_kapi_kaydi_guard.py'
    spec = importlib.util.spec_from_file_location('_akk', yol)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return set(m.tara(m.KAPI_DESENLERI))


def main() -> int:
    for p in (KAPI_DOG, ANAYASA, TABAN):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p} yok — "bakamadım" ile "temiz" aynı değildir.')
            return 1

    try:
        kd = json.loads(KAPI_DOG.read_text(encoding='utf-8'))
    except json.JSONDecodeError as e:
        print(f'🔴 kapi-dogrulama.json BOZUK: {e}')
        return 1

    # 🔴 LİSTE TÜRETİLİR, OKUNMAZ — ve bu bir KAZADAN öğrenildi (2026-08-25).
    # M3 mutasyonunda `kritikKapisiz` alanını 5 kaleme kırptım ve YEDEĞİNİ
    # ALMAMIŞTIM; alan git altında olmayan bir dosyada. Kurtarma yalnız şu
    # yüzden mümkün oldu: `kritikKapisiz` zaten `sonuclar`ın TÜREVİ —
    # (agirlik == kritik && hukum başlar KAPISIZ). Yani veri iki yerde
    # duruyordu ve biri ötekinden hesaplanabiliyordu.
    # ⇒ İki ders, ikisi de bu deponun kayıtlı ailesinden:
    #   (a) Bir mutasyon KAYNAK VERİYE dokunacaksa önce yedeklenir.
    #   (b) Türetilebilen bir alan OKUNMAZ, TÜRETİLİR — kopya bayatlar.
    # Nöbet artık `sonuclar`dan hesaplıyor; `kritikKapisiz` alanı bozulsa
    # bile hüküm doğru kalır, ve alan ile türetim AYRIŞIRSA o da söylenir.
    sonuclar = kd.get('sonuclar', [])
    kritik = [
        x.get('id') for x in sonuclar
        if isinstance(x, dict)
        and str(x.get('agirlik', '')).lower() == 'kritik'
        and str(x.get('hukum', '')).upper().startswith('KAPISIZ')
    ]
    kritik = [i for i in kritik if i]

    # ── VAKUM: kaynak kırpılırsa "kapısız 0" yalanı doğar.
    if len(sonuclar) < 400:
        print(f'🔴 VAKUM: `sonuclar` yalnız {len(sonuclar)} kalem (≥400 beklenir).')
        return 1

    # 🔴 VAKUM EKSENİ DÜZELTİLDİ (2026-08-25). Eski koruma `kritik` — yani
    # KAPISIZ olanların sayısı — 40'ın altına düşerse vakum sayıyordu. Ama o
    # sayı bu cırcırın DÜŞÜRMEYE ÇALIŞTIĞI sayıdır: 15 kalem doğrulanıp
    # KAPI-VAR damgası alınca 46→30 indi ve nöbet **gerçek işi vakum sandı**.
    # *Bir korumanın, koruduğu şeyin ilerlemesini engellemesi, korumanın
    # yanlış eksende olduğunun kanıtıdır.*
    #
    # Doğru soru: KAYNAK kırpıldı mı? Onun ölçüsü kritik kalemlerin TOPLAMI
    # (kapılı + kapısız) — o sayı sabittir ve düşerse veri gerçekten kaybolmuştur.
    kritik_tum = [
        x for x in sonuclar
        if isinstance(x, dict) and str(x.get('agirlik', '')).lower() == 'kritik'
    ]
    if len(kritik_tum) < 40:
        print(f'🔴 VAKUM: `sonuclar`da kritik kalem yalnız {len(kritik_tum)} (≥40 beklenir).\n'
              '   Kaynak kırpılmış ya da şema değişmiş — nöbet KOŞMADI sayılır.')
        return 1

    # Türetim ile kayıtlı alan ayrışıyorsa SESSİZ kalınmaz: alan bayatlamış
    # ya da elle kurcalanmış demektir.
    alan = {x.get('id') for x in kd.get('kritikKapisiz', []) if isinstance(x, dict)}
    if alan and alan != set(kritik):
        print(f'⚠ `kritikKapisiz` alanı türetimle AYRIŞIYOR '
              f'(alan {len(alan)} · türetim {len(kritik)}) — alan bayat, hüküm türetimden.')

    kapida = _tara()
    if len(kapida) < 20:
        print(f'🔴 VAKUM: kapı taramasında yalnız {len(kapida)} GEREK anıldı (≥20).')
        return 1

    kalan = sorted(i for i in kritik if i not in kapida)
    n = len(kalan)

    try:
        taban = int(TABAN.read_text(encoding='utf-8').strip().split()[0])
    except Exception as e:  # noqa: BLE001
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    if n > taban:
        yeni = [i for i in kalan if i not in _onceki_kalan()]
        print(f'🔴 KRİTİK KAPISIZ ARTTI: {n} > taban {taban}')
        print(f'   Anayasanın EN AĞIR kuralları kapısız kaldı. Yeni: {", ".join(yeni) or "?"}')
        print('   Bir kapı silindiyse geri gelir; yeni bir kritik kural doğduysa\n'
              '   kapısı AYNI TURDA yazılır — bu liste büyüyemez.')
        return 1

    # Sınıf kırılımı: hangi ağırlıkta ne kaldığı GÖRÜNÜR kalsın.
    try:
        an = {k['id']: k for k in json.loads(ANAYASA.read_text(encoding='utf-8'))['kurallar']}
    except Exception:  # noqa: BLE001
        an = {}
    from collections import Counter
    sinif = Counter(an.get(i, {}).get('sinif', '?') for i in kalan)

    dus = (f' — DÜŞTÜ ({taban}→{n}), tabanı AYNI COMMIT\'te güncelle'
           if n < taban else '')
    print(f'✅ KRİTİK KAPISIZ CIRCIRI TUTUYOR: {n} ≤ taban {taban}{dus}')
    print(f'   · {len(kritik)} kritik kalemin {len(kritik) - n}\'inde kapı var')
    print(f'   · kalan sınıf dağılımı: '
          + ' · '.join(f'{k} {v}' for k, v in sorted(sinif.items())))
    print('   · ⚠ SINIR: "kapıda anılıyor" ≠ "çivilenmiş" — tek kanıt mutasyondur.')
    return 0


def _onceki_kalan() -> set:
    """Taban dosyasındaki kayıtlı kalan listesi (varsa) — yeni gireni adlandırmak için."""
    out = set()
    for satir in TABAN.read_text(encoding='utf-8').splitlines():
        if satir.startswith('# id:'):
            out.update(x.strip() for x in satir[5:].split(','))
    return out


if __name__ == '__main__':
    sys.exit(main())
