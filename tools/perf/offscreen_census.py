#!/usr/bin/env python3
"""
OFFSCREEN PASS SAYIMI — "174 shadow" HAM SAYISINI SINIFLANDIRIR.

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Teknik kural şudur: **ağır efekt (shadow/blur) yalnız KÜÇÜK öğeye.** GPU her
`.shadow(` / `.blur(` için kaynağı ayrı bir dokuya çizer (offscreen pass);
maliyet efektin varlığıyla değil, ALTINDAKİ ALANLA büyür. Bir ikonun gölgesi
bedavaya yakındır, tam ekran bir `ScrollView`in gölgesi 120Hz bütçesini
(8,33 ms) tek başına yiyebilir.

Bu dosya doğmadan önce elde yalnız HAM SAYI vardı: `.shadow(` 174 · `.blur(` 31.
Bu sayı kuralın İHLAL EDİLİP EDİLMEDİĞİ hakkında HİÇBİR ŞEY söylemez — 174'ün
tamamı ikon gölgesi de olabilir, yarısı tam ekran konteyner da. Yani rapor
"174 offscreen pass" diyordu ve bu cümle hem "sorun yok" hem "felaket" ile
uyumluydu ([[feedback-ham-sayi-yaniltir]]: kalem "N tane" diyorsa N'i ÖNCE
sınıflandır — bir oturumda 5 kez yanılttı: 264 hex→8 · 149 buton→1 · 107
haptik→0).

═══ NEDEN grep DEĞİL, NEDEN "PENCERE" DEĞİL ═════════════════════════════════
Bu kalemin ilk ölçümü 12-satır-geriye pencere sezgisiyle yapıldı ve 205
isabetin 110'unu ÇÖZEMEDİ (KARISIK 49 · BELIRSIZ 61) — çünkü SwiftUI'da
`.shadow(` ile ait olduğu view arasında kaç satır olacağını hiçbir sabit
söylemez:

    VStack(alignment: .leading, spacing: 12) {
        ...  ← burada 40 satır olabilir
    }
    .padding(16)
    .background(...)
    .shadow(radius: 8)        ← kök 40+ satır YUKARIDA

Pencere sezgisi burada ya `background`ı ya da içerideki bir `Text`i "kök"
sanar. Bu yüzden nöbet ZİNCİRİ GERİ YÜRÜR: `.shadow(`ın noktasından başlar,
parantez/süslü parantez EŞLEŞTİREREK modifier zincirini söker ve zincirin
KÖK İFADESİNE varır. Mesafe kaç satır olursa olsun doğru köke varır.

Metin önce MASKELENİR (yorumlar + string gövdeleri boşluğa çevrilir), yoksa
bir yorum satırındaki `}` ya da bir metin içindeki `)` eşleştirmeyi bozardı.

═══ KOVALAR ═════════════════════════════════════════════════════════════════
  KUCUK    — kök küçük bir yaprak (Text/Image/Label/Circle/Capsule/Divider…)
             ya da zincir ÖLÇÜLÜ küçük bir çerçeve veriyor
             (`.frame(width: 44, height: 44)` bir SEZGİ değil, bir ÖLÇÜDÜR).
  BUYUK    — kök bir konteyner (VStack/HStack/ZStack/ScrollView/List/
             GeometryReader…) ya da zincir `.frame(maxWidth: .infinity)`
             ile yüzeyi geriyor. Kural İHLALİ burada aranır.
  BELIRSIZ — kök bir özel görünüm / değişken / `Button` gibi içeriği
             çağıranın belirlediği bir sarmalayıcı. Otomatik ÇÖZÜLEMEZ;
             `offscreen_baseline.txt` [KARAR] tablosunda ELLE karara bağlanır.

⚠ ZİNCİR YALNIZ GERİYE OKUNUR — bilerek. `.shadow()`tan SONRA gelen
`.frame(maxWidth: .infinity)` gölgeyi büyütmez: gölge kendisinden ÖNCEKİ
zincirin ürettiği görüntüden hesaplanır. Semantik doğru olan geriye okumaktır.

═══ VAKUM KAPISI ════════════════════════════════════════════════════════════
`BELIRSIZ > 0` iken bu betik "N tane offscreen pass sorunu var" biçiminde
KESİN bir hüküm cümlesi BASAMAZ. "Ölçemedim" ile "sorun yok" aynı şekle sahip
olamaz ([[feedback-vakum-basari]]). Hüküm cümlesi tek bir boğazdan geçer
(`kesin_hukum_bas`) ve o boğaz BELIRSIZ>0 iken çağrılırsa betik 1 ile ölür —
gelecekteki bir düzenleme bu cümleyi ölçülmemiş veriyle bastıramasın diye.

═══ MANDAL ══════════════════════════════════════════════════════════════════
BUYUK kova TABANDAN ARTAMAZ. Altına düşerse taban kendiliğinden iner
(kazanılan zemin aynı turda kilitlenir; sabit eşik olsaydı geri çürümeye
izin verirdi).

⚠ BİLİNEN SINIR, açıkça yazılıyor: BELIRSIZ kova MANDALLI DEĞİLDİR. Kökü
tanınmayan bir view'a eklenen yeni bir `.shadow(` bu nöbeti kırmızıya
döndürmez — yalnız BELIRSIZ sayısını artırır ve o sayı her koşuda ✅ satırında
BASILIR. Sayı arttıysa [KARAR] tablosuna yeni satır gerekiyor demektir.

Kullanım:  python3 tools/perf/offscreen_census.py
           python3 tools/perf/offscreen_census.py --dok      (kova dökümü)
           python3 tools/perf/offscreen_census.py --kok DIZIN (mutasyon aynası)
Çıkış   :  mandal kırılırsa 1.
"""

