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

  K3  BEŞ CÜMLE VAR OLMAYAN BEŞ MEKANİĞİ ADLANDIRIYORDU (2026-09-09,
      indeks:3.8b). "DAILY SPIN / GÜNLÜK ÇEVİRME" + "One free spin":
      sunucu `daily_wheel` için SABİT 200 Gold veriyor ve ödül dosyasında
      tek bir rastgeleci (`Math.random`/`randomInt`) YOK — çevrilecek çark
      da çekilecek kura da yok (ikon zaten `gift.fill`). "REFORGE BOOST"
      + "Speed up the Reforge": Reforge SENKRON; `RefinementResult`ta tek
      bir süre/bitiş/cooldown alanı yok, `refinement.service.ts` içinde
      `setTimeout|delay|queue|job|worker|schedul` sıfır eşleşme —
      kısaltılacak saat YOK. "DOUBLE UP / İKİYE KATLA": düz 100 Gold,
      katlanan önceki bir ödül YOK. "SECOND WIND" için revive mekaniği,
      "REFILL / Top up your energy" için enerji sistemi kodda hiç yok.
      🔴 VE BU NÖBET O GÜN YEŞİL KOŞUYORDU: Y4 yalnız aciliyet/sahte-kıtlık
      KELİMELERİNİ sınıyordu, *"bu cümlenin anlattığı mekanik VAR MI"* diye
      hiç sormuyordu. Kör nokta canlıydı — yeşil, "orada bakmadım"ın da
      rengidir.

Yedi yasa:
  Y1  TAŞIYICI: CTA çipi REKLAM kelimesini taşır — iki dilde de. Bedeli
      adlandırmayan bir giriş noktası, bedeli gizler.
  Y2  Oyuncuya görünen hiçbir dize `RewardedPlacement`ta HAM literal
      değildir (başlıklar anahtardan gelir).
  Y3  Rayın CTA'sı ham literal değildir.
  Y4  `ads.*` anahtar kümesi iki dilde AYNI; ve hiçbir `ads.*` cümlesi
      aciliyet/sahte-kıtlık/suçlama dili taşımaz.
  Y5  VAKUM: dosya/tablo okunamaz, `ads.*` kümesi boş, mekanik sözlüğü boş,
      yerleşim ayrıştırılamaz ya da Swift ağacı hiç dosya vermiyorsa KIRMIZI.
      (`all([])` doğrudur — boş küme hüküm veremez.)
  Y6  ADI OLAN MEKANİK VAR OLMALI — iki fıkra:
      Y6a SÖZLÜK: hiçbir `ads.*` cümlesi, kodda karşılığı ÖLÇÜLEREK
          bulunmayan bir mekaniği adlandıramaz (çark/çevirme · hızlandır ·
          katla/çarpan · revive · enerji). Her yasak jeton, o mekaniğin
          YOKLUĞUNU ölçen kanıtla birlikte yazılır.
      Y6b ÖLÜ YERLEŞİM: `isShopRail == false` OLAN ve Swift ağacında
          `RewardedPlacement.swift` DIŞINDA hiç anılmayan bir placement
          (= bugün hiçbir yerden gösterilemez) KENDİNE AİT oyuncu metni
          taşıyamaz; ORTAK "açık değil" anahtarlarına bağlanır. Simetrik
          hüküm: GÖSTERİLEBİLEN bir placement o ortak anahtarları
          KULLANAMAZ (oyuncuya "açık değil" yazan canlı bir kart).
          ⚠ Bu fıkra kendi kapsamını ÖLÇER (ağaç taranır), elle yazılmaz —
          bir placement gerçekten kurulduğu gün yasa kendiliğinden döner.
  Y7  KAPALI DEVRE: `title`/`line`in istediği her anahtar İKİ tabloda da
      TANIMLI. (Y4 tabloları birbirine göre sınar; Y7 Swift'i tablolara
      göre sınar — yeniden adlandırma yarısı yapılırsa oyuncu ham anahtar
      görür.)

⚠ DÜRÜST SINIR (T18 nöbetinin aynı uyarısı): Y6a SÖZLÜK TABANLIDIR. Yeni
bir varyant görülürse listeye EKLENİR. Yasak jetonların hepsi bugün ÖLÇÜLMÜŞ
bir yokluğa bağlıdır; mekanik gerçekten kurulduğu gün jeton listeden ÇIKAR —
yasa "bu kelimeyi yazma" değil, "yazdığın şey OLSUN"dur.

