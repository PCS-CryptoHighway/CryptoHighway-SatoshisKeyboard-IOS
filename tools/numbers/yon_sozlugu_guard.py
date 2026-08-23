#!/usr/bin/env python3
"""
YÖN SÖZLÜĞÜ NÖBETİ — GEREK-0078 (2026-08-24)

═══ KURAL ═══════════════════════════════════════════════════════════════════
    "Oyuncuya gösterilen yön etiketi, pozisyonun matematiğiyle AYNI yönü
     söylemeli."

═══ NİYE BU KURAL EN PAHALISI ═══════════════════════════════════════════════
Bu bir metin tutarlılığı kalemi DEĞİL. Yön ters olursa oyuncu, kazanacağını
sandığı hareketin TAM TERSİNE bahse girer — ve bunu ancak pozisyon kapanınca
öğrenir. Sessiz kayıp sınıfının en saf hâli: hiçbir şey hata vermez, ekran
tutarlı görünür, yalnız para yanlış yöne akar.

═══ NEDEN SESSİZCE BOZULABİLİR — ÖLÇÜLDÜ ════════════════════════════════════
Telde `side` alanı 2026-04-27'den beri MATEMATİĞİN TERSİ kelimeyi taşıyor
(DB `ATTACK` → tel `"LONG"`), ve bu bilerek DONDURULDU: düzeltilseydi sahadaki
her kurulumda uPNL işareti dönerdi. Doğru yön additive `direction` alanıyla
iniyor.

Yani bu dosyadaki eşlemeler "sezgiye aykırı" görünür. İyi niyetli bir
düzeltme — `"ATTACK"` satırını `"SHORT"`a çekmek — tam olarak felaketi
üretir. Kod bunu yorumda anlatıyor; ama yorum bir KAPI DEĞİLDİR.

⚠ VE ÖLÇÜLDÜ (2026-08-24): sunucu tarafı ÇİVİLİ (`tests/side/side.dictionary`
+ `sinyalYonunuTuret` bilinmeyen yönde emir açmıyor, 422 atıyor). iOS
tarafında ise `SideFormatter` · `wireValue` · `TradeDirection` sembolleri
90+ nöbetin HİÇBİRİNDE geçmiyordu. Sözlük doğruydu — bekçisi yoktu.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `wireValue`      short → ATTACK   · long → REINFORCE   (gönderim)
  2. `legacySideIsShort`  "ATTACK"/"LONG" → SHORT           (donuk tel)
  3. `resolveDirection`   "SHORT"→.short · "LONG"→.long     (additive alan)
  4. `displayName`    short → "Short"  · long → "Long"      (ekran)
  5. `direction` ÖNCELİĞİ: additive alan varsa o kazanır, `side` fallback
  6. TEK KARAR NOKTASI: ATTACK/REINFORCE→yön eşlemesi başka dosyada DOĞMAZ

6. numaralı en değerlisi: bugünkü kusur "yanlış eşleme" değil, eşlemenin
bir gün İKİNCİ bir yerde yeniden doğması. Dağınık sözlük, tek yanlış satırla
para yüzeyini böler ([[feedback-ikiz-ekran]]).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SOZLUK = KOK / 'CryptoHighway/Components/Common/SideFormatter.swift'
KAYNAK = KOK / 'CryptoHighway'


def yorum_maskele(s: str) -> str:
    """Yorumları boşlukla değiştirir — bir yorumdaki `case "ATTACK"` kodu
    taklit eder ve nöbeti kendi belgelendirmesiyle kandırır."""
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def govde(s: str, imza: str) -> str:
    """`imza` ile başlayan bloğun kaba gövdesi (sonraki 30 satır)."""
    i = s.find(imza)
    if i < 0:
        return ''
    return s[i:i + 1400]


def main() -> int:
    if not SOZLUK.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {SOZLUK.name} YOK — sözlük taşınmış olabilir')
        return 1
    ham = io.open(SOZLUK, encoding='utf-8').read()
    s = yorum_maskele(ham)

    # 🔴 VAKUM: maskeleme her şeyi silmiş olabilir.
    if 'TradeDirection' not in s or len(s.strip()) < 400:
        print('🔴 ÖLÇÜLEMEDİ: maskeleme sonrası gövde boş/şüpheli — desen değişmiş')
        return 1

    ihlal: list[str] = []

    # ── 1. wireValue: short → ATTACK, long → REINFORCE
    wv = govde(s, 'var wireValue')
    if not wv:
        ihlal.append('`wireValue` BULUNAMADI — gönderim değeri artık başka yerde mi?')
    elif not re.search(r'==\s*\.short\s*\?\s*"ATTACK"\s*:\s*"REINFORCE"', wv):
        ihlal.append('`wireValue` eşlemesi DEĞİŞTİ — beklenen: short→"ATTACK", long→"REINFORCE".\n'
                     '       Ters çevrilirse oyuncu tam TERS yönde pozisyon açar.')

    # ── 2. donuk tel: "ATTACK" ve "LONG" ikisi de SHORT
    lg = govde(s, 'func legacySideIsShort')
    if not lg:
        ihlal.append('`legacySideIsShort` BULUNAMADI — donuk `side` çözümü nerede?')
    else:
        if not re.search(r'case\s+"ATTACK"\s*,\s*"LONG"\s*:', lg):
            ihlal.append('Donuk tel eşlemesi DEĞİŞTİ — `case "ATTACK", "LONG":` bekleniyor.\n'
                         '       Tel 2026-04-27\'den beri matematiğin TERSİ kelimeyi taşıyor ve\n'
                         '       bu BİLEREK donduruldu; "düzeltmek" sahadaki uPNL işaretini çevirir.')
        elif not re.search(r'case\s+"ATTACK"\s*,\s*"LONG"\s*:\s*\n\s*return\s+true', lg):
            ihlal.append('`legacySideIsShort` ATTACK/LONG dalı artık `true` DÖNMÜYOR.')

    # ── 3+5. resolveDirection: additive alan ÖNCE, doğru eşleme
    rd = govde(s, 'func resolveDirection')
    if not rd:
        ihlal.append('`resolveDirection` BULUNAMADI — tek karar noktası kayboldu.')
    else:
        if not re.search(r'case\s+"SHORT"\s*:\s*return\s+\.short', rd):
            ihlal.append('`resolveDirection`: "SHORT" → `.short` eşlemesi DEĞİŞTİ.')
        if not re.search(r'case\s+"LONG"\s*:\s*return\s+\.long', rd):
            ihlal.append('`resolveDirection`: "LONG" → `.long` eşlemesi DEĞİŞTİ.')
        # ÖNCELİK: `direction` bloğu `side` fallback'inden ÖNCE gelmeli
        i_dir = rd.find('if let direction')
        i_fb = rd.find('legacySideIsShort')
        if i_dir < 0 or i_fb < 0 or i_dir > i_fb:
            ihlal.append('ÖNCELİK BOZULDU: additive `direction` alanı donuk `side`\n'
                         '       fallback\'inden ÖNCE okunmalı. Ters sırada doğru alan\n'
                         '       gelse bile YANLIŞ olan kullanılır.')

    # ── 4. displayName
    dn = govde(s, 'var displayName')
    if not dn or not re.search(r'==\s*\.short\s*\?\s*"Short"\s*:\s*"Long"', dn):
        ihlal.append('`displayName` eşlemesi DEĞİŞTİ — ekrandaki kelime matematikten koptu.')

    # ── 6. TEK KARAR NOKTASI: eşleme başka dosyada yeniden doğmasın
    kacak: list[tuple[str, int, str]] = []
    for kok, _, fs in os.walk(KAYNAK):
        if '/build/' in kok:
            continue
        for f in sorted(fs):
            if not f.endswith('.swift') or f == 'SideFormatter.swift':
                continue
            yol = Path(kok) / f
            try:
                g = yorum_maskele(io.open(yol, encoding='utf-8', errors='ignore').read())
            except Exception:
                continue
            for i, l in enumerate(g.split('\n')):
                # ATTACK/REINFORCE literali ile Short/Long kelimesini AYNI satırda
                # eşleyen kod = ikinci bir sözlük doğuyor demektir.
                if re.search(r'"(ATTACK|REINFORCE)"', l) and re.search(r'\b(short|long|Short|Long|SHORT|LONG)\b', l):
                    kacak.append((str(yol.relative_to(KOK)), i + 1, l.strip()[:76]))

    if kacak:
        ihlal.append(f'İKİNCİ SÖZLÜK DOĞUYOR ({len(kacak)} satır) — yön eşlemesi\n'
                     '       YALNIZ `SideFormatter.swift`te yaşar. Dağınık sözlük, tek\n'
                     '       yanlış satırla para yüzeyini böler:')
        for yol, n, l in kacak[:6]:
            ihlal.append(f'         {yol}:{n}  {l}')

    if ihlal:
        print('🔴 YÖN SÖZLÜĞÜ KIRILDI — bu bir metin kalemi DEĞİL, para yüzeyi:')
        for x in ihlal:
            print(f'   ✕ {x}')
        print('   ⚠ Matematik (sunucu `p1xelScore.ts`, DEĞİŞMEZ):')
        print('       ATTACK    → pnl = (entry − current) ⇒ fiyat DÜŞERSE kazanır ⇒ SHORT')
        print('       REINFORCE → pnl = (current − entry) ⇒ fiyat YÜKSELİRSE kazanır ⇒ LONG')
        return 1

    print('✅ YÖN SÖZLÜĞÜ TEMİZ (6 değişmez: wire · donuk tel · additive · '
          'öncelik · ekran · tek karar noktası)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
