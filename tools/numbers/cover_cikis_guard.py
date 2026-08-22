#!/usr/bin/env python3
"""
COVER ÇIKIŞ NÖBETİ — en agresif sunum biçiminin görünür çıkışı (2026-08-22)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
`fullScreenCover` bir SUNUM SINIFI olarak HİÇ ADLANDIRILMAMIŞTI. 3.736
gereklik korpusunda (`plans/piksel/gerek-ham.json`) "fullScreenCover"
kelimesi TOPLAM 1 kez geçiyordu ve o da bir **surec** kalemiydi (ALERT
SÖZLEŞMESİ) — `kapsam` alanı yalnızca SAYIYOR ("18 `.alert(` sitesi +
6 `confirmationDialog` + 5 `fullScreenCover`"), sunum sınıfına hiçbir
görsel/hareket/katman yasası KOYMUYOR. Serbest "cover" araması 13 isabet
verdi, hepsi tesadüfi (recovery / discover / … içindeki alt dize).

Yani: ekranı TAMAMEN kaplayan, **varsayılan olarak aşağı sürükleyerek
kapanmayan** tek sunum biçimi kuralsızdı. `.sheet` kapanır (grabber +
swipe); `.fullScreenCover` KAPANMAZ. Görünür çıkış CTA'sı yoksa oyuncu
kilitlenir — bu, kayıp değil ÖLÜ EKRAN'dır.

═══ NASIL GÖRÜNÜYORDU ═════════════════════════════════════════════════════
Bugün görünmüyor: altı sitenin ALTISI da görünür çıkış taşıyor (ölçüldü,
aşağıdaki tabloya bakınız). Bu nöbet bu yüzden bir DÜZELTME değil,
bir **GERİLEME NÖBETİ**dir: yasayı koda çivileyip, yedinci cover'ın
çıkışsız doğmasını ya da mevcut birinin çıkışını kaybetmesini engeller.

═══ NEDEN BU ÇÖZÜM (ve neden düz `dismiss()` grep'i DEĞİL) ════════════════
[[feedback_var_olmak_anlamli_degil]] — `dismiss()`in VAR OLMASI görünür
bir CTA'ya BAĞLI olduğunu kanıtlamaz. Ölçüldüğünde altı site ÜÇ AYRI
çıkış şekli kullanıyordu; düz grep bunların ikisini YANLIŞ suçlardı:

  ŞEKİL A · Button sarmalı ....... `Button { dismiss() } label: { xmark }`
            → ItemStageView (Inventory + QuantumForgeView, iki site)
  ŞEKİL B · CTA taşıyan bileşen .. `Arrow_Header(title:"") { dismiss() }`
            → PrivacyPolicySheet · TermsOfUseSheet · PriceSheet
            ⚠ `Arrow_Header` bir Button DEĞİLDİR; düz "Button+dismiss"
              arayan nöbet bu ÜÇ siteyi yanlışlıkla ihlal sayardı.
  ŞEKİL C · Bağ kaynağını boşaltma `Button { vm.clearBout() }`
            → FightBoutView. ⚠ Bu dosyada `dismiss` kelimesi HİÇ GEÇMEZ.
              `clearBout()` → `activeBout = nil` → `item:` bağı düşer.
              "dismiss() ara" diyen nöbet bu siteyi de yanlış suçlardı.

Bu yüzden nöbet ÜÇÜNÜ DE ÇÖZER ve şekil B'de bileşenin gerçekten
tıklanabilir olduğunu KANITLAR: `Arrow_Header`ın kendi gövdesine inip
`action()` çağrısının bir `Button` bloğu İÇİNDE olduğunu doğrular.
Şekil C'de de `clearBout`un gövdesine inip bağ sembolünü (`activeBout`)
gerçekten `nil`e çektiğini doğrular. Hiçbir yerde "adı öyle diye" kabul
edilmez.

═══ YASA ══════════════════════════════════════════════════════════════════
`continue-nifty-pnueli.md §4.10.D.1` — dört katman tablosu, **ODA** satırı:
    "Tek amaç · giriş töreni EN FAZLA BİR · **çıkış her zaman görünür**"
Tablo ODA'yı EKRAN ADLARIYLA sayıyordu (Activity · StreakHub · Purchase ·
Forge · Inventory · OrderHub) — SUNUMLA doğan odayı değil. `fullScreenCover`
sunumla doğan bir ODA'dır; bu nöbet ODA yasasının üçüncü şıkkını o sunum
sınıfına bağlar. Korpus kaydı: `gerek-ham.json` · sinif=gorsel ·
kapsam'da literal `fullScreenCover`.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"

# 🔴 VAKUM TABANI — ölçülmüş gerçek (2026-08-22): 6 çağrı / 5 dosya.
# Bu sayının ALTINA düşmek "ihlal yok" DEĞİL, "tarama küçüldü" demektir:
# regex çürüdü, dosyalar taşındı ya da kaynak kökü yanlış. Boş liste
# üstünde kurulan `all([])` yeşili bu projede dört kez yalan söyledi
# ([[feedback_vakum_basari]]).
BEKLENEN_COVER = 6
BEKLENEN_SWIFT_TABANI = 100


# ───────────────────────────── ayrıştırma araçları ─────────────────────────

def kodu_ayikla(src: str) -> str:
    """Yorumları söker; string içindeki `//` (URL) korunur."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # tırnak sayısı TEK ise `//` bir string'in içindedir → satır durur
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def eslesen_kapanis(src: str, acilis: int) -> int:
    """`(`/`{` için eşleşen kapanışın indeksi; bulunamazsa -1."""
    ac = src[acilis]
    kapa = {"(": ")", "{": "}", "[": "]"}[ac]
    derinlik = 0
    i = acilis
    n = len(src)
    while i < n:
        c = src[i]
        if c == '"':  # string atla (kaçışlı tırnak dahil)
            i += 1
            while i < n and src[i] != '"':
                i += 2 if src[i] == "\\" else 1
        elif c == ac:
            derinlik += 1
        elif c == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def eslesen_acilis_geri(src: str, kapanis: int) -> int:
    """`)` için eşleşen `(`; iç içe parantezleri sayar."""
    derinlik = 0
    for i in range(kapanis, -1, -1):
        if src[i] == ")":
            derinlik += 1
        elif src[i] == "(":
            derinlik -= 1
            if derinlik == 0:
                return i
    return -1


