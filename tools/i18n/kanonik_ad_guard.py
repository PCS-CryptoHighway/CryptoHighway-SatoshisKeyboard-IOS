#!/usr/bin/env python3
"""
KANONİK AD NÖBETİ — F3.1 [K] yasası (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
F3.1 yasası yazılıydı ve UYGULANMAMIŞTI:

    "Oyuncunun kazandığı ad TEK DİLDEDİR; oyuncuya bir şey anlatan her
     kelime oyuncunun dilindedir."
    Düşen kalemler: `Leaderboard→Sıralama` ✗ · `Trade→Takas` ✗ ·
    `Core→Çekirdek` ✗ · `STREAK→SERİ` ✗

Ölçüldü: TR tarafında **16 kanonik ad çevrilmiş** — `Orders`→"Emirler",
`Keyboard`→"Klavye", `Leaderboard`→"Sıralama"/"Liderlik Tablosu",
`Forge`→"İşlenecek". `strings_doctor` bunu göremez: o `[K]` MÜHRÜNÜ
denetler (bir satırın muaf olup olmadığını), hangi ADLARIN kanonik
olduğunu bilmez. Yani çeviri VARDI, sadece YANLIŞ vardı.

Zarar sessiz: aynı ekranda "Streak Liderlik Tablosu" yazıyordu — bir ad
korunmuş, kardeşi çevrilmiş. Oyuncu iki dünyada birden yaşıyor ve hangisinin
kalıcı ad olduğunu ayırt edemiyor.

═══ FİİL İSTİSNASI — ve neden ZORUNLU ═══════════════════════════════════════
Bu adların çoğu İngilizcede aynı zamanda FİİLDİR: *"Master the chain"* ·
*"Forge an item"* · *"Trade the market"*. Orada `Master` bir usta item'ı
değil, bir eylemdir ve TÜRKÇEYE ÇEVRİLMELİDİR — "Zincirde ustalaş" DOĞRUDUR.

Fiil istisnası olmasaydı nöbet, doğru çeviriyi kırmızı yakar ve *"gürültü"*
diye kapatılırdı. *Bir kapı, kuralın KENDİSİNİ uygulayan metni cezalandırıyorsa
yanlış şeye çapalanmıştır.*
"""
import io
import re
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
TABAN = Path(__file__).resolve().parent / 'kanonik_ad_taban.txt'
# KARAR 60 (d) — kapsam `SKUyanis.strings`e genişler (uyanış "Günlük Seri" nöbetin
# bakmadığı tablodaydı). Anahtarlar `uyanis.*` önekli; Localizable ile çakışmaz.
# KARAR 64 (D1) — CH 1.3 defter tabloları da (DayLedger · ParallelLanes ·
# WhatRemains · Hunt): currentStreak/longestStreak "seri"si Daily Streak rolüdür.
EK_TABLOLAR = [
    (KOK / f'CryptoHighway/Localization/en.lproj/{ad}.strings',
     KOK / f'CryptoHighway/Localization/tr.lproj/{ad}.strings')
    for ad in ('SKUyanis', 'DayLedger', 'ParallelLanes', 'WhatRemains', 'Hunt')
]

