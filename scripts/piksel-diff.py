#!/usr/bin/env python3
"""
PİKSEL-DİFF KAPISI — görsele dokunan optimizasyonların tek ölçüsü (2026-08-24)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Plan §F5 "BLOK B" kalemleri (blur→gradient, shadow→RadialGradient, N Circle →
tek Canvas) hep aynı cümleyle kapılıydı:

    "piksel diff kapısı: Δ>2/255 oranı >%0,1 → RET"

Ama o kapıyı ÇALIŞTIRAN araç yoktu. Ölçüldü (2026-08-24): depoda `*diff*`
adında araç YOK · ImageMagick YOK · Pillow YOK. Yani kapı bir CÜMLEYDİ.
Ve kapısı olmayan bir kural, uygulanmamış bir kuraldır — bu deponun kayıtlı
dersi ([[feedback-arac-kapsami]]: aracın VARLIĞI kapsamını kanıtlamaz;
burada bir adım öncesi: araç hiç yoktu).

═══ NASIL ÖLÇER ══════════════════════════════════════════════════════════════
Bağımlılık eklemeden: `sips` (macOS yerleşik) PNG'yi BMP'ye çevirir, bu betik
BMP'yi ham okur. BMP seçildi çünkü formatı sabit ve sıkıştırmasız — decode
sırasında SESSİZ bir dönüşüm (renk profili, dithering) araya girmez.
⚠ `sips`in kendisi bir dönüşümdür; bu yüzden İKİ görüntü de AYNI yoldan
geçirilir — sistematik fark iki tarafta da aynı olur ve diff'te sadeleşir.

Ölçüt: kanal başına mutlak fark. `Δ > esik` olan piksellerin ORANI.
Varsayılan eşikler plandan: `Δ>2/255`, oran `>%0,1` ⇒ **RET**.

⚠ VAKUM KORUMASI: boyutlar farklıysa, dosya okunamazsa ya da örneklenen
piksel sayısı beklenenin altındaysa "GEÇTİ" demez — **ÖLÇÜLEMEDİ** der ve 2
döner. "Fark bulunamadı" ile "bakılamadı" aynı şekle sahip olmamalı
([[feedback-vakum-basari]]).

🔴 ═══ VE KAPININ KENDİSİ ÖLÇÜLDÜ — İLK KOŞUDA (2026-08-24) ═══════════════
İlk kullanımda blur kaldırma değişikliği **%0,31** sapma verdi ve kapı
"%0,31 > %0,1 ⇒ RET" dedi. Hüküm yazılmadan önce **taban gürültü** ölçüldü:
*aynı build ile iki ardışık kare* → **%1,71**.

    sinyal %0,31  ·  gürültü %1,71  ⇒  sinyal gürültünün BEŞTE BİRİ

Yani sabit eşik (%0,1) bu sahnede ANLAMSIZDI: canlı bir ekranda (parçacık
drift'i, nefes animasyonu, FPS HUD'ın kendi rakamları) iki kare zaten
birbirini tutmaz. Sabit eşiğe bakan bir kapı DOĞRU değişikliği reddeder ve
"ölçtüm" der — `feedback_vakum_basari`nin en sinsi biçimi: araç koşar, sayı
üretir, sayı YANLIŞ SORUYA cevaptır.

⇒ `--taban` eklendi: taban gürültü verilirse hüküm **oransal** olur
(sinyal ≥ gürültü × `--kat` ise RET). Verilmezse sabit eşik kullanılır ama
çıktı bunu AÇIKÇA söyler — "taban ölçülmedi" bir uyarı olarak basılır.

*Nöbeti doğrulayan aracın kendisi de bir nöbettir ve o da doğrulanmalıdır.*

Kullanım:
    # taban gürültüyü ölç (aynı build, iki kare)
    python3 tools/numbers/piksel_diff.py A.png B.png
    # sonra değişikliği o tabana karşı yargıla
    python3 tools/numbers/piksel_diff.py ONCE.png SONRA.png --taban 1.71

Çıkış: 0 geçti · 1 RET · 2 ÖLÇÜLEMEDİ
"""
from __future__ import annotations

import argparse
import struct
import subprocess
import sys
import tempfile
from pathlib import Path


