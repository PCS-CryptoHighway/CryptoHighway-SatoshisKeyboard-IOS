#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ÇOĞUL ALTYAPISI — CLDR veride, kodda değil (PK-dil-22).

🔴 KUSUR NEYDİ: üç cümle çifti koda `count == 1 ? "…day" : "…days"` diye
gömülüydü.
  1. İngilizcenin grameri KARAR katmanındaydı, sunum katmanında değil.
  2. Türkçe tabloda iki dalın METNİ BİREBİR AYNIYDI ("%d gün kaldı" /
     "%d gün kaldı") — dal Türkçe için saf gürültüydü ve çevirmene var
     olmayan bir ayrım gösteriyordu.
  3. 3+ çoğul biçimli dil (Rusça one/few/many/other · Lehçe · Arapça altı
     biçim) bir `?:` üçlüsüne YAPISAL OLARAK sığmaz. Yani mağazayı yeni bir
     dile açmanın önünde bir ÇEVİRİ işi değil bir KOD işi duruyordu.

⚠ BU KAPININ EN AĞIR YASASI Y5'TİR — ama İLK YAZDIĞIM GEREKÇESİ YANLIŞTI
ve KONTROL NUMUNEM ONU ÇÜRÜTTÜ (2026-09-08). Şöyle yazmıştım (ve
`strings_doctor`ın notu da öyle diyordu): *"`%#@…@` jetonunu genişleten şey
locale'dir; locale'siz `String(format:)` jetonu HAM basar."* Ölçüm:
locale'siz çağrı da "5 days left" verdi. İkinci hipotez ("locale hangi CLDR
kural kümesinin uygulanacağını seçer") DE çürüdü: EN tablosu `kural=tr` ve
`kural=ru` ile de "1 day left" verdi. Foundation kural kümesini dizenin
GELDİĞİ `.lproj`ten okuyor.

⇒ TAŞIYICI OLAN ŞEY BUNDLE'DIR, LOCALE DEĞİL. `plural` dizeyi
`bundle(for: code)`ten — yani oyuncunun uygulama içinden SEÇTİĞİ dilden —
okumalıdır. `Bundle.main` kullanılsaydı cihazı İngilizce, uygulaması
Türkçe olan oyuncu İngilizce çoğul görürdü; `AppLocale.swift`in var oluş
sebebi tam olarak o hatadır. `locale:` argümanı Apple'ın deyimidir, bedeli
sıfırdır, KALIR — ama bir garanti değil EMNİYET KEMERİ olarak etiketlenir.
Ölçülmemiş bir şeyi taşıyıcı ilan etmek kapıyı süse çevirir
([[feedback_vakum_basari]]).

Altı yasa:
  Y1  `Localizable.strings` taşıyan her `.lproj` bir `.stringsdict` de
      taşır.
  Y2  Her giriş geçerli: `NSStringLocalizedFormatKey` var, formattaki her
      `%…#@ad@` jetonunun karşılığı bir alt-sözlük ve o sözlükte
      `NSStringPluralRuleType` + `NSStringFormatValueTypeKey` + `other`.
  Y3  Diller AYNI anahtar kümesini taşır — bir dilde olup ötekinde olmayan
      çoğul anahtarı, o dilin oyuncusuna HAM ANAHTARI gösterir.
  Y4  Koddaki her `AppLocale.plural("k"…)` anahtarı her `.stringsdict`te
      BULUNUR; ve elle dallanma (`? "…day" : "…days"` şekli) geri gelmez.
  Y5  `plural` dizeyi `bundle(for: code)`ten okur — uygulamanın SEÇİLİ
      dilinden, `Bundle.main`den ya da `Locale.current`ten değil. (Ek
      olarak `locale:` argümanı aranır: emniyet kemeri, taşıyıcı değil.)
  Y6  VAKUM: dosya okunamaz / giriş sayısı 0 ise KIRMIZI.

