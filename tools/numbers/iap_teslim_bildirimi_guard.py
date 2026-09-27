#!/usr/bin/env python3
"""
IAP TESLİM BİLDİRİMİ NÖBETİ — DERSLER KARAR 19 (a + c), 2026-09-27

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Teşhis `wf_6217c4df-57c` (ORKESTRA-ARSIV › "IAP kusurları"): restore
`.failed`/`.unverified` akıbetlerini `break`le yutup "Nothing was pending"
diyordu; `processUnfinishedTransactions` yalnız init'te koşuyordu; teslim
gerçekleşse bile oyuncu bunu görmüyordu. Dersler (KARAR 19) üç kuralı verdi:
  (a) "geri yüklenecek bir şey yok" ile "işlenemedi/doğrulanamadı" AYRI durum,
      her biri açık değerle; bozuk hâl başarı gibi gösterilmez; özet hata
      kaydına gider.
  (c) öne gelişte bitmemiş işlem sessiz teslim edilmez: kısa bildirim + kalıcı
      kayıt birlikte.

Kod bunu yapıyor; bu nöbet yapmaya DEVAM ETTİĞİNİ ölçer. `restore_dallari_guard`
dal sayısını ve metin ayrımını tutar; burası AKIBETİN YUTULMAMASINI ve öne
geliş yolunu tutar — iki nöbet kesişmez.

═══ NE ÖLÇER (yorum ve docstring atılmış KOD üzerinde) ═════════════════════
1. `restorePurchases()` gövdesinde `.failed` ve `.unverified` `break`e düşmez;
   ikisi de kendi `case` kolunda sayılır.
2. Restore sonucu `/logs/error` hattına gider (`.restoreOutcome` emit).
3. Öne geliş kancası var (`willEnterForegroundNotification`) ve bitmemiş
   tarama tetik taşır (`processUnfinishedTransactions(tetik:`).
4. Bitmemiş tarama teslimde SESSİZ değil: `.showInAppToast` + kalıcı defter
   (`teslimDefteri`) + `.unfinishedDelivered`; teslim edilemeyende
   `.unfinishedNotDelivered`.
5. Yeni kullanıcı metinleri EN ve TR'de var (sekiz anahtar).
6. `FunnelEvent` üç olayı tanımlar.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IAP = KOK / 'CryptoHighway/Service/IAPManager.swift'
FUNNEL = KOK / 'CryptoHighway/Service/FunnelTelemetry.swift'
EN = KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings'
TR = KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'

ANAHTARLAR = [
    'purchase.restore.fault.deliveryTitle', 'purchase.restore.fault.deliveryBody',
    'purchase.restore.fault.unverifiedTitle', 'purchase.restore.fault.unverifiedBody',
    'iap.delivery.doneTitle', 'iap.delivery.doneBody',
    'iap.delivery.pendingTitle', 'iap.delivery.pendingBody',
]
OLAYLAR = ['restoreOutcome = "restore_outcome"',
           'unfinishedDelivered = "unfinished_delivered"',
           'unfinishedNotDelivered = "unfinished_not_delivered"']


def yorum_maskele(src: str) -> str:
    src = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), src, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), src)


def govde(kod: str, imza: str) -> str:
    """`imza` ile başlayan fonksiyonun gövdesi (parantez sayarak)."""
    i = kod.find(imza)
    if i < 0:
        return ''
    j = kod.find('{', i)
    derinlik = 0
    for k in range(j, len(kod)):
        if kod[k] == '{':
            derinlik += 1
        elif kod[k] == '}':
            derinlik -= 1
            if derinlik == 0:
                return kod[j:k + 1]
    return kod[j:]


def main() -> int:
    for p in (IAP, FUNNEL, EN, TR):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} YOK')
            return 1
    iap = yorum_maskele(IAP.read_text(encoding='utf-8'))
    funnel = yorum_maskele(FUNNEL.read_text(encoding='utf-8'))
    hatalar = []

    # 1) restore akıbetleri yutulmuyor
    r = govde(iap, 'func restorePurchases()')
    if not r:
        print('🔴 ÖLÇÜLEMEDİ: `func restorePurchases()` bulunamadı — çapa çürüdü')
        return 1
    for dal in ('failed', 'unverified'):
        if re.search(rf'\.{dal}\b[^\n]*:\s*break', r):
            hatalar.append(f'KARAR 19a: restore `.{dal}` akıbeti `break`le YUTULUYOR — '
                           '"bekleyen yok" yalanı geri geldi')
        if not re.search(rf'case\s+\.{dal}\s*:', r):
            hatalar.append(f'KARAR 19a: restore `.{dal}` kendi kolunda SAYILMIYOR')
    # 2) özet hata kaydına gidiyor
    if '.restoreOutcome' not in r:
        hatalar.append('KARAR 19a: restore özeti `/logs/error`a GİTMİYOR (`.restoreOutcome` emit yok)')

    # 3) öne geliş kancası + tetikli tarama
    if 'willEnterForegroundNotification' not in iap:
        hatalar.append('KARAR 19c: öne geliş kancası YOK — bitmemiş işlem soğuk açılışı bekler')
    if 'processUnfinishedTransactions(tetik:' not in iap:
        hatalar.append('KARAR 19c: bitmemiş tarama tetik TAŞIMIYOR (kayıt "ne zaman geldi"yi söyleyemez)')

    # 4) teslim sessiz değil
    u = govde(iap, 'func processUnfinishedTransactions(tetik:')
    b = govde(iap, 'func bitmemisSonucunuBildir(')
    birlesik = u + b
    if not birlesik:
        print('🔴 ÖLÇÜLEMEDİ: bitmemiş tarama fonksiyonu bulunamadı — çapa çürüdü')
        return 1
    for gerek, neden in (
        ('.showInAppToast', 'kısa bildirim (tost) YOK — teslim sessiz'),
        ('teslimDefteri', 'kalıcı yerel kayıt YOK — bildirim tek başına uçar'),
        ('.unfinishedDelivered', 'teslim ölçüsü `/logs/error`a GİTMİYOR'),
        ('.unfinishedNotDelivered', 'teslim EDİLEMEYEN ölçüsü GİTMİYOR — sessiz başarısızlık'),
    ):
        if gerek not in birlesik:
            hatalar.append(f'KARAR 19c: {neden}')

    # 5) metinler iki dilde
    for dil, p in (('EN', EN), ('TR', TR)):
        m = p.read_text(encoding='utf-8')
        eksik = [a for a in ANAHTARLAR if f'"{a}"' not in m]
        if eksik:
            hatalar.append(f'{dil} metin eksik: {eksik}')

    # 6) olaylar tanımlı
    for o in OLAYLAR:
        if o not in funnel:
            hatalar.append(f'FunnelEvent eksik: `{o}`')

    if hatalar:
        print('🔴 IAP TESLİM BİLDİRİMİ NÖBETİ')
        for h in hatalar:
            print(f'   🔴 {h}')
        print('   ⚠ Bu yol ÖDEMİŞ oyuncunun ürününü almasıdır (DERSLER KARAR 19).')
        return 1
    print(f'✅ IAP TESLİM BİLDİRİMİ TEMİZ ({len(ANAHTARLAR)} anahtar EN+TR · {len(OLAYLAR)} olay · '
          f'restore 2 akıbet sayılıyor · öne geliş kancası 1 · tost+defter+ölçü {len(birlesik)} karakterlik gövdede)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