# F3.1'in [K] listesi — ÇEVRİLMEZ kanonik adlar.
# ⚠ Buraya ad eklemek bir SÖZLÜK kararıdır (`glossary_naming`), kod kararı değil.
# KARAR 59 (n) (DERSLER, 2026-10-03; uygulama sk-tr-terim-buyuk 2026-10-08):
# leaderboard TR'de **liderlik tablosu**, kısa board **tablo**; "Leaderboard" TR'de 0.
# 'Leaderboard' bu listeden çıktı — artık ihlal değil KURAL; tersini
# `tr_tablo_adi_guard.py` denetler. 08-23'ün "Leaderboard→Sıralama ✗" hükmü
# kısmen yaşar: leaderboard "sıralama" da DEĞİLDİR (59 n, T2).
# KARAR 57 (d) (DERSLER, 2026-10-03; Server uygulaması Blok 128, iOS aynası Blok 137
# 2026-10-09): eşya TR'de **klavye** (KLAVYELER · SENİN KLAVYEN · Deneme klavyeleri);
# "Keyboard" yalnız dünya/çip/çekmece/sekme adında, "Satoshi's Keyboard"da ve nadirlik
# sözlü özel eşya adında kalır. 'Keyboard' bu listeden çıktı — eşya rolünde "Klavye"
# artık ihlal değil KURAL (59 n emsali). Kalan istisnaların EN = TR'si ayrı denetimdir.
# KARAR 103 (a)(b) (DERSLER 288, 2026-10-15; KARAR 95 trade = işlem; iOS Blok 266 eki 3):
# TR oyuncu metninde trade/trading/trader 0; "Trade(s)" sayfa/sekme/bildirim adı **İşlem(ler)**.
# 'Trade' bu listeden çıktı — "Trade→İşlem" artık ihlal değil KURAL (57 d · 59 n emsali);
# tersini `karar103_guard.py` K2 denetler. 08-23'ün "Trade→Takas ✗" hükmü yaşar (takas = barter).
# KARAR 103 a/b (DERSLER, 2026-10-15; iOS Blok 345): TR oyuncu metninde İngilizce trade 0,
# "Trade(s)" = «İşlem(ler)». F3.1'in 08-23 hükmü "Trade→Takas ✗" yarı yaşar: takas da DEĞİL
# (KARAR 103 e). 'Trade' bu listeden çıktı — `page.trade` «İşlem» artık ihlal değil KURAL
# (59 n · 57 d emsali); tersini `rol_sozu_319_guard` (çapa) denetler.
KANONIK = [
    'Streak', 'Core', 'Store', 'Quantum', 'LFA',
    'Orders', 'Omegatsu', 'Onegetsu', 'MUGETSU', 'Master', 'P1X', 'Gold',
    'Forge', 'CODEX',
    # Doktrin karakterleri — karar [66], 2026-08-23
    'KEEPER', 'RUSHER', 'BREAKER',
]

# KARAR 57 (d): çevrilmesi KURAL olan ama ADIN İÇİNDE İngilizce kalan sözler
# (Satoshi's Keyboard · nadirlik sözlü özel eşya adı "Primal Ancient Keyboard" ·
# dünya/çip/çekmece/sekme adı KEYBOARD). Bu nöbet saymaz (fazla çeviri değil);
# `tr_etiket_kopyasi_guard` E3 TR'de kalan EN sözcüğü bunlar için muaf tutar —
# rolü (eşya mı ad mı) kelimeden ayıramaz. Eşya rolündeki TR "Keyboard" ayrı denetim.
AD_ICINDE_KALAN = ['Keyboard']

# FİİL kullanımı: adın hemen ardından belirteç/iyelik gelirse eylemdir.
# `in` (birlesim-6 tur 18): "Trade in Fun to appear here." fiildir (web `join.play`).
FIIL_DESENI = re.compile(
    r'\b(Master|Forge|Trade|Store|Core)\s+(the|a|an|your|this|at|it|item|items|in)\b',
    re.I,
)
# `Master multiplier` gibi SIFAT kullanımı da ad değildir.
# `Trade PnL` (birlesim-6 tur 18): kulvar adı "Trade PnL average" — trade = işlem
# (ad tamlaması, Trade özelliği değil); iOS Terminal `sk.terminal.kulvar.islemOrt`
# ve web `lane.tradeAvg` TR'si "İşlem PnL ortalaması".
SIFAT_DESENI = re.compile(r'\bMaster\s+(multiplier|volume|switch|slider)\b|\bTrade\s+PnL\b', re.I)
# UNVAN (iOS Blok 369; KARAR-NOTU-369-UNVAN · KARAR 116 d taslağı): kahraman unvanındaki "KEEPER OF …"
# bir ad tamlamasıdır (cins isim "keeper of the flame / of relics"), doktrin karakteri KEEPER değildir
# (karakter kodda yok: `Yedek/plans-aynasi/autenticity-envanter-2026-08-16.json:5750`). TR'de «ALEVİN
# KORUYUCUSU» · «RELIC KORUYUCUSU» (KARAR 59 g keeper = koruyucu) ihlal sayılmaz. Dar: yalnız büyük harf
# KEEPER + OF; çıplak KEEPER ve RUSHER/BREAKER korunur. Darlığı `unvan_369_guard` U5 sınar.
UNVAN_DESENI = re.compile(r'\bKEEPER\s+OF\b')