⚠ SINIR (dürüstçe): bu kapı KAYNAĞI ölçer, PAKETİ değil. `.stringsdict`in
gerçekten `.app` içine kopyalandığı ayrı bir olgudur ve bir kez elle
doğrulanmıştır (hüküm kanıtında `Localizable.stringsdict` yolu yazılıdır).
"""
import plistlib
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
YEREL = KOK / "CryptoHighway/Localization"
APPLOCALE = KOK / "CryptoHighway/Utils/AppLocale.swift"
KAYNAK = KOK / "CryptoHighway"
JETON = re.compile(r"%(?:\d+\$)?#@([A-Za-z_]\w*)@")
CAGRI = re.compile(r'AppLocale\.plural\(\s*"([^"]+)"')
ELLE_DAL = re.compile(r'\?\s*"[^"]*\.(?:day|one)"\s*:\s*"[^"]*\.(?:days|many)"')


def _govde(kod: str, imza: str):
    m = re.search(r"func\s+" + re.escape(imza) + r"\s*\(", kod)
    if not m:
        return None
    bas = kod.find("{", m.end())
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main() -> int:
    if not YEREL.is_dir():
        print("🔴 VAKUM: `%s` yok — kapı ölçemez." % YEREL.relative_to(KOK))
        return 2
    lprojlar = sorted(p for p in YEREL.glob("*.lproj")
                      if (p / "Localizable.strings").exists())
    if len(lprojlar) < 2:
        print("🔴 VAKUM: `Localizable.strings` taşıyan .lproj sayısı %d — "
              "en az 2 (en+tr) bekleniyordu." % len(lprojlar))
        return 2

    ihlal = []
    tablolar = {}

    for lp in lprojlar:
        dil = lp.name.replace(".lproj", "")
        sd = lp / "Localizable.stringsdict"
        # ═══ Y1 ═════════════════════════════════════════════════════════
        if not sd.exists():
            ihlal.append(
                "`%s` dilinde `.stringsdict` YOK — çoğul kuralı o dil için "
                "hâlâ kodda demektir." % dil)
            continue
        try:
            veri = plistlib.loads(sd.read_bytes())
        except Exception as e:
            print("🔴 VAKUM: `%s` plist olarak okunamadı (%s) — bozuk bir "
                  "çoğul dosyası SESSİZCE yok sayılır." % (sd.name, e))
            return 2
        if not isinstance(veri, dict) or not veri:
            print("🔴 VAKUM: `%s/%s` BOŞ — boş kümede her iddia doğrudur."
                  % (dil, sd.name))
            return 2
        tablolar[dil] = veri

        # ═══ Y2 ═════════════════════════════════════════════════════════
        for anahtar, giris in veri.items():
            if not isinstance(giris, dict):
                ihlal.append("`%s` · `%s` sözlük değil." % (dil, anahtar))
                continue
            fmt = giris.get("NSStringLocalizedFormatKey")
            if not isinstance(fmt, str) or not fmt:
                ihlal.append(
                    "`%s` · `%s` `NSStringLocalizedFormatKey` taşımıyor — "
                    "çoğul motoru bu girişi hiç görmez." % (dil, anahtar))
                continue
            adlar = JETON.findall(fmt)
            if not adlar:
                ihlal.append(
                    "`%s` · `%s` formatında hiç `%%#@…@` jetonu yok — düz bir "
                    "dize `.stringsdict`e konmuş, çoğul kuralı YOK."
                    % (dil, anahtar))
            for ad in adlar:
                alt = giris.get(ad)
                if not isinstance(alt, dict):
                    ihlal.append(
                        "`%s` · `%s` → `%s` jetonunun alt-sözlüğü YOK; jeton "
                        "oyuncuya HAM basılır." % (dil, anahtar, ad))
                    continue
                if alt.get("NSStringFormatSpecTypeKey") != "NSStringPluralRuleType":
                    ihlal.append(
                        "`%s` · `%s`/`%s` `NSStringPluralRuleType` değil — "
                        "CLDR kuralı sorulmaz." % (dil, anahtar, ad))
                if not alt.get("NSStringFormatValueTypeKey"):
                    ihlal.append(
                        "`%s` · `%s`/`%s` `NSStringFormatValueTypeKey` yok."
                        % (dil, anahtar, ad))
                if "other" not in alt:
                    ihlal.append(
                        "`%s` · `%s`/`%s` `other` kategorisi YOK — `other` "
                        "her dilde ZORUNLUDUR; eksikse çoğul çözülmez."
                        % (dil, anahtar, ad))

    # ═══ Y3 · diller aynı anahtar kümesini taşır ═════════════════════════
    if len(tablolar) >= 2:
        kumeler = {d: set(v) for d, v in tablolar.items()}
        ortak = set.intersection(*kumeler.values())
        for dil, k in kumeler.items():
            for eksik in sorted(k - ortak):
                ihlal.append(
                    "`%s` çoğul anahtarı yalnız BAZI dillerde var (`%s`) — "
                    "eksik dilin oyuncusu ham anahtarı görür." % (eksik, dil))

    # ═══ Y4 · kod ↔ tablo · elle dallanma geri gelmesin ══════════════════
    cagrilar, dallar = set(), []
    for sw in KAYNAK.rglob("*.swift"):
        m = sw.read_text(encoding="utf-8", errors="replace")
        cagrilar |= set(CAGRI.findall(m))
        if ELLE_DAL.search(m):
            dallar.append(str(sw.relative_to(KOK)))
    for a in sorted(cagrilar):
        for dil, v in tablolar.items():
            if a not in v:
                ihlal.append(
                    "Kod `AppLocale.plural(\"%s\")` çağırıyor ama `%s` "
                    "tablosunda o anahtar YOK." % (a, dil))
    for d in dallar:
        ihlal.append(
            "ELLE ÇOĞUL DALLANMASI geri geldi: %s — `?: \"…day\"/\"…days\"` "
            "şekli İngilizcenin gramerini koda gömer." % d)

    # ═══ Y5 · çözücü SEÇİLİ DİL BUNDLE'ından okur ════════════════════════
    if not APPLOCALE.exists():
        print("🔴 VAKUM: `AppLocale.swift` yok — çözücü ölçülemez.")
        return 2
    al = APPLOCALE.read_text(encoding="utf-8")
    govde = _govde(al, "plural")
    if govde is None:
        ihlal.append(
            "`AppLocale.plural` YOK — `.stringsdict` dosyaları diskte durur "
            "ama hiçbir çağrı onları CLDR ile çözmez.")
    else:
        # TAŞIYICI YASA — ölçülmüş olan. Çoğul kural kümesi dizenin GELDİĞİ
        # `.lproj`ten okunur; yani doğru çoğulu getiren şey doğru BUNDLE'dır.
        if "bundle(for: code)" not in govde:
            ihlal.append(
                "`AppLocale.plural` dizeyi `bundle(for: code)`ten OKUMUYOR — "
                "çoğul kural kümesi dizenin geldiği `.lproj`ten gelir. Yanlış "
                "bundle = cihazı İngilizce, uygulaması Türkçe olan oyuncuya "
                "İngilizce çoğul; AppLocale.swift tam bu hatadan doğdu.")
        if "Bundle.main" in govde:
            ihlal.append(
                "`AppLocale.plural` `Bundle.main` kullanıyor — o, dili "
                "UYGULAMA AÇILIRKEN cihazın diline bakarak seçer ve süreç "
                "boyunca önbelleğe alır; oyuncunun seçimini HİÇ görmez.")
        if "Locale.current" in govde:
            ihlal.append(
                "`AppLocale.plural` `Locale.current` kullanıyor — o CİHAZIN "
                "dilidir, oyuncunun seçtiği dil `code`dur.")
        # EMNİYET KEMERİ — taşıyıcı OLMADIĞI ölçüldü (2026-09-08: locale'siz
        # çağrı da doğru çözdü; EN tablosu `kural=tr`/`kural=ru` ile de "1 day
        # left" verdi). Bedeli sıfır olduğu için aranıyor; kapı bunu bir
        # GARANTİ diye satmaz.
        if "locale:" not in govde:
            ihlal.append(
                "`AppLocale.plural` `locale:` argümanını taşımıyor — bu bir "
                "EMNİYET KEMERİDİR (taşıyıcı olmadığı ölçüldü), ama Apple'ın "
                "belgelediği deyim odur ve bedeli sıfırdır.")

    if ihlal:
        print("🔴 ÇOĞUL ALTYAPISI KIRIK — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    toplam = sum(len(v) for v in tablolar.values())
    print("✅ ÇOĞUL VERİDE — %d dil · %d giriş · her jetonun `other`ı var · "
          "diller aynı kümede · %d `plural` çağrısı karşılıklı · çözücü "
          "SEÇİLİ dil bundle'ından okuyor (taşıyıcı yasa)"
          % (len(tablolar), toplam, len(cagrilar)))
    return 0


sys.exit(main())
