#!/usr/bin/env python3
"""
KENDİ SATIRIN NÖBETİ — İÇ-A4 (2026-09-04)

═══ KAPATILAN BOŞLUK ═════════════════════════════════════════════════════════
Ölçüldü: referansın 11. yapı ilkesi *"her tablonun altında kendi satırın
SABİT"*. Port iki parça inmişti — `kendiSatirin` (konum cümlesi, SAYISIZ) +
F25.6 `ustundekiSeridi` (sıra + skor, ama `context == .lfa` kapısıyla YALNIZ
LFA). market / streak / mindLeague tahtasında oyuncu sırasını hiç göremiyordu.

Bu tur: kapı kalktı (`me` hangi tahtadan geldiyse orada), `kendiSatirin`
`me` varsa '#N · skor' basar, `LeaderBoardMe.scoreText` market ondalığını
taşır. Sunucu zarfı (`me` üç tahtaya) ayrı kalem; bu nöbet iOS tarafını
çiviler.

═══ NİYE BU NÖBET VAR — kırılgan olan tam da bu yüzeyde ══════════════════════
  · `above == nil` LFA'da "1. sıradasın" demekti (F25.6). Öteki tahtaların
    zarfı `above` TAŞIMAZ. Kapı kalkınca eski `else` dalı market'te 47.
    sıradaki oyuncuya "ZİRVEDESİN" basardı — uydurma zafer, ilk bakışta
    fark edilmeyen sınıf. Zirve yalnız `rank == 1`.
  · Kapı "güvenli olsun" diye geri konursa üç tahta yine sayısız kalır ve
    hiçbir test kırılmaz — nöbet olmadan sessiz geri adım.
  · `scoreText` opsiyonel olmaktan çıkarsa LFA zarfı (taşımaz) decode'u
    kırar; `Int`e daraltılırsa market ondalığı sessizce yuvarlanır.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `LeaderBoard.swift`: `leaderBoardVM.me`yi açan `if` satırında
     `context == .lfa` YOK ve gövde `ustundekiSeridi(` çağırıyor.
  2. `ustundekiSeridi` gövdesinde `lfa.rank.above.top`u açan koşul
     `rank == 1` İÇERİR (yalnız `above == nil` yetmez).
  3. `LeaderBoardListView.swift#kendiSatirin` `leaderBoardVM.me` okur ve
     `leaderboard.self.row` basar (sayı yalnız sunucu zarfından).
  4. `LeaderBoardData.swift#LeaderBoardMe` `scoreText: String?` taşır
     (opsiyonel) ve `score: Int` DEĞİŞMEZ (LFA sözleşmesi).

Vakum: `func ustundekiSeridi` / `var kendiSatirin` / `struct LeaderBoardMe`
bulunamazsa nöbet KÖRDÜR — yeşil vermez, 1 döner.
Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

EKRAN = KOK / 'CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift'
LISTE = KOK / 'CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift'
MODEL = KOK / 'CryptoHighway/Model/LeaderBoardData.swift'


def govde(kod: str, imza: str) -> str:
    """`imza` ile başlayan bildirimin gövdesi (4-boşluk kapanışına kadar)."""
    i = kod.find(imza)
    if i < 0:
        return ''
    j = kod.find('\n    }', i)
    return kod[i:j] if j > i else ''


def acan_kosul(metin: str, hedef: str) -> str:
    """`hedef`ten hemen önceki `if` / `else if` başlık satırı."""
    k = metin.find(hedef)
    if k < 0:
        return ''
    basliklar = list(re.finditer(r'(?:else\s+)?if\b[^\n{]*\{', metin[:k]))
    return basliklar[-1].group(0) if basliklar else ''


def main() -> int:
    for p in (EKRAN, LISTE, MODEL):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    ekran = yorumsuz(EKRAN.read_text(encoding='utf-8'))
    liste = yorumsuz(LISTE.read_text(encoding='utf-8'))
    model = yorumsuz(MODEL.read_text(encoding='utf-8'))

    serit = govde(ekran, 'func ustundekiSeridi(')
    satir = govde(liste, 'private var kendiSatirin')
    me_yapi = govde(model, 'struct LeaderBoardMe')
    # 🔴 VAKUM — sembol yoksa nöbet kördür; sessiz yeşil YOK.
    for ad, g in (('func ustundekiSeridi', serit),
                  ('var kendiSatirin', satir),
                  ('struct LeaderBoardMe', me_yapi)):
        if not g:
            print(f'🔴 ÖLÇÜLEMEDİ: `{ad}` bulunamadı — desen değişmiş, nöbet KÖR')
            return 1

    ihlal: list[str] = []

    # ── 1. Kapı yok: `me`yi açan if satırı
    acanlar = re.findall(r'^[ \t]*if\b[^\n{]*leaderBoardVM\.me\b[^\n{]*\{', ekran, re.M)
    if not acanlar:
        ihlal.append('`LeaderBoard.swift`: `leaderBoardVM.me`yi açan `if` YOK — şerit hiç çizilmiyor.')
    for a in acanlar:
        if re.search(r'context\s*==\s*\.lfa', a):
            ihlal.append(
                f'`LeaderBoard.swift`: `me` şeridi `context == .lfa` KAPISININ arkasında → {a.strip()[:70]}\n'
                '       market / streak / mindLeague tahtasında oyuncu sırasını göremez (İÇ-A4 geri alındı).'
            )
    if not re.search(r'ustundekiSeridi\(\s*me\s*,\s*module\s*:', ekran):
        ihlal.append('`LeaderBoard.swift`: `ustundekiSeridi(me, module:)` çağrısı YOK — şerit modülü bilmeden "TIK" basar.')

    # ── 2. Zirve yalnız rank == 1
    kosul = acan_kosul(serit, '"lfa.rank.above.top"')
    if not kosul:
        ihlal.append('`ustundekiSeridi`: `lfa.rank.above.top` ya yok ya koşulsuz basılıyor.')
    elif not re.search(r'rank\s*==\s*1', kosul):
        ihlal.append(
            f'`ustundekiSeridi`: zirve satırını açan koşulda `rank == 1` YOK → {kosul.strip()[:70]}\n'
            '       `above == nil` öteki tahtalarda "üstündeki verilmedi" demektir, zirve değil;\n'
            '       47. sıradaki oyuncuya ZİRVEDESİN basılır (uydurma zafer).'
        )

    # ── 3. kendiSatirin: sayı yalnız sunucu zarfından
    if 'leaderBoardVM.me' not in satir:
        ihlal.append('`kendiSatirin` `leaderBoardVM.me` OKUMUYOR — sayı basılmıyor, konum cümlesinde kaldı.')
    if '"leaderboard.self.row"' not in satir:
        ihlal.append('`kendiSatirin` `leaderboard.self.row` BASMIYOR — sıra + skor satırı yok.')
    if '"leaderboard.self.unlisted"' not in satir:
        ihlal.append('`kendiSatirin` `me` yokken konum cümlesini (`leaderboard.self.unlisted`) KAYBETTİ — uydurma sayı riski.')

    # ── 4. DTO sözleşmesi
    if not re.search(r'let\s+scoreText\s*:\s*String\?', me_yapi):
        ihlal.append('`LeaderBoardMe.scoreText: String?` YOK/opsiyonel değil — LFA zarfı taşımaz, decode kırılır.')
    if not re.search(r'let\s+score\s*:\s*Int\b', me_yapi):
        ihlal.append('`LeaderBoardMe.score: Int` DEĞİŞMİŞ — LFA çiğ tık sözleşmesi eski build\'lerde kırılır.')

    if ihlal:
        print('🔴 KENDİ SATIRIN KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ KENDİ SATIRIN TEMİZ (lfa kapısı yok · zirve yalnız rank==1 · me→#N·skor · scoreText opsiyonel)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
