#!/usr/bin/env python3
"""
KOZMETİK STAT KAPISI — kozmetik yol GÜÇ taşıyamaz, mimari olarak.
(2026-09-08, indeks:22.1 / BUSHIDŌ B1)

═══ KALEM NE İSTİYOR ══════════════════════════════════════════════════════════
`indeks:22.1` = *"B1 kozmetik overlay altyapısı (**stat yolu mimari kapalı**)"*.
İçerik paketinin kendi cümlesi (bushido-content-pack.md:349):

    "Hiçbir varyant stat vermez; B1 cosmetic-only overlay alanı üzerinden ship
     edilir ('stat etkisi var mı?' PR maddesi zorunlu)."

Kalem İKİ parçadır ve bu nöbet YALNIZ İKİNCİSİNİ kapatır:
  ① overlay ALTYAPISI (görsel katman) — HENÜZ YOK, kuyrukta.
  ② STAT YOLUNUN KAPALILIĞI — bugün kapalı ve BU NÖBET onu kapalı TUTAR.

⚠ Bu ayrım açıkça yazılıyor çünkü ikisini birleştirip "22.1 bitti" demek
  yarım işi tam göstermek olurdu.

═══ NİYE ŞİMDİ, ALTYAPI GELMEDEN ══════════════════════════════════════════════
Çünkü garanti, korumak istediği şeyden ÖNCE gelmelidir. Overlay indiğinde
"stat de taşısın" bir SATIR ekleme meselesidir; o satırı yasaklayan şey
bugün YOKSA, yasak overlay'in ineceği gün bir hatırlama işine döner.
Ve bu hatırlama işi bir DOKUNULMAZI koruyor: *pay-to-win yapısal imkânsız ·
skor satın alınamaz*. Yapısal imkânsızlık bir niyet değil bir KAPIDIR.

═══ BUGÜNKÜ ÖLÇÜM (iddia değil) ═══════════════════════════════════════════════
· `IdentitySet` (doktrin hattı tipi) YALNIZ kozmetik üye taşıyor:
  `codes` · `title` · `doctrineLine` · `accent` · `accentHex`.
· iOS `CosmeticCatalog` sözleşmesi YALNIZ `showcase` (slot/fiyat) ve
  `nameColor` (palet/fiyat) taşıyor — stat alanı YOK.
· Sunucu kozmetik yolu (`cosmetic-purchase.service.ts`) iki Gold sink'ten
  ibaret ve kendi başlığı diyor ki: *"USD SKU YOKTUR"* + slot tavanı 6 çünkü
  *"tavansız bir sink 'ne kadar Gold'un varsa o kadar görünürsün' demek
  olurdu — bu, sıralamanın satın alınamaz olduğu yasasının kozmetik ikizidir."*

═══ NİYE `codes` MUAF ═════════════════════════════════════════════════════════
`IdentitySet.codes` bir GRANT değil bir ÜYELİK LİSTESİDİR: hangi eşyaların o
seti tamamladığını söyler. O eşyaların kendi statları vardır ve olması
gerekir — yasak olan, SETİN KENDİSİNİN (kozmetik kimliğin) güç taşımasıdır.
Muafiyet burada yazılıdır ki bir sonraki tur onu "unutulmuş delik" sanmasın.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Üç çapa (kimlik tipi · iOS sözleşmesi · sunucu servisi) ÖNCE aranır; biri
yoksa çıkış 2. "Stat bulamadım" ile "dosyayı bulamadım" ASLA aynı çıkışı
vermez.

Kullanım:  python3 tools/numbers/kozmetik_stat_kapisi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
SRV_KOK = ortak_kok("ev")

KIMLIK = "CryptoHighway/Components/Identity/SetCompletionHost.swift"
SOZLESME = "CryptoHighway/Service/BackendService/CosmeticService.swift"
SUNUCU = "src/features/user/cosmetic-purchase.service.ts"
ALIS = "CryptoHighway/Components/Silkroad/BuyItemSheet.swift"
SORGU = "kozmetikParcaMi"
IFSA = "merchant.buy.cosmeticOnly"

# Kozmetik bir tipte GÜÇ kokan üye adları. Kelime değil KÖK aranır.
GUC_KOKLERI = [
    "multiplier", "carpan", "bonus", "damage", "hasar", "power", "guc",
    "aps", "score", "skor", "buff", "stat", "boost", "yield", "rate",
    "speed", "hiz", "level", "seviye", "tier",
]
# Kozmetik olduğu ÖLÇÜLEREK bilinen üyeler — muafiyet GEREKÇESİYLE.
MUAF = {
    "codes": (
        "GRANT değil ÜYELİK listesi: hangi eşyaların seti tamamladığını söyler. "
        "O eşyaların statı vardır ve olmalıdır; yasak olan SETİN güç taşımasıdır."
    ),
    "accent": "renk (RDL token'ı)",
    "accentHex": "rengin dize hâli",
    "title": "unvan metni",
    "doctrineLine": "doktrin cümlesi",
}

# iOS kozmetik sözleşmesinde İZİN VERİLEN alanlar — dışındaki her alan bir
# KARARDIR ve buraya gerekçesiyle yazılmadan doğamaz.
SOZLESME_ALANLARI = {
    "showcase", "nameColor", "slots", "bonus", "maxBonus", "nextPriceGold",
    "current", "palette", "priceGold",
}

# Sunucu kozmetik yolunda ASLA geçmemesi gerekenler: eşya/stat VERME.
SUNUCU_YASAK = [
    ("addUserItemByCode", "kozmetik yol EŞYA veremez — kozmetik bir sink'tir, bir grant değil"),
    ("grantItem", "kozmetik yol EŞYA veremez"),
    ("applyBuff", "kozmetik yol BUFF veremez"),
]


def _yorum_soy_swift(kaynak: str) -> str:
    """Swift yorumlarını boşlukla doldurur (yapı korunur).

    ZORUNLU: bu dosyaların gerekçe yorumları yasak kökleri ALINTILIYOR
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