def onceki_belirtec(src: str, kume_parantezi: int) -> str:
    """
    Bir `{`in HEMEN ÖNÜNDEKİ tanıtıcıyı verir.
    `Button {`              → "Button"
    `Arrow_Header(title:X){`→ "Arrow_Header"   (iç içe parantez geri sayılır)
    `} label: {`            → "label:"
    """
    i = kume_parantezi - 1
    while i >= 0 and src[i] in " \t\n":
        i -= 1
    if i >= 0 and src[i] == ")":
        i = eslesen_acilis_geri(src, i) - 1
        while i >= 0 and src[i] in " \t\n":
            i -= 1
    son = i + 1
    while i >= 0 and (src[i].isalnum() or src[i] in "_:."):
        i -= 1
    return src[i + 1:son]


def blok_zinciri(src: str, konum: int, tavan: int = 6) -> list[int]:
    """`konum`u içeren `{` bloklarının açılış indeksleri — İÇTEN DIŞA."""
    yigin: list[int] = []
    icerenler: list[int] = []
    i, n = 0, len(src)
    while i < n and i <= konum:
        c = src[i]
        if c == '"':
            i += 1
            while i < n and src[i] != '"':
                i += 2 if src[i] == "\\" else 1
        elif c == "{":
            yigin.append(i)
        elif c == "}":
            if yigin:
                yigin.pop()
        i += 1
    icerenler = list(reversed(yigin))
    return icerenler[:tavan]


# ───────────────────────────── proje indeksi ───────────────────────────────

def swift_dosyalari() -> list[Path]:
    atla = ("/Pods/", "/build/", "/DerivedData/", "/.build/")
    return [
        p for p in KAYNAK.rglob("*.swift")
        if not any(a in str(p) for a in atla)
    ]


def view_indeksi(dosyalar: dict[Path, str]) -> dict[str, Path]:
    """`struct X: View` / `final class X: View` → dosya."""
    idx: dict[str, Path] = {}
    kalip = re.compile(
        r"\b(?:struct|final\s+class|class)\s+(\w+)\s*:\s*[^{\n]*\bView\b"
    )
    for yol, src in dosyalar.items():
        for m in kalip.finditer(src):
            idx.setdefault(m.group(1), yol)
    return idx


def tip_govdesi(src: str, ad: str) -> str:
    """`struct <ad>` gövdesini döndürür (yoksa boş)."""
    m = re.search(r"\b(?:struct|final\s+class|class)\s+%s\b" % re.escape(ad), src)
    if not m:
        return ""
    ac = src.find("{", m.end())
    if ac < 0:
        return ""
    kapa = eslesen_kapanis(src, ac)
    return src[ac:kapa + 1] if kapa > 0 else ""


# ───────────────────── tıklanabilirlik: bileşen çözümü ─────────────────────

