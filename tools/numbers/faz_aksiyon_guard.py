#!/usr/bin/env python3
"""
BOSS FAZI AKSİYON NÖBETİ — K-LFA-1 (2026-08-24)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Omegatsu (boss) fazında HER dokunuş `.onegetsu` olarak gönderiliyordu ve
Onegetsu **1.000.000 P1X** ister. Zincir prod'a karşı ölçüldü:

    iOS  recordOmegatsuTap → sendRaw(.onegetsu)
      → lfa.service     P1X yetmez → REDDET
        → lfa.socket    reddedileni `return` eder, Redis'e HİÇ girmez
          → lfa.redis   `scoreBN += 1n`      çalışmaz → skor  ≈ 0
          → lfa.redis   `apsHistory.push()`  çalışmaz → peak_aps = 0 → MR = 0

**Prod ölçümü (43 oyuncu, 2026-08-24): medyan P1X = 3.000.**
Yani oyuncuların **%88'i** oyunun ZİRVE anında tek bir aksiyon bile
kaydettiremiyor, üstüne `lfa:action_rejected` toast yağmuru alıyordu.

Reader'ın iki ayrı şikâyeti bunun aynısıydı ve yıllarca "his" sanıldı:
  · *"hiçbir buton istenilen gibi çalışmıyor"*
  · *"verdiği skor da bozuk, mr sistemi de bozuk"*

Hiçbir test kırılmadı, hiçbir ekran hata vermedi. Sessiz kayıp: oyuncu
oynadı, kazandığını sandı, sunucu hiçbir şey yazmadı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
K-LFA-1 (Reader kararı, 2026-08-14): Onegetsu faz içinde **SEÇENEKTİR** —
yasak değil, otomatik da değil. Sağ bölge Onegetsu · orta Normal · swipe Dash.

Bu nöbet üç şeyi birden tutar:
  1. `recordOmegatsuTap` KOŞULSUZ `.onegetsu` göndermez.
  2. Aksiyon seçimi bir BÖLGE okumasına bağlıdır (`onegetsu:` parametresi).
  3. Overlay o parametreyi gerçekten BESLER (`onTapAt` bağlı).

3'süz 1-2 anlamsızdır: parametre eklenip her zaman `true` geçilirse kusur
aynen yaşar ve kod "düzeltilmiş" görünür.

⚠ KAPSAM SINIRI: bu nöbet KODUN ŞEKLİNİ ölçer, çalışma zamanını değil.
Bölge eşiğinin (2/3) doğru yerde olup olmadığını söyleyemez — onu ancak
cihazda bir oyuncu söyler. Yazılıdır ki "temiz" çıktısı olduğundan
fazlasını iddia etmesin.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
STORE = KOK / 'CryptoHighway/Model/LFAStore.swift'
OVERLAY = KOK / 'CryptoHighway/Components/Signal/OnegetsuOverlay.swift'
TOUCH = KOK / 'CryptoHighway/NewComponents/Common/MultiTouchTapView.swift'


def yorum_maskele(s: str) -> str:
    """Yorumlar koddan sayılmaz — bu depoda bir nöbet daha önce kendi mühür
    yorumunu gerçek kod sanmıştı."""
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def govde(s: str, imza: str) -> str:
    """Fonksiyonun GERÇEK gövdesi — bir sonraki `func` tanımına kadar.

    🔴 İlk yazım sabit 1800 karakter alıyordu ve komşu fonksiyonları da
    kapsıyordu: `sendOnegetsu` (sağ tuş, faz DIŞI ve TAMAMEN MEŞRU) içindeki
    `sendRaw(.onegetsu)` bu pencereye düşüyor ve nöbet YANLIŞ POZİTİF
    veriyordu. Bir kapı, kuralın kendisini uygulayan kodu cezalandırıyorsa
    yanlış şeye çapalanmıştır."""
    i = s.find(imza)
    if i < 0:
        return ''
    j = s.find('\n    func ', i + len(imza))
    return s[i:j] if j > 0 else s[i:]


def main() -> int:
    for p in (STORE, OVERLAY, TOUCH):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK — dosya taşınmış olabilir')
            return 1

    store = yorum_maskele(io.open(STORE, encoding='utf-8').read())
    overlay = yorum_maskele(io.open(OVERLAY, encoding='utf-8').read())
    touch = yorum_maskele(io.open(TOUCH, encoding='utf-8').read())

    # 🔴 VAKUM: maskeleme her şeyi silmiş olabilir.
    if 'recordOmegatsuTap' not in store or len(overlay.strip()) < 400:
        print('🔴 ÖLÇÜLEMEDİ: maskeleme sonrası gövde boş/şüpheli — desen değişmiş')
        return 1

    ihlal: list[str] = []

    # ── 1. Aksiyon seçilebilir mi
    g = govde(store, 'func recordOmegatsuTap')
    if not g:
        ihlal.append('`recordOmegatsuTap` BULUNAMADI — faz dokunuşu artık nerede?')
    else:
        if not re.search(r'func\s+recordOmegatsuTap\s*\(\s*onegetsu\s*:', g):
            ihlal.append('`recordOmegatsuTap` BÖLGE PARAMETRESİ TAŞIMIYOR.\n'
                         '       Faz içindeki her dokunuş yine Onegetsu olur ve\n'
                         '       oyuncuların %88\'i onu ödeyemez → skor ve MR SIFIR.')
        if re.search(r'sendRaw\(\s*\.onegetsu\s*\)', g):
            ihlal.append('`recordOmegatsuTap` KOŞULSUZ `.onegetsu` gönderiyor.\n'
                         '       K-LFA-1: Onegetsu faz içinde SEÇENEKTİR, otomatik DEĞİL.')
        if not re.search(r'sendRaw\(\s*onegetsu\s*\?\s*\.onegetsu\s*:\s*\.normal\s*\)', g):
            ihlal.append('Aksiyon seçimi beklenen biçimde değil:\n'
                         '       `sendRaw(onegetsu ? .onegetsu : .normal)` bekleniyor.')

    # ── 2. Overlay bölgeyi OKUYOR mu
    if 'onTapAt' not in overlay:
        ihlal.append('`OnegetsuOverlay` bölge okumuyor (`onTapAt` YOK).\n'
                     '       Parametre eklenip beslenmezse kusur AYNEN yaşar ve kod\n'
                     '       "düzeltilmiş" görünür — en sinsi hâli budur.')
    else:
        # Bölge kararı gerçekten bir ORANA bağlı mı, sabit değil mi?
        if not re.search(r'onTapAt\s*:\s*\{[^}]*onegetsu\s*:\s*[^)]*[<>]=?', overlay):
            ihlal.append('`onTapAt` bağlı ama `onegetsu:` bir KARŞILAŞTIRMAYA bağlı değil.\n'
                         '       Sabit `true`/`false` geçilmesi kuralı boşa çıkarır.')

    # ── 3. Taşıyıcı gerçekten konumu iletiyor mu
    if not re.search(r'var\s+onTapAt\s*:\s*\(\(CGFloat\)\s*->\s*Void\)\?', touch):
        ihlal.append('`MultiTouchTapView.onTapAt` tanımı YOK/değişti — konum iletilmiyor.')
    else:
        # make VE update ikisinde de bağlı olmalı: yalnız make'e bağlamak,
        # SwiftUI view yeniden kurulduğunda closure'ı BAYAT bırakır.
        bagli = len(re.findall(r'\.onTapAt\s*=\s*onTapAt', touch))
        if bagli < 2:
            ihlal.append(f'`onTapAt` yalnız {bagli} yerde bağlanmış — `makeUIView` VE\n'
                         '       `updateUIView` ikisinde de gerek; yoksa closure bayatlar.')

    if ihlal:
        print('🔴 BOSS FAZI AKSİYONU KIRILDI — bu bir his kalemi DEĞİL, sessiz kayıp:')
        for x in ihlal:
            print(f'   ✕ {x}')
        print('   ⚠ Zincir: reddedilen aksiyon Redis\'e HİÇ girmez →')
        print('     `scoreBN += 1n` çalışmaz · `apsHistory.push()` çalışmaz → MR = 0.')
        print('   ⚠ Prod (2026-08-24): medyan oyuncu P1X = 3.000 · Onegetsu = 1.000.000.')
        return 1

    print('✅ BOSS FAZI AKSİYONU TEMİZ (seçilebilir · bölgeye bağlı · taşıyıcı besliyor)')
    print('   ⓘ Bu nöbet KODUN ŞEKLİNİ ölçer; bölge eşiğinin doğru yerde olduğunu'
          ' cihazda oyuncu söyler.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
