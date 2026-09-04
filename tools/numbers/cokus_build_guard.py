#!/usr/bin/env python3
"""
ÇÖKÜŞ BUILD NÖBETİ — MetricKit çöküş satırı GERÇEK build'i taşıyor mu (2026-09-04, F20.4)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`CrashDiagnostics.emit` çöküş satırına `props["build"] = crash.applicationVersion`
yazıyordu. O alan PAZARLAMA sürümüdür ("1.2"); `FunnelTelemetry.emit` props'u
zarfın üstüne yazdığı için zarfın gerçek build'i ("281") EZİLDİ. Prod'da
08-18…09-03 arası 13 gerçek çöküşün 13'ünde `build` = "1.2" — "hangi build
çöktü" sorusu (satırın kendi gerekçesi) cevaplanamadı. Donma satırları
(`hang`) bu prop'u yazmadığı için doğru build'i taşıyordu; fark oradan görüldü.

⇒ Bir alanı DOLDURMAK, doğru değeri koyduğun anlamına gelmez; zarfı ezen prop
   zarftan daha az bilgi taşıyorsa ölçüm geriye gider.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `props["build"]` YALNIZ `metaData.applicationBuildVersion`dan yazılır
  2. `applicationVersion` (pazarlama sürümü) `build` anahtarına ASLA yazılmaz;
     ayrı bir anahtarla (`ver`) gider
  3. Vakum: dosya var ve gerçekten `props["build"]` yazıyor (yoksa nöbet
     "temiz" değil "KÖR" der)

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DOSYA = KOK / 'CryptoHighway/Service/CrashDiagnostics.swift'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    if not DOSYA.exists():
        print(f'❌ cokus_build_guard: {DOSYA.relative_to(KOK)} YOK — nöbet KÖR')
        return 1
    kod = yorum_maskele(DOSYA.read_text(encoding='utf-8'))
    ihlal: list[str] = []

    build_atamalari = re.findall(r'props\["build"\]\s*=\s*([^\n]+)', kod)
    if not build_atamalari:
        print('❌ cokus_build_guard: `props["build"]` hiç yazılmıyor — nöbet KÖR (vakum)')
        return 1
    for sag in build_atamalari:
        if 'applicationBuildVersion' not in sag:
            ihlal.append(f'`props["build"]` gerçek build\'den yazılmıyor: `{sag.strip()}`')
        if re.search(r'\bapplicationVersion\b', sag):
            ihlal.append(f'`props["build"]` pazarlama sürümünü taşıyor: `{sag.strip()}`')

    # Pazarlama sürümü `build` dışında bir anahtarla gitmeli (bilgi kaybolmasın).
    if re.search(r'\bcrash\.applicationVersion\b', kod) and not re.search(r'props\["ver"\]\s*=\s*[^\n]*applicationVersion', kod):
        ihlal.append('`crash.applicationVersion` okunuyor ama `props["ver"]` olarak gitmiyor')

    if ihlal:
        print('❌ ÇÖKÜŞ BUILD NÖBETİ — ihlal:')
        for i in ihlal:
            print(f'   · {i}')
        return 1
    print(f'✅ cokus_build_guard: çöküş satırı gerçek build\'i taşıyor ({len(build_atamalari)} atama, applicationBuildVersion)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
