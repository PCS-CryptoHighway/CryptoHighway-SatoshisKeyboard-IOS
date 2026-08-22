#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KALICI CHROME'UN PARA HÜCRELERİ (GOLD + P1X)

═══ KUSUR NEYDİ ════════════════════════════════════════════════════════════
`HeaderView` 37 çağrı yerinde mount olan KALICI chrome'dur. İçindeki iki para
hücresi — `HeaderGoldCoin` (GOLD) ve `HeaderP1XCoin` (P1X) — YALNIZ
`legacyContent` adlı bir `@ViewBuilder` içinde çağrılıyordu. Ve `legacyContent`
tüm depoda TEK isabet veriyordu: kendi tanımı. Yani hiçbir gövde onu
çağırmıyordu.

Sonuç, derleyicinin göremediği bir sessizlikti: iki hücre DERLENİYOR, tip
denetiminden GEÇİYOR, testlerde "var" görünüyor — ama hiçbir ekranda
ÇİZİLMİYORDU. Oyuncu, oyunun her ekranının tepesinde duran barda kendi
parasını hiç görmüyordu.

Aynı sessizlik "MONEY IN" çapasını da yutuyordu: `HeaderGoldCoin` gövdesindeki
`low_gold_chip_view` / `low_gold_chip_tap` olayları ve
`router.pushPurchase(tab: .gold)` çağrısı ateşlenemez durumdaydı. Bu iki olayı
okuyan her pano SIFIR okuyordu — ve "kimse tıklamadı" ile "kod hiç koşmadı"
aynı şekle sahipti ([[feedback-vakum-basari]]).

