#!/usr/bin/env python3
"""
MÜHÜR KAPSAMI NÖBETİ — mühür TİPİ kapsar, DOSYAYI değil (2026-08-25)

═══ KAPATILAN KUSUR (aynı gün yaşandı, bu turda bulundu) ════════════════════
`CustomSegmentedPicker.swift` bu oturumda mühürlendi. Mühür DOĞRUYDU:
`CustomSegmentedPicker` tipinin dış çağrısı gerçekten sıfır. Ama dosya İKİ
tip bildiriyor ve kardeşi **CANLI**:

    CustomSegmentedPicker   → çağrısız  ✅ mühür haklı
    RoundedSegmentedPicker  → `AvatarSelection.swift:102`  ← AN-0 KAYIT EKRANI

Muafiyet TİPE değil DOSYAYA uygulandı: canlı kardeşteki tetiğe de
`// his:[YOK] — tip ÇAĞRISIZ … bu dokunuş hiç yaşanmıyor` yazıldı.
Yaşanıyordu. O tetik avatar kategorisi seçicisidir (Robotic/Human/Animal) ve
oyuncu KAYIT OLURKEN ona basar — yani kusur, huninin en zayıf halkasında,
bir gün önce "kapattığım" AN-0 zincirinin tam ortasında oturuyordu.

🔴 SINIFI: bu bir yazım hatası değil, bir YETKİ genişlemesi. İnsan bir TİPE
muafiyet verdi; araç onu DOSYAYA genişletti. **Kimsenin vermediği bir aftır**
ve sessizdir — cırcır düşer, nöbetler yeşil kalır, oyuncu sessiz bir düğmeye
basar. Tam olarak [[feedback_vakum_basari]] ailesi: muafiyetin BAŞARISI ile
BAŞARISIZLIĞI aynı şekle sahip (ikisinde de sayı düşer).

Ve [[feedback_hatirlamak_mekanizma_degil]]: bu kusuru bir yorumla ("dikkat et,
kardeş tip canlı olabilir") kapatmak İLK çözüm olurdu. Bu dosya mekanizma
hâlidir — kapsam artık ölçülür.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. **CANLI TİPTE MUAFİYET YOK.** Ölüm mührü taşıyan bir dosyada, ölçümle
   CANLI olan bir tipin içindeki tetik `his:[YOK]` taşıyamaz. Taşıyorsa
   muafiyet kardeşinden ödünç alınmıştır ⇒ KIRMIZI.
2. **BAYAT MÜHÜR.** Mührün ADINI ANDIĞI sembol ölçümle canlıysa ⇒ KIRMIZI.
   Lehçeden bağımsız: yedi biçimin hepsi `tools/ortak/muhur.py` sözlüğünden
   okunur, elle regex yazılmaz.
3. **KARIŞIK DOSYA GÖRÜNÜR KALIR.** Ölü + canlı tip aynı dosyadaysa, ihlal
   olmasa bile SAYIYLA basılır — sessiz bir karışıklık bir sonraki mührü
   yine yanlış yere yazdırır.

⚠ KAPSAM SINIRI: bu nöbet muafiyetin GEREKÇESİNİ denetlemez. Canlı bir tipte
`his:[YOK]` **meşru olabilir** (klavye kapatma jesti, geri/kapatma) — ama o
zaman gerekçe mühre değil KENDİ KARARINA dayanmalı. Nöbet bu ayrımı
"mühür sözcüğü gerekçede geçiyor mu" ile yapar: mühre atıf yapan muafiyet
canlı tipte geçersizdir, kendi gerekçesini yazan muafiyet geçerlidir.

⚠ İKİNCİ SINIR: `satir_tipleri` "üstteki en son bildirim" kuralını kullanır;
iç içe tiplerde en içteki adı vermez. Bu depoda tipler dosya düzeyinde ve
ardışık — ölçüldü. Kural değişirse bu nöbet önce YANLIŞ POZİTİF verir
(sessizce kaçırmaz), ki doğru başarısızlık yönü budur.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz            # noqa: E402
from muhur import (                    # noqa: E402
    HIS_YOK, bildirilen_tipler, cagiranlar, indeksle, olu_yuzeyler,
    olum_iddiasi, satir_tipleri,
)

SRC = KOK / 'CryptoHighway'
TETIK = re.compile(r'\bButton\s*\{|\.onTapGesture')
# Muafiyet mühre yaslanıyor mu — "tip ÇAĞRISIZ", "yukarıdaki mühür" gibi.
MUHRE_YASLANAN = re.compile(r'ÇAĞRISIZ|mühür|MÜHÜR|ÖLÜ|ulaşılam|yaşanmıyor')


def main() -> int:
    dosyalar = sorted(SRC.rglob('*.swift'))
    if len(dosyalar) < 400:
        print(f'🔴 VAKUM: {len(dosyalar)} Swift dosyası (≥400 beklenir) — nöbet KOŞMADI.')
        return 1

    ham = {p: p.read_text(encoding='utf-8', errors='ignore') for p in dosyalar}
    kod = {p: yorumsuz(h) for p, h in ham.items()}
    ix = indeksle(kod)
    olu = olu_yuzeyler(ham, kod)

    ihlal: list[str] = []
    karisik: list[str] = []

    for p in dosyalar:
        iddia = olum_iddiasi(ham[p], p.stem)
        if not iddia:
            continue
        sinif, ozet = iddia
        tipler = bildirilen_tipler(kod[p])
        if not tipler:
            continue

        # CANLI = ölü kümenin DIŞINDAN çağrılıyor. Ölüden ölüye giden çağrı
        # oyuncuya varmaz ([[olu_bilesen_muafiyeti_guard]] M0 dersi).
        canli = {t for t in tipler if cagiranlar(t, kod, olu.ulasilmaz, indeks=ix)}
        if not canli:
            continue

        karisik.append(
            f'{p.relative_to(SRC)} [{sinif}] ölü={sorted(tipler - canli)} '
            f'CANLI={sorted(canli)}'
        )

        # ── 2 · BAYAT MÜHÜR: mührün andığı sembolün kendisi canlıysa
        if p.stem in canli:
            ihlal.append(
                f'`{p.stem}` mührü ({ozet}) ÖLÜ diyor ama tip ÖLÇÜMLE CANLI.\n'
                '       Mühür bir İDDİADIR, ölü olmak bir ÖLÇÜMDÜR — ayrıştılar.\n'
                '       ⇒ Ya mühür kaldırılır ve his/borç geri gelir, ya gerekçe\n'
                '         yenilenir. İkisi de bir KARARDIR; sessiz geçiş değil.'
            )

        # ── 1 · CANLI TİPTE, MÜHRE YASLANAN MUAFİYET
        ks = kod[p].split('\n')
        hs = ham[p].split('\n')
        tip_ad = satir_tipleri(kod[p])
        for i, l in enumerate(ks):
            if not TETIK.search(l):
                continue
            if tip_ad[i] not in canli:
                continue
            pencere = '\n'.join(hs[max(0, i - 3):i + 1])
            if not HIS_YOK.search(pencere):
                continue
            if not MUHRE_YASLANAN.search(pencere):
                continue  # kendi gerekçesini yazan muafiyet meşrudur
            ihlal.append(
                f'`{p.stem}`:{i + 1} — CANLI tip `{tip_ad[i]}` içindeki tetik, '
                f'ÖLÜ kardeşinin mührüne yaslanarak muaf tutulmuş.\n'
                '       İnsanın TİPE verdiği muafiyet DOSYAYA genişletilmiş:\n'
                '       kimsenin vermediği bir aftır ve sessizdir.\n'
                '       ⇒ Ya his eklenir, ya muafiyet KENDİ gerekçesini yazar\n'
                '         (jest/geri gibi) — mühre atıf yapamaz.'
            )

    if ihlal:
        print(f'🔴 MÜHÜR KAPSAMI KIRIK: {len(ihlal)}')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ MÜHÜR KAPSAMI TEMİZ — {len(olu.yuzeyler)} ölü yüzey · '
          f'{len(olu.bilesenler)} mühürlü bileşen · {len(olu.turev)} türev · '
          f'{len(karisik)} karışık dosya')
    # Karışıklık İHLAL değil ama SESSİZ de kalamaz: bir sonraki mührü yine
    # yanlış yere yazdıran şey tam olarak budur.
    for k in karisik:
        print(f'   · ⚠ KARIŞIK {k}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
