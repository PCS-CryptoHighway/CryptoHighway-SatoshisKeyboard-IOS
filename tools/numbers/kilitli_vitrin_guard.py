#!/usr/bin/env python3
"""
KİLİTLİ VİTRİN NÖBETİ — İ3 (2026-08-24)

═══ KAPATILAN BOŞLUK ═════════════════════════════════════════════════════════
Ölçüldü: `Inventory.swift` `userItems.filter { quantity > 0 }` — envanter
YALNIZ sahip olunanı gösteriyordu. Sahip olunmayanın vitrini `codexSection`
(3 doktrin seti, 15 kalem) ile SINIRLIYDI; kataloğun geri kalan ~24 kalemi
(MASTER'lar dahil) hiçbir yerde adı geçmiyordu. Prod ölçümü (2026-08-11,
salt-okur): medyan oyuncu kataloğun **%24'ünü** görüyordu (10/41).

`remainingCatalogSection` bu boşluğu CODEX'in AYNI dilinde kapatır: yeni
görsel icat edilmedi, `LockedRelicTile` `codexRow`daki UNFORGED kartının
parametrik kopyasıdır.

═══ NİYE BU NÖBET VAR — kırılgan olan tam da bu yüzeyde ══════════════════════
`lfa.drop.ts` kod-kanıtlı: TIER önce roll edilir, SONRA o seviyede "ALL game
items"tan (consumable hariç) RASTGELE bir item seçilir. Yani HER item HERHANGİ
bir tier'de gelebilir — "bu item Ancient'ten düşer" cümlesi bu yüzden HER
ZAMAN yanlış olurdu. Kilitli kart yalnız KANAL söyleyebilir (LFA drop /
Terminal pazarı), TIER söyleyemez.

Bu, tam olarak "iyi niyetle eklenen bir detay" sınıfında kırılır: biri
kartın altına "Ancient tier'den gelir" gibi spesifik bir ipucu eklemek
isteyebilir — DAHA BİLGİLENDİRİCİ görünür ve YANLIŞTIR. Nöbet bu sınıfı
çivilemek için var; sessizce eklenirse hiçbir test kırılmaz, hiçbir ekran
hata vermez, oyuncu yalnız yanlış bir vaat okur.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `LockedRelicTile` TIER kelimesi/parametresi TAŞIMAZ.
  2. `remainingCatalogSection` doktrin kodlarını (`codexRow`ın zaten
     gösterdiği 15 kalem) TEKRAR ETMEZ — çifte-vitrin çifte-yalan üretir.
  3. Sahiplik filtresi hâlâ `quantity > 0` — kilitli hesap SESSİZCE
     sahip-olunanı da göstermeye başlarsa "kilitli" iddiası yalan olur.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TILE = KOK / 'CryptoHighway/Components/Inventory/LockedRelicTile.swift'
INV = KOK / 'CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift'

YASAKLI_TIER_SOZU = re.compile(
    r'\b(Ancient|Primal|Paragon|Standard)\s*(tier|\'ten|\'den|drops?|düşer)\b',
    re.I,
)


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    for p in (TILE, INV):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    tile_ham = io.open(TILE, encoding='utf-8').read()
    inv_ham = io.open(INV, encoding='utf-8').read()
    tile = yorum_maskele(tile_ham)
    inv = yorum_maskele(inv_ham)

    # 🔴 VAKUM
    if 'LockedRelicTile' not in tile or 'lockedCatalogItems' not in inv:
        print('🔴 ÖLÇÜLEMEDİ: maskeleme sonrası gövde boş/şüpheli — desen değişmiş')
        return 1

    ihlal: list[str] = []

    # ── 1. Tier iddiası kod içinde (kullanıcıya gösterilen dizelerde) yok
    for p, ham in ((TILE, tile_ham), (INV, inv_ham)):
        # Yalnız string literalleri tara — yorumdaki bir tartışma (bu dosyanın
        # kendisi dahil) yanlış pozitif üretmesin.
        for m in re.finditer(r'"([^"\n]{0,120})"', yorum_maskele(ham)):
            if YASAKLI_TIER_SOZU.search(m.group(1)):
                ihlal.append(
                    f'{p.name}: dize TIER İDDİASI TAŞIYOR → "{m.group(1)[:80]}"\n'
                    '       `lfa.drop.ts`: her item HERHANGİ bir tier\'de gelebilir\n'
                    '       (tier önce roll edilir, item SONRA rastgele seçilir).\n'
                    '       Spesifik tier vaadi HER ZAMAN yanlıştır.'
                )

    # ── 2. Doktrin kodları TEKRAR EDİLMİYOR (çifte-vitrin çifte-yalan)
    if 'doktrinCodes.contains' not in inv:
        ihlal.append(
            '`remainingCatalogSection` doktrin kodlarını FİLTRELEMİYOR.\n'
            '       CODEX zaten 15 kalemi gösteriyor; ikinci kez göstermek\n'
            '       aynı kilidi iki farklı yerde iki farklı "kaç kaldı" sayısıyla\n'
            '       anlatır — ikisi zamanla AYRIŞIR ([[feedback-ikiz-ekran]]).'
        )

    # ── 3. Sahiplik filtresi hâlâ quantity > 0 — SPESİFİK gövdede.
    # 🔴 İlk yazım dosya GENELİNDE `quantity > 0` arıyordu ve mutasyon
    # KAÇTI: `lockedCatalogItems` içindeki filtre sökülse bile dosyanın
    # BAŞKA yerinde (örn. `filteredItems`) aynı dize hâlâ vardı, nöbet
    # yanlışlıkla "temiz" dedi. Artık yalnız `lockedCatalogItems`ın
    # KENDİ gövdesi denetlenir.
    i = inv.find('private var lockedCatalogItems')
    j = inv.find('\n    }', i) if i >= 0 else -1
    govde = inv[i:j] if i >= 0 and j > i else ''
    if 'quantity > 0' not in govde:
        ihlal.append(
            '`lockedCatalogItems` GÖVDESİNDE `quantity > 0` YOK.\n'
            '       Sahiplik filtresi kaldırılırsa "kilitli" iddiası sahip\n'
            '       olunan item\'ları da kapsar — oyuncu zaten sahip olduğu\n'
            '       şeye "kazan" der.'
        )

    if ihlal:
        print('🔴 KİLİTLİ VİTRİN KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ KİLİTLİ VİTRİN TEMİZ (tier iddiası yok · çifte-vitrin yok · sahiplik filtresi sağlam)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
