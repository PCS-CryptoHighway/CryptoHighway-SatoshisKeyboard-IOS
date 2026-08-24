#!/usr/bin/env python3
"""
RDL BENİMSEME CIRCIRI + ANATOMİ KATMAN YASASI (2026-08-24)

Reader: *"DESIGN VE ANATOMI kullanıcı arayüz deneyimi ATTACK!"*

═══ ÖLÇÜLEN DURUM ═══════════════════════════════════════════════════════════
Tasarım dili KURULDU ve BENİMSENMEDİ:

    RDLMotion çağrısı        10   ← sözlükte 7 token var
    ham .easeInOut/.spring   482  / 123 dosya
    Color(hex:)              248  / 67 dosya  (25'i `Color.swift` = MEŞRU ev)
    cardStyle                  6

Yani her yeni yüzey kendi süresini ve kendi rengini icat ediyor. Sonucu
"tutarsızlık" diye görünür ama asıl bedeli başka: **tek yerden ayarlanamayan
bir arayüz, tek yerden İYİLEŞTİRİLEMEZ de.** 482 ayrı süre, 482 ayrı karar
demektir ve hiçbiri ötekini bilmez.

═══ NİYE CIRCIR, NİYE TEMİZLİK EMRİ DEĞİL ══════════════════════════════════
482 çağrıyı bugün çevirmek 123 dosyaya dokunmaktır ve her biri piksel/zamanlama
riski taşır. Üstelik tören zamanlaması bu depoda MÜHÜRLÜ (spring/ölçek/ses
AYNEN) ve doğrulaması cihazda önce/sonra karesi ister.

Bu yüzden kural şudur: **bugünkü sayı TAVANDIR.** Yeni yüzey RDL sözlüğünü
kullanır; eskisi kendi sırasında, kare kanıtıyla dönüştürülür. Cırcır
erozyonu durdurur — dönüşümü zorlamaz.

⚠ `Color.swift` MUAF: paletin evi orasıdır. `Color(hex:)` orada TANIMDIR,
başka yerde KAÇAKTIR. Muafiyet sayılarak basılır.

═══ ANATOMİ — DÖRT KATMAN, TEK YASA (§4.10.D.1) ════════════════════════════
    DÜNYA  (3 tab)          atmosfer taşır · ambient hakkı VAR
    ODA    (gidilen yer)    tek amaç · giriş töreni EN FAZLA BİR
    YÜZEY  (sheet/overlay)  `.reveal` kullanır · ceremony + ambient YASAK
    ŞERİT  (nav/tab/pulse)  hareket etmez · ambient ASLA (%100 ekranda
                            kalır; kalıcı bir pil vergisidir)

Ölçüldü (2026-08-24): ŞERİT 5/5 temiz · YÜZEY 29/29 temiz. Yasa BUGÜN
tutuyor — ve tam bu yüzden çivilenmeli: tutan bir kural, kapısı olmadığı
için bozulduğunda kimse fark etmez.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / 'CryptoHighway'
TABAN = Path(__file__).resolve().parent / 'rdl_benimseme_taban.txt'

# Paletin MEŞRU evi — `Color(hex:)` orada tanımdır.
PALET_EVI = 'Extensions&Enums/Color.swift'
# ŞERİT katmanı — §4.10.D.1
SERIT = ('TopNavigatorBar', 'HeaderView', 'CustomTabBar', 'SideMenuView',
         'PulseMark', 'NavPulseSlot')

HAM_ANIM = re.compile(r'\.(easeInOut|easeOut|easeIn|spring|linear)\(')
HAM_HEX = re.compile(r'Color\(hex:')


def maske(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def tara() -> tuple[int, int, int, dict[str, str]]:
    anim = 0
    hexs = 0
    muaf = 0
    dosyalar: dict[str, str] = {}
    for kok, _, fs in os.walk(KAYNAK):
        if '/build/' in kok:
            continue
        for f in sorted(fs):
            if not f.endswith('.swift'):
                continue
            yol = Path(kok) / f
            rel = str(yol.relative_to(KAYNAK))
            try:
                s = maske(io.open(yol, encoding='utf-8', errors='ignore').read())
            except Exception:
                continue
            dosyalar[rel] = s
            if 'RDLMotion.swift' in rel:
                continue
            anim += len(HAM_ANIM.findall(s))
            h = len(HAM_HEX.findall(s))
            if rel == PALET_EVI:
                muaf += h
            else:
                hexs += h
    return anim, hexs, muaf, dosyalar


def katman_yasasi(dosyalar: dict[str, str]) -> list[str]:
    """§4.10.D.1 — ŞERİT ve YÜZEY katmanlarının hareket bütçesi."""
    out: list[str] = []
    for rel, s in dosyalar.items():
        ad = os.path.basename(rel)[:-6]
        if ad in SERIT:
            sorun = []
            if 'repeatForever' in s:
                sorun.append('repeatForever')
            if 'TimelineView' in s:
                sorun.append('TimelineView')
            if '.ceremony' in s:
                sorun.append('ceremony')
            if sorun:
                out.append(
                    f'ŞERİT KATMANI İHLALİ — {ad}: {", ".join(sorun)}\n'
                    '       Şerit %100 ekranda kalır; oradaki bir döngü KALICI bir\n'
                    '       pil vergisidir ve hiçbir ANa ait değildir.'
                )
        elif ad.endswith('Sheet'):
            sorun = []
            if 'repeatForever' in s:
                sorun.append('repeatForever')
            if '.ceremony' in s:
                sorun.append('ceremony')
            if sorun:
                out.append(
                    f'YÜZEY KATMANI İHLALİ — {ad}: {", ".join(sorun)}\n'
                    '       Sheet bir YÜZEYdir: `.reveal` kullanır. Tören ODAya aittir;\n'
                    '       yüzeyde ceremony, oyuncuyu iki kez kutlamaktır.'
                )
    return out


def main() -> int:
    if not KAYNAK.is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: {KAYNAK} YOK')
        return 1

    anim, hexs, muaf, dosyalar = tara()

    # 🔴 VAKUM: tarama boşluğa bakıyorsa iddia da boştur.
    if len(dosyalar) < 300:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {len(dosyalar)} .swift tarandı — ağaç şüpheli')
        return 1

    ihlal = katman_yasasi(dosyalar)

    if not TABAN.is_file():
        io.open(TABAN, 'w', encoding='utf-8').write(f'{anim} {hexs}\n')
        print(f'ⓘ TABAN KURULDU: ham animasyon {anim} · palet dışı hex {hexs}')
        return 0
    try:
        ham = io.open(TABAN, encoding='utf-8').read().split()
        t_anim, t_hex = int(ham[0]), int(ham[1])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    if anim > t_anim:
        ihlal.append(
            f'HAM ANİMASYON ARTTI: {anim} > taban {t_anim}\n'
            '       Yeni yüzey kendi süresini İCAT ETTİ. `RDLMotion` 7 token taşıyor\n'
            '       (tapIn · tapOut · state · reveal · panel · arrive · ceremony);\n'
            '       yenisi gerekiyorsa SÖZLÜĞE eklenir, çağrı yerine değil.\n'
            '       Tek yerden ayarlanamayan arayüz, tek yerden İYİLEŞTİRİLEMEZ.'
        )
    if hexs > t_hex:
        ihlal.append(
            f'PALET DIŞI HEX ARTTI: {hexs} > taban {t_hex}\n'
            f'       `Color(hex:)` yalnız `{PALET_EVI}` içinde TANIMDIR;\n'
            '       başka yerde kaçaktır. Renk gerekiyorsa palete eklenir.'
        )

    if ihlal:
        print('🔴 RDL / ANATOMİ KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    dus = []
    if anim < t_anim:
        dus.append(f'animasyon {t_anim}→{anim}')
    if hexs < t_hex:
        dus.append(f'hex {t_hex}→{hexs}')
    ek = f' — DÜŞTÜ ({" · ".join(dus)}), tabanı AYNI COMMIT\'te güncelle' if dus else ''
    print(f'✅ RDL + ANATOMİ TEMİZ (ham animasyon {anim} ≤ {t_anim} · '
          f'palet dışı hex {hexs} ≤ {t_hex}){ek}')
    print(f'   ⓘ palet evi muafiyeti: {muaf} tanım ({PALET_EVI})')
    print('   ⓘ katman yasası: ŞERİT + YÜZEY denetlendi (§4.10.D.1)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
