#!/usr/bin/env python3
"""
DOKUNUŞ HİSSİ CIRCIRI — [203] sırasının ölçülebilir hâli (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Reader'ın kararı: *"başlangıç olarak Forge diyorum ama **hepsine sırayla
gireceğiz**."* Bu bir tek-seferlik kalem değil bir SIRA — ve bir sıra ancak
ölçülebilirse yürür. Aksi hâlde her tur "biraz daha iyileştirdim" denir ve
hiç kimse nerede olduğumuzu bilmez.

İlk ölçüm (Forge kapatıldıktan SONRA):
    409 dokunulur tetik · 243'ü HİSSİZ (%59) · 141 dosya

"Her yer feeling sweep" bir kez koşmuştu; bu sayı onun bugünkü bakiyesidir.

═══ NE SAYAR ════════════════════════════════════════════════════════════════
`Button {` ya da `.onTapGesture` — ve ardından 20 satır içinde hiçbir haptik
çağrısı yoksa HİSSİZ sayılır.

⚠ İKİ HAPTİK YOLU BİRDEN aranır. İlk taramamda yalnız `hapticFeedback()`
arayıp 8 kusur "bulmuştum"; ikisi yanlıştı çünkü bu depoda ikinci bir yol
var: `SFXManager.shared.haptic(.selectionChange)` — boost stepper onu
kullanıyor ve GERÇEKTEN duyulu. *Bir yokluk iddiası, yönteminin kapsamı
kadar geçerlidir* ([[feedback-yokluk-iddiasi]]).

═══ MUAFİYET — gerekçeli, greplenebilir ════════════════════════════════════
Her dokunuşun his taşıması GEREKMEZ: bir `xmark` kapatma, bir nav geri oku,
bir sekme değişimi kendi başına geri bildirim taşır. Böyle bir yeri muaf
tutmak için tetiğin ÜSTÜNDEKİ 3 satıra `his:[YOK]` mührü yazılır —
`[K]` mührüyle aynı sözleşme: tarihli değil ama GEREKÇELİ ve aranabilir.

Mühürsüz hiçbir yer muaf değildir; ve mühür sayıyı düşürdüğü için taban da
düşer — yani muafiyet ucuz değildir, kayda geçer.
"""
import io
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / 'CryptoHighway'
TABAN = Path(__file__).resolve().parent / 'dokunus_hissi_taban.txt'

TETIK = re.compile(r'\bButton\s*\{|\.onTapGesture')
HAPTIK = re.compile(r'hapticFeedback\(|SFXManager\.shared\.haptic\(|sensoryFeedback')
MUAFIYET = re.compile(r'his:\[YOK\]')


def tara():
    hissiz, toplam = [], 0
    for kok, _, fs in os.walk(KAYNAK):
        if '/build/' in kok:
            continue
        for f in sorted(fs):
            if not f.endswith('.swift'):
                continue
            yol = Path(kok) / f
            try:
                s = io.open(yol, encoding='utf-8', errors='ignore').read().split('\n')
            except Exception:
                continue
            for i, l in enumerate(s):
                if not TETIK.search(l):
                    continue
                toplam += 1
                if HAPTIK.search('\n'.join(s[i:i + 20])):
                    continue
                # Muafiyet mührü tetiğin ÜSTÜNDEKİ 3 satırda aranır.
                if MUAFIYET.search('\n'.join(s[max(0, i - 3):i + 1])):
                    continue
                hissiz.append((str(yol.relative_to(KOK)), i + 1))
    return toplam, hissiz


def main() -> int:
    if not KAYNAK.is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: {KAYNAK} YOK')
        return 1
    toplam, hissiz = tara()
    # 🔴 VAKUM: hiç tetik bulunamazsa desen değişmiştir; "temiz" DENMEZ.
    if toplam < 100:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {toplam} dokunulur tetik bulundu — desen şüpheli')
        return 1

    if not TABAN.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: taban dosyası YOK ({TABAN.name})')
        return 1
    try:
        taban = int(io.open(TABAN, encoding='utf-8').read().strip().split()[0])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    n = len(hissiz)
    if n > taban:
        print(f'🔴 DOKUNUŞ HİSSİ: {n} hissiz > taban {taban} — YENİ SESSİZ DOKUNUŞ EKLENDİ')
        import collections
        for yol, adet in collections.Counter(y for y, _ in hissiz).most_common(8):
            print(f'   {adet:>3}  {yol}')
        print('   ⚠ His gerekmiyorsa tetiğin ÜSTÜNE `his:[YOK]` mührü + gerekçe yaz.')
        return 1

    dus = f' — DÜŞTÜ ({taban}→{n}), tabanı AYNI COMMIT\'te güncelle' if n < taban else ''
    print(f'✅ DOKUNUŞ HİSSİ: {n} hissiz ≤ taban {taban} · {toplam} tetik tarandı{dus}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