def bilesen_tiklanabilir(ad: str, dosyalar: dict[Path, str],
                         idx: dict[str, Path]) -> bool:
    """
    ŞEKİL B kanıtı: `Arrow_Header(...) { dismiss() }` gibi bir bileşenin
    trailing closure'ı GERÇEKTEN bir tap'e bağlı mı?
    Bileşenin gövdesine inilir; `() -> Void` alanı bulunur; o alanın
    çağrısının bir `Button`/`onTapGesture` bloğu İÇİNDE olduğu doğrulanır.
    Adına bakarak "buton gibi duruyor" denmez.
    """
    yol = idx.get(ad)
    if yol is None:
        return False
    govde = tip_govdesi(dosyalar[yol], ad)
    if not govde:
        return False
    eylemler = re.findall(r"var\s+(\w+)\s*:\s*\(\s*\)\s*->\s*Void", govde)
    if not eylemler:
        return False
    for eylem in eylemler:
        for m in re.finditer(r"\b%s\s*\(\s*\)" % re.escape(eylem), govde):
            for b in blok_zinciri(govde, m.start()):
                onc = onceki_belirtec(govde, b)
                if onc == "Button" or onc.endswith(".onTapGesture"):
                    return True
    return False


def tiklanabilir_sarmal(src: str, konum: int, dosyalar: dict[Path, str],
                        idx: dict[str, Path]) -> str | None:
    """Verilen konumu saran bir TAP kaynağı var mı? Varsa adını döndür."""
    for b in blok_zinciri(src, konum):
        onc = onceki_belirtec(src, b)
        if onc == "Button" or onc.endswith("Button"):
            return onc or "Button"
        if onc.endswith(".onTapGesture") or onc.endswith("onTapGesture"):
            return "onTapGesture"
        sade = onc.split(".")[-1]
        if sade[:1].isupper() and bilesen_tiklanabilir(sade, dosyalar, idx):
            return sade
    return None


# ─────────────────── ŞEKİL C: bağ kaynağını boşaltan çağrı ─────────────────

def bagi_bosaltan_fonksiyonlar(bag: str, dosyalar: dict[Path, str]) -> set[str]:
    """
    `activeBout` gibi bir bağ sembolünü `nil`/`false` yapan fonksiyon adları.
    `clearBout()` ADINDAN DEĞİL, GÖVDESİNDEN kabul edilir.

    ⚠ AÇAN fonksiyon KAPATAN sayılmaz. `rematch()` de `activeBout = nil`
    yapar — ama hemen ardından `startBout()` çağırır ve o da bağı YENİDEN
    doldurur (`activeBout = response.data`). Yani rematch bir ÇIKIŞ değil,
    bir YENİDEN AÇIŞtır. Bunu elemezsek nöbet, gerçek çıkış (xmark →
    `clearBout()`) SİLİNDİĞİ hâlde rematch'i kanıt sayıp YEŞİL kalır —
    kapının kendi kurulumunu ölçmesinin tam örneği olurdu.
    """
    bosaltan: set[str] = set()
    acan: set[str] = set()
    bosalt = re.compile(r"\b%s\s*=\s*(?:nil|false)\b" % re.escape(bag))
    doldur = re.compile(r"\b%s\s*=\s*(?!nil\b|false\b)\S" % re.escape(bag))
    fkalip = re.compile(r"\bfunc\s+(\w+)\s*\(")

    govdeler: dict[str, str] = {}
    for src in dosyalar.values():
        if not (bosalt.search(src) or doldur.search(src)):
            continue
        for m in fkalip.finditer(src):
            ac = src.find("{", m.end())
            if ac < 0:
                continue
            kapa = eslesen_kapanis(src, ac)
            if kapa <= 0:
                continue
            g = src[ac:kapa]
            govdeler[m.group(1)] = g
            if doldur.search(g):
                acan.add(m.group(1))
            if bosalt.search(g):
                bosaltan.add(m.group(1))

    # Bağı boşaltıp sonra bir AÇICI çağıran fonksiyon kapatıcı DEĞİLDİR.
    return {
        ad for ad in bosaltan - acan
        if not any(re.search(r"\b%s\s*\(" % re.escape(a), govdeler[ad])
                   for a in acan)
    }


# ───────────────────────────── cover taraması ──────────────────────────────

class Site:
    def __init__(self, yol: Path, satir: int, bag: str, hedef: str):
        self.yol, self.satir, self.bag, self.hedef = yol, satir, bag, hedef


