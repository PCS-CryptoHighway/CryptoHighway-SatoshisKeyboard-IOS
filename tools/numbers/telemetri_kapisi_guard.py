#!/usr/bin/env python3
"""
TELEMETRİ KAPISI NÖBETİ — gönderilen alan KABUL EDİLİYOR mu (2026-08-24)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`perf_sample` olayına `ekran` alanı eklendi, build geçti, Release cihaza
kuruldu, oyuncu oynadı — ve prod'da **44 örneğin 44'ünde alan YOKTU**.

Sebep: `FunnelTelemetry` her prop'u `AuthTelemetry.acceptToken`dan geçirir:

    · en fazla 32 karakter
    · yalnız [a-zA-Z0-9._-:]
    · nokta içeren ve 24 karakterden uzun olan REDDEDİLİR

Gönderilen değer `String(describing: Screen)` çıktısıydı:
`profile(context: CryptoHighway.PageContext.main)` — BOŞLUK ve PARANTEZ
taşıyor. Kapı onu **sessizce düşürdü**: kırpmadı, hata vermedi, log yazmadı.
Çift hiç yazılmadı ve ölçüm "adres yok" diye okundu.

⇒ **Bir alanı GÖNDERMEK, karşı tarafın onu KABUL ETTİĞİ anlamına gelmez.**
Ve sessiz düşürme, hiç göndermemekle AYNI ŞEKLE sahiptir.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `acceptToken` kuralı DEĞİŞMEDİ (nöbetin dayandığı sözleşme)
  2. Telemetriye giden SABİT anahtarların hepsi kapıdan geçiyor
  3. `perfEkranAdi` çıktısı kapı kuralına uyacak biçimde ÜRETİLİYOR
     (uzunluk kırpması + karakter süzmesi kodda VAR)

⚠ KAPSAM SINIRI: değerlerin ÇOĞU çalışma zamanında üretilir; bu nöbet
onları göremez. Gördüğü şey, kaynakta SABİT yazılmış anahtarlar ve
üretici fonksiyonun kendi garantisidir. Yazılıdır ki "temiz" çıktısı
olduğundan fazlasını iddia etmesin.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AUTH = KOK / 'CryptoHighway/Service/AuthTelemetry.swift'
HUD = KOK / 'CryptoHighway/Components/Settings/FPSCounterHUD.swift'
ROUTER = KOK / 'CryptoHighway/Routing/MainFlowRouter.swift'

# `acceptToken`in kaynaktaki kuralı — nöbet bunu AYNADAN okur, kopyalamaz.
IZINLI = re.compile(r'^[A-Za-z0-9._:-]+$')


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def kapidan_gecer(t: str) -> bool:
    """`AuthTelemetry.acceptToken` kuralının birebir karşılığı."""
    if not t or len(t) > 32:
        return False
    if not IZINLI.match(t):
        return False
    if '.' in t and len(t) > 24:
        return False
    return True


def main() -> int:
    for p in (AUTH, HUD, ROUTER):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    auth = yorum_maskele(io.open(AUTH, encoding='utf-8').read())
    hud = yorum_maskele(io.open(HUD, encoding='utf-8').read())
    router = yorum_maskele(io.open(ROUTER, encoding='utf-8').read())

    ihlal: list[str] = []

    # ── 1. Kapının kuralı değişmedi mi (nöbetin dayanağı)
    if 'func acceptToken' not in auth:
        ihlal.append('`acceptToken` BULUNAMADI — bu nöbetin dayandığı sözleşme kayboldu.')
    else:
        if 'raw.count <= 32' not in auth:
            ihlal.append('`acceptToken` uzunluk sınırı DEĞİŞTİ — nöbetin aynası bayatladı.\n'
                         '       Kural değiştiyse bu dosyadaki `kapidan_gecer` de güncellenmeli.')
        if 'CharacterSet.alphanumerics' not in auth:
            ihlal.append('`acceptToken` karakter kümesi DEĞİŞTİ — ayna bayatladı.')

    # ── 2. perf_sample'ın SABİT anahtarları kapıdan geçiyor mu
    i = hud.find('.perfSample')
    if i < 0:
        ihlal.append('`perfSample` gönderimi BULUNAMADI — ölçüm hattı koptu.')
    else:
        blok = hud[i:i + 900]
        anahtarlar = re.findall(r'"([^"]+)"\s*:', blok)
        if not anahtarlar:
            ihlal.append('`perfSample` props bloğunda hiç anahtar bulunamadı — desen değişmiş.')
        for a in anahtarlar:
            if not kapidan_gecer(a):
                ihlal.append(
                    f'ANAHTAR KAPIDAN GEÇMEZ: "{a}"\n'
                    '       `acceptToken` onu SESSİZCE düşürür — alan hiç ulaşmaz ve\n'
                    '       ölçüm "veri yok" diye okunur. Sessiz düşürme, hiç\n'
                    '       göndermemekle AYNI ŞEKLE sahiptir.'
                )

    # ── 3. Ekran adı üreticisi kapı kuralına göre ÜRETİYOR mu
    j = router.find('static func perfEkranAdi')
    if j < 0:
        ihlal.append(
            '`perfEkranAdi` BULUNAMADI.\n'
            '       Ham `String(describing: Screen)` gönderilirse kapı onu düşürür:\n'
            '       çıktı boşluk ve parantez taşır (`profile(context: …)`).'
        )
    else:
        govde = router[j:j + 900]
        if '.prefix(' not in govde:
            ihlal.append('`perfEkranAdi` uzunluk KIRPMIYOR — 32 karakteri aşan ad düşürülür.')
        if 'isLetter' not in govde and 'isNumber' not in govde:
            ihlal.append('`perfEkranAdi` karakter SÜZMÜYOR — parantez/boşluk kapıdan geçmez.')

    if ihlal:
        print('🔴 TELEMETRİ KAPISI KIRILDI — alan gönderiliyor ama ULAŞMIYOR:')
        for x in ihlal:
            print(f'   ✕ {x}')
        print('   ⚠ `acceptToken` uymayan çifti kırpmaz, log yazmaz, hata vermez —')
        print('     SESSİZCE düşürür. Ölçüm o zaman "veri yok" der ve yanlış teşhis doğar.')
        return 1

    print('✅ TELEMETRİ KAPISI TEMİZ (kural aynası · perf_sample anahtarları · ekran üreticisi)')
    print('   ⓘ KAPSAM: yalnız kaynakta SABİT yazılı anahtarlar ve üreticinin kendi'
          ' garantisi; çalışma zamanı değerleri görülmez.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
