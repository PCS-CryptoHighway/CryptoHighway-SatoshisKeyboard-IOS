#!/usr/bin/env python3
"""
HARCAMA YOK NÖBETİ — GEREK-1097 · `feedback_money_in`'in ilk kapısı (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Demir kural yazılıydı ama hiçbir yerde ölçülmüyordu:

    MONEY IN — "launch'a kadar harcama YOK; sadece compliance + LFA + IAP
    + submission."

GEREK-1097 bunun somut hâli: *"Element sunumu v1'de yalnız accent hex +
mevcut motif olmalı; yeni `.caf` ses varlığı YASAKTIR ve `sfxKey` alanı
şemaya HİÇ yazılmamalı."* İhlalin görünüşü: *"Launch öncesi harcama yapılır;
MONEY IN kuralı SESSİZCE delinir."*

Sessizce, çünkü bir ses dosyası eklemek bir kod incelemesinde bir satır bile
görünmez — dosya gelir, `Assets` şişer, kimse durmaz. Ve `sfxKey` şemaya bir
kez girerse onu besleyecek varlıklar kaçınılmaz olur: alan, harcamayı
ÇAĞIRIR.

═══ NE ÖLÇER ════════════════════════════════════════════════════════════════
1. `sfxKey` — sunucu Prisma şemasında ve iOS modellerinde HİÇ geçmemeli.
2. `.caf` varlık sayısı — MEVCUT set taban kabul edilir, ARTAMAZ.
   (Kural "ses olmasın" demiyor; "YENİ ses varlığı alınmasın" diyor.
   Bu yüzden yasak değil CIRCIR: taban dosyada, düşerse taban güncellenir.)

⚠ CIRCIR TEK YÖNLÜDÜR ama kilit KİRLİ AĞAÇTA alınmaz — bu deponun mandal
dersi ([[feedback-vakum-basari]] ailesi): mutasyon turu sırasında düşen bir
sayı kalıcı sanılıp taban yanlış çivilenmişti. Burada taban ELLE yazılır,
otomatik düşmez.
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
SES_KOK = IOS_KOK / 'CryptoHighway'
TABAN_DOSYA = Path(__file__).resolve().parent / 'harcama_yok_taban.txt'

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]


def sunucu_kok():
    for a in SUNUCU_ADAYLARI:
        if (a / 'prisma' / 'schema.prisma').is_file():
            return a
    return None


def main() -> int:
    hatalar = []

    # ── 1) sfxKey: şemaya HİÇ yazılmamalı ───────────────────────────────
    kok = sunucu_kok()
    if kok is None:
        # 🔴 "Bakamadım" ile "temiz" AYNI ŞEY DEĞİLDİR.
        print('🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — şema denetlenemedi')
        print(f'   arananlar: {[str(a) for a in SUNUCU_ADAYLARI]}')
        return 1

    sema = (kok / 'prisma' / 'schema.prisma').read_text(encoding='utf-8')
    # Yorumları maskele: bir kuralı ANLATAN satır, kuralın İHLALİ sanılmasın.
    sema_kod = re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), sema)
    if re.search(r'\bsfxKey\b', sema_kod):
        hatalar.append('GEREK-1097: `sfxKey` PRISMA ŞEMASINA yazılmış — alan harcamayı ÇAĞIRIR')

    ios_isabet = []
    for f in SES_KOK.rglob('*.swift'):
        try:
            t = f.read_text(encoding='utf-8', errors='ignore')
        except Exception:
            continue
        gövde = re.sub(r'//[^\n]*', ' ', t)
        if re.search(r'\bsfxKey\b', gövde):
            ios_isabet.append(str(f.relative_to(IOS_KOK)))
    if ios_isabet:
        hatalar.append(f'GEREK-1097: `sfxKey` iOS modelinde geçiyor → {ios_isabet[:3]}')

    # ── 2) .caf cırcırı: yeni ses varlığı alınmaz ───────────────────────
    caf = sorted(p for p in SES_KOK.rglob('*.caf') if 'build/' not in str(p))
    # 🔴 VAKUM: hiç bulunamazsa desen değişmiştir; "temiz" DENMEZ.
    if not caf:
        print('🔴 ÖLÇÜLEMEDİ: hiç .caf bulunamadı — arama kökü/deseni değişmiş olabilir')
        return 1

    if not TABAN_DOSYA.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: taban dosyası YOK ({TABAN_DOSYA.name})')
        return 1
    try:
        taban = int(TABAN_DOSYA.read_text(encoding='utf-8').strip().split()[0])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    if len(caf) > taban:
        yeni = len(caf) - taban
        hatalar.append(
            f'GEREK-1097: {yeni} YENİ `.caf` ses varlığı eklenmiş ({len(caf)} > taban {taban}) — '
            'launch öncesi harcama')

    if hatalar:
        print('🔴 HARCAMA YOK NÖBETİ')
        for h in hatalar:
            print(f'   🔴 {h}')
        print('   ⚠ MONEY IN: launch\'a kadar harcama yok — yalnız compliance + LFA + IAP + submission.')
        return 1

    dus = f' (taban {taban} — DÜŞMÜŞ, taban elle güncellenebilir)' if len(caf) < taban else ''
    print(f'✅ HARCAMA YOK TEMİZ (sfxKey yok · {len(caf)} .caf ≤ taban {taban}){dus}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