# ── AYNA İSTİSNASI (dalga-9, 2026-10-03) — DAR, GEREKÇELİ, KENDİLİĞİNDEN KAPANAN ──
# `sk.*` anahtarlarının evi Server'dır; iOS satırı `ayna.py --i18n` ile bayt bayt
# yazılır, elle değişirse `sk_i18n_ayna_guard` kırmızı. Server Train TR'si (KARAR 23
# onayı BEKLİYOR) "Daily Streak"i "Günlük Seri" çevirdi; iOS onu değiştiremez,
# mandal da yükselemez. İstisna YALNIZ bu anahtar + bu değer içindir: değer
# değişirse (Server düzeltti, ayna tazelendi) ya da ihlal kalkarsa istisna BAYAT
# sayılır ve nöbet kırmızıya döner — silinmesi unutulamaz. Düzeltme Server'da
# (`src/content/sk/i18n/tr/train.json` › `etiket.seri`); DURUM açık istisnalar.
# KAPANDI (dalga-10a, 2026-10-03): Server 935f55a2 "Daily Streak" yazdı, ayna
# tazelendi, istisna bayatladı ve silindi. Mekanizma bir sonraki çakışma için kalır.
# AÇILDI (birlesim-6 tur 13, 2026-10-08): merdivenin 5/5 satırlarında "gold" PARA
# BİRİMİ DEĞİL, kanıt rozetinin RENGİdir (brandGold; Server `set-merdiveni.icerik.ts`
# METINLER `gorselDil: KAZANIM`). TR "altın" Server'ın metnidir ve iOS bayt bayt
# izler (`set_merdiveni_guard` Y15). Server metni değişirse istisna bayatlar.
AYNA_ISTISNASI = {
    ("identity.ladder.effect.named",
     "Unvan senin, altın renginde. Buradaki altın satın alınmaz — beşi de kazanıldı, hiçbiri ödenmedi."),
    ("identity.ladder.effect.named.unproven",
     "Hat adını aldı. Unvan profilinde hattın kendi renginde durur. Altın, kazanılmış beş parçaya saklıdır."),
}

# ── GÖÇ EŞİ (iOS Blok 224, 2026-10-15) — DAR, GEREKÇELİ, KENDİLİĞİNDEN KAPANAN ──
# SOR-S N1: CryptoView emir onay sayfası eski cümle-anahtarla (`"Order Placed!\n You
# can view it in Open Orders"`) eşleşmiyordu, TR hiç çizilmiyordu → nokta anahtar
# `terminal.order.placed`e geçti; eski satır tabloda kalır (DENETIM-SOR-S §L (3)).
# Aynı rol iki anahtarda: eski satır zaten tabanda sayılı (TR "Açık Emirler" = sekme
# adı, F3.1 ↔ KARAR 57 çatışması ayrı karar). Yeni anahtar yalnız eski satırla AYNI
# TR değeri taşıdığı sürece ikinci kez sayılmaz; eski satır silinir ya da değerler
# ayrışırsa istisna BAYAT → kırmızı (mandal yükselmez, rol bir kez sayılır).
GOC_ESI = {
    "terminal.order.placed": "Order Placed!\\n You can view it in Open Orders",
}


def goc_ayir(tr: dict, ihl: list):
    """Göç eşini ayırır; bayat eşi (eski anahtar yok, değer ayrıştı ya da eski ihlal değil) döner."""
    ihlal_anahtar = {x[1] for x in ihl}
    tutan = [x for x in ihl if x[1] in GOC_ESI and tr.get(GOC_ESI[x[1]]) == x[3]
             and GOC_ESI[x[1]] in ihlal_anahtar]
    kalan = [x for x in ihl if x not in tutan]
    bayat = [k for k in GOC_ESI if k not in {x[1] for x in tutan}]
    return kalan, tutan, bayat


def oku(p: Path) -> dict:
    s = io.open(p, encoding='utf-8').read()
    return strings_kayitlari(s)


