#!/usr/bin/env python3
"""
SAĞLAYICI EŞİTLİĞİ + ÖLÜ AUTH BİLEŞENİ NÖBETİ  (GEREK-0014)
(2026-08-22, envanter PK-compliance-13)

═══ KAPATILAN KUSUR — İKİ KATMANLI ══════════════════════════════════════════
GEREK-0014 şunu şart koşar: *"Sign in with Apple diğer sağlayıcılarla eşit
konumda sunulmalı"*, ihlal biçimi *"Apple girişi küçük/aşağıda görünür;
Guideline 4.8 → ret"*. Anayasada `mevcutKapi: "YOK"` yazıyordu — yani kural
DENETLENEBİLİR ilan edilmiş ama HİÇ ÖLÇÜLMÜYORDU.

🔴 KATMAN 1 — KANIT YANLIŞ YÜZEYİ GÖSTERİYORDU.
Kalemin dayandığı bileşen `AppleAndGoogleSquare`dı. Ölçüldü: o sembolün tüm
depoda TAM 3 geçişi var — dosya başlığı yorumu, `struct` bildirimi, ve kendi
`#Preview`i. Yani hiçbir oyuncu onu GÖRMÜYOR. Canlı giriş kapısı kendi
düzenini kuruyor ve `SignInWithCircleButton` kullanıyor. Bir uyum kuralının
kanıtı ölü koda bakıyorsa, kural sağlansa da ihlal edilse de aynı görünür
([[feedback_vakum_basari]]). Bu nöbet `AppleAndGoogleSquare`a HİÇ BAKMAZ —
ölü kodu ölçmek, kapının kendi kurulumunu ölçmesidir.

🔴 KATMAN 2 — "2 ÖLÜ BİLEŞEN" HAM SAYISI YANILTTI.
Kalem `Components/Auth/` altında İKİ ölü bileşen sayıyordu. Aynı klasör
sınıflandırılınca gerçek **BEŞ** çıktı ([[feedback_ham_sayi_yaniltir]]):

    yalnız #Preview'dan doğan : AppleAndGoogleSquare · SignInWithButton
                                AnimatedStoryPages   · CryptoHighwayHeader
    GEÇİŞLİ ölü               : SquareButton

Beşincisi ayrıca şunu gösterdi: `AnimatedStoryPages` 2026-08-11'den beri ZATEN
mühürlüymüş. Nöbet ilk koşusunda onun için yazdığımız BORÇ satırını "BAYAT, sil"
diye KIRMIZI yaktı — kütüğün bayatlamadığı iddiası kurulur kurulmaz sınandı.

═══ 🔴 İKİZ YARATMA YASAĞI — KAPSAM BİLEREK DARALTILDI ══════════════════════
Bu nöbet yazılırken kardeş nöbetler okundu; İKİSİ de aynı işi yapmıyor ama
BİRİ yapıyordu ve o kısım BURADAN SÖKÜLDÜ:

  · `muhur_envanter_guard.py` → `yuzeyler.json`daki 131 sheet/alert/cover.
    Buradaki beş bileşenin HİÇBİRİ o envanterde yok (ölçüldü) ve sayımı
    `#Preview` bloklarını SÖKMEZ. Kör noktası.
  · `olu_yuzey_muhur_guard.py` (PK-surec-15) → depo genelinde 458 `struct
    X: View`, "tek doğduğu yer kendi `#Preview`u mu?" ekseni. **Bu nöbetin
    ilk taslağı `Components/Auth/` için AYNI SORUYU soruyordu — yani İKİZDİ.**
    Kardeş nöbet aynı oturumda doğdu, kütüğünde `AppleAndGoogleSquare`,
    `SignInWithButton` ve `CryptoHighwayHeader` ZATEN kayıtlı. DOĞRUDAN ölü
    yüzeyin mühürlenmesi ARTIK ONUN İŞİ; burada tekrar denetlenmez.

Geriye kalan tek eksen onun YAPISAL kör noktasıdır: **GEÇİŞLİ ÖLÜM.** Kardeş
nöbet "kendi `#Preview`u dışında doğum var mı" diye sorar; `SquareButton` için
cevap EVET'tir (iki gerçek çağrı) ve CANLI görünür. Ama o iki çağrı
`AppleAndGoogleSquare` gövdesindedir ve o bileşen ölüdür. Ölü bir bileşenden
çağrılmak DOĞMAK DEĞİLDİR. Bu yüzden burada SABİT NOKTA yürütülür ve YALNIZ
geçişli ölüler denetlenir — doğrudan ölüler kardeşe devredilir.

Devrin sessiz delik olmadığı ÖLÇÜLÜR: kardeş nöbet diskten kaybolursa vakum
kapısı kırmızı yanar ("devredildi ama kimse bakmıyor" da bir vakumdur).

İkizlenmemesi gereken öteki şey MÜHÜR TANIMIdır — "damga nedir" sorusunun iki
ayrı cevabı olursa mühürler sessizce ayrışır. Bu yüzden `damgali` /
`muhur_bloklari` / `kodu_ayikla` kardeşten İTHAL EDİLİR, yeniden yazılmaz.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
A. SAĞLAYICI EŞİTLİĞİ — yalnız CANLI iki ekran okunur (SignIn · CreateAccount):
   A1. Her ekranda TAM iki sağlayıcı düğmesi: biri `handleGoogleSignIn`, biri
       `handleAppleSignIn`. Sıfır düğme "temiz" DEĞİLDİR (`all([])` tuzağı).
   A2. Bir ekrandaki iki sağlayıcı AYNI bileşenden doğmalı. Ayrı bileşen =
       ayrı ölçü = "Apple küçük görünür" ihlalinin doğduğu yer.
   A3. İKİ EKRAN da aynı bileşeni kullanmalı ([[feedback_ikiz_ekran]]: tek
       yerde kapatılan kusur ikizinde yaşar).
   A4. İki sağlayıcının MODIFIER ZİNCİRİ aynı olmalı. `.scaleEffect(0.7)` ya
       da fazladan bir `.frame(...)` yalnız Apple'a takılırsa bileşen aynı
       olsa bile ekranda küçülür — GEREK-0014'ün ihlal biçimi tam budur.
   🔴 SIRA (Google→Apple) BU NÖBETİN KONUSU DEĞİLDİR. Apple 4.8 eşitlik
      dayatır, sıra dayatmaz; sıra bir Reader kararıdır ve giriş kapısının ilk
      karesini değiştirir. Nöbet karar yerine geçmez.

B. GEÇİŞLİ ÖLÜM — `Components/Auth/` altında, kullanımlarının TAMAMI yine ölü
   bileşenlerin gövdesinde kalan her `struct …: View`. (Doğrudan #Preview-ölüsü
   BURADA DENETLENMEZ — `olu_yuzey_muhur_guard.py`ın işi.)
   Her geçişli ölü ya MÜHÜRLÜ (kendi dosyasında adını anan tarihli damga) ya
   BORÇ (aşağıda, tarihli + gerekçeli) olmalı; yenisi doğarsa → çıkış 1.
   Borç ÇÖZÜLÜRSE (canlanır ya da mühürlenirse) → yine çıkış 1, "satırı sil".
   Silme YOK ([[feedback_transform_dont_delete]]) — ölü kod mühürlenir.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

# MÜHÜR TANIMI TEK KAYNAKTAN — ikinci bir "damga nedir" sözlüğü YAZILMAZ.
from muhur_envanter_guard import damgali, kodu_ayikla, muhur_bloklari

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
BILESEN_KOK = KAYNAK / "Components" / "Auth"
EKRANLAR = {
    "SignIn": KAYNAK / "View" / "Auth" / "SignIn" / "SignIn.swift",
    "CreateAccount": KAYNAK / "View" / "Auth" / "CreateAccount" / "CreateAccount.swift",
}

SAGLAYICILAR = {"google": "handleGoogleSignIn", "apple": "handleAppleSignIn"}

# Doğrudan ölü yüzeyin sahibi. Devir SESSİZ OLMAMALI: dosya kaybolursa bu
# nöbetin daralttığı kapsam kimsenin bakmadığı bir deliğe dönüşür.
KARDES_NOBET = Path(__file__).resolve().parent / "olu_yuzey_muhur_guard.py"

# ── BORÇ KÜTÜĞÜ (yalnız GEÇİŞLİ ölüler) ─────────────────────────────────────
# Ölü ama BU dalgada mühürlenemeyen bileşenler. Eşzamanlı 17 ajan çalışıyor ve
# bu dosyalar kalemin yazma kapsamı DIŞINDA; kapsam dışına çıkmak başkasının
# işini ezerdi. Kayıt tarihli + gerekçeli; çözülünce nöbet "sil" der.
#
# NOT — kütükte OLMAYANLAR ve nedeni:
#   · `AnimatedStoryPages` : 2026-08-11'den beri ZATEN mühürlü. Nöbet bunun için
#     yazılmış BORÇ satırını ilk koşuda "BAYAT, sil" diye kırmızı yaktı.
#   · `CryptoHighwayHeader`: DOĞRUDAN #Preview-ölüsü → kardeş nöbetin kütüğünde
#     kayıtlı. Burada ikinci kez kütüklemek İKİZ olurdu.
BORC: dict[str, dict[str, str]] = {
    "SquareButton": {
        "tarih": "2026-08-22",
        "kalem": "PK-compliance-13",
        "neden": (
            "GEÇİŞLİ ÖLÜ — ve tam da bu yüzden kardeş nöbet onu göremez: "
            "`Components/Auth/SquareButton.swift` dışında İKİ gerçek çağrısı var, yani "
            "'yalnız kendi #Preview'undan doğuyor' testini GEÇER ve CANLI görünür. Oysa o "
            "iki çağrı `AppleAndGoogleSquare` gövdesindedir ve o bileşen ölüdür; kendi "
            "`#Preview`i bile yok. Kapsam dışı: dosya bu kalemin listesinde değil. "
            "Kapsam açıldığında damga o dosyanın başına yazılır."
        ),
    },
}


# ═══ MEKANİK — Swift blok çıkarma ═══════════════════════════════════════════
# (Denge sayacı mekanizmadır, "gerçek sözlüğü" değil; depoda emsali
#  `authoptions_rotasyon_guard.eslesen`. Dize literalleri ATLANIR ki metin
#  içindeki paranteze aldanılmasın.)
def eslesen(kod: str, acik: int, ac: str, kapa: str) -> int:
    if acik < 0 or acik >= len(kod) or kod[acik] != ac:
        return -1
    derinlik = 0
    i, n = acik, len(kod)
    while i < n:
        c = kod[i]
        if c == '"':
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == "\\" else 1
        elif c == ac:
            derinlik += 1
        elif c == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def cagri_araligi(kod: str, bas: int, ad_sonu: int) -> tuple[int, int] | None:
    """`Ad(` çağrısının kapsadığı aralık — parantez bloğu VE varsa hemen
    ardından gelen trailing closure. `Foo(x: 1) { … }` biçiminde asıl gövde
    closure'dadır; onu dışarıda bırakmak çağrıyı yarım okumak olurdu."""
    p_ac = kod.find("(", bas, ad_sonu)
    if p_ac < 0:
        return None
    p_kapa = eslesen(kod, p_ac, "(", ")")
    if p_kapa < 0:
        return None
    art = re.match(r"[ \t]*\{", kod[p_kapa + 1 :])
    if art:
        b_ac = p_kapa + 1 + art.end() - 1
        b_kapa = eslesen(kod, b_ac, "{", "}")
        if b_kapa > 0:
            return (bas, b_kapa + 1)
    return (bas, p_kapa + 1)


