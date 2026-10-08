#!/usr/bin/env python3
"""
TÖREN SABİTLİĞİ NÖBETİ — satın alma törenleri ŞANS ÜRETMEZ, SÖZÜ AYNALAR
(2026-08-22, kalem PK-compliance-33)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Oyunun EN PAHALI anını üç host çiziyor:

    Components/Animations/PurchaseAscensionHost.swift   (taç töreni)
    Components/Animations/PackRevealHost.swift          (teslim töreni)
    Components/Common/PurchaseSuccessBadge.swift        (kart-içi onay)

Ve bu üçü, 3.739 kalemlik gerek korpusunda **compliance sınıfında SIFIR kez**
adı geçen yüzeylerdi (compliance sınıfı 294 kalem; üç sembolün isabeti 0).
Ekonomi/teknik gerekleri vardı — "his kaskadı yazılmalı", "celebration gate" —
ama *"burada ne YASAK"* diyen bir kalem yoktu. Sahipsiz değillerdi; COMPLIANCE
bakımından sahipsizdiler.

═══ KAPATILAN GERÇEK KUSUR ══════════════════════════════════════════════════
Nöbet yazılırken çapraz okuma **canlı bir yanlış beyan** buldu:

`PackRevealPayload.forSubscription(_:)` Gold merdivenini ESKİ hâliyle taşıyordu
(1.000 / 10.000 / 100.000 / 10.000.000). Oysa 2026-08-17'de merdiven düz hizmete
çevrilmiş, sunucu (`tier-grant.config.ts` → `firstGrant.gold`) ve mağaza metni
(`subs.<tier>.fp1`) 1.500 / 4.000 / 22.500 / 225.000'e hizalanmıştı.

`PurchaseScreen.purchase(_:)` bu payload'ı `.unreported` dalında — grant özeti
DÖNDÜREMEYEN sunucu sürümünde — doğrudan `.packReveal`e post eder. O dalda
Ultimate satın alan oyuncu kartında "225,000 Gold" okurken teslim töreninde
**+10,000,000 GOLD** count-up'ı izliyordu: **44× fazla-iddia**, kataloğun en
pahalı ürününde, paranın karşılığının hissedildiği TEK anda. Dört kademenin
DÖRDÜ de sapmıştı.

Bu, `eb34e8e`de yaşanan hatanın aynısıdır (o turda mağazanın yedi yüzeyi
düzeltilmiş, bu tören fabrikası SEKİZİNCİ yüzey olarak atlanmıştı). Sunucudaki
`tests/subscription/store-promise-parity.test.ts` mağaza metnini sunucuyla
karşılaştırıyordu — ama töreni kimse karşılaştırmıyordu.

═══ NE ÖLÇER (dört kapı) ════════════════════════════════════════════════════
A) RASTGELELİK YASAĞI — üç tören dosyasında `random` / `shuffle` /
   `randomElement` YASAK. Satın alma sonucunda şans yoktur: teslim edilen şey
   satın almadan ÖNCE karta yazılıdır (mystery-box değil, teslim töreni).
B) PAYLOAD ALAN TABLOSU — `PackRevealPayload` alanları çıpalanmıştır
   (`gold` · `accentHex` · `items` · `grantsLFABuff`). Yeni alan eklenirse
   nöbet kırılır: sessizce "rastgele/koşullu" bir alan sızamaz, gözden geçirilir.
C) ÇAPRAZ TEST — GOLD: `forSubscription` sayıları ↔ `subs.<tier>.fp1`
   (EN **ve** TR). İki taraf AYNI sabitten okumaz: biri Swift kaynağı, diğeri
   iki ayrı `.strings` tablosu. Kartta yazan 1 artarsa bu kapı KIRILIR.
D) ÇAPRAZ TEST — İTEM: `forSubscription` item kodları ↔ `PurchaseScreen`
   `SubscriptionTierCard(grantIcons:)`. Yine iki ayrı dosya.

⚠ KAPSAM SINIRI: bu nöbet `.unreported` YEDEK yolunu ölçer. Ana yol
(`.granted`) sunucu özetinden kurulur ve zaten server-otoriterdir; onu
sunucudaki parite testi kollar. Bulunmayan her şey temiz DEĞİLDİR.

⚠ SUNUCU ÇAPASI opsiyoneldir (çapraz depo) — bulunursa ÜÇÜNCÜ kaynak olarak
karşılaştırılır, bulunmazsa **ATLANDIĞI AÇIKÇA BASILIR**; sessiz geçiş yok.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

PACK_REVEAL = KAYNAK / "Components/Animations/PackRevealHost.swift"
ASCENSION = KAYNAK / "Components/Animations/PurchaseAscensionHost.swift"
SUCCESS_BADGE = KAYNAK / "Components/Common/PurchaseSuccessBadge.swift"
PURCHASE_SCREEN = KAYNAK / "View/Main/Purchase/PurchaseScreen.swift"
STRINGS = {
    "EN": KAYNAK / "Localization/en.lproj/Localizable.strings",
    "TR": KAYNAK / "Localization/tr.lproj/Localizable.strings",
}

# Sunucu grant tablosu — ÜÇÜNCÜ kaynak (çapraz depo, opsiyonel).
SUNUCU_GRANT = ortak_kok("kardes") / "src/features/subscription/grant/tier-grant.config.ts"

TOREN_DOSYALARI = [PACK_REVEAL, ASCENSION, SUCCESS_BADGE]

# ── A) rastgelelik. `Int.random(in:)` · `.randomElement()` · `.shuffled()` ·
# çıplak `random` değişkeni — hepsi tören yüzeyinde yasak.
RASTGELE = re.compile(r"\b\w*[Rr]andom\w*\b|\b\w*[Ss]huffle\w*\b")

# ── B) payload alan tablosu (SEMBOL çapası — satır numarası DEĞİL).
PAYLOAD_ALANLARI = {"gold", "accentHex", "items", "grantsLFABuff"}

KADEMELER = [("basic", "BASIC"), ("premium", "PREMIUM"), ("pro", "PRO"), ("ultimate", "ULTIMATE")]


def kodu_ayikla(src: str) -> str:
    """Yorumları düşürür — bir kusuru ANLATAN yorum, kusurun kendisi sayılmasın."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # Tırnak içindeki "//" yorum değildir (URL vb.).
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def sayi(metin: str) -> int | None:
    """`1,500 Gold` / `1.500 Gold` → 1500. Binlik ayracı EN virgül, TR nokta."""
    m = re.search(r"(\d[\d.,\u00a0 ]*\d|\d)", metin)
    if not m:
        return None
    ham = re.sub(r"[.,\u00a0 ]", "", m.group(1))
    return int(ham) if ham.isdigit() else None


