#!/usr/bin/env python3
"""
DROP MERDİVENİ AYNASI — ekrandaki oran ile sunucudaki oran (2026-09-09)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucunun gerçek matematiği:

    lfa.config.ts     BASE_DROP_RATES.Basic = 1.00      ← birim YÜZDE
    lfa.waterfall.ts  const roll = Math.random() * 100;
                      threshold += dBasic;  … return "None";

Yani taban %1,00. Yanındaki `// 100%` yorumu KODU TAKLİT EDEN yorumdur ve
hatanın tohumu odur ([[feedback_yorum_kodu_taklit_eder]]).

Üç ekran o sayıyı ayrı ayrı yazıyordu ve İKİSİ YANLIŞTI:

  · `PurchaseScreen` → `LFADropRatesSection`   "Common … 100%"   ← 100 KAT
  · `LFATutorialView` → drop oranları bölümü   "100%."           ← 100 KAT
  · `StreakHubView`  → `dropTiers`             `Basic 1.00`      ← DOĞRU

Ve doğru olan ekran, ödeme kararının verildiği ekran DEĞİLDİ: yanlış satır
abonelik paywall'ının gövdesinde, `SubscriptionCompareStrip`in hemen
altında duruyordu. Üstelik paywall'ın kendi merdiveni kendini çürütüyordu:
100 + 0,0999 + 0,0099 + 0,0009 + 0,00009 = **%100,11** — bir olasılık
tablosu %100'ü aşamaz.

İKİNCİ VE DAHA SESSİZ KUSUR: Σ taban = %1,11079 ⇒ vuruşların **%98,88921**'i
BOŞ döner. Bu sayı oyunun HİÇBİR yüzeyinde yazmıyordu (kapsam: tüm .swift +
EN/TR tabloları + ContentPacks + AppStoreSubmission; yöntem: büyük/küçük
harf duyarsız arama — no drop · nothing drops · eli boş · hiçbir şey ·
düşmeyebilir · "None" · 98.8 · 98,8 · 98.9 · 98,9 → **0 açıklama**).
Söylenmeyen olasılık, oyuncunun SESSİZCE kaybettiği bilgidir; T10 gereği
zorluk gizlenemez, satılamaz.

═══ NİYE BU NÖBET DOĞDU (kapı sayımı) ═══════════════════════════════════════
Bu ayrışmayı ölçen HİÇBİR kapı yoktu. İki iOS↔sunucu aynası var —
`lfa_sabit_aynasi_guard` (Onegetsu +10 · 1,9 sn) ve `drop_carpan_aynasi_guard`
(combo çarpanı formülü) — ve BİRİNCİSİ kendi KAPSAM bloğunda bunu adıyla
yazıyordu: *"BASE_DROP_RATES … bu nöbet göremez."* Görülmeyen adıyla
yazılmıştı ama kapıya dönüşmemişti.
`tools/` altında `0.0999 · BASE_DROP_RATES · dropTiers · DropRateRow` araması
3 isabet verdi ve ÜÇÜ DE metindi (izin listesi · kapsam yorumu · arşiv notu):
çalışan sıfır kapı ([[feedback_varlik_sorgusu_kordur]] — varlık sorusu kördür).

═══ ÇİVİLENEN YASALAR ═══════════════════════════════════════════════════════
Y1 · MERDİVEN AYNASI
     Sunucunun `BASE_DROP_RATES` tablosu, ÜÇ iOS yüzeyinde tier tier BİREBİR
     basılmalı (paywall tablosu · el kitabı · streak kartı) + rehber modalı
     (`guide.drop.i2/i3`) küme olarak aynı sayıları taşımalı.
     ⚠ Tolerans YOK (1e-9): "%0,1" gibi bir yuvarlama da ayrışmadır.

Y2 · HİÇBİRİ SATIRI
     P(None) = 100 − Σ taban = %98,88921. Yüzeylerin HEPSİ bu sayıyı yazmalı
     (1 ondalık, ±0,05). Yokluğu ihlaldir — ve yumuşak dil ("bazen
     düşmeyebilir") sayının YERİNE GEÇEMEZ, çünkü kapı SAYIYA bakar.
     Streak kartında ayrıca RENDER çapası aranır: tabloda anahtarın VAR
     OLMASI, ekranda basıldığı anlamına gelmez.

Y3 · TOPLAM ≤ %100
     Her yüzeyin bastığı tier yüzdelerinin toplamı 100'ü AŞAMAZ. Bu yasa
     aynadan BAĞIMSIZDIR: sunucu okunamasa bile bir olasılık tablosunun
     kendi içindeki yalanı yakalar (canlı hâli %100,11 idi).

Y4 · KANONİK AD
     Yüzeylerdeki tier adları sunucunun BASE_DROP_RATES anahtar kümesiyle
     aynı olmalı. "Common" diye bir kademe YOKTU — paywall ile streak kartı
     aynı kademeye iki ayrı ad veriyordu.

Y5 · İKİ DİL AYNI TURDA
     Merdivenin her anahtarı EN ve TR tablolarında VAR olmalı ve iki dilden
     okunan SAYILAR eşit olmalı ([[feedback_ikiz_ekran]] — tek dilde
     kapatılan kusur ikizinde yaşar; TR ondalık ayıracı `,`dır).

═══ YÖNTEM ══════════════════════════════════════════════════════════════════
· Swift ve TS METİN olarak okunur, DERLENMEZ (nöbet iOS build'ine bağlanmaz).
· Yorumlar `tools/ortak/kaynak.yorumsuz` ile sökülür, `.strings` kayıtları
  `strings_kayitlari` ile ÇIPALI okunur (`// "a" = "b";` ölü kayıttır).
  Sökücünün kendisi de sınanır — DEDEKTÖR SAĞLAM bloğu.
· Çapa SEMBOLDÜR, satır DEĞİL ([[feedback_satir_referansi_curur]]):
  `LFADropRatesSection` · `dropTiers` · `lfa.tut.rates.title` bölümü.
· 🔴 VAKUM: "okuyamadım" ile "uyumlu" ASLA aynı şekle sahip olmaz. Dosya yok,
  sembol yok, sayı çıkarılamadı — hepsi çıkış 1'dir, çıkış 0 DEĞİL.

⚠ KAPSAM — GÖRÜLMEYENLER ADIYLA YAZILIR
· `StreakHubView`in EKRANA BASTIĞI metin `formatTierRate` ile yuvarlanır
  (0,0999 → "0.10%"). Bu nöbet KAYNAK SABİTİNİ (`baseRate:`) çiviler,
  biçimlendiriciyi DEĞİL; biçimlendiricinin kendi mührü §7b.5'tedir.
· `applyComboBonus` (combo'nun oranı yükseltmesi) BURADA ölçülmez —
  `drop_carpan_aynasi_guard`ın kalemidir.
· Sunucu SAYISI bu nöbetin konusu değildir ve DEĞİŞTİRİLEMEZ: LFA mekaniği
  anayasa ile DONUK, değer `tests/lfa/lfa-freeze.test.ts` ve
  `tests/lfa/serelti-davranisi.test.ts` ile çivili. Ayrışmada düzeltilecek
  olan EKRANDAKİ SAYIDIR. "Ayrışmada suçlu backend'dir" refleksi bu vakanın
  İSTİSNASIDIR — aksi hâlde her Omegatsu'ya garantili Gold/Scroll musluğu
  açılır.

Çıkış kodu: ihlal ya da ölçememe varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / "tools" / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

PAYWALL = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Purchase" / "PurchaseScreen.swift"
ELKITABI = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFATutorialView.swift"
STREAK = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Streak" / "StreakHubView.swift"
TABLOLAR = {
    "en": IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings",
    "tr": IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings",
}
SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]

TIER_TOL = 1e-9      # tier oranı: yuvarlama YOK
NONE_TOL = 0.05      # "hiçbiri": ekranda 1 ondalıkla basılır (98,88921 → 98,9)

# TR ondalık ayıracı `,` ve `%` işareti SAYININ ÖNÜNDEDİR — iki dil için iki
# desen. Tek desenle okumak TR'de sessizce 0 isabet verirdi (vakum).
EN_YUZDE = re.compile(r"([0-9]+(?:[.,][0-9]+)?)\s*%")
TR_YUZDE = re.compile(r"%\s*([0-9]+(?:[.,][0-9]+)?)")


def yuzdeler(deger: str, dil: str) -> list[float]:
    desen = TR_YUZDE if dil == "tr" else EN_YUZDE
    return [float(h.replace(",", ".")) for h in desen.findall(deger)]


def govde(kod: str, imza: str) -> str | None:
    """`imza`dan sonraki ilk `{ … }` bloğunu brace eşleyerek döndürür."""
    i = kod.find(imza)
    if i < 0:
        return None
    a = kod.find("{", i)
    if a < 0:
        return None
    d = 0
    for j in range(a, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[a:j + 1]
    return None


def dizi(kod: str, imza: str) -> str | None:
    """`imza` = ATAMASINDAN sonraki `[ … ]` bloğunu bracket eşleyerek döndürür.

    ⚠ `=` ARANIR, doğrudan `[` DEĞİL: `let dropTiers: [DropTierInfo] = [ … ]`
    satırında ilk `[` TİP ANOTASYONUDUR ve hemen kapanır. İlk yazımda öyleydi
    ve nöbet "hiçbir DropTierInfo okunamadı" diyerek KIRMIZI düştü — vakum
    dalı doğru çalıştı, çapa yanlıştı.
    """
    i = kod.find(imza)
    if i < 0:
        return None
    e = kod.find("=", i)
    if e < 0:
        return None
    a = kod.find("[", e)
    if a < 0:
        return None
    d = 0
    for j in range(a, len(kod)):
        if kod[j] == "[":
            d += 1
        elif kod[j] == "]":
            d -= 1
            if d == 0:
                return kod[a:j + 1]
    return None


def esit(a: float, b: float, tol: float) -> bool:
    return abs(a - b) <= tol


def main() -> int:
    ihlaller: list[str] = []
    olculen: list[str] = []

    # ═══ DEDEKTÖR SAĞLAM MI (kapının kendi körlüğü) ══════════════════════
    if "DropRateRow" in yorumsuz('// DropRateRow(tier: "Common", chance: "100%")'):
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk — sahte yeşil riski.")
        return 1
    if strings_kayitlari('// "a" = "b";\n"c" = "d";\n') != {"c": "d"}:
        print("🔴 DEDEKTÖR KÖR: .strings okuyucu ÇIPASIZ — ölü kayıt canlı sayılır.")
        return 1
    if govde("struct X { let a = 1 }", "struct X") != "{ let a = 1 }":
        print("🔴 DEDEKTÖR KÖR: brace eşleyici bozuk.")
        return 1
    if dizi("let t = [ A(1), B(2) ]", "let t") != "[ A(1), B(2) ]":
        print("🔴 DEDEKTÖR KÖR: bracket eşleyici bozuk.")
        return 1
    # Tip anotasyonu tuzağı — bu satır olmasaydı çapa sessizce boş dizi okurdu.
    if dizi("let t: [T] = [ A(1) ]", "let t") != "[ A(1) ]":
        print("🔴 DEDEKTÖR KÖR: bracket eşleyici TİP ANOTASYONUNU dizi sanıyor.")
        return 1
    if yuzdeler("%98,9'unda", "tr") != [98.9] or yuzdeler("98.9% of taps", "en") != [98.9]:
        print("🔴 DEDEKTÖR KÖR: yüzde okuyucu iki dilden birini görmüyor.")
        return 1
    if yuzdeler("%98,9", "en") != []:
        print("🔴 DEDEKTÖR KÖR: EN deseni TR biçimini yutuyor — dil ayrımı yok.")
        return 1

    # ═══ KAYNAKLAR (VAKUM: bulunamayan her şey KIRMIZI) ══════════════════
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / "src").is_dir()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — ayna denetlenemez.")
        print("   'Ayrışma yok' burada iyi haber DEĞİLDİR.")
        return 1
    cfg_yolu = sunucu / "src" / "features" / "lfa" / "lfa.config.ts"
    for yol in (cfg_yolu, PAYWALL, ELKITABI, STREAK, *TABLOLAR.values()):
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol} yok — çapa taşınmışsa nöbet güncellenmeli.")
            return 1

    cfg = yorumsuz(cfg_yolu.read_text(encoding="utf-8"))
    paywall = yorumsuz(PAYWALL.read_text(encoding="utf-8"))
    elkitabi = yorumsuz(ELKITABI.read_text(encoding="utf-8"))
    streak = yorumsuz(STREAK.read_text(encoding="utf-8"))
    tablo = {d: strings_kayitlari(y.read_text(encoding="utf-8")) for d, y in TABLOLAR.items()}
    for d, t in tablo.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {d} tablosu yalnız {len(t)} kayıt — ayrıştırma kırık.")
            return 1

    # ═══ SUNUCU — TEK GERÇEK KAYNAK ══════════════════════════════════════
    blok = re.search(r"BASE_DROP_RATES:\s*\{([^}]*)\}", cfg)
    if not blok:
        print("🔴 ÖLÇÜLEMEDİ: lfa.config.ts içinde `BASE_DROP_RATES: { … }` yok.")
        return 1
    sunucu_oran = {a: float(d) for a, d in re.findall(r"(\w+):\s*([0-9]*\.?[0-9]+)", blok.group(1))}
    if len(sunucu_oran) < 5:
        print(f"🔴 ÖLÇÜLEMEDİ: BASE_DROP_RATES yalnız {len(sunucu_oran)} kademe verdi.")
        return 1
    toplam = sum(sunucu_oran.values())
    p_none = 100.0 - toplam
    if not 0.0 < p_none < 100.0:
        ihlaller.append(
            f"SUNUCU TOPLAMI GEÇERSİZ — Σ tier = %{toplam:.5f} ⇒ P(None) = %{p_none:.5f}. "
            "Bir olasılık tablosu %100'ü aşamaz."
        )
    olculen.append(f"sunucu Σ = %{toplam:.5f} ⇒ hiçbiri = %{p_none:.5f}")

    # ═══ YÜZEY 1 — PAYWALL TABLOSU ═══════════════════════════════════════
    p_govde = govde(paywall, "private struct LFADropRatesSection: View")
    paywall_oran: dict[str, float] = {}
    if p_govde is None:
        ihlaller.append(
            "ÖLÇÜLEMEDİ: `LFADropRatesSection` YOK — sembol çapası kayboldu. "
            "Kaybolan çapa SESSİZ YEŞİL vermez."
        )
    else:
        satirlar = [s for s in p_govde.split("\n") if "DropRateRow(" in s]
        if not satirlar:
            ihlaller.append("ÖLÇÜLEMEDİ: `LFADropRatesSection` içinde `DropRateRow(` yok.")
        for s in satirlar:
            lit = re.search(r'tier:\s*"([^"]+)"', s)
            anah = re.search(r'tier:\s*AppLocale\.t\("([^"]+)"\)', s)
            sans = re.search(r'chance:\s*"([^"]+)"', s)
            if sans is None or (lit is None and anah is None):
                ihlaller.append(f"ÖLÇÜLEMEDİ: paywall satırı okunamadı → `{s.strip()[:80]}`")
                continue
            if lit is not None:
                ad = lit.group(1)
            elif ".none." in anah.group(1):
                ad = "None"
            else:
                ihlaller.append(
                    f"ÖLÇÜLEMEDİ: paywall tier anahtarı tanınmadı → `{anah.group(1)}`"
                )
                continue
            deger = yuzdeler(sans.group(1), "en")
            if len(deger) != 1:
                ihlaller.append(
                    f'ÖLÇÜLEMEDİ: paywall `chance: "{sans.group(1)}"` yüzde vermiyor.'
                )
                continue
            paywall_oran[ad] = deger[0]

    # ═══ YÜZEY 2 — EL KİTABI (sayı iki dilin tablosunda) ═════════════════
    i_bolum = elkitabi.find('AppLocale.t("lfa.tut.rates.title")')
    elkitabi_slug: list[str] = []
    if i_bolum < 0:
        ihlaller.append("ÖLÇÜLEMEDİ: el kitabında `lfa.tut.rates.title` bölümü YOK.")
    else:
        # Bölüm `TutorialSection( … )` parantezi içinde; kalemler `.rates.` önekiyle
        # kendilerini adlandırıyor, o yüzden pencere ÖNEKLE daraltılır.
        pencere = elkitabi[i_bolum:i_bolum + 4000]
        ciftler = re.findall(
            r'AppLocale\.t\("lfa\.tut\.rates\.([a-z]+)\.t"\).*?'
            r'AppLocale\.t\("lfa\.tut\.rates\.([a-z]+)\.d"\)',
            pencere,
        )
        if not ciftler:
            ihlaller.append(
                "ÖLÇÜLEMEDİ: el kitabı kalemleri `…rates.<tier>.t` + `.d` çifti vermiyor — "
                "sayı yeniden gövdeye gömüldüyse bu nöbet onu göremez."
            )
        for t_slug, d_slug in ciftler:
            if t_slug != d_slug:
                ihlaller.append(
                    f"EL KİTABI KALEMİ ÇAPRAZ — başlık `{t_slug}`, oran `{d_slug}`. "
                    "Oyuncu bir kademenin adını başka kademenin oranıyla görür."
                )
            elkitabi_slug.append(t_slug)

    def tablo_yuzde(anahtar: str, nerede: str) -> float | None:
        """Anahtarı İKİ dilden de okur, sayıları karşılaştırır (Y5)."""
        okunan: dict[str, float] = {}
        for dil in ("en", "tr"):
            if anahtar not in tablo[dil]:
                ihlaller.append(
                    f"Y5 İKİ DİL KIRIK — `{anahtar}` {dil} tablosunda YOK ({nerede}). "
                    "Tek dilde kapatılan kusur ikizinde yaşar."
                )
                continue
            d = yuzdeler(tablo[dil][anahtar], dil)
            if len(d) != 1:
                ihlaller.append(
                    f"ÖLÇÜLEMEDİ: `{anahtar}` ({dil}) tek yüzde vermiyor → "
                    f"`{tablo[dil][anahtar][:60]}`"
                )
                continue
            okunan[dil] = d[0]
        if len(okunan) != 2:
            return None
        if not esit(okunan["en"], okunan["tr"], TIER_TOL):
            ihlaller.append(
                f"Y5 İKİ DİL AYRIŞIYOR — `{anahtar}` en={okunan['en']} tr={okunan['tr']}."
            )
            return None
        return okunan["en"]

    elkitabi_oran: dict[str, float] = {}
    for slug in elkitabi_slug:
        v = tablo_yuzde(f"lfa.tut.rates.{slug}.d", "el kitabı")
        if v is not None:
            elkitabi_oran["None" if slug == "none" else slug.capitalize()] = v
        for dil in ("en", "tr"):
            if f"lfa.tut.rates.{slug}.t" not in tablo[dil]:
                ihlaller.append(
                    f"Y5 İKİ DİL KIRIK — `lfa.tut.rates.{slug}.t` {dil} tablosunda YOK."
                )

    # ═══ YÜZEY 3 — STREAK KARTI ══════════════════════════════════════════
    s_dizi = dizi(streak, "dropTiers")
    streak_oran: dict[str, float] = {}
    if s_dizi is None:
        ihlaller.append("ÖLÇÜLEMEDİ: `dropTiers` dizisi YOK — streak çapası kayboldu.")
    else:
        for ad, oran in re.findall(
            r'DropTierInfo\(\s*name:\s*"([^"]+)"\s*,\s*baseRate:\s*([0-9]*\.?[0-9]+)', s_dizi
        ):
            streak_oran[ad] = float(oran)
        if not streak_oran:
            ihlaller.append("ÖLÇÜLEMEDİ: `dropTiers` içinden hiçbir `DropTierInfo` okunamadı.")

    # Streak kartında "hiçbiri" cümlesi EKRANDA basılıyor mu (varlık ≠ render)
    streak_none = None
    if 'LocalizedStringKey("streak.drop.none")' not in streak:
        ihlaller.append(
            "Y2 HİÇBİRİ SATIRI EKRANDA DEĞİL — `StreakHubView` içinde "
            '`LocalizedStringKey("streak.drop.none")` çağrısı YOK. Anahtarın '
            "tabloda var olması ekranda basıldığı anlamına gelmez."
        )
    else:
        streak_none = tablo_yuzde("streak.drop.none", "streak kartı")

    # ═══ YÜZEY 4 — ABONELİK REHBERİ MODALI ═══════════════════════════════
    rehber: list[float] = []
    rehber_kirik = False
    for anah in ("guide.drop.i2", "guide.drop.i3"):
        toplananlar: dict[str, list[float]] = {}
        for dil in ("en", "tr"):
            if anah not in tablo[dil]:
                ihlaller.append(f"Y5 İKİ DİL KIRIK — `{anah}` {dil} tablosunda YOK (rehber).")
                rehber_kirik = True
                continue
            toplananlar[dil] = sorted(yuzdeler(tablo[dil][anah], dil))
        if len(toplananlar) == 2 and toplananlar["en"] != toplananlar["tr"]:
            ihlaller.append(
                f"Y5 İKİ DİL AYRIŞIYOR — `{anah}` en={toplananlar['en']} tr={toplananlar['tr']}."
            )
            rehber_kirik = True
        if "en" in toplananlar:
            rehber.extend(toplananlar["en"])
    if not rehber and not rehber_kirik:
        ihlaller.append("ÖLÇÜLEMEDİ: rehber modalı (`guide.drop.i2/i3`) hiç yüzde vermiyor.")

    # ═══ Y1 · MERDİVEN AYNASI ════════════════════════════════════════════
    yuzeyler = {
        "paywall tablosu": paywall_oran,
        "el kitabı": elkitabi_oran,
        "streak kartı": streak_oran,
    }
    for ad, okunan in yuzeyler.items():
        if not okunan:
            continue
        for tier, sunucu_deger in sunucu_oran.items():
            if tier not in okunan:
                ihlaller.append(
                    f"Y1 KADEME EKSİK — `{ad}` yüzeyinde `{tier}` kademesi YOK "
                    f"(sunucu %{sunucu_deger}). Oyuncu eksik bir merdiven görüyor."
                )
            elif not esit(okunan[tier], sunucu_deger, TIER_TOL):
                kat = okunan[tier] / sunucu_deger if sunucu_deger else float("inf")
                ihlaller.append(
                    f"Y1 AYNA AYRIŞIYOR — `{ad}` `{tier}` = %{okunan[tier]}, "
                    f"sunucu %{sunucu_deger} ({kat:g} KAT). Düzeltilecek olan EKRANDAKİ "
                    "sayıdır: sunucu değeri lfa-freeze.test.ts ile çivili ve LFA DONUK."
                )

    # ═══ Y4 · KANONİK AD ═════════════════════════════════════════════════
    kanonik = set(sunucu_oran)
    for ad, okunan in yuzeyler.items():
        if not okunan:
            continue
        yabanci = set(okunan) - kanonik - {"None"}
        if yabanci:
            ihlaller.append(
                f"Y4 KANONİK AD KIRIK — `{ad}` yüzeyinde sunucuda OLMAYAN kademe adı: "
                f"{sorted(yabanci)}. Sunucunun anahtarları: {sorted(kanonik)}."
            )

    # ═══ Y3 · TOPLAM ≤ %100 (aynadan bağımsız) ═══════════════════════════
    for ad, okunan in yuzeyler.items():
        if not okunan:
            continue
        tier_toplam = sum(v for k, v in okunan.items() if k != "None")
        if tier_toplam > 100.0 + TIER_TOL:
            ihlaller.append(
                f"Y3 TOPLAM %100'Ü AŞIYOR — `{ad}` yüzeyinin kademeleri toplamı "
                f"%{tier_toplam:.5f}. Bir olasılık tablosu kendi kendini çürütemez."
            )

    # ═══ Y2 · HİÇBİRİ SATIRI ═════════════════════════════════════════════
    hicbiri = {
        "paywall tablosu": paywall_oran.get("None"),
        "el kitabı": elkitabi_oran.get("None"),
        "streak kartı": streak_none,
    }
    for ad, deger in hicbiri.items():
        if not yuzeyler[ad] and deger is None:
            continue  # yüzey zaten ÖLÇÜLEMEDİ olarak yazıldı — iki kez sayılmaz
        if deger is None:
            ihlaller.append(
                f"Y2 HİÇBİRİ SATIRI YOK — `{ad}` yüzeyi P(None) = %{p_none:.5f} sayısını "
                "yazmıyor. Söylenmeyen olasılık, oyuncunun sessizce kaybettiği bilgidir "
                "(T10: zorluk gizlenemez)."
            )
        elif not esit(deger, p_none, NONE_TOL):
            ihlaller.append(
                f"Y2 HİÇBİRİ SAYISI YANLIŞ — `{ad}` %{deger} yazıyor, gerçek %{p_none:.5f}."
            )
    if rehber:
        beklenen = sorted(list(sunucu_oran.values()) + [round(p_none, 1)])
        uyum = len(rehber) == len(beklenen) and all(
            esit(a, b, NONE_TOL if b > 1 else TIER_TOL)
            for a, b in zip(sorted(rehber), beklenen)
        )
        if not uyum:
            ihlaller.append(
                f"Y1/Y2 REHBER MODALI AYRIŞIYOR — `guide.drop.i2/i3` {sorted(rehber)} "
                f"basıyor, beklenen {beklenen}. Abonelik rehberi ya bir kademeyi ya da "
                "'hiçbiri' satırını atlıyor."
            )

    # ═══ Y5 · BİÇİMLENDİRİCİ DE KAPSAMDA (2026-09-14) ═════════════════════
    #
    # 🔴 BU NÖBETİN KENDİ KÖR NOKTASI KAPATILIYOR. Başlığı *"Tolerans YOK
    # (1e-9): '%0,1' gibi bir yuvarlama da ayrışmadır"* diyordu, sonra
    # `StreakHubView.formatTierRate`i KAPSAM DIŞI bırakıp *"kendi mührü
    # §7b.5'te"* diye devrediyordu.
    #
    # §7b.5 OKUNDU: o madde PARA sayılarını yönetiyor — *"bakiye ·
    # fiyat/kotasyon · PnL · maliyet FACT'tir, ASLA kısaltılmaz"*. OLASILIK
    # sayısı o listede YOK. Yani kapsam dışılık, vakayı KAPSAMAYAN bir
    # yetkiye dayanıyordu ([[feedback_muhur_kapsami_tiptir]]: dosyaya
    # genişletilen muafiyet kimsenin vermediği bir aftır).
    #
    # ÖLÇÜM (simülatör karesi `karne/probe/streak.png`): bantlar yukarıdan
    # aşağı kontrol ediliyordu ve İKİ taban oranı bozuyordu —
    #   · Normal 0,0999 → `>= 0.01` bandı, `%.2f` ⇒ "0.10%"  (YUKARI yuvarlama:
    #     oyunu olduğundan CÖMERT gösterir)
    #   · Primal 0,00009 → `>= 0.0001` eşiğinin altında ⇒ "<0.0001%"
    # Aynı sayılar paywall'da TAM basılıyordu. Bir oran iki ekranda iki türlü
    # okunamaz — hele oyunun kredibilite iddiası "yayınlanmış oran" ise.
    BICIM = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Streak" / "StreakHubView.swift"
    if not BICIM.exists():
        ihlaller.append(f"ÖLÇÜLEMEDİ: `{BICIM.name}` yok — biçim yasası kör.")
    else:
        bicim_ham = BICIM.read_text(encoding="utf-8")
        bicim = yorumsuz(bicim_ham)
        bicim_bas = bicim.find("private func formatTierRate")
        if bicim_bas < 0:
            ihlaller.append("ÖLÇÜLEMEDİ: `formatTierRate` bulunamadı — çapa çürüdü.")
        else:
            # ⚠ Yerel ad `govde` OLAMAZ: modülde aynı adlı bir FONKSİYON var ve
            #   Python onu `main()` boyunca yerel sayıp çökertir (ölçüldü).
            fn = bicim[bicim_bas:bicim.find("\n    }", bicim_bas)]
            # ① %1 ALTINDA SABİT ONDALIK YASAK — tam değer basılır.
            #   `>= 1` bandı serbest (orada 1 ondalık okunabilirliktir);
            #   yasak yalnız ONDAN SONRAKİ gövdede geçerli.
            alt_bant = fn.split("value >= 1 ")[-1] if "value >= 1 " in fn else fn
            for kotu in ('"%.2f%%"', '"%.3f%%"', '"%.4f%%"'):
                if kotu in alt_bant:
                    ihlaller.append(
                        f"`formatTierRate` %1 ALTINDA sabit ondalık kullanıyor ({kotu}) — "
                        "0,0999 ⇒ '0.10%' gibi yuvarlamalar paywall tablosundan AYRIŞIR.")
            # ② TAM YAZIM yardımcısı çağrılmalı.
            if "tamOran(" not in fn:
                ihlaller.append(
                    "`formatTierRate` tam-yazım yardımcısını (`tamOran`) çağırmıyor — "
                    "%1 altı oranlar tam basılmazsa iki ekran ayrışır.")
            # ③ TABAN SENTİNELİ en küçük kanonik orandan KÜÇÜK olmalı.
            en_kucuk = min(sunucu_oran.values()) if sunucu_oran else None
            m = re.search(r'return "<([0-9.]+)%"', fn)
            if not m:
                ihlaller.append("`formatTierRate` taban sentineli (`<N%`) okunamadı.")
            elif en_kucuk is not None and float(m.group(1)) > en_kucuk:
                ihlaller.append(
                    f"`formatTierRate` tabanı %{m.group(1)} — en küçük kanonik oran "
                    f"%{en_kucuk} onun ALTINDA kalıyor ve '<{m.group(1)}%' diye gizleniyor.")

    # ═══ 🔴 VAKUM: hiçbir yüzey ölçülemediyse "temiz" demek YALANDIR ══════
    if not ihlaller and not any(yuzeyler.values()):
        print("🔴 VAKUM: HİÇBİR yüzey okunamadı ama ihlal de bulunamadı.")
        print("   Sıfır bulgu burada iyi haber DEĞİLDİR.")
        return 1

    if ihlaller:
        print(f"🔴 DROP MERDİVENİ AYRIŞIYOR: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   🔗 sunucu çivisi: tests/lfa/lfa-freeze.test.ts · serelti-davranisi.test.ts")
        print("   ⚠ LFA MEKANİĞİ DONUK — ayrışma EKRANDA düzeltilir, sunucuda DEĞİL.")
        return 1

    print(f"✅ DROP MERDİVENİ TEMİZ ({len(sunucu_oran)} kademe × 3 yüzey + rehber)")
    for o in olculen:
        print(f"   · {o}")
    for ad, okunan in yuzeyler.items():
        print(f"   · {ad}: {len(okunan)} kademe + hiçbiri %{hicbiri[ad]}")
    print("   ⚠ KAPSAM: kaynak SABİTLERİ çivilenir VE `formatTierRate` biçimi "
          "ölçülür (Y5, 2026-09-14 — eski 'ayrı mühür §7b.5' devri ÖLÇÜLDÜ ve "
          "düştü: o madde PARA sayılarını yönetir, olasılığı değil).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