def onizlemeleri_sok(kod: str) -> str:
    """`#Preview { … }` ve `struct X_Previews: PreviewProvider { … }` blokları
    SÖKÜLÜR.

    🔴 BU SÖKME NÖBETİN KALBİDİR. `#Preview` bir kullanım DEĞİLDİR: oyuncu onu
    hiç görmez, yalnız Xcode kanvası çizer. Sökmeyen bir sayım, ölü bileşeni
    "1 kullanımı var" diye CANLI ilan eder — `muhur_envanter_guard` bu yüzden
    bu beşini göremez."""
    out = kod
    for desen in (r"#Preview\s*(?:\([^)]*\)\s*)?\{", r"struct\s+\w+_Previews\s*:\s*PreviewProvider\s*\{"):
        while True:
            m = re.search(desen, out)
            if not m:
                break
            ac = out.find("{", m.end() - 1)
            if ac < 0:
                break
            kapa = eslesen(out, ac, "{", "}")
            if kapa < 0:
                break
            out = out[: m.start()] + out[kapa + 1 :]
    return out


def bildirim_deseni(sym: str) -> re.Pattern[str]:
    return re.compile(
        r"^[ \t]*(?:@\w+[ \t]+)*(?:public|private|fileprivate|internal|open)?[ \t]*"
        r"(?:final[ \t]+)?(?:struct|class|enum|extension|typealias)[ \t]+"
        + re.escape(sym)
        + r"\b",
        re.M,
    )


