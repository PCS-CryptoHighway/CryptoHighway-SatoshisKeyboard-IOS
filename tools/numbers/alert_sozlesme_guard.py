#!/usr/bin/env python3
"""
ALERT SÖZLEŞMESİ NÖBETİ — "yalnız OK" bir çıkmazdır (2026-08-29).

═══ KURAL ════════════════════════════════════════════════════════════════════
Planın yazılı sözleşmesi: *her alert (1) ne olduğunu söyler, (2) ne
yapılacağını söyler, (3) en az bir **İLERLETEN** aksiyon taşır. Yalnız "OK"
taşıyan alert bir ÇIKMAZDIR.*

Bu kural bu depoda tek tek EL İLE uygulandı — T0-8 (kayıt çıkmazı) ·
2026-08-17 (hesap silme reauth · silme hatası) · 2026-08-22 (misafir bağlama
"zaten kayıtlı") — ve her düzeltme kodda tarihli gerekçesiyle duruyor.

🔴 AMA KURALI KORUYAN NÖBET YOKTU. Kardeş nöbet `rdl_alert_guard` yalnız
alert SAYISINI mandallıyor (RDL markasızlık gerekçesi). Sayı mandalı bir
alert'in YERİNE "yalnız OK" bir başkası konmasını görmez: toplam aynı kalır,
sözleşme sessizce ölür.

═══ NE ÖLÇER ═════════════════════════════════════════════════════════════════
Yalnız HATA sınıfı alert'ler (başlığı/bağlaması hata olanlar). Onay ve
yıkıcı-eylem alert'leri kapsam DIŞI: orada tek "İptal/Sil" ikilisi zaten
doğru sunumdur.

Bir hata alert'i şu üçünden BİRİNİ taşımalı:
  · en az İKİ aksiyon (biri ilerletir, biri kapatır), ya da
  · gövdesinde bir ilerleten çağrı (router/push/CTA/retry/resend/link), ya da
  · satır içi `ALERT-SÖZLEŞME-MUAF:` mührü + gerekçe.

⚠ BLOK EŞLEMELİ TARAMA — ve bu bir titizlik değil, ölçülmüş bir zorunluluk:
ilk elle denemem 14 satırlık pencere kullandı ve **5 alert'in 5'ini de**
yanlışlıkla "çıkmaz" gösterdi; beşi de zaten sözleşmeliydi ve düzeltmeleri
kodda yazılıydı. Pencere, butonlardan ÖNCE kesiyordu. Nöbet artık kapanan
paranteze kadar okur ([[feedback_ham_sayi_yaniltir]]).

═══ VAKUM KORUMASI ═══════════════════════════════════════════════════════════
Yol yanlışsa tarama 0 isabet döner ve "hiç çıkmaz yok, tebrikler" derdi —
aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahiptir. Bugün ölçülen hata
alert'i sayısı TABAN olarak çivili; altına düşerse çıkış 2 (nöbet KOŞMADI).

Çıkış: 0 temiz · 1 çıkmaz alert var · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DIZINLER = ['CryptoHighway/View', 'CryptoHighway/Components', 'CryptoHighway/NewComponents']

# Bugün ölçülen hata-alert'i sayısı. Tarama bundan AZ bulursa araç kırıktır.
TABAN_HATA_ALERT = 8

HATA = re.compile(r'error|Error|hata|failed|Failed', re.I)
ONAY = re.compile(r'destructive|Delete|Sil\b|Sign ?Out|Çıkış yap', re.I)
ILERLETEN = re.compile(
    r'router\.|push[A-Z]|\.cta|retry|Retry|resend|Resend|signIn|forgot|link|Link|'
    r'dismiss\s*\(\s*\)\s*;?\s*\w+\(|Bridge|bridge', re.I)
MUAF = re.compile(r'ALERT-SÖZLEŞME-MUAF:')


def kodu_ayikla(src: str) -> str:
    bloksuz = re.sub(r'/\*[\s\S]*?\*/', lambda m: re.sub(r'[^\n]', ' ', m.group()), src)
    out = []
    for satir in bloksuz.split('\n'):
        i = satir.find('//')
        out.append(satir if i < 0 else (satir[:i] if satir[:i].count("'") % 2 == 0 else satir))
    return '\n'.join(out)


def blok(metin: str, bas: int) -> str:
    """`.alert(` konumundan kapanan son parantez/süslü ayraca kadar oku."""
    derinlik = 0
    i = bas
    basladi = False
    while i < len(metin):
        c = metin[i]
        if c in '({':
            derinlik += 1
            basladi = True
        elif c in ')}':
            derinlik -= 1
            if basladi and derinlik <= 0:
                # kapanıştan sonra bir trailing closure gelebilir
                kalan = metin[i + 1:i + 400]
                m = re.match(r'\s*\{', kalan)
                if m:
                    i += 1 + m.end()
                    derinlik = 1
                    continue
                return metin[bas:i + 1]
        i += 1
    return metin[bas:]


def main() -> int:
    dosyalar = []
    for d in DIZINLER:
        p = KOK / d
        if p.exists():
            dosyalar.extend(sorted(p.rglob('*.swift')))
    if not dosyalar:
        print(f'🔴 VAKUM: taranacak dosya YOK — yollar bozulmuş ({DIZINLER}).')
        return 2

    hata_alert = 0
    cikmazlar = []
    for f in dosyalar:
        k = kodu_ayikla(f.read_text(encoding='utf-8', errors='ignore'))
        for m in re.finditer(r'\.alert\(', k):
            g = blok(k, m.start())
            if not HATA.search(g):
                continue
            if ONAY.search(g) and not HATA.search(g[:200]):
                continue  # yıkıcı onay — kapsam dışı
            hata_alert += 1
            if MUAF.search(g):
                continue
            aksiyon = len(re.findall(r'Button\(|\.default\(|\.destructive\(', g))
            if aksiyon >= 2 or ILERLETEN.search(g):
                continue
            satir = k[:m.start()].count('\n') + 1
            cikmazlar.append(f'{f.relative_to(KOK)}:{satir}')

    if hata_alert < TABAN_HATA_ALERT:
        print(f'🔴 VAKUM: yalnız {hata_alert} hata-alert\'i bulundu, taban {TABAN_HATA_ALERT}.\n'
              '   Tarama kırılmış olabilir — "temiz" hükmü VERİLMEZ.')
        return 2

    if cikmazlar:
        print('🔴 ALERT SÖZLEŞMESİ İHLALİ — "yalnız OK" bir çıkmazdır:')
        for c in cikmazlar:
            print(f'   ✕ {c}')
        print('   Her hata alert\'i ya İKİ aksiyon ya bir İLERLETEN çağrı taşır;\n'
              '   gerekçeli istisna için satır içi `ALERT-SÖZLEŞME-MUAF:` mührü.')
        return 1

    print(f'✅ ALERT SÖZLEŞMESİ TEMİZ ({hata_alert} hata alert\'i · hepsi ilerleten aksiyon taşıyor)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
