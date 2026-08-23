#!/usr/bin/env python3
"""
ASSET BÜTÜNLÜĞÜ NÖBETİ — gömülü raster'ı KESİK varlıklar (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Bir arka plan build'i `exit 0` ve `** BUILD SUCCEEDED **` döndü. Aynı çıktıda
üç satır vardı:

    AssetCatalogSimulatorAgent … error: "The file couldn't be opened."
    UserInfo={NSURL=data:image/png;base64,iVBORw0…}

Build başarılı sayıldığı için kimse durmadı. Ölçüldüğünde çıkan:
`Images/gold-coin.imageset/gold-icon.svg` bir SVG **değil** — SVG kılığında
160×160 bir PNG (`<image href="data:image/png;base64,…">`), ve o base64
**KESİK**: `IDAT` chunk'ı 18.953 bayt bildiriyor, dosyada 17.903 bayt var,
`IEND` hiç yok. zlib akışı yarıda bitiyor.

BUNUN AĞIRLIĞI: o varlık `CaravanBuyCard`ın `.gold` dalıydı — **altın satın
alma kartının ikonu.** Para yüzeyinde bozuk bir glif, ve build bunu bir hata
saymıyor. Varlık bir kez **0 bayt** eklenmiş (`9ac89a1`), sonra EKSİK
doldurulmuştu (`db65943`); ikisi de sessiz geçmişti.

Sınıf tanıdık: *aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip*
([[feedback-vakum-basari]]). `BUILD SUCCEEDED` burada "varlıklar sağlam"
DEMİYOR — yalnız "derleme durmadı" diyor.

═══ NE YAPAR ════════════════════════════════════════════════════════════════
`Assets.xcassets` altındaki her SVG'nin gömülü `data:` raster'ını çözer ve
PNG chunk zincirini yürür: her chunk sınır içinde mi, CRC tutuyor mu, dosya
`IEND` ile bitiyor mu. Kesik/bozuk olan **exit 1**.

⚠ Bu nöbet "SVG içinde raster olmasın" DEMİYOR — 17 varlık öyle ve 16'sı
sağlam. Denetlenen şey biçim tercihi değil **bütünlük**.
"""
import base64
import re
import struct
import sys
import zlib
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KATALOG = KOK / 'CryptoHighway/Assets.xcassets'

# Öznitelik sınırına kadar okur. ⚠ Bu deseni seçmeden önce ÜÇ ayrı regex
# karşılaştırıldı (kesici · açgözlü · öznitelik-sınırlı) ve üçü de aynı
# uzunluğu verdi — yani teşhis ölçerin kaprisi değil.
GOMULU = re.compile(r'href="data:image/[a-z+]+;base64,([^"]+)"')
PNG_IMZA = b'\x89PNG\r\n\x1a\n'
XML_YORUM = re.compile(r'<!--.*?-->', re.S)


def yorum_maskele(src: str) -> str:
    """XML yorumlarını boşlukla değiştirir.

    🔴 BU FONKSİYON BU NÖBETİN KENDİ KUSURUNDAN DOĞDU. `gold-icon.svg` onarılıp
    başına bir MÜHÜR yorumu yazıldı ve o yorum, kusuru ANLATMAK için örnek
    olarak `<image href="data:image/png;base64,...">` metnini içeriyordu.
    Nöbet o örneği GERÇEK bir gömülü raster sandı: dosya artık saf vektör
    olmasına rağmen sayaç 17'de kaldı (16 olmalıydı) ve varlık "denetlendi"
    diye raporlandı.

    Yani nöbet, kendi kapattığı kusuru anlatan cümleyi kusurun kendisi
    sanıyordu — *yorumun kodu taklit etmesi*, bu deponun kayıtlı beşinci
    yokluk-iddiası şekli ([[feedback-yokluk-iddiasi]]).
    """
    return XML_YORUM.sub(lambda m: ' ' * len(m.group(0)), src)


def png_denetle(raw: bytes):
    """(saglam, aciklama) döndürür."""
    if raw[:8] != PNG_IMZA:
        return True, 'PNG değil — atlandı'  # JPEG/WEBP: bu nöbetin konusu değil
    i, son, crchata, sayac = 8, None, 0, 0
    while i + 12 <= len(raw):
        ln = struct.unpack('>I', raw[i:i + 4])[0]
        tip = raw[i + 4:i + 8]
        if i + 12 + ln > len(raw):
            return False, (f'{tip.decode(errors="replace")} chunk TAŞIYOR — '
                           f'{ln:,} bayt bildiriyor, {len(raw) - i - 12:,} bayt var (KESİK)')
        veri = raw[i + 8:i + 8 + ln]
        crc = struct.unpack('>I', raw[i + 8 + ln:i + 12 + ln])[0]
        if zlib.crc32(tip + veri) & 0xffffffff != crc:
            crchata += 1
        son, sayac, i = tip, sayac + 1, i + 12 + ln
    if son != b'IEND':
        return False, f'IEND ile bitmiyor (son chunk: {son!r})'
    if crchata:
        return False, f'{crchata} chunk CRC TUTMUYOR — veri bozulmuş'
    return True, f'{sayac} chunk · {len(raw):,} bayt'


def main() -> int:
    if not KATALOG.is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: {KATALOG.relative_to(KOK)} YOK')
        return 1

    svgler = sorted(KATALOG.rglob('*.svg'))
    # 🔴 VAKUM: katalog boşsa "temiz" DENMEZ.
    if len(svgler) < 20:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {len(svgler)} SVG bulundu — kapsam şüpheli')
        return 1

    denetlenen, bozuk = 0, []
    for f in svgler:
        try:
            t = f.read_text(errors='ignore')
        except Exception as e:
            bozuk.append((f, f'okunamadı: {e}'))
            continue
        m = GOMULU.search(yorum_maskele(t))
        if not m:
            continue  # saf vektör — bu nöbetin konusu değil
        denetlenen += 1
        b64 = re.sub(r'\s+', '', m.group(1))
        try:
            raw = base64.b64decode(b64 + '=' * (-len(b64) % 4))
        except Exception as e:
            bozuk.append((f, f'base64 çözülemedi: {e}'))
            continue
        saglam, aciklama = png_denetle(raw)
        if not saglam:
            bozuk.append((f, aciklama))

    # 🔴 İKİNCİ VAKUM: gömülü raster taşıyan hiç varlık bulunamadıysa nöbet
    # boşluğa bakmıştır. Bugün 17 tane var; sıfıra düşerse desen değişmiştir.
    if denetlenen == 0:
        print('🔴 ÖLÇÜLEMEDİ: gömülü raster taşıyan SVG bulunamadı — desen değişmiş olabilir')
        return 1

    if bozuk:
        print(f'🔴 ASSET BÜTÜNLÜĞÜ: {len(bozuk)} BOZUK varlık ({denetlenen} denetlendi)')
        for f, n in bozuk:
            print(f'   🔴 {f.relative_to(KATALOG)} → {n}')
        print('   ⚠ `BUILD SUCCEEDED` bunu bir hata SAYMAZ — kart boş/kırık çizilir.')
        return 1

    print(f'✅ ASSET BÜTÜNLÜĞÜ TEMİZ ({denetlenen} gömülü raster · {len(svgler)} SVG tarandı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