# ═══ A. SAĞLAYICI EŞİTLİĞİ — saf analiz (sentetik örneklerle sınanabilir) ════
def modifier_zinciri(kod: str, son: int) -> list[str]:
    """Çağrı bloğundan SONRA gelen `.foo(...)` / `.foo { … }` zinciri."""
    mods: list[str] = []
    i = son
    while True:
        m = re.match(r"\s*\.([A-Za-z_]\w*)", kod[i:])
        if not m:
            return mods
        j = i + m.end()
        while j < len(kod) and kod[j] in " \t":
            j += 1
        if j < len(kod) and kod[j] in "({":
            ac, kapa_c = (j, ")") if kod[j] == "(" else (j, "}")
            kapa = eslesen(kod, ac, kod[j], kapa_c)
            if kapa < 0:
                return mods
            j = kapa + 1
        mods.append(m.group(1))
        i = j


def saglayici_dugmeleri(ham: str) -> tuple[dict[str, tuple[str, list[str]]], list[str]]:
    """Ekrandaki sağlayıcı düğmeleri: {sağlayıcı: (bileşenAdı, modifierler)}."""
    kod = onizlemeleri_sok(kodu_ayikla(ham))
    sorunlar: list[str] = []
    bulunan: dict[str, tuple[str, list[str]]] = {}

    # Tüm `Ad(` çağrı aralıkları — sonra sağlayıcı çağrısını SARAN EN KÜÇÜĞÜ seçilir.
    araliklar: list[tuple[str, int, int]] = []
    for m in re.finditer(r"\b([A-Z]\w*)\s*\(", kod):
        a = cagri_araligi(kod, m.start(), m.end())
        if a:
            araliklar.append((m.group(1), a[0], a[1]))

    for saglayici, kanca in SAGLAYICILAR.items():
        yerler = [m.start() for m in re.finditer(r"\b" + kanca + r"\s*\(", kod)]
        if not yerler:
            sorunlar.append(
                f"`{kanca}` çağrısı YOK — sağlayıcı ekranda hiç bağlı değil. "
                "Sıfır düğme 'temiz' değildir."
            )
            continue
        if len(yerler) > 1:
            sorunlar.append(
                f"`{kanca}` {len(yerler)} kez çağrılıyor — tek sağlayıcı düğmesi "
                "beklenir; iki kapı iki farklı ölçüye ayrışır."
            )
        poz = yerler[0]
        saranlar = [(ad, a, b) for (ad, a, b) in araliklar if a <= poz < b]
        if not saranlar:
            sorunlar.append(f"`{kanca}` bir bileşen çağrısının İÇİNDE değil — düzen okunamadı.")
            continue
        ad, a, b = min(saranlar, key=lambda t: t[2] - t[1])
        bulunan[saglayici] = (ad, modifier_zinciri(kod, b))
    return bulunan, sorunlar


