#!/usr/bin/env python3
"""
YAŞ KAPISI NÖBETİ — istemci eşiği TEK, 17 ve yerelleştirilmiş (2026-09-04, F18.1)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Sunucu 17 yaşı tek kapıda zorluyor (`user.mapper.ts` MIN_SIGNUP_AGE, bekçisi
`tests/user/yas-esigi-tek-kapi.test.ts`). iOS tarafında aynı eşik
`AgeGateField.minimumAge` ve iki ekran (StartView · GuestEntryView) onu
paylaşıyor — ama bunu ölçen HİÇBİR nöbet yoktu: "Kopyala-yapıştır YASAK"
kuralı AgeGateField'ın başlık yorumunda yazılıydı, bekçisi yoktu (sunucudaki
2026-08-24 öncesi durumun ikizi). Ayrıca hata metni İngilizce SABİTTİ
("You must be at least 17…") — `auth.fault.ageGate` anahtarı EN+TR'de
varken kullanılmıyordu; Türkçe oyuncu İngilizce uyarı görüyordu.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
  1. `AgeGateField.minimumAge == 17` (sunucunun aynası; ikinci bir sayı yok)
  2. StartView ve GuestEntryView `AgeGateField(` kullanır (iki ekran, tek alan)
  3. AgeGateField dışında hiçbir Swift dosyası `minimumAge =` tanımlamaz ya da
     yaş için `>= 17` / `< 17` karşılaştırması yazmaz (ikinci eşik doğmasın)
  4. Hata metni `AppLocale.t("auth.fault.ageGate")`ten gelir; İngilizce
     sabit "at least 17" AgeGateField'da yoktur; anahtar EN ve TR'de tanımlı
  5. Vakum: dosyalar var, eşik satırı gerçekten okundu

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ALAN = KOK / 'CryptoHighway/View/Auth/AgeGateField.swift'
EKRANLAR = [
    KOK / 'CryptoHighway/View/Auth/CreateAccount/StartView.swift',
    KOK / 'CryptoHighway/View/Auth/GuestEntryView.swift',
]
STRINGS = [
    KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings',
    KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings',
]
SWIFT_KOK = KOK / 'CryptoHighway'
ESIK = 17
ANAHTAR = 'auth.fault.ageGate'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    ihlal: list[str] = []
    for p in [ALAN, *EKRANLAR, *STRINGS]:
        if not p.exists():
            print(f'❌ yas_kapisi_guard: {p.relative_to(KOK)} YOK — nöbet KÖR')
            return 1

    alan = yorum_maskele(ALAN.read_text(encoding='utf-8'))
    m = re.search(r'static\s+let\s+minimumAge\s*=\s*(\d+)', alan)
    if not m:
        print('❌ yas_kapisi_guard: `AgeGateField.minimumAge` satırı okunamadı — nöbet KÖR (vakum)')
        return 1
    if int(m.group(1)) != ESIK:
        ihlal.append(f'AgeGateField.minimumAge = {m.group(1)} — sunucu eşiği {ESIK}')

    for e in EKRANLAR:
        if 'AgeGateField(' not in yorum_maskele(e.read_text(encoding='utf-8')):
            ihlal.append(f'{e.relative_to(KOK)} AgeGateField kullanmıyor (ikinci eşik doğar)')

    # 3 — ikinci eşik: AgeGateField dışında minimumAge tanımı ya da yaş karşılaştırması
    for sw in SWIFT_KOK.rglob('*.swift'):
        if sw == ALAN:
            continue
        kod = yorum_maskele(sw.read_text(encoding='utf-8', errors='ignore'))
        if re.search(r'\bminimumAge\s*=\s*\d+', kod):
            ihlal.append(f'{sw.relative_to(KOK)} kendi `minimumAge` sayısını tanımlıyor')
        if re.search(r'\bage\s*(>=|<)\s*1[0-9]\b', kod):
            ihlal.append(f'{sw.relative_to(KOK)} yaş karşılaştırmasını kendisi yazıyor (`age >= N`)')

    # 4 — metin yerelden
    if f'AppLocale.t("{ANAHTAR}")' not in alan:
        ihlal.append(f'AgeGateField hata metni `AppLocale.t("{ANAHTAR}")` kullanmıyor')
    if re.search(r'at least 1[0-9] years', alan):
        ihlal.append('AgeGateField İngilizce sabit yaş metni taşıyor')
    for s in STRINGS:
        if f'"{ANAHTAR}"' not in s.read_text(encoding='utf-8', errors='ignore'):
            ihlal.append(f'{s.relative_to(KOK)} `{ANAHTAR}` anahtarını taşımıyor')

    if ihlal:
        print('❌ YAŞ KAPISI NÖBETİ — ihlal:')
        for i in ihlal:
            print(f'   · {i}')
        return 1
    print(f'✅ yas_kapisi_guard: tek eşik {ESIK} · 2 ekran AgeGateField · metin `{ANAHTAR}` (EN+TR)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
