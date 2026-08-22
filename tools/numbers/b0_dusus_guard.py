#!/usr/bin/env python3
"""
B0 DÜŞÜŞ NÖBETİ — "kuşanmamış hâl NÖTRDÜR" iddiasının ÖLÇÜSÜ
(2026-08-22, envanter [PK-görsel-27])

═══ KUSUR NEYDİ, NASIL GÖRÜNÜYORDU ═════════════════════════════════════════
Oyunun her yüzeyi kuşanılan doktrin hattını (`identityAmbienceLine`) okuyor.
Kalem *"kuşanmamış (B0) hâl birebir nötrdür"* diyordu ama bu bir İDDİAYDI:
kimse ölçmemişti. Ölçülemeyen yer tam olarak şuydu →

  🔴 B0 SESSİZ HÂLDİR. Kuşanmış bir cihazda ekran görüntüsü alan herkes
     doktrini görür ve "çalışıyor" der. Kuşanmamış oyuncunun gördüğü hâl
     hiç kimsenin ekranında doğmaz. Aracın BAŞARISIZLIĞI (düşüş yok) ile
     başarısı (düşüş var) AYNI ŞEKLE sahip — [[feedback-vakum-basari]].

Kalemin kendi sayısı da yanlıştı ([[feedback-ham-sayi-yaniltir]]). 2026-08-22
ölçümü (hepsi `./CryptoHighway` altında):
  · `@AppStorage("identityAmbienceLine")` ....... 66 isabet / 55 dosya
  · `IdentitySet(rawValue: …)` çağrı sitesi ..... 188 grep satırı — ama
      187'si KOD, 1'i YORUM (PurchaseScreen.swift'te kapatılmış blok anlatısı).
      Bunların worn hattını okuyanı 177 / 113 dosya; kalanı `order`/`rank`
      gibi BAŞKA bir rawValue kaynağı.
  · çıplak `identityAmbienceLine` token'ı ....... 198 isabet / 120 dosya
Kalem "187/117" yazıp bunu `@AppStorage` sembolüne etiketlemişti; o sayı
`@AppStorage`ın değil `IdentitySet(rawValue:)` sitelerinin sayısıydı — ve o
site sayısı da tek başına "kaç yüzey doktrin okuyor"u vermiyor. Bu nöbet
sayıları AYRI AYRI basar; tek sayı basmak aynı hatayı tekrarlar.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 KAYNAK BOŞ DOĞAR — `identityAmbienceLine`ın varsayılanı HER okuma
   yerinde `""`. Bir tek dosya `= "bushido"` derse o yüzey KUŞANMAMIŞ
   oyuncuya doktrin gösterir; B0 orada ölür. Derleyici uyarmaz, ekran
   görüntüsü göstermez (kuşanmış cihazda ikisi de aynı görünür).
2. 🔴 ZORLA AÇMA YOK — `IdentitySet(rawValue: <worn>)!` B0'da nil'i patlatır.
   Bugün 0; nöbet 0'da tutar.
3. 🔴 HER SİTENİN AÇIK DÜŞÜŞÜ VAR — worn hattını okuyan her site için nil
   dalı İZLENEBİLİR olmalı: satır içi `??`, `if/guard let`, `default`lı
   `switch`, `!= nil` dallanması, ya da nil'i kendi içinde karşılayan
   DOĞRULANMIŞ bir bileşene devir. Çözülemeyen site KIRMIZI yanar —
   "anlamadım" sessizce yeşile yazılmaz.
4. 🔴 DÜŞÜŞ NÖTRDÜR — `??` sağındaki ifade IdentitySet'ten TÜREMEZ. Bir
   doktrinin accent'ine düşmek "nötr" değil, sessizce BAŞKA bir doktrin
   giydirmektir (B0 iddiasının tam tersi).
5. 🔴 VAKUM KORUMASI — tarama tabanın altına düşerse (glob ölmüş, kök
   yanlış, regex çürümüş) nöbet KIRMIZI olur; boş liste `all([])` ile
   yeşile dönmez.

═══ İKİNCİ ÖLÇÜ: KARE MOTORU (`--kare-diff`) ════════════════════════════════
Kalem bir de İKİLİ KARE kapısı istiyordu: aynı rota B0 ve kuşanmış hâlde
çekilir, B0 karesi DONDURULMUŞ bir referansla piksel-diff'lenir.
`scripts/sim-probe.sh --b0 <rota>` o kareleri çeker; KARARI burası verir.
Karar mantığı simülatörsüz sınanabilsin diye motor buraya kondu ve her
nöbet turunda kendi sentetik testini koşar. Ayrı bir dosya AÇILMADI:
"B0 nötr mü" TEK sorudur, iki ölçüsü vardır; ikinci bir dosya kaçınılmaz
olarak ikinci bir gerçeğe ayrışırdı.

═══ KOMUTLAR ════════════════════════════════════════════════════════════════
  python3 tools/numbers/b0_dusus_guard.py              # nöbet (statik + kare motoru testi)
  python3 tools/numbers/b0_dusus_guard.py --kok DIZIN  # başka ağacı tara (mutasyon kabı)
  python3 tools/numbers/b0_dusus_guard.py --mutasyon   # MUTASYON KANITI (gölge ağaç)
  python3 tools/numbers/b0_dusus_guard.py --kare-diff REF.png YENI.png [--ters]
  python3 tools/numbers/b0_dusus_guard.py --kare-testi # yalnız kare motoru öz-testi

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import shutil
import struct
import sys
import tempfile
import zlib
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
ANAHTAR = "identityAmbienceLine"

# ── VAKUM TABANLARI ─────────────────────────────────────────────────────────
# 2026-08-22 ölçümü: 66 decl / 55 dosya · 178 worn site / 113 dosya · 114 UD
# okuması. Taban ~%85'e kondu: amaç sayıyı DONDURMAK değil, taramanın
# ÖLDÜĞÜNÜ (kök yanlış, glob boş, regex çürük) yeşil sanmayı imkânsız kılmak.
TABAN_DECL = 55
TABAN_DECL_DOSYA = 46
TABAN_SITE = 150
TABAN_SITE_DOSYA = 95
TABAN_UD = 95

# Bu dosyalar SEMBOLDÜR (satır değil): worn hattını okuyan yüzeyin dört ayrı
# bölgesi. Biri taramadan düşerse tarama daralmış demektir.
CAPA_DOSYALAR = (
    "Components/LFAGame/DoctrineAtmosphere.swift",
    "Components/MainTab/CustomTabBar.swift",
    "NewComponents/Activity/InstantComboView.swift",
    "NewComponents/Common/StarfieldBackdrop.swift",
)

RE_APPSTORAGE = re.compile(
    r'@AppStorage\(\s*"' + ANAHTAR + r'"\s*\)\s*'
    r'(?:@\w+\s*)*(?:private\s+|fileprivate\s+|internal\s+)?var\s+(\w+)\s*'
    r'(?::\s*String\s*)?=\s*"((?:[^"\\]|\\.)*)"'
)
RE_APPSTORAGE_HAM = re.compile(r'@AppStorage\(\s*"' + ANAHTAR + r'"\s*\)')
RE_UD_OKUMA = re.compile(r'string\(\s*forKey:\s*"' + ANAHTAR + r'"\s*\)')
RE_UD_VARSAYILAN = re.compile(
    r'string\(\s*forKey:\s*"' + ANAHTAR + r'"\s*\)\s*\?\?\s*"((?:[^"\\]|\\.)*)"'
)
RE_UD_BAGLAMA = re.compile(
    r'(?:let|var)\s+(\w+)\s*(?::\s*String\s*)?=\s*[^\n=]*?string\(\s*forKey:\s*"'
    + ANAHTAR + r'"\s*\)\s*\?\?\s*"'
)

RE_SITE = re.compile(r'IdentitySet\(rawValue:')

# Zincir: `?.accent`, `.opacity(…)`, `?.accentHex` … ardından `??`.
_ZINCIR = r'(?:\s*(?:\?\.|\.)\w+(?:\([^()]*(?:\([^()]*\)[^()]*)*\))?)*'
RE_INLINE_DUSUS = re.compile(r'^' + _ZINCIR + r'\s*\?\?\s*(.+?)(?=[,\n)\]}]|$)', re.S)
RE_MAP = re.compile(r'^' + _ZINCIR + r'\s*\.(?:map|flatMap)\s*[({]', re.S)
RE_NIL_KARSI = re.compile(
    r'^' + _ZINCIR + r'\s*(?:[!=]=\s*(?:nil|\.\w+|"[^"]*"|\w+))', re.S)
# `?.` zinciri + `??` YOK → B0'da nil AKAR. Çökme yok, doktrin sızmaz;
# düşüşü tüketici taşır (Swift tüketiciyi opsiyoneli açmaya ZORLAR).
RE_NIL_AKAR = re.compile(r'^' + _ZINCIR + r'', re.S)

# `if`/`guard` ile `let` ARASINA başka koşul girebilir (`if scoreFinal >= 100,`
# `let worn = …`) — bu desen kaynakta ONBİR yerde yaşıyor ve dar kalıp onları
# "çözülemedi" sayıyordu. `[^{};]` ile sınırlı: araya gövde açılışı girerse
# eşleşme kopar.
RE_ONEK_BRANCH = re.compile(r'\b(?:if|guard)\b[^{};]*?\b(?:var|let)\s+(\w+)\s*=\s*$')
RE_ONEK_BRANCH_KISA = re.compile(r'\b(?:if|guard)\b[^{};]*?\b(?:var|let)\s+$')
RE_ONEK_SWITCH = re.compile(r'\bswitch\s+$')
RE_ONEK_BAGLAMA = re.compile(
    r'(?:private\s+|fileprivate\s+|internal\s+)?(?:static\s+)?(?:var|let)\s+(\w+)\s*'
    r'(?::\s*([^={\n]+?)\s*)?(?:=|\{)\s*$'
)
RE_ONEK_DEVIR = re.compile(r'(?:(\w+(?:\.\w+)*)\s*\(|,)\s*(?:(\w+):\s*)?$')
RE_ONEK_RETURN = re.compile(r'\breturn\s+$')

# ── DEVİR DOĞRULAMASI: liste DEĞİL, ÖLÇÜM ──────────────────────────────────
# İlk taslakta elle bir "doğrulanmış devir" listesi vardı. O liste bir
# İDDİADIR: `SlashStyle.from`dan `case .none` silinse liste hâlâ "doğrulanmış"
# derdi ve nöbet yeşil kalırdı — aracın başarısızlığı başarısıyla aynı şekle
# sahip olurdu. Liste kaldırıldı; devir hedefi ŞU ANDA ölçülür:
#   (a) hedef tip `identityAmbienceLine`ı KENDİ okuyorsa → bu nöbet zaten onu
#       ayrıca ölçüyor (kendi kendini doğrulayan zincir), ya da
#       — `IdentitySet` alan bir parametrenin nil dalı hedefin dosyasında
#         okunabiliyorsa (`if let` / `??` / `case .none` / `default`).
# Hedef ağaçta hiç bulunamıyorsa (SwiftUI'ın kendi API'si vb.) opsiyonel
# oraya zaten gidemez; yine de sessiz geçmez, ihlal olarak basılır.
RE_NIL_DALI = re.compile(
    r'if\s+(?:var\s+)?let\s|guard\s+(?:var\s+)?let\s|\?\?|case\s+(?:\.none|nil)\b|default\s*:'
)

# `??` sağındaki ifade BUNLARDAN birini içeriyorsa nötr DEĞİLDİR: düşüş yine
# doktrinden türüyor demektir (4. sözleşme).
RE_DOKTRIN_TUREVI = re.compile(
    r'IdentitySet\s*[(.]|\bworn\w*\s*[?.]|\bidentityLine\w*\s*[?.]|'
    r'\bstandingLine\w*\s*[?.]|\bactiveWorn\s*[?.]'
)


# ═══════════════════════════════════════════════════════════════════════════
# STATİK TARAMA
# ═══════════════════════════════════════════════════════════════════════════

def yorumsuz(kod: str) -> str:
    """Yorumları BOŞLUKLA doldurur (uzunluk ve satır sayısı KORUNUR).

    🔴 NEDEN ŞART: ilk koşumda 173 'ihlal' çıktı ve ezici çoğunluğu YORUM
    metniydi — `/// worn kimlik + me.order == …` gibi satırlar `worn` adının
    kullanımı sanılıyordu. Ham metinde ad aramak, ölçüyü GÜRÜLTÜYLE doldurup
    gerçek ihlali görünmez yapar ([[feedback-ham-sayi-yaniltir]])."""
    cikti = list(kod)
    i, n = 0, len(kod)
    while i < n:
        c = kod[i]
        if c == '"':                        # string literali (yorum değil) atla
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == '\\' else 1
            i += 1
        elif kod.startswith("//", i):
            while i < n and kod[i] != "\n":
                cikti[i] = " "
                i += 1
        elif kod.startswith("/*", i):
            derinlik = 0
            while i < n:
                if kod.startswith("/*", i):
                    derinlik += 1
                    cikti[i] = cikti[i + 1] = " "
                    i += 2
                    continue
                if kod.startswith("*/", i):
                    derinlik -= 1
                    cikti[i] = cikti[i + 1] = " "
                    i += 2
                    if derinlik == 0:
                        break
                    continue
                if kod[i] != "\n":
                    cikti[i] = " "
                i += 1
        else:
            i += 1
    return "".join(cikti)


def _paren_kapat(kod: str, acilis: int) -> int:
    """`kod[acilis] == '('` → eşleşen ')' indeksi. Bulunamazsa -1."""
    derinlik = 0
    i = acilis
    n = len(kod)
    while i < n:
        c = kod[i]
        if c == '"':                      # string literali atla
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == '\\' else 1
        elif c == '(':
            derinlik += 1
        elif c == ')':
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def _kapali_blok(kod: str, acilis: int) -> int:
    """`{`/`(` konumundan eşleşen kapanışın indeksi (kabaca; string atlar)."""
    ac = kod[acilis]
    kapa = {'{': '}', '(': ')'}[ac]
    derinlik = 0
    i = acilis
    n = len(kod)
    while i < n:
        c = kod[i]
        if c == '"':
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == '\\' else 1
        elif c == ac:
            derinlik += 1
        elif c == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def _satir(kod: str, i: int) -> int:
    return kod.count("\n", 0, i) + 1


def _kapsam(kod: str, i: int, ust: bool = False) -> tuple[int, int]:
    """`i` indeksini SARAN en içteki `{ … }` bloğu. `ust=True` bir üst blok.

    🔴 NEDEN ŞART: taşınan adın kullanımları DOSYA GENELİNDE aranınca aynı
    addaki başka bir tipin özelliği (`var worn: IdentitySet? = nil`
    parametreleri üç ayrı struct'ta yaşıyor) ölçüye karışıyordu. Bir ad
    yalnız KENDİ kapsamında kullanılabilir; ölçü de orada durur."""
    derinlik = 0
    j = i - 1
    while j >= 0:
        c = kod[j]
        if c == '}':
            derinlik += 1
        elif c == '{':
            if derinlik == 0:
                if ust:
                    return _kapsam(kod, j, False)
                kapanis = _kapali_blok(kod, j)
                return j, (kapanis if kapanis > 0 else len(kod))
            derinlik -= 1
        j -= 1
    return 0, len(kod)


def _bag_konumlari(kod: str, ad: str) -> list[int]:
    """`ad`ın TÜM bağlanma noktaları: `let/var ad`, `if/guard let ad`,
    `case let ad`, fonksiyon parametresi `ad: Tip`. Bir kullanımın hangi
    bağlanmaya ait olduğu = kendinden ÖNCEKİ EN YAKIN bağlanma. Gölgeleme
    (`if let worn = worn`) bu kuralla kendiliğinden doğru ayrışır."""
    kalip = re.compile(
        r'(?:\b(?:if|guard|while)\s+(?:var\s+|let\s+))?\b(?:var|let|case)\s+'
        + re.escape(ad) + r'\b'
        r'|\(\s*(?:\w+\s+)?' + re.escape(ad) + r'\s*:\s*[\w<>\[\].?]+'
        r'|,\s*(?:\w+\s+)?' + re.escape(ad) + r'\s*:\s*[\w<>\[\].?]+\s*[,)]'
    )
    return [m.start() for m in kalip.finditer(kod)]


def _onek(kod: str, i: int) -> str:
    """Sitenin ÖNÜNDEKİ bağlam — satır sonları BOŞLUĞA çevrilir.

    🔴 TEK SATIR YETMİYOR: Swift'te bağlam çoğu kez üstteki satırdadır —
    `if lfaStore.rawCombo != "0",` / `let worn = IdentitySet(…)` ya da
    `FocusChamberEnvironment(` / `worn: IdentitySet(…)`. Yalnız kendi
    satırına bakan sınıflandırıcı bu iki deseni "çözülemedi" sayıyordu
    (ilk koşumda 12 sahte ihlal). Kalıplar `$` ile çapalı olduğu için geniş
    pencere yanlış eşleşme ÜRETMEZ, yalnız kör noktayı kapatır."""
    bas = max(0, i - 240)
    bas = kod.find("\n", bas) + 1 if kod.find("\n", bas) != -1 and bas else bas
    return re.sub(r'\s+', ' ', kod[bas:i])


def worn_adlari(kod: str) -> tuple[set[str], list[tuple[str, str]]]:
    """Dosyadaki worn-kaynak adları + (ad, varsayılan) çiftleri."""
    ciftler = [(m.group(1), m.group(2)) for m in RE_APPSTORAGE.finditer(kod)]
    adlar = {a for a, _ in ciftler}
    adlar |= {m.group(1) for m in RE_UD_BAGLAMA.finditer(kod)}
    return adlar, ciftler


def _worn_arg(arg: str, adlar: set[str]) -> bool:
    if ANAHTAR in arg:
        return True
    return any(re.search(r'\b' + re.escape(a) + r'\b', arg) for a in adlar)


def _dusus_sinifla(kod: str, bas: int, son: int, ihlaller: list, yer: str):
    """Bir sitenin (ya da taşınan bir adın) nil dalını sınıflandırır.

    Dönüş: (tur, ayrinti). `tur == "TASINDI"` ise ayrinti taşınacak addır."""
    sonrasi = kod[son:son + 400]

    m = RE_INLINE_DUSUS.match(sonrasi)
    if m:
        return "INLINE", m.group(1).strip()

    onek = _onek(kod, bas)

    if RE_ONEK_BRANCH.search(onek) or RE_ONEK_BRANCH_KISA.search(onek):
        return "DAL", "if/guard let"

    if RE_ONEK_SWITCH.search(onek):
        _switch_incele(kod, son, yer, ihlaller)
        return "SWITCH", "B0 dalı açıldı"

    if RE_MAP.match(sonrasi):
        # `.map { … }` sonrası `??` aranır: kapanıştan sonraki 120 karakter.
        acilis = son + sonrasi.index("{") if "{" in sonrasi[:80] else -1
        if acilis > 0:
            kapanis = _kapali_blok(kod, acilis)
            if kapanis > 0 and re.match(r'\s*\?\?\s*(.+?)(?=[,\n)\]}]|$)', kod[kapanis + 1:kapanis + 200], re.S):
                fb = re.match(r'\s*\?\?\s*(.+?)(?=[,\n)\]}]|$)', kod[kapanis + 1:kapanis + 200], re.S)
                return "INLINE", fb.group(1).strip()
        return "MAP", "map/flatMap"

    if RE_NIL_KARSI.match(sonrasi):
        return "DAL", "!= nil / == case"

    m = RE_ONEK_DEVIR.search(onek)
    if m and (m.group(1) or onek.rstrip().endswith((",", ":"))):
        return "DEVIR_YEREL", (m.group(1) or "(argüman)", m.group(2))

    m = RE_ONEK_BAGLAMA.search(onek)
    if m:
        return "TASINDI", _tasima(kod, bas, m.group(1), onek)

    if RE_ONEK_RETURN.search(onek):
        # `return IdentitySet(…)` → çevreleyen HESAPLANAN ÖZELLİĞİN adına taşı.
        onceki = kod[max(0, bas - 900):bas]
        adaylar = list(re.finditer(
            r'(?:private\s+|fileprivate\s+|internal\s+)?(?:static\s+)?var\s+'
            r'(\w+)\s*:\s*([^={\n]+?)\s*\{', onceki))
        if adaylar:
            return "TASINDI", _tasima(kod, bas, adaylar[-1].group(1), "var {")

    m = RE_NIL_AKAR.match(sonrasi)
    if m and "?." in m.group(0):
        # `worn?.title` — B0'da nil AKAR (çökme yok, doktrin sızmaz). Bu da
        # açık bir düşüştür: Swift tüketiciyi opsiyoneli açmaya ZORLAR. Ayrı
        # sınıf olarak SAYILIR ki "kaç site nötr renge, kaç site nil'e düşüyor"
        # tek bakışta okunsun — [[feedback-var-olmak-anlamli-degil]].
        return "NIL_AKAR", m.group(0).strip()[:40]

    return "COZULMEDI", onek.strip()[-70:]


def _tasima(kod: str, bas: int, ad: str, onek: str):
    """Taşınan adın (ad, bağlanma konumu, kapsam) üçlüsü.

    Hesaplanan özellik (`var x: T? { … }`) adı ÜST kapsamda yaşar; yerel
    `let x = …` bağlanması ise kendi bloğunda. Kapsamı yanlış seçmek ölçüyü
    ya kör eder ya da başka tipin aynı adlı alanını bu siteye yazar."""
    hesaplanan = onek.rstrip().endswith("{")
    kapsam = _kapsam(kod, bas, ust=hesaplanan)
    bagi = max([b for b in _bag_konumlari(kod, ad) if b < bas], default=bas)
    return ad, bagi, kapsam


def tip_indeksi(dosyalar) -> dict:
    """`tip adı → O TİPİN GÖVDESİ`. Devir hedefinin B0 dalını OKUYABİLMEK için.

    🔴 GÖVDE, DOSYA DEĞİL: ilk sürüm tipin adını tüm DOSYAYA bağlıyordu. O
    hâlde nil'e doktrin çizen bir bileşen, aynı dosyada BAŞKA bir tip
    `identityAmbienceLine` okuduğu için "doğrulanmış" sayılırdı — kanıt
    komşunun kanıtı olurdu. Gövde sınırı bunu keser."""
    indeks: dict[str, str] = {}
    for p in dosyalar:
        try:
            kod = p.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        for m in re.finditer(r'\b(?:struct|class|enum|extension|protocol)\s+(\w+)', kod):
            acilis = kod.find("{", m.end())
            if acilis < 0:
                continue
            kapanis = _kapali_blok(kod, acilis)
            govde = kod[acilis:kapanis if kapanis > 0 else len(kod)]
            indeks[m.group(1)] = indeks.get(m.group(1), "") + govde
    return indeks


def _ad_kullanimlari(kod: str, tasima, ihlaller: list, dosya: str,
                     kuyruk: list, gorulen: set, derinlik: int, sayac: dict,
                     indeks: dict):
    """Taşınan bir adın KENDİ KAPSAMINDAKİ her kullanımını sınıflandırır.

    'Bir yerde `??` var' YETMEZ: bir dosyada bir kullanım korunup beşi
    korunmamış olabilir; nöbet HER kullanımı ayrı ölçer."""
    ad, bagi, (k_bas, k_son) = tasima
    baglar = _bag_konumlari(kod, ad)
    for m in re.finditer(r'\b' + re.escape(ad) + r'\b', kod[k_bas:k_son]):
        i = k_bas + m.start()
        son = k_bas + m.end()
        # Bu kullanım HANGİ bağlanmaya ait? En yakın önceki bağlanma bizimki
        # değilse başka bir binding'in (çoğu kez `if let ad` ile AÇILMIŞ,
        # artık opsiyonel olmayan) adıdır — bu ölçünün konusu değildir.
        onceki_bag = max([b for b in baglar if b <= i], default=None)
        if onceki_bag is not None and onceki_bag != bagi and onceki_bag != i:
            continue
        if onceki_bag == i:
            continue                      # bildirimin kendisi
        onek = _onek(kod, i)
        if re.search(r'(?:var|let|case|func)\s+$', onek):
            continue
        if re.search(r'[\w\)\]\?]\s*\??\.\s*$', onek) and not onek.rstrip().endswith("self."):
            continue                      # `x.ad` / `x?.ad` — başka bir ifadenin ÜYESİ
        if re.match(r'\s*:', kod[son:son + 2]):
            continue                      # `ad: ad` — soldaki ETİKET
        tur, ayrinti = _dusus_sinifla(kod, i, son, ihlaller, f"{dosya}:{_satir(kod, i)}")
        sayac[tur] = sayac.get(tur, 0) + 1
        if tur == "INLINE":
            _nötr_mu(ayrinti, ihlaller, f"{dosya}:{_satir(kod, i)}")
        elif tur == "TASINDI":
            if derinlik < 3 and ayrinti[0] not in gorulen:
                gorulen.add(ayrinti[0])
                kuyruk.append((ayrinti, derinlik + 1))
        elif tur == "DEVIR_YEREL":
            cagrilan, etiket = ayrinti
            _devir_coz(kod, cagrilan, etiket, ihlaller, dosya, _satir(kod, i),
                       kuyruk, gorulen, derinlik, indeks)
        elif tur == "COZULMEDI":
            ihlaller.append(
                f"{dosya}:{_satir(kod, i)}: `{ad}` (worn hattından taşınan "
                f"opsiyonel) burada AÇIK bir nil dalı olmadan kullanılıyor — "
                f"B0'da ne çizildiği okunamıyor. Bağlam: …{ayrinti}"
            )


def _devir_coz(kod, cagrilan, etiket, ihlaller, dosya, satir, kuyruk, gorulen,
               derinlik, indeks=None):
    """Worn opsiyoneli bir çağrıya argüman olarak gidiyor: hedefin B0 dalı
    OKUNUR (elle liste yok — bkz. RE_NIL_DALI başlığı)."""
    tip = cagrilan.split(".")[0]
    if indeks and tip in indeks:
        hedef = indeks[tip]
        if ANAHTAR in hedef:
            return            # hedef kaynağı KENDİ okuyor → bu nöbet onu ölçüyor
        if re.search(r'IdentitySet\?', hedef) and RE_NIL_DALI.search(hedef):
            return            # opsiyonel parametrenin nil dalı hedefte YAZILI
        ihlaller.append(
            f"{dosya}:{satir}: worn opsiyoneli `{cagrilan}` hedefine gidiyor "
            f"ama o hedefin kaynağında B0 dalı OKUNAMADI (ne "
            f"`{ANAHTAR}` okuyor ne de nil dalı yazılı). Nil'e ne çizdiği "
            f"bilinmeden 'nötr' denemez."
        )
        return
    if etiket:
        # Aynı dosyadaki bir tipin OPSİYONEL saklı alanına gidiyorsa
        # (`CustomTabBar` → nested `TabItem.wornAccent: Color?` deseni), o
        # alanın kendi kullanımları taşıma kuyruğuna alınır: devir zinciri
        # burada kesilmez, ÖLÇÜLMEYE DEVAM EDER.
        m = re.search(r'(?:let|var)\s+' + re.escape(etiket) + r'\s*:\s*[\w<>\[\].]+\?', kod)
        if m:
            if derinlik < 3 and etiket not in gorulen:
                gorulen.add(etiket)
                kuyruk.append(((etiket, m.start(), _kapsam(kod, m.start())),
                               derinlik + 1))
            return
    if cagrilan != "(argüman)" and re.search(
            r'\b(?:struct|class|enum|func)\s+' + re.escape(tip) + r'\b', kod):
        return  # aynı dosyada tanımlı; alanları bu dosyada zaten taranıyor
    ihlaller.append(
        f"{dosya}:{satir}: worn opsiyoneli `{cagrilan}` çağrısına veriliyor ama "
        f"o hedef kaynak ağacında BULUNAMADI — nil'e ne çizdiği okunamıyor."
    )


DOKTRIN_ETIKETLERI = ("bushido", "tempest", "tetsu")


def _switch_incele(kod: str, son: int, yer: str, ihlaller: list) -> bool:
    """Worn hattı üzerindeki bir `switch`in B0 dalını AÇAR ve NE ÇİZDİĞİNİ
    doktrin dallarıyla KARŞILAŞTIRIR.

    🔴 `default`ın VAR OLMASI yetmez ([[feedback-var-olmak-anlamli-degil]]):
    `default: return .dojo` da bir default'tır ve kuşanmamış oyuncuya
    BUSHIDŌ'nun atmosferini verir. Kusur derlenir, uyarı vermez ve
    EKRAN GÖRÜNTÜSÜNDE DE GÖRÜNMEZ — AmbienceManager örneğinde çıktı SESTİR.
    Bu yüzden ölçü: B0 dalının gövdesi hiçbir doktrin dalının gövdesiyle
    AYNI olamaz."""
    acilis = kod.find("{", son)
    if acilis < 0 or acilis - son > 40:
        return False
    kapanis = _kapali_blok(kod, acilis)
    if kapanis < 0:
        return False
    blok = kod[acilis + 1:kapanis]
    etiketler = list(re.finditer(r'(?m)^\s*(case\s+[^:\n]+|default)\s*:', blok))
    if not etiketler:
        return False
    govdeler: dict[str, str] = {}
    for n, m in enumerate(etiketler):
        bit = etiketler[n + 1].start() if n + 1 < len(etiketler) else len(blok)
        govdeler[m.group(1).strip()] = re.sub(r'\s+', ' ', blok[m.end():bit]).strip()

    b0_etiket = next(
        (e for e in govdeler
         if e == "default" or re.search(r'\bcase\s+(?:\.none|nil)\b', e)), None)
    if b0_etiket is None:
        ihlaller.append(
            f"{yer}: worn hattı üzerinde `switch` var ama B0 dalı YOK "
            f"(`default` / `case .none`) — kuşanmamış oyuncuda hiçbir dal "
            f"eşleşmez.")
        return True
    b0_govde = govdeler[b0_etiket]
    for etiket, govde in govdeler.items():
        if etiket == b0_etiket or not govde:
            continue
        if any(d in etiket.lower() for d in DOKTRIN_ETIKETLERI) and govde == b0_govde:
            ihlaller.append(
                f"{yer}: B0 dalı (`{b0_etiket}`) ile doktrin dalı (`{etiket}`) "
                f"AYNI şeyi veriyor → `{govde[:60]}`. Kuşanmamış oyuncu o "
                f"doktrini giymiş olur; 'nötr' iddiası burada ölür."
            )
            return True
    return True


def _nötr_mu(fallback: str, ihlaller: list, yer: str):
    if RE_DOKTRIN_TUREVI.search(fallback):
        ihlaller.append(
            f"{yer}: B0 düşüşü NÖTR DEĞİL — `?? {fallback}` yine "
            f"IdentitySet'ten türüyor. Kuşanmamış oyuncuya 'nötr' diye BAŞKA "
            f"bir doktrin giydirilir."
        )


def tara(kok: Path) -> tuple[list[str], dict]:
    kaynak = kok / "CryptoHighway"
    ihlaller: list[str] = []
    ist = {
        "dosya": 0, "decl": 0, "decl_dosya": 0, "ud": 0, "ud_varsayilan": 0,
        "site_ham": 0, "site_worn": 0, "site_dosya": 0, "zorla": 0,
        "yorumdaki": 0, "ham_okuma": 0,
        "tur": {}, "capa": [],
    }
    if not kaynak.is_dir():
        return [f"kaynak dizin YOK: {kaynak}"], ist

    dosyalar = sorted(kaynak.rglob("*.swift"))
    ist["dosya"] = len(dosyalar)
    decl_dosyalari, site_dosyalari = set(), set()
    indeks = tip_indeksi(dosyalar)

    for p in dosyalar:
        ham = p.read_text(encoding="utf-8", errors="replace")
        if ANAHTAR not in ham and "IdentitySet(rawValue:" not in ham:
            continue
        kod = yorumsuz(ham)
        rel = str(p.relative_to(kaynak))
        # Yorumdaki site GERÇEK site değildir. Çıplak `grep` onu SAYAR; bu
        # nöbet saymaz. Fark BASILIR — yoksa bir sonraki tur iki sayıyı
        # karşılaştırıp nöbetin "eksik taradığını" sanır.
        ist["yorumdaki"] += (ham.count("IdentitySet(rawValue:")
                             - kod.count("IdentitySet(rawValue:"))

        # ── 1. KAYNAK BOŞ DOĞAR ──────────────────────────────────────────
        adlar, ciftler = worn_adlari(kod)
        ham_decl = len(RE_APPSTORAGE_HAM.findall(kod))
        ist["decl"] += ham_decl
        if ham_decl:
            decl_dosyalari.add(rel)
        if len(ciftler) != ham_decl:
            ihlaller.append(
                f"{rel}: `@AppStorage(\"{ANAHTAR}\")` {ham_decl} kez geçiyor ama "
                f"{len(ciftler)} tanesinin varsayılanı AYRIŞTIRILAMADI. "
                f"Ayrıştırılamayan bildirim ölçülmemiş bildirimdir — bu nöbet "
                f"onu sessizce yeşile yazmaz."
            )
        for ad, varsayilan in ciftler:
            if varsayilan != "":
                ihlaller.append(
                    f"{rel}: `@AppStorage(\"{ANAHTAR}\") var {ad} = \"{varsayilan}\"` "
                    f"— B0 KAYNAĞI BOŞ DOĞMUYOR. Hiç doktrin kuşanmamış oyuncu bu "
                    f"yüzeyde \"{varsayilan}\" giymiş görünür; nötr hâl orada ölür."
                )
        for m in RE_UD_VARSAYILAN.finditer(kod):
            ist["ud_varsayilan"] += 1
            if m.group(1) != "":
                ihlaller.append(
                    f"{rel}:{_satir(kod, m.start())}: "
                    f"`string(forKey: \"{ANAHTAR}\") ?? \"{m.group(1)}\"` — imperatif "
                    f"okuma boş doğmuyor; B0 bu satırda doktrin giyer."
                )
        ist["ud"] += len(RE_UD_OKUMA.findall(kod))

        # ── 3b. `IdentitySet`E UĞRAMAYAN OKUMALAR ────────────────────────
        # 🔴 KÖR NOKTA: nöbetin ilk hâli yalnız `IdentitySet(rawValue:)`
        # sitelerini ölçüyordu. `AmbienceManager.resolved` anahtarı HAM STRING
        # olarak switch'liyor ve B0'ı `default: return .lfa` ile karşılıyor —
        # o dal `.dojo` olsaydı kuşanmamış oyuncu BUSHIDŌ'nun ambiyansını
        # duyardı ve HİÇBİR EKRAN GÖRÜNTÜSÜ bunu göstermezdi. Ölçü kapsamı
        # `IdentitySet` değil, ANAHTARIN KENDİSİ olmalı.
        for m in RE_UD_OKUMA.finditer(kod):
            son_i = m.end()
            if re.match(r'\s*\?\?\s*"', kod[son_i:son_i + 12]):
                continue                       # `?? ""` → 1. sözleşme ölçtü
            if "IdentitySet(rawValue:" in kod[max(0, m.start() - 80):m.start()]:
                continue                       # site argümanı → 3. sözleşme ölçtü
            ist["ham_okuma"] += 1
            # `string(forKey:)` eşleşmesi ALICI ZİNCİRİNİN ortasında başlar
            # (`UserDefaults.standard.` önde kalır) — bağlam kalıpları `$` ile
            # çapalı olduğu için zincir soyulmadan hiçbiri eşleşmez ve dört
            # sağlam site "çözülemedi" görünür. Zinciri soy, İFADENİN başına bak.
            onek_i = re.sub(r'[\w\.\(\)\[\]]*$', '', _onek(kod, m.start()))
            yer_i = f"{rel}:{_satir(kod, m.start())}"
            if RE_ONEK_SWITCH.search(onek_i):
                _switch_incele(kod, son_i, yer_i, ihlaller)
            elif RE_ONEK_BAGLAMA.search(onek_i) or RE_ONEK_BRANCH.search(onek_i):
                pass                           # `String?` bağlanıyor; B0 → nil
            else:
                ihlaller.append(
                    f"{yer_i}: `{ANAHTAR}` HAM okunuyor ({onek_i.strip()[-50:]}…) "
                    f"ama B0 dalı çözülemedi. Anahtarı IdentitySet'e uğramadan "
                    f"kullanan her yol kendi nötr hâlini YAZMALI."
                )

        # ── 2+3+4. SİTELER ───────────────────────────────────────────────
        kuyruk: list[tuple[str, int]] = []
        gorulen: set[str] = set()
        for m in RE_SITE.finditer(kod):
            ist["site_ham"] += 1
            acilis = kod.index("(", m.start())
            kapanis = _paren_kapat(kod, acilis)
            if kapanis < 0:
                ihlaller.append(f"{rel}:{_satir(kod, m.start())}: "
                                f"`IdentitySet(rawValue:` parantezi kapanmıyor — "
                                f"ayrıştırma çöktü, sessiz yeşil YOK.")
                continue
            arg = kod[acilis + 1:kapanis]
            if not _worn_arg(arg, adlar):
                continue  # order/rank gibi başka bir rawValue kaynağı
            ist["site_worn"] += 1
            site_dosyalari.add(rel)
            if kod[kapanis + 1:kapanis + 2] == "!":
                ist["zorla"] += 1
                ihlaller.append(
                    f"{rel}:{_satir(kod, m.start())}: `IdentitySet(rawValue: …)!` "
                    f"— ZORLA AÇMA. B0'da rawValue \"\" olur, init nil döner ve "
                    f"uygulama kuşanmamış oyuncuda ÇÖKER."
                )
                continue
            tur, ayrinti = _dusus_sinifla(kod, m.start(), kapanis + 1, ihlaller,
                                          f"{rel}:{_satir(kod, m.start())}")
            ist["tur"][tur] = ist["tur"].get(tur, 0) + 1
            if tur == "INLINE":
                _nötr_mu(ayrinti, ihlaller, f"{rel}:{_satir(kod, m.start())}")
            elif tur == "TASINDI":
                if ayrinti[0] not in gorulen:
                    gorulen.add(ayrinti[0])
                    kuyruk.append((ayrinti, 1))
            elif tur == "DEVIR_YEREL":
                cagrilan, etiket = ayrinti
                _devir_coz(kod, cagrilan, etiket, ihlaller, rel,
                           _satir(kod, m.start()), kuyruk, gorulen, 1, indeks)
            elif tur == "COZULMEDI":
                ihlaller.append(
                    f"{rel}:{_satir(kod, m.start())}: worn hattı okunuyor ama nil "
                    f"dalı ÇÖZÜLEMEDİ — B0'da bu sitenin ne çizdiği okunamıyor. "
                    f"Bağlam: …{ayrinti}"
                )

        while kuyruk:
            tasima, derinlik = kuyruk.pop(0)
            _ad_kullanimlari(kod, tasima, ihlaller, rel, kuyruk, gorulen,
                             derinlik, ist["tur"], indeks)

    ist["decl_dosya"] = len(decl_dosyalari)
    ist["site_dosya"] = len(site_dosyalari)
    ist["capa"] = [c for c in CAPA_DOSYALAR if c in site_dosyalari]

    # ── 5. VAKUM KORUMASI ───────────────────────────────────────────────
    if ist["decl"] < TABAN_DECL or ist["decl_dosya"] < TABAN_DECL_DOSYA:
        ihlaller.append(
            f"VAKUM: `@AppStorage(\"{ANAHTAR}\")` {ist['decl']} isabet / "
            f"{ist['decl_dosya']} dosya — taban {TABAN_DECL}/{TABAN_DECL_DOSYA}. "
            f"Tarama daralmış ya da ölmüş; 'ihlal yok' bu hâlde KANIT DEĞİLDİR."
        )
    if ist["site_worn"] < TABAN_SITE or ist["site_dosya"] < TABAN_SITE_DOSYA:
        ihlaller.append(
            f"VAKUM: worn `IdentitySet(rawValue:)` sitesi {ist['site_worn']} / "
            f"{ist['site_dosya']} dosya — taban {TABAN_SITE}/{TABAN_SITE_DOSYA}."
        )
    if ist["ud"] < TABAN_UD:
        ihlaller.append(
            f"VAKUM: `string(forKey: \"{ANAHTAR}\")` okuması {ist['ud']} — "
            f"taban {TABAN_UD}."
        )
    eksik_capa = [c for c in CAPA_DOSYALAR if c not in site_dosyalari]
    if eksik_capa:
        ihlaller.append(
            "VAKUM: çapa dosyaları taramaya girmedi → " + ", ".join(eksik_capa)
            + " (bu dosyalar worn hattını OKUR; görünmüyorlarsa tarama daralmış)."
        )
    return ihlaller, ist


# ═══════════════════════════════════════════════════════════════════════════
# KARE MOTORU — B0 karesi ile DONDURULMUŞ referansın piksel karşılaştırması
# ═══════════════════════════════════════════════════════════════════════════
# Neden burada: `sim-probe.sh` kareyi ÇEKER, kararı VERMEZ. Karar bir eşiktir
# ve eşik test edilebilir olmalıdır. Simülatör gerektiren bir kapı hiç
# koşulmaz; bu motor sentetik PNG'lerle her nöbet turunda sınanır.

KANAL_ESIK = 2          # 2/255 altı fark = kodlayıcı gürültüsü
ORAN_ESIK = 0.001       # değişen piksel oranı > %0,1 → RET


class KareHatasi(Exception):
    pass


def png_oku(yol: Path) -> tuple[int, int, int, bytes]:
    """Saf-Python PNG çözücü → (genişlik, yükseklik, kanal, piksel baytları).

    PIL yok (bağımlılık eklenmedi). DESTEKLENMEYEN biçim SESSİZCE GEÇMEZ:
    exception atar, çağıran RET verir — aracın başarısızlığı başarısına
    benzemesin diye."""
    ham = yol.read_bytes()
    if ham[:8] != b"\x89PNG\r\n\x1a\n":
        raise KareHatasi(f"{yol.name}: PNG imzası yok")
    i = 8
    idat = bytearray()
    en = boy = derinlik = renk = None
    while i + 8 <= len(ham):
        uzunluk = struct.unpack(">I", ham[i:i + 4])[0]
        tip = ham[i + 4:i + 8]
        veri = ham[i + 8:i + 8 + uzunluk]
        if tip == b"IHDR":
            en, boy, derinlik, renk, _, _, interlace = struct.unpack(">IIBBBBB", veri)
            if derinlik != 8:
                raise KareHatasi(f"{yol.name}: bit derinliği {derinlik} (yalnız 8 destekli)")
            if renk not in (0, 2, 4, 6):
                raise KareHatasi(f"{yol.name}: renk tipi {renk} (palet/16-bit desteklenmiyor)")
            if interlace:
                raise KareHatasi(f"{yol.name}: interlace PNG desteklenmiyor")
        elif tip == b"IDAT":
            idat += veri
        elif tip == b"IEND":
            break
        i += 12 + uzunluk
    if en is None:
        raise KareHatasi(f"{yol.name}: IHDR yok")
    if not idat:
        raise KareHatasi(f"{yol.name}: IDAT yok (boş kare)")

    kanal = {0: 1, 2: 3, 4: 2, 6: 4}[renk]
    satir_bayt = en * kanal
    acilmis = zlib.decompress(bytes(idat))
    beklenen = (satir_bayt + 1) * boy
    if len(acilmis) != beklenen:
        raise KareHatasi(f"{yol.name}: veri {len(acilmis)} bayt, beklenen {beklenen}")

    cikti = bytearray(satir_bayt * boy)
    onceki = bytearray(satir_bayt)
    p = 0
    for y in range(boy):
        filtre = acilmis[p]
        p += 1
        satir = bytearray(acilmis[p:p + satir_bayt])
        p += satir_bayt
        if filtre == 1:
            for x in range(kanal, satir_bayt):
                satir[x] = (satir[x] + satir[x - kanal]) & 0xFF
        elif filtre == 2:
            for x in range(satir_bayt):
                satir[x] = (satir[x] + onceki[x]) & 0xFF
        elif filtre == 3:
            for x in range(satir_bayt):
                sol = satir[x - kanal] if x >= kanal else 0
                satir[x] = (satir[x] + ((sol + onceki[x]) >> 1)) & 0xFF
        elif filtre == 4:
            for x in range(satir_bayt):
                a = satir[x - kanal] if x >= kanal else 0
                b = onceki[x]
                c = onceki[x - kanal] if x >= kanal else 0
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                satir[x] = (satir[x] + pr) & 0xFF
        elif filtre != 0:
            raise KareHatasi(f"{yol.name}: bilinmeyen filtre {filtre}")
        cikti[y * satir_bayt:(y + 1) * satir_bayt] = satir
        onceki = satir
    return en, boy, kanal, bytes(cikti)


def png_yaz(yol: Path, en: int, boy: int, piksel: bytes, kanal: int = 3,
            filtre: int = 0) -> None:
    """Sentetik test kareleri için minimal PNG kodlayıcı.

    `filtre` parametresi ÖLÇÜM İÇİN var: simülatör kareleri satır başına
    UYARLAMALI filtre (Sub/Up/Average/Paeth) kullanır. Kodlayıcı yalnız
    filtre 0 üretebilseydi öz-test çözücünün 1-4 yollarına HİÇ dokunmaz,
    Paeth'i bozuk bir çözücü sentetik testte YEŞİL kalır ve gerçek karede
    çöpe dönerdi — kapı kendi kurulumunu ölçmüş olurdu."""
    ham = bytearray()
    satir_bayt = en * kanal
    onceki = bytearray(satir_bayt)
    for y in range(boy):
        satir = piksel[y * satir_bayt:(y + 1) * satir_bayt]
        ham.append(filtre)
        if filtre == 0:
            ham += satir
        else:
            for x in range(satir_bayt):
                a = satir[x - kanal] if x >= kanal else 0
                b = onceki[x]
                c = onceki[x - kanal] if x >= kanal else 0
                if filtre == 1:
                    t = a
                elif filtre == 2:
                    t = b
                elif filtre == 3:
                    t = (a + b) >> 1
                else:
                    pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                    t = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                ham.append((satir[x] - t) & 0xFF)
        onceki = bytearray(satir)

    def chunk(tip: bytes, veri: bytes) -> bytes:
        return (struct.pack(">I", len(veri)) + tip + veri
                + struct.pack(">I", zlib.crc32(tip + veri) & 0xFFFFFFFF))

    renk = {1: 0, 3: 2, 4: 6}[kanal]
    yol.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", en, boy, 8, renk, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(bytes(ham), 6))
        + chunk(b"IEND", b"")
    )


def kare_farki(a: Path, b: Path) -> tuple[float, int, int]:
    """(değişen oran, değişen piksel, toplam piksel). Boyut uyuşmazsa 1.0."""
    en1, boy1, k1, p1 = png_oku(a)
    en2, boy2, k2, p2 = png_oku(b)
    if (en1, boy1) != (en2, boy2):
        raise KareHatasi(
            f"kare boyutları farklı: {en1}x{boy1} vs {en2}x{boy2} — "
            f"aynı rota değil ya da cihaz/ölçek değişmiş."
        )
    if k1 != k2:
        raise KareHatasi(f"kanal sayıları farklı: {k1} vs {k2}")
    toplam = en1 * boy1
    degisen = 0
    for i in range(0, len(p1), k1):
        for c in range(min(k1, 3)):        # alfa kanalı karşılaştırmaya girmez
            if abs(p1[i + c] - p2[i + c]) > KANAL_ESIK:
                degisen += 1
                break
    return degisen / toplam, degisen, toplam


def kare_diff_komutu(ref: Path, yeni: Path, ters: bool) -> int:
    try:
        oran, degisen, toplam = kare_farki(ref, yeni)
    except KareHatasi as e:
        print(f"🔴 KARE RET — {e}")
        return 1
    except OSError as e:
        # Eksik/okunamayan kare "fark yok" DEĞİLDİR.
        print(f"🔴 KARE RET — kare okunamadı: {e}")
        return 1
    except (zlib.error, struct.error) as e:
        print(f"🔴 KARE RET — kare çözülemedi: {e}")
        return 1
    yuzde = oran * 100
    if ters:
        # VAKUM KAPISI: kuşanmış kare B0 karesinden FARKLI olmalı. Aynıysa
        # doktrin hiç uygulanmamıştır ve "B0 referansa eşit" iddiası
        # BOŞLUKTA doğrulanmış olur (aracın başarısızlığı = başarısı).
        if oran <= ORAN_ESIK:
            print(f"🔴 KARE RET (ters) — iki kare AYNI ({yuzde:.4f}% ≤ "
                  f"{ORAN_ESIK * 100:.2f}%). Kuşanma karesi B0'dan ayrışmıyor: "
                  f"argüman uygulanmamış, ölçüm BOŞLUKTA.")
            return 1
        print(f"✅ KARE AYRIŞIYOR — {degisen}/{toplam} piksel ({yuzde:.4f}%)")
        return 0
    if oran > ORAN_ESIK:
        print(f"🔴 KARE RET — B0 referanstan SAPMIŞ: {degisen}/{toplam} piksel "
              f"({yuzde:.4f}% > {ORAN_ESIK * 100:.2f}%). Kuşanmamış hâl artık "
              f"dondurulmuş nötr kare değil.")
        return 1
    print(f"✅ KARE NÖTR — {degisen}/{toplam} piksel ({yuzde:.4f}% ≤ "
          f"{ORAN_ESIK * 100:.2f}%)")
    return 0


def kare_motoru_testi(sessiz: bool = True) -> list[str]:
    """Sentetik kare çiftleriyle karar mantığının MUTASYON testi.

    Her vaka eşiğin bir kenarını zorlar; motor bozulursa (eşik kayarsa,
    karşılaştırma boş dönerse) buradan KIRMIZI çıkar — simülatör beklemeden."""
    hatalar: list[str] = []
    EN, BOY = 200, 100          # 20.000 piksel → %0,1 = 20 piksel
    # Kanal 0 tavanı 199: +40 bile TAŞMAZ. (İlk sürümde `& 0xFF` ile sarılıyordu
    # ve 255+2 → 1 farkı 254 çıkıyordu; "Δ2 gürültüsü" vakası bu yüzden sahte
    # KIRMIZI verdi. Test verisi de bir ölçüm aracıdır, o da doğrulanır.)
    taban = bytearray()
    for y in range(BOY):
        for x in range(EN):
            taban += bytes(((x * 7) % 200, (y * 11) % 256, 60))

    def varyant(sayi: int, delta: int) -> bytes:
        v = bytearray(taban)
        for n in range(sayi):
            v[n * 3] = min(255, v[n * 3] + delta)
        return bytes(v)

    with tempfile.TemporaryDirectory() as td:
        d = Path(td)
        a = d / "a.png"
        png_yaz(a, EN, BOY, bytes(taban))

        # ── ÇÖZÜCÜ: BEŞ FİLTRE YOLUNUN DA DOĞRULUĞU ─────────────────────
        # Aynı görüntü beş ayrı filtreyle kodlanır; hepsi AYNI piksellere
        # çözülmeli. Gerçek simülatör karesi uyarlamalı filtre kullanır —
        # yalnız filtre 0 ile test etmek çözücünün asıl yollarını hiç
        # koşmamaktı (aracın başarısızlığı başarısıyla aynı şekle sahip).
        for f in range(5):
            fp = d / f"filtre{f}.png"
            png_yaz(fp, EN, BOY, bytes(taban), filtre=f)
            try:
                fe, fb, fk, fpix = png_oku(fp)
            except (KareHatasi, zlib.error) as e:
                hatalar.append(f"çözücü filtre {f}: okunamadı ({e})")
                continue
            if (fe, fb, fk) != (EN, BOY, 3) or fpix != bytes(taban):
                hatalar.append(
                    f"çözücü filtre {f}: çözülen piksel kaynakla EŞLEŞMİYOR "
                    f"— gerçek simülatör karesi bu yoldan geçer.")

        vakalar = [
            ("birebir aynı", bytes(taban), False),
            ("10 piksel Δ40 (%0,05 — eşik altı)", varyant(10, 40), False),
            ("100 piksel Δ40 (%0,5 — eşik üstü)", varyant(100, 40), True),
            ("TÜM piksel Δ2 (kodlayıcı gürültüsü)", varyant(EN * BOY, 2), False),
            ("TÜM piksel Δ3 (gürültü eşiğinin bir üstü)", varyant(EN * BOY, 3), True),
        ]
        for ad, veri, ret_bekleniyor in vakalar:
            b = d / "b.png"
            png_yaz(b, EN, BOY, veri)
            try:
                oran, _, _ = kare_farki(a, b)
                ret = oran > ORAN_ESIK
            except KareHatasi as e:
                hatalar.append(f"kare motoru '{ad}': beklenmedik hata {e}")
                continue
            if ret != ret_bekleniyor:
                hatalar.append(
                    f"kare motoru '{ad}': RET={ret} beklenen RET={ret_bekleniyor} "
                    f"(oran {oran * 100:.4f}%)")
            elif not sessiz:
                print(f"   · {ad}: RET={ret} ✓")

        # Boyut uyuşmazlığı GEÇMEMELİ.
        c = d / "c.png"
        png_yaz(c, EN, BOY - 1, bytes(taban[:EN * (BOY - 1) * 3]))
        try:
            kare_farki(a, c)
            hatalar.append("kare motoru: farklı boyutlu kare çifti GEÇTİ — "
                           "kırpılmış/ölçeği değişmiş kare sessizce 'nötr' sayılırdı.")
        except KareHatasi:
            pass

        # Bozuk dosya GEÇMEMELİ (vakum: okunamayan kare 'fark yok' demek değildir).
        bozuk = d / "bozuk.png"
        bozuk.write_bytes(b"\x89PNG\r\n\x1a\n" + b"\x00" * 40)
        try:
            kare_farki(a, bozuk)
            hatalar.append("kare motoru: BOZUK PNG geçti — okunamayan kare "
                           "'fark yok' sayılıyordu.")
        except (KareHatasi, zlib.error, struct.error):
            pass

        # ── GERÇEK PNG: sentetik veri kendi kodlayıcımın çocuğudur ──────
        # Kodlayıcı ve çözücü aynı elden çıktığı için ikisi de aynı yanlışı
        # yapabilir ve test yine yeşil verirdi. Bu yüzden ölçü, DEPODAKİ
        # gerçek bir PNG'ye ve DIŞ bir tanığa (`sips`) karşı da alınır.
        adaylar = sorted(((p.stat().st_size, p) for p in
                          (IOS_KOK / "CryptoHighway").rglob("*.png")),
                         key=lambda t: t[0])
        if not adaylar:
            hatalar.append("gerçek PNG tanığı bulunamadı — çözücü yalnız kendi "
                           "kodlayıcısına karşı ölçüldü (vakum).")
        else:
            gercek = adaylar[0][1]
            try:
                gen, gboy, _, _ = png_oku(gercek)
                tanik = shutil.which("sips")
                if tanik:
                    import subprocess
                    ck = subprocess.run(
                        [tanik, "-g", "pixelWidth", "-g", "pixelHeight", str(gercek)],
                        capture_output=True, text=True)
                    w = re.search(r'pixelWidth:\s*(\d+)', ck.stdout)
                    h = re.search(r'pixelHeight:\s*(\d+)', ck.stdout)
                    if w and h and (int(w.group(1)), int(h.group(1))) != (gen, gboy):
                        hatalar.append(
                            f"gerçek PNG {gercek.name}: çözücü {gen}x{gboy} diyor, "
                            f"sips {w.group(1)}x{h.group(1)} — çözücü GERÇEK "
                            f"karede yanılıyor.")
                elif not sessiz:
                    print("   · dış tanık `sips` YOK — boyut çapraz-ölçümü ATLANDI")
            except (KareHatasi, zlib.error) as e:
                hatalar.append(f"gerçek PNG {gercek.name} çözülemedi: {e} — "
                               f"simülatör karesi de çözülemeyecek demektir.")

        # Boş IDAT (0 baytlık kare) GEÇMEMELİ.
        bos = d / "bos.png"
        bos.write_bytes(b"\x89PNG\r\n\x1a\n"
                        + struct.pack(">I", 13) + b"IHDR"
                        + struct.pack(">IIBBBBB", EN, BOY, 8, 2, 0, 0, 0)
                        + struct.pack(">I", 0)
                        + struct.pack(">I", 0) + b"IEND" + struct.pack(">I", 0))
        try:
            kare_farki(a, bos)
            hatalar.append("kare motoru: IDAT'sız PNG geçti — boş kare 'nötr' sayılırdı.")
        except (KareHatasi, zlib.error, struct.error):
            pass
    return hatalar


# ═══════════════════════════════════════════════════════════════════════════
# MUTASYON KANITI — gölge ağaçta gerçek kaynağı bozup KIRMIZI arar
# ═══════════════════════════════════════════════════════════════════════════
# Canlı ağaca DOKUNULMAZ (aynı anda başka ajanlar yazıyor olabilir). Swift
# dosyaları geçici bir dizine kopyalanır, mutasyon ORADA yapılır.

# Her mutasyon GERÇEKÇİDİR: DERLENEN, gözle fark edilmeyen, B0'ı sessizce
# öldüren bir regresyon. Derlenmeyen bir mutasyon bu nöbeti sınamaz — onu
# Swift'in tip sistemi zaten yakalar; nöbetin işi tip sisteminin GÖRMEDİĞİdir.
_YENI_BILESEN = '''import SwiftUI

/// MUTASYON KABI — worn hattını alan ama nil'e NE ÇİZDİĞİ yazılmayan bileşen.
/// Derlenir, uyarı vermez; B0'da "nil" basar. Nöbet bunu görmeli.
struct B0RegresyonVeil: View {
    var worn: IdentitySet?
    var body: some View { Text(String(describing: worn)) }
}
'''

MUTASYONLAR = [
    ("1. sözleşme / kaynak boş doğmuyor",
     [("Components/MainTab/CustomTabBar.swift",
       '@AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""',
       '@AppStorage("identityAmbienceLine") private var identityLineRaw: String = "bushido"')],
     []),
    ("2. sözleşme / zorla açma",
     [("NewComponents/Common/DoctrineSegmentedControl.swift",
       "IdentitySet(rawValue: wornRaw)?.accent ?? .brand",
       "IdentitySet(rawValue: wornRaw)!.accent")],
     []),
    ("3. sözleşme / devir hedefinin B0 dalı yok",
     [("Components/Silkroad/BuyItemSheet.swift",
       'DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))',
       'B0RegresyonVeil(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))')],
     [("NewComponents/Common/B0RegresyonVeil.swift", _YENI_BILESEN)]),
    ("4. sözleşme / düşüş nötr değil",
     [("NewComponents/Common/DoctrineSegmentedControl.swift",
       "IdentitySet(rawValue: wornRaw)?.accent ?? .brand",
       "IdentitySet(rawValue: wornRaw)?.accent ?? IdentitySet.bushido.accent")],
     []),
    # 3b — EKRAN GÖRÜNTÜSÜNÜN GÖREMEYECEĞİ regresyon: B0'ın ambiyans SESİ
    # doktrininkiyle aynı olur. Derlenir, uyarı yok, kare kanıtı YOK.
    ("3b / B0 dalı doktrinle AYNI şeyi veriyor (ses)",
     [("Service/AmbienceManager.swift",
       "default: return .lfa",
       "default: return .dojo")],
     []),
    # 3b — B0 dalının tamamen kaybolması (yeni bir case eklenirken silinir).
    ("3b / switch'in B0 dalı silindi",
     [("Service/AmbienceManager.swift",
       '        default: return .lfa\n',
       '')],
     []),
    ("5. sözleşme / vakum (kaynak ağacı boşalırsa)", None, None),
]


def mutasyon_kaniti() -> int:
    print("══ MUTASYON KANITI (gölge ağaç — canlı depo DEĞİŞTİRİLMEZ) ══")
    kaynak = IOS_KOK / "CryptoHighway"
    with tempfile.TemporaryDirectory() as td:
        golge = Path(td) / "kok"
        hedef = golge / "CryptoHighway"
        hedef.mkdir(parents=True)
        for p in kaynak.rglob("*.swift"):
            q = hedef / p.relative_to(kaynak)
            q.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(p, q)

        # KONTROL: mutasyonsuz gölge YEŞİL olmalı — yoksa kırmızının
        # mutasyondan geldiği söylenemez.
        ihl, ist = tara(golge)
        if ihl:
            print(f"🔴 KONTROL KOŞUSU KIRMIZI ({len(ihl)} ihlal) — mutasyon kanıtı "
                  f"geçersiz; kırmızının kaynağı belirsiz.")
            for i in ihl[:5]:
                print(f"     ✕ {i}")
            return 1
        print(f"  ✅ kontrol: gölge ağaç yeşil ({ist['site_worn']} worn site)")

        basarisiz = 0
        for ad, duzenlemeler, yeni_dosyalar in MUTASYONLAR:
            if duzenlemeler is None:
                # Vakum mutasyonu: kaynak ağacı boşalt → nöbet KIRMIZI olmalı.
                bos = Path(td) / "bos"
                (bos / "CryptoHighway").mkdir(parents=True, exist_ok=True)
                ihl2, _ = tara(bos)
                dogru = any("VAKUM" in i for i in ihl2)
                print(f"  {'✅' if dogru else '🔴'} {ad}: "
                      f"{'KIRMIZI (vakum yakalandı)' if dogru else 'YEŞİL KALDI'}")
                basarisiz += 0 if dogru else 1
                continue

            geri: list[tuple[Path, str | None]] = []
            capa_kaydi = True
            for rel, eski, yeni in duzenlemeler:
                p = hedef / rel
                if not p.exists():
                    print(f"  🔴 {ad}: mutasyon dosyası YOK ({rel}) — kalem bayat.")
                    capa_kaydi = False
                    break
                orijinal = p.read_text(encoding="utf-8")
                if eski not in orijinal:
                    print(f"  🔴 {ad}: mutasyon çapası bulunamadı ({rel}) — sembol "
                          f"kaymış, mutasyon HİÇ UYGULANMADI (sessiz yeşil riski).")
                    capa_kaydi = False
                    break
                geri.append((p, orijinal))
                p.write_text(orijinal.replace(eski, yeni, 1), encoding="utf-8")
            for rel, icerik in yeni_dosyalar:
                p = hedef / rel
                p.parent.mkdir(parents=True, exist_ok=True)
                geri.append((p, None))
                p.write_text(icerik, encoding="utf-8")

            if capa_kaydi:
                ihl2, _ = tara(golge)
                if ihl2:
                    print(f"  ✅ {ad}: KIRMIZI ({len(ihl2)} ihlal) → {ihl2[0][:100]}")
                else:
                    print(f"  🔴 {ad}: mutasyon uygulandı ama nöbet YEŞİL KALDI.")
                    basarisiz += 1
            else:
                basarisiz += 1
            for p, icerik in geri:
                if icerik is None:
                    p.unlink(missing_ok=True)
                else:
                    p.write_text(icerik, encoding="utf-8")

    # Kare motorunun mutasyonu: eşiği bozup vakaların düşmesi beklenir.
    global ORAN_ESIK
    eski_esik = ORAN_ESIK
    ORAN_ESIK = 1.0                      # her sapmayı "nötr" sayan bozuk eşik
    kirildi = bool(kare_motoru_testi())
    ORAN_ESIK = eski_esik
    print(f"  {'✅' if kirildi else '🔴'} kare motoru / eşik mutasyonu: "
          f"{'KIRMIZI' if kirildi else 'YEŞİL KALDI (eşik ölçülmüyor!)'}")
    basarisiz += 0 if kirildi else 1

    print(f"══ MUTASYON: {len(MUTASYONLAR) + 1} vaka, {basarisiz} kaçak ══")
    return 1 if basarisiz else 0


# ═══════════════════════════════════════════════════════════════════════════

def main() -> int:
    argv = sys.argv[1:]
    if "--kare-testi" in argv:
        hatalar = kare_motoru_testi(sessiz=False)
        for h in hatalar:
            print(f"   ✕ {h}")
        print("✅ KARE MOTORU SAĞLAM" if not hatalar else "🔴 KARE MOTORU BOZUK")
        return 1 if hatalar else 0

    if "--mutasyon" in argv:
        return mutasyon_kaniti()

    if "--kare-diff" in argv:
        i = argv.index("--kare-diff")
        if len(argv) < i + 3:
            print("kullanım: --kare-diff REFERANS.png YENI.png [--ters]")
            return 1
        return kare_diff_komutu(Path(argv[i + 1]), Path(argv[i + 2]),
                                "--ters" in argv)

    kok = IOS_KOK
    if "--kok" in argv:
        kok = Path(argv[argv.index("--kok") + 1]).resolve()

    ihlaller, ist = tara(kok)
    kare_hatalari = kare_motoru_testi()
    ihlaller += [f"KARE MOTORU: {h}" for h in kare_hatalari]

    if ihlaller:
        print(f"🔴 B0 DÜŞÜŞ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller[:40]:
            print(f"   ✕ {i}")
        if len(ihlaller) > 40:
            print(f"   … +{len(ihlaller) - 40} ihlal daha")
        return 1

    tur = ist["tur"]
    print("✅ B0 DÜŞÜŞÜ AÇIK — kuşanmamış hâlin ne çizdiği HER SİTEDE okunabilir")
    print(f"   · kaynak BOŞ doğuyor: {ist['decl']} `@AppStorage` bildirimi / "
          f"{ist['decl_dosya']} dosya + {ist['ud_varsayilan']} imperatif okuma "
          f"— hepsinin varsayılanı \"\"")
    print(f"   · worn site: {ist['site_worn']} / {ist['site_dosya']} dosya "
          f"({ist['site_ham']} KOD isabetinin worn olanı; ayrıca "
          f"{ist['yorumdaki']} isabet YORUMDA — çıplak grep {ist['site_ham'] + ist['yorumdaki']} der, "
          f"o sayı site sayısı DEĞİLDİR; {ist['dosya']} Swift dosyası tarandı)")
    print(f"   · düşüş dağılımı: " + " · ".join(
        f"{k}={v}" for k, v in sorted(tur.items(), key=lambda x: -x[1])))
    print(f"   · zorla açma (`)!`): {ist['zorla']} — B0'da çökecek site yok")
    print(f"   · IdentitySet'e uğramayan HAM okuma: {ist['ham_okuma']} "
          f"(switch/bağlama dalları açıldı — ses yüzeyi dahil)")
    print(f"   · çapa dosyaları taramada: {len(ist['capa'])}/{len(CAPA_DOSYALAR)}")
    print(f"   · kare motoru: {ORAN_ESIK * 100:.2f}% / Δ{KANAL_ESIK} eşiği "
          f"sentetik vakalarla doğrulandı (sim-probe.sh --b0 bunu çağırır)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