def esitlik_analizi(ham: str) -> list[str]:
    """Tek ekranın sağlayıcı eşitliği ihlalleri (A1·A2·A4)."""
    dugmeler, ihlaller = saglayici_dugmeleri(ham)
    if len(dugmeler) < 2:
        return ihlaller
    (g_ad, g_mod), (a_ad, a_mod) = dugmeler["google"], dugmeler["apple"]
    if g_ad != a_ad:
        ihlaller.append(
            f"Google `{g_ad}` ile Apple `{a_ad}` AYRI bileşenden doğuyor — ayrı bileşen "
            "ayrı ölçü demektir; GEREK-0014 'Apple küçük/aşağıda görünür' ihlali tam "
            "buradan doğar (Guideline 4.8 → ret)."
        )
    elif sorted(g_mod) != sorted(a_mod):
        ihlaller.append(
            f"Aynı bileşen (`{g_ad}`) ama MODIFIER zincirleri ayrışıyor — "
            f"google={g_mod or '[]'} apple={a_mod or '[]'}. Bileşenin aynı olması "
            "yetmez: tek bir `.scaleEffect`/`.frame` farkı Apple'ı ekranda küçültür."
        )
    return ihlaller


# ═══ B. ÖLÜ BİLEŞEN SINIFLANDIRMASI ═════════════════════════════════════════
def swift_oku() -> dict[Path, str]:
    icerik: dict[Path, str] = {}
    for yol in KAYNAK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        icerik[yol] = yol.read_text(encoding="utf-8", errors="replace")
    return icerik


