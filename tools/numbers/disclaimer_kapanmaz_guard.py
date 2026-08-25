#!/usr/bin/env python3
"""
DISCLAIMER KAPANMAZ NÖBETİ — GEREK-0066'nın kapısı (2026-08-25)

═══ ÇİVİLENEN KURAL ═════════════════════════════════════════════════════════
Anayasa **GEREK-0066** (sınıf: compliance):
    *"Disclaimer'ın kapatılamaz oluşu korunmalı — ölçülür, dokunulmaz."*

Kapı denetiminde KRİTİK ve KAPISIZ işaretliydi, ve ölçüm bunu doğruladı:
`DisclaimerModal`a bakan tek nöbet `toren_yaz_oku_guard` ama o BAŞKA bir şey
ölçüyor (bayrak yaz/oku protokolü). ⚠ **İSİM TUZAĞI**: bir dosyanın adında
"disclaimer" geçmesi, kapatılamazlığın ölçüldüğünü göstermez — aynı tuzak
`tests/app/disclaimer-locale.test.ts` için denetim raporunda da kayıtlı
(adı disclaimer, içi yalnız DİL sözleşmesi).

🔴 NEDEN ÖNEMLİ: bu ekran **App Review'ın gördüğü ilk ekrandır** ve içeriği
Apple 3.1.5(a) çerçevesinin taşıyıcısıdır (*"gerçek para yok"*). Kapatılabilir
hâle gelirse metin okunmadan geçilir; ve bir sonraki denetimde kimse fark
etmez, çünkü metin hâlâ oradadır — yalnız **görülmez** olmuştur.
*Görünmeyen bir disclaimer, olmayan bir disclaimer'dır.*

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. **SUNUM YOLU**: `DisclaimerModal` `.sheet` / `.fullScreenCover` /
   `.popover` ile SUNULAMAZ. Bugünkü hâl `.overlay { if … }` — ve mekanizma
   tam da budur: overlay'in sistem düzeyinde kapatma jesti YOKTUR.
   `.sheet` bir kaydırmayla kapanır; `interactiveDismissDisabled` eklense
   bile o bir EK korumadır, yapının kendisi değil.
2. **İÇERİDE KAPATMA YOLU YOK**: modal gövdesinde `dismiss` ortam değeri,
   backdrop `onTapGesture`, `xmark`/kapat butonu bulunamaz.
3. **TEK ÇIKIŞ**: `dismissFirstLaunch()` yalnız BİR yerden çağrılır (kabul
   CTA'sı). İkinci bir çağrı yeri, ikinci bir kaçış yoludur.

⚠ KAPSAM SINIRI: bu nöbet metnin DOĞRULUĞUNU denetlemez — o
`compliance_metin_guard`ın işi. Burada ölçülen tek şey KAPATILAMAZLIK.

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
MODAL = 'DisclaimerModal'
CIKIS = 'dismissFirstLaunch'

# Kapatma jesti taşıyan sunum yolları.
SUNUM_YASAK = re.compile(r'\.(sheet|fullScreenCover|popover)\s*\(')
# Modal gövdesinde kaçış yolu.
KACIS = re.compile(
    r'@Environment\(\\\.dismiss\)|'      # ortam dismiss
    r'\bdismiss\(\)|'                    # doğrudan çağrı
    r'"xmark|systemName:\s*"xmark'       # kapat düğmesi
)
BACKDROP_TAP = re.compile(r'\.onTapGesture')


def main() -> int:
    dosyalar = sorted(SRC.rglob('*.swift'))
    if len(dosyalar) < 400:
        print(f'🔴 VAKUM: {len(dosyalar)} Swift dosyası (≥400 beklenir) — nöbet KOŞMADI.')
        return 1

    modal_dosya = [p for p in dosyalar if p.stem == MODAL]
    if len(modal_dosya) != 1:
        print(f'🔴 ÖLÇÜLEMEDİ: `{MODAL}.swift` {len(modal_dosya)} adet bulundu (1 beklenir).\n'
              '   Dosya taşındıysa nöbet kör kalır — "bakamadım" ile "temiz" aynı değildir.')
        return 1
    modal_kod = yorumsuz(modal_dosya[0].read_text(encoding='utf-8', errors='ignore'))

    ihlal: list[str] = []

    # ── 1 · SUNUM YOLU
    sunanlar = []
    for p in dosyalar:
        if p.stem == MODAL:
            continue
        kod = yorumsuz(p.read_text(encoding='utf-8', errors='ignore'))
        if MODAL not in kod:
            continue
        satirlar = kod.split('\n')
        for i, l in enumerate(satirlar):
            if f'{MODAL}(' not in l:
                continue
            sunanlar.append(f'{p.relative_to(SRC)}:{i + 1}')
            # Sunum modifier'ı çağrının ÜSTÜNDEKİ pencerede aranır: SwiftUI'da
            # `.sheet(isPresented:) { DisclaimerModal() }` böyle yazılır.
            pencere = '\n'.join(satirlar[max(0, i - 6):i + 1])
            m = SUNUM_YASAK.search(pencere)
            if m:
                ihlal.append(
                    f'`{MODAL}` **{m.group(1)}** ile sunuluyor — {p.relative_to(SRC)}:{i + 1}\n'
                    '       Bu sunum yollarının SİSTEM DÜZEYİNDE kapatma jesti vardır\n'
                    '       (kaydırarak kapatma). Kapatılamazlık bir EK KORUMAYA değil,\n'
                    '       yapının kendisine dayanmalı: `.overlay { if … }`.'
                )

    if not sunanlar:
        ihlal.append(
            f'`{MODAL}` hiçbir yerden SUNULMUYOR — ilk açılış ekranı ölmüş.\n'
            '       App Review\'ın gördüğü ilk ekran ve 3.1.5(a) çerçevesinin taşıyıcısı.'
        )

    # ── 2 · İÇERİDE KAÇIŞ YOLU
    m = KACIS.search(modal_kod)
    if m:
        ihlal.append(
            f'Modal gövdesinde KAÇIŞ YOLU var: `{m.group(0)[:34]}`\n'
            '       Tek çıkış kabul CTA\'sı olmalı; bir kapat düğmesi ya da\n'
            '       `dismiss` metni okumadan geçmeyi mümkün kılar.'
        )
    if BACKDROP_TAP.search(modal_kod):
        ihlal.append(
            'Modal gövdesinde `.onTapGesture` var — backdrop\'a dokunmak\n'
            '       kapatma jestine dönüşebilir. Dosyanın kendi başlığı bunu\n'
            '       yasaklıyor: *"Non-dismissible: tap-outside engellenir"*.'
        )

    # ── 3 · TEK ÇIKIŞ
    cagri = []
    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding='utf-8', errors='ignore'))
        for i, l in enumerate(kod.split('\n')):
            if re.search(rf'\.{CIKIS}\s*\(', l):
                cagri.append(f'{p.relative_to(SRC)}:{i + 1}')
    if len(cagri) != 1:
        ihlal.append(
            f'`{CIKIS}()` {len(cagri)} yerden çağrılıyor (1 beklenir): '
            f'{", ".join(cagri) or "hiç"}\n'
            '       İkinci bir çağrı yeri, ikinci bir kaçış yoludur.'
        )

    if ihlal:
        print(f'🔴 DISCLAIMER KAPANMAZLIĞI KIRIK: {len(ihlal)}')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ DISCLAIMER KAPANMAZ (GEREK-0066) — `.overlay` ile sunuluyor '
          f'({len(sunanlar)} yer) · gövdede kaçış yolu 0 · tek çıkış CTA')
    return 0


if __name__ == '__main__':
    sys.exit(main())
