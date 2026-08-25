#!/usr/bin/env python3
"""
ABONELİK BİTİŞ DİLİ NÖBETİ — "Expires" bir DURUMDUR, bir tarih değil (GEREK-0245)

═══ KAPATILAN KUSUR ════════════════════════════════════════════════════════
`SubscriptionStatus` bu kusuru çoktan düzeltmişti: etiket DURUMU okuyor
(`isAutoRenewing ? "Renews" : "Expires"`) ve gerekçesi dosyada yazılı —
*"ödemiş abone 'aboneliğim bitiyor' sanıp ya iptal eder ya İKİNCİ KEZ satın
alır."*

Ama `CaravanSection` **aynı tarihi** basıyor ve durumu HİÇ sormuyordu:
otomatik yenilenen bir abonelikte kart **"Expires today" / "Bugün doluyor"**
yazıyordu. Bir yüzey doğruyu, ikizi yalanı söylüyordu.

⚠ Bu tam olarak [[feedback_ikiz_ekran]]ın tanımıdır: *tek yerde kapatılan
kusur İKİZİNDE yaşar.* Ve ikizi bulan şey bir denetim değil, kuralın kendi
ikinci yarısıydı — GEREK-0245 birebir *"iki yüzey tek formülü kullanmalı"*
diyor ve o yarı hiç ölçülmemişti.

═══ NE ÇİVİLER ═════════════════════════════════════════════════════════════
Bir abonelik BİTİŞ TARİHİ (`expiryDate`) basan her yüzey, aynı gövdede
`isAutoRenewing` durumunu OKUMALIDIR. Tarihi gösterip durumu sormamak,
yenilenen bir aboneliği "bitiyor" diye ilan etmektir.

⚠ KAPSAM SINIRI (yazılı): nöbet `isAutoRenewing`in OKUNDUĞUNU ölçer, doğru
KULLANILDIĞINI değil. Etiketin gerçekten değiştiği ancak gövde okunarak
bilinir — bu nöbet o okumayı zorunlu kılar, yerine geçmez.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IOS = KOK / 'CryptoHighway'

sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

# Abonelik bitiş tarihini KULLANAN satır (yorumsuz gövdede).
KULLANIM = re.compile(r'\bexpiryDate\b')

# 🔴 M1 MUTASYONU BURADAN KAÇTI (2026-08-25). İlk desen `\bisAutoRenewing\b`
# idi — yani ADI arıyordu. Mutasyon durumu `isAutoRenewing: false` diye SABİT
# geçirdi ve fonksiyon imzasında etiketi bıraktı; sembol dosyada geçmeye devam
# etti ve nöbet YEŞİL kaldı.
#
# Bir adın varlığı, o değerin OKUNDUĞUNU kanıtlamaz. Desen artık bir ERİŞİM
# arıyor: `sub.isAutoRenewing` · `sub?.isAutoRenewing` · `$0.isAutoRenewing`.
# (Aynı aile: [[feedback_yokluk_iddiasi]] — sembolü yanlış bağlamda aramak.)
DURUM = re.compile(r'[\w\)\]]\s*\??\.\s*isAutoRenewing\b')

# Bitiş tarihi taşımayan, adı benzeyen alanlar bu nöbetin dışındadır
# (ör. bir tarih SEÇİCİ — abonelik durumu diye bir şey yok orada).
MUAF_DESEN = re.compile(r'expiryDatePicker|DatePicker')

# ⚠ KAPSAM: YÜZEYLER. Bir DTO/servis tarihi GÖSTERMEZ, TANIMLAR —
# `SubscriptionStatusService`te `let expiryDate: Date?` bir alan bildirimidir
# ve orada "durumu oku" demek anlamsızdır. Nöbetin ilk yazımı onu yüzey sandı
# ve doğru kodu suçladı. Kural yüzeyin kuralıdır: *tarihi BASAN* yer durumu
# okumak zorundadır.
VERI_KATMANI = re.compile(r'/(Service|Model|Extensions&Enums|Utils)/')


def main() -> int:
    swift = sorted(IOS.rglob('*.swift'))
    if len(swift) < 400:
        print(f'🔴 VAKUM: {len(swift)} Swift dosyası (≥400 beklenir).')
        return 1

    kullanan: list[tuple[Path, int]] = []
    for p in swift:
        try:
            ham = p.read_text(encoding='utf-8', errors='ignore')
        except OSError:
            continue
        kod = yorumsuz(ham)
        n = len(KULLANIM.findall(kod))
        if n and not MUAF_DESEN.search(kod) and not VERI_KATMANI.search(str(p)):
            kullanan.append((p, n))

    if not kullanan:
        print('🔴 VAKUM: `expiryDate` kullanan tek bir yüzey bile bulunamadı — '
              'alan adı değişmiş olabilir; "temiz" ile "bakamadım" aynı değildir.')
        return 1

    # 🔴 GRANÜLERLİK: DOSYA DEĞİL PENCERE (2026-08-25, M1 ikinci kez kaçtıktan
    # sonra). Dosya bazlı arama yetmiyordu: `CaravanSection` başka bir yerde
    # (auto-renew çipi) zaten `sub?.isAutoRenewing` okuyor, o yüzden tarihi
    # basan satır durumu HİÇ sormasa bile dosya "temiz" görünüyordu.
    # Soru dosyanın değil, O SATIRIN sorusudur: *bu tarihi basan ifade,
    # durumu okuyor mu?*
    # Pencere 4'ten 10'a: gerçek kodda durum okuması ile tarihin basıldığı satır
    # arasında birkaç satır olabiliyor (SubscriptionStatus'ta 5). 10 hâlâ dar —
    # M1 mutasyonunda erişim 68 satır uzakta ve yakalanıyor.
    PENCERE = 10
    ihlal = []
    for p, n in kullanan:
        satirlar = yorumsuz(p.read_text(encoding='utf-8', errors='ignore')).split('\n')
        for i, satir in enumerate(satirlar):
            if not KULLANIM.search(satir):
                continue
            blok = '\n'.join(satirlar[max(0, i - PENCERE):i + PENCERE + 1])
            if DURUM.search(blok):
                continue
            ihlal.append(
                f'{p.relative_to(IOS)}:{i + 1} — abonelik bitiş tarihi basılıyor ama '
                f'±{PENCERE} satırlık pencerede `isAutoRenewing` ERİŞİMİ yok.\n'
                f'       satır: {satir.strip()[:80]}\n'
                '       ⇒ Otomatik yenilenen bir abonelikte "Expires/doluyor" YALANDIR.\n'
                '       Emsal: SubscriptionStatus.swift — `isAutoRenewing ? renewsOn : expiresOn`.'
            )

    if ihlal:
        print(f'🔴 ABONELİK BİTİŞ DİLİ: {len(ihlal)} İHLAL')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ ABONELİK BİTİŞ DİLİ TEMİZ — {len(kullanan)} yüzeyin hepsi '
          '`isAutoRenewing` durumunu okuyor')
    print('   · ⚠ SINIR: durumun OKUNDUĞU ölçülür, doğru KULLANILDIĞI değil.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