def strings_anahtar(metin: str, anahtar: str) -> str | None:
    m = re.search(r'"%s"\s*=\s*"([^"]*)"' % re.escape(anahtar).replace(r"\.", r"\."), metin)
    return m.group(1) if m else None


def for_subscription_tablosu(kod: str) -> dict[str, tuple[int, list[str]]]:
    """`forSubscription` switch'inden kademe → (gold, item kodları)."""
    govde = kod.split("static func forSubscription(", 1)
    if len(govde) < 2:
        return {}
    govde = govde[1]
    # Bir sonraki `static func` / `}` bloğuna kadar — switch case'leri yeter.
    tablo: dict[str, tuple[int, list[str]]] = {}
    for anahtar, _ in KADEMELER:
        m = re.search(
            r"case\s+\.%s:\s*\n\s*return\s+\.init\(gold:\s*([\d_]+)[\s\S]*?items:\s*rep\(\[([^\]]*)\]\)"
            % anahtar,
            govde,
        )
        if not m:
            continue
        gold = int(m.group(1).replace("_", ""))
        kodlar = re.findall(r'"([^"]+)"', m.group(2))
        tablo[anahtar] = (gold, kodlar)
    return tablo


def grant_icons_tablosu(kod: str) -> dict[str, list[str]]:
    """`SubscriptionTierCard(tier: "PRO", … grantIcons: [...])` → kademe → kodlar."""
    tablo: dict[str, list[str]] = {}
    for anahtar, buyuk in KADEMELER:
        m = re.search(r'tier:\s*"%s"[\s\S]*?grantIcons:\s*\[([^\]]*)\]' % buyuk, kod)
        if not m:
            continue
        tablo[anahtar] = re.findall(r'"([^"]+)"', m.group(1))
    return tablo


def sunucu_gold_tablosu(src: str) -> list[int]:
    """`firstGrant: { … gold: N … }` sırasıyla — Basic→Ultimate."""
    return [int(x.replace("_", "")) for x in re.findall(r"firstGrant[^}]*?gold:\s*([\d_]+)", src, re.S)]


