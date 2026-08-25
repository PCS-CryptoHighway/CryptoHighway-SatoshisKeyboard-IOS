#!/usr/bin/env python3
"""
E-POSTA DOĞRULAMA KİLİDİ — GEREK-1283'ün kapısı (2026-08-25)

═══ ÇİVİLENEN KURAL ═════════════════════════════════════════════════════════
Anayasa **GEREK-1283** (sınıf: güvenlik):
    *"`requiresEmailVerification` bayrağı ASLA kapatılamaz."*

Kapı denetiminde bu kural **KRİTİK ve KAPISIZ** işaretliydi ve ölçüm doğruladı:
`requiresEmailVerification` kelimesini arayan tek bir nöbet yoktu.

🔴 VE KODUN KENDİSİ KURALLA ÇELİŞİYORDU. Bildirimin yorumu şuydu:

    /// Eğer "doğrulama istemiyorum" dersen bunu false yapabilirsin.   ← DAVET
    /// ASLA false yapılmaz (MİSAFİR tasarımı §3.1)                    ← YASAK
    var requiresEmailVerification: Bool = true                         ← `var`

Aynı yorumda hem izin hem yasak; ve `var` olduğu için tek satırlık bir atama
kapıyı TÜM e-postalı kullanıcılar için kapatabilirdi. Ölçüldü: depoda bu
bayrağa atama yapan HİÇBİR yer yok (tek okuma `SessionManager:333`), yani
`var` olmasının gerekçesi de yoktu.

⇒ `let` yapıldı: kural artık DERLEYİCİ tarafından çivili. Bu nöbet o yapının
kendisini korur — yasağı yorumdan YAPIYA taşımak, bu deponun kayıtlı dersidir.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. Bildirim **`let … = true`** olmalı. `var`a dönerse KIRMIZI: `var`, bir
   sonraki turda sessiz bir atamaya kapı açar.
2. Bayrağa **hiçbir yerde atama yapılamaz** (`= false` ya da `= herhangi`).
3. **KAPI HÂLÂ OKUNUYOR OLMALI.** Bayrağın `true` kalması yetmez — onu
   okuyan `if` dalı silinirse bayrak doğru, kapı yok olur.
   🔴 Bu madde bilerek var: bir sabitin DOĞRU olması, ONA BAKILDIĞINI
   kanıtlamaz ([[feedback_var_olmak_anlamli_degil]] ailesi).

⚠ KAPSAM SINIRI: bu nöbet bayrağın DOĞRU KULLANILDIĞINI denetlemez — okuma
dalının içinde doğru şeyin yapıldığını değil, dalın VAR olduğunu ölçer.
Anonim (misafir) dalın kapıyı meşru olarak atlaması bu nöbetin dışındadır ve
kodda gerekçesiyle yazılıdır.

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
BAYRAK = 'requiresEmailVerification'

# `let requiresEmailVerification: Bool = true` — tip yazımı serbest, DEĞER değil.
BILDIRIM = re.compile(
    rf'\blet\s+{BAYRAK}\s*(?::\s*Bool\s*)?=\s*true\b'
)
VAR_BILDIRIM = re.compile(rf'\bvar\s+{BAYRAK}\b')
# Atama: bildirim DIŞINDA `... requiresEmailVerification = ...`
ATAMA = re.compile(rf'(?<!let )(?<!var ){BAYRAK}\s*=\s*(?!=)')
# Kapı okuması: `if ... requiresEmailVerification` ya da `guard ...`
OKUMA = re.compile(rf'\b(?:if|guard|while)\b[^\n]*\b{BAYRAK}\b')


def main() -> int:
    dosyalar = sorted(SRC.rglob('*.swift'))
    if len(dosyalar) < 400:
        print(f'🔴 VAKUM: {len(dosyalar)} Swift dosyası (≥400 beklenir) — nöbet KOŞMADI.')
        return 1

    bildirim: list[str] = []
    atama: list[str] = []
    okuma: list[str] = []
    var_hali: list[str] = []

    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding='utf-8', errors='ignore'))
        if BAYRAK not in kod:
            continue
        for i, l in enumerate(kod.split('\n')):
            yer = f'{p.relative_to(SRC)}:{i + 1}'
            if VAR_BILDIRIM.search(l):
                var_hali.append(yer)
            if BILDIRIM.search(l):
                bildirim.append(yer)
                continue          # bildirim satırı atama sayılmaz
            if ATAMA.search(l):
                atama.append(f'{yer}  {l.strip()[:80]}')
            if OKUMA.search(l):
                okuma.append(yer)

    ihlal: list[str] = []

    if var_hali:
        ihlal.append(
            f'`{BAYRAK}` **`var`** olarak bildirilmiş: {", ".join(var_hali)}\n'
            '       `var`, tek satırlık sessiz bir atamaya kapı açar. `let` olmalı —\n'
            '       kural yorumda değil YAPIDA durmalı (GEREK-1283).'
        )
    if not bildirim:
        ihlal.append(
            f'`let {BAYRAK} … = true` bildirimi BULUNAMADI.\n'
            '       Ya değer değiştirildi, ya bildirim söküldü. İkisi de e-posta\n'
            '       kapısını TÜM kullanıcılar için kapatır (ödül-sömürü kapısı).'
        )
    elif len(bildirim) > 1:
        ihlal.append(
            f'Bayrak {len(bildirim)} yerde bildirilmiş: {", ".join(bildirim)}\n'
            '       İki kaynak = iki gerçek; hangisinin okunduğu belirsizleşir.'
        )
    if atama:
        ihlal.append(
            f'Bayrağa ATAMA yapılıyor ({len(atama)}):\n       ' + '\n       '.join(atama) +
            '\n       GEREK-1283: bu bayrak ASLA kapatılamaz — atama yolu bile kalamaz.'
        )
    if not okuma:
        ihlal.append(
            'Bayrak hiçbir KOŞULDA okunmuyor — kapı sessizce ÖLMÜŞ.\n'
            '       Bayrağın `true` kalması yetmez: onu okuyan dal silinirse\n'
            '       değer doğru, kapı yoktur. Bir sabitin DOĞRU olması, ONA\n'
            '       BAKILDIĞINI kanıtlamaz.'
        )

    if ihlal:
        print(f'🔴 E-POSTA DOĞRULAMA KİLİDİ KIRIK: {len(ihlal)}')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ E-POSTA DOĞRULAMA KİLİDİ SAĞLAM (GEREK-1283) — '
          f'`let … = true` tek bildirim · atama 0 · kapı {len(okuma)} yerde okunuyor')
    return 0


if __name__ == '__main__':
    sys.exit(main())
