#!/usr/bin/env python3
"""
İMZA KADEMESİ NÖBETİ — dokunuş hak edilerek gelir (2026-08-24)

═══ NEYİ KORUR ═══════════════════════════════════════════════════════════════
`IdentitySet.playSignatureHaptic()` doktrinin DOKUNUŞ parmak izidir. Tek
kaynağa taşındıktan sonra "her sese eşlik etsin" demek kolaydır — ve yanlıştır.

Ölçüm (2026-08-24): doktrin SESİ **29 dosyada** çalınıyor, imza dokunuşu
3'ünde. Ham fark 26. Ama 26 bir EKSİK DEĞİL, bir ham sayıdır
([[feedback-ham-sayi-yaniltir]]): imza bir TÖREN dilidir, her ses onu hak
etmez. 26 yere koymak haptik enflasyonudur — ve enflasyon, imzayı anlamsız
kılar.

Hak eden anlar bir KADEME oluşturur ve bu kademe korunur:

    TANIŞMA  (`IdentityRevealHost`)      → yalnız SES
                                            "kimlik önce KULAKLA tanışır"
    KUŞANMA  (`DoctrineInvestitureHost`) → ses + İMZA · kimlik artık senin
    5/5 SET  (`SetCompletionHost`)       → ses + İMZA · hak edildi
    ZİRVE    (`PnLCelebrationOverlay`)   → ses + İMZA · yalnız `.massive` kâr

Kademenin iki yönü de kusurdur:
  · İmza EKSİK kalırsa → göz/kulak kimliği taşır, parmak taşımaz (ayrışma).
  · İmza YAYILIRSA     → tanışma ile kuşanma aynı hissi verir, kuşanmanın
                          farkı silinir (merdiven düzleşir).

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. Üç tören yüzeyi imzayı ÇAĞIRMALI (Investiture · SetCompletion · Zirve).
2. `IdentityRevealHost` imzayı ÇAĞIRMAMALI — ve gerekçe MÜHRÜNÜ taşımalı.
   Mühür silinirse bir sonraki temizlik turu "eksik" sanıp ekler.
3. Kaynak TEK olmalı: `playSignatureHaptic` gövdesi yalnız BİR yerde
   tanımlanmalı. İkinci bir kopya doğarsa desenler sessizce ayrışır —
   bu deponun ölçülmüş kusuru (`kodu_ayikla` 51 ayrı tanım).

⚠ KAPSAM DÜRÜSTLÜĞÜ: bu nöbet imzanın BAŞKA bir yüzeye eklenmesini yasaklamaz;
yalnız bilinen dört yüzeyin durumunu ve tanımın tekliğini çiviler. Yeni bir
tören imzayı hak ediyorsa kapsam GENİŞLETİLİR — ama o bir karardır, yan etki
değil.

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

# (dosya, imza çağırmalı mı, insan adı)
KADEME = [
    ('Components/Identity/DoctrineInvestitureHost.swift', True,  'kuşanma töreni'),
    ('Components/Identity/SetCompletionHost.swift',       True,  '5/5 set tamamlama'),
    ('Components/Animations/PnLCelebrationOverlay.swift', True,  'zirve kâr (.massive)'),
    ('Components/Identity/IdentityRevealHost.swift',      False, 'tanışma — yalnız ses'),
]

# Mühür: eleme kararının gerekçesi. Yorumda aranır (kod değil) — bilerek.
MUHUR = r'BİLEREK KONMADI|KADEME|merdiveni DÜZLER'


def main() -> int:
    ihlal: list = []

    for rel, cagirmali, ad in KADEME:
        p = SRC / rel
        if not p.exists():
            ihlal.append(f'{rel} YOK — kademe yüzeyi taşınmış/silinmiş ({ad}).')
            continue
        ham = p.read_text(encoding='utf-8')
        kod = yorumsuz(ham)
        cagri = len(re.findall(r'\.playSignatureHaptic\(\)', kod))

        if cagirmali and cagri == 0:
            ihlal.append(
                f'{p.name} ({ad}) imzayı ÇAĞIRMIYOR.\n'
                '       Ses kimlikli, dokunuş jenerik kalır: göz ve kulak\n'
                '       kimliği taşır, parmak taşımaz — ayrışma geri gelir.'
            )
        if not cagirmali:
            if cagri > 0:
                ihlal.append(
                    f'{p.name} ({ad}) imzayı ÇAĞIRIYOR — kademe DÜZLENDİ.\n'
                    '       Henüz kuşanılmamış bir hattın parmak izi basılır ve\n'
                    '       KUŞANMA anının farkı silinir. Kanonun kardeşi:\n'
                    '       "kuşanmamışa kazanılmamış bir hattın davulu çalınmaz".'
                )
            # Mühür HAM metinde aranır — gerekçe bir yorumdur.
            if not re.search(MUHUR, ham):
                ihlal.append(
                    f'{p.name} eleme MÜHRÜNÜ taşımıyor.\n'
                    '       Gerekçesiz bir yokluk, bir sonraki temizlik turunda\n'
                    '       "eksik" sanılır ve eklenir. Karar yazılı durmalı.'
                )

    # ── Tanım TEK mi
    tanimlar = []
    for p in SRC.rglob('*.swift'):
        try:
            k = yorumsuz(p.read_text(encoding='utf-8'))
        except (OSError, UnicodeDecodeError):
            continue
        if re.search(r'func playSignatureHaptic\(\)', k):
            tanimlar.append(p.relative_to(KOK))
    if len(tanimlar) != 1:
        ihlal.append(
            f'`playSignatureHaptic` tanımı {len(tanimlar)} yerde '
            f'({", ".join(str(t) for t in tanimlar) or "hiç"}).\n'
            '       TEK kaynak olmalı — ikinci kopya doğarsa desenler sessizce\n'
            '       ayrışır (bu deponun ölçülmüş kusuru: `kodu_ayikla` 51 tanım).'
        )

    # ── VAKUM KORUMASI: hiç dosya taranmadıysa nöbet KOŞMAMIŞ demektir.
    if not list(SRC.rglob('*.swift'))[:1]:
        print(f'🔴 VAKUM: {SRC} altında .swift bulunamadı — nöbet KOŞMADI.')
        return 1

    if ihlal:
        print('🔴 İMZA KADEMESİ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ İMZA KADEMESİ TEMİZ '
          '(3 tören çağırıyor · tanışma mühürlü ve sessiz · tanım tek)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