def main() -> int:
    ihlaller: list[str] = []

    # ── 🔴 VAKUM 0: dosyalar GERÇEKTEN var mı? "Bulunamadı" sessizce yeşil olamaz.
    eksik = [y for y in TOREN_DOSYALARI + [PURCHASE_SCREEN] + list(STRINGS.values()) if not y.exists()]
    if eksik:
        print("🔴 VAKUM: ölçülecek dosya bulunamadı — yol yanlış ya da dosya taşınmış:")
        for y in eksik:
            print(f"   ✕ {y}")
        return 1

    # ── 🔴 VAKUM 1: dedektör bilinen POZİTİFİ yakalıyor mu?
    if not RASTGELE.search("let bonus = Int.random(in: 0...5)"):
        print("🔴 DEDEKTÖR KÖR: bilinen rastgelelik deseni yakalanamadı.")
        return 1
    if not RASTGELE.search("let x = items.shuffled()"):
        print("🔴 DEDEKTÖR KÖR: `shuffled()` yakalanamadı.")
        return 1
    # Ve bilinen NEGATİFİ elemeli.
    if RASTGELE.search("let ordered = items.sorted()"):
        print("🔴 DEDEKTÖR GEVŞEK: rastgele olmayan ifadeyi de yakalıyor.")
        return 1
    if kodu_ayikla("// let bonus = Int.random(in: 0...5)").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    # Sayı ayrıştırıcı iki dilde de doğru okumalı (TR nokta / EN virgül).
    if sayi("1,500 Gold") != 1500 or sayi("225.000 Gold") != 225000:
        print("🔴 DEDEKTÖR KÖR: binlik ayracı ayrıştırıcısı bozuk.")
        return 1

    # ═══ A) RASTGELELİK YASAĞI ═══════════════════════════════════════════════
    for y in TOREN_DOSYALARI:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for m in RASTGELE.finditer(kod):
            satir = kod[: m.start()].count("\n") + 1
            ihlaller.append(
                f"A · {y.name}:{satir} → `{m.group(0)}` — satın alma töreni ŞANS "
                f"ÜRETEMEZ. Teslim edilen içerik satın almadan ÖNCE karta yazılıdır; "
                f"törende rastgelelik onu mystery-box'a çevirir."
            )

    pack_kod = kodu_ayikla(PACK_REVEAL.read_text(encoding="utf-8", errors="replace"))
    ekran_kod = kodu_ayikla(PURCHASE_SCREEN.read_text(encoding="utf-8", errors="replace"))

    # ═══ B) PAYLOAD ALAN TABLOSU ═════════════════════════════════════════════
    m = re.search(r"struct PackRevealPayload:\s*Equatable\s*\{([\s\S]*?)\n\}", pack_kod)
    if not m:
        print("🔴 VAKUM: `struct PackRevealPayload` bulunamadı — sembol çapası kaydı.")
        return 1
    alanlar = set(re.findall(r"\b(?:let|var)\s+(\w+)\s*:", m.group(1)))
    if not alanlar:
        print("🔴 VAKUM: PackRevealPayload gövdesinde HİÇ alan okunamadı — ayrıştırıcı bozuk.")
        return 1
    if alanlar != PAYLOAD_ALANLARI:
        yeni = sorted(alanlar - PAYLOAD_ALANLARI)
        giden = sorted(PAYLOAD_ALANLARI - alanlar)
        ihlaller.append(
            f"B · PackRevealPayload alan tablosu DEĞİŞTİ — yeni: {yeni or '—'} · "
            f"kaybolan: {giden or '—'}. Yeni alan sessizce rastgeleleşemez ya da "
            f"karttaki sözden sapamaz: tabloyu bu nöbette güncelle ve C/D çapraz "
            f"testlerinin yeni alanı da kapsadığını doğrula."
        )

    # ═══ C) ÇAPRAZ TEST — GOLD (Swift ↔ EN .strings ↔ TR .strings) ═══════════
    toren = for_subscription_tablosu(pack_kod)
    if len(toren) != 4:
        print(f"🔴 VAKUM: `forSubscription` switch'inden {len(toren)}/4 kademe okundu — ayrıştırıcı bozuk.")
        return 1

    strings_metin = {ad: y.read_text(encoding="utf-8", errors="replace") for ad, y in STRINGS.items()}
    karsilastirilan_gold = 0
    for anahtar, _ in KADEMELER:
        toren_gold = toren[anahtar][0]
        for dil, metin in strings_metin.items():
            ham = strings_anahtar(metin, f"subs.{anahtar}.fp1")
            if ham is None:
                ihlaller.append(
                    f"C · `subs.{anahtar}.fp1` {dil} tablosunda YOK — karttaki söz "
                    f"okunamıyor, tören karşılaştırılamıyor."
                )
                continue
            kart_gold = sayi(ham)
            if kart_gold is None:
                ihlaller.append(f"C · `subs.{anahtar}.fp1` ({dil}) sayı içermiyor: {ham!r}")
                continue
            karsilastirilan_gold += 1
            if kart_gold != toren_gold:
                ihlaller.append(
                    f"C · {anahtar.upper()} GOLD AYRIŞMASI — kart ({dil} "
                    f"`subs.{anahtar}.fp1`) {kart_gold:,} diyor, teslim töreni "
                    f"(`PackRevealPayload.forSubscription`) {toren_gold:,} sayıyor. "
                    f"Ödeyen oyuncuya kartta yazandan başka bir sayı gösterilir."
                )

    # ═══ D) ÇAPRAZ TEST — İTEM (PackRevealHost ↔ PurchaseScreen) ═════════════
    ikonlar = grant_icons_tablosu(ekran_kod)
    if len(ikonlar) != 4:
        print(f"🔴 VAKUM: PurchaseScreen'den {len(ikonlar)}/4 `grantIcons` okundu — ayrıştırıcı bozuk.")
        return 1
    karsilastirilan_item = 0
    for anahtar, _ in KADEMELER:
        toren_kodlar = toren[anahtar][1]
        kart_kodlar = ikonlar[anahtar]
        if not toren_kodlar or not kart_kodlar:
            print(f"🔴 VAKUM: {anahtar} item listesi BOŞ okundu — ayrıştırıcı bozuk.")
            return 1
        karsilastirilan_item += 1
        if toren_kodlar != kart_kodlar:
            ihlaller.append(
                f"D · {anahtar.upper()} İTEM AYRIŞMASI — kart `grantIcons` "
                f"{kart_kodlar}, teslim töreni {toren_kodlar}. Kartta gösterilen "
                f"şerit ile törende inen şerit aynı olmak zorunda."
            )

    # ═══ SUNUCU ÇAPASI (üçüncü kaynak, opsiyonel — ATLARSA SÖYLER) ═══════════
    sunucu_notu = "⚠ SUNUCU ÇAPASI ATLANDI (çapraz depo bulunamadı) — C yalnız iki kaynak gördü."
    if SUNUCU_GRANT.exists():
        sunucu = sunucu_gold_tablosu(SUNUCU_GRANT.read_text(encoding="utf-8", errors="replace"))
        if len(sunucu) < 4:
            ihlaller.append(
                f"S · sunucu `firstGrant.gold` tablosundan {len(sunucu)}/4 değer okundu — "
                f"ayrıştırıcı ya da tablo değişmiş; üçüncü kaynak DOĞRULANAMADI."
            )
        else:
            for i, (anahtar, _) in enumerate(KADEMELER):
                if sunucu[i] != toren[anahtar][0]:
                    ihlaller.append(
                        f"S · {anahtar.upper()} — sunucu {sunucu[i]:,} Gold veriyor, "
                        f"tören {toren[anahtar][0]:,} sayıyor. İstemci sunucuyu AYNALAR."
                    )
            sunucu_notu = f"· sunucu çapası KOŞTU (tier-grant.config.ts → {sunucu[:4]})"
    if ihlaller:
        print(f"🔴 TÖREN SABİTLİĞİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ TÖREN SABİTLİĞİ TEMİZ")
    print(f"   · {len(TOREN_DOSYALARI)} tören dosyasında rastgelelik YOK (A)")
    print(f"   · PackRevealPayload alanları çıpalı: {sorted(PAYLOAD_ALANLARI)} (B)")
    print(f"   · {karsilastirilan_gold} Gold karşılaştırması (4 kademe × EN/TR) ayrışmadı (C)")
    print(f"   · {karsilastirilan_item} item şeridi kart ile birebir (D)")
    print(f"   {sunucu_notu}")
    print("   ⚠ KAPSAM: `.unreported` YEDEK yolu ölçülür; `.granted` ana yolu")
    print("     sunucu özetinden kurulur (sunucudaki parite testi kollar).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
