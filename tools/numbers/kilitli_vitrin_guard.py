#!/usr/bin/env python3
"""
KİLİTLİ VİTRİN NÖBETİ — İ3 (2026-08-24) · CODEX KAPISI + YALDIZ SAYACI (2026-09-04)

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

═══ 2026-09-04 GENİŞLETME — İÇ-A1 CODEX KAPISI + İÇ-A2 YALDIZ SAYACI ═════════
LENS 1 ölçümü: vitrin VARDI ama iki kapının ARKASINDAYDI. `codexSection` +
`remainingCatalogSection` yalnız `itemList`in `} else {` dalında duruyordu;
`body` sıfır item'da `inventoryEmptyState`e düşüyor (kapı 1), `itemList`
tier süzgeci boş dönünce yalnız "bu tier'de yok" kartını basıyordu (kapı 2).
Yani kataloğu EN ÇOK görmesi gereken oyuncu — sıfır item'lı olan — onu HİÇ
görmüyordu. Ve `codexRow` yalnız sahiplik sayısı basıyordu; yaldız
(`gildedAt` — kullanımla kazanılır, geri alınmaz, satılmaz) yalnız ikon
köşesindeki yıldızda görünüyordu, set düzeyinde sayılmıyordu.

Bu iki kapı da "kod var, oyuncu görmüyor" sınıfıdır: hiçbir derleme, hiçbir
test kırılmaz; bölüm yalnız yanlış dalın içine geri taşınır ve vitrin
sessizce kapanır. Nöbet DALI ölçer, dosyayı değil — dosya genelinde sembol
aramak kapıyı ölçmezdi (sembol `itemList`te zaten var).

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `LockedRelicTile` TIER kelimesi/parametresi TAŞIMAZ.
  2. `remainingCatalogSection` doktrin kodlarını (`codexRow`ın zaten
     gösterdiği 15 kalem) TEKRAR ETMEZ — çifte-vitrin çifte-yalan üretir.
  3. Sahiplik filtresi hâlâ `quantity > 0` — kilitli hesap SESSİZCE
     sahip-olunanı da göstermeye başlarsa "kilitli" iddiası yalan olur.
  4. `body`nin `else if userVM.userItems.isEmpty` dalı `inventoryEmptyState`
     + `codexSection` + `remainingCatalogSection` taşır (kapı 1 açık).
  5. `itemList` içinde `codexSection` + `remainingCatalogSection`,
     `if filteredItems.isEmpty { } else { }` zincirinin DIŞINDA (ya da boş
     dalın içinde) durur — süzgeç boş dönünce de görünür (kapı 2 açık).
  6. Coachmark turu boş envanterde BAŞLAMAZ (`if !userVM.userItems.isEmpty
     { coachmark.startIfNeeded(.inventory) }`) — anchor yokken tur boşluğa
     spot açar.
  7. `lockedCatalogItems` yalnız `status == "ACTIVE"` satırları alır —
     sunucu `listItem` status süzmez; pasif satır vitrine sızarsa oyuncu
     kazanılamaz bir "kilit" görür.
  8. `codexRow` yaldız sayacı: `setGilded` `$0.isGilded` ile sayılır,
     `star.fill` yalnız `if setGilded > 0` içinde basılır (ZeroLaw — "★ 0/5"
     yok); `/25` eşik literali YAZILMAZ (tek kopya `ItemStageView`).

MUTASYON KANITI (2026-09-04 — her biri kendi maddesini kızarttı, sonra geri
alındı):
  M1 boş daldan `remainingCatalogSection` sil         → madde 4 🔴
  M2 boş daldan `codexSection` sil                     → madde 4 🔴
  M3 `&& $0.isGilded` sil (sayaç sahipliği sayar)      → madde 8 🔴
  M4 `if setGilded > 0` → `if true` (literal 0 basar)  → madde 8 🔴
  M5 `$0.status == "ACTIVE"` → `true`                  → madde 7 🔴
  M6 kuyruktan `codexSection` sil (yalnız `else` dalı) → madde 5 🔴
  Vakum: `codexRow` / `itemList` / boş dal çapası yoksa ÖLÇÜLEMEDİ (yeşil
  değil).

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

# Madde 6 — coachmark turu yalnız DOLU envanterde (yorum maskelenmiş metinde).
COACHMARK_KAPISI = re.compile(
    r'if\s+!userVM\.userItems\.isEmpty\s*\{\s*coachmark\.startIfNeeded\(\.inventory\)'
)

# Madde 8 — `setGilded` yalnız yaldızlı kopyaları sayar.
SET_GILDED = re.compile(
    r'let\s+setGilded\s*=\s*ownedItems\.filter\s*\{[^}]*\$0\.isGilded[^}]*\}\s*\.count'
)


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def dilim(metin: str, bas: str, son: str) -> str | None:
    """`bas` çapasından bir sonraki `son` çapasına kadar; biri yoksa None."""
    i = metin.find(bas)
    if i < 0:
        return None
    j = metin.find(son, i + len(bas))
    if j < 0:
        return None
    return metin[i:j]


def kapanis(metin: str, acilis: int) -> int:
    """`acilis` konumundaki `{`nin eşleşen `}` konumu; eşleşmezse -1."""
    derinlik = 0
    for k in range(acilis, len(metin)):
        c = metin[k]
        if c == '{':
            derinlik += 1
        elif c == '}':
            derinlik -= 1
            if derinlik == 0:
                return k
    return -1


def dal_ve_kuyruk(govde: str, kosul: str) -> tuple[str, str] | None:
    """`if <kosul> {` dalının gövdesi + if/else zincirinden SONRAKİ kuyruk.

    Zincir `} else {` / `} else if … {` ile sürerse hepsi atlanır; kuyruk,
    zincirin son `}`ından gövdenin sonuna kadardır. Çapa yoksa None.
    """
    i = govde.find(kosul)
    if i < 0:
        return None
    ac = govde.find('{', i)
    if ac < 0:
        return None
    kap = kapanis(govde, ac)
    if kap < 0:
        return None
    dal = govde[ac:kap + 1]
    son = kap
    while True:
        k = son + 1
        while k < len(govde) and govde[k] in ' \t\r\n':
            k += 1
        if not govde.startswith('else', k):
            break
        ac2 = govde.find('{', k)
        if ac2 < 0:
            return None
        kap2 = kapanis(govde, ac2)
        if kap2 < 0:
            return None
        son = kap2
    return dal, govde[son + 1:]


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

    # ── 7. Yalnız ACTIVE katalog satırı (aynı gövde — sunucu süzmüyor).
    if 'status == "ACTIVE"' not in govde:
        ihlal.append(
            '`lockedCatalogItems` GÖVDESİNDE `status == "ACTIVE"` YOK.\n'
            '       Sunucu `listItem` status süzmez; pasif bir katalog satırı\n'
            '       vitrine sızarsa oyuncu KAZANILAMAZ bir "kilit" görür.'
        )

    # ── 4. KAPI 1 — body'nin boş dalı kataloğu taşıyor.
    # 🔴 Çapa dalın KENDİSİ: `else if userVM.userItems.isEmpty {` → `} else {`.
    # Dosya genelinde `codexSection` aramak kapıyı ölçmezdi — sembol zaten
    # `itemList`te de var; boş daldan silinse dosya "temiz" görünürdü.
    bos_dal = dilim(inv, 'else if userVM.userItems.isEmpty {', '} else {')
    if bos_dal is None:
        print('🔴 ÖLÇÜLEMEDİ: `body`de `else if userVM.userItems.isEmpty { … } else {` çapası YOK')
        return 1
    for sembol in ('inventoryEmptyState', 'codexSection', 'remainingCatalogSection'):
        if sembol not in bos_dal:
            ihlal.append(
                f'KAPI 1 KAPALI: boş envanter dalında `{sembol}` YOK.\n'
                '       Sıfır item\'lı oyuncu kataloğun bütününü görmeli —\n'
                '       kapı yalnız DOLU envanterde açıksa vitrin en çok\n'
                '       gereken yerde kapalıdır (LENS 1, 2026-09-04).'
            )

    # ── 5. KAPI 2 — itemList: kuyruk süzgeç dalının DIŞINDA (ya da boş dalda).
    liste = dilim(inv, 'private var itemList', 'private var codexSection')
    if liste is None:
        print('🔴 ÖLÇÜLEMEDİ: `private var itemList` → `private var codexSection` dilimi YOK')
        return 1
    parca = dal_ve_kuyruk(liste, 'if filteredItems.isEmpty')
    if parca is None:
        print('🔴 ÖLÇÜLEMEDİ: `itemList` içinde `if filteredItems.isEmpty {` dalı çözülemedi')
        return 1
    bos_filtre, kuyruk = parca
    for sembol in ('codexSection', 'remainingCatalogSection'):
        if sembol not in kuyruk and sembol not in bos_filtre:
            ihlal.append(
                f'KAPI 2 KAPALI: `{sembol}` süzgeç boş dönünce görünmüyor\n'
                '       (yalnız `else` dalında). Tier süzgeci kataloğun bütününü\n'
                '       gizleyemez — kuyruk zincirin DIŞINDA durur.'
            )

    # ── 6. Coachmark turu boş envanterde başlamaz (anchor yok).
    if not COACHMARK_KAPISI.search(inv):
        ihlal.append(
            'Coachmark turu boş envanterde de BAŞLIYOR (`if !userVM.userItems.isEmpty`\n'
            '       guard\'ı yok). Boş dalda `inventory.filters/summary` anchor\'ları\n'
            '       render olmaz; tur boşluğa spotlight açar.'
        )

    # ── 8. YALDIZ SAYACI — codexRow gövdesi (`private func codexRow` →
    # `private var doktrinCodes`).
    satir = dilim(inv, 'private func codexRow', 'private var doktrinCodes')
    if satir is None:
        print('🔴 ÖLÇÜLEMEDİ: `private func codexRow` → `private var doktrinCodes` dilimi YOK')
        return 1
    if not SET_GILDED.search(satir):
        ihlal.append(
            '`codexRow`: `setGilded` `$0.isGilded` ile SAYILMIYOR.\n'
            '       Yaldız kazanılır ve geri alınmaz; sahiplik sayısı yaldız\n'
            '       sayısı DEĞİLDİR — sayaç yalan söyler.'
        )
    k = satir.find('if setGilded > 0')
    if k < 0:
        ihlal.append(
            '`codexRow`: `if setGilded > 0` koşulu YOK — ZERO LAW: "★ 0/5" basılır.'
        )
    else:
        ac = satir.find('{', k)
        kap = kapanis(satir, ac) if ac >= 0 else -1
        yildiz = satir.find('star.fill', k)
        if kap < 0 or yildiz < 0 or yildiz > kap:
            ihlal.append(
                '`codexRow`: `star.fill` `if setGilded > 0 { … }` bloğunun İÇİNDE değil.\n'
                '       Yıldız koşulsuz basılırsa yaldızı olmayan set de "kazanılmış"\n'
                '       dilde parlar (brandGold = kazanılan dil, kanon).'
            )
    if '/25' in satir:
        ihlal.append(
            '`codexRow`: `/25` eşik literali YAZILMIŞ. Eşiğin tek kopyası\n'
            '       `ItemStageView`; ikinci kopya ikiz-ekran borcudur\n'
            '       ([[feedback-ikiz-ekran]]) — sayaç eşik basmaz.'
        )

    if ihlal:
        print('🔴 KİLİTLİ VİTRİN KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ KİLİTLİ VİTRİN TEMİZ (tier iddiası yok · çifte-vitrin yok · sahiplik filtresi sağlam'
          ' · kapı 1+2 açık · coachmark boşta durur · ACTIVE süzgeci · yaldız sayacı ZeroLaw)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