import re
import sys
from bisect import bisect_right
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TABAN_DOSYA = Path(__file__).resolve().parent / "offscreen_baseline.txt"
AYRAC = " · "

EFEKTLER = (".shadow(", ".blur(")

# Depo ölçeği. Dosya listesi bunun altına düşerse tarama boşluğa bakıyordur:
# `all([])` True'dur ve boş liste üzerinde "ihlal yok" demek YALANDIR.
ASGARI_SWIFT = 300

# ── KÖK SÖZLÜKLERİ ───────────────────────────────────────────────────────────
# Yaprak görünümler: kendi içeriği kadar yer kaplar, gölgesi ucuzdur.
KUCUK_KOKLER = {
    "Text", "Image", "Label", "Circle", "Capsule", "Divider", "Ellipse",
    "ProgressView", "SecureField", "TextField", "Toggle", "Slider", "Spacer",
}
# Konteynerler: çocuklarının birleşik alanı kadar yer kaplar. Kural burada
# ihlal edilir.
BUYUK_KOKLER = {
    "VStack", "HStack", "ZStack", "LazyVStack", "LazyHStack", "LazyVGrid",
    "LazyHGrid", "Grid", "ScrollView", "List", "Form", "Section",
    "GeometryReader", "NavigationStack", "NavigationView", "NavigationSplitView",
    "TabView", "VStackLayout", "HStackLayout", "ViewThatFits",
}

# Şekiller/degradeler: KENDİ BAŞLARINA boyut TAŞIMAZLAR — teklif edilen alanı
# doldururlar. Bir `RoundedRectangle`ı "küçük" ya da "büyük" saymak sezgidir;
# süslediği view'ı ölçmek ise ÖLÇÜMDÜR.
SEKIL_KOKLER = {
    "RoundedRectangle", "UnevenRoundedRectangle", "Rectangle", "Circle",
    "Capsule", "Ellipse", "Path", "LinearGradient", "RadialGradient",
    "AngularGradient", "EllipticalGradient", "Color", "ContainerRelativeShape",
}

IDENT = re.compile(r"[A-Za-z0-9_]")
KAPANIS = {")": "(", "}": "{", "]": "["}

# Nesting'i ölçülü küçük yapan çerçeve: İKİ boyut da sayısal ve küçük.
# `normalize(96)` bir BELİRSİZLİK değildir: `Utils/Normalize.swift` onu
# `size * scales().s` diye tanımlar — sayısal sabitin ekran oranıyla ölçeklenmiş
# hâli. Sarmalayıcıyı okumamak, DURAN bir ölçüyü "ölçemedim" saymak olurdu.
CERCEVE_SAYI = re.compile(
    r"\b(width|height)\s*:\s*"
    r"(?:normalize(?:Width|Height)?\(\s*)?"
    r"([0-9]+(?:\.[0-9]+)?)\s*\)?(?=\s*[,)]|\s*$)"
)
OLCULU_KUCUK_ESIK = 140.0  # pt — bir ikon/rozet/avatar bandı

# Yüzeyi geren çerçeve.
SONSUZ = re.compile(r"\b(maxWidth|maxHeight)\s*:\s*\.infinity")

BILDIRIM = re.compile(
    r"^\s*(?:@\w+(?:\([^)]*\))?\s+)*"
    r"(?:public\s+|private\s+|internal\s+|fileprivate\s+|open\s+|static\s+|"
    r"final\s+|lazy\s+|weak\s+|override\s+)*"
    r"(?:var|func|struct|class|enum|extension|init)\s+([A-Za-z_]\w*)"
)


