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

═══ İKİNCİ KUSUR (2026-09-11) — NÖBETİN KÖR YARISI ══════════════════════════
Bu nöbet ANAHTARLARI sınıyordu, DEĞERLERİ değil; kapsam notu da bunu
yazıyordu. Kusur tam o kör yarıdan geçti: `hitchNerede` anahtarı kusursuzdu,
DEĞERİ `"tab.ev=412/3·kok=88/1"` kapıya takıldı. Prod'da 500 örneğin 491'inde
alan hiç yoktu, kalan dokuzunun da değeri `"yok"`tu — yani alan YALNIZ
takılma OLMADIĞINDA görünüyordu. Bir aracın başarısızlığı başarısıyla aynı
şekle sahipti.

⇒ Yeni yasa (2b): props bloğundaki HER DİZE SABİTİ izinli kümeden olmalı.
  Tek muafiyet `String(format:)`in biçim dizesi — o bir değer değil kalıptır.

⚠ KAPSAM SINIRI: çalışma zamanında üretilen değerlerin İÇERİĞİ hâlâ
görülemez (bir değişkenin ne taşıdığı derlemeden önce bilinemez). Görülen
şey: sabit anahtarlar, sabit değer parçaları ve üreticilerin kendi
garantisi. Yazılıdır ki "temiz" çıktısı olduğundan fazlasını iddia etmesin.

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
    # ⚠ ÇIPA 2026-09-11'de taşındı: adres yüzey başına anahtar ürettiği için
    # props artık sözlük literali değil, önce kurulan bir `var`. Blok
    # `var props`ta başlar, `emit(.perfSample…)` çağrısında biter.
    i = hud.find('var props: [String: String] = [')
    j = hud.find('FunnelTelemetry.shared.emit(.perfSample', i) if i >= 0 else -1
    if i < 0 or j <= i:
        ihlal.append('`perfSample` props bloğu BULUNAMADI — ölçüm hattı koptu ya da desen değişti.')
        blok = ''
    else:
        blok = hud[i:j]
        anahtarlar = re.findall(r'"([^"]+)"\s*:', blok)
        # Birleştirilerek kurulan anahtarlar da sayılır: props["hn" + harf] = …
        for parca in re.findall(r'props\[([^\]]+)\]', blok):
            anahtarlar += re.findall(r'"([^"]*)"', parca)
        if len(anahtarlar) < 5:
            ihlal.append('`perfSample` props bloğunda anahtar sayısı beklenenden az '
                         f'({len(anahtarlar)}) — desen değişmiş, nöbet ölçemiyor.')
        for a in anahtarlar:
            if not kapidan_gecer(a):
                ihlal.append(
                    f'ANAHTAR KAPIDAN GEÇMEZ: "{a}"\n'
                    '       `acceptToken` onu SESSİZCE düşürür — alan hiç ulaşmaz ve\n'
                    '       ölçüm "veri yok" diye okunur. Sessiz düşürme, hiç\n'
                    '       göndermemekle AYNI ŞEKLE sahiptir.'
                )

    # ── 2b. 🔴 DEĞERLER de kapıdan geçmeli (2026-09-11 · NÖBETİN KÖR YARISI)
    # Bu yarı YOKTU ve kusur tam buradan geçti: anahtar kusursuzdu, DEĞER
    # ("tab.ev=412/3·kok=88/1") kapıya takıldı; prod'da 500 örneğin 491'inde
    # alan hiç görünmedi ve dokuzunun da değeri "yok"tu. Yani alan YALNIZ
    # takılma OLMADIĞINDA görünüyordu — aracın başarısızlığı başarısıyla aynı
    # şekle sahipti.
    if blok:
        # `String(format: "…")` biçim dizesi bir DEĞER değil, değerin KALIBI:
        # "%.1f" çıktısı "12.3"tür ve kapıdan geçer. Tek muafiyet budur.
        taranan = re.sub(r'String\(format:\s*"[^"]*"', 'String(format: "f"', blok)
        for sabit in re.findall(r'"([^"]*)"', taranan):
            if sabit and not IZINLI.match(sabit):
                ihlal.append(
                    f'DEĞER KAPIDAN GEÇMEZ: "{sabit[:48]}"\n'
                    '       İzinli küme [A-Za-z0-9._:-] dışında karakter var. Paketlenmiş\n'
                    "       adres ('·' '=' '/' ile birleştirme) ya da kaçak enterpolasyon\n"
                    '       `acceptToken` tarafından SESSİZCE düşürülür.'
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

    print('✅ TELEMETRİ KAPISI TEMİZ (kural aynası · anahtarlar · DEĞERLER · ekran üreticisi)')
    print('   ⓘ KAPSAM: kaynakta SABİT yazılı anahtarlar ve değer parçaları + üreticinin'
          ' kendi garantisi; bir değişkenin ÇALIŞMA ZAMANINDA ne taşıdığı görülmez.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
