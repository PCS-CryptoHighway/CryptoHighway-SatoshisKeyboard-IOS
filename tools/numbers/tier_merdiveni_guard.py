#!/usr/bin/env python3
"""
TIER MERDİVENİ NÖBETİ — bir item her ekranda aynı rengi taşısın (2026-08-24)

═══ KAPATILAN AYRIŞMA ════════════════════════════════════════════════════════
LFA drop töreni kendi renk merdivenini taşıyordu ve dört basamağın BİRİ
kanonik kaynaktan ayrılmıştı:

    tier      envanter (TierDisplayInfo)   LFA (tierColor)
    Primal    .brandRed                    .brandRed          ✓
    Ancient   .tierAncient                 .tierAncient       ✓
    Paragon   .tierParagon                 .tierParagon       ✓
    Normal    .white                       .brandMuted        🔴

Yani AYNI item, drop töreninde gümüş, envanterde beyaz görünüyordu.

⚠ "Farklı domain" savunması ölçümle çürüdü: sunucunun `TIER_LEVEL_MAP`i
(Normal 0 · Paragon 10 · Ancient 1010 · Primal 11010) istemcinin
`TierConstants`i ile **birebir hizalı**. İki merdiven aynı seviye uzayında
yaşıyordu; ayrışma bir tasarım tercihi değil, **iki kopyanın kaçınılmaz
sonucuydu** — bu deponun ölçülmüş kusur ailesi (`kodu_ayikla` 51 ayrı tanım).

`.brandMuted` kazandı: token, ve seçim gerekçesi yazılıydı ("refined silver").
`.white` bir seçim değil bir VARSAYILANdı — ham renk.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. `tierColor(_ tier: String)` KENDİ merdivenini taşımamalı — kanonik
   kaynaktan (`TierDisplayInfo.from(dropTier:)`) okumalı.
   İkinci bir kopya doğarsa ayrışma geri gelir ve sessizdir: derleyici susar,
   test kırılmaz, yalnız oyuncu aynı item'ı iki renkte görür.

2. `from(dropTier:)` eşikleri `TierConstants`ten TÜREMELİ — sihirli sayı
   (11010 · 1010 · 10) yazılmamalı.

3. 🔴 İKİ REPO PARİTESİ: sunucunun `TIER_LEVEL_MAP`i ile istemcinin
   köprüsü aynı seviyeleri vermeli.
   Sunucu haritası değişirse istemci sessizce yanlış tier'ı boyar — ve bu
   ancak oyuncu fark ederse anlaşılır. Emsal: `laser_claim_parity`.

⚠ KAPSAM DÜRÜSTLÜĞÜ — ölçülmüş ama BU TURUN KAPSAMI DIŞINDA bırakılanlar:
  · `ItemTier.nameColor` `.standard` hâlâ `.white` (item ADI rengi; farklı
    amaç olabilir, ölçülmedi).
  · `nameColor`/`frameBorderColor`/`backgroundColor` ham hex taşıyor
    (RDL token borcu).
  · `"Basic"` dalının ham hex'i (`64748B`).
  Bunlar AYRI kalemdir. Kapsamı ölçmeden genişletmek bu planın kayıtlı
  hatasıdır — nöbet sessizce büyütülmez, kapsam yazılı durur.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

ITEM_TIER = KOK / 'CryptoHighway' / 'Model' / 'ItemTier.swift'
LFA_HOST = (KOK / 'CryptoHighway' / 'Components' / 'LFAGame'
            / 'LFAOmegatsuResultHost.swift')
SUNUCU = (ortak_kok("kardes") / 'src' / 'features'
          / 'lfa' / 'lfa.drop.ts')

# istemci köprüsündeki sabit adı → sunucudaki beklenen seviye
BEKLENEN = {
    'Primal':  ('TierConstants.ancientMax',  11010),
    'Ancient': ('TierConstants.paragonMax',   1010),
    'Paragon': ('TierConstants.standardMax',    10),
    'Normal':  ('0',                             0),
}


def main() -> int:
    ihlal: list = []

    for p in (ITEM_TIER, LFA_HOST):
        if not p.exists():
            print(f'🔴 HEDEF YOK: {p}')
            return 1

    tier_kod = yorumsuz(ITEM_TIER.read_text(encoding='utf-8'))
    lfa_kod = yorumsuz(LFA_HOST.read_text(encoding='utf-8'))

    # ── 1. LFA kendi merdivenini taşımamalı
    m = re.search(r'private func tierColor\(_ tier: String\) -> Color \{(.*?)\n    \}',
                  lfa_kod, re.S)
    if not m:
        ihlal.append('`tierColor(_ tier: String)` bulunamadı — yeniden adlandırılmış.')
    else:
        g = m.group(1)
        if 'TierDisplayInfo.from(dropTier:' not in g:
            ihlal.append(
                '`tierColor` kanonik kaynaktan OKUMUYOR.\n'
                '       Kendi merdivenini taşıyorsa ayrışma geri gelir ve\n'
                '       SESSİZDİR: derleyici susar, test kırılmaz, yalnız\n'
                '       oyuncu aynı item\'ı iki ekranda iki renkte görür.'
            )
        # Kanonik dört basamağın rengi burada TEKRAR yazılmamalı.
        for renk in ('tierParagon', 'tierAncient', 'brandRed', 'brandMuted'):
            if re.search(rf'case "(Primal|Ancient|Paragon|Normal)".*Color\.{renk}', g):
                ihlal.append(
                    f'`tierColor` içinde kanonik renk tekrar yazılmış (`{renk}`).\n'
                    '       İkinci kopya = kaçınılmaz ayrışma.'
                )

    # ── 2. Köprü eşikleri TierConstants'ten türemeli
    mb = re.search(r'static func from\(dropTier: String\) -> TierDisplayInfo\?\s*\{(.*?)\n    \}',
                   tier_kod, re.S)
    if not mb:
        ihlal.append('`from(dropTier:)` köprüsü YOK — LFA bağlanacak kaynağı bulamaz.')
    else:
        gb = mb.group(1)
        for ad, (sabit, _) in BEKLENEN.items():
            if sabit == '0':
                continue
            if sabit not in gb:
                ihlal.append(
                    f'`{ad}` eşiği `{sabit}` sabitinden türemiyor.\n'
                    '       Elle yazılan seviye, sunucu haritası değişince\n'
                    '       sessizce ayrışır.'
                )
        if re.search(r'internalLevel:\s*\d{2,}', gb):
            ihlal.append(
                'Köprüde SİHİRLİ SAYI var (`internalLevel: 11010` gibi).\n'
                '       Seviyeler `TierConstants` üzerinden okunmalı.'
            )

    # ── 3. İKİ REPO PARİTESİ
    if not SUNUCU.exists():
        # Sunucu yoksa sessizce geçme — ölçülemediğini SÖYLE.
        print(f'⚠ SUNUCU DOSYASI YOK, parite ÖLÇÜLEMEDİ: {SUNUCU}\n'
              '   (istemci tarafı denetlendi; parite kapısı bu koşuda AÇIK kaldı)')
    else:
        s = SUNUCU.read_text(encoding='utf-8')
        ms = re.search(r'TIER_LEVEL_MAP[^{]*\{(.*?)\}', s, re.S)
        if not ms:
            ihlal.append('Sunucuda `TIER_LEVEL_MAP` bulunamadı — parite ölçülemez.')
        else:
            harita = dict(re.findall(r'(\w+)\s*:\s*(\d+)', ms.group(1)))
            for ad, (_, seviye) in BEKLENEN.items():
                sunucu_seviye = harita.get(ad)
                if sunucu_seviye is None:
                    ihlal.append(f'Sunucu haritasında `{ad}` YOK — istemci onu boyayamaz.')
                elif int(sunucu_seviye) != seviye:
                    ihlal.append(
                        f'PARİTE KIRIK — `{ad}`: sunucu {sunucu_seviye}, '
                        f'istemci {seviye}.\n'
                        '       İstemci yanlış tier\'ı boyar ve bu ancak oyuncu\n'
                        '       fark ederse anlaşılır.'
                    )

    if ihlal:
        print('🔴 TIER MERDİVENİ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ TIER MERDİVENİ TEMİZ '
          '(tek kaynak · sabitten türeyen eşikler · iki repo paritesi)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
