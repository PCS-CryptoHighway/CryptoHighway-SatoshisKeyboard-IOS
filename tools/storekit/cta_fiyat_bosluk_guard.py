#!/usr/bin/env python3
"""
CTA FİYAT-BOŞLUK NÖBETİ — fiyat BASAN satın-alma butonu, fiyat YOKKEN kapanır
(2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`PurchaseScreen.GoldTierRow` satın alma butonunun TEK kapısı şuydu:

    .buttonStyle(PrimaryCTAStyle())
    .disabled(justBought)

`price` yükleminde SIFIR kontrol vardı. Fiyat kaynağı
`CaravanTopupsViewModel.getLocalizedPrice(for:)` ve o fonksiyon StoreKit ürünü
yüklenene dek `"—"` döndürüyor. Yani oyuncu üzerinde **"—" yazan CANLI bir
altın buton** görüyor, basıyor, `buyItem` ürünü bulamıyor ve
`productUnavailable` hatasını okuyordu.

İKİZLERİ AYNI DOSYADA ZATEN KAPALIYDI — üç para satırının ikisi korumalıydı:
  · `SubscriptionTierCard.isPurchaseBlocked` → `.disabled(isActive || …)`
  · starter paketi `starterReady` → `.disabled(isPurchasing || !starterReady)`
Gold satırı değildi. [[feedback-ikiz-ekran]]

🔴 VE AYNI TURDA İKİ İKİZ DAHA ÇIKTI (kalem bunları yazmamıştı):
`PurchaseScreen.founderPackCard` ve `CaravanSection.founderOfferRail`.
İkisinin de etiketi `founderVM.displayPrice.isEmpty ? "GET" : displayPrice`
diyordu ama `FounderOfferViewModel.displayPrice` ürün yüklenmemişken `""`
DEĞİL `"—"` döndürür: ternary HİÇ ateşlenmiyor, kapsülde "—" yazıyor ve
buton `.disabled(founderVM.isPurchasing)` ile CANLI kalıyordu.

═══ YÜK TAŞIYAN AYRINTI ═════════════════════════════════════════════════════
İkizin yüklemi `price.isEmpty` — ama placeholder BOŞ DEĞİL, literal `"—"`.
`isPurchaseBlocked`in kopyala-yapıştır'ı bu kusuru **YAKALAMAZDI**. Bu yüzden
nöbetin iki ayrı hükmü var:

  H1  Fiyat basan her SATIN-ALMA CTA'sının `.disabled(…)` yükleminde bir
      fiyat-hazırlık terimi bulunur.
  H2  Placeholder'a AÇIK bir CTA'nın tek dayanağı `isEmpty` OLAMAZ —
      `"—"` boş değildir. Yükleminde ya literalin kendisi ya da yapısal
      kaynak (`storeProduct` / `products.contains` / `products.first` /
      `unknownProductIDs`) geçmelidir.
  H3  Kapı varsa SEBEP de söylenir: `offer.fault.storeNotReady`
      (sessiz ölü buton yok; ikizlerin BASTIĞI anahtarın aynısı).

═══ SAĞIRLIK KORUMASI ═══════════════════════════════════════════════════════
Placeholder literali burada ÇİVİLİ (`PLACEHOLDER`). Nöbet ile ViewModel
farklı literal kullanırsa nöbet sessizce sağırlaşırdı — o yüzden literalin
ViewModel'lerdeki dönüş değeriyle EŞİTLİĞİ ayrıca doğrulanır; tutmazsa
nöbet yeşil değil KIRMIZI verir.

⚠ KAPSAM (mazeret değil, borç): yalnız `View/Main/Purchase/` +
`NewComponents/Terminal/` altındaki `.swift` dosyaları ve yalnız SwiftUI
`Button` düğümleri. Satın almayı `Button` dışında bir yüzeyden (tap gesture,
custom control) başlatan bir CTA bu nöbetin GÖRÜŞ ALANINDA DEĞİLDİR.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

KAPSAM = [
    KAYNAK / "View" / "Main" / "Purchase",
    KAYNAK / "NewComponents" / "Terminal",
]

# 🔴 ÇİVİLİ PLACEHOLDER — ViewModel'lerle eşitliği aşağıda AYRICA ölçülür.
PLACEHOLDER = "—"

# Placeholder'ı DOĞURAN ViewModel'ler. Her biri `return "—"` taşımalı;
# taşımıyorsa ya kusur kapandı ya literal değişti — ikisi de nöbeti sağır
# bırakır, o yüzden ikisi de KIRMIZI.
FIYAT_VM = [
    KAYNAK / "ViewModel" / "CaravanTopupsViewModel.swift",
    KAYNAK / "ViewModel" / "CaravanViewModel.swift",
    KAYNAK / "ViewModel" / "FounderOfferViewModel.swift",
]

# Satın alma FİİLLERİ — bir Button'ı "satın-alma CTA'sı" yapan şey.
# Navigasyon kartı (`router.pushPurchase`) bilerek DIŞARIDA: fiyatı yokken
# kapatılması gereken şey ödeme yolu, gezinme yolu değil.
SATINALMA_FIILLERI = (
    r"\bbuyItem\s*\(",
    r"\bbuyDynamicPack\s*\(",
    r"\.\s*buy\s*[({]",
    r"\bonSubscribe\s*\(",
    r"iapManager\s*\.\s*purchase\s*\(",
    r"purchasePackAsync\s*\(",
    r"trackPurchaseStart\s*\(",
)

# Butonun FİYAT BASTIĞINI gösteren belirteçler.
FIYAT_BELIRTECI = re.compile(r"\bdisplayPrice\b|\bgetLocalizedPrice\b|\bprice\b")

# Fiyat-hazırlık terimleri. `isEmpty` KASTEN ayrı tutulur (H2).
YAPISAL_TERIMLER = (
    "storeProduct",
    "products.contains",
    "products.first",
    "unknownProductIDs",
    "purchasedProductsID.contains",
)
SEBEP_ANAHTARI = "offer.fault.storeNotReady"


# ─────────────────────────────────────────────────────────────── yardımcılar
def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — bir kusuru ANLATAN yorum onu ÇÖZMÜŞ sayılmasın.

    (Bu nöbetin ilk taslağı yorumları bırakıyordu ve `isPriceUnready`in
    DOC YORUMUNDA geçen `"—"` düzeltme sayılıyordu: kapı kendi kurulumunu
    ölçüyordu.)
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


ESLER = {"(": ")", "{": "}", "[": "]"}


def eslesen(src: str, i: int) -> int:
    """src[i] açılış karakteri → eşleşen kapanışın indexi (string-farkında)."""
    yigin = [src[i]]
    j = i + 1
    while j < len(src) and yigin:
        c = src[j]
        if c == '"':
            j += 1
            while j < len(src) and src[j] != '"':
                j += 2 if src[j] == "\\" else 1
        elif c in ESLER:
            yigin.append(c)
        elif c in ESLER.values():
            if yigin and ESLER[yigin[-1]] == c:
                yigin.pop()
            else:
                return j
        j += 1
    return j - 1


def ilk_gorunur(src: str, i: int) -> int | None:
    while i < len(src) and src[i] in " \t\r\n":
        i += 1
    return i if i < len(src) else None


def buton_birimi(src: str, bas: int) -> tuple[str, int]:
    """`Button` anahtarından başlayıp gövdeyi + ZİNCİRLENMİŞ modifier'ları yutar.

    `.disabled(…)` butonun gövdesinde değil ZİNCİRİNDE durur; zinciri
    kesen bir tarayıcı kusuru göremezdi.
    """
    i = bas + len("Button")
    while True:
        j = ilk_gorunur(src, i)
        if j is None:
            break
        c = src[j]
        if c in "({":
            i = eslesen(src, j) + 1
        elif c == ".":
            k = j + 1
            while k < len(src) and (src[k].isalnum() or src[k] == "_"):
                k += 1
            if k == j + 1:
                break
            m = ilk_gorunur(src, k)
            if m is not None and src[m] in "({":
                i = eslesen(src, m) + 1
            else:
                i = k
        elif src.startswith("label:", j):
            i = j + len("label:")
        else:
            break
    return src[bas:i], i


DECL = re.compile(
    r"^[ \t]*(?:@\w+(?:\([^)]*\))?[ \t]*)*"
    r"(?:private |fileprivate |internal |public |static |final )*"
    r"(struct|func|var) (\w+)",
    re.M,
)


def bildirimler(src: str) -> list[tuple[str, str, int, int, str]]:
    """(tur, ad, bas, son, bildirim_satiri) — gövdesi süslü parantezle sınırlı."""
    cikti = []
    for m in DECL.finditer(src):
        ac = src.find("{", m.end())
        if ac < 0:
            continue
        # `var x: Int = 0` gibi gövdesiz bildirimlerde bir sonraki `{` başka
        # bir düğümün olabilir; satır sonunu geçiyorsa bildirim sayılmaz.
        if "\n" in src[m.end() : ac] and src[m.end() : ac].strip() not in ("", ":"):
            if not re.fullmatch(r"[^\n{}]*", src[m.end() : ac]):
                continue
        son = eslesen(src, ac)
        cikti.append((m.group(1), m.group(2), m.start(), son, m.group(0)))
    return cikti


TANIM_VAR = re.compile(
    r"(?:private |fileprivate |internal |public )*var (\w+)\s*:\s*[^={\n]+\{"
)
TANIM_LET = re.compile(r"\blet (\w+)\s*=\s*([^\n]+)")


def tanim_haritasi(src: str) -> dict[str, str]:
    """Aynı dosyadaki tek-seviye sembol açılımı (`isPurchaseBlocked` → gövdesi)."""
    h: dict[str, str] = {}
    for m in TANIM_VAR.finditer(src):
        ac = src.index("{", m.end() - 1)
        h[m.group(1)] = src[ac : eslesen(src, ac) + 1]
    for m in TANIM_LET.finditer(src):
        h.setdefault(m.group(1), m.group(2))
    return h


def ac(metin: str, harita: dict[str, str]) -> str:
    """Metni içindeki sembollerin TANIMLARIYLA bir seviye genişletir."""
    parcalar = [metin]
    for ad in set(re.findall(r"\b\w+\b", metin)):
        if ad in harita:
            parcalar.append(harita[ad])
    return "\n".join(parcalar)


# ──────────────────────────────────────────────────────────────────── nöbet
def vm_taintleri() -> tuple[dict[str, set[str]], list[str]]:
    """ViewModel → placeholder DÖNDÜREN üye adları + parite hataları."""
    tablo: dict[str, set[str]] = {}
    hatalar: list[str] = []
    for y in FIYAT_VM:
        if not y.is_file():
            hatalar.append(f"{y.name} YOK — nöbetin fiyat kaynağı kaybolmuş.")
            continue
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        sinif = re.search(r"\bclass (\w+)", kod)
        if not sinif:
            hatalar.append(f"{y.name} içinde `class` bulunamadı.")
            continue
        uyeler: set[str] = set()
        for m in re.finditer(r"\b(?:func|var) (\w+)", kod):
            ac_i = kod.find("{", m.end())
            if ac_i < 0:
                continue
            govde = kod[ac_i : eslesen(kod, ac_i) + 1]
            if f'return "{PLACEHOLDER}"' in govde.replace(" ", " "):
                uyeler.add(m.group(1))
        if not uyeler:
            hatalar.append(
                f"{y.name}: `return \"{PLACEHOLDER}\"` bulunamadı — nöbetin "
                f"çivilediği literal ile ViewModel AYRIŞMIŞ (nöbet SAĞIR)."
            )
        tablo[sinif.group(1)] = uyeler
    return tablo, hatalar


def main() -> int:
    eksik = [k for k in KAPSAM if not k.is_dir()]
    if eksik:
        print(f"🔴 ÖLÇÜLEMEDİ: {[str(k) for k in eksik]} yok — yol yanlış.")
        return 1

    # ── SAĞIRLIK KORUMASI: literal ↔ ViewModel paritesi
    vm_tablo, parite_hatalari = vm_taintleri()
    if parite_hatalari:
        print(f"🔴 NÖBET SAĞIR — placeholder paritesi tutmuyor ({PLACEHOLDER!r}):\n")
        for h in parite_hatalari:
            print(f"   ✕ {h}")
        return 1

    # ── DEDEKTÖR KÖRLÜĞÜ: tarayıcı kendi temel işini yapabiliyor mu?
    ornek = 'Button { x() } label: { Text(price) }\n.disabled(a)\n.opacity(1)\nText("son")'
    birim, _ = buton_birimi(ornek, ornek.index("Button"))
    if ".disabled(a)" not in birim or ".opacity(1)" not in birim:
        print("🔴 DEDEKTÖR KÖR: modifier zinciri yutulamıyor.")
        return 1
    if 'Text("son")' in birim:
        print("🔴 DEDEKTÖR KÖR: tarayıcı komşu düğüme taşıyor.")
        return 1
    if FIYAT_BELIRTECI.search(kodu_ayikla("// price")):
        print("🔴 DEDEKTÖR KÖR: yorumdaki desen kod sayılıyor.")
        return 1

    dosyalar = sorted(y for k in KAPSAM for y in k.rglob("*.swift"))
    if len(dosyalar) < 5:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} kapsam dosyası bulundu — yol şüpheli.")
        return 1

    ctalar: list[dict] = []
    for y in dosyalar:
        ham = y.read_text(encoding="utf-8", errors="replace")
        kod = kodu_ayikla(ham)
        harita = tanim_haritasi(kod)
        decls = bildirimler(kod)

        # Bu dosyadaki ViewModel örnek adları → placeholder üyeleri
        tainted_ifade: list[re.Pattern] = []
        for sinif, uyeler in vm_tablo.items():
            for m in re.finditer(
                rf"var (\w+)\s*(?::\s*{sinif}\b|=\s*{sinif}\b)", kod
            ):
                for u in uyeler:
                    tainted_ifade.append(
                        re.compile(rf"\b{m.group(1)}\s*\.\s*{u}\b")
                    )
            for u in uyeler:
                tainted_ifade.append(re.compile(rf"\b{sinif}\.shared\s*\.\s*{u}\b"))

        for m in re.finditer(r"\bButton\s*[({]", kod):
            birim, son = buton_birimi(kod, m.start())
            genis = ac(birim, harita)

            # Kapsayan sembol: en içteki func/var (body ise struct adı).
            icten = [d for d in decls if d[2] <= m.start() <= d[3]]
            icten.sort(key=lambda d: d[3] - d[2])
            uye = next((d for d in icten if d[1] != "body"), None)
            yapi = next((d for d in icten if d[0] == "struct"), None)
            ad = (uye or yapi or ("?", y.stem, 0, len(kod), ""))[1]
            kapsayan = uye if uye and uye[0] != "struct" else (yapi or uye)

            # Enjekte edilen kapanış (`action()`) → fiil ÇAĞRI YERİNDEDİR.
            cagri_metni = ""
            if yapi and re.search(r"\baction\s*\(\s*\)|\bonSubscribe\b", birim):
                for dy in dosyalar:
                    dk = kodu_ayikla(dy.read_text(encoding="utf-8", errors="replace"))
                    for c in re.finditer(rf"\b{ad}\s*\(", dk):
                        kapali = eslesen(dk, c.end() - 1)
                        kuyruk = ilk_gorunur(dk, kapali + 1)
                        parca = dk[c.start() : kapali + 1]
                        if kuyruk is not None and dk[kuyruk] == "{":
                            parca += dk[kuyruk : eslesen(dk, kuyruk) + 1]
                        cagri_metni += parca

            if not any(re.search(f, genis + cagri_metni) for f in SATINALMA_FIILLERI):
                continue  # navigasyon/diğer — bu nöbetin konusu değil
            # Fiyat DOLAYLI da basılır: `SubscriptionTierCard`in etiketi
            # `Text(actionLabel)` ve `price` o computed var'ın İÇİNDEDİR.
            # Ham birime bakan bir tarama o kartı hiç görmezdi.
            if not FIYAT_BELIRTECI.search(genis):
                continue  # fiyat basmıyor

            # DOĞUŞTAN HAZIR: fiyat, opsiyonel-olmayan bir `Product`tan gelir
            # (kart zaten `if let product = …` içinde doğuyor). Muafiyet DAR:
            # birimdeki TÜM fiyat belirteçleri o bağın üzerinden okunmalı.
            urun_bagi = None
            if kapsayan:
                pm = re.search(r"(\w+)\s*:\s*Product\b(?!\?)", kapsayan[4] or "")
                if not pm:
                    bas_satir = kod[kapsayan[2] : kod.find("{", kapsayan[2]) + 1]
                    pm = re.search(r"(\w+)\s*:\s*Product\b(?!\?)", bas_satir)
                if pm:
                    urun_bagi = pm.group(1)
            if urun_bagi:
                hepsi = [
                    t
                    for t in FIYAT_BELIRTECI.finditer(genis)
                    if not genis[max(0, t.start() - len(urun_bagi) - 1) : t.start()]
                    .endswith(f"{urun_bagi}.")
                ]
                if not hepsi:
                    ctalar.append({"ad": ad, "dosya": y, "muaf": "Product bağı"})
                    continue

            # Placeholder'a AÇIK mı? (doğrudan VM üyesi ya da çağrı yerinden
            # `price:` argümanıyla gelen tainted ifade)
            tainted = any(p.search(genis) for p in tainted_ifade)
            if not tainted and yapi and re.search(r"\blet price\b|\bvar price\b", kod):
                for dy in dosyalar:
                    dk = kodu_ayikla(dy.read_text(encoding="utf-8", errors="replace"))
                    for c in re.finditer(rf"\b{ad}\s*\(", dk):
                        arg = dk[c.start() : eslesen(dk, c.end() - 1) + 1]
                        pa = re.search(r"price\s*:\s*([^\n]+)", arg)
                        if pa and "getLocalizedPrice" in pa.group(1):
                            tainted = True
            if not tainted and re.search(r"price\s*:\s*[^\n]*getLocalizedPrice", birim):
                tainted = True

            yuklemler = [
                birim[d.end() - 1 : eslesen(birim, d.end() - 1) + 1]
                for d in re.finditer(r"\.disabled\s*\(", birim)
            ]
            yuklem = ac(" ".join(yuklemler), harita)
            yapisal = [t for t in YAPISAL_TERIMLER if t in yuklem]
            bos_kontrolu = "isEmpty" in yuklem
            literal = f'"{PLACEHOLDER}"' in yuklem

            sebep_alani = kod[kapsayan[2] : kapsayan[3]] if kapsayan else kod
            sebep_var = SEBEP_ANAHTARI in sebep_alani

            ihlaller = []
            if not yuklemler:
                ihlaller.append("H1 `.disabled(…)` KAPISI YOK — fiyat yokken de basılır")
            elif not (yapisal or bos_kontrolu or literal):
                ihlaller.append(
                    f"H1 `.disabled({yuklem.strip()[:60]})` fiyat-hazırlık terimi taşımıyor"
                )
            elif tainted and bos_kontrolu and not (yapisal or literal):
                ihlaller.append(
                    f'H2 KAPI SAĞIR: tek dayanak `isEmpty` — placeholder "{PLACEHOLDER}" BOŞ DEĞİLDİR'
                )
            if not ihlaller and not sebep_var:
                ihlaller.append(f"H3 sebep satırı yok — `{SEBEP_ANAHTARI}` basılmıyor")

            ctalar.append(
                {
                    "ad": ad,
                    "dosya": y,
                    "tainted": tainted,
                    "yuklem": yuklem.strip()[:70],
                    "ihlaller": ihlaller,
                }
            )

    # 🔴 VAKUM: fiyat basan satın-alma CTA'sı HİÇ bulunamadıysa "ihlal yok"
    # iyi haber DEĞİLDİR — desen bozulmuş demektir.
    if not ctalar:
        print("🔴 VAKUM: fiyat BASAN satın-alma CTA'sı bulunamadı — tarayıcı bozuk.")
        return 1

    # 🔴 KAPSAM ÇÖKMESİ: bilinen üyeler sessizce listeden düşerse nöbet
    # "temiz" der ama artık bir şey ölçmüyordur.
    ZORUNLU = {
        "GoldTierRow",         # Gold sekmesi satırı — bu nöbetin doğum sebebi
        "SubscriptionTierCard",  # abonelik kartı (`isPurchaseBlocked` emsali)
        "PacksContent",        # starter paketi (`starterReady` emsali)
        "founderPackCard",     # Purchase→founder tam kartı
        "founderOfferRail",    # Terminal→founder rayı (yukarıdakinin ikizi)
        "dynamicPackCard",     # katalog paketleri (hpremium dahil)
    }
    bulunan = {c["ad"] for c in ctalar}
    kayip = ZORUNLU - bulunan
    if kayip:
        print(f"🔴 VAKUM: bilinen CTA'lar keşfedilemedi: {sorted(kayip)}")
        print(f"   bulunanlar: {sorted(bulunan)}")
        return 1

    kirmizi = [c for c in ctalar if c.get("ihlaller")]
    if kirmizi:
        print(f"🔴 FİYAT-BOŞLUK KAPISI OLMAYAN SATIN-ALMA CTA'SI: {len(kirmizi)}\n")
        for c in kirmizi:
            print(f"   ✕ {c['ad']}  ({c['dosya'].relative_to(IOS_KOK)})")
            for i in c["ihlaller"]:
                print(f"     · {i}")
        return 1

    olculen = [c for c in ctalar if not c.get("muaf")]
    print("✅ CTA FİYAT-BOŞLUK TEMİZ")
    print(f"   · {len(ctalar)} fiyat basan satın-alma CTA'sı keşfedildi")
    print(f"   · {len(olculen)} tanesi ölçüldü, hepsinde fiyat-hazırlık kapısı var")
    for c in ctalar:
        etiket = c.get("muaf") or ("placeholder'a açık" if c["tainted"] else "boş-açık")
        print(f"     – {c['ad']}: {etiket}")
    print(f"   ⚠ KAPSAM: yalnız View/Main/Purchase + NewComponents/Terminal, SwiftUI Button.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
