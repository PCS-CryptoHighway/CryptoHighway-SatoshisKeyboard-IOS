#!/usr/bin/env python3
"""
VIP VİTRİNİ NÖBETİ — İÇ-A10 (2026-09-04)

═══ KAPATILAN BOŞLUK ═════════════════════════════════════════════════════════
Ölçüldü: `VIPStatusView.swift` yalnız "şu an + sonraki"yi gösteriyordu
(`ladderBar`: NEXT + kalan puan). 5/5 merdiven, hangi çerçevenin hangi
kademede geldiği ve puanın NEREDEN geldiği hiçbir yerde yazmıyordu. Kaynak
sunucuda hazırdı (`vipTierConfig`), DTO taşımıyordu.

`tierLadder` bu boşluğu kapatır: `s.tiers` (sunucu, yalnız aktif kademe,
artan sıra) → basamak başına çerçeve + ad + eşik + durum; altında dürüst
cümle `vip.howPoints` (puan = satın alınan paketlerin/Gold yüklemelerinin
Gold değeri; oyun içi kazanç puan vermez; puan harcanamaz).

═══ NİYE BU NÖBET VAR — kırılgan olan tam da bu yüzeyde ══════════════════════
  · Eşikler (5000/20000/60000/150000) `scripts/seed-vip-tiers.ts`te yaşar.
    Biri "iyi niyetle" iOS'a da yazar — daha HIZLI görünür ve ilk seed
    değişikliğinde iki gerçek doğar (uydurma oran yasağı; ikiz ayrışır).
  · `vip.howPoints` cümlesi silinirse merdiven bir "puan topla" yüzeyine
    döner; puanın parayla geldiği ve harcanamadığı gizlenir (sessiz kayıp
    sınıfı: oyuncu puanı P1X sanır).
  · Merdivene bir "satın al" CTA'sı bindirilirse VIP puanı satış kancasına
    dönüşür — `vip.activateCta` yalnız perk aktivasyonu içindir.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `tierLadder` VAR ve `content` onu ÇAĞIRIYOR; gövdesinde `tiers`
     üzerinde `ForEach` var (sunucu listesi çizilir).
  2. `vip.howPoints` çağrısı `tierLadder` gövdesinde ZORUNLU.
  3. Eşik literali YASAK — `VIPStatusView.swift` ve `VipService.swift`
     kodunda (yorum maskeli) 5000 · 20000 · 60000 · 150000 (`5_000` yazımı
     dahil) geçemez.
  4. Merdiven satış yüzeyi DEĞİL: `tierLadder`/`tierRung` gövdesinde
     `pushPurchase` / `GradientButton` yok.
  5. DTO: `VipTierDTO` `minPoints` taşır ve `tiers` OPSİYONEL
     (`[VipTierDTO]?`) — eski sunucuyla decode kırılmaz.

Vakum: `func tierLadder` bulunamazsa nöbet KÖRDÜR — yeşil vermez, 1 döner.
Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

VIEW = KOK / 'CryptoHighway/View/Main/VIP/VIPStatusView.swift'
DTO = KOK / 'CryptoHighway/Service/BackendService/VipService.swift'

# Seed'deki dört eşik. `5_000` Swift yazımı da yakalanır; `15000` gibi
# başka bir sayının içinden geçmesin diye iki yanı rakam/nokta olamaz.
ESIK_LITERALI = re.compile(r'(?<![\d.])(5_?000|20_?000|60_?000|150_?000)(?![\d.])')


def govde(kod: str, imza: str) -> str:
    """`imza` ile başlayan fonksiyonun gövdesi (4-boşluk kapanışına kadar)."""
    i = kod.find(imza)
    if i < 0:
        return ''
    j = kod.find('\n    }', i)
    return kod[i:j] if j > i else ''


def main() -> int:
    for p in (VIEW, DTO):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    view = yorumsuz(VIEW.read_text(encoding='utf-8'))
    dto = yorumsuz(DTO.read_text(encoding='utf-8'))

    # 🔴 VAKUM — sembol yoksa nöbet kördür; sessiz yeşil YOK.
    ladder = govde(view, 'private func tierLadder(')
    if not ladder:
        print('🔴 ÖLÇÜLEMEDİ: `private func tierLadder(` bulunamadı — desen değişmiş, nöbet KÖR')
        return 1
    rung = govde(view, 'private func tierRung(')

    ihlal: list[str] = []

    # ── 1. content → tierLadder(s, …) ; gövdede tiers ForEach
    if not re.search(r'^\s*tierLadder\(s,', view, re.M):
        ihlal.append('`content` içinde `tierLadder(s, …)` ÇAĞRISI YOK — merdiven tanımlı ama çizilmiyor.')
    if not re.search(r'ForEach\(\s*tiers\b', ladder):
        ihlal.append('`tierLadder` gövdesinde `ForEach(tiers` YOK — sunucu listesi çizilmiyor.')
    if not re.search(r'let\s+tiers\s*=\s*s\.tiers', ladder):
        ihlal.append('`tierLadder` `s.tiers`ten OKUMUYOR — kademe listesinin tek kaynağı sunucudur.')

    # ── 2. Dürüst cümle
    if 'AppLocale.t("vip.howPoints")' not in ladder:
        ihlal.append(
            '`tierLadder` gövdesinde `AppLocale.t("vip.howPoints")` YOK.\n'
            '       Puanın parayla geldiği ve harcanamadığı söylenmiyor —\n'
            '       oyuncu VIP puanını P1X/skor sanır (sessiz kayıp sınıfı).'
        )

    # ── 3. Eşik literali yasak (yorum maskeli kod)
    for p, kod in ((VIEW, view), (DTO, dto)):
        for m in ESIK_LITERALI.finditer(kod):
            satir = kod.count('\n', 0, m.start()) + 1
            ihlal.append(
                f'{p.name}:{satir} EŞİK LİTERALİ `{m.group(1)}` — tek kaynak sunucu\n'
                '       (`scripts/seed-vip-tiers.ts`); iOS kopyası ilk seed\n'
                '       değişikliğinde ikinci bir gerçek doğurur.'
            )

    # ── 4. Satış yüzeyi değil
    for ad, g in (('tierLadder', ladder), ('tierRung', rung)):
        if 'pushPurchase' in g or 'GradientButton' in g:
            ihlal.append(f'`{ad}` gövdesinde satın alma CTA\'sı var — merdiven satış yüzeyi DEĞİL.')

    # ── 5. DTO sözleşmesi
    if not re.search(r'struct\s+VipTierDTO\s*:\s*Decodable', dto):
        ihlal.append('`VipService.swift`: `struct VipTierDTO: Decodable` YOK.')
    elif 'let minPoints: Int' not in govde(dto, 'struct VipTierDTO'):
        ihlal.append('`VipTierDTO` `minPoints: Int` taşımıyor — eşik sunucudan gelmiyor.')
    if not re.search(r'let\s+tiers\s*:\s*\[VipTierDTO\]\?', dto):
        ihlal.append(
            '`VipStatusData.tiers` `[VipTierDTO]?` DEĞİL — opsiyonel olmazsa eski\n'
            '       sunucuyla tüm VIP ekranı decode edilemez (çift karanlık).'
        )

    if ihlal:
        print('🔴 VIP VİTRİNİ KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print('✅ VIP VİTRİNİ TEMİZ (tiers ForEach · howPoints · eşik literali yok · CTA yok · DTO opsiyonel)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