# ═══ 1) MASKELEME ════════════════════════════════════════════════════════════
def maskele(kaynak: str) -> str:
    """Yorumları ve string GÖVDELERİNİ boşluğa çevirir, konumları korur.

    Neden şart: eşleştirici `}` ve `)` sayar. Bir yorumdaki `}` ya da bir
    metindeki `)` maskelenmezse zincir yürüyüşü YANLIŞ köke varır ve bunu
    kimse fark etmez — yanlış sınıflandırma sessizdir.
    """
    n = len(kaynak)
    cikti = list(kaynak)
    i = 0
    while i < n:
        c = kaynak[i]
        # satır yorumu
        if c == "/" and i + 1 < n and kaynak[i + 1] == "/":
            while i < n and kaynak[i] != "\n":
                cikti[i] = " "
                i += 1
            continue
        # blok yorumu (iç içe olabilir — Swift buna izin verir)
        if c == "/" and i + 1 < n and kaynak[i + 1] == "*":
            derinlik = 0
            while i < n:
                if kaynak[i] == "/" and i + 1 < n and kaynak[i + 1] == "*":
                    derinlik += 1
                    cikti[i] = cikti[i + 1] = " "
                    i += 2
                    continue
                if kaynak[i] == "*" and i + 1 < n and kaynak[i + 1] == "/":
                    derinlik -= 1
                    cikti[i] = cikti[i + 1] = " "
                    i += 2
                    if derinlik == 0:
                        break
                    continue
                if kaynak[i] != "\n":
                    cikti[i] = " "
                i += 1
            continue
        # çok satırlı string
        if kaynak.startswith('"""', i):
            cikti[i] = cikti[i + 1] = cikti[i + 2] = " "
            i += 3
            while i < n and not kaynak.startswith('"""', i):
                if kaynak[i] != "\n":
                    cikti[i] = " "
                i += 1
            for k in range(i, min(i + 3, n)):
                cikti[k] = " "
            i += 3
            continue
        # tek satırlık string (ham string `#"..."#` dahil)
        if c == '"' or (c == "#" and kaynak.startswith('#"', i)):
            basla = i
            if c == "#":
                i += 1
            i += 1  # açan tırnak
            while i < n and kaynak[i] != '"' and kaynak[i] != "\n":
                if kaynak[i] == "\\" and i + 1 < n:
                    i += 2
                    continue
                i += 1
            if i < n and kaynak[i] == '"':
                i += 1
                if i < n and kaynak[i] == "#":
                    i += 1
            for k in range(basla, min(i, n)):
                if cikti[k] != "\n":
                    cikti[k] = " "
            continue
        i += 1
    return "".join(cikti)


# ═══ 2) ZİNCİR YÜRÜYÜŞÜ ══════════════════════════════════════════════════════
def geri_eslestir(s: str, i: int):
    """s[i] bir kapanış işareti; eşleşen açılışın indeksini döndürür."""
    hedef = KAPANIS[s[i]]
    yigin = 0
    j = i
    while j >= 0:
        c = s[j]
        if c in KAPANIS:
            yigin += 1
        elif c in ("(", "{", "["):
            yigin -= 1
            if yigin == 0:
                return j if c == hedef else None
        j -= 1
    return None


def ileri_eslestir(s: str, i: int):
    """s[i] bir açılış işareti; eşleşen kapanışın indeksini döndürür."""
    hedef = {"(": ")", "{": "}", "[": "]"}[s[i]]
    yigin = 0
    j = i
    n = len(s)
    while j < n:
        c = s[j]
        if c in ("(", "{", "["):
            yigin += 1
        elif c in KAPANIS:
            yigin -= 1
            if yigin == 0:
                return j if c == hedef else None
        j += 1
    return None


def ileri_zincir(s: str, i: int):
    """i'den İLERİ doğru `.ad(arg)` modifier'larını toplar.

    Neden gerek: bir `.background(Shape…)` şeklinin boyutunu, süslediği
    view'ın çerçevesi belirler — ve o çerçeve genellikle `.background(…)`
    çağrısından SONRA gelir (`.background(...).frame(maxWidth: 260)`).
    Yalnız geriye bakmak bu ölçüyü kaçırırdı.
    """
    zincir = []
    n = len(s)
    j = i
    while j < n:
        while j < n and s[j] in " \t\n\r":
            j += 1
        if j >= n or s[j] != "." or (j + 1 < n and s[j + 1] == "."):
            break
        j += 1
        bas = j
        while j < n and IDENT.match(s[j]):
            j += 1
        if j == bas:
            break
        ad = s[bas:j]
        arg = ""
        k = j
        while k < n and s[k] in " \t\n\r":
            k += 1
        if k < n and s[k] == "(":
            kapanis = ileri_eslestir(s, k)
            if kapanis is None:
                break
            arg = s[k + 1 : kapanis]
            j = kapanis + 1
        zincir.append((ad, arg))
    return zincir


