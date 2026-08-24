#!/usr/bin/env python3
"""
DOKTRİN SESİ NÖBETİ — zirvede göz ve kulak aynı şeyi söylesin (2026-08-24)

═══ KAPATILAN AYRIŞMA ════════════════════════════════════════════════════════
`.massive` kâr kutlamasında (RealizePop — bu oyunun kanonik feedback dili)
ekrana kuşanılı doktrinin **unvan damgası** basılıyordu:

    titleStamp: (isProfit && mag == .massive) ? worn?.title : nil

…ama ses merdiveni jenerik kalıyordu:

    case .massive: SFXManager.shared.play(.rare, haptic: .heavy)

Yani oyunun EN YÜKSEK anında **göz kimliği görüyor, kulak duymuyordu**.
Aynı anın iki duyusu iki farklı şey söylüyordu — [[feedback-ikiz-ekran]]ın
duyular arası hâli. Ve bu, Ryu #22 (`DoctrineVoice`) ölçümünün bu yüzeydeki
karşılığıydı: *"Victory bağlamı gerçek ses taşımıyor, yalnız unvan damgası."*

Emsal aynı ailede zaten kapatılmıştı: ÖLÜ BAĞLAR dalgasında MUGETSU kapısı
`worn?.sting ?? ActionSound.mantra` fallback'iyle beceriye bağlanmıştı.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
1. `doctrineSting` ve `titleStamp` **AYNI KOŞULDAN** doğmalı — her iki
   kurucuda da.
   Bağ koşula değil, koşulun KENDİSİNE bağlıdır: damga varsa ses de vardır,
   yoksa ikisi birden yoktur. Biri gevşetilirse (ör. ses `.strong`a da
   verilirse) damgasız bir anda kimlik sesi çalar — ya da tersi, damga
   kalıp ses düşer ve ayrışma GERİ GELİR.

2. `.massive` dalı `spec.doctrineSting ?? .rare` okumalı.
   · Ham `.rare`a dönerse bağ ölür (ayrışma geri gelir).
   · Fallback (`?? .rare`) düşerse KUŞANMAMIŞ oyuncu sessiz kalır —
     bugünkü sesi kaybeder. Kanon: *"kuşanmamışa kazanılmamış bir hattın
     davulu çalınmaz"* ⇒ ama kendi sesi de ELİNDEN ALINMAZ.

3. Tören ZAMANLAMASI dokunulmaz: `.massive` dalındaki `asyncAfter` gecikmesi
   ve `haptic: .heavy` korunmalı.
   `PnLCelebrationOverlay` bu deponun **kutlama altın standardıdır**
   ([[feedback-celebration-gold-standard]]); ses KAYNAĞI değişebilir,
   töreni taşıyan zamanlama değişemez.

⚠ KAPSAM DÜRÜSTLÜĞÜ: yalnız bu dosya okunur. Başka bir törene doktrin sesi
eklenirse bu nöbet onu görmez — kapsam GENİŞLETİLİR, gevşetilmez.

⚠ Nöbet yalnız KODU okur (`tools/ortak/kaynak.py`). Sebebi ölçülü: aynı gün
bir nöbet kendi açıklama yorumunu kod sanıp bir mutasyonu kaçırdı.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

HEDEF = (KOK / 'CryptoHighway' / 'Components' / 'Animations'
         / 'PnLCelebrationOverlay.swift')


def main() -> int:
    if not HEDEF.exists():
        print(f'🔴 HEDEF YOK: {HEDEF}')
        return 1

    kod = yorumsuz(HEDEF.read_text(encoding='utf-8'))
    ihlal: list = []

    # ── 1. Alan var mı
    if not re.search(r'var doctrineSting\s*:\s*ActionSound\?', kod):
        ihlal.append(
            '`doctrineSting` alanı YOK — zirvenin sesi sökülmüş.\n'
            '       Ekranda `worn.title` damgası kalır ama ses jenerik döner:\n'
            '       göz kimliği görür, kulak duymaz.'
        )

    # ── 2. İki kurucuda da damga ile AYNI koşuldan doğuyor mu
    damgalar = re.findall(r'titleStamp:\s*\(([^)]*)\)\s*\?', kod)
    sesler = re.findall(r'doctrineSting:\s*\(([^)]*)\)\s*\?', kod)
    if len(damgalar) != len(sesler):
        ihlal.append(
            f'Kurucu sayısı uyuşmuyor: `titleStamp` {len(damgalar)} yerde, '
            f'`doctrineSting` {len(sesler)} yerde.\n'
            '       Her damganın bir sesi olmalı — biri eksikse o çağrı\n'
            '       yolunda ayrışma GERİ GELİR (bu dosyada İKİ giriş\n'
            '       noktası var: PnL kurucusu + genel realizePop adapteri).'
        )
    else:
        for i, (d, s) in enumerate(zip(damgalar, sesler), 1):
            if d.replace(' ', '') != s.replace(' ', ''):
                ihlal.append(
                    f'{i}. kurucuda koşullar AYRIŞMIŞ:\n'
                    f'         titleStamp    ← ({d.strip()})\n'
                    f'         doctrineSting ← ({s.strip()})\n'
                    '       İkisi AYNI koşuldan doğmalı; aksi hâlde damgasız\n'
                    '       bir anda kimlik sesi çalar ya da damga sessiz kalır.'
                )

    # ── 3. Ses merdiveni bağı + fallback
    #
    # ⚠ KAPSAM ÖNCE DARALTILIR — ve bu bir M0 kırmızısından öğrenildi:
    # nöbetin ilk yazımı doğrudan `case .massive:` arıyordu ve bu dosyada
    # o etiket **BEŞ KEZ** geçiyor (`RealizeMagnitude`ın fontSize /
    # textMaxScale / flashPeak / glowRadius switch'leri + ses merdiveni).
    # İlk isabet enum'daydı ⇒ nöbet DOĞRU kodu suçladı.
    # Bir sembolü dosyada aramak, onun DOĞRU KAPSAMDA olduğunu kanıtlamaz
    # ([[feedback-arac-kapsami]] · aynı hata `userVM` sayımında da yapıldı).
    fn = re.search(r'private func playSound\(\)(.*?)\n    \}', kod, re.S)
    if not fn:
        ihlal.append('`playSound()` bulunamadı — ses yolu yeniden adlandırılmış.')
        m = None
    else:
        m = re.search(r'case \.massive:(.*?)(?=\n\s*case |\Z)', fn.group(1), re.S)
    if fn and not m:
        ihlal.append('`playSound()` içinde `.massive` dalı yok — ses merdiveni değişmiş.')
    if m:
        dal = m.group(1)
        if 'spec.doctrineSting' not in dal:
            ihlal.append(
                '`.massive` dalı `spec.doctrineSting` OKUMUYOR — bağ ölü.\n'
                '       Alan tanımlı kalır, kimse okumaz, derleyici susar\n'
                '       (`olu_bag_guard`ın `earned:` kusuruyla aynı sınıf).'
            )
        elif not re.search(r'\.rare', dal):
            # ⚠ Fallback bir ternary DEĞİL, ayrı bir dal — çünkü iki ses
            # sistemi ayrı tiptedir (`SFX` ↔ `ActionSound`) ve `??` ile
            # birleşemezler. Bunu DERLEYİCİ yakaladı, nöbet değil: nöbet
            # desen okur, tip okumaz. Kapsam sınırı burada yazılı durur.
            ihlal.append(
                'Kuşanmamış dalı (`.rare`) YOK.\n'
                '       Kuşanmamış oyuncu bugünkü sesini KAYBEDER. Kanon:\n'
                '       ona kazanılmamış bir hattın davulu çalınmaz — ama\n'
                '       kendi sesi de elinden alınmaz.'
            )
        elif not re.search(r'playEnhanced\(\s*sting', dal):
            ihlal.append(
                'Kuşanılı dal `playEnhanced(sting…)` çağırmıyor.\n'
                '       `ActionSound` yalnız `playEnhanced` overload\'ıyla\n'
                '       çalınır; `play()` `SFX` bekler ve derleme kırılır.'
            )
        # Tören zamanlaması korunuyor mu
        if 'haptic: .heavy' not in dal:
            ihlal.append(
                '`.massive` dalında `haptic: .heavy` YOK — tören şiddeti değişmiş.\n'
                '       Kutlama altın standardında ses KAYNAĞI değişebilir,\n'
                '       töreni taşıyan zamanlama/şiddet DEĞİŞEMEZ.'
            )
        if 'asyncAfter' not in dal:
            ihlal.append(
                '`.massive` dalında ikinci vuruşun `asyncAfter`ı YOK.\n'
                '       Tören zamanlamasına dokunulmuş.'
            )

    if ihlal:
        print('🔴 DOKTRİN SESİ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ DOKTRİN SESİ TEMİZ '
          '(damga↔ses aynı koşul · 2 kurucu · fallback var · tören zamanlaması sabit)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
