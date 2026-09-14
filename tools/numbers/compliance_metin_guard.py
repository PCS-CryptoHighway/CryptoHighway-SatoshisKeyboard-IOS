#!/usr/bin/env python3
"""
COMPLIANCE ÇEKİRDEK METİNLERİ — GEREK-0285 (2026-08-24)

═══ KURAL ═══════════════════════════════════════════════════════════════════
    "`start_description` compliance satırı korunmalı (TR karşılığıyla birlikte)."

Ölçüldü ve kapsam genişletildi: bu tek anahtar değil, **iki İDDİA**. Oyunun
tüm SIMULATED çerçevesi — App Store başvurusu, disclaimer, Terms, review
notları — bu iki cümleye dayanıyor:

    1. GERÇEK PARA YOK        "Burada gerçek para yok."
    2. P1X SATILMAZ           "P1X asla satılmaz — oyunda kazanılır."

═══ NİYE KAPI GEREK ═════════════════════════════════════════════════════════
Bunlar cila değil, **başvurunun dayanağı**. İkincisi doğrudan Apple
3.1.5(a) kapsamındadır: P1X satılabilir görünürse oyun-içi para birimi
gerçek-para kazancı gibi okunur ve çerçevenin tamamı çöker.

Ve bir metin sessizce ölür: anahtar silinir, TR karşılığı düşer, ya da
"asla satılmaz" ifadesi bir düzenlemede yumuşatılır. Hiçbir test kırılmaz,
hiçbir ekran boş kalmaz — yalnız iddia zayıflar. `strings_doctor` bunu
göremez: o mükerrer/çelişen ANAHTAR denetler, bir cümlenin NE SÖYLEDİĞİNİ
değil.

⚠ Nöbet metnin BİREBİR kopyasını dayatmaz — dayatsaydı her üslup düzeltmesi
kırmızı yanar ve "gürültü" diye kapatılırdı. Dayattığı şey ÖZ: cümle hâlâ
"satılmaz" ve "kazanılır" diyor mu, iki dilde birden.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import subprocess
import sys
from pathlib import Path

# ── ORTAK KAYNAK OKUYUCU (2026-08-24) ────────────────────────────────────────
# `.strings` ayrıştırması ARTIK ÇIPALI. Eski çıpasız desen
# (`"([^"]+)"\s*=\s*"([^"]*)";`) satır başını denetlemediği için
# YORUMLANMIŞ kayıtları da canlı sayıyordu: ölçüm (2026-08-24) EN'de 8,
# TR'de 8 ölü anahtar buldu ve aynı sayı bu nöbetin kendi vakum kapısını
# da şişiriyordu — yani nöbet "temiz" derken yanlış kümeyi ölçüyordu.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'ortak'))
from kaynak import strings_kayitlari  # noqa: E402


KOK = Path(__file__).resolve().parents[2]
EN = KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings'
TR = KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'

# Anahtar → (EN'de bulunması gereken öz parçaları, TR'de bulunması gerekenler)
# ⚠ Parçalar KÜÇÜK HARFE çevrilerek aranır; üslup serbest, ÖZ bağlayıcı.
CEKIRDEK: dict[str, tuple[tuple[str, ...], tuple[str, ...]]] = {
    'start_description': (
        ('real money', 'never sold', 'earned in play'),
        ('gerçek para', 'satılmaz', 'kazanılır'),
    ),
    'currency.rule.wallet': (
        ('never sold', 'earned in play'),
        ('satılmaz', 'kazanılır'),
    ),
    'currency.p1x.desc': (
        ('never sold', 'earned in play'),
        ('satılmaz', 'kazanılır'),
    ),
}


def oku(p: Path) -> dict[str, str]:
    s = io.open(p, encoding='utf-8').read()
    return strings_kayitlari(s)


def footer_yerlesimi() -> list[str]:
    """GEREK-0159 — compliance footer'ı SCROLL İÇİNDE doğmasın.

    Kural metni *"safeAreaInset(.bottom)'a taşınmalı"* diyor, ama ölçülünce
    (2026-08-24) asıl amacın karşılandığı görüldü: dokuz çağrı yerinin
    hiçbiri ScrollView içinde değil. Yani kalem BAYAT — ancak koruduğu şey
    değil. `PnlAnalysisView`in kendi notu gerçek kusuru yazıyor:

        "footer ScrollView içeriğinin sonundaydı — yani compliance metni
         YALNIZ EN DİBE KADAR KAYDIRAN oyuncuya görünüyordu."

    ⚠ ÖLÇÜLMÜŞ SINIR: tarama SATIR bazlıdır. `ScrollView { VStack { … } }`
    gibi TEK SATIRA sıkıştırılmış bir ağaç görülmez (mutasyonla doğrulandı).
    Gerçek kodda footer kendi satırındadır; bu sınır yazılıdır ki "temiz"
    çıktısı olduğundan fazlasını iddia etmesin.

    Görünmeyen bir disclaimer, olmayan bir disclaimer'dır. Çivilenen şey
    `safeAreaInset` kullanımı DEĞİL (Stack ile sabitlemek de doğrudur),
    footer'ın kaydırılabilir içeriğin İÇİNE düşmemesidir.
    """
    # ── READER KARARI (muafiyet DOSYAYA değil ÇAĞRI YERİNE) ──────────────
    #
    # Nöbetin kendi cümlesi: "iddia gerçekten değişiyorsa bu bir READER
    # kararıdır, düzenleme değil." Reader kararını verdi ve gerekçesi görsel:
    # sabit footer, ekranın altında KIMILDAMAYAN kalın bir çerçeve gibi
    # duruyordu ve sayfanın parçası değildi.
    #
    # ⚠ NE DEĞİŞMEDİ: metin silinmedi, zayıflatılmadı, gizlenmedi, kapsamı
    #   daralmadı. Yalnız YERİ değişti — sayfanın sonuna. Apple 3.1.5(a)
    #   dayanağı aynen duruyor ve `sim_cercevesi_guard --strict` onu ayrıca
    #   çiviliyor (para basan gövde beyanı KENDİ içinde taşımalı).
    # ⚠ Muafiyet SESSİZ DEĞİL: her koşuda adıyla basılır.
    SOZ_SONUNA = ("kaldıramam dediğin şeyi SAYFANIN SONUNA yaz. neden fixed ekranın "
                  "üstünde var ki. çerçeve gibi kımıldamıyor bile, kocaman kalın bir "
                  "çerçeve gibi.")
    SOZ_KUTUK = ("pro sayfasında hâlâ olmamış; beyan ve beyanın yazıldığı kutu "
                 "KÜTÜK GİBİ duruyor. activity sayfasında olmuş.")
    READER_KARARI = {
        "CryptoHighway/View/Main/Activity/ActivityView.swift": ("2026-09-15", SOZ_SONUNA),
        # Reader ikinci turda SINIFI genişletti: Activity'de onayladığı yerleşimi
        # Pro ve kardeşleri için de istedi ("kütük gibi duruyor"). Karar aynı
        # karardır, kapsamı Reader'ın kendi cümlesiyle büyüdü.
        "CryptoHighway/View/Main/Pro/ProView.swift": ("2026-09-15", SOZ_KUTUK),
        "CryptoHighway/View/Main/Pro/CoinDetailView.swift": ("2026-09-15", SOZ_KUTUK),
        "CryptoHighway/View/Main/Activity/PnlAnalysisView.swift": ("2026-09-15", SOZ_KUTUK),
        "CryptoHighway/View/Main/Terminal/CryptoView.swift": ("2026-09-15", SOZ_KUTUK),
    }

    r = subprocess.run(
        "grep -rn 'TradingDisclaimerFooter()' CryptoHighway --include='*.swift'",
        shell=True, capture_output=True, text=True, cwd=str(KOK),
    ).stdout.strip().split('\n')
    satirlar = [x for x in r if x.strip()]
    if not satirlar:
        return ['🔴 ÖLÇÜLEMEDİ: `TradingDisclaimerFooter()` hiç bulunamadı — desen değişmiş']

    out: list[str] = []
    muaf: list[str] = []
    for l in satirlar:
        yol, n, govde = l.split(':', 2)
        if govde.strip().startswith('//'):
            continue  # gerekçeli KULLANMAMA notu — üç yerde var, meşru
        try:
            ham_dosya = io.open(KOK / yol, encoding='utf-8').read()
            s = ham_dosya.split('\n')
        except Exception:
            continue
        # 🗄 ÖLÜ YÜZEY MUAFİYETİ — ulaşılamayan yoldaki kusur canlı ihlal
        # DEĞİLDİR (GEREK-0065 emsali). Ama muafiyet SESSİZ DEĞİL: sayılır ve
        # basılır, ve o yüzeyin canlandırma şartlarına bu madde YAZILIR.
        # Aksi hâlde yüzey bir gün canlanır ve kusur onunla birlikte doğar.
        if 'ÖLÜ YÜZEY MÜHÜRÜ' in ham_dosya:
            muaf.append(yol)
            continue
        i = int(n) - 1
        # 🔴 TÜM açık kapsayıcıları çıkar, yalnız BİR üsttekini değil.
        # İlk yazım tek üst seviyeye bakıyordu ve mutasyon KAÇTI: footer bir
        # VStack içindeyse ve o VStack bir ScrollView içindeyse, tek seviye
        # yalnız VStack'i görür. Kapsayıcı zincirinin TAMAMI taranır —
        # `safeAreaInset` zincirde görülürse footer scroll'un DIŞINDADIR.
        derinlik = 0
        zincir: list[str] = []
        for j in range(i - 1, max(0, i - 400), -1):
            satir = s[j]
            derinlik += satir.count('}') - satir.count('{')
            if derinlik < 0:
                zincir.append(satir)
                derinlik = 0  # bu seviyeyi tükettik, bir üste bak
        if any('safeAreaInset' in x or 'overlay' in x for x in zincir):
            continue
        if yol in READER_KARARI:
            tarih, soz = READER_KARARI[yol]
            print(f"   ⚖ READER KARARI ({tarih}) — {yol}: footer sayfa SONUNDA.")
            print(f'     "{soz}"')
            print("     Metin silinmedi/zayıflamadı; yalnız YERİ değişti.")
            continue
        if any(('ScrollView' in x or 'List(' in x) for x in zincir):
            out.append(
                f'GEREK-0159 — footer KAYDIRILABİLİR içeriğin İÇİNDE: {yol}:{n}\n'
                '       Compliance metni yalnız en dibe kaydıran oyuncuya görünür.\n'
                "       Görünmeyen bir disclaimer, olmayan bir disclaimer'dır."
            )
    if muaf:
        print(f'   ⓘ ölü yüzey muafiyeti ({len(muaf)}): ' + ', '.join(x.split("/")[-1] for x in muaf))
    return out


def main() -> int:
    for p in (EN, TR):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    en, tr = oku(EN), oku(TR)

    # 🔴 VAKUM: dosya biçimi değişmişse iddia boşluğa bakar.
    if len(en) < 300 or len(tr) < 300:
        print(f'🔴 ÖLÇÜLEMEDİ: EN {len(en)} · TR {len(tr)} anahtar — biçim değişmiş olabilir')
        return 1

    ihlal: list[str] = []
    for anahtar, (en_oz, tr_oz) in CEKIRDEK.items():
        for etiket, tablo, oz in (('EN', en, en_oz), ('TR', tr, tr_oz)):
            deger = tablo.get(anahtar)
            if deger is None:
                ihlal.append(f'{etiket} `{anahtar}` ANAHTARI YOK — compliance satırı silinmiş')
                continue
            if not deger.strip():
                ihlal.append(f'{etiket} `{anahtar}` BOŞ')
                continue
            d = deger.lower()
            eksik = [x for x in oz if x not in d]
            if eksik:
                ihlal.append(
                    f'{etiket} `{anahtar}` iddiayı KAYBETTİ — eksik: {", ".join(eksik)}\n'
                    f'       şu an: "{deger[:72]}"'
                )

    ihlal.extend(footer_yerlesimi())

    if ihlal:
        print('🔴 COMPLIANCE ÇEKİRDEĞİ ZAYIFLADI — bu metinler başvurunun DAYANAĞI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        print('   ⚠ "P1X asla satılmaz" doğrudan Apple 3.1.5(a) kapsamındadır;')
        print('     zayıflatılırsa oyunun tüm SIMULATED çerçevesi dayanaksız kalır.')
        print('   ⚠ Üslup serbesttir, ÖZ değil. Metni değiştirdiysen özü koru;')
        print('     iddia gerçekten değişiyorsa bu bir READER kararıdır, düzenleme değil.')
        return 1

    print(f'✅ COMPLIANCE ÇEKİRDEĞİ TEMİZ ({len(CEKIRDEK)} anahtar × 2 dil · '
          f'EN {len(en)} · TR {len(tr)} anahtar · footer yerleşimi denetlendi)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
