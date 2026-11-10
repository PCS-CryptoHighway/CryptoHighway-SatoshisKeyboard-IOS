"""METİN KONTRASTI TÜRETİCİSİ — 638 ölçülmemiş yerin jetondan hesabı.

⚠ NÖBET DEĞİL, OKUYUCUDUR. Keşif deseni kasten taşınmaz.

🔴 NİYE TÜRETME, NİYE KARE DEĞİL (hüküm 21.237)
Kare ölçümü küçük puntoda (8-10pt) gerçek kontrastın ALT SINIRINI verir:
kenar yumuşatma glifin kenar piksellerini zeminle karıştırır, ölçüm olduğundan
KOYU çıkar. Rozet karede 2.53 ölçüldü, jetondan türetilince 3.42 çıktı —
ikisi de doğruydu, biri alt sınırdı. 638 yeri kare kare çekmek hem uzun hem
sistematik olarak yanıltıcı; jeton zinciri (renk → α → zemin) daha doğrudur.

🔴 ZEMİN BİR VARSAYIMDIR VE ÖYLE BASILIR
Kart zemini kanonda `Color.colorBlack.opacity(0.2)` — yani sayfa zemininin
üstüne %20 siyah. Sayfa zemini `deepNavy` (#0A1128). Bileşik ≈ #080E20.
AMA: vurgu renkli kartlar, gradyanlı başlıklar, görsel üstü metinler bundan
FARKLI zemine oturur. Bu araç her satırın yanında HANGİ ZEMİNİ varsaydığını
yazar. Varsayım yanlışsa sayı da yanlıştır — ve bu bir kusur değil bir
SINIRDIR, gizlenmez.

WCAG: normal metin ≥ 4.5 · iri metin (≥18pt ya da ≥14pt kalın) ≥ 3.0
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
if "--kok" in sys.argv:  # M1-E E1-7: başka bir ağacı ölç (önce/sonra karşılaştırması)
    KOK = Path(sys.argv[sys.argv.index("--kok") + 1]).resolve() / "CryptoHighway"
RENK_SWIFT = KOK / "Extensions&Enums" / "Color.swift"
TEMA_SWIFT = KOK / "Extensions&Enums" / "SKTema.swift"

# Asset kataloğundan ÖLÇÜLEN değerler (2026-09-15, Contents.json'lardan)
ASSET = {
    "colorTextDark": "FFFFFF", "colorTextMutedDark": "BEBEBE",
    "colorTextMutedDark2": "8E8E8E", "colorSurfaceDark": "2E2E2E",
    "colorSurfaceDark2": "1E1E1E", "colorSurfaceDark3": "404040",
    "colorSurfaceDark4": "505050", "colorBackgroundDark": "121212",
    "colorBorder": "2C2C2C", "colorError": "FF3B30",
    "colorPrimary1": "32D77E", "colorPrimary2": "F7A600",
    "colorBlack": "000000", "colorTabBar": "031822",
    "brand": "2DD4A8", "brandTunes400": "33FFEB",
    "brandTunes500": "00FFE6", "brandTunes950": "002420",
    "lfaFirstBlue": "00D3F2", "lfaSecondBlue": "53EAFD", "lfaThirdBlue": "00B8DB",
    # SwiftUI'nin kendi sabitleri
    "white": "FFFFFF", "black": "000000", "gray": "8E8E93",
    "secondary": "8E8E93", "primary": "FFFFFF",
}

# Kanon zemin: kart = siyah %20 → sayfa zemini (deepNavy)
SAYFA_ZEMIN = "0A1128"
KART_SIYAH_ORANI = 0.2

# ── M1-E E1-7 · TEMA KİPİ (`--tema simple|focus|pro`) ─────────────────────
# Rol jetonları (`rdlMetin`, `rdlSoluk`…) `static var`dır, `Color(hex:)`
# tablosunda yoktur → tema kipi olmadan 294 yer "çözülemeyen"e düşüyordu
# (ölçüldü). Tema kipi `SKTema.swift`teki paleti okur, rolleri o temanın
# değerine bağlar ve zemin/kartı o paletten kurar. Açık temada kart OPAK
# (#F4F4F5), koyuda bugünkü siyah α0,2 bileşiği.
ROL_PALET_ALANI = {
    "rdlMetin": "metin", "rdlMetinYumusak": "metin", "rdlSoluk": "soluk",
    "rdlSolukIkincil": "soluk", "brandMuted": "soluk", "brandCyan": "vurgu",
    "rdlVurgu": "vurgu", "rdlAmber": "amber", "brandAmber": "amber",
    "rdlAltinMetin": "amber",  # açık temada; koyu temada brandGold (aşağıda)
    "rdlKazancCH": "kazanc", "rdlZararCH": "zarar", "rdlAmberCH": "amber", "rdlSolukAcik": "soluk",  # T1
}


def tema_paleti(ad: str) -> dict[str, str] | None:
    """`SKTema.swift` › `case .<ad>: return SKPalet(...)` alanlarını oku."""
    if not TEMA_SWIFT.exists():
        return None
    t = TEMA_SWIFT.read_text(encoding="utf-8", errors="ignore")
    m = re.search(r"case \." + re.escape(ad) + r":\s*\n\s*return SKPalet\(([^)]*)\)", t)
    if not m:
        return None
    alanlar = dict(re.findall(r'(\w+):\s*"([0-9A-Fa-f]{6})"', m.group(1)))
    op = re.search(r"kartOpaklik:\s*([0-9.]+)", m.group(1))
    alanlar["kartOpaklik"] = op.group(1) if op else "1"
    return alanlar


def coz_hex(s: str) -> tuple[int, int, int] | None:
    s = s.lstrip("#").strip()
    if len(s) != 6:
        return None
    try:
        return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
    except ValueError:
        return None


def palet() -> dict[str, str]:
    """Color.swift'teki `Color(hex: "X")` tanımlarını oku."""
    p = dict(ASSET)
    if not RENK_SWIFT.exists():
        return p
    t = RENK_SWIFT.read_text(encoding="utf-8", errors="ignore")
    for m in re.finditer(r'static let (\w+)\s*(?::\s*Color)?\s*=\s*Color\(hex:\s*"#?([0-9A-Fa-f]{6})"', t):
        p[m.group(1)] = m.group(2).upper()
    return p