def kapsayici_modifier(s: str, konum: int):
    """Bu isabet bir `.background(`/`.overlay(`/`.mask(` ARGÜMANI içinde mi?

    Öyleyse süslenen DIŞ view'ın `.` konumunu ve çağrının kapanışını döndürür.
    Şeklin boyutu kendi tanımından değil, SÜSLEDİĞİ VIEW'DAN gelir: bir
    `RoundedRectangle` kendi başına "küçük" ya da "büyük" değildir — kartın
    arka planıysa KART kadardır. Bu yüzden zincir DIŞARI doğru bir kez daha
    yürütülür; "RoundedRectangle gördüm, bilemedim" demek ölçülebilir olanı
    ölçmemektir.
    """
    j = konum
    derinlik = 0
    while j >= 0:
        c = s[j]
        if c in KAPANIS:
            derinlik += 1
        elif c in ("(", "{", "["):
            if derinlik == 0:
                if c == "[":
                    return None
                k = j - 1
                while k >= 0 and s[k] in " \t\n\r":
                    k -= 1
                # `.overlay(alignment: .top) { … }` — süslü parantez biçiminde
                # ad, ARADAKİ argüman parantezinin ÖNÜNDEDİR. Yalnız `(`
                # biçimini tanımak, deponun `.background { … }` yazan
                # çağrılarını sessizce "çözülemedi" kovasına atardı.
                if c == "{" and k >= 0 and s[k] == ")":
                    ac = geri_eslestir(s, k)
                    if ac is None:
                        return None
                    k = ac - 1
                    while k >= 0 and s[k] in " \t\n\r":
                        k -= 1
                son = k
                while k >= 0 and IDENT.match(s[k]):
                    k -= 1
                ad = s[k + 1 : son + 1]
                while k >= 0 and s[k] in " \t\n\r":
                    k -= 1
                if ad in ("background", "overlay", "mask") and k >= 0 and s[k] == ".":
                    return k, ileri_eslestir(s, j)
                return None
            derinlik -= 1
        j -= 1
    return None


def kok_bul(s: str, nokta: int):
    """`.shadow(`ın noktasından geriye yürür.

    Döner: (kok_sembolu, [(modifier_adi, argüman_metni), ...])
    Zincir, shadow'a EN YAKINDAN köke doğru sıralıdır.
    """
    zincir = []
    bekleyen_arg = None
    j = nokta - 1
    adim = 0
    while j >= 0 and adim < 6000:
        adim += 1
        while j >= 0 and s[j] in " \t\n\r":
            j -= 1
        if j < 0:
            return None, zincir
        c = s[j]
        if c in KAPANIS:
            k = geri_eslestir(s, j)
            if k is None:
                return None, zincir
            bekleyen_arg = s[k + 1 : j] if c == ")" else None
            j = k - 1
            continue
        if IDENT.match(c):
            son = j
            while j >= 0 and IDENT.match(s[j]):
                j -= 1
            ad = s[j + 1 : son + 1]
            k = j
            while k >= 0 and s[k] in " \t\n\r":
                k -= 1
            # Önünde `.` varsa bu bir MODIFIER'dır, zincir devam eder.
            # `..` (aralık operatörü) modifier değildir.
            if k >= 0 and s[k] == "." and not (k > 0 and s[k - 1] == "."):
                zincir.append((ad, bekleyen_arg or ""))
                bekleyen_arg = None
                j = k - 1
                continue
            return ad, zincir
        return None, zincir
    return None, zincir


# ═══ 3) SINIFLANDIRMA ════════════════════════════════════════════════════════
def olculu_kucuk(arg: str) -> bool:
    """`.frame(width: 44, height: 44)` bir SEZGİ değil ÖLÇÜDÜR.

    İKİ boyut da sayısal ve eşiğin altındaysa view'ın kapladığı alan
    kökünden bağımsız olarak küçüktür. Tek boyut yeterli DEĞİL: yalnız
    `height` verilmiş bir satır enine sonsuz gerilebilir.
    """
    bulunan = {ad: float(v) for ad, v in CERCEVE_SAYI.findall(arg)}
    return (
        len(bulunan) == 2
        and bulunan["width"] <= OLCULU_KUCUK_ESIK
        and bulunan["height"] <= OLCULU_KUCUK_ESIK
    )


