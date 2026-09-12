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

⚠ KAPSAM SINIRI (ölçüldü 2026-08-25): bu nöbet MÜHRÜN SİLİNMESİNİ yakalamaz —
mühür gidince dosya bu nöbetin listesinden de çıkar. O senaryoyu `circir`
yakalar: mühür silinince dokunuş sayısı 143'ten 148'e çıkar ve taban aşılır.
İki nöbet birlikte kapatır; tek başına hiçbiri yetmez. Bu sınır yazılı durur
ki bir sonraki okuyucu bu nöbeti 'mühür bekçisi' sanmasın.

Mutasyonla kanıtlandı (4 senaryo; M4 = mühür silinmesi BİLEREK bu nöbetin
kapsamı dışında ve cırcıra devredilmiştir).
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
# 🔴 İKİNCİ MÜHÜR TÜRÜ (2026-08-25): `i18n:[ÖLÜ]` — "rotayla ulaşılamayan
# yüzey". `strings_doctor` onu dil cırcırlarından dışlıyor; aynı gün
# `dokunus_hissi_guard` da dokunuş cırcırından dışladı (aynı gerekçe: rota
# yoksa dokunuş hiç yaşanmaz). İki dışlama = iki delik riski, ve delik
# aynı şekle sahip: **rota bir gün doğarsa mühür sessizce YALAN olur.**
# Bu nöbet iki mühür türünü de aynı kuralla çiviler.
OLU_YUZEY = re.compile(r'i18n:\[ÖLÜ\]')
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
        # Mühür ilk 40 satırda aranır (strings_doctor sözleşmesi) — gövdede
        # geçen bir "ÇAĞRISIZ" kelimesi mühür sayılmaz.
        bas = '\n'.join(ham.split('\n')[:40])
        if MUHUR.search(ham):
            muhurlu[p.stem] = (p, ham, 'CAGRISIZ')
        elif OLU_YUZEY.search(bas):
            muhurlu[p.stem] = (p, ham, 'OLU_YUZEY')

    if not muhurlu:
        print('✅ ÖLÜ BİLEŞEN MUAFİYETİ TEMİZ (mühürlü tip yok)')
        return 0

    ihlal: list = []

    # 1 · CANLI dış çağrı 0 mı
    #
    # 🔴 "CANLI" ŞART — ve bu bir M0 yanlış pozitifinden öğrenildi.
    # Nöbetin ilk yazımı her dış çağrıyı ihlal sayıyordu ve `MineRiftFirstPage`ı
    # suçladı: onu çağıran `MineRift.swift` de MÜHÜRLÜ (rota yok). Yani ölü bir
    # yüzey ölü bir yüzeyden çağrılıyordu — zincir KENDİ İÇİNDE KAPALI ve
    # mührün kendi cümlesi tam bunu yazıyor:
    #   "repo genelinde bu tipe giden tek referans zinciri kendi içinde kapalı."
    # Ulaşılabilirlik geçişlidir: ölüden ölüye giden çağrı oyuncuya varmaz.
    # ⇒ Yalnız MÜHÜRSÜZ (canlı) bir dosyadan gelen çağrı mührü yalanlar.
    muhurlu_yollar = {v[0] for v in muhurlu.values()}

    # 🔴 DOSYALAR BİR KEZ OKUNUR (2026-09-13). Eski hâl her MÜHÜRLÜ AD için
    #   ağacın TAMAMINI yeniden okuyup yorum ayıklıyordu: 20 ad × 713 dosya =
    #   ~14.000 okuma ve ~14.000 yorum ayıklama. Ölçüldü: bu nöbet TEK BAŞINA
    #   22,9 sn sürüyordu ve 297 nöbetlik kapının ALT SINIRINI o belirliyordu
    #   (kancanın bütçesi 30 sn). Yasa DEĞİŞMEDİ — yalnız aynı iş bir kez
    #   yapılıyor.
    canli_kod: dict = {}
    for q in dosyalar:
        if q in muhurlu_yollar:
            continue
        try:
            canli_kod[q] = ONIZLEME.sub('', yorumsuz(q.read_text(encoding='utf-8', errors='ignore')))
        except OSError:
            continue

    for ad, (yol, _, _tur) in muhurlu.items():
        cagri = []
        desen = re.compile(rf'\b{re.escape(ad)}\s*\(')
        for q, kod in canli_kod.items():
            if q == yol:
                continue
            if desen.search(kod):
                cagri.append(q.name)
        if cagri:
            ihlal.append(
                f'`{ad}` MÜHÜRLÜ (ölü) ama CANLI bir dosyadan ÇAĞRILIYOR: '
                f'{", ".join(cagri[:4])}\n'
                '       Mühür sessizce YALAN oldu: dokunuş artık YAŞANIYOR ve\n'
                '       `his:[YOK]` muafiyeti oyuncuya sessiz bir buton veriyor.\n'
                '       ⇒ Ya mühür kaldırılıp HİS eklenir, ya karar gerekçesiyle\n'
                '         yenilenir. İkisi de bir KARARDIR — sessiz geçiş değil.'
            )

    # 2 · TETİK MUAFİYETİ — yalnız `ÇAĞRISIZ` mührü için.
    #
    # 🔴 TÜR AYRIMI ŞART, ve bu da bir M0 kırmızısından öğrenildi:
    #   · `MÜHÜR — ÇAĞRISIZ`: cırcır dosyayı SAYMAYA devam eder ⇒ her tetik
    #     ya hisli ya `his:[YOK]` muaf olmalı.
    #   · `i18n:[ÖLÜ]`: `dokunus_hissi_guard` dosyayı KOMPLE dışlıyor
    #     (2026-08-25, strings_doctor kanonu) ⇒ tetik başına muafiyet
    #     GEREKMEZ; istemek 11 gereksiz yorum satırı yazdırırdı.
    # İki mühür aynı şeyi korumuyor: biri BİLEŞENİN çağrısızlığını, öbürü
    # YÜZEYİN rotasızlığını. Kural da aynı olamaz.
    for ad, (yol, ham, tur) in muhurlu.items():
        if tur != 'CAGRISIZ':
            continue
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

    cagrisiz = sum(1 for v in muhurlu.values() if v[2] == 'CAGRISIZ')
    print(f'✅ ÖLÜ BİLEŞEN MUAFİYETİ TEMİZ ({len(muhurlu)} mühürlü tip: '
          f'{cagrisiz} çağrısız + {len(muhurlu) - cagrisiz} ölü yüzey · '
          'canlı dış çağrı 0 · tetikler muaf)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