⚠ BÜYÜK HARF TUZAĞI — İKİ YÖNLÜ. `"GÜNLÜK ÇEVİRME"` içindeki `İ`, Python'un
`re.I`si ile `i`ye EŞLEŞMEZ (`"İ".lower()` iki kod noktası üretir): re.I ile
yazılmış bir nöbet, tam da yakalaması gereken BÜYÜK HARFLİ Türkçe başlığı
sessizce kaçırır. Ama TERSİ de doğrudur ve bu nöbet ilk yazıldığında ORAYA
düştü: Türkçe `I`→`ı` kuralı İNGİLİZCE tabloya da uygulanınca `"DAILY SPIN"`
`"daıly spın"` oldu ve `\\bspin\\b` deseni hiç eşleşmedi — MUT-1 yeşil kaldı.
Bu yüzden `_kucult(deger, dil)` DİLİ SORAR; desenler küçük harfle yazılır.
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

# ═══ Y6b · KURULMAMIŞ YERLEŞİMLERİN ORTAK DİZELERİ ══════════════════════
ORTAK = {"title": "ads.placement.unavailable.title",
         "line": "ads.unavailable.line"}

# ═══ Y6a · MEKANİK SÖZLÜĞÜ ══════════════════════════════════════════════
# (desen, mekaniğin adı, YOKLUĞUNU ölçen kanıt). Desenler KÜÇÜK HARFLE
# yazılır; değer `_kucult()`ten geçer (Türkçe büyük harf tuzağı — başlığa
# bak). Sınırlar `\b` ile çakılıdır: ölçümde `çark` jetonu Türkçe
# "açarken/uçarken" kelimelerinin İÇİNDEN 7 SAHTE eşleşme üretmişti —
# `\bçark` bunların hiçbirini görmez ([[feedback_ham_sayi_yaniltir]]).
MEKANIK_SOZLUK = {
    "en": [
        (r"\b(spin|spins|spinning|spun|wheel|roulette|raffle|jackpot"
         r"|lottery)\b", "çark/kura",
         "sunucu `daily_wheel` için SABİT 200 Gold veriyor; ödül yolunda "
         "tek bir rastgeleci yok, iOS ağacında prize-wheel arayüzü 0"),
        (r"\b(speed ?-?up|speed it up|faster|instantly finish"
         r"|skip the wait|shorten the wait|cut the wait|boost|boosts"
         r"|boosted)\b", "hızlandırma/güçlendirme",
         "Reforge senkron; `RefinementResult`ta süre/bitiş/cooldown alanı "
         "YOK — kısaltılacak saat yok"),
        (r"\b(double|doubles|doubled|triple|multiply|multiplier|2x)\b|×2",
         "katlama/çarpan",
         "`reward_double` düz `rewardGold` veriyor; katlanan önceki bir "
         "ödül ya da çarpan yok"),
        (r"\b(revive|revived|second wind|extra life|continue your run)\b",
         "revive",
         "LFA'da revive mekaniği kodda yok (ve LFA mekaniği DONUK)"),
        (r"\b(energy|stamina|fuel|refill|refills)\b", "enerji",
         "oyunda enerji/stamina sistemi kodda hiç yok"),
    ],
    "tr": [
        (r"\bçevirme\w*\b|\bçevir\b|\bçevrilir\b|\bdöndür\w*\b|\bçark\w*\b"
         r"|\bkura\b|\bçekiliş\w*\b|\brulet\w*\b|\bikramiye\w*\b",
         "çark/kura",
         "sunucu `daily_wheel` için SABİT 200 Gold veriyor; ödül yolunda "
         "tek bir rastgeleci yok, iOS ağacında prize-wheel arayüzü 0"),
        (r"\bhızlandır\w*\b|\bhızlan\b|\bbeklemeyi atla\w*\b"
         r"|\banında bitir\w*\b|\bsüreyi kısalt\w*\b", "hızlandırma",
         "Reforge senkron; `RefinementResult`ta süre/bitiş/cooldown alanı "
         "YOK — kısaltılacak saat yok"),
        (r"\bkatla\w*\b|\biki katı\b|\bçarpan\w*\b|×2", "katlama/çarpan",
         "`reward_double` düz `rewardGold` veriyor; katlanan önceki bir "
         "ödül ya da çarpan yok"),
        (r"\bdirilt\w*\b|\bcanlan\w*\b|\bikinci nefes\b|\bek can\b",
         "revive",
         "LFA'da revive mekaniği kodda yok (ve LFA mekaniği DONUK)"),
        (r"\benerji\w*\b|\bdayanıklılık\w*\b|\byakıt\w*\b|\bdoldur\w*\b",
         "enerji/dolum",
         "oyunda enerji/stamina sistemi kodda hiç yok"),
    ],
}


