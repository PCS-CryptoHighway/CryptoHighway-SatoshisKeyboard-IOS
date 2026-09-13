#!/usr/bin/env python3
"""
UYUM YÜZEYLERİ NÖBETİ — Binance atfı · grafik uyarısı · giriş kapısı · mağaza cümlesi · vitrin determinizmi (2026-09-10)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Beş anayasa kuralı bugün TUTUYOR ama beşi de kapısızdı (08-25 denetimi):
"Powered by Binance" yazılmıyor (yalnız atıf + bağlantısızlık beyanı);
CryptoView ve ikizlerinde SIMULATED filigranı + TradingDisclaimerFooter
duruyor; giriş kapısında üçüncü-taraf marka görseli ve finansal ürün vaadi
yok (authoptions varlıkları söküldü, BrandGateMark geldi); mağaza metnindeki
doğrulanamayan 'Nothing is bought that isn't earned' cümlesi durduruldu;
Terminal vitrini gün-sayısıyla deterministik, kıtlık iması yok. Hepsi yorumla
korunuyordu — yorum kapı değildir.

═══ YASALAR (yorumlar sökülerek) ═══════════════════════════════════════════
  Y1  BINANCE: "powered by binance" Swift/strings/AppStoreSubmission'da 0;
      `auth.footer.marketData` EN = "MARKET DATA · BINANCE PUBLIC API";
      iOS yedek uyarı metni "not affiliated" + "Binance" taşır.
  Y2  GRAFİK UYARISI: CryptoView · CoinDetailView (WebView grafiğini KENDİ
      çizenler) hem `.simulatedChartWatermark()` hem `TradingDisclaimerFooter()`
      taşır; Market · PnlAnalysisView · ProView (grafiği `MarketChartSection`a
      devredenler) `TradingDisclaimerFooter()` taşır — filigran bileşenin
      içindedir ve `simulated_kapsam_guard` onu ayrıca çiviler.
  Y3  GİRİŞ KAPISI: View/Auth altında `Image("…")` adı borsa/cüzdan markası
      taşımaz (binance|coinbase|kraken|bybit|okx|metamask|authoption); Swift
      literallerinde finansal ürün vaadi yok (perps|dao vote|staking|yield farming|apy).
  Y4  MAĞAZA CÜMLESİ: 'nothing is bought' / "isn't earned" kalıbı
      AppStoreSubmission/*.md + strings değerleri + Swift literallerinde 0
      (`identity.claim.err.notEarned.title` "The naming isn't earned yet." bir
      hata mesajıdır, mağaza iddiası değil — MUAF, adıyla).
  Y5  VİTRİN: `SelectPairSheet.showcasePair` `ordinality(of: .day` ile seçer;
      gövdesinde random/shuffled/arc4random yok; EN/TR değerlerinde
      'today only|bugüne özel|limited time|sınırlı süre|son şans' 0.
  VAKUM: dosya yoksa / gövde çözülemezse exit 2.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ASC = KOK / "AppStoreSubmission"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DISCLAIMER_VM = KAYNAK / "ViewModel/DisclaimerViewModel.swift"
# 🔴 `ProView` 2026-09-15'te IKILI'den TEKLI'ye TAŞINDI — ölçülmüş gerekçeyle.
#
# Ekran o turda ölü yüzeyden diriltildi ve grafiği WKWebView'li
# `TradingChart`ten yerli `MarketChartSection`a geçti. Filigran artık
# yüzeyde DEĞİL, bileşenin İÇİNDE (`CandleStickGraph.swift` →
# `PriceLineChart` → `.simulatedChartWatermark()`).
#
# ⚠ BU BİR MUAFİYET DEĞİL, EMSAL UYGULAMASI: `Market.swift` tam olarak aynı
#   yoldan çizer ve DOĞDUĞUNDAN BERİ TEKLI listesindedir. İki ekran aynı
#   bileşeni kullanıp farklı yasaya tabi olamaz.
#
# ⚠ VE GARANTİ KAYBOLMADI, YER DEĞİŞTİRDİ: `simulated_kapsam_guard`
#   `Components/CryptoMarket/CandleStickGraph.swift` dosyasını AYRICA
#   çiviliyor (kendi listesinde adıyla yazılı). Filigran oradan silinirse
#   O nöbet kırmızı yanar. Buraya filigran şartı geri konsaydı ekranda
#   İKİ filigran çizilirdi — düzeltme değil, kusur.
IKILI = ["View/Main/Terminal/CryptoView.swift", "View/Main/Pro/CoinDetailView.swift"]
TEKLI = ["View/Main/Market/Market.swift", "View/Main/Activity/PnlAnalysisView.swift",
         "View/Main/Pro/ProView.swift"]
SELECT_PAIR = KAYNAK / "NewComponents/Sheets/SelectPairSheet.swift"
MARKA = re.compile(r"binance|coinbase|kraken|bybit|okx|metamask|authoption", re.I)
FIN = re.compile(r"\bperps\b|dao vote|\bstaking\b|yield farming|\bapy\b", re.I)
MAGAZA = re.compile(r"nothing is bought|isn.t earned", re.I)
MUAF_ANAHTAR = {"identity.claim.err.notEarned.title"}
KITLIK = re.compile(r"today only|bugüne özel|limited time|sınırlı süre|son şans|last chance", re.I)
RASTGELE = re.compile(r"random|shuffled|arc4random", re.I)


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    d = 0
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[j:k + 1]
    return ""


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    for p in [DISCLAIMER_VM, SELECT_PAIR, *TABLOLAR.values()] + [KAYNAK / r for r in IKILI + TEKLI]:
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p); return 2
    t = {dil: tablo(p) for dil, p in TABLOLAR.items()}
    if any(len(v) < 1000 for v in t.values()):
        print("🔴 VAKUM: tablo çözülemedi"); return 2
    ihlal = []
    swift = {}
    for f in KAYNAK.rglob("*.swift"):
        if any(part.startswith(".") for part in f.parts):
            continue
        swift[f] = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
    if len(swift) < 300:
        print("🔴 VAKUM: %d Swift dosyası" % len(swift)); return 2
    asc = "\n".join(p.read_text(encoding="utf-8", errors="replace") for p in ASC.glob("*.md")) if ASC.exists() else ""
    if len(asc) < 1000:
        print("🔴 VAKUM: AppStoreSubmission/*.md okunamadı"); return 2

    # Y1
    for f, s in swift.items():
        if "powered by binance" in s.lower():
            ihlal.append("Y1 %s 'Powered by Binance' — izinsiz marka ilişkisi" % f.name)
    for dil, tt in t.items():
        for k, v in tt.items():
            if "powered by binance" in v.lower():
                ihlal.append("Y1 %s `%s` 'Powered by Binance'" % (dil, k))
    if "powered by binance" in asc.lower():
        ihlal.append("Y1 AppStoreSubmission 'Powered by Binance'")
    if t["en"].get("auth.footer.marketData") != "MARKET DATA · BINANCE PUBLIC API":
        ihlal.append("Y1 `auth.footer.marketData` kanonik atıf değil: %r" % t["en"].get("auth.footer.marketData"))
    dvm = swift[DISCLAIMER_VM]
    if "not affiliated" not in dvm or "Binance" not in dvm:
        ihlal.append("Y1 yedek uyarı metninde Binance bağlantısızlık beyanı yok")

    # Y2
    for rel in IKILI:
        s = swift[KAYNAK / rel]
        if ".simulatedChartWatermark()" not in s:
            ihlal.append("Y2 %s `.simulatedChartWatermark()` yok — grafikte SIMULATED filigranı kayboldu" % rel.split("/")[-1])
        if "TradingDisclaimerFooter()" not in s:
            ihlal.append("Y2 %s `TradingDisclaimerFooter()` yok" % rel.split("/")[-1])
    for rel in TEKLI:
        if "TradingDisclaimerFooter()" not in swift[KAYNAK / rel]:
            ihlal.append("Y2 %s `TradingDisclaimerFooter()` yok" % rel.split("/")[-1])

    # Y3 + Y4 (Swift literalleri)
    for f, s in swift.items():
        if "View/Auth/" in str(f):
            for m in re.finditer(r'Image\("([^"]+)"\)', s):
                if MARKA.search(m.group(1)):
                    ihlal.append("Y3 %s `Image(\"%s\")` — giriş kapısında üçüncü-taraf marka görseli" % (f.name, m.group(1)))
            for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
                if FIN.search(lit):
                    ihlal.append("Y3 %s literal `%s` — olmayan finansal ürün vaadi" % (f.name, lit[:60]))
        for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
            if MAGAZA.search(lit):
                ihlal.append("Y4 %s literal `%s` — durdurulmuş mağaza cümlesi" % (f.name, lit[:60]))
    for dil, tt in t.items():
        for k, v in tt.items():
            if k in MUAF_ANAHTAR:
                continue
            if MAGAZA.search(v):
                ihlal.append("Y4 %s `%s`: %s" % (dil, k, v[:60]))
            if KITLIK.search(v) and ("showcase" in k or "vitrin" in k or "pair" in k.lower()):
                ihlal.append("Y5 %s `%s` vitrin kıtlık iması: %s" % (dil, k, v[:60]))
    if MAGAZA.search(asc):
        ihlal.append("Y4 AppStoreSubmission/*.md durdurulmuş cümleyi taşıyor")

    # Y5
    sp = swift[SELECT_PAIR]
    g = govde(sp, "private var showcasePair")
    if not g:
        print("🔴 VAKUM: `showcasePair` gövdesi çözülemedi"); return 2
    if "ordinality(of: .day" not in g:
        ihlal.append("Y5 `showcasePair` gün-sayısıyla seçmiyor — vitrin deterministik değil")
    if RASTGELE.search(g):
        ihlal.append("Y5 `showcasePair` rastgele seçiyor (%s)" % RASTGELE.search(g).group(0))

    if ihlal:
        print("🔴 UYUM YÜZEYLERİ: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ UYUM YÜZEYLERİ TEMİZ — Binance atfı kanonik · %d grafik ekranında filigran+footer · giriş kapısı markasız · mağaza cümlesi 0 · vitrin deterministik (%d dosya)"
          % (len(IKILI) + len(TEKLI), len(swift)))
    return 0


sys.exit(main())