def cover_sitelerini_bul(dosyalar: dict[Path, str]) -> list[Site]:
    siteler: list[Site] = []
    for yol, src in dosyalar.items():
        for m in re.finditer(r"\.fullScreenCover\s*\(", src):
            pac = src.index("(", m.start())
            pkapa = eslesen_kapanis(src, pac)
            if pkapa < 0:
                continue
            args = src[pac + 1:pkapa]
            bm = re.search(r"\$([\w.]+)", args)
            bag = bm.group(1).split(".")[-1] if bm else ""

            j = pkapa + 1
            while j < len(src) and src[j] in " \t\n":
                j += 1
            hedef = ""
            if j < len(src) and src[j] == "{":
                gkapa = eslesen_kapanis(src, j)
                govde = src[j + 1:gkapa] if gkapa > 0 else ""
                hedef = hedef_ayikla(govde)
            siteler.append(Site(yol, src[:m.start()].count("\n") + 1, bag, hedef))
    return siteler


def hedef_ayikla(govde: str) -> str:
    """Closure gövdesinden hedef view adı: `Foo(` ya da yerel `bar` özelliği."""
    m = re.search(r"\breturn\s+([A-Z]\w*)\s*\(", govde)
    if m:
        return m.group(1)
    m = re.search(r"\b([A-Z]\w*)\s*\(", govde)
    if m:
        return m.group(1)
    for satir in govde.split("\n"):
        s = satir.strip()
        if not s or s.startswith(".") or " in" == s[-3:]:
            continue
        s = s.split(" in")[-1].strip() if s.endswith(" in") else s
        m = re.match(r"^([a-z]\w*)\s*$", s)
        if m:
            return m.group(1)
    return ""


def hedefi_coz(site: Site, dosyalar: dict[Path, str],
               idx: dict[str, Path]) -> tuple[str, Path | None]:
    """Dolaylılığı çözer: yerel `some View` özelliği → somut view tipi."""
    ad = site.hedef
    if not ad:
        return "", None
    if ad[:1].islower():
        src = dosyalar[site.yol]
        m = re.search(r"var\s+%s\s*:\s*some\s+View\s*\{" % re.escape(ad), src)
        if m:
            ac = src.index("{", m.end() - 1)
            kapa = eslesen_kapanis(src, ac)
            if kapa > 0:
                ad = hedef_ayikla(src[ac + 1:kapa]) or ad
    return ad, idx.get(ad)


# ─────────────────────────────── denetim ───────────────────────────────────

def cikisi_denetle(site: Site, hedef_ad: str, hedef_yol: Path,
                   dosyalar: dict[Path, str], idx: dict[str, Path]
                   ) -> tuple[bool, str]:
    src = dosyalar[hedef_yol]
    govde = tip_govdesi(src, hedef_ad) or src

    adaylar: list[tuple[int, str]] = []
    for m in re.finditer(r"\bdismiss\s*\(\s*\)", govde):
        adaylar.append((m.start(), "dismiss()"))
    if site.bag:
        for m in re.finditer(
            r"\b%s\s*(?:\.wrappedValue)?\s*=\s*(?:nil|false)\b" % re.escape(site.bag),
            govde,
        ):
            adaylar.append((m.start(), f"{site.bag} = nil/false"))
        for fn in bagi_bosaltan_fonksiyonlar(site.bag, dosyalar):
            for m in re.finditer(r"\b%s\s*\(\s*\)" % re.escape(fn), govde):
                adaylar.append((m.start(), f"{fn}() → {site.bag} = nil"))
    for m in re.finditer(r"\bisPresented\s*(?:\.wrappedValue)?\s*=\s*false", govde):
        adaylar.append((m.start(), "isPresented = false"))

    if not adaylar:
        return False, "hiçbir kapanış eylemi YOK (dismiss/bağ boşaltma/isPresented)"

    # Konuma göre sırala — küme yineleme sırası kanıtı belirsiz yapmasın
    # (aynı kod iki koşuda iki farklı kanıt basmamalı).
    adaylar.sort(key=lambda t: t[0])
    for konum, etiket in adaylar:
        sarmal = tiklanabilir_sarmal(govde, konum, dosyalar, idx)
        if sarmal:
            return True, f"{etiket} ← {sarmal}"
    return False, (
        f"kapanış eylemi VAR ({adaylar[0][1]}) ama GÖRÜNÜR bir tap'e bağlı DEĞİL "
        "— Button/onTapGesture/CTA bileşeni sarmalı yok"
    )


# ─────────────────────── dedektör körlük öz-testi ──────────────────────────

