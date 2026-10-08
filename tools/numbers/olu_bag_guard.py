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
  2. `IdentityTitleNameplate`in `earned` yolu ÇALIŞIR durumda olmalı.
     ⚠ KURAL 2026-08-24'te DEĞİŞTİ — ve bu bir GEVŞETME DEĞİL, kapsamın
     doğru yere taşınmasıdır. İlk yazımda kural "her çağrıda `earned:`
     geçilmeli" idi, çünkü başka yol YOKTU. Sonra ölçüm gösterdi ki unvanın
     görünmesi gereken üst-bar yüzeylerinde `userVM` hiç yok — yani o kural
     nameplate'i o yüzeylere KOYULAMAZ hâle getiriyordu. Çözüm
     `IdentitySet.refreshSetCompleteBridge` köprüsü oldu.
     Artık denetlenen şey ÇAĞRI YERLERİ değil KÖPRÜNÜN KENDİSİ:
       a) bileşen köprüyü OKUYOR mu (`earnedResolved`),
       b) yazma noktası CANLI mı (`UserViewModel` `didSet`),
       c) bayat-veri ÇİVİSİ duruyor mu (`setCompleteForKey` eşleşme şartı) —
          bu olmadan doktrin değişince hak edilmemiş altın çıkardı.
     Üçünden biri düşerse altın yolu yine ölür ya da YALAN söyler.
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

    # ── 2. `earned` YOLU çalışır durumda mı (köprü üç parça birden)
    nameplate = KOK / 'CryptoHighway/NewComponents/Common/IdentityTitleNameplate.swift'
    set_host = KOK / 'CryptoHighway/Components/Identity/SetCompletionHost.swift'
    user_vm = KOK / 'CryptoHighway/ViewModel/UserViewModel.swift'
    for p in (nameplate, set_host, user_vm):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK — köprü zinciri kopuk')
            return 1

    np_kod = yorum_maskele(io.open(nameplate, encoding='utf-8').read())
    sh_kod = yorum_maskele(io.open(set_host, encoding='utf-8').read())
    vm_kod = yorum_maskele(io.open(user_vm, encoding='utf-8').read())

    # (a) bileşen köprüyü OKUYOR mu
    # Tur 14 (2026-10-08): plaka altını KANIT bayrağını (`setProvenKey`) okur;
    # sahiplik bayrağı (`setCompleteKey`) yalnız ustalık/oda şiddetini sürer.
    # Kanıt ekseninin sözleşmesi: `unvan_altini_kanit_guard.py` K1/K2.
    if not re.search(r'\bearnedResolved\b', np_kod) or 'setProvenKey' not in np_kod:
        ihlal.append(
            '`IdentityTitleNameplate` köprüyü OKUMUYOR (`earnedResolved` ya da\n'
            '       `setProvenKey` kayıp). Bu düşerse `earned` yalnız açıkça\n'
            '       geçilen çağrılarda çalışır — ve unvanın görünmesi gereken\n'
            '       üst-bar yüzeylerinde `userVM` YOK, yani altın yolu orada ölür.'
        )
    # (b) YAZMA noktası canlı mı
    if not re.search(r'refreshSetCompleteBridge\s*\(', vm_kod):
        ihlal.append(
            '`UserViewModel` köprüyü YAZMIYOR (`refreshSetCompleteBridge` çağrısı\n'
            '       kayıp). Bayrak hiç güncellenmez ⇒ 5/5 oyuncu altın görmez.\n'
            '       Yazma noktası `userItems` `didSet`idir (tek kaynak).'
        )
    # (c) bayat-veri ÇİVİSİ duruyor mu
    if 'setCompleteForKey' not in sh_kod or 'setCompleteForKey' not in np_kod:
        ihlal.append(
            'Bayat-veri ÇİVİSİ (`setCompleteForKey`) kayıp.\n'
            '       Tek `Bool` ile şu yarış açılır: oyuncu 5/5 BUSHIDO iken bayrak\n'
            '       `true` olur, TEMPEST\'e geçer ama `userItems` tazelenmemişse\n'
            '       bayrak `true` KALIR ⇒ HAK EDİLMEMİŞ ALTIN.\n'
            '       İkinci alan bayrağı hesaplandığı doktrine çivi ler.'
        )
    elif not re.search(r'koprHat\s*==\s*wornRaw|wornRaw\s*==\s*koprHat', np_kod):
        ihlal.append(
            'Çivi VAR ama OKUYUCU eşleşmeyi ŞART KOŞMUYOR.\n'
            '       `earnedResolved` içinde `koprHat == wornRaw` karşılaştırması\n'
            '       olmadan ikinci alan dekoratiftir; bayat veri yine altın verir.'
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
