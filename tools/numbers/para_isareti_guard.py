#!/usr/bin/env python3
"""
PARA İŞARETİ NÖBETİ — GEREK-0018 · 0019 · 0085'in kapısı (2026-08-25)

═══ ÇİVİLENEN KURALLAR ══════════════════════════════════════════════════════
· **GEREK-0018** — `$` sembolü, oyunun *"gerçek para yok"* (SIMULATED)
  iddiasını GÖRSEL OLARAK çürütecek biçimde kullanılamaz.
· **GEREK-0019** — Gerçek para fiyatının göründüğü yüzeyde (`PurchaseScreen`
  abonelik/Gold kartları, `InsufficientBalanceSheet`, StoreKit `displayPrice`)
  P1X için `$` kullanılamaz; orada ad **`P1X` olarak yazılır**.
· **GEREK-0085** — SIMULATED çerçeve korunmalı: `CryptoView` watermark'ı ve
  `SimulationNoticeSheet`e dokunulamaz.

Üçü de kapı denetiminde **KRİTİK ve KAPISIZ**tı. Denetimin kendi cümlesi:
*"GEÇİT VAR, KAPI YOK — ikisi farklı şey."* `P1XSymbol.swift` kanonik geçidi
politikayı yazıyor ve yasayı tek cümlede veriyor:

    DOLAR İŞARETİ GÖRDÜĞÜN YERDE GERÇEK PARA VARDIR, BAŞKA HİÇBİR YERDE YOKTUR.

Ama yasayı ölçen hiçbir şey yoktu.

═══ 🔴 ÖNCE SINIFLANDIRDIM — ham sayı yine yanıltıyordu ═══════════════════
İlk ölçüm "ham `$` literali" saydı ve **30 isabet / 18 dosya** verdi. Onu
ihlal saymak bu deponun altıncı ham-sayı yanılgısı olurdu
([[feedback_ham_sayi_yaniltir]]). Sınıflandırınca:

  · **MEŞRU — kripto piyasa fiyatı**: `$\\(formattedPrice(entryPrice))`,
    `closePrice`, `liquidationPrice`… Bunlar GERÇEK piyasa kotasyonudur ve
    `P1XSymbol` başlığı onları KAPSAM DIŞI ilan ediyor: *"Kripto PİYASA
    FİYATLARI ayrı bir kategoridir… bu dosyanın kapsamı DIŞINDADIR."*
  · **MEŞRU — ticker**: `"Spot $BTC"` / `"$ETH"` — sembol adı, para değil.
  · **YANLIŞ POZİTİF**: `$0.itemCode` — Swift closure parametresi. Dolar
    işareti bile değil.

⇒ Bu nöbet `$` SAYMAZ. Sorduğu tek soru şudur:
   **bir P1X tutarı `$` ile mi yazılıyor?**

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. `$` ile aynı literalde bir **P1X değeri** enterpole edilemez
   (`p1xBalance` · `margin` · `positionSize` · `pnl` · `cost` · `reward`…).
   Kripto fiyat adları (`entryPrice`, `closePrice`, `markPrice`…) muaftır
   ve muafiyet listesi ADIYLA yazılıdır — sessiz bir "hepsini geç" yok.
2. **GERÇEK PARA YÜZEYLERİ** (`PurchaseScreen` · `InsufficientBalanceSheet` ·
   `PacksContent`/`GoldContent`) ham `$` literali taşıyamaz. Bugün SIFIR —
   nöbet o sıfırı korur. Orada `$` görünürse oyuncu 3.000 P1X'in 3.000 dolar
   OLMADIĞINI o ekranda ayırt edemez.
3. **SIMULATED ÇERÇEVESİ SÖKÜLEMEZ**: `SimulationNoticeSheet` bildirimi VE
   sunumu, `simulatedChartWatermark` çağrısı yerinde durmalı.

⚠ KAPSAM SINIRI: bu nöbet metnin İÇERİĞİNİ denetlemez (o
`compliance_metin_guard`ın işi) ve piyasa fiyatlarının doğruluğunu ölçmez.
Yalnız **işaretin doğru şeye takılı olduğunu** ölçer.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

SRC = KOK / 'CryptoHighway'

# ── P1X DEĞER ADLARI — `$` ile aynı literalde görünemez.
P1X_AD = re.compile(
    r'\b(p1x\w*|p1xBalance|coreBalance|memoryCore|'
    r'margin\w*|positionSize|\w*Pnl\b|\w*PNL\b|rPnl|uPnl|'
    r'\w*Cost\b|\w*Reward\b|\w*Balance\b)',
    re.I,
)
# ── MUAF: gerçek piyasa kotasyonu ve ticker. ADIYLA yazılır — sessiz af yok.
PIYASA_AD = re.compile(
    r'\b(formattedPrice|entryPrice|closePrice|markPrice|limitPrice|'
    r'liquidationPrice|currentPrice|lastPrice|price|quote|volume24|high24|low24)\b',
    re.I,
)
TICKER = re.compile(r'\$(BTC|ETH|SOL|USDT?)\b')
# Swift closure parametresi — dolar işareti DEĞİL.
#
# 🔴 DESEN M2 MUTASYONUNDA KAÇAK VERDİ (2026-08-25) ve düzeltildi. İlk yazım
# `\$\d` idi; o desen `"$4.99 / ay"` fiyatının `$4`ünü de "closure" sanıp
# SİLİYORDU ⇒ para yüzeyine yazılmış GERÇEK bir dolar fiyatı sessizce geçti.
# Bir muafiyet deseninin fazla geniş olması, nöbeti tam da koruması gereken
# yerde kör eder.
# AYRIM ÖLÇÜLDÜ: closure parametresi tek basamaktır ve ardından NOKTA+HARF
# gelir (`$0.itemCode`); fiyat ise NOKTA+RAKAM taşır (`$4.99`).
CLOSURE = re.compile(r'\$\d(?!\d)(?!\.\d)')

LITERAL = re.compile(r'"(?:[^"\\]|\\.)*"')

# Gerçek para yüzeyleri — ham `$` literali taşıyamaz.
PARA_YUZEYI = [
    'View/Main/Purchase',
    'NewComponents/Purchase',
    'Components/Silkroad/InsufficientBalanceSheet.swift',
]

SIM_CIVILERI = [
    ('SimulationNoticeSheet', 'GEREK-0085 · SIMULATED bilgi sayfası'),
    ('simulatedChartWatermark', 'GEREK-0085 · grafik filigranı'),
]


def literaller(kod: str):
    for i, l in enumerate(kod.split('\n')):
        for m in LITERAL.finditer(l):
            yield i + 1, m.group(0)


def main() -> int:
    dosyalar = sorted(SRC.rglob('*.swift'))
    if len(dosyalar) < 400:
        print(f'🔴 VAKUM: {len(dosyalar)} Swift dosyası (≥400 beklenir) — nöbet KOŞMADI.')
        return 1

    kod = {p: yorumsuz(p.read_text(encoding='utf-8', errors='ignore')) for p in dosyalar}
    ihlal: list[str] = []
    bakilan = 0

    # ── 1 · P1X tutarı `$` ile yazılamaz
    for p, k in kod.items():
        for satir, lit in literaller(k):
            if '$' not in lit:
                continue
            bakilan += 1
            temiz = CLOSURE.sub('', TICKER.sub('', lit))
            if '$' not in temiz:
                continue                      # yalnız closure/ticker'dı
            if PIYASA_AD.search(temiz):
                continue                      # gerçek piyasa kotasyonu — kapsam dışı
            if P1X_AD.search(temiz):
                ihlal.append(
                    f'P1X tutarı `$` ile yazılıyor — {p.relative_to(SRC)}:{satir}\n'
                    f'       {lit[:88]}\n'
                    '       GEREK-0018: `$`, "gerçek para yok" iddiasını görsel olarak\n'
                    '       çürütür. Kanonik geçit: `P1XSymbol.money(...)` / `.mark(...)`.'
                )

    # ── 2 · Gerçek para yüzeyinde ham `$` yok
    for yol in PARA_YUZEYI:
        hedef = SRC / yol
        adaylar = [hedef] if hedef.is_file() else sorted(hedef.rglob('*.swift')) if hedef.is_dir() else []
        if not adaylar:
            ihlal.append(
                f'ÖLÇÜLEMEDİ: para yüzeyi `{yol}` bulunamadı — taşındıysa nöbet KÖR kalır.'
            )
            continue
        for p in adaylar:
            for satir, lit in literaller(kod.get(p, '')):
                temiz = CLOSURE.sub('', TICKER.sub('', lit))
                if '$' in temiz and not PIYASA_AD.search(temiz):
                    ihlal.append(
                        f'GERÇEK PARA YÜZEYİNDE ham `$` — {p.relative_to(SRC)}:{satir}\n'
                        f'       {lit[:88]}\n'
                        '       GEREK-0019: bu ekranlarda `$` gerçek fiyatındır. P1X orada\n'
                        '       ADIYLA yazılır — aynı glif iki farklı şeyi anlatamaz.'
                    )

    # ── 3 · SIMULATED çerçevesi sökülemez
    for sembol, etiket in SIM_CIVILERI:
        yer = [f'{p.relative_to(SRC)}' for p, k in kod.items() if sembol in k]
        if not yer:
            ihlal.append(
                f'{etiket}: `{sembol}` KODDAN KAYBOLDU.\n'
                '       SIMULATED çerçevesi Apple 3.1.5(a) taşıyıcısıdır ve\n'
                '       "dokunulamaz" diye kayıtlıdır.'
            )
        elif sembol == 'SimulationNoticeSheet':
            # 🔴 BİLDİRİM ≠ SUNUM — ama ölçüm DOSYA sayarak yapılamaz.
            # İlk yazım `len(yer) < 2` diyordu ve M0'da YANLIŞ SUÇLADI:
            # `SimulationNoticeSheet` `CryptoView.swift` içinde hem BİLDİRİLİYOR
            # (`:935`) hem SUNULUYOR (`:587`) — kendi dosyasında sunulan bir
            # yüzey tamamen meşrudur (emsal: `PurchaseScreen` içindeki
            # `StoreGuideModal`). Dosya saymak, o deseni ölü gösterir.
            # Doğru ölçüm: bildirim VAR mı + BİLDİRİM DIŞINDA bir kullanım
            # var mı — nerede olduğu fark etmez.
            bildirim = sum(
                len(re.findall(rf'\b(?:struct|class|enum)\s+{sembol}\b', k))
                for k in kod.values()
            )
            kullanim = sum(
                len(re.findall(rf'\b{sembol}\s*\(', k)) for k in kod.values()
            )
            if bildirim == 0:
                ihlal.append(f'{etiket}: `{sembol}` BİLDİRİMİ yok.')
            elif kullanim == 0:
                ihlal.append(
                    f'{etiket}: `{sembol}` bildirilmiş ama HİÇ SUNULMUYOR '
                    f'(bildirim {bildirim} · çağrı 0).\n'
                    '       Var olmak görünmek değildir — tip yaşar, oyuncu görmez.'
                )

    if ihlal:
        print(f'🔴 PARA İŞARETİ KIRIK: {len(ihlal)}')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ PARA İŞARETİ TEMİZ (GEREK-0018 · 0019 · 0085) — '
          f'{bakilan} `$` literali sınıflandırıldı · P1X\'e takılı 0 · '
          f'para yüzeyinde ham `$` 0 · SIMULATED çerçevesi yerinde')
    return 0


if __name__ == '__main__':
    sys.exit(main())