def sinifla(kok, zincir):
    """(kova, gerekçe) döndürür. BUYUK sinyali KUCUK kökü EZER.

    Neden ezer: `Text(...).frame(maxWidth: .infinity).shadow(...)` küçük bir
    yaprak DEĞİLDİR — gölge gerilmiş yüzeyin tamamı için hesaplanır.
    """
    for ad, arg in zincir:
        if ad == "frame" and SONSUZ.search(arg):
            return "BUYUK", f"zincirde .frame({SONSUZ.search(arg).group(0)})"
    if kok in BUYUK_KOKLER:
        return "BUYUK", f"kök konteyner: {kok}"
    for ad, arg in zincir:
        if ad == "frame" and olculu_kucuk(arg):
            return "KUCUK", f"zincirde ölçülü küçük çerçeve: .frame({arg.strip()})"
    if kok in KUCUK_KOKLER:
        return "KUCUK", f"kök yaprak: {kok}"
    return "BELIRSIZ", f"kök çözülemedi: {kok or '<ifade>'}"


# ═══ 4) TARAMA ═══════════════════════════════════════════════════════════════
def bildirimler(kaynak: str):
    satir_baslari, sembol = [], []
    ofset = 0
    for satir in kaynak.splitlines(keepends=True):
        m = BILDIRIM.match(satir)
        if m:
            satir_baslari.append(ofset)
            sembol.append(m.group(1))
        ofset += len(satir)
    return satir_baslari, sembol


DOLGU_PROTOKOLU = ("Shape", "InsettableShape", "UIViewRepresentable")
STRUCT_BILDIRIMI = re.compile(
    r"^\s*(?:public\s+|private\s+|internal\s+|fileprivate\s+|final\s+)*"
    r"struct\s+(\w+)\s*:\s*([^{]+)\{",
    re.M,
)


def dolgu_kokleri(dosyalar):
    """Teklif edilen alanı DOLDURAN yerel tipleri DİSKTEN keşfeder.

    `Shape` ve `UIViewRepresentable` conformance'ı bir SEZGİ değil, dilin
    verdiği bir GARANTİDİR: bu tipler kendi içsel boyutlarını dayatmaz,
    kendilerine teklif edilen alanı kaplar. Yani `Bolt()` ya da
    `TransparentBlurView()` tam olarak `RoundedRectangle` gibi davranır ve
    aynı ölçüm kuralına tabidir.

    Liste ELLE yazılmaz — elle yazılan liste depodaki gerçekten ayrışır
    ve ikinci bir doğruluk kaynağı doğar. Yeni bir `Shape` eklendiği anda
    kendiliğinden buraya girer.
    """
    bulunan = set()
    for p in dosyalar:
        try:
            ham = p.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        for ad, miras in STRUCT_BILDIRIMI.findall(ham):
            parcalar = [x.strip() for x in miras.split(",")]
            if any(x in DOLGU_PROTOKOLU for x in parcalar):
                bulunan.add(ad)
    return bulunan


def tara(swift_kok: Path):
    dosyalar = sorted(p for p in swift_kok.rglob("*.swift"))
    sekiller = SEKIL_KOKLER | dolgu_kokleri(dosyalar)
    isabetler = []
    for p in dosyalar:
        try:
            ham = p.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        s = maskele(ham)
        baslar, semboller = bildirimler(ham)
        for efekt in EFEKTLER:
            yer = s.find(efekt)
            while yer != -1:
                kok, zincir = kok_bul(s, yer)
                kova, gerekce = sinifla(kok, zincir)
                # ── ŞEKİL DIŞARI ÇÖZÜLÜR (bkz. kapsayici_modifier): bir
                # arka plan/örtü şekli, süslediği view kadar yer kaplar.
                if kok in sekiller:
                    dis = kapsayici_modifier(s, yer)
                    if dis:
                        d_nokta, d_kapanis = dis
                        d_kok, d_geri = kok_bul(s, d_nokta)
                        d_ileri = ileri_zincir(s, d_kapanis + 1) if d_kapanis else []
                        if d_kok:
                            d_kova, d_gerekce = sinifla(d_kok, d_geri + d_ileri)
                            if d_kova != "BELIRSIZ":
                                kova, gerekce = d_kova, f"{kok} süslüyor → {d_gerekce}"
                                kok = d_kok
                idx = bisect_right(baslar, yer) - 1
                isabetler.append(
                    {
                        "dosya": str(p.relative_to(swift_kok.parent)),
                        "bildirim": semboller[idx] if idx >= 0 else "<üst>",
                        "efekt": efekt.strip(".("),
                        "kok": kok or "<ifade>",
                        "kova": kova,
                        "gerekce": gerekce,
                        "satir": ham.count("\n", 0, yer) + 1,
                    }
                )
                yer = s.find(efekt, yer + 1)
    return dosyalar, isabetler


