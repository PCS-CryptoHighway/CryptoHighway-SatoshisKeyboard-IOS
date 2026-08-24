#!/usr/bin/env python3
"""
USTALIK EKSENİ NÖBETİ — "kazanılmışlık dünyayı yükseltir" (2026-08-24)

═══ NE AÇILDI ════════════════════════════════════════════════════════════════
Ryu #12 `PathMastery` — ölçümün tek AÇIK kalemi. `DoctrineAtmosphere`ın
`intensity` parametresi 87 çağrının 85'inde geçilmiyordu; yani "atmosfer
şiddeti" ekseni kodda **var görünüyor, yoktu**.

Kalem pahalı görünüyordu çünkü İKİ AYRI EKSEN tek parametreye yıkılmıştı:

  · YÜZEY ekseni  (hero/oda/şerit ne kadar sakin olmalı) → 85 çağrı yeri
  · USTALIK ekseni (kim kazandı, dünyası ne kadar yükselir) → 0 çağrı yeri

İkincisi, `identitySetComplete` köprüsü (ÖLÜ BAĞLAR dalgası) sayesinde
**çağrı yerlerine sıfır dokunuşla** açılabilir: bileşen ustalığı kendi okur.
Yüzey ekseni mühürlü KALIR.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. TÜM gradyanlar `etkinSiddet` okumalı — hiçbiri ham `intensity` okumamalı.
   Biri ham parametreye dönerse aynı ekranda İKİ farklı şiddet doğar
   (bir katman ustalığı görür, öbürü görmez) — mührün korktuğu şeyin ta
   kendisi, üstelik daha sinsi hâli: tek dosyanın İÇİNDE.

2. `ustalikVar` ÜÇ koşulu birden taşımalı: bayrak + kuşanılı hat dolu +
   hat EŞLEŞMESİ.
   Hat kontrolü düşerse bayat bayrak sessizce yükseltir: oyuncu doktrini
   değiştirir, eski hattın 5/5'i yeni hatta ustalık gibi görünür.
   ⚠ `IdentityTitleNameplate.earnedResolved` ile AYNI desen olmak ZORUNDA —
   iki yüzey aynı gerçeği farklı okursa 5/5 oyuncu bir ekranda ustalığını
   görür, öbüründe göremez ([[feedback-ikiz-ekran]]).

3. 5/5 OLMAYAN için çarpan TAM `1.0` olmalı.
   `1.02` gibi bir "hafif taban" yazılırsa oyuncuların ~%86'sının dünyası
   sessizce değişir ve bu değişiklik **ölçülmemiş** olur. Alt basamak
   fakirleşmediği gibi, izinsiz de zenginleşmez.

4. Çarpan makul aralıkta kalmalı (1.0 < c ≤ 1.30).
   Üst sınır bir kadraj kararıdır: bunun ötesi "atmosfer" değil "efekt"tir
   ve okunabilirliği düşürür (metin kontrastı vinyetle birlikte bozulur).

⚠ KAPSAM DÜRÜSTLÜĞÜ: yalnız `DoctrineAtmosphere.swift` okunur. Aynı ekseni
başka bir bileşene (`FocusChamberEnvironment` gibi) taşıyan olursa bu nöbet
onu GÖRMEZ — o zaman kapsam GENİŞLETİLİR, nöbet gevşetilmez.

⚠ Nöbet yalnız KODU okur; yorumlar ayıklanır. Sebebi aynı gün ölçüldü:
`otoban_imlec_guard` bir mutasyonu KAÇIRDI çünkü kendi açıklama yorumunu
kod sandı. Aynı aile: `repeatForever` 149 ham isabetin yalnız 10'u koddu.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / 'CryptoHighway' / 'Components' / 'LFAGame' / 'DoctrineAtmosphere.swift'
IKIZ = KOK / 'CryptoHighway' / 'NewComponents' / 'Common' / 'IdentityTitleNameplate.swift'


def yorumsuz(kaynak: str) -> str:
    """`//` satır yorumlarını at — nöbet yalnız KODU okusun."""
    return '\n'.join(re.sub(r'//.*$', '', s) for s in kaynak.split('\n'))


def main() -> int:
    if not HEDEF.exists():
        print(f'🔴 HEDEF YOK: {HEDEF}')
        return 1

    kod = yorumsuz(HEDEF.read_text(encoding='utf-8'))
    ihlal: list = []

    # ── 1. Ham `intensity` yalnız İKİ yerde meşru: tanımı ve `etkinSiddet`.
    ham = [s.strip() for s in kod.split('\n')
           if re.search(r'\bintensity\b', s) and s.strip()]
    kacak = [s for s in ham
             if not re.match(r'var intensity\s*:', s)
             and 'etkinSiddet' not in s]
    if kacak:
        ihlal.append(
            'Ham `intensity` okuyan kod satır(lar)ı var — gradyanlar '
            '`etkinSiddet` okumalı:\n'
            + '\n'.join(f'         · {s[:72]}' for s in kacak) + '\n'
            '       Biri ham parametreye dönerse AYNI EKRANDA iki farklı\n'
            '       şiddet doğar: bir katman ustalığı görür, öbürü görmez.'
        )

    if not re.search(r'private var etkinSiddet\s*:\s*CGFloat\s*\{[^}]*intensity[^}]*ustalikCarpani',
                     kod):
        ihlal.append(
            '`etkinSiddet` iki ekseni ÇARPMIYOR (`intensity * ustalikCarpani`).\n'
            '       Ustalık, yüzey ekseninin YERİNE geçemez — üstüne biner.'
        )

    # ── 2. Bayat-veri koruması: üç koşul birden
    m = re.search(r'private var ustalikVar\s*:\s*Bool\s*\{([^}]*)\}', kod)
    if not m:
        ihlal.append('`ustalikVar` YOK — ustalık ekseni sökülmüş.')
    else:
        g = m.group(1)
        eksik = []
        if 'setTam' not in g:
            eksik.append('bayrak (`setTam`)')
        if not re.search(r'!\s*wornRaw\.isEmpty', g):
            eksik.append('kuşanılı hat dolu mu (`!wornRaw.isEmpty`)')
        if not re.search(r'setHat\s*==\s*wornRaw', g):
            eksik.append('HAT EŞLEŞMESİ (`setHat == wornRaw`)')
        if eksik:
            ihlal.append(
                '`ustalikVar` eksik koşul: ' + ', '.join(eksik) + '.\n'
                '       Hat kontrolü düşerse BAYAT bayrak sessizce yükseltir:\n'
                '       oyuncu doktrin değiştirir, eski hattın 5/5\'i yeni\n'
                '       hatta ustalık gibi görünür.'
            )

    # ── 3+4. Çarpan: tabanı TAM 1.0, tavanı ≤1.30
    m2 = re.search(r'private var ustalikCarpani\s*:\s*CGFloat\s*\{([^}]*)\}', kod)
    if not m2:
        ihlal.append('`ustalikCarpani` YOK.')
    else:
        sayilar = re.findall(r'(\d+(?:\.\d+)?)', m2.group(1))
        if len(sayilar) != 2:
            ihlal.append(
                f'`ustalikCarpani` iki değerli bir ternary değil (bulunan sayı: '
                f'{sayilar}). Basamak sayısı sessizce değişmiş olabilir.'
            )
        else:
            yuksek, taban = float(sayilar[0]), float(sayilar[1])
            if taban != 1.0:
                ihlal.append(
                    f'5/5 OLMAYAN için çarpan {taban} — TAM 1.0 olmalı.\n'
                    '       Oyuncuların ~%86\'sının dünyası ÖLÇÜLMEDEN değişir.\n'
                    '       Alt basamak fakirleşmez, ama izinsiz de zenginleşmez.'
                )
            if not (1.0 < yuksek <= 1.30):
                ihlal.append(
                    f'Ustalık çarpanı {yuksek} — (1.0, 1.30] aralığı dışında.\n'
                    '       Üstü "atmosfer" değil "efekt"tir: vinyet de aynı\n'
                    '       çarpanla büyüdüğü için metin kontrastı bozulur.'
                )

    # ── İKİZ EKRAN: nameplate ile aynı üçlü desen okunuyor mu
    if IKIZ.exists():
        ikiz = yorumsuz(IKIZ.read_text(encoding='utf-8'))
        if 'setCompleteForKey' in ikiz and 'setCompleteForKey' not in kod:
            ihlal.append(
                'İKİZ AYRIŞMASI: `IdentityTitleNameplate` hat anahtarını '
                '(`setCompleteForKey`) okuyor, atmosfer okumuyor.\n'
                '       Aynı gerçeği iki yüzey farklı okursa 5/5 oyuncu\n'
                '       ustalığını bir ekranda görür, öbüründe göremez.'
            )

    if ihlal:
        print('🔴 USTALIK EKSENİ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ USTALIK EKSENİ TEMİZ '
          '(tek okuma noktası · hat eşleşmesi · taban 1.0 · çarpan aralıkta)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