def _kucult(s: str, dil: str) -> str:
    """Dilin KENDİ kuralıyla küçült — küçültme dile bağlıdır.

    `İ`→`i` her dilde doğrudur (`İ` yalnız Türkçede vardır ve Python'un
    `str.lower()`ü onu İKİ kod noktasına açar; `re.I` bu yüzden büyük
    harfli Türkçe başlıkları sessizce kaçırır).

    🔴 AMA `I`→`ı` YALNIZ TÜRKÇEDE DOĞRUDUR — ve bu nöbet ilk yazıldığında
    o kural İNGİLİZCE tabloya da uygulanıyordu. Sonuç: `"DAILY SPIN"`
    `"daıly spın"` oluyordu ve `\\bspin\\b` deseni HİÇBİR ZAMAN
    eşleşmiyordu. MUT-1 (sözlüğe "DAILY SPIN" geri konur) YEŞİL kaldı ve
    kusuru ortaya çıkardı: yasa iki yerde değil, DEDEKTÖR kördü. Aynı
    körlük `REFILL` · `REVIVE` · `MULTIPLIER` gibi içinde `I` geçen HER
    İngilizce jetonu kapsardı ([[feedback_mutasyon_yesil_kalirsa]])."""
    s = s.replace("İ", "i")
    if dil == "tr":
        s = s.replace("I", "ı")
    return s.lower()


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


def _govde(kod: str, imza: str, tip: str = "String"):
    """`var <imza>: <tip> {` … eşleşen `}`."""
    m = re.search(r"var\s+" + re.escape(imza) + r"\s*:\s*"
                  + re.escape(tip) + r"\s*\{", kod)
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


def _dallar(govde: str):
    """`switch` gövdesini (etiket listesi, dal metni) çiftlerine ayırır.

    Çok etiketli dalları da verir: `case .a, .b, .c:` üç ada AYNI dalı
    bağlar — tek etiketli varsayan bir ayrıştırıcı, ortak dizeye bağlanmış
    üç placement'ı sessizce GÖRMEZDİ."""
    for parca in re.split(r"\bcase\s+", govde)[1:]:
        m = re.match(r"((?:\.\w+\s*,\s*)*\.\w+)\s*:", parca)
        if not m:
            continue
        adlar = [a.strip().lstrip(".") for a in m.group(1).split(",")]
        yield adlar, parca[m.end():]


def _anahtar_haritasi(kod: str, imza: str):
    """`title`/`line` gövdesinde placement adı → AppLocale anahtarı."""
    govde = _govde(kod, imza)
    if govde is None:
        return None
    harita = {}
    for adlar, dal in _dallar(govde):
        m = re.search(r'AppLocale\.t\("([^"]+)"\)', dal)
        for ad in adlar:
            harita[ad] = m.group(1) if m else None
    return harita


def _ray_haritasi(kod: str):
    """`isShopRail` gövdesinde placement adı → True/False."""
    govde = _govde(kod, "isShopRail", "Bool")
    if govde is None:
        return None
    harita = {}
    for adlar, dal in _dallar(govde):
        m = re.match(r"\s*return\s+(true|false)\b", dal)
        for ad in adlar:
            harita[ad] = (m.group(1) == "true") if m else None
    return harita


def _swift_agaci():
    """Denetlenen Swift ağacı — türetilmiş/üçüncü-parti kovalar HARİÇ.

    Kapsam ölçülür ve BASILIR: kapsamı ölçülmemiş bir araç "denetleniyor"
    sandırır ([[feedback_arac_kapsami]])."""
    # 🔴 `/.claude/` (2026-09-22): ajan worktree'leri `.claude/worktrees/`
    #   altında deponun TAM KOPYASINI taşır. rglob onları da sayıyordu:
    #   beş worktree açıkken dış çağrı yeri sayısı şişti ve nöbet kodda hiçbir
    #   şey değişmeden 6 kusurla kırmızı yandı. Kopya ağaç ürün değildir.
    disari = ("/build/", "/Pods/", "/node_modules/", "/.git/",
              "/DerivedData/", "/.build/", "/.claude/")
    return [p for p in KOK.rglob("*.swift")
            if not any(d in str(p) for d in disari)]


