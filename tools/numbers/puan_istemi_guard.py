#!/usr/bin/env python3
"""
PUAN İSTEMİ NÖBETİ — istem bir düğme değil, TÜKENEN BÜTÇEDİR (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Depoda App Store puanı isteyen TEK satır yoktu. Ölçüm:

    grep -rn "requestReview" --include="*.swift" .   →  0 eşleşme

⚠ İlk ölçüm tırnaksız koşturulunca zsh `--include=*.swift`i genişletemedi,
"no matches found" dedi ve YİNE DE çıkış 0 verdi. Yani "hiç çağrı yok" ile
"grep hiç koşmadı" aynı şekle sahipti ([[feedback-vakum-basari]]). Sıfır
iddiası ancak tırnaklı tekrarla doğrulandı — bu nöbetin var olma sebebi de
budur: iddia bir daha elle grep'e bırakılmasın.

═══ NEYİ SAVUNUR — ÜÇ AYRI MEKANİZMA ════════════════════════════════════════
Apple istemi 365 günde **3 kez** gösterir, fazlasını SESSİZCE yutar. Bu üç
kural o bütçenin yanmasını engeller ve hiçbiri isim eşleşmesine dayanmaz:

  A) VARLIK — en az bir istem çağrısı BULUNMALI. Sıfır çağrı da kırmızıdır:
     bu dalganın kapattığı kusurun ta kendisi odur, geri sızarsa görülmeli.

  B) KOŞULSUZLUK YASAK — çağrı, kendi fonksiyonu içinde kendisinden ÖNCE
     gelen bir erken-çıkışla (`guard … else { return }`) korunmalı. Girişten
     çağrıya kadar tek bir kapı yoksa istem koşulsuzdur.
     Sabit kapı da kapı sayılmaz: tek koruma `guard true else` ise kırmızı
     ([[feedback-route-at-birth]] — "karar koda `= true` sabiti olarak
     park edilmez").

  E) DEFTER OKUNMADAN YAZILAMAZ — bu nöbetin ASIL dişi.
     İlk sürümü B ile yetiniyordu ve MUTASYONDA KAÇTI: gerçek dosyanın tüm
     `guard`ları sökülüp çağrı koşulsuz bırakıldığında nöbet YEŞİL kaldı,
     çünkü geride ALAKASIZ tek bir `if` durmuştu ve "bir kapı var" saymıştı.
     Ders deponun kendi yasası: bir korumanın VAR OLMASI doğru aralığı
     sardığı anlamına gelmez ([[feedback-koruma-zamanlamaya-birakilmaz]]);
     var olmak anlamlı olmak değildir ([[feedback-var-olmak-anlamli-degil]]).

     Sağlam değişmez, bütçe mekanizmasının KENDİSİDİR: sorduğunu deftere
     YAZAN kod, sormadan ÖNCE aynı defteri OKUMAK zorundadır. Yani
     fonksiyon `d.set(…, forKey: K)` ile bir anahtarı yazıyorsa, çağrıdan
     önce o anahtardan okunan değere bağlı bir erken-çıkış BULUNMALI.
     Yazıp okumayan kod 3/yıl tavanını uygulayamaz — defteri doldurur ama
     hiç bakmaz. Bu kural alakasız bir `if` ile tatmin edilemez.

  C) KALICI DURUM ŞART — çağrının dosyası `UserDefaults`/`@AppStorage`
     görmeli. 3/yıl bütçesi bellekte tutulamaz: uygulama yeniden başlayınca
     sayaç sıfırlanır ve aynı oyuncuya arka arkaya sorulur. Bu mekanik bir
     zorunluluk, üslup tercihi değil.

  D) KULLANICI EYLEMİNE BAĞLANAMAZ — `Button`/`onTapGesture` kapanışı
     içinden çağrı kırmızıdır. Apple'ın kendi kuralı: istem bir eylemin
     KARŞILIĞI olarak sunulamaz (aksi hâlde puan istemek bir özellik gibi
     pazarlanmış olur).

═══ NEDEN KENDİ KURULUMUNU ÖLÇMÜYOR ═════════════════════════════════════════
Dedektör önce SENTETİK kaynaklar üzerinde koşar: dört ayrı MUTANT yakalanmak
ZORUNDA, temiz örnek ise geçmek zorunda. Mutantlardan biri kaçarsa nöbet
kendi kendini kırmızıya düşürür. Yani "yeşil" hükmü, deponun mevcut hâlinden
DEĞİL, dedektörün ayırt etme gücünden gelir.

⚠ KAPSAM SINIRI: yalnız `AppStore.requestReview` / `SKStoreReviewController.
requestReview` çağrıları görülür. SwiftUI'nin `@Environment(\\.requestReview)`
sarmalayıcısı BAŞKA bir yüzeydir ve bu nöbetten KAÇAR — bulunmayan her şey
temiz değildir.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

# İstem çağrısı — iki kanonik API.
CAGRI = re.compile(r"\b(?:AppStore|SKStoreReviewController)\s*\.\s*requestReview\s*\(")

# Erken çıkış: `guard … else` ya da tek satırlık `if … { return }`.
ERKEN_CIKIS = re.compile(r"\bguard\b[^\n]*\belse\b|\bif\b[^{\n]*\{\s*return\b")

# Sabit kapı — kapı DEĞİLDİR.
SABIT_KAPI = re.compile(r"\bguard\s+(?:true|false)\s+else\b|\bif\s+(?:true|false)\s*\{")

# Kalıcı depo.
KALICI = re.compile(r"\bUserDefaults\b|\bAppStorage\b")

# Kullanıcı eylemi kapanışları.
EYLEM = re.compile(r"\bButton\s*(?=[{(])|\.onTapGesture\b|\.onLongPressGesture\b")

FUNC = re.compile(r"\bfunc\s+\w+")

# Deftere YAZMA: `…set(deger, forKey: ANAHTAR)` → anahtar ifadesi yakalanır.
YAZMA = re.compile(r"\.set\s*\([^,]+,\s*forKey:\s*([A-Za-z_][\w.]*)\s*\)")

# Defterden OKUMA + bir isme bağlama: `let/var AD = … forKey: ANAHTAR`.
OKUMA_BAGLAMA = re.compile(
    r"\b(?:let|var)\s+(\w+)\s*=[^\n]*forKey:\s*([A-Za-z_][\w.]*)"
)


def kodu_ayikla(src: str) -> str:
    """Yorumları BOŞLUKLA doldurur — ofsetler korunur (blok eşleme bozulmasın).

    Zorunlu: bu deponun dosya başlıkları API adlarını yorumda ANIYOR
    (`SKStoreReviewController.requestReview(in:)` gibi). Ayıklanmazsa nöbet
    yorum satırını çağrı sanar.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        if src.startswith("//", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
        elif src.startswith("/*", i):
            j = src.find("*/", i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
        elif src[i] == '"':
            j = i + 1
            while j < n and src[j] != '"':
                if src[j] == "\\":
                    j += 1
                j += 1
            j = min(j + 1, n)
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
        else:
            i += 1
    return "".join(out)


def blok_sonu(kod: str, acilis: int) -> int:
    """`acilis` konumundaki `{` ile eşleşen `}` ofsetini döndürür."""
    derinlik = 0
    for i in range(acilis, len(kod)):
        if kod[i] == "{":
            derinlik += 1
        elif kod[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return len(kod)


def blok_araligi(kod: str, baslangic: int) -> tuple[int, int] | None:
    """`baslangic`tan sonraki ilk `{`in kapsadığı aralık."""
    a = kod.find("{", baslangic)
    if a < 0:
        return None
    return (a, blok_sonu(kod, a))


def kapsayan_func(kod: str, cagri: int) -> tuple[int, int] | None:
    """Çağrıyı kapsayan EN İÇTEKİ `func` gövdesi."""
    en_iyi = None
    for m in FUNC.finditer(kod):
        if m.start() > cagri:
            break
        ara = blok_araligi(kod, m.end())
        if ara and ara[0] < cagri < ara[1]:
            if en_iyi is None or ara[0] > en_iyi[0]:
                en_iyi = ara
    return en_iyi


def eylem_icinde(kod: str, cagri: int) -> bool:
    """Çağrı bir Button/tap kapanışının İÇİNDE mi?"""
    for m in EYLEM.finditer(kod):
        if m.start() > cagri:
            break
        ara = blok_araligi(kod, m.end())
        if ara and ara[0] < cagri < ara[1]:
            return True
    return False


def incele(ad: str, ham: str) -> list[str]:
    """Tek kaynağı denetler; ihlal listesi döndürür. Sentetik ve gerçek
    dosyalar AYNI yoldan geçer — mutasyon kanıtı ancak böyle geçerli olur."""
    kod = kodu_ayikla(ham)
    ihlaller: list[str] = []

    for m in CAGRI.finditer(kod):
        c = m.start()
        satir = kod[:c].count("\n") + 1

        # ── D) kullanıcı eylemi
        if eylem_icinde(kod, c):
            ihlaller.append(
                f"{ad}:{satir} → istem bir Button/tap kapanışının İÇİNDEN çağrılıyor. "
                f"Apple istemi bir eylemin karşılığı olarak sunulamaz; ayrıca "
                f"3/yıl bütçesi kullanıcının parmağına bırakılamaz."
            )
            continue

        # ── C) kalıcı durum
        if not KALICI.search(kod):
            ihlaller.append(
                f"{ad}:{satir} → çağrının dosyasında UserDefaults/AppStorage YOK. "
                f"3/yıl bütçesi bellekte tutulamaz: uygulama yeniden başlayınca "
                f"sayaç sıfırlanır ve aynı oyuncuya arka arkaya sorulur."
            )

        # ── B) koşulsuzluk
        govde = kapsayan_func(kod, c)
        if govde is None:
            ihlaller.append(
                f"{ad}:{satir} → çağrı bir `func` gövdesinin içinde değil "
                f"(top-level/otomatik yol). Kapı takılabilecek bir yer yok."
            )
            continue

        onek = kod[govde[0] : c]
        kapilar = ERKEN_CIKIS.findall(onek)
        if not kapilar:
            ihlaller.append(
                f"{ad}:{satir} → KOŞULSUZ istem: fonksiyon girişi ile çağrı arasında "
                f"tek bir erken-çıkış (`guard … else {{ return }}`) yok. İstem "
                f"tükenen bir bütçedir; kapısız harcanamaz."
            )
        elif all(SABIT_KAPI.search(k) for k in kapilar):
            ihlaller.append(
                f"{ad}:{satir} → kapı SABİT (`guard true else` / `if true`). "
                f"Sabit bir koşul kapı değildir; karar koda sabit olarak park edilemez."
            )

        # ── E) DEFTER OKUNMADAN YAZILAMAZ
        # Fonksiyonun yazdığı her anahtar için: çağrıdan ÖNCE o anahtardan
        # okunan bir değere bağlı erken-çıkış olmalı. Bu kural ALAKASIZ bir
        # `if` ile tatmin edilemez — B'nin mutasyonda kaçmasının sebebi oydu.
        govde_metni = kod[govde[0] : govde[1]]
        yazilan = {m.group(1) for m in YAZMA.finditer(govde_metni)}
        # Önekteki okumalar: anahtar → o anahtardan türeyen isimler.
        okunan: dict[str, set[str]] = {}
        for m in OKUMA_BAGLAMA.finditer(onek):
            okunan.setdefault(m.group(2), set()).add(m.group(1))

        for anahtar in sorted(yazilan):
            adlar = okunan.get(anahtar)
            if not adlar:
                continue  # yazılıyor ama bu fonksiyonda hiç okunmuyor → E kapsamı dışı
            bagli = any(
                re.search(rf"\b{re.escape(isim)}\b", k)
                for k in kapilar
                if not SABIT_KAPI.search(k)
                for isim in adlar
            )
            if not bagli:
                ihlaller.append(
                    f"{ad}:{satir} → DEFTER OKUNMADAN YAZILIYOR: `{anahtar}` "
                    f"kaydediliyor ve çağrıdan önce okunuyor ({', '.join(sorted(adlar))}), "
                    f"ama hiçbir erken-çıkış o değere BAĞLI değil. Sorduğunu deftere "
                    f"yazan kod, sormadan önce aynı defteri okumak zorundadır; "
                    f"yoksa 3/yıl tavanı uygulanamaz."
                )

    return ihlaller


# ═══ SENTETİK MUTANTLAR — dedektörün ayırt etme gücü burada kanıtlanır ═══

TEMIZ = """
import StoreKit
enum Ornek {
    static func iste(reason: EarnReason) {
        let d = UserDefaults.standard
        let earned = d.integer(forKey: KEarned)
        guard earned >= 12 else { return }
        var stamps = (d.array(forKey: KStamps) as? [Double]) ?? []
        guard stamps.count < 3 else { return }
        guard let scene = sahne() else { return }
        stamps.append(Date().timeIntervalSince1970)
        d.set(stamps, forKey: KStamps)
        AppStore.requestReview(in: scene)
    }
}
"""

MUTANTLAR = {
    "M1 koşulsuz çağrı": """
import StoreKit
enum Ornek {
    static func iste() {
        let d = UserDefaults.standard
        AppStore.requestReview(in: scene)
    }
}
""",
    "M2 sabit kapı": """
import StoreKit
enum Ornek {
    static func iste() {
        let d = UserDefaults.standard
        guard true else { return }
        AppStore.requestReview(in: scene)
    }
}
""",
    "M3 Button kapanışı": """
import StoreKit
struct V: View {
    var body: some View {
        Button {
            let d = UserDefaults.standard
            guard d.bool(forKey: "x") else { return }
            AppStore.requestReview(in: scene)
        } label: { Text("Rate") }
    }
}
""",
    "M4 kalıcı durum yok": """
import StoreKit
enum Ornek {
    static var sayac = 0
    static func iste() {
        guard sayac >= 12 else { return }
        AppStore.requestReview(in: scene)
    }
}
""",
    # M5 — B'nin tek başına KAÇIRDIĞI mutant. Defter yazılıyor ama okunmuyor;
    # geride alakasız ama GERÇEK bir kapı (`earned`) duruyor, yani "bir kapı
    # var" diyen bir nöbet burada yeşil kalır. Bütçe uygulanmaz.
    "M5 defter yazılıyor, okunmuyor": """
import StoreKit
enum Ornek {
    static func iste() {
        let d = UserDefaults.standard
        let earned = d.integer(forKey: KEarned)
        guard earned >= 12 else { return }
        var stamps = (d.array(forKey: KStamps) as? [Double]) ?? []
        guard let scene = sahne() else { return }
        stamps.append(Date().timeIntervalSince1970)
        d.set(stamps, forKey: KStamps)
        AppStore.requestReview(in: scene)
    }
}
""",
}

# Yorumda geçen API adı çağrı SANILMAMALI.
YORUM_TUZAGI = """
// SKStoreReviewController.requestReview(in:) iOS 18'de deprecated.
/* AppStore.requestReview(in: scene) */
enum Bos {}
"""


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def main() -> int:
    # ── 🔴 MUTASYON KAPISI: dedektör ÖNCE sentetik kaynaklarda sınanır.
    for ad, kaynak in MUTANTLAR.items():
        if not incele(ad, kaynak):
            print(f"🔴 DEDEKTÖR KÖR: mutant KAÇTI → {ad}")
            return 1
    if incele("TEMIZ", TEMIZ):
        print("🔴 DEDEKTÖR AŞIRI SIKI: temiz örnek kırmızıya düştü →")
        for i in incele("TEMIZ", TEMIZ):
            print(f"   ✕ {i}")
        return 1
    if CAGRI.search(kodu_ayikla(YORUM_TUZAGI)):
        print("🔴 DEDEKTÖR KÖR: yorum içindeki API adı çağrı sanılıyor.")
        return 1

    # ── 🔴 VAKUM: tarama gerçekten koştu mu?
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası görüldü — yol yanlış.")
        return 1

    ihlaller: list[str] = []
    cagri_yeri = 0
    for y in dosyalar:
        ham = y.read_text(encoding="utf-8", errors="replace")
        kod = kodu_ayikla(ham)
        n = len(CAGRI.findall(kod))
        if n == 0:
            continue
        cagri_yeri += n
        ihlaller.extend(incele(y.name, ham))

    # ── A) VARLIK — sıfır çağrı da kırmızıdır.
    if cagri_yeri == 0:
        print("🔴 PUAN İSTEMİ YOK: depoda tek bir `requestReview` çağrısı bulunamadı.")
        print("   Puan istemi ASO'yu besleyen ücretsiz kaldıraçtır; yokluğu bu")
        print("   dalganın kapattığı kusurdur ve geri sızmış görünüyor.")
        return 1

    if ihlaller:
        print(f"🔴 PUAN İSTEMİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ PUAN İSTEMİ TEMİZ")
    print(f"   · {len(dosyalar)} Swift dosyası tarandı · {cagri_yeri} istem çağrısı")
    print(f"   · {len(MUTANTLAR)} mutant yakalandı, temiz örnek geçti (dedektör sağlam)")
    print("   · Her çağrı: erken-çıkışla korunuyor · kalıcı sayaç var · eylem kapanışında değil")
    print("   ⚠ KAPSAM: `@Environment(\\.requestReview)` sarmalayıcısı bu nöbetten KAÇAR.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
