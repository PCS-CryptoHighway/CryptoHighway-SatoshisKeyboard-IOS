#!/usr/bin/env python3
"""
TEK BOŞ-DURUM REÇETESİ NÖBETİ — "ÖLÇÜLEMEYEN BOŞ DURUM" (2026-08-22, PK-gorsel-12)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Depoda boş-durum yasasını ölçen bir nöbet ZATEN VAR:
`bos_durum_altin_standart_guard.py` — her boş durumda glif + başlık + SEBEP +
kapı arar ve bugün "✅ TEMİZ (7 aday)" basıyor.

Ama o nöbet adayları SEMBOL ADINDAN keşfediyor: `emptyState` / `<ad>EmptyState`
adlı `some View` bildirimleri. Bir yüzey boş durumunu `if ...isEmpty {` dalının
İÇİNE doğrudan çizerse ortada ölçülecek bir SEMBOL YOKTUR — yüzey yasanın
görüş alanının dışında kalır ve nöbet onu hiç görmediği için YEŞİL kalır.

Bu teorik değildi. Ölçüldüğünde `ProfileItem.swift` üç boş durumunu dalın
içine çizmişti ve ÜÇÜ DE bozuktu:
    · notificationsSection → "No notifications yet" + "You will see
      notifications here when they are any" (ham İngilizce literal · gramer
      bozuk · glif yok · kapı yok)
    · inventorySection     → "No Items Yet!" (tek satır · sebep yok · kapı yok)
    · friendsSection       → "No friends yet" (ham literal · glif yok)
Aynı ekranın TAM sürümü (`Notifications.swift`) dört parçayı da taşıyordu.
Yani eksik olan bilgi değil, ÖLÇÜMÜN ERİŞİMİYDİ: kusur, ölçülebilir adı
taşımadığı için var olmayı sürdürdü.

Aracın başarısızlığı başarısıyla aynı şekle sahipti ([[feedback_vakum_basari]]):
"yedi adayın hepsi temiz" ile "dört boş durum hiç bakılmadı" ekranda AYNI
yeşil satırı basıyordu.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
Boş durum ÇİZEN her `.isEmpty` dalı ÖLÇÜLEBİLİR olmak zorundadır. İki yasal
biçim vardır:
    (A) kanonik primitifi çağırır  → `EmptyListView(`
    (B) `emptyState` / `<ad>EmptyState` adlı bir sembole devreder
        → `bos_durum_altin_standart_guard.py` orada dört parçayı ölçer

Üçüncü bir biçim YOKTUR. Dalın içine elle çizilen boş durum bir KAÇIŞTIR.

🔴 BU NÖBET GÖÇ DAYATMAZ — VE BU BİLİNÇLİ BİR SINIRDIR.
Kalemin ilk tarifi sekiz elle-yazımın kanona GÖÇÜRÜLMESİNİ istiyordu. Kod
okununca tarif ÇÜRÜK çıktı: kanon `EmptyListView` glifini PARAMETRE ALMIYOR,
sabit `Image("Info")`u 16×16 çiziyor. Elle yazılmış yüzeylerin glifleri ise
28–60pt ve her biri o yüzeyin kimliği: `tray` (History) · `chart.bar.xaxis`
(LeaderBoard) · `shippingbox.fill` + brandBlue→brandMuted gradyan (Inventory) ·
`flame.fill` + brandCyan→brandBlue gradyan (Forge) · `gift` (Rewards) ·
`clock.arrow.circlepath` (SignalHistory) · `notification-fill` + daire rozet
(Notifications). Göç, sekiz ayrı kimliği tek bir 16pt "Info" noktasına
indirirdi; üstüne History'nin doktrin parıltısı (`didReveal && isWorn`),
Forge'un `PrimaryCTAStyle` sheen'i ve LeaderBoard'un altı modüllük
`emptyStateMessageKey` dalı da düşerdi. Yasa "hepsi AYNI GÖRÜNSÜN" değil,
"hepsi ÖLÇÜLSÜN"dür. Tekrarlanan şey render değil, KURALDIR.

═══ ADAY KÜMESİ DİSKTEN TÜRETİLİR ═══════════════════════════════════════════
Hiçbir dosya ADIYLA beklenmez — kendi kurulumunu ölçen kapı, kapı değildir.
Her koşuda `CryptoHighway/**/*.swift` yeniden taranır.

Yorumlar ve dize gövdeleri taramadan ÖNCE boşluğa çevrilir: bu depoda bir
YORUM İÇİNDEKİ KOD METNİ bir nöbetin sınırını 47 satır kaydırmıştı — bir
yorum kodu taklit edebilir.

Ratchet AŞAĞI: kaçış sayısı tabanın ÜSTÜNE çıkarsa kırmızı. Tabanı düşürmek
ELLE ve bilinçle yapılır (borç kapandığında `tek_bos_durum_taban.txt`
güncellenir).

Kullanım:
    python3 tools/numbers/tek_bos_durum_recete_guard.py
    python3 tools/numbers/tek_bos_durum_recete_guard.py --liste   (tüm sınıflar)

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SRC = IOS_KOK / "CryptoHighway"
TABAN_DOSYASI = Path(__file__).resolve().parent / "tek_bos_durum_taban.txt"

# ── VAKUM TABANLARI (2026-08-22'de ölçüldü) ──────────────────────────────────
# "Sıfır kaçış" ile "sıfır tarama" AYNI ŞEKLE sahiptir. Tarayıcı kırılırsa
# ihlal listesi de boşalır ve nöbet yalancı yeşil basar ([[feedback_vakum_basari]]).
DOSYA_TABANI = 400          # taranan .swift dosyası
DAL_TABANI = 60             # bulunan `.isEmpty` dalı (çizen/çizmeyen hepsi)
CIZEN_TABANI = 10           # bunlardan boş durum ÇİZENler (kaçış + kapsanan)

# `if` / `else if` başlangıcı — `guard` DEĞİL (guard gövdesi çıkış yoludur,
# boş durum çizmez).
#
# `#if` DERLEYİCİ DİREKTİFİ DIŞARIDA: `#if DEBUG`in gövdesi süslü parantezle
# açılmaz, bu yüzden tarayıcı ilk `{`i arayıp İÇERİDEKİ bir `if`in gövdesini
# yanlışlıkla sahiplenebilir ve aynı dalı İKİ KEZ sayardı — taban sessizce
# şişerdi. Lookbehind `#`i eler. (`.if` de elenir: `x.ifEmpty` gibi bir üye
# erişimi `if` anahtar sözcüğü değildir.)
IF_BASI = re.compile(r"\b(?<![.#])if\b")

# Kapsanan iki yasal biçim.
PRIMITIF = re.compile(r"\bEmptyListView\s*\(")
SEMBOL_DEVRI = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*?[eE]mptyState\b|\bemptyState\b")

# Çizim izleri.
TEXT_CAGRISI = re.compile(r"\bText\s*\(")
IMAGE_CAGRISI = re.compile(r"\bImage\s*\(")
LISTE_CAGRISI = re.compile(r"\bForEach\s*[({]")

# ── HATA KOLU BU YASANIN KONUSU DEĞİLDİR ─────────────────────────────────────
# Zincirin şekli bu depoda sabittir:
#     if isLoading && x.isEmpty        { ProgressView }
#     else if let err = ..., x.isEmpty { mesaj + retry }   ← HATA kolu
#     else if x.isEmpty                { BOŞ DURUM }       ← bu yasanın konusu
#     else                             { ForEach }
# Hata kolunun sözleşmesi BAŞKADIR (mesaj + RE-READ), dört-parça değil. İkisini
# tek listede toplamak nöbeti battaniyeye çevirirdi. Sınır burada ÇİZİLİR ve
# YAZILIR: hata kolları bilinçli olarak dışarıda — kapsamları ayrı bir kalemdir.
# ("Var olmak anlamlı olmak değildir": hata kolunu boş-durum sayan bir liste
#  ölçüyor gibi görünüp yanlış şeyi ölçerdi.)
HATA_KOSULU = re.compile(r"\b\w*[eE]rr(?:or)?\w*\b")

# Kapsayan sembol (rapor için) — `var x: some View` / `func x(...) -> some View`
# / `struct X` / `var body`.
KAPSAYAN = re.compile(
    r"^[ \t]*(?:@\w+[^\n]*\n[ \t]*)?"
    r"(?:public\s+|private\s+|fileprivate\s+|internal\s+|static\s+)*"
    r"(?:struct|class|extension)\s+([A-Za-z_][A-Za-z0-9_]*)"
    r"|^[ \t]*(?:public\s+|private\s+|fileprivate\s+|internal\s+|static\s+)*"
    r"(?:var|func)\s+([A-Za-z_][A-Za-z0-9_]*)",
    re.MULTILINE,
)


def maskele(src: str) -> str:
    """Yorumları ve dize GÖVDELERİNİ boşluğa çevirir; satır sayısı korunur.

    🔴 BİR YORUM KODU TAKLİT EDEBİLİR. Bu depoda yorumlar `EmptyListView(` ve
    `isError:/retry:` gibi kod metni taşıyor; ham gövde üzerinde arama yapan
    bir dedektör kapsanmış SANIR ve kaçışı gömer. Dize gövdeleri de maskelenir
    çünkü `"{"` içeren bir literal parantez dengesini kaydırır.

    Tırnak ve süslü parantez KARAKTERLERİ yerinde bırakılmaz; yerlerine boşluk
    konur ki hem uzunluk hem satır numarası birebir korunsun.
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
            # Çoklu-satır (""" ... """) ve tek satır dizeler.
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


