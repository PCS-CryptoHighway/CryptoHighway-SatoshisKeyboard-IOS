#!/usr/bin/env python3
"""
KIRILMA KARTI — dürüst kayıp, ŞANTAJ DEĞİL.
(2026-09-08, indeks:4.11)

═══ KALEM NE İSTİYOR ══════════════════════════════════════════════════════════
`indeks:4.11` = *"kırılma kartı (dürüst kayıp, şantaj değil)"*.

Streak koptuğunda oyun iki şeyi birden yapmak zorunda ve ikisi de zor:
  · KAYBI SÖYLEMEK — yumuşatmadan, gizlemeden ("Streak sıfırlandı")
  · KAYBI KOZ OLARAK KULLANMAMAK — geri alma/dondurma SATMAMAK

İkincisi bu oyunda bir DOKUNULMAZDIR ([[user_pencere_bir_kez_acilir]]):
*"erteleme kolaylığı SATILAMAZ — streak freeze / telafi jetonu pencereyi
YALANLAR."* Çünkü pencere bir kez açılır: kaçırılan gün gerçekten kaçtı, ve
onu parayla geri vermek oyunun kendi tezini çürütür.

═══ BUGÜNKÜ ÖLÇÜM (iddia değil) ═══════════════════════════════════════════════
Kart `DailyReturnSceneHost`te ve dört şeyi doğru yapıyor:
  1. YALNIZ GERÇEK SIFIRLANMADA çiziliyor — `cur == 0, best > 0`
     (spekülatif korku yok: hiç streak'i olmayana kayıp gösterilmiyor)
  2. SAYILAR SUNUCUDAN — `today.cycleDay` / `track.count` (uydurma yok)
  3. KAYBI VE KALANI BİRLİKTE söylüyor: *"Streak sıfırlandı. Parkur
     sıfırlanmadı — Gün %d/%d'den devam ediyorsun."*
  4. HİÇBİR CTA YOK — düğme, fiyat, aciliyet, geri sayım yok.
Ve `BEST` satırı ekranda KALIYOR: rekor silinmiyor.

Ölçüldü: ağaçta streak geri-alma/dondurma SATIŞI SIFIR (`freeze` isabetlerinin
hepsi ilgisiz — SwiftUI AttributeGraph ve donuk LFA kuralı).

═══ NİYE NÖBET: KUSUR BUGÜN YOK, YARIN TEK SATIR ═════════════════════════════
Bu kartın altına bir "Streak'i geri al — 500 Gold" düğmesi eklemek TEK
SATIRDIR ve derleme geçer. O satırı yasaklayan hiçbir şey yoktu. Bir
dokunulmazı 'kimse yapmaz' varsayımıyla korumak, korumamaktır.

Kullanım:  python3 tools/numbers/kirilma_karti_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

KART = "CryptoHighway/Components/DailyReturn/DailyReturnSceneHost.swift"
ANAHTAR = "daily.return.trackKept"
# 🔴 ÇAĞRIDA ANAHTAR TIRNAKLA ÇAPALANIR — ilk yazımım `ANAHTAR not in kod`
#    diyordu ve `daily.return.trackKeptX` bu testi GEÇİYORDU (alt-dize).
#    Kart kaybolmuş olurdu, nöbet yeşil kalırdı: [[feedback_varlik_sorgusu_kordur]].
ANAHTAR_CAGRI = '"%s"' % ANAHTAR

TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# Kartın cümlesi İKİSİNİ birden taşımalı: KAYIP ve KALAN.
KAYIP = {"en": [r"\breset\b", r"\blost\b", r"\bbroke"],
         "tr": [r"sıfırlan", r"kırıl", r"koptu"]}
KALAN = {"en": [r"\bresume\b", r"\bdid not\b", r"\bkept\b", r"\bcontinue"],
         "tr": [r"devam", r"sıfırlanmadı", r"kaldı"]}

# Streak'i GERİ ALMA/DONDURMA kavramı — parayla birleşirse şantajdır.
GERI_ALMA = re.compile(
    r"streak\s*(freeze|restore|repair|revive|shield|insurance)"
    r"|(freeze|restore|repair|revive|shield)\s*streak"
    r"|streak\s*(dondur|geri\s*al|telafi|koru)"
    r"|(dondur|geri\s*al|telafi)\w*\s*streak",
    re.I)
# Para/satış işaretleri.
PARA = re.compile(
    r"\bGold\b|\bP1X\b|price|fiyat|purchase|satın|productId|StoreKit|topup",
    re.I)

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    ZORUNLU: bu nöbetin koruduğu dosyanın gerekçe yorumu 'telafi' kelimesini
    ADIYLA anıyor ('oyuncunun TÜM sadakat geçmişiyle telafi eder' — ki bu bir
    SATIŞ değil bir HESAP). Soyulmazsa nöbet kendi kaydını ihlal sayardı
    ([[feedback_yorum_kodu_taklit_eder]]).
    """
    cikti = []
    i, n, durum = 0, len(kaynak), "normal"
    while i < n:
        ch, ikili = kaynak[i], kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum, i = "satir", i + 2
                cikti.append("  ")
                continue
            if ikili == "/*":
                durum, i = "blok", i + 2
                cikti.append("  ")
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            cikti.append("\n" if ch == "\n" else " ")
            if ch == "\n":
                durum = "normal"
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum, i = "normal", i + 2
                cikti.append("  ")
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"' or ch == "\n":
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _kosul_blogu(kod: str, anahtar: str):
    """Kartı çizen `if`in (KOŞUL, GÖVDE) ikilisi — anahtarı İÇEREN blok."""
    yer = kod.find(anahtar)
    if yer == -1:
        return None
    # Anahtardan geriye doğru en yakın `if` satırının açtığı bloğu bul.
    # 🔴 KOŞUL ÇOK SATIRA YAYILIR — ilk yazımım `if` ile `{`i AYNI SATIRDA
    #    arıyordu ve kartı bulamadı (VAKUM). SwiftUI koşulu üç satır:
    #        if cur == 0, best > 0,
    #           let day = vm.home?.today?.cycleDay,
    #           let total = vm.home?.track?.count, total > 0 {
    #    Desen satır sonlarını da geçer; 400 karakterle sınırlı (sınırsız
    #    tarama bir sonraki `{`e kadar HER ŞEYİ yutardı).
    for m in reversed(list(re.finditer(r"\bif\s[^{]{0,400}?\{", kod[:yer], re.S))):
        bas = kod.rfind("{", m.start(), m.end())
        if bas == -1:
            continue
        d = 0
        for j in range(bas, len(kod)):
            if kod[j] == "{":
                d += 1
            elif kod[j] == "}":
                d -= 1
                if d == 0:
                    if bas < yer < j:
                        # 🔴 KOŞUL ve GÖVDE AYRI DÖNER — ilk yazımım yalnız
                        #    gövdeyi döndürüyordu ve `cur == 0` / `cycleDay`
                        #    aramaları orada BOŞA ÇIKIYORDU: o ikisi KOŞULDA
                        #    yaşıyor. Yanlış yarıya bakan bir yasa, doğru kodu
                        #    ihlal ilan eder.
                        return kod[m.start():bas], kod[bas:j + 1]
                    break
    return None