def bilesen_araliklari(kod: str, semboller: set[str]) -> list[tuple[str, int, int]]:
    """Dosyadaki `struct X: View { … }` gövde aralıkları — bir kullanımın HANGİ
    bileşenin içinde geçtiğini bilmek için (geçişli ölüm bunu gerektirir)."""
    out: list[tuple[str, int, int]] = []
    for m in re.finditer(r"\bstruct\s+(\w+)\s*:\s*View\b", kod):
        if m.group(1) not in semboller:
            continue
        ac = kod.find("{", m.end())
        if ac < 0:
            continue
        kapa = eslesen(kod, ac, "{", "}")
        if kapa > 0:
            out.append((m.group(1), m.start(), kapa + 1))
    return out


def olu_kume(
    dosyalar: dict[Path, str],
) -> tuple[set[str], set[str], dict[str, Path], dict[str, int]]:
    """(DOĞRUDAN ölüler, GEÇİŞLİ ölüler, sembol→kendi dosyası, canlı kullanım).

    Ayrım nöbetin kapsamıdır: doğrudan ölüler `olu_yuzey_muhur_guard.py`ın işi,
    burada YALNIZ geçişliler denetlenir ([[İKİZ YARATMA]])."""
    sahip: dict[str, Path] = {}
    for yol, ham in dosyalar.items():
        if BILESEN_KOK not in yol.parents:
            continue
        for m in re.finditer(r"\bstruct\s+(\w+)\s*:\s*View\b", kodu_ayikla(ham)):
            sahip[m.group(1)] = yol
    semboller = set(sahip)

    # Her sembolün kullanımları: (kullanımın içinde geçtiği bileşen | None=kök)
    kullanim: dict[str, list[str | None]] = {s: [] for s in semboller}
    for yol, ham in dosyalar.items():
        kod = onizlemeleri_sok(kodu_ayikla(ham))
        kaplar = bilesen_araliklari(kod, semboller)
        for sym in semboller:
            bildirimler = [m.span() for m in bildirim_deseni(sym).finditer(kod)]
            for m in re.finditer(r"\b" + re.escape(sym) + r"\b", kod):
                if any(a <= m.start() < b for (a, b) in bildirimler):
                    continue  # bildirim doğurmaz
                kap = next((ad for (ad, a, b) in kaplar if a <= m.start() < b and ad != sym), None)
                kullanim[sym].append(kap)

    # DOĞRUDAN ölü = hiç kullanımı yok (yalnız #Preview'dan doğuyor).
    dogrudan = {s for s in semboller if not kullanim[s]}

    # SABİT NOKTA: kullanımları yalnız ölü bileşenlerin içinde kalan da ölür.
    olu = set(dogrudan)
    while True:
        yeni = {
            s
            for s in semboller - olu
            if not any(k is None or k not in olu for k in kullanim[s])
        }
        if not yeni:
            break
        olu |= yeni
    canli_sayim = {
        s: sum(1 for k in kullanim[s] if k is None or k not in olu) for s in semboller
    }
    return dogrudan, olu - dogrudan, sahip, canli_sayim


def muhurlu_mu(ham: str, sym: str) -> str | None:
    for blok in muhur_bloklari(ham):
        if sym in blok:
            return damgali(blok) or "MÜHÜR"
    return None


# ═══ VAKUM — nöbet kendini sentetik örneklerle sınar ═════════════════════════
_IYI = """
struct S: View { var body: some View {
  HStack {
    SignInWithCircleButton(iconName: "google", action: { vm.handleGoogleSignIn(onError: { _ in }) })
      .disabled(vm.isLoading)
    SignInWithCircleButton(iconName: "apple-light", action: { vm.handleAppleSignIn(onError: { _ in }) })
      .disabled(vm.isLoading)
  }
} }
"""
# KÖTÜ-1: Apple AYRI bileşene kaymış (adım 1'in mutasyonu birebir bu şekildir).
_KOTU_BILESEN = _IYI.replace(
    'SignInWithCircleButton(iconName: "apple-light"', 'SquareButton(iconName: "apple-dark"'
)
# KÖTÜ-2: bileşen AYNI ama Apple küçültülmüş — GEREK-0014'ün ihlal biçimi.
_KOTU_OLCU = _IYI.replace(
    '.handleAppleSignIn(onError: { _ in }) })\n      .disabled(vm.isLoading)',
    '.handleAppleSignIn(onError: { _ in }) })\n      .scaleEffect(0.7)\n      .disabled(vm.isLoading)',
)
# KÖTÜ-3: Apple hiç yok. `all([])` tuzağı — "ihlal bulunamadı" YEŞİL olmamalı.
_KOTU_YOK = _IYI.replace("vm.handleAppleSignIn", "vm.handleGoogleSignIn")


