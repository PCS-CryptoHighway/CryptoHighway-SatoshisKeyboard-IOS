#!/usr/bin/env python3
"""
ÖLÜ BAĞ NÖBETİ — "yazılmış ama bağlanmamış" sınıfı (2026-08-24)

═══ KAPATILAN KUSUR AİLESİ ═══════════════════════════════════════════════════
Ryu Effect'in 22 initiative'i koda karşı ölçüldüğünde tek bir kusur AİLESİ
çıktı ve üç ayrı yerde aynı şekle sahipti:

    Kod yazıldı. Yorum onu vaat ediyor. Bağ hiç kurulmadı.

| Ne | Ölçüm |
|---|---|
| `ComboTier.fillGradient`            | repoda 1 isabet = kendi tanımı, sıfır okuyucu |
| `IdentityTitleNameplate.earned:`    | hiçbir çağrıda geçilmiyor → dosyanın kendi
|                                     | başlığı "brandGold YALNIZ 5/5" diyor, kod
|                                     | asla altın vermiyordu |
| `DoctrineAtmosphere(intensity:)`    | 87 çağrının 85'i geçirmiyor (%2,3 kullanım) |

Bu KATMAN 0.5.A'nın 2. ağırlığıdır (iddia doğruluğu) ve 1. ağırlığın (sessiz
kayıp) kardeşidir: **hiçbir test kırılmaz, hiçbir ekran hata vermez, derleyici
susar** — yalnız oyuncu vaat edileni görmez. Ve yorum kodu taklit ettiği için
sonraki okuyucu özelliğin ÇALIŞTIĞINI sanır.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
Bu nöbet, bu turda BİLİNEN üç kalemi izler ve durumlarının sessizce
değişmesini engeller:

  1. `fillGradient` çağrısız KALMALI **ve** mühür yorumunu TAŞIMALI.
     · Biri bağlarsa (okuyucu doğarsa) → KIRMIZI: Reader'ın iki kez verdiği
       "$+5 tek dil" kararı ters çevrilmiş olur.
     · Biri mührü silerse → KIRMIZI: ölü kod gerekçesiz kalır ve bir sonraki
       temizlik turunda silinir; `cb78345` onu tam da korunduğu için
       diriltebilmişti.
  2. `IdentityTitleNameplate` her çağrısında `earned:` GEÇİLMELİ.
     Yeni bir çağrı yeri parametresiz doğarsa → KIRMIZI (altın yolu yine ölür).
  3. `triggerTierFlash` `EffectsSettings.flashesOn` kapısını TAŞIMALI.
     Tam-ekran flash oyuncunun Graphics tercihini atlayamaz.

⚠ KAPSAM DÜRÜSTLÜĞÜ: bu nöbet GENEL bir "ölü kod dedektörü" DEĞİLDİR — Swift'te
bir üyenin okuyucusunu statik olarak saymak güvenilir değil (protokol uyumu,
KeyPath, dinamik dispatch). Ölçülen üç kalemi çivi ler, fazlasını iddia etmez.
Bir sonraki "yazılmış ama bağlanmamış" bulgusu buraya EKLENİR.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LFA_PLAY = KOK / 'CryptoHighway/View/Main/Game/LFAPlayView.swift'
NAMEPLATE = KOK / 'CryptoHighway/NewComponents/Common/IdentityTitleNameplate.swift'
OMEGA_HOST = KOK / 'CryptoHighway/Components/LFAGame/LFAOmegatsuResultHost.swift'
KAYNAK = KOK / 'CryptoHighway'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def swift_dosyalari() -> list[Path]:
    return sorted(p for p in KAYNAK.rglob('*.swift') if 'build' not in p.parts)


def main() -> int:
    for p in (LFA_PLAY, NAMEPLATE, OMEGA_HOST):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    dosyalar = swift_dosyalari()
    # 🔴 VAKUM KORUMASI — tarama gerçekten koştu mu?
    if len(dosyalar) < 300:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {len(dosyalar)} .swift bulundu '
              '(beklenen 500+) — tarama kökü kaymış')
        return 1

    ihlal: list[str] = []

    # ── 1. `fillGradient`: çağrısız KALMALI + mühür TAŞIMALI
    lfa_ham = io.open(LFA_PLAY, encoding='utf-8').read()
    if 'MÜHÜRLÜ ÜYE' not in lfa_ham or 'fillGradient' not in lfa_ham:
        ihlal.append(
            '`fillGradient` MÜHRÜ YOK (`MÜHÜRLÜ ÜYE` yorumu kayıp).\n'
            '       Mühürsüz ölü kod gerekçesiz kalır ve bir sonraki temizlik\n'
            '       turunda silinir. `cb78345` bu kodu tam da KORUNDUĞU için\n'
            '       iki ay sonra bedavaya diriltebilmişti.'
        )
    okuyucu = 0
    for p in dosyalar:
        kod = yorum_maskele(io.open(p, encoding='utf-8').read())
        okuyucu += len(re.findall(r'\.fillGradient\b', kod))
    if okuyucu > 0:
        ihlal.append(
            f'`fillGradient` ARTIK OKUNUYOR ({okuyucu} isabet) — bağ kurulmuş.\n'
            '       Bu, Reader\'ın İKİ KEZ verdiği kararı ters çevirir:\n'
            '       `72a5459` (2026-05-05, doğumundan 9 dk sonra ret) ve\n'
            '       `155eb50` (2026-07-24, "her şey $+5 dili, istisna yok").\n'
            '       Bağlamak isteniyorsa ÖN KOŞUL: "tek dil" kararı geri alınmalı.'
        )

    # ── 2. `IdentityTitleNameplate` her çağrısında `earned:` geçilmeli
    eksik_cagri: list[str] = []
    for p in dosyalar:
        if p.name == 'IdentityTitleNameplate.swift':
            continue  # tanımın kendisi
        kod = yorum_maskele(io.open(p, encoding='utf-8').read())
        # Çağrı gövdesini kabaca yakala: `IdentityTitleNameplate(` ... `)`
        for m in re.finditer(r'IdentityTitleNameplate\s*\(', kod):
            bas = m.end()
            derinlik, i = 1, bas
            while i < len(kod) and derinlik > 0:
                if kod[i] == '(':
                    derinlik += 1
                elif kod[i] == ')':
                    derinlik -= 1
                i += 1
            arg = kod[bas:i - 1]
            if 'earned:' not in arg:
                satir = kod[:m.start()].count('\n') + 1
                eksik_cagri.append(f'{p.name}:{satir}')
    if eksik_cagri:
        ihlal.append(
            '`IdentityTitleNameplate` çağrısında `earned:` GEÇİLMİYOR: '
            + ', '.join(eksik_cagri) + '\n'
            '       Varsayılan `false` ⇒ 5/5 set tamamlayan oyuncu da yalnız\n'
            '       doktrin accent\'i görür. Bileşenin KENDİ dosya başlığı\n'
            '       "brandGold YALNIZ 5/5 set-complete" diye vaat ediyor —\n'
            '       parametre geçilmezse o vaat karşılıksız kalır.\n'
            '       Kanonik helper: `IdentitySet.isComplete(in:)`.'
        )

    # ── 3. `triggerTierFlash` grafik ayarı kapısını taşımalı
    omega = yorum_maskele(io.open(OMEGA_HOST, encoding='utf-8').read())
    i = omega.find('private func triggerTierFlash')
    j = omega.find('\n    }', i) if i >= 0 else -1
    govde = omega[i:j] if i >= 0 and j > i else ''
    if not govde:
        ihlal.append('`triggerTierFlash` gövdesi ayrıştırılamadı — desen kaymış')
    elif 'EffectsSettings.flashesOn' not in govde:
        ihlal.append(
            '`triggerTierFlash` `EffectsSettings.flashesOn` kapısını TAŞIMIYOR.\n'
            '       Tam-ekran flash oyuncunun Graphics tercihini atlar.\n'
            '       Depodaki diğer tam-ekran flash\'ların hepsi bu kapıyla\n'
            '       korunuyor (ItemDropPopup · PnLCelebrationOverlay ·\n'
            '       AchievementCelebrationOverlay).'
        )

    if ihlal:
        print('🔴 ÖLÜ BAĞ NÖBETİ KIRMIZI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ ÖLÜ BAĞ TEMİZ ({len(dosyalar)} dosya tarandı · '
          'fillGradient mühürlü+çağrısız · earned: her çağrıda · flash kapılı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
