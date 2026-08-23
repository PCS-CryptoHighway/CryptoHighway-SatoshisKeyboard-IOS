#!/usr/bin/env python3
"""
SUBMISSION PLIST SÖZLEŞMESİ — GEREK-0028 · 0029 · 0035 (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Üç compliance kuralı KODDA KARŞILANIYORDU ama hiçbirinin kapısı yoktu:

  GEREK-0028  `aps-environment` production olmalı
  GEREK-0029  deprecated `NSUserNotificationsUsageDescription` bulunmamalı
  GEREK-0035  analytics/tracking SDK eklenemez;
              `NSUserTrackingUsageDescription` bulunmamalı

Üçü de **Apple ret riski** ve üçü de tek satırlık bir düzenlemeyle sessizce
bozulur: `production` → `development` yazmak bir karakter işi, ve bildirimler
TestFlight'ta çalışmaya devam ettiği için kimse fark etmez — yayında patlar.
`NSUserTrackingUsageDescription` ise bir SDK'nın yan etkisi olarak plist'e
kendi kendine düşebilir; o an ATT diyaloğu zorunlu hâle gelir ve
*"analytics SDK yok"* beyanı yalana döner.

Bu nöbet, kuralları KARŞILAYAN mevcut hâli çiviler — yani korunan bir kusur
değil, bir DÜZELTMENİN KALICILIĞIDIR.

⚠ SDK taraması `Package.resolved` + `project.pbxproj` üzerinden yapılır;
Swift kaynağındaki kelime eşleşmeleri KULLANILMAZ. Sebep ölçüldü: "Adjust
allocations…" metni ve `wrench.adjustable.fill` sembolü, naif bir
`Adjust` aramasında iki YANLIŞ POZİTİF üretiyor. Bir bağımlılık sorusu
bağımlılık dosyasına sorulur ([[feedback-ham-sayi-yaniltir]]).
"""
import plistlib
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PLIST = KOK / 'CryptoHighway/Info.plist'
ENTITLEMENTS = KOK / 'CryptoHighway/CryptoHighway.entitlements'
PBXPROJ = KOK / 'CryptoHighway.xcodeproj/project.pbxproj'

# Bağımlılık dosyalarında aranan izleyici/analitik paketleri.
YASAK_PAKET = re.compile(
    r'FirebaseAnalytics|GoogleAnalytics|Amplitude|Mixpanel|AppsFlyer|'
    r'adjust-ios|AdjustSdk|Branch|Segment|Sentry|Bugsnag|Datadog',
    re.I,
)
YASAK_PLIST_ANAHTAR = [
    ('NSUserNotificationsUsageDescription', 'GEREK-0029', 'deprecated anahtar'),
    ('NSUserTrackingUsageDescription', 'GEREK-0035', 'ATT diyaloğunu ZORUNLU kılar'),
]


def main() -> int:
    hatalar = []

    # ── VAKUM: üç dosya da okunabilmeli, yoksa "temiz" DENMEZ ───────────
    for p in (PLIST, ENTITLEMENTS):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} YOK')
            return 1

    try:
        info = plistlib.loads(PLIST.read_bytes())
        ent = plistlib.loads(ENTITLEMENTS.read_bytes())
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: plist ayrıştırılamadı — {e}')
        return 1
    # plist boş çözülürse iddia boşluğa bakar.
    if not info or not ent:
        print('🔴 ÖLÇÜLEMEDİ: plist BOŞ çözüldü — biçim değişmiş olabilir')
        return 1

    # ── GEREK-0028 ──────────────────────────────────────────────────────
    aps = ent.get('aps-environment')
    if aps != 'production':
        hatalar.append(
            f'GEREK-0028: `aps-environment` = {aps!r} — YAYINDA `production` olmalı '
            '(TestFlight\'ta çalışmaya devam eder, yayında bildirim ÖLÜR)')

    # ── GEREK-0029 + 0035 (plist anahtarları) ───────────────────────────
    for anahtar, gerek, neden in YASAK_PLIST_ANAHTAR:
        if anahtar in info:
            hatalar.append(f'{gerek}: `{anahtar}` Info.plist\'te VAR — {neden}')

    # ── GEREK-0035 (bağımlılık tarafı) ──────────────────────────────────
    kaynaklar = []
    for aday in (PBXPROJ, *KOK.rglob('Package.resolved')):
        if aday.is_file() and 'build/' not in str(aday):
            kaynaklar.append(aday)
    if not kaynaklar:
        print('🔴 ÖLÇÜLEMEDİ: bağımlılık dosyası (pbxproj/Package.resolved) bulunamadı')
        return 1
    for f in kaynaklar:
        try:
            t = f.read_text(encoding='utf-8', errors='ignore')
        except Exception:
            continue
        for m in set(YASAK_PAKET.findall(t)):
            hatalar.append(
                f'GEREK-0035: izleyici/analitik paketi `{m}` → {f.name} '
                '("analytics SDK yok" beyanı yalana döner)')

    if hatalar:
        print('🔴 SUBMISSION PLIST SÖZLEŞMESİ')
        for h in hatalar:
            print(f'   🔴 {h}')
        print('   ⚠ Üçü de APPLE RET riski — submission açıkken.')
        return 1

    print(f'✅ SUBMISSION PLIST TEMİZ (aps={aps} · yasak anahtar 0 · '
          f'{len(kaynaklar)} bağımlılık dosyası tarandı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
