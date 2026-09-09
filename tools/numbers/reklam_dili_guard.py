#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""REKLAM RAYI — fiyat SÖYLENİR, dil AYRIŞMAZ (indeks:3.8).

Ödüllü reklam bu oyunun para hattındaki en dürüstlük-hassas yüzeyidir:
oyuncu bir şey ALIYOR ve bir şey VERİYOR, ama verdiği şey para değil
DİKKAT. Bedelin para olmaması onu bedelsiz yapmaz.

🔴 ÖLÇÜLEN İKİ KUSUR (2026-09-09):

  K1  FİYAT HİÇ SÖYLENMİYORDU. Kart şunları gösteriyordu: "FREE GOLD"
      başlığı · bir HEDİYE ikonu (`gift.fill`) · `"WATCH"` çipi. Hiçbir
      yerde REKLAM geçmiyordu. Oyuncu dokunuyor ve karşısına video
      çıkıyordu; "WATCH" tek başına NEYİ izleyeceğini de söylemiyordu.
      Bu deponun para etiği "sahte kıtlık yok · zorluk gizlenemez" diyor —
      bedeli gizlemek de aynı sınıftır.
  K2  BEŞ BAŞLIK HAM İNGİLİZCEYDİ ("DAILY SPIN" · "DOUBLE UP" · …) ve
      HEMEN ALTLARINDAKİ açıklama ZATEN çeviriliydi. Türkçe oynayan oyuncu
      tek kartta İngilizce başlık + Türkçe açıklama görüyordu —
      `AppLocale.swift`in başlığındaki dersin tarifi: *"karışık dilli tek
      panel, o yüzeyin bütün dürüstlük kredisini harcar."*
      ⚠ Ve bu, sıralama tahtasındaki mono-eyebrow MÜHRÜ DEĞİLDİR: bu
      yüzeydeki kardeş eyebrow (`ads.rail.freeGold`) ZATEN çeviriliydi,
      yani buranın konvansiyonu "çevir"dir.

Beş yasa:
  Y1  TAŞIYICI: CTA çipi REKLAM kelimesini taşır — iki dilde de. Bedeli
      adlandırmayan bir giriş noktası, bedeli gizler.
  Y2  Oyuncuya görünen hiçbir dize `RewardedPlacement`ta HAM literal
      değildir (başlıklar anahtardan gelir).
  Y3  Rayın CTA'sı ham literal değildir.
  Y4  `ads.*` anahtar kümesi iki dilde AYNI; ve hiçbir `ads.*` cümlesi
      aciliyet/sahte-kıtlık/suçlama dili taşımaz.
  Y5  VAKUM: dosya/tablo okunamaz ya da `ads.*` kümesi boşsa KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
RAY = KOK / "CryptoHighway/Service/Ads/RewardedAdsRail.swift"
YERLESIM = KOK / "CryptoHighway/Service/Ads/RewardedPlacement.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
CTA = "ads.rail.watchCta"
# Y1 · CTA'nın taşıması gereken kelime — dilin kendi sözcüğü.
REKLAM_SOZCUGU = {"en": ["ad", "advert"], "tr": ["reklam"]}
BASKI = re.compile(
    r"\b(hurry|now only|last chance|only \d+ left|don't miss|acele|"
    r"son şans|kaçırma|hemen şimdi|sadece \d+ kaldı)\b", re.I)