def govde_sinirlari(mask: str, acilis: int) -> int | None:
    """`acilis` konumundaki `{`in eşleşen `}` konumunu döndürür."""
    derinlik = 0
    for i in range(acilis, len(mask)):
        c = mask[i]
        if c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return None


def dal_gövdesi(mask: str, if_konumu: int) -> tuple[str, str, int] | None:
    """`if` anahtar sözcüğünden dalın (koşul, gövde, gövde_başı) üçlüsü.

    Koşul metni `if` ile gövde açan `{` arasıdır; `{` paren/köşeli derinliği
    SIFIRKEN aranır — `first(where: { ... })` gibi kapanış closure'ları koşulun
    içinde kalır ve dalın gövdesiyle karıştırılmaz.
    """
    i = if_konumu + 2
    n = len(mask)
    paren = 0
    while i < n:
        c = mask[i]
        if c in "([":
            paren += 1
        elif c in ")]":
            paren -= 1
        elif c == "{":
            if paren == 0:
                son = govde_sinirlari(mask, i)
                if son is None:
                    return None
                return mask[if_konumu:i], mask[i : son + 1], i
            # closure — atla
            son = govde_sinirlari(mask, i)
            if son is None:
                return None
            i = son
        elif c == "\n" and paren == 0 and mask[if_konumu:i].strip().endswith(","):
            pass
        i += 1
    return None