═══ BU NÖBET NE ÖLÇER ══════════════════════════════════════════════════════
Metin araması DEĞİL, KAPSAM araması. Kaynak süzülüp (dize + yorum atılır)
küme parantezleriyle bir yığın kurulur; her `HeaderGoldCoin(` / `HeaderP1XCoin(`
ÇAĞRISI için o çağrıyı SARAN blokların açılış satırları çıkarılır. Sonra:

  H1  Çağrı `legacyContent` kapsamının içinde OLAMAZ (ölü kabuk).
  H2  Her iki hücre de İKİ dalda da çağrılmalı — `HeaderView.compactBody`
      (kompakt tek satır nav) VE `TopNavigatorBar` (Activity'nin tam barı).
      Tek dala eklemek ekranların bir kısmında hücreyi eksik bırakır.
  H3  Çağrı, başka bir `Button`ın etiketi içinde DOĞAMAZ. Hücrelerin kendi
      tap kapıları var (GOLD → Purchase, P1X → Wallet); bunlar barın
      `openSidebar()` jestinin içine gömülürse hangisinin kazandığı
      SwiftUI'ın çözümleme sırasına kalır — bir para kapısı belirsizliğe
      bırakılmaz.
  H4  Çapa hâlâ `HeaderGoldCoin` gövdesinde durmalı: `low_gold_chip_view`,
      `low_gold_chip_tap`, `router.pushPurchase(tab: .gold)`. Hücre canlanıp
      çapa sökülürse kazanç sıfır olurdu.
  H5  DONMUŞ KARAR: `showUPNL = false` ve `showStreakIndicator = false`.
      Bunlar "LFA-only launch" kararıdır; para hücresi açılırken Reader'ın
      kapattığı iki yüzey sessizce geri gelemez.
  H6  ALTIN YASASI, CANLI YÜZEYDE. `brandGold` YALNIZ KAZANILANA ayrılmış
      aksandır; `HeaderGoldCoin` gövdesi bir SATIN-ALMA CTA'sı taşıyor
      (`pushPurchase(tab: .gold)`), dolayısıyla altını süs olarak GİYEMEZ.
      Bu kural `altin_yasasi_guard`da da var — ama orada izin listesi bu
      satırı `OLU-YUZEY` diye mühürlemişti ("yüzey render EDİLEMİYOR").
      O ön kabul HÜCRE CANLANDIĞI AN geçersizleşti; mührün kendi metni bile
      "canlandırılırsa SATIN-ALINDI olarak sınıflandırılmalıdır" diyor.
      Bir kural, dayandığı ön kabul çürüdüğünde SESSİZ kalmamalı: burada
      ön kabulsüz, doğrudan ölçülür.

═══ VAKUM KORUMASI ═════════════════════════════════════════════════════════
"Okuyamadım" ile "canlı" AYNI ŞEKLE SAHİP OLAMAZ. Dosya yoksa, çok küçükse,
çapa sembolleri bulunamıyorsa ya da HİÇ çağrı yeri bulunamıyorsa nöbet
exit 0 değil exit 1 verir. Boş liste burada iyi haber değildir.

Kullanım:  python3 tools/numbers/chrome_para_hucresi_guard.py
Çıkış   :  0 = para hücreleri canlı · 1 = kusur ya da okunamadı
"""

import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

HEADER = os.path.join(KOK, "CryptoHighway", "NewComponents", "Activity", "HeaderView.swift")
TOPNAV = os.path.join(KOK, "CryptoHighway", "NewComponents", "Common", "TopNavigatorBar.swift")

# Para hücreleri — SEMBOL çapası (satır numarası değil; satır sessizce kayar).
HUCRELER = ("HeaderGoldCoin", "HeaderP1XCoin")

# Çapanın kendisi — hücre canlanır ama çapa sökülürse kazanç sıfırdır.
#
# 🔴 H4 GÜNCELLENDİ (2026-08-23) — İKİ KURAL ÇARPIŞTI, BİRİ BAYATTI.
#
# Bu nöbet `router.pushPurchase(tab: .gold)`ün HeaderGoldCoin gövdesinde
# DURMASINI şart koşuyordu. Ama `anayasa.json` GEREK-0872 tam tersini diyor:
# *"Bakiye okuması satın-alma butonuna dönüşemez; GOLD çipine dokunmak
# `pushPurchase` değil `showCurrencyPrimer` açmalı"* — ihlali *"oyuncu
# bakiyesine bakmak isterken mağazaya atılır; satış baskısı olarak okur."*
#
# ÇARPIŞMA ÖLÇÜLEREK ÇÖZÜLDÜ, oylanarak değil. H4'ün korkusu şuydu: "çapa
# giderse MONEY IN kazancı sıfırdır." Ölçüm o korkuyu çürüttü —
# `CurrencyPrimerSheet` kendi CTA'sında `router.pushPurchase(tab: .gold)`
# taşıyor. Yani Gold'a giden yol KAPANMIYOR, bir adım uzuyor ve dürüstleşiyor;
# emsal `ScoreHeading`in kendi yorumu da birebir bunu söylüyor.
#
# ⇒ Çapa artık BİÇİM değil VARIŞ olarak ölçülüyor: hücre ya doğrudan mağazayı
# açar YA DA primer'i açar (primer mağazayı taşır). İkisi de yoksa çapa
# gerçekten sökülmüştür ve H4 haklı olarak kırmızı yanar.
CAPA_IZLERI = (
    'AnalyticsManager.shared.track("low_gold_chip_view")',
    'AnalyticsManager.shared.track("low_gold_chip_tap")',
)

# Gold'a VARIŞ — biri yeterli. `showCurrencyPrimer` sayılır çünkü
# `CurrencyPrimerSheet` kendi CTA'sında `pushPurchase(tab: .gold)` taşıyor
# (ölçüldü 2026-08-23); primer'in o CTA'sı sökülürse bu kabul geçersizdir.
CAPA_VARIS = (
    "router.pushPurchase(tab: .gold)",
    "showCurrencyPrimer = true",
)

# ALTIN YASASI — `brandGold` yalnız KAZANILANA. Satın-alma CTA'sı taşıyan
# `HeaderGoldCoin` gövdesinde bulunamaz.
ALTIN_TOKEN = "brandGold"

# DONMUŞ KARAR — LFA-only launch (Reader kararı). Metin birebir korunur.
DONUK_BAYRAKLAR = (
    "private let showUPNL = false",
    "private let showStreakIndicator = false",
)

# Dosya gerçekten okundu mu? (boş/kırpık dosya "hiç isabet yok" ile aynı şekle
# sahip olmasın — bu depoda okuma sessizce boş dönebiliyor.)
ASGARI_BOYUT = 2000


# ── Kaynak süzme ────────────────────────────────────────────────────────────

def suz(kaynak: str, dizeleri_koru: bool = False) -> str:
    """Yorumları (ve istenirse dizeleri) BOŞLUKLA doldurur; indeks hizası korunur.

    🔴 BU FONKSİYON BİR DERSİN KAYDIDIR. İlk sürüm H6'yı HAM kaynakta
    ölçüyordu ve düzeltmenin YANINA yazılan gerekçe yorumu `brandGold`
    kelimesini anıyordu — kapı, kusur GİDERİLDİKTEN sonra da kırmızı kaldı.
    Yani kapı kodu değil KENDİ NESRİNİ ölçüyordu. Aynı tuzağın tersi de
    geçerli: bir yorumda geçen `HeaderGoldCoin()` bir "çağrı yeri" gibi
    görünür ve kusur dururken kapıyı YEŞİL yapardı.
    Kural: kapı YORUMU ASLA kanıt saymaz.

    İki kip gerekiyor, çünkü iki soru farklı:
      • `dizeleri_koru=False` — kapsam/çağrı analizi. Dize içindeki `{`
        parantez derinliğini bozardı, o yüzden dizeler de silinir.
      • `dizeleri_koru=True`  — `track("low_gold_chip_view")` gibi KANIT
        dizelerini arayan denetimler. Yorum gider, dize kalır.

    Her iki kipte de uzunluk birebir korunur: aynı indeksler iki metinde de
    aynı yeri gösterir.
    """
    cikti = []
    i = 0
    n = len(kaynak)
    while i < n:
        c = kaynak[i]
        if c == "/" and i + 1 < n and kaynak[i + 1] == "/":
            while i < n and kaynak[i] != "\n":
                cikti.append(" ")
                i += 1
            continue
        if c == "/" and i + 1 < n and kaynak[i + 1] == "*":
            derinlik = 1
            cikti.append("  ")
            i += 2
            while i < n and derinlik > 0:
                if kaynak[i] == "/" and i + 1 < n and kaynak[i + 1] == "*":
                    derinlik += 1
                    cikti.append("  ")
                    i += 2
                    continue
                if kaynak[i] == "*" and i + 1 < n and kaynak[i + 1] == "/":
                    derinlik -= 1
                    cikti.append("  ")
                    i += 2
                    continue
                cikti.append("\n" if kaynak[i] == "\n" else " ")
                i += 1
            continue
        if c == '"':
            cikti.append('"' if dizeleri_koru else " ")
            i += 1
            while i < n:
                if kaynak[i] == "\\" and i + 1 < n:
                    cikti.append(kaynak[i:i + 2] if dizeleri_koru else "  ")
                    i += 2
                    continue
                if kaynak[i] == '"':
                    cikti.append('"' if dizeleri_koru else " ")
                    i += 1
                    break
                if dizeleri_koru:
                    cikti.append(kaynak[i])
                else:
                    cikti.append("\n" if kaynak[i] == "\n" else " ")
                i += 1
            continue
        cikti.append(c)
        i += 1
    return "".join(cikti)


def kapsam_haritasi(temiz: str):
    """Her karakter indeksi için, onu SARAN blokların açılış satır no'ları.

    Küme parantezi yığını tutulur; `{` görülünce o parantezin bulunduğu satır
    yığına itilir, `}` görülünce çıkarılır. Böylece herhangi bir çağrının
    hangi bloğun içinde doğduğu satır ARAMADAN değil KAPSAMDAN okunur.
    """
    satir_no = 0
    yigin = []
    harita = {}
    for idx, ch in enumerate(temiz):
        harita[idx] = (satir_no, tuple(yigin))
        if ch == "\n":
            satir_no += 1
        elif ch == "{":
            yigin.append(satir_no)
        elif ch == "}":
            if yigin:
                yigin.pop()
    harita[len(temiz)] = (satir_no, tuple(yigin))
    return harita


def cagri_yerleri(temiz: str, satirlar, sembol: str):
    """`Sembol(` ÇAĞRILARI (tanım/deklarasyon DEĞİL) + saran blok satırları."""
    bulunan = []
    for m in re.finditer(re.escape(sembol) + r"\s*\(", temiz):
        bas = m.start()
        onceki = temiz[max(0, bas - 40):bas]
        # `struct HeaderGoldCoin: View {` bir tanımdır, çağrı değil.
        if re.search(r"\b(struct|class|enum|extension|protocol)\s+$", onceki):
            continue
        bulunan.append(bas)
    return bulunan


def saran_satirlar(harita, satirlar, idx):
    """Çağrıyı saran blokların AÇILIŞ satırları — KOD kopyasından.

    Satır metni bir eşleşme kanıtı olarak kullanılacağı için (`Button`,
    `label:`, `var compactBody`…) yorumsuz kopya verilmelidir: bir açılış
    satırının sonundaki `// Button ...` yorumu, kapıyı kodun söylemediği bir
    şeye ikna ederdi.
    """
    _, yigin = harita[idx]
    return [satirlar[ln].strip() for ln in yigin if 0 <= ln < len(satirlar)]


# ── Nöbet ───────────────────────────────────────────────────────────────────

def oku(yol, hatalar):
    if not os.path.isfile(yol):
        hatalar.append("🔴 VAKUM: dosya YOK — %s. 'Okuyamadım' ile 'canlı' aynı"
                       " şekle sahip olamaz." % os.path.relpath(yol, KOK))
        return None
    with open(yol, "r", encoding="utf-8") as f:
        ham = f.read()
    if len(ham) < ASGARI_BOYUT:
        hatalar.append("🔴 VAKUM: %s yalnız %d bayt (< %d) — kırpık okuma,"
                       " sessiz yeşile çevrilmez."
                       % (os.path.relpath(yol, KOK), len(ham), ASGARI_BOYUT))
        return None
    return ham


def main():
    hatalar = []
    notlar = []

    ham_header = oku(HEADER, hatalar)
    ham_topnav = oku(TOPNAV, hatalar)
    if ham_header is None or ham_topnav is None:
        for h in hatalar:
            print(h)
        return 1

    # ── VAKUM: çapa sembolleri gerçekten KODDA mı? Biri kaybolduysa nöbet
    #    kördür — sessizce "isabet yok, demek ki temiz" DEMEZ.
    #    Yorumsuz kopyada aranır: bu turda `legacyContent` ve `HeaderGoldCoin`
    #    adları mühür yorumlarında da geçiyor; bir çapanın YORUMDA yaşaması
    #    onun kodda durduğu anlamına gelmez.
    kod_h = suz(ham_header, dizeleri_koru=True)
    kod_t = suz(ham_topnav, dizeleri_koru=True)
    capalar = [
        (HEADER, kod_h, "legacyContent"),
        (HEADER, kod_h, "private var compactBody"),
        (HEADER, kod_h, "struct HeaderGoldCoin"),
        (HEADER, kod_h, "struct HeaderP1XCoin"),
        (HEADER, kod_h, "var body"),
        (TOPNAV, kod_t, "struct TopNavigatorBar"),
        (TOPNAV, kod_t, "var body"),
    ]
    for yol, ham, sembol in capalar:
        if sembol not in ham:
            hatalar.append("🔴 VAKUM: çapa sembolü KAYIP — `%s` (%s). Nöbet bu"
                           " dosyayı çözümleyemez; yeşil basmak yalan olur."
                           % (sembol, os.path.relpath(yol, KOK)))
    if hatalar:
        for h in hatalar:
            print(h)
        return 1

    temiz_header = suz(ham_header)
    temiz_topnav = suz(ham_topnav)
    # Yorumsuz ama DİZELİ kopya — kanıt dizelerini (H4) ve kimlikleri (H5, H6)
    # burada ararız; yorumda geçen bir sembol kanıt DEĞİLDİR.
    kod_header = suz(ham_header, dizeleri_koru=True)
    # VAKUM: iki süzgeç de indeks hizasını korumalı; korumazsa aşağıdaki
    # bölge dilimleri sessizce kayar ve nöbet yanlış yeri ölçer.
    if len(kod_header) != len(ham_header) or len(temiz_header) != len(ham_header):
        print("🔴 VAKUM: süzgeç indeks hizasını bozdu (%d / %d / %d) —"
              " bölge dilimleri güvenilmez."
              % (len(ham_header), len(temiz_header), len(kod_header)))
        return 1
    # 🔴 Satır listeleri KOD kopyasından: `saran_satirlar` bu metinlerde
    # `Button` / `label:` / `var compactBody` arıyor ve bir YORUM kapıyı
    # yanıltmamalı. Ham satırlar yalnız İNSAN mesajı için tutulur.
    sat_header = kod_header.split("\n")
    sat_topnav = suz(ham_topnav, dizeleri_koru=True).split("\n")
    har_header = kapsam_haritasi(temiz_header)
    har_topnav = kapsam_haritasi(temiz_topnav)

    # `legacyContent`in AÇILIŞ satırı — kapsam kıyası bu satır numarasıyla
    # yapılır (metinle değil): saran blok yığınında bu satır varsa çağrı ölü
    # kabuğun içindedir.
    legacy_satir = None
    for i, s in enumerate(kod_header.split("\n")):
        if re.search(r"\bvar\s+legacyContent\b", s):
            legacy_satir = i
            break
    if legacy_satir is None:
        print("🔴 VAKUM: `legacyContent` tanımı bulunamadı — kapsam kıyası"
              " yapılamaz.")
        return 1

    # ── Çağrı yerlerini topla
    canli = {h: {"compactBody": 0, "TopNavigatorBar": 0} for h in HUCRELER}
    olu = {h: 0 for h in HUCRELER}
    toplam_cagri = 0

    for sembol in HUCRELER:
        # --- HeaderView.swift
        for idx in cagri_yerleri(temiz_header, sat_header, sembol):
            toplam_cagri += 1
            saranlar = saran_satirlar(har_header, sat_header, idx)
            _, yigin = har_header[idx]
            cagri_satir = har_header[idx][0] + 1
            if legacy_satir in yigin:
                olu[sembol] += 1
                notlar.append(
                    "     ✕ %s() → `legacyContent` kapsamında (HeaderView.swift:%d)"
                    " — ÇİZİLMİYOR." % (sembol, cagri_satir))
                continue
            # H3 — başka bir Button'ın etiketi içinde doğmasın.
            gomulu = [s for s in saranlar
                      if re.search(r"\bButton\b", s) or re.search(r"\blabel:\s*\{", s)]
            if gomulu:
                hatalar.append(
                    "🔴 H3 %s() bir Button etiketinin İÇİNDE (HeaderView.swift:%d):"
                    " `%s`. Para kapısı barın openSidebar() jestine gömülemez."
                    % (sembol, cagri_satir, gomulu[-1][:70]))
                continue
            if any(re.search(r"\bvar\s+compactBody\b", s) for s in saranlar):
                canli[sembol]["compactBody"] += 1
            else:
                notlar.append(
                    "     ⓘ %s() HeaderView.swift:%d — canlı ama `compactBody`"
                    " kapsamında değil." % (sembol, cagri_satir))

        # --- TopNavigatorBar.swift
        for idx in cagri_yerleri(temiz_topnav, sat_topnav, sembol):
            toplam_cagri += 1
            saranlar = saran_satirlar(har_topnav, sat_topnav, idx)
            cagri_satir = har_topnav[idx][0] + 1
            gomulu = [s for s in saranlar
                      if re.search(r"\bButton\b", s) or re.search(r"\blabel:\s*\{", s)]
            if gomulu:
                hatalar.append(
                    "🔴 H3 %s() bir Button etiketinin İÇİNDE"
                    " (TopNavigatorBar.swift:%d): `%s`. Para kapısı barın"
                    " openSidebar() jestine gömülemez."
                    % (sembol, cagri_satir, gomulu[-1][:70]))
                continue
            if any(re.search(r"\bstruct\s+TopNavigatorBar\b", s) for s in saranlar):
                canli[sembol]["TopNavigatorBar"] += 1

    # ── VAKUM: hiç çağrı yeri bulunamadıysa "temiz" demek YALANDIR.
    if toplam_cagri == 0:
        print("🔴 VAKUM: iki dosyada HİÇ `HeaderGoldCoin(`/`HeaderP1XCoin(`"
              " çağrısı bulunamadı — süzgeç ya da kapsam çözümleyicisi bozuk.")
        return 1

    # ── H1 + H2
    for sembol in HUCRELER:
        for dal in ("compactBody", "TopNavigatorBar"):
            if canli[sembol][dal] == 0:
                hatalar.append(
                    "🔴 %s HİÇBİR canlı gövdeden çağrılmıyor — dal: %s."
                    " (ölü `legacyContent` kapsamındaki çağrı sayısı: %d)"
                    % (sembol, dal, olu[sembol]))

    # ── H4 — çapa hâlâ HeaderGoldCoin gövdesinde mi?
    gold_bas = kod_header.find("struct HeaderGoldCoin")
    gold_son = kod_header.find("struct HeaderP1XCoin")
    if gold_bas < 0 or gold_son < 0 or gold_son <= gold_bas:
        print("🔴 VAKUM: `struct HeaderGoldCoin` bölgesi sınırlanamadı.")
        return 1
    # 🔴 Bölge KOD kopyasından alınır, ham kaynaktan DEĞİL: bu turda yazılan
    # gerekçe yorumu hem `brandGold`u hem `pushPurchase(tab: .gold)`i anıyor.
    # Ham kaynak ölçülseydi H4 bir YORUM sayesinde yeşil, H6 bir YORUM
    # yüzünden kırmızı kalırdı — ikisi de kapının kendi nesrini ölçmesidir.
    gold_govde = kod_header[gold_bas:gold_son]
    for iz in CAPA_IZLERI:
        if iz not in gold_govde:
            hatalar.append(
                "🔴 H4 MONEY IN çapası SÖKÜLMÜŞ — `%s` artık HeaderGoldCoin"
                " gövdesinde yok. Hücre canlanıp çapa gidince kazanç sıfırdır."
                % iz)

    # H4-VARIŞ — Gold'a giden BİR yol olmalı; BİÇİMİ serbest (yukarıdaki not).
    if not any(v in gold_govde for v in CAPA_VARIS):
        hatalar.append(
            "🔴 H4 VARIŞ YOK — `HeaderGoldCoin` gövdesinde ne doğrudan mağaza"
            " (`pushPurchase(tab: .gold)`) ne primer (`showCurrencyPrimer`)"
            " çağrısı var. Gold'a giden yol tamamen kapanmış: hücre canlı ama"
            " MONEY IN kazancı sıfır.")

    # 🔴 VE PRIMER KABULÜNÜN ÖN ŞARTI ÖLÇÜLÜR — kabul körlemesine verilmez.
    # `showCurrencyPrimer`i "varış" saymamızın TEK gerekçesi primer'in kendi
    # CTA'sında mağazayı taşıması. O CTA sökülürse bu nöbet, GEREK-0872 uğruna
    # MONEY IN çapasını sessizce kaybetmiş olurdu.
    if "showCurrencyPrimer = true" in gold_govde:
        primer = os.path.join(
            KOK, "CryptoHighway", "NewComponents", "Common", "CurrencyPrimerSheet.swift")
        if not os.path.exists(primer):
            hatalar.append(
                "🔴 H4 ÖLÇÜLEMEDİ — `HeaderGoldCoin` primer'e güveniyor ama"
                " `CurrencyPrimerSheet.swift` bulunamadı; varış kanıtlanamaz.")
        elif "pushPurchase(tab: .gold)" not in open(primer, encoding="utf-8").read():
            hatalar.append(
                "🔴 H4 ZİNCİR KIRIK — `HeaderGoldCoin` primer'e yönlendiriyor ama"
                " `CurrencyPrimerSheet` artık `pushPurchase(tab: .gold)` taşımıyor."
                " Gold'a giden yol iki adımda KAYBOLMUŞ olur.")

    # ── H6 — altın yasası, CANLI yüzeyde (ön kabulsüz ölçüm).
    # `gold_govde` yalnız `struct HeaderGoldCoin` bölgesidir: satın-alma
    # CTA'sını taşıyan yüzeyin TA KENDİSİ. Aynı dosyadaki başka yüzeylerin
    # altını bu kapıyı ilgilendirmez.
    if ALTIN_TOKEN in gold_govde:
        hatalar.append(
            "🔴 H6 ALTIN SATIN-ALMA CTA'SINDA — `%s`, `HeaderGoldCoin` gövdesinde."
            " Bu yüzey `pushPurchase(tab: .gold)` taşıyor; altın YALNIZ"
            " KAZANILANA ayrılmıştır. Emsal satın-alma aksanı: brandCyan →"
            " brandBlue (CurrencyPrimerSheet / CaravanSection)." % ALTIN_TOKEN)

    # ── H5 — donmuş LFA-only karar
    for bayrak in DONUK_BAYRAKLAR:
        if bayrak not in kod_header:
            hatalar.append(
                "🔴 H5 DONMUŞ KARAR DEĞİŞMİŞ — `%s` kayboldu. Para hücresi"
                " açılırken Reader'ın kapattığı yüzey sessizce geri gelemez."
                % bayrak)

    # ── Hüküm
    if hatalar:
        print("🔴 CHROME PARA HÜCRESİ — %d kusur:" % len(hatalar))
        for h in hatalar:
            print("   " + h)
        for n in notlar:
            print(n)
        print("   ⓘ ölçülen çağrı yeri: %d · canlı harita: %s"
              % (toplam_cagri,
                 " · ".join("%s{compact:%d, tam:%d}"
                            % (s, canli[s]["compactBody"], canli[s]["TopNavigatorBar"])
                            for s in HUCRELER)))
        return 1

    print("✅ CHROME PARA HÜCRESİ: GOLD + P1X iki dalda da canlı "
          "(compact %d/%d · tam bar %d/%d), çapa yerinde, donuk bayraklar sağlam "
          "— %d çağrı yeri ölçüldü."
          % (canli["HeaderGoldCoin"]["compactBody"], canli["HeaderP1XCoin"]["compactBody"],
             canli["HeaderGoldCoin"]["TopNavigatorBar"], canli["HeaderP1XCoin"]["TopNavigatorBar"],
             toplam_cagri))
    return 0


sys.exit(main())
