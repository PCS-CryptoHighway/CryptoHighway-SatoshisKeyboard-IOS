#!/usr/bin/env python3
"""
KAPI DAMGASI KANITLI NÖBETİ — "KAPI-VAR" demek bedava değildir (2026-08-25)

═══ KAPATILAN KUSUR ════════════════════════════════════════════════════════
Bu turda `kapi-dogrulama.json`da 32 kural `hukum: KAPISIZ` diyordu ve **26'sının
kapısı ZATEN VARDI** — kayıt onları görmüyordu. Düzeltme sırasında yeni bir
risk doğdu: *damgayı kim doğruluyor?*

Bir kaleme `KAPI-VAR` yazmak tek satırdır. O satır, kapının gerçekten o kuralı
ölçtüğünü **kanıtlamaz**. Ve kanıtsız bir "KAPI-VAR", kapısızlıktan **daha
kötüdür**: kapısızlık en azından kendini kapısız ilan eder; yanlış damga bir
sonraki turu *"burası korunuyor"* diye kandırır.

Bu, bu deponun kayıtlı kusur ailesinin aynısı ([[feedback_vakum_basari]]):
doğru cevabın şekli ile yanlış cevabın şekli aynı.

═══ NE ÇİVİLER ═════════════════════════════════════════════════════════════
1. `KAPI-VAR` / `KISMEN` damgalı her kalem bir **kanıt sembolü** taşımalı:
   boş değil, ≥20 karakter, ve içinde bir DOSYA ADI geçmeli (`.py`/`.ts`/`.sh`).
   *Bir damga, kendisini doğrulayacak yeri göstermiyorsa bir iddiadır.*
2. Kanıtta adı geçen dosya **gerçekten var olmalı** — bayat/yanlış yazılmış
   bir yol, damgayı sessizce yalancı yapar.
3. Kritik + `KAPISIZ` bir kalem kapı ağacında **id'siyle anılıyorsa** UYARI:
   ya kapı yazılmış ve kayıt bayat, ya da id başka bir bağlamda geçiyor.
   (Uyarı, hüküm DEĞİL — "anmak çivilemek değildir".)

⚠ KAPSAM SINIRI (yazılı): bu nöbet damganın **kanıt taşıdığını** ölçer,
kanıtın DOĞRU olduğunu değil. Kapının kuralı gerçekten ölçtüğü ancak gövdesi
okunarak bilinir; bu nöbet o okumayı zorunlu kılar, yerine geçmez.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
KD = Path.home() / '.claude' / 'plans' / 'piksel' / 'kapi-dogrulama.json'
SUNUCU = ortak_kok("ev")

DAMGALI = ('KAPI-VAR', 'KISMEN')

# 🔴 REGEX İLK YAZIMDA FRAGMAN YAKALADI: `[\w./-]+\.(py|ts|…)` deseni
# "…parity.test.ts" içinden yalnız ".test.ts"i çekebiliyordu ve nöbet var olan
# bir dosyayı "bulunamadı" diye suçluyordu. Artık ad EN AZ İKİ karakterle
# başlar ve nokta ile başlayan fragman kabul edilmez.
# ⚠ ALTERNATİF SIRASI: uzun uzantılar ÖNCE. `js` `json`dan önce gelseydi
# `settings.json` → `settings.js` eşleşir ve nöbet var olan dosyayı
# "bulunamadı" derdi (ilk yazımda tam bu oldu). Regex alternatifi SOLDAN
# eşleşir; sıralama bir tercih değil, bir DOĞRULUK kuralıdır.
DOSYA_ADI = re.compile(r'(?<![\w.@-])\w[\w./-]*\.(?:prisma|swift|json|py|ts|sh|js)\b')

# ⚠ DOSYA ADI TAŞIMAYAN MEŞRU KANIT SINIFI. Bir kural bazen bir DOSYAYLA değil
# bir MEKANİZMAYLA korunur: derleyicinin kendisi (exhaustive switch · `let`
# sabiti), şema kısıtı (`@unique`), ya da `.gitignore`. Bunlar da doğrulanabilir
# YERLERDİR — ilk yazım onları reddetti ve iki meşru damgayı yanlış suçladı.
MEKANIZMA = re.compile(
    r'DERLEYİCİ|derleyici|exhaustive|@unique|şema kısıt|gitignore|'
    r'\benum\b|`let`|non-optional|CI kapısı|pre-push', re.I)
GEREK = re.compile(r'GEREK-\d{4}')


def kapi_govdesi() -> str:
    parca = []
    for kok in (KOK, SUNUCU):
        for d in ('tools', 'tests', 'scripts'):
            for p in (kok / d).rglob('*'):
                if (p.is_file() and p.suffix in ('.py', '.ts', '.sh', '.js')
                        and 'node_modules' not in str(p)):
                    try:
                        parca.append(p.read_text(encoding='utf-8', errors='ignore'))
                    except OSError:
                        pass
    return '\n'.join(parca)


def dosya_var(ad: str, kanit: str = '') -> bool:
    """Kanıtta geçen dosya adı iki depodan birinde bulunabiliyor mu.

    ⚠ KAPSAM İLK YAZIMDA DARDI: yalnız `tools/tests/scripts/src/CryptoHighway`
    aranıyordu ve `jest.config.js` · `ecosystem.config.js` · `.claude/settings.json`
    gibi KÖK dosyaları "bulunamadı" sayılıyordu. Kök de aranır; `node_modules`
    yolu taşıyan kanıt ise bir üçüncü-parti dosyasını gösterir ve varlığı
    denetlenmez (kurulum ortamına bağlıdır).
    """
    # ⚠ Kontrol KANITIN TAMAMINDA: regex `@apple/...` gibi bir yolu `@`den
    # keserek yakalar ve yakalanan parçada 'node_modules' GEÇMEZ — ilk yazım
    # tam buna düştü. Sorunun sorulduğu yer, cevabın yaşadığı yer olmalı.
    if 'node_modules' in ad or 'node_modules' in kanit:
        return True
    taban = ad.split('/')[-1]
    for kok in (KOK, SUNUCU):
        if (kok / taban).is_file():
            return True
        for d in ('tools', 'tests', 'scripts', 'src', 'CryptoHighway', 'prisma', '.claude'):
            if (kok / d).is_dir():
                for p in (kok / d).rglob(taban):
                    if p.is_file():
                        return True
    return False


def main() -> int:
    if not KD.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {KD} yok — "bakamadım" ile "temiz" aynı değildir.')
        return 1

    d = json.loads(KD.read_text(encoding='utf-8'))
    son = d.get('sonuclar', [])
    if len(son) < 400:
        print(f'🔴 VAKUM: `sonuclar` yalnız {len(son)} kalem (≥400 beklenir).')
        return 1

    damgali = [x for x in son if str(x.get('hukum', '')).upper() in DAMGALI]
    if len(damgali) < 5:
        print(f'🔴 VAKUM: damgalı kalem yalnız {len(damgali)} (≥5 beklenir) — '
              'şema değişmiş olabilir.')
        return 1

    hatalar: list[str] = []
    dosya_onbellek: dict[tuple, bool] = {}

    for x in damgali:
        kanit = str(x.get('kanit') or '').strip()
        kid = x.get('id', '?')
        if len(kanit) < 20:
            hatalar.append(f'{kid} · damga "{x["hukum"]}" ama KANIT YOK/kısa '
                           f'({len(kanit)} kar.) — damga bir iddiadır, kanıt değil.')
            continue
        adlar = DOSYA_ADI.findall(kanit)
        if not adlar:
            # Dosya yoksa MEKANİZMA aranır: derleyici/şema/gitignore da
            # doğrulanabilir bir yerdir.
            if MEKANIZMA.search(kanit):
                continue
            hatalar.append(f'{kid} · kanıtta ne DOSYA ADI ne MEKANİZMA geçiyor — '
                           'doğrulanacak yeri göstermeyen damga sayılmaz.\n'
                           f'         kanıt: {kanit[:90]}')
            continue
        for a in adlar[:2]:
            anahtar = (a, 'node_modules' in kanit)
            if anahtar not in dosya_onbellek:
                dosya_onbellek[anahtar] = dosya_var(a, kanit)
            if not dosya_onbellek[anahtar]:
                hatalar.append(f'{kid} · kanıttaki dosya BULUNAMADI: `{a}` — '
                               'bayat yol, damgayı sessizce yalancı yapar.')

    # ── 3. UYARI: kapısız ama id'si kapıda anılan kritik kalemler
    gov = kapi_govdesi()
    anilan = [x.get('id') for x in son
              if str(x.get('agirlik', '')).lower() == 'kritik'
              and str(x.get('hukum', '')).upper().startswith('KAPISIZ')
              and x.get('id') and x['id'] in gov]

    if hatalar:
        print(f'🔴 KANITSIZ DAMGA: {len(hatalar)}')
        for h in hatalar:
            print(f'   ✕ {h}')
        return 1

    print(f'✅ KAPI DAMGASI KANITLI — {len(damgali)} damganın hepsi kanıt sembolü '
          f'taşıyor ve dosyaları mevcut')
    if anilan:
        print(f'   · ⚠ {len(anilan)} kritik-KAPISIZ kalem kapı ağacında id\'siyle ANILIYOR: '
              f'{", ".join(sorted(anilan)[:6])}{" …" if len(anilan) > 6 else ""}')
        print('     ⇒ ya kapı yazılmış ve kayıt bayat, ya da id başka bağlamda geçiyor. '
              'Anmak çivilemek DEĞİLDİR — gövdesi okunmadan damga verilmez.')
    print('   · ⚠ SINIR: bu nöbet damganın KANIT TAŞIDIĞINI ölçer, kanıtın DOĞRU '
          'olduğunu değil.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
