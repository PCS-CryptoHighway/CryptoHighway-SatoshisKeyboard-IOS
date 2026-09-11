#!/usr/bin/env python3
"""
PENCERE SIFIRLAMA NÖBETİ — 2026-08-24

═══ KAPATILAN KUSUR — PROD'DA ÖLÇÜLDÜ ═══════════════════════════════════════
`perf_sample` telemetrisi 112 örnek gönderdi ve **112'sinin de `minFps` alanı
AYNI DEĞERDİ: 41.** Bir ölçüm aracının 55 dakika boyunca tek bir sayı basması
istatistiksel olarak imkânsızdır — ve gerçekten de ölçüm değildi:

    if windowsSeen > 1 && (minFps == 0 || fps < minFps) { minFps = fps }

`minFps` yalnız `start()`/`stop()`'ta sıfırlanıyordu. Oturumun ilk
dakikalarında bir kez 41'e düşmüş, sonra **monotonik olarak orada donmuştu.**
Yani alan "bu 30 saniyenin en kötüsü" değil "oturum başından beri en kötüsü"
anlamına geliyordu ve **iyileşme YAPISAL OLARAK GÖRÜNEMEZDİ**: fix ne kadar
işlerse işlesin, sayı asla yükselmezdi.

İKİZİ de aynı turda bulundu: gönderilen `hitchMsPerSec` **son 0,5 saniyenin
anlık değeriydi**. 30 saniyede olan bir hitch'in tam gönderim anına denk gelme
olasılığı ~%2 — yani hitch'lerin ~%98'i hiç görülmüyordu. Bir alan "hep aynı",
ikizi "hep sıfır"; ikisi de aynı kusurun iki yüzü ([[feedback-ikiz-ekran]]).

Bu, bu deponun kayıtlı en pahalı sınıfı: **aracın BAŞARISIZLIĞI başarısıyla
aynı şekle sahipti** ([[feedback-vakum-basari]]). Ölçüm "geldi", sayı "vardı",
grafik "çizildi" — ve hiçbiri gerçeği anlatmıyordu. Üstelik bu sayı bir fix'in
işe yarayıp yaramadığına karar vermek için kullanıldı ve **yanlış bir zafer
raporu üretti** (fix öncesi 4 → sonrası 41 "10× iyileşme" sanıldı; ikisi de
donmuş sabitti).

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. `perf_sample` gönderiminde `minFps`/`hitchMsPerSec` alanları PENCERE
   değişkenlerinden (`gonderimMinFps`/`gonderimHitchMax`) okunur — HUD'un
   oturum-boyu (`minFps`) ya da anlık (`hitchMsPerSec`) alanlarından DEĞİL.
2. Gönderimden sonra iki pencere değişkeni de SIFIRLANIR. Sıfırlama yoksa
   alanlar sessizce "oturum boyu"na döner ve kusur aynen geri gelir.
3. `start()` ve `stop()` da pencere değişkenlerini sıfırlar (arka plandan
   dönen seans önceki seansın en kötüsünü miras almaz).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DOSYA = KOK / 'CryptoHighway/Components/Settings/FPSCounterHUD.swift'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    if not DOSYA.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {DOSYA.name} YOK')
        return 1

    kod = yorum_maskele(io.open(DOSYA, encoding='utf-8').read())

    # 🔴 VAKUM — desen tamamen değiştiyse nöbet "temiz" demez, ÖLÇÜLEMEDİ der.
    if 'perfSample' not in kod or 'gonderimMinFps' not in kod:
        print('🔴 ÖLÇÜLEMEDİ: `perfSample` ya da `gonderimMinFps` yok — '
              'desen kaymış (pencere ayrımı sökülmüş olabilir)')
        return 1

    ihlal: list[str] = []

    # ── 1. Gönderilen alanlar PENCERE değişkenlerinden okunmalı
    #    Emit props sözlüğünün gövdesini al.
    # ⚠ ÇIPA 2026-09-11'de taşındı: adres yüzey başına anahtar ürettiği için
    # props artık sözlük literali DEĞİL, önce kurulan bir `var`. `.perfSample`
    # bloğun başında değil SONUNDA. Yasa aynı; okunan yer aynı.
    i = kod.find('var props: [String: String] = [')
    j = kod.find('FunnelTelemetry.shared.emit(.perfSample', i) if i >= 0 else -1
    props = kod[i:j] if i >= 0 and j > i else ''
    if not props:
        print('🔴 ÖLÇÜLEMEDİ: perfSample props gövdesi ayrıştırılamadı')
        return 1

    # ⚠ Değer ifadesi VİRGÜL taşıyabilir (`String(format: "%.1f", x)`) — bu
    # yüzden `[^,]*` ile aramak YANLIŞ olur ve nöbet doğru kodu kırmızı yakar.
    # Bu nöbetin ilk yazımı tam olarak o hatayı yaptı ve M0'da yalancı-kırmızı
    # verdi. Sınır artık SATIR SONU: her props girdisi kendi satırında yaşar.
    def alan_degeri(ad: str) -> str:
        m = re.search(rf'"{ad}"\s*:\s*([^\n]*)', props)
        return m.group(1) if m else ''

    if 'gonderimMinFps' not in alan_degeri('minFps'):
        ihlal.append(
            '`"minFps"` alanı `gonderimMinFps`den OKUNMUYOR.\n'
            '       HUD\'un `minFps`i oturum-boyu en kötüdür ve ASLA yükselmez —\n'
            '       prod\'da 112 örneğin 112\'si aynı sayıyı taşımıştı.\n'
            '       Telemetri PENCERE değerini taşımak zorundadır.'
        )

    if 'gonderimHitchOrt' in props and 'hitchOrt' not in props:
        ihlal.append('`gonderimHitchOrt` var ama `hitchOrt` gönderilmiyor.')

    # 🔴 hitchOrt — Apple eşiğinin kıyaslanabilir tek alanı (2026-08-24).
    # `hitchMsPerSec` pencere MAX'ıdır; Apple'ın 5 ms/s eşiği ORTALAMA içindir.
    # Bir MAX'ı ORTALAMA eşiğiyle kıyaslamak sistematik kırmızı üretir.
    if 'hitchOrt' not in props:
        ihlal.append(
            '`hitchOrt` alanı GÖNDERİLMİYOR.\n'
            '       `hitchMsPerSec` pencere MAX\'ıdır ve Apple\'ın `5 ms/s`\n'
            '       eşiği **hitch time ratio** (ORTALAMA) içindir. Ortalama\n'
            '       alanı olmadan eşik yanlış sayıya uygulanır ve ölçüm\n'
            '       sistematik olarak "kapı kapalı" der.'
        )
    elif 'gonderimHitchTop' not in kod or 'gonderimHitchSay' not in kod:
        ihlal.append(
            '`hitchOrt` gönderiliyor ama biriktiriciler (`gonderimHitchTop` /\n'
            '       `gonderimHitchSay`) YOK — ortalama nereden geliyor?'
        )

    if 'gonderimHitchMax' not in alan_degeri('hitchMsPerSec'):
        ihlal.append(
            '`"hitchMsPerSec"` alanı `gonderimHitchMax`ten OKUNMUYOR.\n'
            '       Anlık `hitchMsPerSec` son 0,5 sn\'yi taşır; 30 sn\'deki bir\n'
            '       hitch\'in gönderim anına denk gelme olasılığı ~%2 —\n'
            '       yani hitch\'lerin ~%98\'i sessizce kaybolur.'
        )

    # ── 2. Gönderimden SONRA sıfırlama — emit çağrısının kapanışıyla
    #    fonksiyon sonu arasında iki atama olmalı.
    # 900: `yorum_maskele` yorumları BOŞLUKLA doldurur, silmez — sıfırlama
    # bloğunun önündeki gerekçe yorumu pencereyi yiyordu (400 yetmedi).
    kuyruk = kod[j:j + 900] if j > 0 else ''
    if not re.search(r'\bgonderimMinFps\s*=\s*0\b', kuyruk):
        ihlal.append(
            'Gönderimden SONRA `gonderimMinFps = 0` YOK.\n'
            '       Sıfırlama olmadan alan sessizce "oturum boyu en kötü"ye\n'
            '       döner ve ölçülen kusur (112 örnek / tek değer) geri gelir.'
        )
    if not re.search(r'\bgonderimHitchTop\s*=\s*0\b', kuyruk):
        ihlal.append(
            'Gönderimden SONRA `gonderimHitchTop = 0` YOK.\n'
            '       Sıfırlanmayan bir TOPLAM, ortalamayı "oturum boyu"na\n'
            '       çevirir — donmuş alan kusurunun ÜÇÜNCÜ doğuşu olur.'
        )
    if not re.search(r'\bgonderimHitchMax\s*=\s*0\b', kuyruk):
        ihlal.append(
            'Gönderimden SONRA `gonderimHitchMax = 0` YOK.\n'
            '       Aynı sınıf: pencere birikimi taşarsa hitch bir daha düşmez.'
        )

    # ── 3. start() ve stop() da pencere alanlarını sıfırlamalı
    for imza in ('func start(', 'func stop('):
        i2 = kod.find(imza)
        if i2 < 0:
            ihlal.append(f'`{imza})` bulunamadı — yaşam döngüsü değişmiş.')
            continue
        j2 = kod.find('\n    }', i2)
        govde = kod[i2:j2] if j2 > i2 else ''
        eksik = [a for a in ('gonderimMinFps', 'gonderimHitchMax',
                             'gonderimHitchTop', 'gonderimHitchSay')
                 if not re.search(rf'\b{a}\s*=\s*0\b', govde)]
        if eksik:
            ihlal.append(
                f'`{imza})` gövdesinde sıfırlanmayan pencere alanı: {", ".join(eksik)}.\n'
                '       Arka plandan dönen seans önceki seansın en kötüsünü\n'
                '       miras alır ve ilk örnek yalan söyler.'
            )

    if ihlal:
        print('🔴 PENCERE SIFIRLAMA KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ PENCERE SIFIRLAMA TEMİZ '
          '(minFps+hitch pencereden okunuyor · gönderim sonrası sıfırlanıyor · '
          'start/stop temiz)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
