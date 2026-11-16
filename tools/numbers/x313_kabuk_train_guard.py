#!/usr/bin/env python3
"""X313 KABUK + TRAIN NÖBETİ — TF 2017 gezdirme turu 2'nin kusurları (2026-11-15)

Kanıt: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR-TUR2.md` (G kodları, kareler `tur2/`).
Her yasa bir kusurun geri dönmesini yakalar; rol kuralı gereği aynı roldeki BÜTÜN yerleri tarar.

  U · Ücret satırı (G27, kare 88): Train'de ücret TUTARI etikette değil değer sütununda
      (X261 S18 `SKUcretSatiri`). x261 U yasası tek satırlık çağrıyı tarıyordu; iki satıra
      bölünmüş `SKKotasyonSatiri(etiket: …etiket.ucret…\\n … deger: "")` kaçıyordu. Bu yasa
      her `SKKotasyonSatiri(` çağrısını `deger:`e dek okur.
  R · Ray seçili çipi (G1, kareler 13 · 19 · 20c · 40 · 57 · 58 · 60 · 64): dünya kökünde ray
      AYNI görünümdür, çekmeceden seçilen çip `onAppear` koşmadan gelir. Seçili çip her
      değişimde en az kaydırmayla görünür (`onChange(of: etkinCip)` → `scrollTo(_, anchor: nil)`);
      x265 C7'nin `onAppear`ı itilen sayfa için yerinde kalır.
  H · İngilizce kalan söz + TR büyütme (G18, kare 55 «DAİLY STREAK»): TR tablosunda
      `IngilizceSozler` sözünü (küçük i'li) taşıyan anahtar, `.textCase` yolunda (`appBuyukHarf` ·
      `.textCase(.uppercase)` · kasalı `rdlYazi` rolü) çizilmez — o yol metne erişmez, i → İ olur.
      `.buyukHarf(.dil)` kelime düzeyinde yerelsiz büyütür. `tr_buyuk_ad_guard` K1 yalnız EN
      değerinde de geçen sözü yargılıyordu (EN «day streak» ↔ TR «Daily Streak» kaçtı).
  K · Kilit koşulu (G2, kareler 17 · en-02): PATHS sayfasının satırında koşul `durumMetni` ile
      çiziliyordu; x261 K yasası yalnız `metin: k|kosul|kart.kosul` adlarını tarıyordu. Bu yasa
      sunucunun `.kosul` alanını okuyan her `SKYuzeyDurumu` yolunu (doğrudan ya da hesaplanan
      özellikle) sarar kipinde ister.
  N · Binlik ayraç (G21, kareler 59 · 71 · 75): oyuncunun gördüğü adet / ilerleme / gold tutarı
      String yolunda (`"\\(n)"` — `Text(String)` gruplamaz) ayraçsız basılmaz; `formattedQuantity(_, dil:)`
      (TR «19.278», EN «19,278»). Taranan kalıplar: «n/hedef» ilerleme · «nx» adet · «+n Gold» ·
      `ZeroLaw.toTarget`. LocalizedStringKey yolu (`Text("\\(n)x")`) cihaz yereliyle gruplar, bu yasanın dışı.
  G · PNL gold karşılığı (G31, kare 90): `goldValue` bakiyenin GOLD karşılığıdır (Server `balanceValue / goldPrice`);
      fiyat yokken sunucu 0 gönderir. Bakiye sıfır değilken 0 ölçüm değildir → «—» (`ZeroLaw.unknownTight`).
  E · EN çekmece / ray adı (G29, kare en-09): EN tablosunda `sk.cekmece.*` · `sk.bolum.*` · `sk.cip.*` değeri Türkçe
      kalmaz (TR harfi yok, TR değerinin ASCII katlaması değil). `sk.cekmece.sicil` Server aynasıyla «PROOF SHELF»
      (Onay 287 (9)); kendiliğinden kapanan istisna kapandı, `bekleyen` boş.
  B · Bağlanırken OFFLINE yok (P14, X302 emsali): P06 (`SKKalipZamanaYayma`) ve P14 (`SKKalipZamanaYaymaP14`) kilit
      sebebi besleme `.baglaniyor` iken (bağlanma süresi içinde) `sk.rozet.baglaniyor`, OFFLINE satırından ÖNCE.
  V · Vakum: dosyalar okunur, sayılar asgarinin altına düşmez (bakamadım ≠ ihlal yok).

`SK_X313_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X313_KOK", str(KOK))) / "CryptoHighway"


def oku(rel: str) -> str:
    p = CH / rel
    return p.read_text(encoding="utf-8") if p.exists() else ""


def main() -> int:
    hata: list[str] = []
    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata.append(f"{harf} {ileti}")

    # ── U · Ücret satırı (G27) ────────────────────────────────────────────
    train = sorted((CH / "SK/Train").rglob("*.swift"))
    yasa("V", len(train) >= 60, f"Train dosyası {len(train)} < 60")
    bos, cagri, ucretli = [], 0, 0
    for p in train:
        t = p.read_text(encoding="utf-8")
        for m in re.finditer(r"SKKotasyonSatiri\(etiket:", t):
            cagri += 1
            i = t.find("deger:", m.end())
            if i < 0 or i - m.end() > 400:
                continue
            etiket, deger = t[m.end():i], t[i + 6:i + 16].lstrip()
            if "etiket.ucret" in etiket or "KB.ucret(" in etiket:
                ucretli += 1
                if deger.startswith('""') or deger.startswith("nil"):
                    bos.append(f"{p.relative_to(CH)}:{t.count(chr(10), 0, m.start()) + 1}")
            if "SKUcretSatiri.etiket(" in etiket:
                ucretli += 1
    yasa("V", cagri >= 150, f"Train'de SKKotasyonSatiri( {cagri} < 150")
    yasa("V", ucretli >= 14, f"ücret satırı {ucretli} < 14 (x261'in 12 yeri + G27 TP/SL planı ×2)")
    yasa("U", not bos, "ücret tutarı etikette, değer sütunu boş: " + ", ".join(bos))
    tpsl = oku("SK/Train/Kalip/SKKalipTpSlTur.swift")
    yasa("V", bool(tpsl), "SKKalipTpSlTur.swift okunamadı")
    yasa("U", "deger: SKUcretSatiri.deger(p.ucretSlP1x)" in tpsl and "deger: SKUcretSatiri.deger(p.ucretTpP1x)" in tpsl,
         "TP/SL kurulum formunun iki çıkış ücreti değer sütununda değil (G27)")

    # ── R · Ray seçili çipi (G1) ──────────────────────────────────────────
    ray = oku("SK/Kabuk/SKRaySatiri.swift")
    yasa("V", "struct SKRaySatiri: View" in ray, "SKRaySatiri okunamadı")
    yasa("R", re.search(r"\.onChange\(of: etkinCip\) \{ _, (\w+) in\s*if let \1 \{ ray\.scrollTo\(\1, anchor: nil\) \}\s*\}", ray) is not None,
         "ray çip değişiminde seçili çipe kaymıyor (çekmeceden seçilen çip kırpık kalır)")
    yasa("R", "ray.scrollTo(etkinCip, anchor: nil)" in ray, "ray ilk görünüşte seçili çipe kaymıyor (x265 C7)")
    yasa("R", ray.count("SKRaySatiri(") <= 1 and len(re.findall(r"SKRaySatiri\(dunya:", "".join(p.read_text(encoding="utf-8") for p in (CH / "SK/Kabuk").glob("*.swift")))) == 1,
         "ray tek yerden kurulmuyor (rol taraması: ikinci ray kaymayı taşımayabilir)")

    # ── H · İngilizce kalan söz + TR büyütme (G18) ────────────────────────
    bh = oku("Utils/BuyukHarf.swift")
    blok = bh[bh.find("enum IngilizceSozler"):bh.find("static let kume")]
    soz = {s.lower() for s in re.findall(r'"([^"]+)"', blok) if "i" in s.lower()}
    yasa("V", len(soz) >= 30, f"IngilizceSozler i'li söz {len(soz)} < 30")
    tr: dict[str, str] = {}
    for p in sorted((CH / "Localization/tr.lproj").glob("*.strings")):
        for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M):
            tr[m.group(1)] = m.group(2)
    def kelimeler(v: str) -> list[str]:
        return [w for w in re.findall(r"[A-Za-z]+", v)
                if "i" in w and (w.lower() in soz or (w.lower().endswith("s") and w.lower()[:-1] in soz))]
    aday = {k: kelimeler(v) for k, v in tr.items() if kelimeler(v)}
    yasa("V", len(aday) >= 100, f"İngilizce sözlü TR anahtarı {len(aday)} < 100")
    rol = re.compile(r"\.appBuyukHarf\(|\.textCase\(\.uppercase\)|\.rdlYazi\(\.(bolum|satir|eylem|etiket|rozet|dugme|tus|istem)\b")
    kullanim, buyuyen = 0, []
    for p in sorted(CH.rglob("*.swift")):
        ls = p.read_text(encoding="utf-8", errors="ignore").splitlines()
        for i, s in enumerate(ls):
            for k in sorted(set(re.findall(r'"([^"\\]+)"', s)) & aday.keys()):
                kullanim += 1
                if rol.search("\n".join(ls[i:i + 6])) and "buyukHarf(." not in s:
                    buyuyen.append(f"{p.relative_to(CH)}:{i + 1} {k} ← {' '.join(aday[k])}")
    yasa("V", kullanim >= 120, f"İngilizce sözlü anahtar kullanımı {kullanim} < 120")
    yasa("H", not buyuyen, "TR'de İngilizce söz textCase ile büyüyor (i → İ): " + ", ".join(buyuyen))
    sh = oku("View/Main/Streak/StreakHubView.swift")
    yasa("H", '"streak.hero.sub.start").buyukHarf(.dil))' in sh, "Streak hero alt başlığı `.buyukHarf(.dil)` ile değil (G18)")

    # ── K · Kilit koşulu sarılır (G2) ─────────────────────────────────────
    kesik, koşulYeri = [], 0
    for p in train:
        tt = p.read_text(encoding="utf-8")
        # sunucunun koşulunu döndüren hesaplanan özellikler (`private var x: String { … .kosul … }`)
        turetilen = {m.group(1) for m in re.finditer(r"var (\w+): String \{[^}]*\.kosul\b", tt)}
        for n, s in enumerate(tt.splitlines(), 1):
            m = re.search(r"SKYuzeyDurumu\(metin: ([\w.]+)", s)
            if not m:
                continue
            ad = m.group(1)
            if ad in ("k", "kosul", "kart.kosul") or ad in turetilen:
                koşulYeri += 1
                if "sarar: true" not in s and "sarar: yol.kilitli" not in s:
                    kesik.append(f"{p.relative_to(CH)}:{n} ({ad})")
    yasa("V", koşulYeri >= 6, f"kilit koşulu yeri {koşulYeri} < 6 (x261'in 5'i + PATHS satırı)")
    yasa("K", not kesik, "kilit koşulu tek satırda kesiliyor: " + ", ".join(kesik))

    # ── N · Binlik ayraç (G21) ────────────────────────────────────────────
    ilerleme = re.compile(r'"\\\(\$?[\w.]+\)/\\\([\w.]*(threshold|target|total|Total|Count)\)"')
    adet = re.compile(r'\? "\\\([\w.]*(quantity|Quantity)\)x"')
    gold = re.compile(r'"\+\\\([\w.]*(amount|Gold|gold)\) Gold"')
    ayracsiz, n_tarandi = [], 0
    for p in sorted(CH.rglob("*.swift")):
        for i, s in enumerate(p.read_text(encoding="utf-8", errors="ignore").splitlines(), 1):
            if "formattedQuantity(" in s or s.lstrip().startswith("//"):
                n_tarandi += "formattedQuantity(" in s
                continue
            if ilerleme.search(s) or adet.search(s) or gold.search(s):
                ayracsiz.append(f"{p.relative_to(CH)}:{i}")
    yasa("N", not ayracsiz, "sayı String yolunda ayraçsız: " + ", ".join(ayracsiz))
    yasa("V", n_tarandi >= 15, f"formattedQuantity kullanan satır {n_tarandi} < 15")
    zl = oku("Extensions&Enums/ZeroLaw.swift")
    m = re.search(r"static func toTarget\(_ target: Int\) -> String \{(.*?)\n    \}", zl, re.S)
    yasa("N", bool(m) and "formattedQuantity(target, dil: AppLocale.paraDili)" in m.group(1), "ZeroLaw.toTarget hedefi ayraçsız basıyor («HEDEF 1000000»)")
    yasa("N", 'AppLocale.t("caravan.static.goldBest.line", formattedQuantity(best.amount, dil: AppLocale.paraDili))' in oku("NewComponents/Terminal/CaravanSection.swift"),
         "Karavan teklif kartı «25000 GOLD» ayraçsız")

    # ── G · PNL gold karşılığı (G31) ──────────────────────────────────────
    pnl = oku("View/Main/Activity/PnlAnalysisView.swift")
    yasa("V", "PnlInfoCard(" in pnl, "PnlAnalysisView okunamadı")
    yasa("G", "if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight" in pnl and "Self.goldKarsiligi(analysis.data.balance)" in pnl,
         "PNL bakiyesinin gold karşılığı fiyat yokken «0 GOLD» uyduruyor")
    yasa("G", "balance.goldValue" not in pnl, "gold karşılığı süzgeçsiz basılıyor (`balance.goldValue`)")

    # ── E · EN çekmece / ray adı (G29) ────────────────────────────────────
    def tablo(dil: str) -> dict[str, str]:
        r: dict[str, str] = {}
        for p in sorted((CH / f"Localization/{dil}.lproj").glob("*.strings")):
            for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M):
                r[m.group(1)] = m.group(2)
        return r
    en = tablo("en")
    katla = str.maketrans("İıŞşĞğÜüÖöÇç", "IiSsGgUuOoCc")
    adlar = [k for k in en if k.startswith(("sk.cekmece.", "sk.bolum.", "sk.cip."))]
    yasa("V", len(adlar) >= 80, f"EN çekmece/ray anahtarı {len(adlar)} < 80")
    turkce = [f"{k}={en[k]}" for k in adlar
              if re.search(r"[İıŞşĞğÜüÖöÇç]", en[k]) or (tr.get(k, en[k]) != en[k] and en[k].upper() == tr.get(k, "").translate(katla).upper())]
    # G29 DURDU (Server kataloğu): `sk.cekmece.*` Server i18n aynasıdır (`sk_i18n_ayna_guard`); EN «SICIL» Server'da
    # değişir, sonra `ayna.py --i18n`. Kendiliğinden kapanan istisna: değer düzelince istisna BAYAT olur → kırmızı.
    bekleyen: set[str] = set()   # Onay 287 (9): «SICIL» → «PROOF SHELF» aynayla indi, istisna kapandı
    for k in sorted(bekleyen):
        yasa("E", any(s.startswith(k + "=") for s in turkce), f"istisna bayat: {k} artık Türkçe değil — `bekleyen`den sil")
    turkce = [s for s in turkce if s.split("=")[0] not in bekleyen]
    yasa("E", not turkce, "EN çekmece/ray adı Türkçe kalmış: " + ", ".join(turkce))

    # ── B · Bağlanırken OFFLINE yok (P14) ─────────────────────────────────
    for rel, bag, off in (("SK/Train/Kalip/SKKalipZamanaYayma.swift",
                           'if durum == .baglaniyor && !onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.rozet.baglaniyor"',
                           '"sk.train.yayma.cevrimdisi"'),
                          ("SK/Train/Kalip/SKKalipZamanaYaymaP14.swift",
                           'if durum == .baglaniyor && !onizlemeHatali { return AppLocale.t("sk.rozet.baglaniyor"',
                           '"sk.train.p14.kur.cevrimdisi"')):
        k = oku(rel)
        f = k[k.find("private func kilitSebebi("):]
        f = f[:f.find("\n    }\n")]
        yasa("V", bool(f), f"{rel}: kilitSebebi bulunamadı")
        i, j = f.find(bag), f.find(off)
        yasa("B", i >= 0 and j >= 0 and i < j, f"{rel}: bağlanırken kilit sebebi OFFLINE diyor (X302 kuralı)")

    if hata:
        print("\n".join(hata))
        print(f"🔴 x313_kabuk_train: {len(hata)} ihlal")
        return 1
    print(f"✅ x313_kabuk_train: U ücret {ucretli} satır ({cagri} çağrı) · R ray çipi · H {len(aday)} sözlü anahtar, {kullanim} kullanım · K koşul {koşulYeri} yer · N ayraç {n_tarandi} satır · G PNL gold · E {len(adlar)} EN ad · B bağlanıyor ×2")
    return 0


if __name__ == "__main__":
    sys.exit(main())