def kapsayan_sembol(src: str, konum: int) -> str:
    ad = "?"
    for m in KAPSAYAN.finditer(src, 0, konum):
        ad = m.group(1) or m.group(2) or ad
    return ad


def kardes_govdeler(mask: str, dal_sonu: int) -> list[str]:
    """Dalın `}`ından sonraki `else` / `else if` kardeşlerinin gövdeleri.

    🔴 BU FONKSİYON BİR AYIKLAMA DERSİDİR (2026-08-22). İlk ölçümde dedektör
    "gövdesinde `Text(` olan her `.isEmpty` dalı" diyordu ve 49 site basıyordu;
    çoğu boş durum DEĞİLDİ (`CustomTextInput` placeholder'ı · `searchBar` ipucu
    · `comboDisplay`). 49 kalemlik bir taban, gerçek bulguyu gömen bir
    BATTANİYEDİR — nöbet kurmuş gibi görünüp hiçbir şey ölçmez.

    Ayırt edici işaret YAPISAL değil SEMANTİKTİR: gerçek boş durum, bir LİSTE
    render'ının KARŞISINDA durur (`... isEmpty { boş } else { ForEach }`).
    Placeholder'ın karşısında liste yoktur. Bu yüzden dal yalnız, aynı
    if/else zincirindeki bir kardeş `ForEach` çiziyorsa aday sayılır.
    """
    govdeler: list[str] = []
    i = dal_sonu + 1
    n = len(mask)
    while i < n:
        while i < n and mask[i] in " \t\r\n":
            i += 1
        if not mask.startswith("else", i):
            break
        i += 4
        while i < n and mask[i] in " \t\r\n":
            i += 1
        if mask.startswith("if", i):
            parca = dal_gövdesi(mask, i)
            if parca is None:
                break
            _, govde, govde_basi = parca
            govdeler.append(govde)
            son = govde_basi + len(govde) - 1
            i = son + 1
            continue
        if i < n and mask[i] == "{":
            son = govde_sinirlari(mask, i)
            if son is None:
                break
            govdeler.append(mask[i : son + 1])
        break
    return govdeler