def uzerine(ust: tuple[int, int, int], a: float,
            alt: tuple[int, int, int]) -> tuple[int, int, int]:
    """Alfa bileşikleme: `ust` rengi α opaklıkla `alt` üstüne."""
    return tuple(round(a * u + (1 - a) * l) for u, l in zip(ust, alt))


def gorece_parlaklik(c: tuple[int, int, int]) -> float:
    def k(v: float) -> float:
        v /= 255.0
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (k(x) for x in c)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def kontrast(a: tuple[int, int, int], b: tuple[int, int, int]) -> float:
    la, lb = gorece_parlaklik(a), gorece_parlaklik(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


METIN_RENK_KABI = re.compile(
    r'\.(?:foregroundStyle|foregroundColor|tint)\s*\(\s*'
    r'(?:Color\s*\.\s*)?\.?(\w+)\s*\.opacity\(\s*(0?\.\d+)\s*\)'
)
YORUM = ("//", "///", "*")

# -----------------------------------------------------------------------------
# foregroundStyle METNE DE SEKLE DE UYGULANIR (2026-09-15 · hukum 21.252)
#
# Ilk kosum "en dusuk 20"nin YIRMISINI de `colorBlack a=0.2 -> kontrast 1.02`
# diye basti. Bakinca hepsi suydu:
#     RoundedRectangle(cornerRadius: 16)
#         .foregroundStyle(.colorBlack.opacity(0.2))
# Yani KART ZEMINI - kanonun kendi `kartZemini` degeri. Metin degil, sekil
# dolgusu. "Gorunmez metin" diye bastigim sey aslinda zeminin TA KENDISIYDI.
#
# => Alici siniflandirilmadan foregroundStyle okumak olcum degil GURULTUDUR.
#   ("var olmak anlamli olmak degildir")
# -----------------------------------------------------------------------------
SEKIL = re.compile(
    r'\b(?:RoundedRectangle|Rectangle|Circle|Capsule|Ellipse|Path|'
    r'UnevenRoundedRectangle|ContainerRelativeShape)\s*[\(\{]|'
    r'\.(?:background|overlay|fill|mask|strokeBorder)\s*\('
)
METIN_ALICI = re.compile(
    r'\b(?:Text|Label|TextField|SecureField|TextEditor)\s*\(|'
    r'\.font\s*\(|\bImage\s*\(\s*systemName'
)


# -----------------------------------------------------------------------------
# GOLGE METNI TASIYICI DEGILDIR (2026-09-15 · hukum 21.252)
#
# Ikinci kosumda "en dusuk 4"un ucu suydu:
#     ZStack {
#         Text(x).foregroundStyle(Color.black.opacity(0.5)).offset(y: 1)  <- GOLGE
#         Text(x).foregroundStyle(.colorTextDark.opacity(0.92))           <- GERCEK
#     }
# Yani VIP'in `engravedText` DNA'si: koyu kopya ARKADA, gercek metin ONDE.
# Koyu kopyanin kontrastini olcmek, GOLGENIN okunurlugunu sormaktir - o
# okunmak icin degil DERINLIK icin vardir. Tasiyici ondeki kopyadir.
#
# Isaret: ayni Text'te `.offset(` VAR ve renk KOYU (siyah ailesi).
# -----------------------------------------------------------------------------
GOLGE_ISARETI = re.compile(r'\.offset\s*\(')
KOYU_JETON = {"black", "colorBlack", "deepNavy", "inkOnAccent", "colorTabBar"}


# -----------------------------------------------------------------------------
# PUNTO ESIGI DEGISTIRIR (2026-09-15 · hukum 21.252)
#
# WCAG: normal metin >= 4.5 · IRI metin (>=18pt, ya da >=14pt kalin) >= 3.0.
# Yani ayni kontrast bir baslikta GECERLI, bir alt yazida IHLAL olabilir.
# Aracin ilk hali puntoyu hic okumuyordu ve tek esikle hukum veriyordu.
#
# Olcum bunun bosluk olmadigini gosterdi: `LockedRelicTile`da "UNFORGED"
# **6 punto** ve kontrasti 2.18. 6 punto zaten okunabilirlik tabaninin
# altinda; orada 3.0 esigi bile merhametli kalir.
#
# ⚠ SINIR: punto bulunamazsa NORMAL varsayilir (4.5). Bu KASITLIDIR —
#   bilinmeyeni "iri" sayip esigi dusurmek, olcumu kendi lehine yuvarlamaktir.
# -----------------------------------------------------------------------------
PUNTO = re.compile(r'\.font\s*\([^)]*?size:\s*(?:normalize\w*\()?\s*(\d+(?:\.\d+)?)')
PUNTO_INTER = re.compile(r'\.font\s*\(\s*\.inter\(\s*(?:normalize\w*\()?\s*(\d+(?:\.\d+)?)')
KALIN = re.compile(r'weight:\s*\.(bold|black|heavy|semibold)')


def punto_ve_kalinlik(satirlar, i0, geri=4, ileri=2):
    """Bu metnin puntosu ve kalinligi (bulunabilirse)."""
    for j in range(max(0, i0 - geri), min(len(satirlar), i0 + ileri + 1)):
        s = satirlar[j]
        if s.strip().startswith(YORUM):
            continue
        m = PUNTO.search(s) or PUNTO_INTER.search(s)
        if m:
            return float(m.group(1)), bool(KALIN.search(s))
    return None, False


def esik(punto, kalin):
    """WCAG esigi: iri metin 3.0, digerleri 4.5. Bilinmiyorsa 4.5."""
    if punto is None:
        return 4.5, "punto bilinmiyor"
    if punto >= 18 or (punto >= 14 and kalin):
        return 3.0, "iri"
    return 4.5, "normal"


def golge_mi(satirlar, i0, jeton, geri=1, ileri=1):
    """Bu koyu metin bir GOLGE kopyasi mi (oyma teknigi)?"""
    if jeton not in KOYU_JETON:
        return False
    for j in range(max(0, i0 - geri), min(len(satirlar), i0 + ileri + 1)):
        if GOLGE_ISARETI.search(satirlar[j]):
            return True
    return False


# -----------------------------------------------------------------------------
# IHLAL != KUSUR (2026-09-15 · hukum 21.254)
#
# Esigi gecemeyen her yer bir kusur DEGILDIR. Uc ayri sey ayni sayida toplaniyor
# ve ayrilmadan hicbiri duzeltilemez:
#
#   (a) TASIYICI     gercek metin, okunmasi gerekiyor -> KUSUR
#   (b) SONUK DURUM  kasten solgun kilitli/devre-disi -> WCAG devre disi
#                    denetimleri MUAF tutar; kararin KAYDI gerekir
#   (c) IKON         glif degil sembol -> WCAG'de metin DEGIL (esik 3.0,
#                    "metin disi kontrast")
#
# Ayrim olmadan "312 ihlal" demek, kasten solduruumus bir kilit rozetini
# okunmayan bir fiyat etiketiyle ayni haneye koymaktir.
# -----------------------------------------------------------------------------
IKON = re.compile(r'\bImage\s*\(\s*systemName')
# camelCase TUZAGI: `\b(?:forging)\b` -> `forgingCard` ile ESLESMEZ, cunku
# "g" ile "C" arasinda sozcuk siniri yoktur. Ilk halim bu yuzden yalniz 8 sonuk
# durum buldu; `GamesHubView.forgingCard` gibi APACIK olanlar kaciyordu.
# Cozum: bitis sinirini kaldir (on sinir kalsin), boylece camelCase yakalanir.
SONUK_ISARET = re.compile(
    r'(?:locked|isLocked|kilitli|disabled|isDisabled|unavailable|'
    r'comingSoon|yakinda|forging|coming|inactive|pasif|placeholder|'
    r'notOwned|unowned|sahipDegil|unforged|dovulmemis)', re.IGNORECASE
)


def ihlal_sinifi(satirlar, i0, geri=8, ileri=2):
    """Bu ihlal TASIYICI mi, SONUK DURUM mu, IKON mu?"""
    # (c) ikon: alici dogrudan bir sembol mu
    for j in range(max(0, i0 - 2), min(len(satirlar), i0 + 1)):
        if IKON.search(satirlar[j]):
            return "ikon"
    # (b) sonuk durum: yakin cevrede kilit/devre-disi isareti
    for j in range(max(0, i0 - geri), min(len(satirlar), i0 + ileri + 1)):
        s = satirlar[j]
        if s.strip().startswith(YORUM):
            continue
        if SONUK_ISARET.search(s):
            return "sonuk"
    return "tasiyici"


def alici(satirlar, i0, geri=6):
    """`.foregroundStyle` satirinin ALICISI metin mi sekil mi?

    Geriye dogru bakar; ilk buldugu isaret kazanir. Hicbiri yoksa BILINMIYOR
    doner - 'metin degil' diye SAYILMAZ, ayri hanede durur.
    """
    s = satirlar[i0]
    if SEKIL.search(s):
        return "sekil"
    if METIN_ALICI.search(s):
        return "metin"
    for j in range(i0 - 1, max(-1, i0 - 1 - geri), -1):
        s = satirlar[j]
        if s.strip().startswith(YORUM):
            continue
        if SEKIL.search(s):
            return "sekil"
        if METIN_ALICI.search(s):
            return "metin"
    return "bilinmiyor"


def main() -> int:
    P = palet()
    if len(P) < 30:
        print(f"🔴 VAKUM: palet yalnız {len(P)} jeton — Color.swift okunamadı.")
        return 1

    tema = sys.argv[sys.argv.index("--tema") + 1] if "--tema" in sys.argv else None
    if tema:
        pal = tema_paleti(tema)
        if not pal:
            print(f"🔴 VAKUM: `{tema}` paleti SKTema.swift'te okunamadı.")
            return 1
        zemin_sayfa = coz_hex(pal["zemin"])
        kart_op = float(pal["kartOpaklik"])
        zemin_kart = uzerine(coz_hex(pal["kart"]), kart_op, zemin_sayfa)
        acik = gorece_parlaklik(zemin_sayfa) > 0.5
        for rol, alan in ROL_PALET_ALANI.items():
            P[rol] = pal[alan].upper()
        if not acik:
            P["rdlAltinMetin"] = P.get("brandGold", "FFD700")
        zemin_adi = f"tema `{tema}` (SKTema.swift paleti)"
    else:
        zemin_sayfa = coz_hex(SAYFA_ZEMIN)
        zemin_kart = uzerine((0, 0, 0), KART_SIYAH_ORANI, zemin_sayfa)
        zemin_adi = "deepNavy (tema kipi yok: `--tema simple|focus|pro`)"
    print("ⓘ METİN KONTRASTI — jetondan türetme (kare DEĞİL)\n")
    print(f"   palet         : {len(P)} jeton (Color.swift + asset kataloğu)")
    print(f"   sayfa zemini  : #%02X%02X%02X  {zemin_adi}" % zemin_sayfa)
    print(f"   KART zemini   : #%02X%02X%02X" % zemin_kart)
    print("   ⚠ ZEMİN BİR VARSAYIMDIR — vurgu kartları/gradyanlar farklıdır.\n")

    dosyalar = sorted(KOK.rglob("*.swift"))
    if len(dosyalar) < 100:
        print(f"🔴 VAKUM: {len(dosyalar)} dosya — ağaç yanlış.")
        return 1

    olculen, cozulemeyen = [], Counter()
    sekil_sayisi = 0
    golge_sayisi = 0
    bilinmeyen_alici = []
    for p in dosyalar:
        yol = str(p.relative_to(KOK.parent))
        satirlar = p.read_text(encoding="utf-8", errors="ignore").split("\n")
        for i0, s in enumerate(satirlar):
            i = i0 + 1
            if s.strip().startswith(YORUM) or ".opacity(" not in s:
                continue
            for m in METIN_RENK_KABI.finditer(s):
                jeton, a = m.group(1), float(m.group(2))
                if a >= 0.58:
                    continue
                tip = alici(satirlar, i0)
                if tip == "sekil":
                    sekil_sayisi += 1
                    continue
                if golge_mi(satirlar, i0, jeton):
                    golge_sayisi += 1
                    continue
                if tip == "bilinmiyor":
                    bilinmeyen_alici.append((yol, i, jeton, a))
                    continue
                hx = P.get(jeton)
                if not hx:
                    cozulemeyen[jeton] += 1
                    continue
                renk = coz_hex(hx)
                if not renk:
                    cozulemeyen[jeton] += 1
                    continue
                bilesik = uzerine(renk, a, zemin_kart)
                pt, kl = punto_ve_kalinlik(satirlar, i0)
                es, sinif = esik(pt, kl)
                olculen.append((kontrast(bilesik, zemin_kart), jeton, a, yol, i,
                                pt, es, sinif, ihlal_sinifi(satirlar, i0)))

    if not olculen:
        print("🔴 VAKUM: hiç yer ölçülemedi — desen bozuk.")
        return 1

    print(f"   ÖLÇÜLEN (METİN)  : {len(olculen)} yer")
    print(f"   ŞEKİL diye elenen: {sekil_sayisi} yer  (RoundedRectangle vb. — zemin/dolgu)")
    print(f"   GÖLGE diye elenen: {golge_sayisi} yer  (oyma tekniği — taşıyıcı öndeki kopya)")
    print(f"   alıcısı BİLİNMEYEN: {len(bilinmeyen_alici)} yer  ('metin değil' SAYILMADI)")
    print(f"   çözülemeyen  : {sum(cozulemeyen.values())} yer "
          f"({len(cozulemeyen)} farklı jeton — palet dışı ya da değişken)")

    # 🔴 HÜKÜM KENDİ EŞİĞİNE GÖRE: her yer KENDİ puntosunun eşiğiyle yargılanır.
    ihlal = [x for x in olculen if x[0] < x[6]]
    kucuk_ihlal = [x for x in ihlal if x[5] is not None and x[5] < 11]
    print(f"\n   KENDİ EŞİĞİNİ GEÇEMEYEN            : {len(ihlal):>4} / {len(olculen)}")
    print(f"   bunlardan punto < 11               : {len(kucuk_ihlal):>4}  ← EN AĞIRI")
    puntosuz = [x for x in olculen if x[5] is None]
    print(f"   puntosu OKUNAMAYAN                 : {len(puntosuz):>4}  "
          f"(normal varsayıldı — kendi lehine yuvarlamamak için)")

    # ÜÇLÜ AYRIM — ihlal ≠ kusur
    tasiyici = [x for x in ihlal if x[8] == "tasiyici"]
    sonuk = [x for x in ihlal if x[8] == "sonuk"]
    ikon = [x for x in ihlal if x[8] == "ikon"]
    print(f"\n   ── İHLALİN ÜÇ SINIFI (toplam {len(ihlal)})")
    print(f"      🔴 TAŞIYICI   {len(tasiyici):>4}  gerçek metin, okunmalı → KUSUR")
    print(f"      ⚪ SÖNÜK DURUM {len(sonuk):>3}  kasten solgun kilitli/devre dışı")
    print(f"                          (WCAG devre dışı denetimi MUAF tutar)")
    print(f"      ◆ İKON        {len(ikon):>4}  glif değil sembol (WCAG'de metin DEĞİL)")
    tk = [x for x in tasiyici if x[5] is not None and x[5] < 11]
    print(f"\n      taşıyıcılardan punto < 11 : {len(tk)}  ← EN AĞIRI")

    # DESEN: 250 ihlal 250 KARAR mi, yoksa birkac PALET karari mi?
    # ("hatirlamak mekanizma degildir" — kapsami elle yazmak yerine SAY)
    a_dag = Counter(round(x[2], 2) for x in tasiyici)
    j_dag = Counter(x[1] for x in tasiyici)
    print("\n   ── TAŞIYICI İHLAL α'YA GÖRE (desen var mı?)")
    toplam = 0
    for a, n in a_dag.most_common(6):
        toplam += n
        print(f"      α={a:<6} {n:>4} yer   (birikimli %{100*toplam//len(tasiyici)})")
    print(f"      → ilk 6 α değeri ihlalin %{100*toplam//len(tasiyici)}'ini açıklıyor")
    print("\n   ── TAŞIYICI İHLAL JETONA GÖRE")
    for j, n in j_dag.most_common(6):
        print(f"      .{j:<22} {n:>4} yer")

    print("\n   ── EN DÜŞÜK 20 TAŞIYICI (kontrast · eşik · punto · jeton · α · yer)")
    for k, j, a, f, i, pt, es, sn, kls in sorted(tasiyici)[:20]:
        ptm = f"{pt:g}pt" if pt is not None else "  ?  "
        print(f"      {k:>5.2f}  eşik {es:<4} {ptm:<6} {j:<20} α={a:<5} {f}:{i}")

    yogun = Counter(x[3] for x in tasiyici)
    if yogun:
        print(f"\n   ── TAŞIYICI İHLALİN EN YOĞUN 10 DOSYASI ({len(yogun)} dosya)")
        for d, n in yogun.most_common(10):
            print(f"      {n:>3}  {d}")

    if cozulemeyen:
        print(f"\n   ⚠ ÇÖZÜLEMEYEN jetonlar (ilk 10) — 'sorun yok' DEĞİL, 'bakılamadı':")
        for j, n in cozulemeyen.most_common(10):
            print(f"      {n:>3}  .{j}")

    print("\n⚠ SINIR: zemin VARSAYILDI. Vurgu renkli kart, gradyan başlık ya da")
    print("  görsel üstü metin bu zemine oturmaz; oralarda sayı YANLIŞTIR.")
    print("  Düşük kontrast her zaman kusur da değildir — dekoratif metin,")
    print("  kasten sönük ikincil bilgi olabilir. Bu bir ADRES LİSTESİDİR.")
    return 0


_kod = main()
sys.exit(_kod)