def _dis_atif_sayisi(ad: str, agac) -> int:
    """`.<ad>` jetonu `RewardedPlacement.swift` DIŞINDA kaç DOSYADA geçiyor.

    Yorumlar SOYULUR: bir placement'ı yalnız ANLATAN yorum onu canlı
    yapmaz ([[feedback_yorum_kodu_taklit_eder]])."""
    jeton = "." + ad
    desen = re.compile(r"\." + re.escape(ad) + r"\b")
    sayac = 0
    for p in agac:
        if p == YERLESIM:
            continue
        try:
            ham = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if jeton not in ham:          # ucuz ön eleme
            continue
        if desen.search(_yorum_soy(ham)):
            sayac += 1
    return sayac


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

    # ═══ Y5 · VAKUM — Y6/Y7'nin kapsamı ÖNCE ölçülür ═════════════════════
    # `all([])` doğrudur: körleşmiş bir dedektör, temiz bir ağaçla AYNI
    # şekle sahiptir ([[feedback_vakum_basari]]). Her kapsam ayrı sayılır.
    for d in TABLOLAR:
        if not MEKANIK_SOZLUK.get(d):
            print("🔴 VAKUM: %s mekanik sözlüğü BOŞ — Y6a hiçbir şey "
                  "sınamaz ama yeşil basar." % d.upper())
            return 2
    yerlesimler = dict(re.findall(r'\bcase\s+(\w+)\s*=\s*"([^"]+)"', yer))
    if len(yerlesimler) < 2:
        print("🔴 VAKUM: `RewardedPlacement` enum'ında yalnız %d case "
              "ayrıştırıldı — Y6b kapsamsız." % len(yerlesimler))
        return 2
    raylar = _ray_haritasi(yer)
    if not raylar:
        print("🔴 VAKUM: `isShopRail` gövdesi ayrıştırılamadı — bir "
              "placement'ın gösterilip gösterilmediği ÖLÇÜLEMEZ.")
        return 2
    anahtarlar = {imza: _anahtar_haritasi(yer, imza)
                  for imza in ("title", "line")}
    for imza, harita in anahtarlar.items():
        if not harita:
            print("🔴 VAKUM: `RewardedPlacement.%s` gövdesi "
                  "ayrıştırılamadı." % imza)
            return 2
    agac = _swift_agaci()
    if not agac:
        print("🔴 VAKUM: Swift ağacı 0 dosya verdi — Y6b'nin 'hiç çağrı "
              "yeri yok' hükmü ölçüme değil KÖRLÜĞE dayanırdı.")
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

    # ═══ Y6a · ADI OLAN MEKANİK VAR OLMALI — sözlük ══════════════════════
    # 🔴 BU DÖNGÜ BİR TUR BOYUNCA KENDİ YASAĞINI SIZDIRDI (2026-09-10).
    # Eski hâli her tabloyu YALNIZ KENDİ DİLİNİN sözlüğüyle sınıyordu
    # (`MEKANIK_SOZLUK[d]`) ve küçültmeyi DEĞERİN diliyle yapıyordu
    # (`_kucult(v, d)`). İki kusur birleşince yasak kelime öteki tablodan
    # GERİ GİRİYORDU: Türkçe tabloya yazılmış "DAILY SPIN", Türkçe kuralıyla
    # `daıly spın` olup İngilizce `\bspin\b` desenini ıskalıyor, üstelik
    # İngilizce sözlük o tabloya HİÇ uygulanmıyordu.
    # Dosyanın kendi başlığı bu tuzağı ZATEN anlatıyordu — ama anlatan bir
    # yorum, kapatan bir kod değildir.
    # ⇒ Her tablo HER İKİ sözlükle sınanır ve küçültme SÖZLÜĞÜN diliyle
    #   yapılır. Aynı jetonu iki sözlük birden yakalarsa bir kez raporlanır.
    for d, a in ads.items():
        for k, v in sorted(a.items()):
            gorulen = set()
            for sozluk_dili, desenler in MEKANIK_SOZLUK.items():
                for desen, mekanik, kanit in desenler:
                    m = re.search(desen, _kucult(v, sozluk_dili))
                    if not m or (k, mekanik) in gorulen:
                        continue
                    gorulen.add((k, mekanik))
                    ihlal.append(
                        "`%s` %s cümlesi ('%s') VAR OLMAYAN bir mekaniği "
                        "adlandırıyor — '%s' → %s (sözlük: %s). Ölçüm: %s. "
                        "Düzeltme COPY-ONLY'dir: eksik mekanik İNŞA EDİLMEZ, "
                        "adı gerçeği söyler."
                        % (k, d.upper(), v, m.group(0), mekanik,
                           sozluk_dili.upper(), kanit))

    # ═══ Y6b · ÖLÜ YERLEŞİM kendi metnini taşıyamaz ══════════════════════
    for ad in sorted(yerlesimler):
        rayda = raylar.get(ad)
        if rayda is None:
            ihlal.append(
                "`%s` placement'ı `isShopRail` switch'inde YOK — gösterilip "
                "gösterilmediği ÖLÇÜLEMİYOR." % ad)
            continue
        dis = _dis_atif_sayisi(ad, agac)
        olu = (not rayda) and dis == 0
        for imza, ortak_anahtar in ORTAK.items():
            anahtar = anahtarlar[imza].get(ad)
            if anahtar is None:
                ihlal.append(
                    "`%s` placement'ının `%s` dalı bir AppLocale anahtarı "
                    "döndürmüyor." % (ad, imza))
                continue
            if olu and anahtar != ortak_anahtar:
                ihlal.append(
                    "`%s` bugün HİÇBİR YERDEN gösterilemiyor (isShopRail "
                    "false · ağaçta %d dış çağrı yeri) ama KENDİNE AİT "
                    "oyuncu metni taşıyor: `%s`. Var olmayan bir mekaniği "
                    "adlandıran metin, gösterilemez olsa bile yalandır ve "
                    "bayrak açıldığı gün oyuncuya basılır — ortak `%s` "
                    "anahtarına bağlanmalı." % (ad, dis, anahtar,
                                                ortak_anahtar))
            if (not olu) and anahtar == ortak_anahtar:
                ihlal.append(
                    "`%s` GÖSTERİLEBİLİR (isShopRail=%s · %d dış çağrı yeri) "
                    "ama ortak 'açık değil' anahtarını (`%s`) kullanıyor — "
                    "oyuncu açık bir kartta 'açık değil' okur."
                    % (ad, rayda, dis, ortak_anahtar))

    # ═══ Y7 · KAPALI DEVRE — Swift'in istediği anahtar tabloda var mı ════
    for imza, harita in anahtarlar.items():
        for ad, anahtar in sorted(harita.items()):
            if anahtar is None:
                continue
            for d in TABLOLAR:
                if anahtar not in tablolar[d]:
                    ihlal.append(
                        "`%s` anahtarı (%s.%s) %s tablosunda TANIMSIZ — "
                        "AppLocale ham anahtarı ekrana basar. Yeniden "
                        "adlandırma yarım kalmış." % (anahtar, ad, imza,
                                                      d.upper()))

    if ihlal:
        print("🔴 REKLAM RAYI DÜRÜST DEĞİL — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    olu_sayisi = sum(
        1 for ad in yerlesimler
        if not raylar.get(ad) and _dis_atif_sayisi(ad, agac) == 0)
    print("✅ REKLAM RAYI DÜRÜST — CTA iki dilde de REKLAM diyor · %d `ads.*` "
          "anahtarı iki dilde simetrik · yerleşim başlıkları ve CTA anahtardan "
          "geliyor (ham literal 0) · baskı/sahte-kıtlık dili yok · %d yasak "
          "mekanik jetonu %d cümlede aranıp bulunamadı (%d Swift dosyası "
          "tarandı) · %d/%d yerleşim ÖLÜ ve ortak 'açık değil' dizesinde"
          % (len(ortak),
             sum(len(v) for v in MEKANIK_SOZLUK.values()),
             sum(len(a) for a in ads.values()),
             len(agac), olu_sayisi, len(yerlesimler)))
    return 0


sys.exit(main())