def bmp_oku(png: Path) -> tuple[int, int, bytes, int]:
    """PNG → (genişlik, yükseklik, piksel baytları, satır adımı). BMP üzerinden."""
    with tempfile.NamedTemporaryFile(suffix='.bmp', delete=False) as t:
        gecici = Path(t.name)
    try:
        r = subprocess.run(
            ['sips', '-s', 'format', 'bmp', str(png), '--out', str(gecici)],
            capture_output=True, text=True,
        )
        if r.returncode != 0 or not gecici.exists():
            raise RuntimeError(f'sips dönüşümü düştü: {r.stderr.strip()[:120]}')
        ham = gecici.read_bytes()
    finally:
        gecici.unlink(missing_ok=True)

    if len(ham) < 54 or ham[:2] != b'BM':
        raise RuntimeError('BMP başlığı tanınmadı')
    veri_ofs = struct.unpack_from('<I', ham, 10)[0]
    w = struct.unpack_from('<i', ham, 18)[0]
    h = struct.unpack_from('<i', ham, 22)[0]
    bpp = struct.unpack_from('<H', ham, 28)[0]
    if bpp not in (24, 32):
        raise RuntimeError(f'beklenmeyen bit derinliği: {bpp}')
    bayt = bpp // 8
    adim = ((w * bayt + 3) // 4) * 4          # BMP satırları 4 bayta hizalı
    return w, abs(h), ham[veri_ofs:], adim | (bayt << 24)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('once')
    ap.add_argument('sonra')
    ap.add_argument('--esik', type=int, default=2, help='kanal farkı eşiği (varsayılan 2/255)')
    ap.add_argument('--oran', type=float, default=0.1, help='RET oranı %% (varsayılan 0,1)')
    ap.add_argument('--adim', type=int, default=2, help='örnekleme adımı (varsayılan 2)')
    ap.add_argument('--taban', type=float, default=None,
                    help='taban gürültü %% (aynı build iki kare). Verilirse hüküm ORANSAL olur.')
    ap.add_argument('--kat', type=float, default=1.0,
                    help='sinyal ≥ taban × kat ise RET (varsayılan 1.0)')
    a = ap.parse_args()

    p1, p2 = Path(a.once), Path(a.sonra)
    for p in (p1, p2):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p} YOK')
            return 2

    try:
        w1, h1, v1, k1 = bmp_oku(p1)
        w2, h2, v2, k2 = bmp_oku(p2)
    except Exception as e:                     # noqa: BLE001
        print(f'🔴 ÖLÇÜLEMEDİ: BMP dönüşümü — {e}')
        return 2

    if (w1, h1) != (w2, h2):
        print(f'🔴 ÖLÇÜLEMEDİ: boyutlar farklı {w1}×{h1} ↔ {w2}×{h2}')
        return 2

    adim1, bayt1 = k1 & 0xFFFFFF, k1 >> 24
    adim2, bayt2 = k2 & 0xFFFFFF, k2 >> 24
    if bayt1 != bayt2:
        print(f'🔴 ÖLÇÜLEMEDİ: piksel genişliği farklı ({bayt1} ↔ {bayt2})')
        return 2

    sapan = 0
    orneklenen = 0
    enbuyuk = 0
    for y in range(0, h1, a.adim):
        o1 = y * adim1
        o2 = y * adim2
        for x in range(0, w1, a.adim):
            i1 = o1 + x * bayt1
            i2 = o2 + x * bayt2
            if i1 + 3 > len(v1) or i2 + 3 > len(v2):
                continue
            d = max(abs(v1[i1] - v2[i2]),
                    abs(v1[i1 + 1] - v2[i2 + 1]),
                    abs(v1[i1 + 2] - v2[i2 + 2]))
            orneklenen += 1
            if d > enbuyuk:
                enbuyuk = d
            if d > a.esik:
                sapan += 1

    # 🔴 VAKUM: örnekleme gerçekten koştu mu?
    beklenen = ((h1 + a.adim - 1) // a.adim) * ((w1 + a.adim - 1) // a.adim)
    if orneklenen < beklenen * 0.9:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {orneklenen:,}/{beklenen:,} piksel okundu '
              '— veri bloğu kısa, karşılaştırma güvenilmez')
        return 2

    oran = 100.0 * sapan / orneklenen
    print(f'   çözünürlük     : {w1}×{h1}  (adım {a.adim} ⇒ {orneklenen:,} örnek)')
    print(f'   Δ>{a.esik}/255 sapan : {sapan:,}  (%{oran:.4f})')
    print(f'   en büyük Δ     : {enbuyuk}/255')

    # ── HÜKÜM: taban verildiyse ORANSAL, verilmediyse sabit eşik (uyarıyla)
    if a.taban is not None:
        sinir = a.taban * a.kat
        print(f'   taban gürültü  : %{a.taban:.4f}  (× {a.kat} ⇒ sınır %{sinir:.4f})')
        if oran >= sinir:
            print(f'🔴 PİKSEL-DİFF RET — sinyal %{oran:.4f} ≥ sınır %{sinir:.4f}')
            print('   Değişiklik gürültüden AYIRT EDİLEBİLİR ⇒ görsel etki gerçek.')
            return 1
        print(f'✅ PİKSEL-DİFF GEÇTİ — sinyal %{oran:.4f} < sınır %{sinir:.4f}')
        print('   Değişiklik taban gürültünün ALTINDA ⇒ görsel etki ölçülemez.')
        return 0

    print('   ⚠ TABAN ÖLÇÜLMEDİ — sabit eşiğe düşülüyor.')
    print('     Canlı bir ekranda (parçacık/nefes/HUD) iki kare zaten birbirini')
    print('     tutmaz; sabit eşik DOĞRU değişikliği reddedebilir. Önce aynı')
    print('     build ile iki kare alıp `--taban` ile besleyin.')
    if oran > a.oran:
        print(f'🔴 PİKSEL-DİFF RET — %{oran:.4f} > %{a.oran} eşiği (taban bilinmiyor)')
        return 1
    print(f'✅ PİKSEL-DİFF GEÇTİ — %{oran:.4f} ≤ %{a.oran}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
