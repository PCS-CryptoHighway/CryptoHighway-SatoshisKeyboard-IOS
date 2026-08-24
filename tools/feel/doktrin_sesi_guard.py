#!/usr/bin/env python3
"""
DOKTRİN DUYULARI NÖBETİ — zirvede göz · kulak · parmak aynı şeyi söylesin (2026-08-24)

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

    # ── 1b. Üçüncü duyu — dokunuş
    if not re.search(r'var doctrineIdentity\s*:\s*IdentitySet\?', kod):
        ihlal.append(
            '`doctrineIdentity` alanı YOK — zirvenin DOKUNUŞU sökülmüş.\n'
            '       Göz ve kulak kimliği taşır, parmak taşımaz: ayrışma\n'
            '       kapanmış görünür ama bir duyu geride kalır.'
        )

    # ── 2. ÜÇ DUYU da AYNI koşuldan doğuyor mu (her kurucuda)
    #
    # ⚠ Sayı değil EŞİTLİK denetlenir: üç ifadenin karakteri karakterine
    # aynı olması gerekir. "Hepsi var" yetmez — biri `.strong`a da açılırsa
    # damgasız bir anda kimlik sesi/dokunuşu çalar.
    DUYULAR = (('titleStamp', 'göz'), ('doctrineSting', 'kulak'),
               ('doctrineIdentity', 'dokunuş'))
    bulgular = {ad: re.findall(rf'{ad}:\s*\(([^)]*)\)\s*\?', kod)
                for ad, _ in DUYULAR}
    sayilar = {ad: len(v) for ad, v in bulgular.items()}
    if len(set(sayilar.values())) != 1:
        ihlal.append(
            'Kurucu sayıları uyuşmuyor: ' +
            ' · '.join(f'`{a}` {n}' for a, n in sayilar.items()) + '\n'
            '       Bu dosyada İKİ giriş noktası var (PnL kurucusu + genel\n'
            '       realizePop adapteri); birinde eksik kalan duyu, o çağrı\n'
            '       yolunda ayrışmayı GERİ GETİRİR.'
        )
    else:
        n_kurucu = sayilar['titleStamp']
        for i in range(n_kurucu):
            ifadeler = {ad: bulgular[ad][i].replace(' ', '') for ad, _ in DUYULAR}
            if len(set(ifadeler.values())) != 1:
                satirlar = '\n'.join(
                    f'         {ad:<17} ({etiket}) ← {bulgular[ad][i].strip()}'
                    for ad, etiket in DUYULAR)
                ihlal.append(
                    f'{i+1}. kurucuda DUYULAR AYRIŞMIŞ:\n{satirlar}\n'
                    '       Üçü de AYNI koşuldan doğmalı — zirvede göz, kulak\n'
                    '       ve parmak aynı şeyi söylemeli.'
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
        # ── İkinci vuruş: imza VE jenerik ayrı dallarda mı
        if 'playSignatureHaptic' not in dal:
            ihlal.append(
                '`.massive` dalı `playSignatureHaptic()` çağırmıyor — dokunuş\n'
                '       bağı ölü. Alan tanımlı kalır, kimse okumaz.'
            )
        elif not re.search(r'if let \w+ = spec\.doctrineIdentity \{[^}]*playSignatureHaptic',
                           dal, re.S):
            ihlal.append(
                'İmza haptiği KOŞULSUZ çalınıyor.\n'
                '       Kuşanmamış oyuncuya kazanılmamış bir hattın dokunuşu\n'
                '       basılır — sesin kanonuyla çelişir.'
            )
        elif 'successPop' not in dal:
            ihlal.append(
                'Jenerik ikinci vuruş (`.successPop`) dalı YOK.\n'
                '       Kuşanmamış oyuncu töreninin ikinci vuruşunu KAYBEDER.'
            )
        # İkisi birden çalınmamalı — imza kendi ikinci vuruşunu taşır.
        if re.search(r'playSignatureHaptic\(\)\s*\n\s*DispatchQueue\.main\.asyncAfter',
                     dal):
            ihlal.append(
                'İmza VE jenerik ikinci vuruş ÜST ÜSTE çalınıyor.\n'
                '       İmza kendi ikinci vuruşunu taşır (tempest 2 dallanma,\n'
                '       tetsu ikinci örs); jenerik pop üstüne binerse tören\n'
                '       bulanır. İkisi AYRI dallarda kalmalı.'
            )

    if ihlal:
        print('🔴 DOKTRİN DUYULARI KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ DOKTRİN DUYULARI TEMİZ '
          '(göz↔kulak↔parmak aynı koşul · 2 kurucu · iki dal da var · tören sabit)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