def _yorum_soy(kaynak: str) -> str:
    """Swift yorumlarını siler, dizeleri KORUR — bu dosyanın kendi gerekçesi
    yasaklı biçimleri ALINTILIYOR ([[feedback_yorum_kodu_taklit_eder]])."""
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod: str, imza: str):
    """`var <imza>: String {` … eşleşen `}`."""
    m = re.search(r"var\s+" + re.escape(imza) + r"\s*:\s*String\s*\{", kod)
    if not m:
        return None
    bas = kod.rfind("{", 0, m.end())
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def _tablo(p: Path) -> dict:
    out = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def main() -> int:
    for p in (RAY, YERLESIM, *TABLOLAR.values()):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p.relative_to(KOK))
            return 2
    ray = _yorum_soy(RAY.read_text(encoding="utf-8"))
    yer = _yorum_soy(YERLESIM.read_text(encoding="utf-8"))
    tablolar = {d: _tablo(p) for d, p in TABLOLAR.items()}
    ads = {d: {k: v for k, v in t.items() if k.startswith("ads.")}
           for d, t in tablolar.items()}
    for d, a in ads.items():
        if len(a) < 5:
            print("🔴 VAKUM: %s tablosunda `ads.*` yalnız %d anahtar — boş "
                  "kümede her iddia doğrudur." % (d, len(a)))
            return 2

    ihlal = []

    # ═══ Y1 · TAŞIYICI — CTA reklamı ADLANDIRIR ══════════════════════════
    for d, adaylar in REKLAM_SOZCUGU.items():
        deger = ads[d].get(CTA)
        if not deger:
            ihlal.append("`%s` %s tablosunda YOK — giriş noktasının CTA'sı "
                         "anahtarsız." % (CTA, d.upper()))
            continue
        kelimeler = re.findall(r"\w+", deger.lower())
        if not any(a in kelimeler for a in adaylar):
            ihlal.append(
                "`%s` %s cümlesi ('%s') REKLAM demiyor. Ödüllü reklamın bedeli "
                "para değil DİKKATTİR — ama yine de bir bedeldir ve "
                "söylenmeden alınamaz. 'WATCH' tek başına NEYİ izleyeceğini "
                "söylemez." % (CTA, d.upper(), deger))

    # ═══ Y2 · yerleşim başlıkları HAM literal değil ══════════════════════
    baslik = _govde(yer, "title")
    if baslik is None:
        print("🔴 VAKUM: `RewardedPlacement.title` gövdesi ayrıştırılamadı.")
        return 2
    for m in re.finditer(r'return\s+"([^"]+)"', baslik):
        ihlal.append(
            "`RewardedPlacement.title` HAM literal döndürüyor: \"%s\". Hemen "
            "altındaki `line` çevriliyken başlığın çevrilmemesi, tek kartta "
            "karışık dil demektir." % m.group(1))

    # ═══ Y3 · rayın CTA'sı ham literal değil ═════════════════════════════
    for m in re.finditer(r'BrandChip\(\s*"([^"]+)"', ray):
        ihlal.append(
            "Ray CTA'sı HAM literal: `BrandChip(\"%s\")` — Türkçe oynayan "
            "oyuncu İngilizce bir eylem sözcüğü görür." % m.group(1))

    # ═══ Y4 · küme simetrisi + baskı dili ════════════════════════════════
    kumeler = {d: set(a) for d, a in ads.items()}
    ortak = set.intersection(*kumeler.values())
    for d, k in kumeler.items():
        for eksik in sorted(k - ortak):
            ihlal.append(
                "`%s` yalnız %s tablosunda var — reklam yüzeyinde tek dilli "
                "anahtar, o dilin oyuncusuna ham anahtar gösterir."
                % (eksik, d.upper()))
    for d, a in ads.items():
        for k, v in sorted(a.items()):
            if BASKI.search(v):
                ihlal.append(
                    "`%s` %s cümlesinde aciliyet/sahte-kıtlık dili var: '%s'. "
                    "Para etiği: sahte kıtlık YOK." % (k, d.upper(), v))

    if ihlal:
        print("🔴 REKLAM RAYI DÜRÜST DEĞİL — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ REKLAM RAYI DÜRÜST — CTA iki dilde de REKLAM diyor · %d `ads.*` "
          "anahtarı iki dilde simetrik · yerleşim başlıkları ve CTA anahtardan "
          "geliyor (ham literal 0) · baskı/sahte-kıtlık dili yok"
          % len(ortak))
    return 0


sys.exit(main())