def vakum_kontrolu(dosyalar: dict[Path, str]) -> list[str]:
    hata: list[str] = []
    if len(dosyalar) < 400:
        hata.append(f"kaynak ağacından yalnız {len(dosyalar)} .swift okundu (beklenen 400+): {KAYNAK}")

    if esitlik_analizi(_IYI):
        hata.append("bilinen-İYİ örnek İHLAL üretti — nöbet yanlış kırmızı basar: " + esitlik_analizi(_IYI)[0])
    for ad, ornek, iz in (
        ("AYRI BİLEŞEN", _KOTU_BILESEN, "AYRI bileşenden"),
        ("KÜÇÜLTME", _KOTU_OLCU, "MODIFIER"),
        ("APPLE YOK", _KOTU_YOK, "handleAppleSignIn"),
    ):
        metin = " | ".join(esitlik_analizi(ornek))
        if iz not in metin:
            hata.append(f"bilinen-KÖTÜ örnek '{ad}' YAKALANMADI — kapı kendi kurulumunu ölçüyor.")

    # #Preview sökücü: hem KÖR hem AŞIRI olmamalı.
    if "ZZOnly" in onizlemeleri_sok("#Preview {\n  ZZOnly()\n}\n"):
        hata.append("SÖKÜCÜ KÖR: `#Preview` bloğu sökülmüyor — ölü bileşen CANLI görünür.")
    if "ZZReal" not in onizlemeleri_sok("let a = ZZReal()\n#Preview { ZZOnly() }\n"):
        hata.append("SÖKÜCÜ AŞIRI: gerçek kod da siliniyor — her şey ölü görünür.")

    # Damga tanımı ithal edildi; ithalin ÖLÜ olmadığı burada doğrulanır.
    if not damgali("// MÜHÜR 2026-08-22 — x") or damgali("// MÜHÜR yakında"):
        hata.append("İTHAL DAMGA TANIMI BOZUK — `muhur_envanter_guard.damgali` beklendiği gibi davranmıyor.")

    # DEVİR SESSİZ DELİK OLMAMALI: doğrudan #Preview-ölüsü denetimi bu nöbetten
    # ÇIKARILDI çünkü kardeşi onu yapıyor. Kardeş kaybolursa kapsam kimsenin
    # bakmadığı bir boşluğa düşer — ve "kimse bakmıyor" ile "temiz" aynı şekle
    # sahip olur ([[feedback_vakum_basari]]).
    if not KARDES_NOBET.exists():
        hata.append(
            f"DEVİR KOPTU: `{KARDES_NOBET.name}` diskte YOK. Doğrudan #Preview-ölüsü "
            "denetimi ona devredilmişti; kapsam artık denetimsiz."
        )

    for ad, kayit in BORC.items():
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", kayit.get("tarih", "")):
            hata.append(f"BORÇ `{ad}` tarihsiz — kayıt değil, niyet beyanı.")
        if len(kayit.get("neden", "")) < 60:
            hata.append(f"BORÇ `{ad}` gerekçesiz — gerekçesiz muafiyet kuralı sessizce deler.")
    return hata