def ihlaller():
    en, tr = oku(EN), oku(TR)
    for e_yol, t_yol in EK_TABLOLAR:
        en.update(oku(e_yol))
        tr.update(oku(t_yol))
    out = []
    for anahtar, e in en.items():
        t = tr.get(anahtar)
        if t is None:
            continue
        if FIIL_DESENI.search(e) or SIFAT_DESENI.search(e):
            continue  # eylem/sıfak — çevrilmesi DOĞRU
        if UNVAN_DESENI.search(e):
            continue  # unvan ad tamlaması — çevrilmesi DOĞRU (Blok 369)
        for ad in KANONIK:
            # Blok 306: TR'de adın BÜYÜK HARF biçimi aynı addır (çevrilmemiş;
            # `.bolum` gibi büyüten rollerde TR yereli i → İ yaptığı için ad
            # büyük saklanır — tr_buyuk_ad_guard K1). "MASTER" ≠ çeviri.
            if re.search(rf'\b{re.escape(ad)}\b', e) and not re.search(rf'\b{re.escape(ad)}\b', t) \
                    and not re.search(rf'\b{re.escape(ad.upper())}\b', t):
                out.append((ad, anahtar, e, t))
    return en, tr, out


def ayna_ayir(tr: dict, ihl: list):
    """İstisnayı ayırır; bayat istisnayı (değer değişti ya da ihlal kalktı) döner."""
    tutan = [x for x in ihl if (x[1], x[3]) in AYNA_ISTISNASI]
    kalan = [x for x in ihl if (x[1], x[3]) not in AYNA_ISTISNASI]
    bayat = [k for k in AYNA_ISTISNASI if k not in {(x[1], x[3]) for x in tutan}]
    return kalan, tutan, bayat


def main() -> int:
    for p in (EN, TR, *[y for ikili in EK_TABLOLAR for y in ikili]):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    en, tr, ihl = ihlaller()
    ortak = len(set(en) & set(tr))
    # 🔴 VAKUM: ortak anahtar kümesi boşsa iddia boşluğa bakar.
    if ortak < 100:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {ortak} ortak anahtar — dosya biçimi değişmiş olabilir')
        return 1

    ihl, istisna, bayat = ayna_ayir(tr, ihl)
    ihl, goc, goc_bayat = goc_ayir(tr, ihl)
    if goc_bayat:
        for k in goc_bayat:
            print(f'🔴 KANONİK AD NÖBETİ: GÖÇ EŞİ BAYAT — `{k}` eski anahtarla aynı TR değil, eski '
                  f'anahtar yok ya da ihlal kalktı; GOC_ESI satırını sil (kendiliğinden kapanır)')
        return 1
    if bayat:
        for a, d in bayat:
            print(f'🔴 KANONİK AD NÖBETİ: AYNA İSTİSNASI BAYAT — `{a}` artık «{d}» değil ya da ihlal '
                  f'kalktı; istisnayı sil (kendiliğinden kapanır kuralı)')
        return 1

    if not TABAN.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: taban dosyası YOK ({TABAN.name})')
        return 1
    try:
        taban = int(io.open(TABAN, encoding='utf-8').read().strip().split()[0])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    if len(ihl) > taban:
        print(f'🔴 KANONİK AD NÖBETİ: {len(ihl)} ihlal > taban {taban}')
        for ad, a, e, t in ihl[:12]:
            print(f'   🔴 [{ad}] {a}')
            print(f'       EN: {e[:64]}')
            print(f'       TR: {t[:64]}')
        print('   ⚠ F3.1: kazanılan ad TEK DİLDEDİR. Fiil kullanımıysa nöbete desen ekle.')
        return 1

    dus = f' — DÜŞTÜ, taban {taban} güncellenebilir' if len(ihl) < taban else ''
    print(f'✅ KANONİK AD TEMİZ ({len(ihl)} ihlal ≤ taban {taban} · '
          f'{ortak} ortak anahtar · {len(KANONIK)} ad){dus}'
          + (f' · ⓘ ayna istisnası {len(istisna)} (Server\'a: '
             + ', '.join(x[1] for x in istisna) + ')' if istisna else '')
          + (f' · ⓘ göç eşi {len(goc)} (' + ', '.join(x[1] for x in goc) + ')' if goc else ''))
    return 0


if __name__ == '__main__':
    sys.exit(main())
