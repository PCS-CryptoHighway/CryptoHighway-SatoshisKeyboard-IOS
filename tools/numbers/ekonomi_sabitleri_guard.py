#!/usr/bin/env python3
"""
EKONOMİ SABİTLERİ NÖBETİ — GEREK-0873 + GEREK-1003 (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Anayasa envanterinin 128 "denetlenebilir ama kapısız" ekonomi kuralı elle
sınıflandırıldı. Çoğunun kapısı MEVCUT çıktı (envanterin `mevcutKapi` alanı
sistematik olarak eksik: `GEREK-0902` → `vendor-restock.test.ts:324` *"YALNIZ
SELL"* · `GEREK-0941` → `catalog_parity` (b) yönü · `GEREK-0920` →
`misafir_odeme_koprusu_guard`). Gerçekten kapısız kalan **beş** kalemden bu
ikisi para/güç ekonomisine dokunuyor ve **ikisi de bugün KODDA DOĞRU** — yani
korunan şey bir kusur değil, bir DÜZELTMENİN kalıcılığı.

Bu ayrım önemli: bu deponun en pahalı sınıfı *"kapanmış kusurun ikizinde geri
doğması"*. Bugün tam bu yaşandı (`GEREK-0872`: `ScoreHeading`'de 2026-08-13'te
kapatılan kusur `HeaderGoldCoin`'de yeniden doğdu). Kapısız bir düzeltme,
süresi dolmamış bir regresyondur.

─────────────────────────────────────────────────────────────────────────────
GEREK-0873 · İKNA KATMANI KUŞANMA-ŞARTSIZ
    Kuşanmamış oyuncu — yani HENÜZ ÖDEMEMİŞ HERKES — mağazadaki ikna
    cümlelerini görmeli. Kusur bir kez canlıydı: `pathVow` bloğu
    `if let set = IdentitySet(rawValue: wornRaw)` ile kapalıydı ⇒ mağazanın
    ikna katmanı, mağazanın SATTIĞI ŞEYE SAHİP OLMA şartına bağlanmıştı.
    Bugünkü doğru hâl `worn?.accent ?? neutralPathAccent` — nötr dal VAR.

GEREK-1003 · STAT FORMÜLÜ SABİT
    `base + min(lvl,10)*standardScaling + max(0,lvl-10)*paragonScaling`
    Formül sessizce değişirse güç enflasyonu ölçülemez: aynı item aynı
    seviyede farklı stat verir ve hiçbir ekran bunu bağırmaz.
─────────────────────────────────────────────────────────────────────────────

⚠ ÇAPA SEMBOLDÜR, SATIR DEĞİL ([[feedback-satir-referansi-curur]]): satır
sessizce kayar ve kalemi yanlışlıkla "açık" gösterir.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PURCHASE = KOK / 'CryptoHighway/View/Main/Purchase/PurchaseScreen.swift'
EQUIP = KOK / 'CryptoHighway/Model/LFAEquipment.swift'


def yorum_maskele(src: str) -> str:
    """Yorumları boşlukla değiştirir — bir kuralı ANLATAN yorum, kuralın
    KENDİSİ sanılmamalı (bu depoda birden çok kez oldu)."""
    src = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), src, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), src)


def govde(src: str, imza: str) -> str:
    """`imza` ile başlayan bloğun gövdesini kaba biçimde çıkarır."""
    i = src.find(imza)
    if i < 0:
        return ''
    j = src.find('{', i)
    if j < 0:
        return ''
    derinlik, k = 0, j
    while k < len(src):
        if src[k] == '{':
            derinlik += 1
        elif src[k] == '}':
            derinlik -= 1
            if derinlik == 0:
                return src[j:k + 1]
        k += 1
    return src[j:]


def main() -> int:
    hatalar = []

    # ── VAKUM: dosyalar okunabiliyor mu
    for p in (PURCHASE, EQUIP):
        if not p.exists():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} YOK')
            return 1

    psrc = yorum_maskele(PURCHASE.read_text(encoding='utf-8'))
    esrc = yorum_maskele(EQUIP.read_text(encoding='utf-8'))

    # ── GEREK-0873 ──────────────────────────────────────────────────────
    pv = govde(psrc, 'private var pathVow')
    if not pv:
        hatalar.append('GEREK-0873: `pathVow` bulunamadı — çapa çürüdü, nöbet güncellenmeli')
    else:
        # 🔴 HER ALAN AYRI AYRI SORULUR — mutasyon turu bunu öğretti.
        # İlk yazımda tek bir `worn?.\w+ ?? neutralPath` eşleşmesi yeterliydi;
        # `accent` bozulunca `title` satırı eşleşmeyi KURTARIYORDU ve nöbet
        # yeşil kalıyordu. Bir kümenin "en az biri" değil, HER ÜYESİ çivilenir
        # ([[feedback-ikiz-ekran]] ile aynı kök: kardeş alan sessizce ayrışır).
        for alan, notr in (('accent', 'neutralPathAccent'), ('title', 'neutralPathTitle')):
            if not re.search(rf'worn\?\.{alan}\s*\?\?\s*{notr}', pv):
                hatalar.append(
                    f'GEREK-0873: `pathVow` içinde `worn?.{alan} ?? {notr}` YOK — '
                    'kuşanmamış oyuncu ikna cümlesinin bu yarısını göremez')
        # Ve blok bir kuşanma KOŞULUNA sarılmamalı
        if re.search(r'if\s+let\s+\w+\s*=\s*IdentitySet\(', pv):
            hatalar.append(
                'GEREK-0873: `pathVow` yeniden `if let … = IdentitySet(` ile KAPATILMIŞ — '
                'ikna katmanı, satılan şeye sahip olma şartına bağlanamaz')
        # ⚠ TANIM aranır, KULLANIM değil. İlk yazım `isim not in psrc` diyordu;
        # tanım silinse bile `pathVow` içindeki KULLANIM eşleşmeyi ayakta
        # tutuyordu — yani nöbet, derlenmeyecek bir kodu "temiz" sayardı.
        # *Bir adın metinde geçmesi, o adın TANIMLI olduğunu göstermez.*
        for isim in ('neutralPathTitle', 'neutralPathAccent'):
            if not re.search(rf'(var|let)\s+{isim}\s*:', psrc):
                hatalar.append(f'GEREK-0873: `{isim}` TANIMI YOK — nötr hâlin kendi kimliği silinmiş')

    # ── GEREK-1003 ──────────────────────────────────────────────────────
    cs = govde(esrc, 'func computeStat')
    if not cs:
        hatalar.append('GEREK-1003: `computeStat` bulunamadı — çapa çürüdü')
    else:
        yalin = re.sub(r'\s+', '', cs)
        beklenen = [
            'min(lvl,10))*standardScaling',
            'max(0,lvl-10))*paragonScaling',
            'base+standard+paragon',
        ]
        for b in beklenen:
            if b not in yalin:
                hatalar.append(f'GEREK-1003: stat formülü değişmiş — `{b}` parçası YOK')
        # Negatif seviye koruması: max(0, level)
        if 'max(0,level)' not in yalin:
            hatalar.append(
                'GEREK-1003: `max(0, level)` tabanı YOK — negatif seviye stat’ı '
                'BASE’in ALTINA düşürür')

    if hatalar:
        print('🔴 EKONOMİ SABİTLERİ NÖBETİ')
        for h in hatalar:
            print(f'   🔴 {h}')
        return 1

    print('✅ EKONOMİ SABİTLERİ TEMİZ (GEREK-0873 nötr ikna · GEREK-1003 stat formülü)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
