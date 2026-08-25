#!/usr/bin/env python3
"""
TRAUMA SÖZLÜĞÜ NÖBETİ — sarsıntı merdiveni tek kaynaktan gelir (2026-08-25)

═══ KAPATILAN KUSUR ════════════════════════════════════════════════════════
Görsel vizyonun #16 kalemi ("Foundations of Feel") *"a normalized trauma value
with a **documented vocabulary**"* istiyordu. Ölçüm: `.screenShake` **yedi**
yerden post ediliyordu ve yedisi de **çıplak sabitti** — 0.22→0.55 · 0.40 ·
0.50 · 0.60 · 0.70 · 0.45→0.72 · 0.85.

🔬 **VE SÜRPRİZ: MERDİVEN ZATEN DOĞRUYDU.** Yedi değer sıralanınca tutarlı bir
hiyerarşi çıktı; kimse bozmamıştı. Yani kusur bir YANLIŞ DEĞER değil,
**görünmezlikti**: hiyerarşi hiçbir yerde yazılı olmadığı için sekizinci olayı
ekleyecek kişi yedi dosyayı karşılaştırmak zorundaydı — ve yapmayacaktı.

Ve bu kusur sınıfı bu depoda **sessizdir**: yanlış bir sarsıntı şiddeti hiçbir
testi kırmaz, hiçbir ekranı boşaltmaz, hiçbir logu kirletmez. Yalnız oyuncu,
küçük bir anın büyük bir an kadar ağır indiğini hisseder ve hiyerarşi ölür.
([[feedback_muhur_kapsami_tiptir]] — sözlük elle yazılmaz, TEK KAYNAKTAN gelir.)

═══ NE ÇİVİLER ═════════════════════════════════════════════════════════════
1. `.screenShake` post eden hiçbir yer **çıplak sayı** taşıyamaz — magnitude
   `TraumaScale.` üzerinden gelmeli.
2. `TraumaScale.merdiven` dizisi **monoton artan** olmalı (Swift tarafındaki
   `dogrula()` ile aynı iddia; burada da ölçülür ki DEBUG koşmadan da bilinsin).
3. Merdivende adı geçen her sabit gerçekten **tanımlı** olmalı — sözlüğün
   kendisi bayatlarsa nöbet yeşil kalamaz.
4. Motorun clamp tavanı (`min(1.0, …)`) ile merdivenin tepesi uyumlu olmalı;
   aksi hâlde en ağır olay sessizce kırpılır ve merdivenin tepesi YALAN olur.

⚠ MUAFİYET (bir tane, ve gerekçeli): `TraumaShakeModifier` içindeki
`?? 0.4` **bir basamak değildir** — object'i okunamayan bozuk bir post'un
düşeceği yerdir. Sözlükten gelmesi onu meşru bir olaymış gibi gösterirdi.

⚠ KAPSAM SINIRI (yazılı): bu nöbet magnitude'ün NEREDEN geldiğini ölçer,
DOĞRU OLDUĞUNU değil. "MUGETSU supernova'dan hafif olmalı" bir tasarım
hükmüdür; nöbet yalnız hükmün tek yerde ve okunabilir durmasını sağlar.

Mutasyonla kanıtlandı (M1 çıplak sabit · M2 merdiven sırası · M3 eksik sabit).
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

IOS = KOK / 'CryptoHighway'
SOZLUK = IOS / 'Components' / 'Animations' / 'TraumaScale.swift'
MOTOR = IOS / 'Components' / 'Animations' / 'TraumaShake.swift'

# `.screenShake` post eden çağrı — object'i çok satırlı olabilir.
POST = re.compile(r'post\(\s*name:\s*\.screenShake\s*,\s*object:\s*(.{0,160}?)\)\s*$',
                  re.S | re.M)
# Çıplak sayı: `CGFloat(0.7)` · `0.85` · `CGFloat(x ? 0.85 : 0.4)`
CIPLAK = re.compile(r'\d+\.\d+')
SABIT = re.compile(r'static let (\w+):\s*CGFloat\s*=\s*([\d.]+)')
MERDIVEN_SATIR = re.compile(r'\(\s*"(\w+)"\s*,\s*(\w+)\s*\)')


def main() -> int:
    if not SOZLUK.is_file():
        print(f'🔴 SÖZLÜK YOK: {SOZLUK.relative_to(KOK)} — '
              'merdiven olmadan bu kapı kurulamaz.')
        return 1

    kod = yorumsuz(SOZLUK.read_text(encoding='utf-8'))
    sabitler = {m.group(1): float(m.group(2)) for m in SABIT.finditer(kod)}
    if len(sabitler) < 5:
        print(f'🔴 VAKUM: sözlükte yalnız {len(sabitler)} sabit bulundu (≥5 beklenir) — '
              'ayrıştırıcı bozulmuş olabilir.')
        return 1

    hatalar: list[str] = []

    # ── 2+3. MERDİVEN: monoton VE her adı tanımlı ────────────────────────
    blok = kod.split('static let merdiven', 1)
    if len(blok) < 2:
        hatalar.append('`merdiven` dizisi YOK — sözlüğün kendi sırası yazılmamış.')
        basamaklar = []
    else:
        # 🔴 İLK YAZIM BURADA VAKUM ÜRETTİ (2026-08-25, M0'da yakalandı):
        # `split(']', 1)` diziyi değil TİP BİLDİRİMİNİ kesiyordu
        # (`[(ad: String, deger: CGFloat)]` — ilk `]` orada). Sonuç boş liste,
        # ve boş liste aşağıdaki `if basamaklar and …` koşulunu HİÇ
        # çalıştırmıyordu ⇒ **hiçbir basamak bulunamadığında nöbet YEŞİL**.
        # Aracın başarısızlığı başarısıyla aynı şekle sahipti
        # ([[feedback_vakum_basari]] · `all([])` ailesi).
        # Düzeltme İKİ parçalı: atamadan sonrasını kes VE boşluğu KIRMIZI yap.
        govde = blok[1].split('= [', 1)[-1].split(']', 1)[0]
        basamaklar = MERDIVEN_SATIR.findall(govde)
    if len(basamaklar) < 5:
        hatalar.append(f'`merdiven` yalnız {len(basamaklar)} basamak taşıyor (≥5 beklenir) — '
                       'boş/eksik merdiven bir kanıt değil, bir KÖRLÜKTÜR.')

    onceki_ad, onceki = None, None
    for etiket, sembol in basamaklar:
        if etiket != sembol:
            hatalar.append(f'basamak etiketi sembolüyle uyuşmuyor: "{etiket}" ↔ {sembol} '
                           '— ad ile değer ayrışırsa merdiven okunamaz.')
        if sembol not in sabitler:
            hatalar.append(f'`{sembol}` merdivende var ama TANIMLI DEĞİL — '
                           'bayat basamak, sözlüğü yalancı yapar.')
            continue
        d = sabitler[sembol]
        if onceki is not None and d < onceki:
            hatalar.append(f'MERDİVEN BOZUK: {sembol} ({d}) < {onceki_ad} ({onceki}) — '
                           'sıra anlamlıdır; küçük an büyük andan ağır inemez.')
        onceki_ad, onceki = sembol, d

    # ── 4. TAVAN motorun clamp'iyle uyumlu mu ────────────────────────────
    if onceki is not None and onceki > 1.0:
        hatalar.append(f'TAVAN KIRPILIR: {onceki_ad}={onceki} > 1.0 — motorun '
                       '`min(1.0, …)` clamp\'i en ağır olayı sessizce kısar.')

    # ── 1. ÇAĞRI YERLERİ: çıplak sayı yasak ──────────────────────────────
    cagri = 0
    for p in sorted(IOS.rglob('*.swift')):
        if p == MOTOR:
            continue                      # muafiyet: `?? 0.4` bir basamak değil
        k = yorumsuz(p.read_text(encoding='utf-8', errors='ignore'))
        for m in POST.finditer(k):
            cagri += 1
            arg = m.group(1)
            if 'TraumaScale.' in arg:
                continue
            if CIPLAK.search(arg):
                hatalar.append(
                    f'{p.relative_to(IOS)} — `.screenShake` ÇIPLAK SAYIYLA post ediliyor:\n'
                    f'         object: {arg.strip()[:90]}\n'
                    '         ⇒ magnitude `TraumaScale.` üzerinden gelmeli; merdivene\n'
                    '           girmeyen bir olay hiyerarşiyi sessizce bozar.')

    if cagri < 4:
        print(f'🔴 VAKUM: yalnız {cagri} `.screenShake` post\'u bulundu (≥4 beklenir) — '
              'desen bozulmuş olabilir, "temiz" ile "bakamadım" aynı şekle geldi.')
        return 1

    if hatalar:
        print(f'🔴 TRAUMA SÖZLÜĞÜ: {len(hatalar)} İHLAL')
        for h in hatalar:
            print(f'   ✕ {h}')
        return 1

    print(f'✅ TRAUMA SÖZLÜĞÜ TEMİZ — {len(basamaklar)} basamak monoton '
          f'({basamaklar[0][1]}={sabitler[basamaklar[0][1]]:g} → '
          f'{onceki_ad}={onceki}) · {cagri} çağrı yerinin hepsi sözlükten okuyor')
    print('   · ⚠ SINIR: nöbet magnitude\'ün NEREDEN geldiğini ölçer, DOĞRU olduğunu değil.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
