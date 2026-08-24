#!/usr/bin/env python3
"""
PRICESTORE BATCH NÖBETİ — 2026-08-24

═══ KAPATILAN BOŞLUK ═════════════════════════════════════════════════════════
`PriceStore.shared.tickers` global `@Published` sözlüğü. Her `tickers[k] = v`
ataması bir `objectWillChange` yayınıdır ve o yayını gözleyen HER view'ın
`body`'si yeniden hesaplanır — `MarketViewModel` ve `PositionsViewModel`
zincirlemesiyle 8+ view.

Ölçüm (Reader kablolu bağlantıda oynadı, `kok·orta` fazda): PS pub = 186/234/150
(30 sn'de) — saniyede ~6-8 yayın. Fix land edildi:

    var next = self.tickers
    for (symbol, price) in prices { putInto(&next, ...) }
    self.tickers = next     // TEK yayın

Aynı fiyatlar, aynı yerlerde. Piksel-diff imkânsız. Ama fix TERSİNE
alınırsa (birileri `putInto` yerine `updatePrice`i `for` içinde çağırırsa)
saniyede 6-8 yayın geri gelir ve Terminal `uzun` faz hitch 133 ms/s'ye
tırmanır. Sessiz regresyon.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. `listenToBackendPrices` içinde `self.updatePrice(` çağrısı YOK
   (fix öncesi 2 çağrı vardı; batch put'a çevrildi).
2. `PriceStore.swift` içinde `tickers[...] = ` doğrudan atama yalnızca
   `putInto` helper'ında olabilir (yardımcı yerel kopyaya yazar).
3. `updatePrice`, `manualUpdate`, `updateWithTickers` gövdelerinde
   `putInto` ⇒ `tickers = next` deseni korunmalı (her biri TEK yayın).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DOSYA = KOK / 'CryptoHighway/ViewModel/MarketVM/PriceStore.swift'
KAYNAK = KOK / 'CryptoHighway'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def blok_bul(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ''
    j = kaynak.find('\n    }\n', i)
    return kaynak[i:j] if j > i else ''


def main() -> int:
    if not DOSYA.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {DOSYA.name} YOK')
        return 1

    ham = io.open(DOSYA, encoding='utf-8').read()
    kod = yorum_maskele(ham)

    # 🔴 VAKUM
    if 'listenToBackendPrices' not in kod or 'putInto' not in kod:
        print('🔴 ÖLÇÜLEMEDİ: `listenToBackendPrices` ya da `putInto` yok — '
              'desen kaymış (fix geri alınmış olabilir)')
        return 1

    ihlal: list[str] = []

    # ── 1. `listenToBackendPrices` gövdesinde `self.updatePrice(` YASAK
    listen_govde = blok_bul(kod, 'private func listenToBackendPrices()')
    if not listen_govde:
        print('🔴 ÖLÇÜLEMEDİ: listenToBackendPrices gövdesi ayrıştırılamadı')
        return 1
    if re.search(r'\bself\.updatePrice\s*\(', listen_govde):
        ihlal.append(
            'listenToBackendPrices `self.updatePrice(` çağırıyor — '
            'batch fix TERSİNE ALINDI. Sonuç: mesaj başına 2N yayın geri geldi, '
            'Terminal hitch 133 ms/s\'ye tırmanır.\n'
            '       Doğrusu: `putInto(&next, ...)` + son satırda `self.tickers = next`.'
        )

    # ── 2. Dosya-genel `tickers[` atama sayısı: yalnız `putInto` içinde olmalı
    #    Sayım: `tickers[...] = ` deseni + `dict[...] = ` deseni (putInto param adı).
    tickers_ata = len(re.findall(r'\btickers\[[^\]]+\]\s*=', kod))
    if tickers_ata > 0:
        ihlal.append(
            f'`tickers[k] = v` doğrudan ataması **{tickers_ata}** yerde — '
            'batch invariant kırık.\n'
            '       Sözlüğe atama yalnız `putInto` helper\'ının YEREL kopyasına '
            'yapılır; sonra `self.tickers = next` TEK yayınla uygulanır.'
        )

    # ── 3. `self.tickers = ` deseni gövde-toplu atamalar (dış API korunumu)
    tam_atama = len(re.findall(r'\bself\.tickers\s*=\b|\btickers\s*=\s*next\b', kod))
    if tam_atama < 3:
        ihlal.append(
            f'`self.tickers = next` tam ataması yalnız **{tam_atama}** yerde — '
            'beklenen ≥3 (listenToBackendPrices + updatePrice + updateWithTickers).\n'
            '       Bir çağrı yeri batch\'siz güncelleme yapıyor olabilir.'
        )

    # ── 4. `yayinSayaci &+= 1` deseni — ölçüm zinciri (fix'in etkisini
    #    perf_sample.priceStorePub üzerinden okur). `&+= 1` YERİNE `+= 1`
    #    da yanlış: Int64 sınırında (2 ay canlıda ~10^11 yayın) overflow
    #    hatası verebilir. Batch sonrası çok daha güvenli sayı ama sınır
    #    korunur.
    if not re.search(r'\byayinSayaci\s*&\+=\s*1\b', kod):
        ihlal.append(
            '`yayinSayaci &+= 1` deseni YOK — ölçüm zinciri kırık ya da '
            'overflow-güvenli olmayan `+= 1` kullanılmış. FpsTracker '
            '`perf_sample.priceStorePub` alanını üretemez ve fix\'in '
            'etkisi ölçülemez.'
        )

    # ── 5. Döngü içinden tekil `updatePrice` — batch'in ikiz kusuru
    dosyalar = sorted(x for x in KAYNAK.rglob('*.swift') if 'build' not in x.parts)
    # 🔴 VAKUM: tarama gerçekten koştu mu?
    if len(dosyalar) < 300:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {len(dosyalar)} .swift bulundu (beklenen 500+)')
        return 1
    for p2 in dosyalar:
        if p2.name == 'PriceStore.swift':
            continue  # tanımın kendisi ve dış API
        kod2 = yorum_maskele(io.open(p2, encoding='utf-8').read())
        if '.updatePrice(' not in kod2:
            continue
        sat = kod2.split('\n')
        for i, l in enumerate(sat):
            if '.updatePrice(' not in l:
                continue
            # 🔴 PENCERE + GİRİNTİ (2026-08-24, M5 mutasyonu KAÇTIKTAN sonra
            # düzeltildi). İlk yazım 12 satır geriye bakıyordu ve mutasyon
            # sığmadı: araya giren 14 satırlık gerekçe yorumu `for` satırını
            # pencerenin dışına itmişti. Yorumlar maskelenir ama SATIR SAYISI
            # korunur — yani bir yorum, bir nöbeti kör edebilir.
            # Şimdi 40 satır bakılıyor VE girinti karşılaştırılıyor: çağrı
            # satırı `for`dan DAHA İÇERİDEYSE gerçekten gövdesindedir.
            # (Yalnız pencereyi büyütmek yalancı-pozitif üretirdi.)
            benim_girinti = len(l) - len(l.lstrip())
            icinde = False
            for j in range(i - 1, max(-1, i - 41), -1):
                onceki_satir = sat[j]
                if not re.search(r'\bfor\s+\w+\s+in\b|\.forEach\s*\{', onceki_satir):
                    continue
                dis_girinti = len(onceki_satir) - len(onceki_satir.lstrip())
                if benim_girinti > dis_girinti:
                    icinde = True
                break
            if icinde:
                ihlal.append(
                    f'{p2.name}:{i + 1} — DÖNGÜ İÇİNDEN `updatePrice` çağrılıyor.\n'
                    '       Her çağrı ayrı bir `objectWillChange` yayınıdır; N coin\n'
                    '       için N yayın, hepsi tek senkron blokta ⇒ hitch patlaması.\n'
                    '       Toplu yazım için `PriceStore.applyBatch` kullanılır.'
                )

    if ihlal:
        print('🔴 PRICESTORE BATCH KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ PRICESTORE BATCH TEMİZ ('
          f'listen batch\'li · '
          f'{tam_atama} tam atama · yayın sayacı canlı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
