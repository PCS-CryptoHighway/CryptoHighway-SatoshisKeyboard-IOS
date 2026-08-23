#!/usr/bin/env python3
"""
COMPLIANCE ÇEKİRDEK METİNLERİ — GEREK-0285 (2026-08-24)

═══ KURAL ═══════════════════════════════════════════════════════════════════
    "`start_description` compliance satırı korunmalı (TR karşılığıyla birlikte)."

Ölçüldü ve kapsam genişletildi: bu tek anahtar değil, **iki İDDİA**. Oyunun
tüm SIMULATED çerçevesi — App Store başvurusu, disclaimer, Terms, review
notları — bu iki cümleye dayanıyor:

    1. GERÇEK PARA YOK        "Burada gerçek para yok."
    2. P1X SATILMAZ           "P1X asla satılmaz — oyunda kazanılır."

═══ NİYE KAPI GEREK ═════════════════════════════════════════════════════════
Bunlar cila değil, **başvurunun dayanağı**. İkincisi doğrudan Apple
3.1.5(a) kapsamındadır: P1X satılabilir görünürse oyun-içi para birimi
gerçek-para kazancı gibi okunur ve çerçevenin tamamı çöker.

Ve bir metin sessizce ölür: anahtar silinir, TR karşılığı düşer, ya da
"asla satılmaz" ifadesi bir düzenlemede yumuşatılır. Hiçbir test kırılmaz,
hiçbir ekran boş kalmaz — yalnız iddia zayıflar. `strings_doctor` bunu
göremez: o mükerrer/çelişen ANAHTAR denetler, bir cümlenin NE SÖYLEDİĞİNİ
değil.

⚠ Nöbet metnin BİREBİR kopyasını dayatmaz — dayatsaydı her üslup düzeltmesi
kırmızı yanar ve "gürültü" diye kapatılırdı. Dayattığı şey ÖZ: cümle hâlâ
"satılmaz" ve "kazanılır" diyor mu, iki dilde birden.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EN = KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings'
TR = KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'

# Anahtar → (EN'de bulunması gereken öz parçaları, TR'de bulunması gerekenler)
# ⚠ Parçalar KÜÇÜK HARFE çevrilerek aranır; üslup serbest, ÖZ bağlayıcı.
CEKIRDEK: dict[str, tuple[tuple[str, ...], tuple[str, ...]]] = {
    'start_description': (
        ('real money', 'never sold', 'earned in play'),
        ('gerçek para', 'satılmaz', 'kazanılır'),
    ),
    'currency.rule.wallet': (
        ('never sold', 'earned in play'),
        ('satılmaz', 'kazanılır'),
    ),
    'currency.p1x.desc': (
        ('never sold', 'earned in play'),
        ('satılmaz', 'kazanılır'),
    ),
}


def oku(p: Path) -> dict[str, str]:
    s = io.open(p, encoding='utf-8').read()
    return {m.group(1): m.group(2) for m in re.finditer(r'"([^"]+)"\s*=\s*"([^"]*)";', s)}


def main() -> int:
    for p in (EN, TR):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    en, tr = oku(EN), oku(TR)

    # 🔴 VAKUM: dosya biçimi değişmişse iddia boşluğa bakar.
    if len(en) < 300 or len(tr) < 300:
        print(f'🔴 ÖLÇÜLEMEDİ: EN {len(en)} · TR {len(tr)} anahtar — biçim değişmiş olabilir')
        return 1

    ihlal: list[str] = []
    for anahtar, (en_oz, tr_oz) in CEKIRDEK.items():
        for etiket, tablo, oz in (('EN', en, en_oz), ('TR', tr, tr_oz)):
            deger = tablo.get(anahtar)
            if deger is None:
                ihlal.append(f'{etiket} `{anahtar}` ANAHTARI YOK — compliance satırı silinmiş')
                continue
            if not deger.strip():
                ihlal.append(f'{etiket} `{anahtar}` BOŞ')
                continue
            d = deger.lower()
            eksik = [x for x in oz if x not in d]
            if eksik:
                ihlal.append(
                    f'{etiket} `{anahtar}` iddiayı KAYBETTİ — eksik: {", ".join(eksik)}\n'
                    f'       şu an: "{deger[:72]}"'
                )

    if ihlal:
        print('🔴 COMPLIANCE ÇEKİRDEĞİ ZAYIFLADI — bu metinler başvurunun DAYANAĞI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        print('   ⚠ "P1X asla satılmaz" doğrudan Apple 3.1.5(a) kapsamındadır;')
        print('     zayıflatılırsa oyunun tüm SIMULATED çerçevesi dayanaksız kalır.')
        print('   ⚠ Üslup serbesttir, ÖZ değil. Metni değiştirdiysen özü koru;')
        print('     iddia gerçekten değişiyorsa bu bir READER kararıdır, düzenleme değil.')
        return 1

    print(f'✅ COMPLIANCE ÇEKİRDEĞİ TEMİZ ({len(CEKIRDEK)} anahtar × 2 dil · '
          f'EN {len(en)} · TR {len(tr)} anahtar tarandı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