def capa(h, sira):
    """SEMBOLLE çapa — satır numarası sessizce kayar ([[satir-referansi-curur]]).

    dosya · bildirim · kök · #n  →  `n`, aynı üçlüyü paylaşan isabetler
    arasındaki sıradır (aynı `body` içinde iki ikon gölgesi olabilir).
    """
    return AYRAC.join([h["dosya"], h["bildirim"], h["kok"], f"#{sira}"])


def capala(isabetler):
    sayac = {}
    for h in isabetler:
        anahtar = (h["dosya"], h["bildirim"], h["kok"])
        sayac[anahtar] = sayac.get(anahtar, 0) + 1
        h["capa"] = capa(h, sayac[anahtar])
    return isabetler


# ═══ 5) TABAN ════════════════════════════════════════════════════════════════
def taban_oku(yol: Path):
    cfg = {"BUYUK": None, "KUCUK": None, "BELIRSIZ": None, "kararlar": []}
    if not yol.exists():
        return cfg
    # ── VAKUM: İKİNCİ bir [KOVA] bölümü dosyanın ÇOĞALDIĞI anlamına gelir.
    # Bölüm tekrarında bu okuyucu sessizce SONUNCUYU alırdı; yani bozuk bir
    # taban dosyası doğru bir taban dosyasıyla AYNI ŞEKLE sahip olurdu.
    # (Tam olarak bu yaşandı — bkz. mevcut_kararlar.)
    kova_sayisi = len(re.findall(r"^\[KOVA\][ \t]*$", yol.read_text(encoding="utf-8"), re.M))
    if kova_sayisi != 1:
        print(f"🔴 VAKUM: {yol.name} içinde {kova_sayisi} adet [KOVA] bölümü var "
              f"(tam olarak 1 olmalı) — taban çoğalmış ya da silinmiş.")
        sys.exit(1)
    bolum = None
    for satir in yol.read_text(encoding="utf-8").splitlines():
        d = satir.strip()
        if not d or d.startswith("#"):
            continue
        if d.startswith("[") and d.endswith("]"):
            bolum = d[1:-1]
            continue
        if bolum == "KOVA" and "=" in d:
            ad, _, deger = d.partition("=")
            if ad.strip() in cfg:
                cfg[ad.strip()] = int(deger.strip())
        elif bolum == "KARAR":
            parca = [x.strip() for x in d.split(AYRAC.strip())]
            parca = [x for x in (p.strip() for p in parca) if x != ""]
            if len(parca) >= 6:
                cfg["kararlar"].append(parca)
    return cfg


def taban_yaz(yol: Path, kovalar, kararlar_ham: str):
    yol.write_text(BASLIK.format(**kovalar) + kararlar_ham, encoding="utf-8")


BASLIK = """\
# OFFSCREEN PASS TABANI — MANDAL + ELLE KARAR TABLOSU
# Okuyucu: tools/perf/offscreen_census.py   (2026-08-22, PK-teknik-20)
#
# ═══ NE YAPAR ════════════════════════════════════════════════════════════════
# [KOVA] MANDALDIR: `BUYUK` sayısı buranın ÜSTÜNE çıkarsa nöbet kırmızı yanar
# (büyük bir yüzeye yeni bir shadow/blur eklenmiş demektir); ALTINA düşerse
# nöbet bu dosyayı KENDİ günceller. Elle YUKARI çekilmez — mandalın anlamı bu.
#
# `KUCUK` ve `BELIRSIZ` MANDAL DEĞİL, KAYITTIR: her koşuda yeniden yazılır.
# BELIRSIZ sıfıra inmeden nöbet KESİN hüküm cümlesi basmaz.
#
# [KARAR] ELLE SINIFLANDIRMADIR. Otomatik çözülemeyen (kökü özel bir görünüm
# ya da değişken olan) her isabet buraya yazılarak KUCUK ya da BUYUK kovasına
# taşınır. Gerekçesiz satır kabul edilmez — sınıflandırma bir KARARDIR.
#
# Karar satırı biçimi:
#   <dosya> · <bildirim> · <kök> · #<n> · <KUCUK|BUYUK> · <gerekçe>
#
# Çapa SEMBOLDÜR, satır numarası DEĞİL: satır sessizce kayar ve kalemi
# yanlışlıkla "açık" gösterir. `#<n>` aynı bildirim içindeki kaçıncı isabet
# olduğudur. Karşılığı kalmayan karar satırı BAYAT olarak bildirilir (kırmızı
# değil — aynı turda 17 ajan bu dosyalara dokunuyor).

[KOVA]
BUYUK={BUYUK}
KUCUK={KUCUK}
BELIRSIZ={BELIRSIZ}

[KARAR]
"""