def tara() -> tuple[list[tuple[str, str, int, str]], int, int]:
    """(kaçışlar, dosya_sayısı, dal_sayısı) — kaçış = (yol, sembol, satır, sınıf)."""
    bulgular: list[tuple[str, str, int, str]] = []
    dosya_sayisi = 0
    dal_sayisi = 0

    for yol in sorted(SRC.rglob("*.swift")):
        p = str(yol)
        if "/build/" in p or "/.build/" in p or "/DerivedData/" in p:
            continue
        dosya_sayisi += 1
        src = yol.read_text(encoding="utf-8", errors="replace")
        if "isEmpty" not in src:
            continue
        mask = maskele(src)

        for m in IF_BASI.finditer(mask):
            parca = dal_gövdesi(mask, m.start())
            if parca is None:
                continue
            kosul, govde, govde_basi = parca
            if ".isEmpty" not in kosul:
                continue
            dal_sayisi += 1

            # ── HATA KOLU MU: koşulunda bir hata bağlıyorsa bu yasanın konusu değil.
            if HATA_KOSULU.search(kosul):
                continue

            # ── LİSTE DALI MI: `ForEach` çizen dal DOLU hâldir, boş durum değil.
            if LISTE_CAGRISI.search(govde):
                continue

            # ── BOŞ DURUM MU: gerçek boş durum bir LİSTE render'ının KARŞISINDA
            # durur. Kardeşlerinden biri `ForEach` çizmiyorsa bu bir placeholder
            # ya da bir görünürlük dalıdır — nöbetin işi değildir.
            son = govde_basi + len(govde) - 1
            if not any(LISTE_CAGRISI.search(k) for k in kardes_govdeler(mask, son)):
                continue

            # ── ÇİZİYOR/DEVREDİYOR MU: boş durum ya elle çizer (`Text(`/`Image(`)
            # ya da ölçülebilir bir biçime devreder. Devir biçimlerinin gövdesinde
            # `Text(` YOKTUR — ilk sürüm bu yüzden `EmptyListView(` çağıran
            # MyOrdersView'i ve `tradeEmptyState(...)` çağıran ÜÇ Trade dalını
            # ELEMİŞTİ ve kapsanan tek bir örnek göremeden "hepsi kaçış" demişti.
            kapsanmis = PRIMITIF.search(govde) or SEMBOL_DEVRI.search(govde)
            if not kapsanmis and not TEXT_CAGRISI.search(govde) and not IMAGE_CAGRISI.search(govde):
                continue

            satir = src.count("\n", 0, govde_basi) + 1
            rel = str(yol.relative_to(IOS_KOK))
            sembol = kapsayan_sembol(src, m.start())

            if PRIMITIF.search(govde):
                bulgular.append((rel, sembol, satir, "KAPSANDI-PRIMITIF"))
            elif SEMBOL_DEVRI.search(govde):
                bulgular.append((rel, sembol, satir, "KAPSANDI-SEMBOL"))
            else:
                bulgular.append((rel, sembol, satir, "KAÇIŞ"))

    return bulgular, dosya_sayisi, dal_sayisi


def taban_oku() -> dict[str, int] | None:
    """Taban: {kimlik: kaçış SAYISI}. Dosya yoksa None.

    🔴 SAYI ŞART — KİMLİK TEK BAŞINA YETMEZ (2026-08-22'de ölçüldü). İlk sürüm
    tabanı `set` tutuyordu; ama `CreateStoreItem.swift::body` ve
    `Friends.swift::body` İKİŞER kaçış barındırıyor. Küme karşılaştırması
    15 kaçışı 13 kimliğe indiriyordu ve AYNI sembole eklenen YENİ bir kaçış
    kümeyi büyütmediği için nöbetten SESSİZCE geçerdi — ratchet'in kendisi
    vakumlanırdı ([[feedback_ham_sayi_yaniltir]]: kalem "N tane" diyorsa N'i
    önce sınıflandır; burada N, kimlik değil ÇOKLUKTUR).

    Satır biçimi:  <yol>::<sembol>  ×N  # gerekçe        (×N yoksa 1 sayılır)
    """
    if not TABAN_DOSYASI.is_file():
        return None
    taban: dict[str, int] = {}
    for satir in TABAN_DOSYASI.read_text(encoding="utf-8").splitlines():
        s = satir.split("#", 1)[0].strip()
        if not s:
            continue
        m = re.search(r"\s+[x×]\s*(\d+)\s*$", s)
        if m:
            taban[s[: m.start()].strip()] = int(m.group(1))
        else:
            taban[s] = 1
    return taban


