#!/usr/bin/env python3
"""
GİZLİLİK + UGC YASAKLARI — GEREK-0069 · GEREK-0247 (2026-08-24)

═══ İKİ KURAL, TEK SINIF ════════════════════════════════════════════════════
  GEREK-0069  "Ham MXMetricPayload.jsonRepresentation() gönderilemez;
               istemcide özetlenmeli."
  GEREK-0247  "Defteri oyun yazar; oyuncu yazamaz (UGC yasağı)."

İkisi de bugün KARŞILANIYOR ve ikisinin de kapısı YOKTU (ölçüldü 2026-08-24).
Ortak sınıf: her ikisi de App Store'a verilmiş bir TAAHHÜDÜ tutuyor ve her
ikisi de tek satırlık iyi niyetli bir eklemeyle çiğnenebilir.

═══ GEREK-0069 — niye ham payload yasak ═════════════════════════════════════
`CrashDiagnostics.swift`in kendi notu: gizlilik sayfası *"no third-party
advertising or tracking SDKs"* taahhüdü taşıyor. MetricKit Apple'ın KENDİ
tanısıdır ve meşrudur — ama `jsonRepresentation()` çağrısı ham tanıyı bir
bütün olarak dışarı taşır: çağrı yığınları, ikili adresler, cihaz durumu.
Bugün yalnız SINIFLANDIRMA gönderiliyor (`sig` · `exc` · `kind` · `ms`).

Kural: özetle, ham gönderme. Tek satır fark yeter.

═══ GEREK-0247 — niye defter türetilmiş kalmalı ═════════════════════════════
`RecordsLedger` tamamen client-side TÜRETME (`lfaPeakCombo` + `signalProgress`)
— oyuncu oraya bir şey YAZAMAZ. Bu, App Store'un UGC moderasyon yükümlülüğünü
yapısal olarak konusuz bırakır: moderasyon gerektiren bir içerik hiç doğmaz.
Deftere serbest metin girişi eklenirse yükümlülük ANINDA doğar ve
başvurudaki cevap yanlışa döner.

⚠ Bu nöbet kullanıcı adını hedeflemez — o ayrı bir yüzey ve kendi kuralı var.
Burada çivilenen şey: DEFTERİN kaynağı türetmedir, girdi değil.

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
DEFTER = [
    'CryptoHighway/Model/RecordsLedger.swift',
]


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    if not KAYNAK.is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: {KAYNAK} YOK')
        return 1

    ihlal: list[str] = []
    tarandi = 0

    # ── GEREK-0069: ham tanı gönderimi
    ham_isabet: list[str] = []
    for kok, _, fs in os.walk(KAYNAK):
        if '/build/' in kok:
            continue
        for f in sorted(fs):
            if not f.endswith('.swift'):
                continue
            yol = Path(kok) / f
            try:
                g = yorum_maskele(io.open(yol, encoding='utf-8', errors='ignore').read())
            except Exception:
                continue
            tarandi += 1
            for i, l in enumerate(g.split('\n')):
                if re.search(r'\.jsonRepresentation\s*\(', l):
                    # 2026-09-05 (F20 · 20.17) — TEK MEŞRU KULLANIM: ham JSON
                    # İSTEMCİDE özetlenir (`CrashFrames.ozetle`), dışarı yalnız
                    # kendi binary'mizin hex ofsetleri (≤5) + dSYM UUID gider —
                    # kuralın kendi cümlesi ("istemcide özetlenmeli"). Kapalı küme
                    # ve sızıntı nöbeti: tools/numbers/cokus_cerceve_guard.py.
                    # Aynı satırda `CrashFrames.ozetle(json:` yoksa ham gönderim
                    # şüphesi = ihlal (ham `Data` bir değişkene alınamaz).
                    if re.search(r'CrashFrames\.ozetle\(json:\s*[\w.]+\.callStackTree\.jsonRepresentation\(\)\)', l):
                        continue
                    ham_isabet.append(f'{yol.relative_to(KOK)}:{i + 1}')

    # 🔴 VAKUM: hiç dosya taranmadıysa "temiz" DENMEZ.
    if tarandi < 100:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {tarandi} .swift tarandı — kaynak ağacı şüpheli')
        return 1

    if ham_isabet:
        ihlal.append(
            'GEREK-0069 — HAM TANI GÖNDERİMİ: `jsonRepresentation()` çağrısı var.\n'
            '       Ham MetricKit payload\'ı çağrı yığınlarını ve cihaz durumunu\n'
            '       bir bütün olarak dışarı taşır; gizlilik sayfasının\n'
            '       "no third-party tracking" taahhüdüyle çelişir.\n'
            '       Yapılacak: SINIFLANDIRMA gönder (sig · exc · kind · ms), ham DEĞİL.'
        )
        for x in ham_isabet[:6]:
            ihlal.append(f'         {x}')

    # ── GEREK-0247: defter türetilmiş kalmalı (girdi yüzeyi doğmasın)
    for rel in DEFTER:
        p = KOK / rel
        if not p.is_file():
            ihlal.append(f'GEREK-0247 — `{rel}` YOK: defter taşınmış olabilir, kural adresini kaybetti')
            continue
        g = yorum_maskele(io.open(p, encoding='utf-8', errors='ignore').read())
        girdi = [x for x in ('TextField', 'TextEditor', 'UITextField', 'UITextView') if x in g]
        if girdi:
            ihlal.append(
                f'GEREK-0247 — DEFTERE GİRDİ YÜZEYİ EKLENDİ ({", ".join(girdi)}).\n'
                '       Defteri oyun yazar, oyuncu yazamaz. Serbest metin girişi\n'
                '       App Store UGC moderasyon yükümlülüğünü ANINDA doğurur ve\n'
                '       başvuruda verilen cevabı yanlışa çevirir.'
            )

    if ihlal:
        print('🔴 GİZLİLİK/UGC TAAHHÜDÜ KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ GİZLİLİK + UGC TEMİZ (ham tanı gönderimi 0 · defter türetilmiş · '
          f'{tarandi} .swift tarandı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
