#!/usr/bin/env python3
"""
BOŞ DURUM ALTIN STANDARDI NÖBETİ (2026-08-22, PK-gorsel-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`SignalHistorySection.emptyState` tek soluk satırdan ibaretti: opacity 0.4
bir `Text` ve başka HİÇBİR ŞEY. Glif yok, SEBEP yok, çıkış kapısı yok.
Oyuncu "geçmişim neden boş, nasıl dolar" sorusunun cevabını ekranda
bulamıyordu — ve bu, ekranda bağıran bir kusur olmadığı için altı ay
yaşadı. Depoda standardın BEŞ emsali vardı (Inventory · History · Trade ·
LeaderBoard · Forge); yani eksik olan bilgi değil, ÖLÇÜMDÜ.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
Adı `emptyState` / `<ad>EmptyState` olan her `some View` gövdesi DÖRT
parçayı taşır:
    (a) bir glif      — `Image(`
    (b) en az İKİ metin — başlık + SEBEP (`Text(` ≥ 2)
    (c) bir kapı      — `Button` ya da `NavigationLink`
    (d) EN+TR kilidi  — gövdedeki her yerelleştirme anahtarı İKİ tabloda da
                        var. (strings_doctor'ın C5 "KÜME FARKI" sınıfı
                        BLOKLAYICI DEĞİLDİR: TR karşılığı silinip sıkı kip
                        koşuldu ve exit 0 döndü — 2026-08-22'de ölçüldü.
                        "TR eksik" ile "temiz" aynı şekle sahipti. O boşluk
                        burada, yalnız boş-durum anahtarları için kapatılır.)

NOT: bu nöbet bayrak KABUL ETMEZ; tek kip vardır ve o kip sıkıdır.

Kanonik primitif `EmptyListView(` çağrısı (a)+(b)+(c) yerine geçer AMA
yalnız `actionTitle:` + `action:` ARGÜMANLARI da verilmişse: primitifin
içinde buton "opsiyonel" olduğu için, çağrıyı görüp geçmek dört parçadan
üçünü ölçmek olurdu ([[feedback_var_olmak_anlamli_degil]] — bir şeyin VAR
olması, anlamlı olduğu anlamına gelmez).

═══ İKİNCİ ADAY KÜMESİ: PRİMİTİFİN ÇAĞRI YERLERİ (2026-08-23) ═══════════════
🔴 BU BÖLÜM BİR MUTASYONLA DOĞDU. Yukarıdaki keşif adayları SEMBOL ADINDAN
bulur (`emptyState` / `<ad>EmptyState`). Bir yüzey kanonik primitifi doğrudan
bir `if ...isEmpty` dalının içinde çağırırsa ortada o adı taşıyan bir sembol
YOKTUR — ve `tek_bos_durum_recete_guard.py` onu "KAPSANDI-PRIMITIF" sayıp
GEÇER, çünkü o nöbetin sorusu "ölçülebilir bir biçime devredilmiş mi", ŞEKİL
sorusudur; İÇERİĞİ sormaz. Sonuç: iki nöbet arasında, kimsenin bakmadığı bir
koridor.

Ölçüldü (2026-08-23): `LFAItemEquipSection.itemPickerSheet` içindeki
`EmptyListView(` çağrısından `actionTitle:` + `action:` SİLİNDİ — yani boş
durumun İLERLETEN BUTONU, kalemin tam konusu olan parça, kaldırıldı. Sonra
73 nöbetin TAMAMI koşturuldu:  ✅ 73 NÖBET, KIRMIZI YOK.  Aynı turda
`CreateStoreItem`in "listelenebilir küme boş" dalından glif VE buton
silindi — yine 73/73 yeşil, `strings_doctor` yine çıkış 0. Kusurun geri
gelişi, kusursuz hâlle AYNI ŞEKLE sahipti ([[feedback_vakum_basari]]).

Bu yüzden bu nöbet artık İKİNCİ bir aday kümesi tarar: diskteki HER
`EmptyListView(` çağrı yeri. Sözleşme çağrı yerinde de aynıdır —
    · `actionTitle:` + `action:` ZORUNLU (kapı),
    · TEK İSTİSNA hata kolu: `isError:` / `retry:` taşıyan çağrı bu yasanın
      konusu değildir (sözleşmesi BAŞKA: mesaj + RE-READ). Ama hata kolu da
      çıkışsız olamaz — `retry:` şart. Kırmızı glif + dönüş yolu YOK, boş
      durumun en kötü hâlidir.
Ölçüm günü: 10 çağrı yeri (7 kapılı + 3 hata kolu, üçü de retry'li) → temiz.

═══ ADAY KÜMESİ DİSKTEN TÜRETİLİR ═══════════════════════════════════════════
Nöbet hiçbir dosyayı ADIYLA beklemez — kendi kurulumunu ölçen bir kapı
kapı değildir. Aday listesi her koşuda `CryptoHighway/**/*.swift`
ağacından yeniden çıkarılır. Bugün ölçülen aday sayısı 7'dir ve TABAN
budur: sayı düşerse bir boş-durum yüzeyi sessizce kaybolmuş demektir ve
nöbet kırmızı yanar (yeni sayı ELLE, bilinçle yazılır).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SRC = IOS_KOK / "CryptoHighway"
TABLOLAR = {
    "en": SRC / "Localization" / "en.lproj" / "Localizable.strings",
    "tr": SRC / "Localization" / "tr.lproj" / "Localizable.strings",
}

# ── VAKUM TABANLARI (bugün ölçüldü, 2026-08-22) ──────────────────────────────
# "Sıfır aday" ile "sıfır ihlal" AYNI ŞEKLE sahiptir: `all([])` her zaman
# True'dur. Aday sayısı tabanın altına düşerse bu bir temizlik değil, bir
# KEŞİF KIRIĞIDIR ([[feedback_vakum_basari]]).
ADAY_TABANI = 7
TABLO_ANAHTAR_TABANI = 200
# Primitifin çağrı yeri sayısı (2026-08-23'te 10). TABANDIR, hedef değil:
# altına düşerse çağrı-yeri tarayıcısı kırılmış demektir ve "kapısız çağrı
# yok" cümlesi bir ölçüm değil, KÖRLÜK olur. Yeni sayı ELLE, bilinçle yazılır.
PRIMITIF_CAGRI_TABANI = 10

DECL = re.compile(
    r"^[ \t]*(?:private\s+|fileprivate\s+|internal\s+)?"
    r"(?:var|func)\s+([A-Za-z_][A-Za-z0-9_]*)\s*"
    r"(?:\([^\n]*\)\s*->\s*some\s+View|:\s*some\s+View)\s*\{",
    re.MULTILINE,
)
BOS_AD = re.compile(r"^emptyState$|EmptyState$")
STRINGS_SATIRI = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
ANAHTAR_CAGRISI = re.compile(r'(?:AppLocale\.t|LocalizedStringKey)\(\s*"([^"\n]+)"')

# ── İZİN LİSTESİ — gerekçesiyle YAŞAR, sessizce değil ────────────────────────
# Bir kalemin burada olması "kusur yok" demek DEĞİLDİR; "kusur BİLİNİYOR ve
# sahibi başka bir kalem" demektir. Liste ÇÜRÜRSE nöbet kırmızı yanar:
# izinli bir yüzey dört parçayı kazandığı anda satırın SİLİNMESİ istenir,
# yoksa liste zamanla gerçek bulguları gömen bir battaniyeye dönüşür.
IZIN: dict[str, str] = {
    # ÖDENDİ · 2026-08-22 · PK-gorsel-11 — RewardsView::emptyState buradaydı:
    # "glif+iki metin var ama KAPISI yok; kapı NEREYE gitmeli ölçülmedi".
    # Cevap ölçüldü ve kapı takıldı: SEASON canlıysa Highway Pass, değilse LFA
    # (her koşulda canlı olan tek yüzey). Satır SİLİNDİ — çünkü bu nöbet
    # bayat izni İHLAL sayar; borç kapandığı an listede kalmak, gerçek
    # bulguları gömen bir battaniye üretirdi.
    #
    # Sözlük BOŞ ama YAŞIYOR (dönüştür-silme): mekanizma yerinde durur, bir
    # sonraki bilinen-borç gerekçesiyle buraya yazılır. Boş olması ölçümü
    # zayıflatmaz — ölçümün tabanı ADAY_TABANI'dır, bu liste değil.
}


def kod_govdesi(src: str, acilis: int) -> str | None:
    """`acilis` konumundaki `{`den başlayıp eşleşen `}`e kadar olan gövde.

    Yorum ve dize içindeki süslü parantezler SAYILMAZ — bu depoda yorumlar
    kod örneği taşıyor (`isError:/retry:`) ve ham sayım oradan kayardı.
    Eşleşme bulunamazsa None döner ve ÇAĞIRAN bunu ihlal sayar: "gövde
    okunamadı" ile "gövde temiz" asla aynı şekle sahip olmamalı.
    """
    i = acilis
    n = len(src)
    derinlik = 0
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            j = src.find("\n", i)
            i = n if j < 0 else j + 1
            continue
        if c == "/" and i + 1 < n and src[i + 1] == "*":
            j = src.find("*/", i + 2)
            i = n if j < 0 else j + 2
            continue
        if c == '"':
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == '"':
                    i += 1
                    break
                i += 1
            continue
        if c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return src[acilis : i + 1]
        i += 1
    return None


def _grup_sonu(s: str, i: int) -> int | None:
    """`s[i]` bir `(`/`{` iken eşleşen kapanışın BİR SONRASINI döndürür."""
    derinlik = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c in "({":
            derinlik += 1
        elif c in ")}":
            derinlik -= 1
            if derinlik == 0:
                return i + 1
        i += 1
    return None


YEREL_CAGRI = re.compile(r"(?<![\w.])([a-z]\w{2,40})\s*\(")


def dolayli_govde(yol: str, govde: str, derinlik: int = 1) -> str:
    """Gövdedeki YEREL yardımcı çağrılarını BİR SEVİYE açar.

    2026-09-11 · PENCERE KÖRLÜĞÜ. Dört parça çoğu yüzeyde yardımcıya taşınmış
    oluyor (`eyebrow(...)` bir `Text`, `kapi(...)` bir `Button`). Nöbet düz
    gövdede arayınca "yok" diyordu ve YANLIŞ kırmızı yakıyordu. Emsal:
    `dokunus_hissi_guard` aynı körlüğü DOLAYLI HİS olarak kapattı.

    Özyineleme YOK (derinlik 1) ve en çok 12 yardımcı açılır: kapı bir
    çözümleyici değildir, sonsuz genişleme ölçümü değil gürültüyü büyütür.
    """
    if derinlik <= 0:
        return govde
    try:
        src = (IOS_KOK / yol).read_text(encoding="utf-8", errors="replace")
    except Exception:
        return govde
    ekler: list[str] = []
    acilan = 0
    for ad in dict.fromkeys(YEREL_CAGRI.findall(govde)):
        if acilan >= 12:
            break
        for kalip in (r"private func %s\b" % re.escape(ad), r"private var %s\b" % re.escape(ad)):
            m = re.search(kalip, src)
            if not m:
                continue
            acilis = src.find("{", m.end())
            if acilis == -1:
                continue
            g = kod_govdesi(src, acilis)
            if g:
                ekler.append(g)
                acilan += 1
            break
    return govde + "\n" + "\n".join(ekler)


def kapiyi_soy(govde: str) -> str:
    """Gövdeden `Button`/`NavigationLink` bloklarını (etiketleriyle) çıkarır.

    🔴 BU FONKSİYON BİR MUTASYON DERSİDİR (2026-08-22). İlk hâlde nöbet
    `Image(` ve `Text(` sayımını HAM gövde üzerinde yapıyordu ve kendi
    testinde ÇÖKTÜ: SEBEP satırı silindiğinde YEŞİL kaldı (buton etiketinin
    kendi `Text`i ikinciyi tamamlıyordu), glif silindiğinde de YEŞİL kaldı
    (butonun içindeki `arrow.right.circle.fill` glifi sayılıyordu). Yani
    kapı, DÖRT parçayı değil "kapı + kapının süsü"nü ölçüyordu — bir
    parçanın var olması, DOĞRU YERDE var olduğu anlamına gelmez
    ([[feedback_var_olmak_anlamli_degil]]).

    Bu yüzden glif ve metinler kapının DIŞINDA aranır; kapının varlığı ayrıca
    ham gövdede sınanır.
    """
    out = govde
    while True:
        m = re.search(r"\b(?:Button|NavigationLink)\s*(?=[({])", out)
        if not m:
            return out
        son = _grup_sonu(out, m.end())
        if son is None:
            return out  # bozuk gövde — çağıran zaten ihlal sayar
        k = son
        while True:
            k2 = k
            while k2 < len(out) and out[k2] in " \t\r\n":
                k2 += 1
            if k2 < len(out) and out[k2] == "{":
                yeni = _grup_sonu(out, k2)
                if yeni is None:
                    break
                k = yeni
                continue
            etiket = re.match(r"(?:label|destination)\s*:\s*", out[k2:])
            if etiket:
                k3 = k2 + etiket.end()
                while k3 < len(out) and out[k3] in " \t\r\n":
                    k3 += 1
                if k3 < len(out) and out[k3] == "{":
                    yeni = _grup_sonu(out, k3)
                    if yeni is None:
                        break
                    k = yeni
                    continue
            break
        out = out[: m.start()] + "\n" + out[k:]


def emptylistview_argumanlari(govde: str) -> tuple[bool, set[str]]:
    """`EmptyListView(` çağrısının argüman etiketleri (paren eşleşmesiyle)."""
    m = re.search(r"EmptyListView\s*\(", govde)
    if not m:
        return False, set()
    i = m.end() - 1
    derinlik = 0
    n = len(govde)
    while i < n:
        if govde[i] == "(":
            derinlik += 1
        elif govde[i] == ")":
            derinlik -= 1
            if derinlik == 0:
                break
        i += 1
    cagri = govde[m.end() : i]
    return True, set(re.findall(r"(?:^|[,(\s])([a-zA-Z_][a-zA-Z0-9_]*)\s*:", cagri))


PRIMITIF_CAGRI = re.compile(r"\bEmptyListView\s*\(")


def _maskele(src: str) -> str:
    """Yorumları ve dize GÖVDELERİNİ boşluğa çevirir; uzunluk + satır korunur.

    🔴 BİR YORUM KODU TAKLİT EDEBİLİR. Bu depoda Swift yorumları kod metni
    taşıyor (`EmptyListView(` · `isError:/retry:`); ham kaynakta arayan bir
    tarayıcı bir ANLATIYI çağrı yeri sanar ve sayı sessizce şişer
    ([[feedback_ham_sayi_yaniltir]]: "N isabet" önce SINIFLANDIRILIR).
    Dize gövdeleri de maskelenir — `"("` içeren bir literal parantez
    dengesini kaydırırdı.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            j = src.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
            continue
        if c == "/" and i + 1 < n and src[i + 1] == "*":
            j = src.find("*/", i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        if c == '"':
            if src.startswith('"""', i):
                j = src.find('"""', i + 3)
                j = n if j < 0 else j + 3
                for k in range(i, j):
                    if out[k] != "\n":
                        out[k] = " "
                i = j
                continue
            out[i] = " "
            i += 1
            while i < n:
                if src[i] == "\\":
                    out[i] = " "
                    if i + 1 < n and src[i + 1] != "\n":
                        out[i + 1] = " "
                    i += 2
                    continue
                if src[i] == '"':
                    out[i] = " "
                    i += 1
                    break
                if src[i] != "\n":
                    out[i] = " "
                i += 1
            continue
        i += 1
    return "".join(out)


def _ust_duzey_etiketler(cagri: str) -> set[str]:
    """Yalnız ÇAĞRININ KENDİ argüman etiketleri — iç closure'lardakiler DEĞİL.

    `retry: { handleRefresh(isForced: true) }` içindeki `isForced` bir argüman
    etiketi değildir. Derinlik sayılmazsa iç çağrının etiketi dış çağrınınmış
    gibi görünür ve `action`/`retry` gibi bir anahtar yanlışlıkla "var"
    sanılabilirdi — kapı olmadığı hâlde kapı var denirdi.

    Etiket yalnız ARGÜMAN KONUMUNDA (çağrı başı ya da bir virgülden sonra)
    kabul edilir; böylece bir değerin içindeki `:` (ternary) etiket sanılmaz.
    """
    etiketler: set[str] = set()
    derinlik = 0
    sinir = True
    i, n = 0, len(cagri)
    while i < n:
        c = cagri[i]
        if c in "({[":
            derinlik += 1
        elif c in ")}]":
            derinlik -= 1
        elif derinlik == 0 and c == ",":
            sinir = True
        elif c not in " \t\r\n" and derinlik == 0 and sinir:
            m = re.match(r"([A-Za-z_][A-Za-z0-9_]*)\s*:", cagri[i:])
            if m:
                etiketler.add(m.group(1))
            sinir = False
        i += 1
    return etiketler


def primitif_cagrilari() -> list[tuple[str, int, set[str] | None]]:
    """(göreli yol, satır, üst-düzey argüman etiketleri) — HER `EmptyListView(`.

    Etiket kümesi None ise parantez eşleşmedi; ÇAĞIRAN bunu ihlal sayar:
    "okunamadı" ile "temiz" asla aynı şekle sahip olmamalı.
    """
    bulgular: list[tuple[str, int, set[str] | None]] = []
    for yol in sorted(SRC.rglob("*.swift")):
        p = str(yol)
        if "/build/" in p or "/.build/" in p or "/DerivedData/" in p:
            continue
        src = yol.read_text(encoding="utf-8", errors="replace")
        if "EmptyListView" not in src:
            continue
        mask = _maskele(src)
        for m in PRIMITIF_CAGRI.finditer(mask):
            satir = src.count("\n", 0, m.start()) + 1
            rel = str(yol.relative_to(IOS_KOK))
            son = _grup_sonu(mask, m.end() - 1)
            if son is None:
                bulgular.append((rel, satir, None))
                continue
            bulgular.append((rel, satir, _ust_duzey_etiketler(mask[m.end() : son - 1])))
    return bulgular


def tablo_anahtarlari(yol: Path) -> set[str]:
    anahtarlar = set()
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIRI.match(satir)
        if m:
            anahtarlar.add(m.group(1))
    return anahtarlar


def adaylari_bul() -> list[tuple[str, str, str | None]]:
    """(göreli yol, sembol, gövde) — gövde None ise ayrıştırma kırıldı."""
    adaylar = []
    for yol in sorted(SRC.rglob("*.swift")):
        if "/build/" in str(yol) or "/.build/" in str(yol):
            continue
        src = yol.read_text(encoding="utf-8", errors="replace")
        if "mptyState" not in src:
            continue
        for m in DECL.finditer(src):
            ad = m.group(1)
            if not BOS_AD.search(ad):
                continue
            acilis = src.rfind("{", m.start(), m.end())
            adaylar.append((str(yol.relative_to(IOS_KOK)), ad, kod_govdesi(src, acilis)))
    return adaylar


def main() -> int:
    ihlaller: list[str] = []

    # ── VAKUM 1: kaynak ağacı ve iki tablo GERÇEKTEN okunuyor mu
    if not SRC.is_dir():
        print("🔴 VAKUM: CryptoHighway kaynak ağacı bulunamadı — 'ihlal yok' YALAN olurdu.")
        print(f"   ✕ beklenen yol: {SRC}")
        return 1
    sozluk = {}
    for dil, yol in TABLOLAR.items():
        if not yol.is_file():
            print(f"🔴 VAKUM: {dil} tablosu yok ({yol}) — EN+TR kilidi ÖLÇÜLEMEDİ.")
            return 1
        sozluk[dil] = tablo_anahtarlari(yol)
        if len(sozluk[dil]) < TABLO_ANAHTAR_TABANI:
            print(f"🔴 VAKUM: {dil} tablosundan yalnız {len(sozluk[dil])} anahtar ayrıştırıldı")
            print(f"   ✕ taban {TABLO_ANAHTAR_TABANI} — ayrıştırıcı kırık, tablo boşalmış gibi görünüyor.")
            return 1

    adaylar = adaylari_bul()

    # ── VAKUM 2: aday kümesi tabanın altına düştü mü
    if len(adaylar) < ADAY_TABANI:
        print(f"🔴 VAKUM: yalnız {len(adaylar)} boş-durum adayı bulundu (taban {ADAY_TABANI}).")
        print("   ✕ Bir yüzey silinmiş, yeniden adlandırılmış ya da keşif kırılmış olabilir.")
        print("   ✕ Az aday = az ihlal; bu bir temizlik DEĞİL, ölçüm kaybıdır.")
        for yol, ad, _ in adaylar:
            print(f"     · {yol}::{ad}")
        return 1

    izinli_gorulen: set[str] = set()

    for yol, ad, govde in adaylar:
        kimlik = f"{yol}::{ad}"
        if govde is None:
            ihlaller.append(f"{kimlik} — GÖVDE OKUNAMADI (süslü parantez eşleşmedi); temiz SAYILMAZ.")
            continue

        eksik: list[str] = []
        primitif, argumanlar = emptylistview_argumanlari(govde)
        if primitif:
            # Parçalar primitifin İÇİNDE — ama yönlendiren buton orada
            # OPSİYONELDİR. Etiket verilmemişse kapı yok demektir.
            if not {"actionTitle", "action"} <= argumanlar:
                eksik.append("EmptyListView çağrısında `actionTitle:`+`action:` YOK → kapı çizilmiyor")
        else:
            # Glif ve metinler KAPININ DIŞINDA aranır — buton etiketinin kendi
            # ikonu/metni üç parçayı taklit ediyordu (bkz. `kapiyi_soy`).
            # Yardımcılar BİR SEVİYE açılır: parçalar `eyebrow(...)` /
            # `kapi(...)` gibi yerel fonksiyonlarda yaşıyorsa da SAYILIR.
            genis = dolayli_govde(yol, govde)
            disari = kapiyi_soy(genis)
            if "Image(" not in disari:
                eksik.append("glif YOK (`Image(`) — buton etiketinin ikonu glif SAYILMAZ")
            if len(re.findall(r"\bText\(", disari)) < 2:
                eksik.append("SEBEP satırı YOK (kapı dışında `Text(` < 2) — boşluk bir olgu, sebebi oyuncunun bilmediği şeydir")
            if not re.search(r"\bButton\s*[({]|\bNavigationLink\b", genis):
                eksik.append("kapı YOK (`Button` / `NavigationLink`) — boş durum çıkmaz olamaz")

        # (d) EN+TR kilidi — gövdedeki her anahtar İKİ tabloda da
        for anahtar in sorted(set(ANAHTAR_CAGRISI.findall(govde))):
            for dil in ("en", "tr"):
                if anahtar not in sozluk[dil]:
                    eksik.append(f"`{anahtar}` {dil} tablosunda YOK — SwiftUI hata vermez, anahtarın ADINI basar")

        if kimlik in IZIN:
            izinli_gorulen.add(kimlik)
            if not eksik:
                ihlaller.append(
                    f"{kimlik} — İZİN LİSTESİ BAYAT: dört parça artık TAM. "
                    f"Satırı IZIN sözlüğünden SİL, yoksa liste gerçek bulguları gömer."
                )
            continue

        if eksik:
            ihlaller.append(f"{kimlik} — " + " · ".join(eksik))

    # ── İKİNCİ KÜME: primitifin ÇAĞRI YERLERİ ────────────────────────────────
    # Sembol adı taşımayan boş durumlar buradan ölçülür. `tek_bos_durum_recete`
    # nöbeti bu çağrıları "KAPSANDI-PRIMITIF" sayıp geçer — onun sorusu ŞEKİL,
    # bunun sorusu İÇERİKTİR. Aradaki koridor bir mutasyonla ölçüldü ve
    # 73/73 yeşil kalmıştı (bkz. dosya başlığı).
    cagrilar = primitif_cagrilari()

    # ── VAKUM 4: çağrı-yeri tarayıcısı gerçekten dolaştı mı
    if len(cagrilar) < PRIMITIF_CAGRI_TABANI:
        print(f"🔴 VAKUM: yalnız {len(cagrilar)} `EmptyListView(` çağrı yeri bulundu (taban {PRIMITIF_CAGRI_TABANI}).")
        print("   ✕ Az çağrı = az ihlal; bu bir temizlik DEĞİL, ölçüm kaybıdır.")
        for rel, satir, _ in cagrilar:
            print(f"     · {rel}:{satir}")
        return 1

    hata_kolu = 0
    for rel, satir, etiketler in cagrilar:
        kimlik = f"{rel}:{satir}"
        if etiketler is None:
            ihlaller.append(f"{kimlik} — `EmptyListView(` parantezi EŞLEŞMEDİ; temiz SAYILMAZ.")
            continue
        if {"isError", "retry"} & etiketler:
            # Hata kolunun sözleşmesi BAŞKADIR (mesaj + RE-READ), dört-parça
            # değil — sınır burada bilinçle çizilir. Ama çıkışsız hata kolu da
            # olmaz: kırmızı glif + dönüş yolu yok, boş durumun en kötü hâlidir.
            hata_kolu += 1
            if "retry" not in etiketler:
                ihlaller.append(
                    f"{kimlik} — hata kolu (`isError:`) ama `retry:` YOK: "
                    "oyuncuya arıza söylenip RE-READ verilmiyor, ekran çıkmaz."
                )
            continue
        if not {"actionTitle", "action"} <= etiketler:
            ihlaller.append(
                f"{kimlik} — `EmptyListView(` çağrısında `actionTitle:`+`action:` YOK → kapı çizilmiyor. "
                "Primitifte buton OPSİYONEL; çağrıyı görüp geçmek dört parçadan ÜÇÜNÜ ölçmek olurdu "
                "([[feedback_var_olmak_anlamli_degil]])."
            )

    # ── VAKUM 3: izin listesindeki kalem hâlâ diskte mi
    for kimlik in IZIN:
        if kimlik not in izinli_gorulen:
            ihlaller.append(
                f"{kimlik} — İZİN LİSTESİNDE ama ADAYLAR ARASINDA YOK "
                "(yeniden adlandırıldı/taşındı/silindi). İzin sessizce bir HAYALETİ koruyor."
            )

    if ihlaller:
        print(
            f"🔴 BOŞ DURUM ALTIN STANDARDI İHLALİ: {len(ihlaller)} "
            f"({len(adaylar)} sembol + {len(cagrilar)} çağrı yeri tarandı)\n"
        )
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ BOŞ DURUM ALTIN STANDARDI TEMİZ ({len(adaylar)} aday)")
    print("   · her gövdede glif + başlık + SEBEP + kapı")
    print(f"   · gövdedeki her anahtar EN+TR ikisinde de var ({len(sozluk['en'])}/{len(sozluk['tr'])} anahtar)")
    print(f"   · izin listesi: {len(IZIN)} kalem, hepsi hâlâ gerçek borç")
    print(
        f"   · {len(cagrilar)} `EmptyListView(` çağrı yeri: "
        f"{len(cagrilar) - hata_kolu} kapılı (actionTitle+action) · {hata_kolu} hata kolu (retry'li)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
