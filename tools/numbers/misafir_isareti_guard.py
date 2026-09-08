#!/usr/bin/env python3
"""
MİSAFİR İŞARETİ — oyuncu misafir olduğunu CHROME'da görür.
(2026-09-08, PK-gorsel-24)

═══ KUSUR NEYDİ (ölçüldü) ═════════════════════════════════════════════════════
Kalem: *"iOS'ta MİSAFİR olduğunu söyleyen kalıcı görsel işaret yok — chrome'un
hiçbir yerinde (üst bar, çekmece, tab bar) misafir hâli çizilmiyor. Prod'da
misafir→kalıcı dönüşüm 0/14."*

ÖLÇÜM DOĞRULADI: `isGuest`/`isAnonymous` ağaçta ON BİR dosyada okunuyordu ama
hiçbiri chrome değildi — okuyanlar ViewModel'ler, satın alma uyarıları, hesap
sayfası ve bağlama sheet'iydi. Yani oyuncu misafir olduğunu ancak bir işlem
YARIDA KESİLDİĞİNDE öğreniyordu.

Bunun bedeli MONEY IN'e doğrudan bağlı: misafir ilerlemesi CİHAZA bağlıdır ve
oyuncu bunu bilmiyorsa kaybı ancak kaybettikten sonra görür. Dönüşüm hunisinin
ilk halkası "bu hesap henüz senin değil" cümlesinin GÖRÜNMESİDİR.

═══ KURAL ═════════════════════════════════════════════════════════════════════
Chrome üçlüsünden (`MainTabView` · `HeaderView` · `SideMenuView`) EN AZ BİRİ
misafir hâlini OKUMALI ve o okumanın bir ÇİZİM sonucu olmalı. "Okuyor ama
çizmiyor" ölü ölçümdür.

═══ NEDEN "OKUMA" DEĞİL "ÇİZİM" ÖLÇÜLÜYOR ════════════════════════════════════
Kalemin önerdiği kapı *"`GuestSession.isGuest` okumasının üçlüden en az
birinde bulunması"* idi. Bu tek başına ZAYIF olurdu: bir `@ObservedObject`
bildirimi bırakılıp koşul silinirse okuma DURUYOR, işaret KAYBOLUYOR ve kapı
yeşil kalıyordu ([[feedback_varlik_sorgusu_kordur]] — doğru soru "kaç kez ·
nerede · hangi rolle"). Bu yüzden nöbet üç şeyi birlikte arar: bildirim ·
KOŞUL · koşulun içinde çizilen METİN anahtarı.

═══ VE İKİ ŞEYİ AYRICA ÇİVİLER ═══════════════════════════════════════════════
① ROZET ALTIN OLAMAZ. `brandGold` bu oyunda KAZANILMIŞ olana ayrılmıştır;
   misafirlik bir kazanım değil bir HÂLDİR. Altın bir "MİSAFİR" rozeti,
   kazanılmamış işareti kazanılmış diliyle boyar.
② BASKI DİLİ OLAMAZ. Misafir satırı bir olgu söyler ("ilerlemen yalnız bu
   cihazda"), bir emir ya da geri sayım değil — sahte kıtlık yasağı bu
   yüzeyde de geçerlidir.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Üç chrome dosyasının üçü de ÖNCE aranır; biri yoksa çıkış 2. Tablolar sayılır.
Ve "hiç okuyan yok" ile "dosya taşınmış" AYRI raporlanır.

Kullanım:  python3 tools/numbers/misafir_isareti_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

CHROME = {
    "MainTabView": "CryptoHighway/View/MainTabView.swift",
    "HeaderView": "CryptoHighway/NewComponents/Activity/HeaderView.swift",
    "SideMenuView": "CryptoHighway/Components/MainTab/SideMenuView.swift",
}

# Misafir hâlini söyleyen okumalar — kaynak Firebase oturumudur.
OKUMA = re.compile(r"\b(isGuestSession|isGuest|isAnonymous)\b")
# Anahtar ailesi: işaretin çizdiği metin.
ANAHTARLAR = ["menu.identity.guest", "menu.identity.guest.note"]

TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# Baskı dili — misafir satırında YASAK (sahte kıtlık / emir kipi).
BASKI = [
    (r"\bhurry\b|\bacele\b", "acele ettirme"),
    (r"\bonly\s+\d+\s+(left|day)|son\s+\d+\s+(gün|hak)", "sahte kıtlık"),
    (r"\bnow\b\s*!|\bhemen\b\s*!", "emir kipi + ünlem"),
    (r"\byou('| wi)ll lose\b|kaybedeceksin", "kayıp tehdidi"),
]

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    ZORUNLU: bu düzeltmenin gerekçe yorumları `isGuestSession`ı ve anahtar
    adlarını ALINTILIYOR. Soyulmazsa nöbet bir yorumu ÇİZİM sanardı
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


def _kosul_govdesi(kod: str):
    """Misafir okumasını KOŞUL olarak kullanan `if` bloğunun gövdesi.

    Bulamazsa None — çağıran bunu 'okuyor ama çizmiyor' sayar, temizlik değil.
    """
    for m in re.finditer(r"if\s+[^\n{]*\b(isGuestSession|isGuest|isAnonymous)\b[^\n{]*\{",
                         kod):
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
                    return kod[bas:j + 1]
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
    kod = {}
    for ad, bagil in CHROME.items():
        p = KOK / bagil
        if not p.exists():
            print(f"🔴 VAKUM: chrome dosyası yok — {bagil}")
            print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; 'işaret yok' ile")
            print("   'dosya yok' AYRI şeylerdir ve burada karıştırılmaz.")
            return 2
        kod[ad] = _yorum_soy(p.read_text(encoding="utf-8"))

    tablolar = {a: _tablo_oku(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · ÜÇLÜDEN EN AZ BİRİ MİSAFİR HÂLİNİ OKUR ═════════════════════
    okuyanlar = [ad for ad, k in kod.items() if OKUMA.search(k)]
    if not okuyanlar:
        ihlal.append(
            "Chrome üçlüsünün HİÇBİRİ misafir hâlini okumuyor "
            f"({' · '.join(CHROME)}). Oyuncu misafir olduğunu ancak bir işlem "
            "YARIDA KESİLDİĞİNDE öğrenir; ilerlemesinin cihaza bağlı olduğunu "
            "hiç görmez.")

    # ═══ Y2 · OKUMA BİR ÇİZİME BAĞLI ═════════════════════════════════════
    cizen, govde = None, None
    for ad in okuyanlar:
        g = _kosul_govdesi(kod[ad])
        if g and any(a in g for a in ANAHTARLAR):
            cizen, govde = ad, g
            break
    if okuyanlar and cizen is None:
        ihlal.append(
            f"Misafir hâli OKUNUYOR ({' · '.join(okuyanlar)}) ama hiçbir koşul "
            "gövdesinde işaret ÇİZİLMİYOR — bildirimi bırakıp koşulu silmek "
            "ölçümü ayakta, işareti YOK bırakır (ölü ölçüm).")

    # ═══ Y3 · ROZET ALTIN OLAMAZ ═════════════════════════════════════════
    if govde and "brandGold" in govde:
        ihlal.append(
            "Misafir rozeti `brandGold` taşıyor — altın bu oyunda KAZANILMIŞ "
            "olana ayrılmıştır. Misafirlik bir kazanım değil bir HÂLDİR; "
            "kazanılmamış işaret kazanılmış diliyle boyanamaz.")

    # ═══ Y4 · METİN İKİ DİLDE, BASKI DİLİ YOK ════════════════════════════
    for anahtar in ANAHTARLAR:
        en, tr = tablolar["en"].get(anahtar), tablolar["tr"].get(anahtar)
        if not en:
            ihlal.append(f"`{anahtar}` EN tablosunda YOK ya da boş.")
        if not tr:
            ihlal.append(f"`{anahtar}` TR tablosunda YOK ya da boş.")
        if en and tr and en == tr:
            ihlal.append(
                f"`{anahtar}` TR değeri EN ile BİREBİR AYNI — misafir kendi "
                "durumunu yabancı dilde okur.")
        for deger, dil in ((en, "EN"), (tr, "TR")):
            if not deger:
                continue
            for desen, ne in BASKI:
                if re.search(desen, deger, re.I):
                    ihlal.append(
                        f"`{anahtar}` {dil} değeri BASKI DİLİ taşıyor ({ne}): "
                        f"'{deger[:60]}'. Misafir satırı bir OLGU söyler, bir "
                        "emir ya da tehdit değil.")

    if ihlal:
        print(f"🔴 MİSAFİR İŞARETİ KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Misafir ilerlemesi CİHAZA bağlıdır. Oyuncu bunu bilmiyorsa")
        print("   kaybı ancak kaybettikten sonra görür — ve dönüşüm hunisinin")
        print("   ilk halkası tam olarak bu cümlenin GÖRÜNMESİDİR.")
        return 1

    print(f"✅ Misafir işareti chrome'da: `{cizen}` hâli okuyor ve ÇİZİYOR · "
          f"rozet altın DEĞİL (kazanılmamış işaret) · "
          f"{len(ANAHTARLAR)} anahtar EN+TR, baskı dili 0")
    return 0


sys.exit(main())