def _govde(kod, desen):
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main():
    kimlik_p = IOS_KOK / KIMLIK
    sozlesme_p = IOS_KOK / SOZLESME
    sunucu_p = SRV_KOK / SUNUCU

    for ad, p in (("kimlik tipi", kimlik_p), ("iOS sözleşmesi", sozlesme_p),
                  ("sunucu servisi", sunucu_p)):
        if not p.exists():
            print(f"🔴 VAKUM: {ad} dosyası yok — {p}")
            print("   'Stat bulamadım' ile 'dosyayı bulamadım' AYRI şeylerdir;")
            print("   burada karıştırılmaz.")
            return 2

    kimlik = _yorum_soy_swift(kimlik_p.read_text(encoding="utf-8"))
    sozlesme = _yorum_soy_swift(sozlesme_p.read_text(encoding="utf-8"))
    sunucu = sunucu_p.read_text(encoding="utf-8")

    govde = _govde(kimlik, re.compile(r"enum\s+IdentitySet\s*:"))
    if govde is None:
        print("🔴 VAKUM: `enum IdentitySet` gövdesi ayrıştırılamadı.")
        print("   Tip yeniden adlandırılmış olabilir; ölçüm anlamsızdır.")
        return 2

    ihlal = []

    # ═══ Y1 · KİMLİK TİPİ GÜÇ TAŞIMAZ ════════════════════════════════════
    uyeler = set(re.findall(r"\bvar\s+([A-Za-z_]\w*)\s*:", govde))
    uyeler |= set(re.findall(r"\bfunc\s+([A-Za-z_]\w*)\s*\(", govde))
    if not uyeler:
        print("🔴 VAKUM: `IdentitySet` içinde HİÇ üye bulunamadı.")
        print("   Boş kümede her iddia doğrudur; bu bir ölçüm değildir.")
        return 2
    for uye in sorted(uyeler):
        if uye in MUAF:
            continue
        d = uye.lower()
        for kok in GUC_KOKLERI:
            if kok in d:
                ihlal.append(
                    f"`IdentitySet.{uye}` GÜÇ kokuyor (kök `{kok}`) ve muafiyet "
                    "listesinde YOK. Doktrin hattı bir KİMLİKTİR; güç taşırsa "
                    "kozmetik satın alma bir pay-to-win kapısına dönüşür.")
                break

    # ═══ Y2 · iOS SÖZLEŞMESİ STAT ALANI DOĞURAMAZ ════════════════════════
    kat = _govde(sozlesme, re.compile(r"struct\s+CosmeticCatalog\s*:"))
    if kat is None:
        print("🔴 VAKUM: `struct CosmeticCatalog` gövdesi ayrıştırılamadı.")
        return 2
    alanlar = set(re.findall(r"\blet\s+([A-Za-z_]\w*)\s*:", kat))
    if not alanlar:
        print("🔴 VAKUM: `CosmeticCatalog` içinde HİÇ alan bulunamadı.")
        return 2
    for alan in sorted(alanlar - SOZLESME_ALANLARI):
        ihlal.append(
            f"`CosmeticCatalog.{alan}` sözleşmeye YENİ bir alan olarak girmiş. "
            "Kozmetik sözleşme kapalıdır: yeni alan bir KARARDIR ve nöbetin "
            "izin listesine GEREKÇESİYLE yazılmadan doğamaz.")

    # ═══ Y3 · SUNUCU KOZMETİK YOLU EŞYA/BUFF VERMEZ ══════════════════════
    for sembol, neden in SUNUCU_YASAK:
        if re.search(r"\b" + re.escape(sembol) + r"\s*\(", sunucu):
            ihlal.append(f"`{SUNUCU}` `{sembol}(` çağırıyor — {neden}.")

    # ═══ Y4 · KOZMETİK YOL USD SKU AÇAMAZ ════════════════════════════════
    # Servisin KENDİ kararı: "İkisi de GOLD ile alınır; USD SKU YOKTUR."
    if re.search(r"\b(productId|skuId|storekit|StoreKit)\b", sunucu):
        ihlal.append(
            f"`{SUNUCU}` bir USD/StoreKit ürün kimliğine dokunuyor — kendi "
            "kayıtlı kararı 'İkisi de GOLD ile alınır; USD SKU YOKTUR' diyor. "
            "Kozmetiği gerçek paraya bağlamak, Gold sink'i satış rafına çevirir.")

    # ═══ Y5 · OYUNCUYA SÖYLENİR (PK-doktrin-10) ══════════════════════════
    # Mimari kapalılık YETMEZ: parasını veren oyuncu ne ALMADIĞINI da
    # bilmelidir. Kimlik parçaları oyunun en pahalı Gold kalemleri arasında
    # ve hiç stat vermiyorlar; ödeme anında bu SÖYLENİR.
    alis_p = IOS_KOK / ALIS
    if not alis_p.exists():
        print(f"🔴 VAKUM: satın alma yüzeyi yok — {ALIS}")
        return 2
    alis = _yorum_soy_swift(alis_p.read_text(encoding="utf-8"))
    if SORGU not in alis:
        ihlal.append(
            f"`{ALIS}` kimlik parçasını TANIMIYOR (`{SORGU}` yok) — oyuncu "
            "120.000 Gold'luk bir kozmetiği, kozmetik olduğunu bilmeden alır.")
    elif IFSA not in alis:
        ihlal.append(
            f"`{ALIS}` kimlik parçasını tanıyor ama `{IFSA}` cümlesini "
            "ÇİZMİYOR — tanımak söylemek değildir.")
    # Ve sorgu TÜRETİLMİŞ olmalı: elle yazılmış ikinci bir kod listesi ilk
    # yeni parçada sessizce ayrışır ve o parça ifşayı GÖRMEDEN satılır.
    sorgu_govde = _govde(kimlik, re.compile(r"static\s+func\s+" + SORGU + r"\s*\("))
    if sorgu_govde is None:
        print(f"🔴 VAKUM: `{SORGU}` gövdesi ayrıştırılamadı.")
        return 2
    if "allCases" not in sorgu_govde or "codes" not in sorgu_govde:
        ihlal.append(
            f"`{SORGU}` cevabı `allCases`in `codes`undan TÜRETMİYOR — elle "
            "yazılan ikinci bir liste ilk yeni parçada sessizce ayrışır.")
    # 🔴 ALT DİZE ARAMASI YETMEZ — bugün BİZZAT yaşandı: dize ekleyicim
    #    satırı ortadan böldü ve anahtar bozuk bir satırın İÇİNDE duruyordu;
    #    alt-dize araması onu "var" saydı. Anahtar AYRIŞTIRILARAK okunur:
    #    `"anahtar" = "değer";` biçimini tutmayan satır bir kayıt DEĞİLDİR
    #    ([[feedback_dolu_alan_dogru_deger_degil]] — alan dolu, değer yanlış).
    satir_deseni = re.compile(
        r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
    for dil, tablo in (("EN", "en"), ("TR", "tr")):
        yol = IOS_KOK / ("CryptoHighway/Localization/%s.lproj/Localizable.strings" % tablo)
        deger = None
        if yol.exists():
            for satir in yol.read_text(encoding="utf-8").splitlines():
                m = satir_deseni.match(satir)
                if m and m.group(1) == IFSA:
                    deger = m.group(2)
                    break
        if not deger:
            ihlal.append(
                f"`{IFSA}` {dil} tablosunda GEÇERLİ bir kayıt olarak YOK "
                "(anahtar bozuk bir satırın içinde duruyor olabilir — alt dize "
                "aramak bunu 'var' sanır).")

    if ihlal:
        print(f"🔴 KOZMETİK STAT KAPISI KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   'Pay-to-win yapısal imkânsız' bir niyet değil bir KAPIDIR:")
        print("   kozmetik yol güç taşıyamıyorsa, kozmetik satın almak güç")
        print("   satın almak olamaz. Kapı düşerse yasak bir hatırlama işine döner.")
        return 1

    print(f"✅ Kozmetik yol güç taşımıyor: `IdentitySet` {len(uyeler)} üye "
          f"({len(MUAF)} gerekçeli muaf) · sözleşme {len(alanlar)} alan, "
          f"kapalı küme · sunucu yolu eşya/buff/USD SKU vermiyor · "
          f"ödeme anında ifşa VAR (türetilmiş sorgu, EN+TR)")
    return 0


sys.exit(main())