def main() -> int:
    for ad, yol in EKRANLAR.items():
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1
    if not BILESEN_KOK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {BILESEN_KOK} yok.")
        return 1

    dosyalar = swift_oku()
    vakum = vakum_kontrolu(dosyalar)
    if vakum:
        print(f"🔴 VAKUM KAPISI: {len(vakum)}\n")
        for v in vakum:
            print(f"   ✕ {v}")
        return 1

    ihlaller: list[str] = []

    # ── A. SAĞLAYICI EŞİTLİĞİ
    ekran_bilesenleri: dict[str, str] = {}
    for ad, yol in EKRANLAR.items():
        ham = yol.read_text(encoding="utf-8")
        for i in esitlik_analizi(ham):
            ihlaller.append(f"[{ad}] {i}")
        dugmeler, _ = saglayici_dugmeleri(ham)
        if len(dugmeler) == 2 and dugmeler["google"][0] == dugmeler["apple"][0]:
            ekran_bilesenleri[ad] = dugmeler["google"][0]
    # A3 — İKİZ EKRAN: ikisi de aynı bileşeni kullanmalı.
    if len(ekran_bilesenleri) == 2 and len(set(ekran_bilesenleri.values())) != 1:
        ihlaller.append(
            f"İKİZ AYRIŞMASI: {ekran_bilesenleri} — iki giriş ekranı sağlayıcı düğmesini "
            "ayrı bileşenden doğuruyor. Tek yerde kapatılan kusur ikizinde yaşar "
            "([[feedback_ikiz_ekran]])."
        )

    # ── B. GEÇİŞLİ ÖLÜM (doğrudan ölüler kardeş nöbete devredildi)
    dogrudan, gecisli, sahip, canli = olu_kume(dosyalar)
    if not sahip:
        print(f"🔴 VAKUM: {BILESEN_KOK} altında hiç `struct …: View` okunamadı.")
        return 1
    muhurler: dict[str, str] = {}
    for sym in sorted(gecisli):
        ham = sahip[sym].read_text(encoding="utf-8", errors="replace")
        damga = muhurlu_mu(ham, sym)
        if damga:
            muhurler[sym] = damga
        elif sym not in BORC:
            ihlaller.append(
                f"GEÇİŞLİ ÖLÜ `{sym}` ({sahip[sym].relative_to(KAYNAK)}) — gerçek çağrısı "
                "VAR ama hepsi yine ölü bileşenlerin gövdesinde; ölü bir bileşenden "
                "çağrılmak doğmak değildir. Kardeş nöbet bunu CANLI görür (yalnız "
                "'kendi #Preview'u mu' diye sorar) — kör noktası tam burasıdır. "
                "Silme ([[feedback_transform_dont_delete]]) — ya canlı bir çağıran bağla "
                "ya `// MÜHÜR <YYYY-AA-GG> — …` yaz ya BORÇ kütüğüne gerekçeyle kaydet."
            )
    # Kütük BAYATLAMAZ.
    for ad in BORC:
        if ad not in sahip:
            ihlaller.append(f"BORÇ `{ad}` artık {BILESEN_KOK.name} altında YOK — kütük satırı BAYAT, sil.")
        elif ad in dogrudan:
            ihlaller.append(
                f"BORÇ `{ad}` artık DOĞRUDAN ölü (son canlı çağıranı da sökülmüş) — "
                "kapsamı kardeş `olu_yuzey_muhur_guard.py` devraldı; kütük satırı BAYAT, sil."
            )
        elif ad not in gecisli:
            ihlaller.append(f"BORÇ `{ad}` CANLANDI (kullanım {canli[ad]}) — kütük satırı BAYAT, sil.")
        elif ad in muhurler:
            ihlaller.append(f"BORÇ `{ad}` artık MÜHÜRLÜ ({muhurler[ad]}) — kütük satırı BAYAT, sil.")

    if ihlaller:
        print(f"🔴 GEREK-0014 / ÖLÜ AUTH BİLEŞENİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    bilesen = next(iter(set(ekran_bilesenleri.values())), "?")
    print(f"✅ SAĞLAYICI EŞİTLİĞİ TEMİZ — GEREK-0014 canlı yüzeyde ölçüldü")
    print(f"   · SignIn + CreateAccount: Google ve Apple AYNI bileşen (`{bilesen}`), aynı modifier zinciri")
    print(
        f"   · geçişli ölü {len(gecisli)}: mühürlü {len(muhurler)} · borç {len(BORC)}"
        f"   (doğrudan ölü {len(dogrudan)} → {KARDES_NOBET.name})"
    )
    for sym, damga in muhurler.items():
        print(f"   · MÜHÜRLÜ {sym} — {damga}")
    for ad, kayit in BORC.items():
        print(f"   · ⚠ BORÇ {ad} ({kayit['tarih']}, {kayit['kalem']}) — henüz mühürsüz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
