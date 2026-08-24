#!/usr/bin/env python3
"""
OTOBAN KONUM İMLECİ NÖBETİ — "götüren var, gösteren yok" (2026-08-24)

═══ KAPATILAN KUSUR ══════════════════════════════════════════════════════════
Highway Pass otobanında oyuncunun KENDİ yeri görünmüyordu.

`tollMarker` yalnız `reached = tier <= currentTier` biliyordu — yani bir
SINIR çiziyordu: buraya kadar altın, sonrası gri. Tier 12'deki oyuncu için
ilk on iki dairenin **on ikisi de birbirinin aynısıydı**.

Ve bu, bir önceki turda inen auto-scroll'u YARIM bırakıyordu: `scrollTo`
oyuncuyu doğru sütuna GÖTÜRÜYOR, ama vardığı yerde "buradasın" diyen
hiçbir şey yoktu. Götüren var, gösteren yok — hareketin ikinci yarısı
hiç yazılmamıştı.

⚠ Ve bu bir CİLA kalemi değil: otoban, sezon **premium** şeridinin satıldığı
   yüzeydir. Oyuncu kendi konumunu göremezse, premium şeridin ne kadarının
   önünde durduğunu da göremez.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. `isHere` HESAPLANIYOR **ve** en az İKİ yerde OKUNUYOR olmalı.
   Tek okuyucuya düşerse yarım kalır: dolgu değişir ama rakam okunmaz hâle
   gelir (altın zemin üstünde altın rakam) ya da tersi.
   ⚠ Bu, `olu_bag_guard`ın sınıfının aynısı — orada `earned:` hiç
     geçilmediği için altın yolu ölüydü. Aynı sessizlik burada da mümkün:
     `isHere` hesaplanır, kimse okumaz, derleyici susar.

2. ZeroLaw: `currentTier >= 1` koşulu DURMALI.
   Tier 0 = yola hiç çıkmamış oyuncu. Ona "buradasın" demek, kazanılmamış
   bir konumu kazanılmış göstermektir — `StreakBadge`in sıfırda rozet
   basma kusurunun birebir aynısı (o kusur ölçülüp kapatıldı, geri gelmesin).

3. LAYOUT NÖTRLÜĞÜ: konum halkası `.overlay` içinde ve NEGATİF padding ile
   çizilmeli.
   Halka `.frame(...)` büyütülerek yapılırsa sütun genişliği değişir →
   `LazyHStack` hizası kayar → her tier'da farklı genişlik → görünür
   layout zıplaması, ve bu hitch olarak ölçülür.
   ⚠ Bu kusur DERLENİR ve testten geçer; yalnız kaydırırken görülür.

4. HAREKET YASAĞI: `tollMarker` gövdesinde `repeatForever` / `withAnimation`
   / `Timer` OLMAMALI.
   Highway Pass bir ODA (push rotası) ve ODA yasası "giriş töreni EN FAZLA
   BİR" der (RDL §4.10.D.1). O kota `HeroXPBar` fill+shimmer'ında zaten
   dolu. Ayrıca marker `LazyHStack` içinde N kez çizilir — 50 tier'lık bir
   sezonda tek bir `repeatForever` 50 sürücü demektir.

═══ KAPSAM DÜRÜSTLÜĞÜ ════════════════════════════════════════════════════════
Bu nöbet GENEL bir "imleç var mı" dedektörü DEĞİLDİR. Yalnız `tollMarker`
fonksiyonunun gövdesini okur ve yukarıdaki dört sözleşmeyi denetler. Başka
bir ekrana konum imleci eklenirse bu nöbet onu görmez — o zaman kapsam
GENİŞLETİLİR, nöbet gevşetilmez.

Mutasyonla kanıtlandı (aşağıdaki her madde ayrı ayrı KIRMIZI verdirir).
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / 'CryptoHighway' / 'View' / 'Main' / 'HighwayPassView.swift'

IMZA = 'private func tollMarker('


def yorumsuz(kaynak: str) -> str:
    """Satır yorumlarını AT — nöbet yalnız KODU okusun.

    🔴 BU FONKSİYON BİR MUTASYON KAÇIŞINDAN DOĞDU (2026-08-24).
    İlk yazımda nöbet ham gövde üzerinde çalışıyordu ve M4 mutasyonu
    (halkayı `.frame()` ile büyüt → layout kayar) **KAÇTI**: gerçek
    `.padding(normalize(-3))` çağrısı silinmişti, ama gövdedeki
    açıklama yorumunun içinde `.padding(-3)` yazıyordu ve regex ONU
    buldu. Nöbet, korumakla görevli olduğu şeyin ÖLDÜĞÜNÜ göremedi
    çünkü **kendi belgelemesini kod sandı**.

    Bu, bu deponun kayıtlı kusur sınıfı ([[feedback-ham-sayi-yaniltir]] ·
    [[feedback-yokluk-iddiasi]]nin "yorumun kodu taklidi" şekli): aynı
    aile daha önce `repeatForever` sayımında da yanılttı — 149 ham
    isabetin yalnız 10'u koddu, gerisi yasağı ANLATAN yorumlardı.

    ⚠ Sınır dürüstlüğü: yalnız `//` satır yorumlarını atar. Blok yorumu
    (`/* */`) ve string literali içindeki `//` ayrıştırılmaz — bu dosyada
    ikisi de yok (ölçüldü). Gerekirse kapsam GENİŞLETİLİR, gevşetilmez.
    """
    return '\n'.join(re.sub(r'//.*$', '', satir) for satir in kaynak.split('\n'))


def govde_al(kod: str) -> str | None:
    """`tollMarker` gövdesini imzadan bir sonraki fonksiyon sınırına kadar al.

    ⚠ Satır numarasına GÜVENİLMEZ ([[feedback-satir-referansi-curur]]) — sınır
    SEMBOLLE bulunur: bir sonraki `private func` / `func` / `// MARK:`.
    ⚠ Sınır arama HAM metinde yapılır (çünkü `// MARK:` bir yorumdur);
      yorum ayıklama sınırdan SONRA uygulanır.
    """
    i = kod.find(IMZA)
    if i < 0:
        return None
    kalan = kod[i + len(IMZA):]
    sonlar = [m.start() for m in re.finditer(r'\n\s*(private func |func |// MARK:)', kalan)]
    ham = kalan[:sonlar[0]] if sonlar else kalan
    return yorumsuz(ham)


def main() -> int:
    if not HEDEF.exists():
        print(f'🔴 HEDEF YOK: {HEDEF}')
        return 1

    kod = HEDEF.read_text(encoding='utf-8')
    govde = govde_al(kod)
    if govde is None:
        print(f'🔴 `{IMZA})` bulunamadı — otoban marker fonksiyonu yeniden '
              'adlandırılmış ya da sökülmüş.\n'
              '   Nöbetin kapsamı ölçülmeden yeşile dönmesin: ya sembol\n'
              '   güncellenir ya kalem gerçekten düşmüştür (ve mühürlenir).')
        return 1

    ihlal: list[str] = []

    # ── 1. `isHere` hesaplanıyor mu, ve KAÇ yerde okunuyor
    if not re.search(r'\blet\s+isHere\s*=', govde):
        ihlal.append(
            '`isHere` HESAPLANMIYOR — konum imleci sökülmüş.\n'
            '       Otoban yine yalnız bir SINIR çizer; auto-scroll oyuncuyu\n'
            '       götürür ama vardığı yerde onu gösteren şey kalmaz.'
        )
    else:
        # 🔴 EŞİK SAYI DEĞİL, SEMANTİK — bu da bir mutasyon kaçışından doğdu.
        # İlk yazım "en az 2 okuyucu" diyordu ve M2 (bir `foregroundStyle`
        # dalını sabitle) KAÇTI: gövdede 4 okuma vardı, biri gidince 3 kaldı
        # ve gevşek eşik yeşil verdi. Ama gereken şey bir SAYI değil, iki
        # ayrı YERİN birlikte dönmesi:
        #   · `.fill(`            → zemin altın olur
        #   · `.foregroundStyle(` → rakam koyulaşır  (İKİ dalda da: bayrak + sayı)
        # Biri eksikse imleç OKUNAMAZ hâle gelir — altın zemin üstünde altın
        # rakam. Yani kusur "eksik" değil, **ters** olur.
        if not re.search(r'\.fill\([^\n]*\bisHere\b', govde):
            ihlal.append(
                '`.fill(` içinde `isHere` YOK — konum dairesinin zemini dönmüyor.\n'
                '       İmleç yalnız rakam rengiyle anlatılamaz.'
            )
        dallar = len(re.findall(r'\.foregroundStyle\([^\n]*\bisHere\b', govde))
        if dallar < 2:
            ihlal.append(
                f'`.foregroundStyle(` içinde `isHere` yalnız {dallar} dalda '
                '(2 gerekir: bitiş bayrağı + rakam).\n'
                '       Eksik dalda altın zemin üstüne altın glif düşer ve\n'
                '       oyuncunun DURDUĞU tier, okunamayan tek daire olur —\n'
                '       kusur "eksik" değil, TERS. Derleyici susar.'
            )

    # ── 2. ZeroLaw kapısı
    if not re.search(r'currentTier\s*>=\s*1', govde):
        ihlal.append(
            'ZeroLaw kapısı (`currentTier >= 1`) YOK.\n'
            '       Tier 0 = yola hiç çıkmamış oyuncu; ona "buradasın" demek\n'
            '       kazanılmamış bir konumu kazanılmış göstermektir\n'
            '       (`StreakBadge` sıfırda rozet basma kusurunun ikizi).'
        )

    # ── 3. Layout nötrlüğü — halka overlay + NEGATİF padding ile
    #     ⚠ `.padding(normalize(-3))` ya da `.padding(-3)` — ikisi de geçer;
    #        aranan şey NEGATİF bir sayı, tam değeri değil (sihirli sayıya
    #        çivilenmek nöbeti kırılgan yapar).
    if not re.search(r'\.padding\(\s*(?:normalize\(\s*)?-\s*\d', govde):
        ihlal.append(
            'Konum halkası NEGATİF padding ile çizilmiyor.\n'
            '       Halka `.frame()` büyütülerek yapılırsa sütun genişliği\n'
            '       DEĞİŞİR → LazyHStack hizası kayar → kaydırırken görünür\n'
            '       layout zıplaması (ve bu hitch olarak ölçülür).\n'
            '       ⚠ Bu kusur DERLENİR ve testten geçer.'
        )

    # ── 4. Hareket yasağı (ODA katmanı — tören kotası HeroXPBar'da dolu)
    for desen, ad in ((r'\brepeatForever\b', 'repeatForever'),
                      (r'\bwithAnimation\b', 'withAnimation'),
                      (r'\bTimer\b', 'Timer')):
        if re.search(desen, govde):
            ihlal.append(
                f'`tollMarker` gövdesinde `{ad}` var — HAREKET YASAĞI ihlali.\n'
                '       Marker LazyHStack içinde tier sayısı kadar çizilir:\n'
                '       50 tier\'lık sezonda tek sürücü = 50 sürücü.\n'
                '       Ve ODA giriş töreni kotası HeroXPBar shimmer\'ında dolu.'
            )

    if ihlal:
        print('🔴 OTOBAN KONUM İMLECİ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ OTOBAN KONUM İMLECİ TEMİZ '
          '(isHere ≥2 okuyucu · ZeroLaw kapısı · layout nötr · hareket yok)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
