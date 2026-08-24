#!/usr/bin/env python3
"""
ÖLÜ BİLEŞEN MUAFİYETİ NÖBETİ — mühür bir delik olamaz (2026-08-25)

═══ NEYİ KORUR ═══════════════════════════════════════════════════════════════
`dokunus_hissi_guard` cırcırı 167'de takılmıştı. Bölge ölçümü
`Components/Common`u en yüksek kaldıraçlı yer gösterdi (23 hissiz tetik) —
ama kaldıraç sorgusu tersini söyledi:

    18 bileşenin DOKUZU ÇAĞRISIZ · o dokuz 13 HİSSİZ TETİK taşıyor

⇒ Cırcırın bir kısmı borç değil, ULAŞILAMAYAN KODDU
  ([[feedback-ham-sayi-yaniltir]]: N'i önce SINIFLANDIR).

Onlara his eklemek cırcırı düşürür ama oyuncuya hiçbir şey vermez — ölçümü
memnun eden, gerçeği değiştirmeyen bir iş olurdu. Silmek de yasak
([[feedback-transform-dont-delete]]). Çözüm: tarihli MÜHÜR + `his:[YOK]`.

🔴 AMA MUAFİYET BİR DELİK AÇAR: bir ekran o tipi mount ettiği ANDA dokunuş
yaşanmaya başlar ve `his:[YOK]` mührü SESSİZCE YALAN olur. Cırcır düşük
kalır, oyuncu sessiz bir butona basar, kimse fark etmez.

Bu nöbet tam o anı yakalar: **mühürlü tip çağrılır hâle gelirse KIRMIZI.**

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. Mühürlü ("ÇAĞRISIZ" mührü taşıyan) her tipin DIŞ ÇAĞRISI 0 olmalı.
   Çağrı doğarsa: ya mühür kaldırılır ve his eklenir, ya karar gerekçesiyle
   yenilenir. İkisi de bir KARARDIR — sessiz geçiş değil.
2. Mühürlü dosyadaki her tetik `his:[YOK]` taşımalı (mühür ile muafiyet
   birlikte yaşar; biri varsa öbürü de olmalı).

⚠ `#Preview` bir KULLANIM DEĞİLDİR — yalnız Xcode kanvası çizer. Bu ayrım
`SignInWithButton` mührünün kayıtlı dersi: düz "çağrı sayısı" ölçümü onu 1
sayıp tipi CANLI göstermişti; ölü ile canlı aynı şekle sahipti.

⚠ Nöbet yalnız KODU okur — mühür ve muafiyet YORUMDA yaşadığı için onlar
HAM metinde aranır. (`yorumsuz` bir araçtır; nereye uygulanacağı ölçülür —
bu ayrım aynı gün `dokunus_hissi_guard`ta öğrenildi.)

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

SRC = KOK / 'CryptoHighway'
MUHUR = re.compile(r'MÜHÜR \(\d{4}-\d{2}-\d{2}\) — ÇAĞRISIZ')
TETIK = re.compile(r'\bButton\s*\{|\.onTapGesture')
MUAF = re.compile(r'his:\[YOK\]')
# 🔴 HİSLİ TETİK DE GEÇERLİDİR — ve bu bir M0 yanlış pozitifinden öğrenildi.
# Nöbetin ilk yazımı mühürlü dosyadaki HER tetikten muafiyet istiyordu ve
# `SignInWithButton`ı suçladı: o tetik ZATEN `hapticFeedback()` taşıyor,
# yani cırcır onu hiç borç saymıyordu. Muafiyet eklemek gereksiz bir yorum
# ve YANLIŞ bir bilgi olurdu. Doğru kural: mühürlü dosyada tetik ya HİSLİ
# ya MUAF olmalı — ikisi de cırcırı şişirmez.
HAPTIK = re.compile(r'hapticFeedback\(|SFXManager\.shared\.haptic\(|sensoryFeedback|'
                    r'HapticManager\.fire\(|playEnhanced\(|SFXManager\.shared\.play\(|'
                    r'UIImpactFeedbackGenerator')
# `#Preview` gövdesi bir kullanım değildir — çağrı sayımından düşülür.
ONIZLEME = re.compile(r'#Preview\b[^{]*\{.*?\n\}', re.S)


def main() -> int:
    dosyalar = list(SRC.rglob('*.swift'))
    if len(dosyalar) < 50:
        print(f'🔴 VAKUM: {len(dosyalar)} Swift dosyası (≥50 beklenir) — nöbet KOŞMADI.')
        return 1

    # Mühürlü tipleri topla
    muhurlu: dict = {}
    for p in dosyalar:
        try:
            ham = p.read_text(encoding='utf-8', errors='ignore')
        except OSError:
            continue
        if MUHUR.search(ham):
            muhurlu[p.stem] = (p, ham)

    if not muhurlu:
        print('✅ ÖLÜ BİLEŞEN MUAFİYETİ TEMİZ (mühürlü tip yok)')
        return 0

    ihlal: list = []

    # 1 · dış çağrı 0 mı
    for ad, (yol, _) in muhurlu.items():
        cagri = []
        for q in dosyalar:
            if q == yol:
                continue
            try:
                kod = yorumsuz(q.read_text(encoding='utf-8', errors='ignore'))
            except OSError:
                continue
            kod = ONIZLEME.sub('', kod)
            if re.search(rf'\b{re.escape(ad)}\s*\(', kod):
                cagri.append(q.name)
        if cagri:
            ihlal.append(
                f'`{ad}` MÜHÜRLÜ ("ÇAĞRISIZ") ama ARTIK ÇAĞRILIYOR: '
                f'{", ".join(cagri[:4])}\n'
                '       Mühür sessizce YALAN oldu: dokunuş artık YAŞANIYOR ve\n'
                '       `his:[YOK]` muafiyeti oyuncuya sessiz bir buton veriyor.\n'
                '       ⇒ Ya mühür kaldırılıp HİS eklenir, ya karar gerekçesiyle\n'
                '         yenilenir. İkisi de bir KARARDIR — sessiz geçiş değil.'
            )

    # 2 · mühürlü dosyadaki her tetik muaf mı
    for ad, (yol, ham) in muhurlu.items():
        hs = ham.split('\n')
        kods = yorumsuz(ham).split('\n')
        for i, l in enumerate(kods):
            if not TETIK.search(l):
                continue
            if HAPTIK.search('\n'.join(kods[i:i + 20])):
                continue  # hisli tetik zaten cırcırı şişirmez
            if not MUAF.search('\n'.join(hs[max(0, i - 3):i + 1])):
                ihlal.append(
                    f'`{ad}`:{i+1} mühürlü dosyada HİSSİZ ve MUAFİYETSİZ tetik.\n'
                    '       Mühür ile `his:[YOK]` birlikte yaşar; biri varsa\n'
                    '       öbürü de olmalı — yoksa cırcır bu tetiği borç sayar\n'
                    '       ve ölü kod sonsuza kadar tabanı şişirir.'
                )

    if ihlal:
        print('🔴 ÖLÜ BİLEŞEN MUAFİYETİ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ ÖLÜ BİLEŞEN MUAFİYETİ TEMİZ ({len(muhurlu)} mühürlü tip · '
          'dış çağrı 0 · tetikler muaf)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