def _tablo_oku(yol: Path) -> dict:
    out = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def main():
    p = KOK / KART
    if not p.exists():
        print(f"🔴 VAKUM: kart dosyası yok — {KART}")
        print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
        return 2
    kod = _yorum_soy(p.read_text(encoding="utf-8"))

    swiftler = sorted(AGAC.rglob("*.swift"))
    if len(swiftler) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swiftler)} .swift bulundu — çok az.")
        return 2

    tablolar = {a: _tablo_oku(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · KART VAR VE YALNIZ GERÇEK SIFIRLANMADA ÇİZİLİR ═════════════
    _cift = _kosul_blogu(kod, ANAHTAR_CAGRI)
    kosul, blok = _cift if _cift else (None, None)
    if ANAHTAR_CAGRI not in kod:
        ihlal.append(
            f"Kırılma kartı YOK (`{ANAHTAR}` çizilmiyor) — streak sıfırlanan "
            "oyuncuya ne kaybettiği SÖYLENMİYOR. Sessiz kayıp, kaybın en kötü "
            "biçimidir.")
    elif blok is None:
        print(f"🔴 VAKUM: `{ANAHTAR}`ı çizen koşul bloğu ayrıştırılamadı.")
        return 2
    else:
        sik = kosul.replace(" ", "")
        if "cur==0" not in sik or "best>0" not in sik:
            ihlal.append(
                "Kırılma kartı GERÇEK sıfırlanmaya bağlı değil (`cur == 0, "
                "best > 0` kapısı yok) — hiç streak'i olmayana kayıp göstermek "
                "spekülatif korkudur, dürüstlük değil.")
        # ═══ Y2 · SAYILAR SUNUCUDAN ══════════════════════════════════════
        for alan in ("cycleDay", "track"):
            if alan not in kosul:
                ihlal.append(
                    f"Kırılma kartı `{alan}` alanını okumuyor — sayı sunucudan "
                    "gelmiyorsa kart uydurma bir ilerleme gösterir.")
        # ═══ Y3 · KARTTA CTA/SATIŞ YOK ═══════════════════════════════════
        if "Button" in blok or PARA.search(blok):
            ihlal.append(
                "Kırılma kartında DÜĞME ya da PARA işareti var — kaybın anı bir "
                "satış anına çevrilemez. Dürüst kayıp ile şantaj arasındaki fark "
                "tam olarak budur.")

    # ═══ Y4 · STREAK GERİ ALMA/DONDURMA HİÇBİR YERDE SATILMAZ ════════════
    for dosya in swiftler:
        bagil = dosya.relative_to(KOK).as_posix()
        try:
            gk = _yorum_soy(dosya.read_text(encoding="utf-8"))
        except (UnicodeDecodeError, OSError):
            continue
        for m in GERI_ALMA.finditer(gk):
            bas = max(0, m.start() - 200)
            pencere = gk[bas:m.end() + 200]
            if PARA.search(pencere):
                ihlal.append(
                    f"`{bagil}` streak GERİ ALMA/DONDURMA kavramını PARA ile "
                    f"aynı yerde taşıyor ('{m.group(0)[:40]}'). "
                    "[[user_pencere_bir_kez_acilir]]: 'erteleme kolaylığı "
                    "SATILAMAZ — streak freeze / telafi jetonu pencereyi "
                    "YALANLAR.' Pencere bir kez açılır; kaçan gün gerçekten kaçtı.")
    for tablo, t in tablolar.items():
        for anahtar, deger in t.items():
            if GERI_ALMA.search(anahtar) or GERI_ALMA.search(deger):
                if PARA.search(deger) or PARA.search(anahtar):
                    ihlal.append(
                        f"`{anahtar}` ({tablo.upper()}) streak geri alma/dondurmayı "
                        f"PARA ile birlikte anıyor: '{deger[:60]}'.")

    # ═══ Y5 · CÜMLE KAYBI VE KALANI BİRLİKTE SÖYLER ══════════════════════
    for dil in ("en", "tr"):
        deger = tablolar[dil].get(ANAHTAR)
        if not deger:
            ihlal.append(f"`{ANAHTAR}` {dil.upper()} tablosunda YOK ya da boş.")
            continue
        if not any(re.search(d, deger, re.I) for d in KAYIP[dil]):
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} değeri KAYBI söylemiyor: "
                f"'{deger[:60]}'. Yumuşatılmış kayıp bir teselli değil bir "
                "gizlemedir.")
        if not any(re.search(d, deger, re.I) for d in KALAN[dil]):
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} değeri NEYİN KALDIĞINI söylemiyor: "
                f"'{deger[:60]}'. Yalnız kayıp söylemek dürüstlük değil "
                "cezalandırmadır; oyuncu nereden devam edeceğini bilmeli.")
    en, tr = tablolar["en"].get(ANAHTAR), tablolar["tr"].get(ANAHTAR)
    if en and tr and en == tr:
        ihlal.append(f"`{ANAHTAR}` TR değeri EN ile BİREBİR AYNI.")

    if ihlal:
        print(f"🔴 KIRILMA KARTI KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Streak koptuğunda oyun İKİ şeyi birden yapmak zorunda:")
        print("   kaybı SÖYLEMEK ve onu KOZ OLARAK KULLANMAMAK. Bu kartın")
        print("   altına 'geri al — 500 Gold' koymak TEK SATIRDIR ve derleme geçer.")
        return 1

    print(f"✅ Kırılma kartı dürüst: gerçek sıfırlanmada çiziliyor · sayılar "
          f"sunucudan · CTA/para YOK · {len(swiftler)} .swift + 2 tabloda "
          f"streak geri-alma SATIŞI 0 · cümle kaybı VE kalanı söylüyor (EN+TR)")
    return 0


sys.exit(main())