def dedektor_gorebiliyor_mu(dosyalar: dict[Path, str],
                            idx: dict[str, Path]) -> str | None:
    """
    🔴 `all([])` KORUMASI: nöbetin HAYIR diyebildiğini kanıtlar.
    Sentetik iki view: biri çıkışsız, biri Button'a bağlı. Nöbet birinciye
    ihlal, ikinciye temiz demezse nöbet KÖRDÜR ve yeşili anlamsızdır.
    """
    sahte_yol = Path("/__sentetik__/SahneKor.swift")
    kor = (
        "struct SahneKor: View { @Environment(\\.dismiss) var dismiss\n"
        "  var body: some View { Text(\"x\").onAppear { dismiss() } } }\n"
    )
    acik = (
        "struct SahneAcik: View { @Environment(\\.dismiss) var dismiss\n"
        "  var body: some View { Button { dismiss() } label: { Text(\"x\") } } }\n"
    )
    d2 = dict(dosyalar)
    d2[sahte_yol] = kor + acik
    i2 = dict(idx)
    i2["SahneKor"] = sahte_yol
    i2["SahneAcik"] = sahte_yol

    tamam, _ = cikisi_denetle(Site(sahte_yol, 1, "", "SahneKor"),
                              "SahneKor", sahte_yol, d2, i2)
    if tamam:
        return "çıkışsız sentetik sahneye TEMİZ dedi (yanlış-negatif)"
    tamam, _ = cikisi_denetle(Site(sahte_yol, 1, "", "SahneAcik"),
                              "SahneAcik", sahte_yol, d2, i2)
    if not tamam:
        return "Button'a bağlı sentetik sahneye İHLAL dedi (yanlış-pozitif)"
    if kodu_ayikla("// let x = 1").strip():
        return "yorum sökücü bozuk"
    return None


# ──────────────────────────────── main ─────────────────────────────────────

def main() -> int:
    if not KAYNAK.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1

    yollar = swift_dosyalari()
    if len(yollar) < BEKLENEN_SWIFT_TABANI:
        print(f"🔴 VAKUM: yalnız {len(yollar)} swift dosyası görüldü "
              f"(taban {BEKLENEN_SWIFT_TABANI}) — kaynak kökü yanlış.")
        return 1

    dosyalar = {p: kodu_ayikla(p.read_text(encoding="utf-8", errors="ignore"))
                for p in yollar}
    idx = view_indeksi(dosyalar)

    kor = dedektor_gorebiliyor_mu(dosyalar, idx)
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}. Yeşili anlamsız — nöbet reddedildi.")
        return 1

    siteler = cover_sitelerini_bul(dosyalar)
    if len(siteler) < BEKLENEN_COVER:
        print(f"🔴 VAKUM: `.fullScreenCover(` isabeti {len(siteler)} "
              f"(beklenen ≥ {BEKLENEN_COVER}). Bu 'ihlal yok' DEĞİL, "
              "'TARAMA KÜÇÜLDÜ' demektir — regex çürüdü ya da dosyalar taşındı.")
        return 1

    ihlaller: list[str] = []
    print(f"cover siteleri: {len(siteler)} çağrı / "
          f"{len({s.yol for s in siteler})} dosya\n")

    for s in siteler:
        rel = s.yol.relative_to(KOK)
        hedef_ad, hedef_yol = hedefi_coz(s, dosyalar, idx)
        if not hedef_ad:
            ihlaller.append(f"{rel}:{s.satir} — hedef view ADI ÇIKARILAMADI "
                            "(nöbet bakamadı; bu temiz demek DEĞİLDİR)")
            continue
        if hedef_yol is None:
            ihlaller.append(f"{rel}:{s.satir} — hedef `{hedef_ad}` tanımı "
                            "BULUNAMADI (View indeksinde yok)")
            continue
        tamam, kanit = cikisi_denetle(s, hedef_ad, hedef_yol, dosyalar, idx)
        isaret = "✅" if tamam else "✕"
        print(f"   {isaret} {rel}:{s.satir} → {hedef_ad}  [{kanit}]")
        if not tamam:
            ihlaller.append(
                f"{hedef_yol.relative_to(KOK)} ({rel}:{s.satir} sunuyor) — "
                f"GÖRÜNÜR ÇIKIŞ YOK: {kanit}"
            )

    if ihlaller:
        print(f"\n🔴 COVER ÇIKIŞ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   YASA (§4.10.D.1, ODA satırı): "
              "\"çıkış her zaman görünür\". `fullScreenCover` varsayılan "
              "olarak swipe ile KAPANMAZ — görünür CTA olmazsa oyuncu kilitlenir.")
        return 1

    print("\n✅ COVER ÇIKIŞ TEMİZ — altı sitenin hepsi görünür çıkış taşıyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