def main() -> int:
    liste_kipi = "--liste" in sys.argv

    if not SRC.is_dir():
        print("🔴 VAKUM: CryptoHighway kaynak ağacı bulunamadı — 'kaçış yok' YALAN olurdu.")
        print(f"   ✕ beklenen yol: {SRC}")
        return 1

    bulgular, dosya_sayisi, dal_sayisi = tara()

    # ── VAKUM 1: tarayıcı gerçekten dolaştı mı
    if dosya_sayisi < DOSYA_TABANI:
        print(f"🔴 VAKUM: yalnız {dosya_sayisi} .swift tarandı (taban {DOSYA_TABANI}).")
        print("   ✕ Keşif kırık — 'kaçış yok' ölçüm değil, körlüktür.")
        return 1
    if dal_sayisi < DAL_TABANI:
        print(f"🔴 VAKUM: yalnız {dal_sayisi} `.isEmpty` dalı ayrıştırıldı (taban {DAL_TABANI}).")
        print("   ✕ Dal ayrıştırıcısı kırık; boş liste temizlik SANILIRDI.")
        return 1

    cizenler = bulgular
    kacislar = [b for b in cizenler if b[3] == "KAÇIŞ"]
    kapsananlar = [b for b in cizenler if b[3] != "KAÇIŞ"]

    if liste_kipi:
        print(f"── TARANAN: {dosya_sayisi} dosya · {dal_sayisi} `.isEmpty` dalı · {len(cizenler)} çizen dal")
        for rel, sembol, satir, sinif in sorted(cizenler, key=lambda b: (b[3], b[0], b[2])):
            print(f"   [{sinif:<18}] {rel}::{sembol}  (satır {satir})")

    # ── VAKUM 2: çizen dal kümesi tabanın altına düştü mü
    if len(cizenler) < CIZEN_TABANI:
        print(f"🔴 VAKUM: yalnız {len(cizenler)} boş durum ÇİZEN dal bulundu (taban {CIZEN_TABANI}).")
        print("   ✕ Az aday = az kaçış; bu bir temizlik DEĞİL, ölçüm kaybıdır.")
        for rel, sembol, satir, sinif in cizenler:
            print(f"     · [{sinif}] {rel}::{sembol} (satır {satir})")
        return 1

    taban = taban_oku()
    if taban is None:
        print(f"🔴 VAKUM: taban dosyası YOK ({TABAN_DOSYASI.name}) — ratchet ölçülemez.")
        return 1

    guncel: dict[str, int] = {}
    for rel, sembol, _, _ in kacislar:
        kimlik = f"{rel}::{sembol}"
        guncel[kimlik] = guncel.get(kimlik, 0) + 1

    ihlaller: list[str] = []
    for kimlik in sorted(set(guncel) | set(taban)):
        var = guncel.get(kimlik, 0)
        bekleniyor = taban.get(kimlik, 0)
        if var > bekleniyor:
            ihlaller.append(
                f"YENİ KAÇIŞ · {kimlik} — {bekleniyor} bekleniyordu, {var} var. "
                "Boş durum `.isEmpty` dalının İÇİNE çizilmiş: `EmptyListView(` çağır "
                "ya da gövdeyi `emptyState` adlı bir sembole taşı; yoksa dört-parça "
                "yasası (bos_durum_altin_standart_guard.py) bu yüzeyi HİÇ görmez."
            )
        elif var < bekleniyor:
            ihlaller.append(
                f"TABAN BAYAT · {kimlik} — {bekleniyor} yazılı ama {var} kaldı. "
                f"Borç kapandı: satırı {TABAN_DOSYASI.name} içinde DÜŞÜR/SİL. "
                "Ratchet yalnız AŞAĞI gider; bayat taban gerçek bulguyu gömer."
            )

    if ihlaller:
        print(f"🔴 TEK BOŞ-DURUM REÇETESİ İHLALİ: {len(ihlaller)}")
        print(
            f"   ({dosya_sayisi} dosya · {len(cizenler)} çizen dal · "
            f"{len(kacislar)} kaçış · taban {sum(taban.values())})\n"
        )
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ TEK BOŞ-DURUM REÇETESİ TEMİZ ({len(cizenler)} çizen dal)")
    print(f"   · {len(kapsananlar)} dal ölçülebilir: primitif çağrısı ya da `emptyState` sembolü")
    print(f"   · {len(kacislar)} bilinen kaçış, tabanda ADIYLA+SAYIYLA yazılı — yenisi eklenmedi")
    print(f"   · {dosya_sayisi} dosya · {dal_sayisi} `.isEmpty` dalı tarandı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