# ═══ 6) VAKUM BOĞAZI ═════════════════════════════════════════════════════════
def kesin_hukum_bas(cumle: str, belirsiz: int) -> None:
    """KESİN hüküm cümlesinin TEK çıkışı.

    Bu boğaz olmasaydı gelecekteki bir düzenleme "N tane offscreen pass sorunu
    var" cümlesini ölçülmemiş veriyle bastırabilirdi ve "ölçemedim" ile
    "sorun yok" aynı şekle sahip olurdu. Boğaz, ölçülmemiş kalem varken
    çağrılırsa betiği ÖLDÜRÜR — susmakla yetinmez, çünkü sessiz bir susma da
    aynı vakumun bir başka kostümüdür.
    """
    if belirsiz > 0:
        print("🔴 VAKUM: BELIRSIZ kovada", belirsiz, "kalem varken KESİN hüküm basılamaz.")
        print("   Basılmak istenen cümle:", cumle)
        print("   'Ölçemedim' ile 'sorun yok' aynı şekle sahip olamaz.")
        sys.exit(1)
    print(cumle)


def main() -> int:
    argv = sys.argv[1:]
    dokum = "--dok" in argv
    # Süitte salt-okur (2026-11-01, KUYRUK): taban kurma ve mandal indirme yalnız `--yaz` ile — süit ağaca yazmaz.
    yaz = "--yaz" in argv
    swift_kok = ROOT / "CryptoHighway"
    ayna = False
    if "--kok" in argv:
        swift_kok = Path(argv[argv.index("--kok") + 1]).resolve()
        ayna = True

    dosyalar, isabetler = tara(swift_kok)

    # ── VAKUM: boşluğa bakmak "ihlal yok" DEĞİLDİR.
    if len(dosyalar) < ASGARI_SWIFT:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} .swift bulundu ({swift_kok}).")
        print("   Boş küme üzerinde 'ihlal yok' demek yalandır.")
        return 1
    if not isabetler:
        print("🔴 VAKUM: hiç .shadow(/.blur( bulunamadı — tarayıcı boşluğa bakıyor.")
        return 1

    capala(isabetler)
    cfg = taban_oku(TABAN_DOSYA)

    # ── ELLE KARARLARI UYGULA (yalnız BELIRSIZ kovaya).
    karar_haritasi = {AYRAC.join(p[:4]): p for p in cfg["kararlar"]}
    kullanilan = set()
    for h in isabetler:
        if h["kova"] != "BELIRSIZ":
            continue
        p = karar_haritasi.get(h["capa"])
        if p and p[4] in ("KUCUK", "BUYUK") and p[5]:
            h["kova"] = p[4]
            h["gerekce"] = "elle karar: " + p[5]
            kullanilan.add(h["capa"])

    kovalar = {k: sum(1 for h in isabetler if h["kova"] == k)
               for k in ("BUYUK", "KUCUK", "BELIRSIZ")}
    efekt_sayisi = {e.strip(".("): sum(1 for h in isabetler if h["efekt"] == e.strip(".("))
                    for e in EFEKTLER}

    if dokum:
        for h in sorted(isabetler, key=lambda x: (x["kova"], x["dosya"], x["satir"])):
            # `≈satır` YALNIZ dökümde ve YALNIZ insan gözü için. Çapa DEĞİL:
            # satır sessizce kayar ([[satir-referansi-curur]]).
            print(f"{h['kova']:9} {h['capa']}{AYRAC}{h['efekt']}{AYRAC}"
                  f"{h['gerekce']}{AYRAC}≈satır {h['satir']}")

    print(f"ⓘ {len(dosyalar)} .swift · shadow {efekt_sayisi['shadow']} · "
          f"blur {efekt_sayisi['blur']} · toplam {len(isabetler)} isabet")
    print(f"ⓘ KOVA: BUYUK {kovalar['BUYUK']} · KUCUK {kovalar['KUCUK']} · "
          f"BELIRSIZ {kovalar['BELIRSIZ']}")

    for p in cfg["kararlar"]:
        if AYRAC.join(p[:4]) not in kullanilan:
            print(f"ⓘ BAYAT karar (karşılığı kalmadı): {AYRAC.join(p[:4])}")

    taban = cfg["BUYUK"]
    if taban is None:
        # İLK KOŞU: taban yok. Mandal kurulur ama bu bir DOĞRULAMA DEĞİLDİR —
        # kendi kurulumunu ölçen bir kapı yeşil yanmayı hak etmez.
        if ayna:
            print("🔴 taban yok ve --kok verilmiş: ayna koşusu taban KURAMAZ.")
            return 1
        if not yaz:
            print(f"🔴 TABAN YOK (BUYUK={kovalar['BUYUK']}) — salt-okur koşu kurmaz; "
                  f"`python3 tools/perf/offscreen_census.py --yaz` ile kur, commit et.")
            return 1
        taban_yaz(TABAN_DOSYA, kovalar, "")
        print(f"🔴 TABAN KURULDU (BUYUK={kovalar['BUYUK']}). Bu koşu bir ölçüm "
              f"değil kurulumdur; kapı bir SONRAKİ koşuda anlam kazanır.")
        return 1

    # ── MANDAL.
    if kovalar["BUYUK"] > taban:
        print(f"🔴 OFFSCREEN MANDALI KIRILDI — BUYUK {kovalar['BUYUK']} > taban {taban}")
        for h in sorted(isabetler, key=lambda x: (x["dosya"], x["satir"])):
            if h["kova"] == "BUYUK":
                print(f"   ✕ {h['capa']}{AYRAC}{h['efekt']}{AYRAC}{h['gerekce']}")
        print("   Ağır efekt yalnız KÜÇÜK öğeye: gölgeyi konteynerden alıp")
        print("   içindeki yaprağa taşı, ya da kartın arka planını opak çiz.")
        return 1

    if kovalar["BUYUK"] < taban and not ayna and not yaz:
        print(f"🔴 MANDAL İNEBİLİR: BUYUK {taban} → {kovalar['BUYUK']} — salt-okur koşu kilitlemez; "
              f"`python3 tools/perf/offscreen_census.py --yaz` ile indir, commit et (kazanç kayıt dışı kalmasın).")
        return 1
    if kovalar["BUYUK"] < taban and not ayna:
        taban_yaz(TABAN_DOSYA, kovalar, mevcut_kararlar())
        print(f"✅ MANDAL İNDİ: BUYUK tabanı {taban} → {kovalar['BUYUK']} "
              f"({TABAN_DOSYA.name} güncellendi)")
        return 0

    if kovalar["BELIRSIZ"] > 0:
        # KESİN hüküm YOK — ölçülemeyen kalem varken "sorun yok" denmez.
        # 🔴 SIRA ÖNEMLİ (2026-09-08). Uyarı eskiden cümlenin SONUNDAYDI ve
        #    `tools/nobetler.sh` yeşil satırı `cut -c1-46` ile kırpıyor —
        #    "1 kalem ÖLÇÜLEMEDİ" 180 nöbetlik listede yarıda kesiliyordu.
        #    Ölçülemeyen kalem, mandalın sağlamlığından ÖNCE okunmalıdır;
        #    yoksa "ölçemedim" pratikte "sorun yok"un kılığına girer.
        print(f"✅ ⚠ {kovalar['BELIRSIZ']} KALEM ÖLÇÜLEMEDİ (elle karar bekliyor) · "
              f"MANDAL SAĞLAM: BUYUK {kovalar['BUYUK']} = taban {taban}")
        return 0

    kesin_hukum_bas(
        f"✅ OFFSCREEN TEMİZ: {kovalar['BUYUK']} büyük yüzeyli efekt (taban {taban}), "
        f"{kovalar['KUCUK']} küçük öğede, sınıflandırılmamış kalem YOK",
        kovalar["BELIRSIZ"],
    )
    return 0


def mevcut_kararlar() -> str:
    """Taban yeniden yazılırken [KARAR] gövdesi AYNEN korunur.

    Mandal indiğinde kararların silinmesi, elle verilmiş her hükmü sessizce
    çöpe atardı ve BELIRSIZ sayısı bir sonraki koşuda kendiliğinden şişerdi.

    🔴 BURADA BİR KUSUR YAŞANDI (2026-08-22, doğduğu turda yakalandı):
    gövde `metin.find("[KARAR]")` ile aranıyordu ve bu çağrı BAŞLIKTAKİ
    AÇIKLAMA SATIRINI (`# [KARAR] ELLE SINIFLANDIRMADIR.`) buluyordu. Sonuç:
    her mandal-iniş koşusu dosyaya BİR BAŞLIK + BİR [KOVA] bloğu daha
    ekliyordu; `taban_oku` de son bloğu okuduğu için taban BAYAT bir sayıya
    saplanıp kalıyordu — ve dosya her koşuda büyürken çıktı YEŞİL kalıyordu.
    `find` BULDU diye doğru şeyi bulmuş sayılmaz ([[var-olmak-anlamli-degil]]).
    Çapa artık BÖLÜM BAŞLIĞIDIR: satır başında, tek başına duran `[KARAR]`.
    """
    if not TABAN_DOSYA.exists():
        return ""
    metin = TABAN_DOSYA.read_text(encoding="utf-8")
    m = re.search(r"^\[KARAR\][ \t]*$", metin, re.M)
    return metin[m.end() :].lstrip("\n") if m else ""


sys.exit(main())
