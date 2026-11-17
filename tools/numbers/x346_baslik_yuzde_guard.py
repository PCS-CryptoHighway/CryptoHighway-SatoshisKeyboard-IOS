#!/usr/bin/env python3
"""X346 BİLİNMEYEN 24 SA YÜZDESİ BAŞLIKTA DA 0 DEĞİLDİR — Piyasa başlığı + aynı rol (2026-11-16) · mutasyon: x346_baslik_yuzde_mutasyon.py

Bulgu (denetim tur 6 § B-2, X338'in şartı): Fun › Piyasa başlığı (`Market.swift` → `MarketBottomControls` → `CoinAction`)
`/market/tickers` gelene dek ya da istek düşünce yeşil «%0,00» basıyordu; aynı anda arama satırı «—». Kök: başlık
`formattedPnl(marketVM.dayChangePct, …)` okuyordu — `dayChangePct`in 0'ı hem «değişmedi» hem «bilinmiyor»; «bilinmiyor»u
taşıyan `dayChangeBilinen` (Pro başlığı `ProCoinCard` okuyor) Piyasa'da okunmuyordu; `CoinAction` her metni yeşil / kırmızı
boyuyordu. KARAR 163 (c+d): liste ve başlık TEK sayı; «her şey gerçek»: bilinmeyen 0 yazılmaz, renk / yön almaz.

  B  BAŞLIK — Piyasa başlığı `marketVM.dayChangePctBilinen.map { formattedPnl($0, …) } ?? "—"`; uygulamada
     `formattedPnl(marketVM.dayChangePct` yok; `CoinAction` «—»yu `Color.rdlSoluk` ile çizer, metin ve zemin aynı renk.
  P  PRO KAPISI — `ProCoinCard.degisimBilinen` varsayılansız (`let`), her çağıran `marketVM.dayChangeBilinen` verir;
     `dayChangePctBilinen` = `dayChangeBilinen ? dayChangePct : nil`.
  Y  YÜRÜTME — gerçek `SK24SaatDegisim.bilinen` swiftc'de 7 vaka; `degisimiCanliyaBagla` `dayChangeBilinen`ı ondan yazar
     (referans + canlıdan türeyen yüzde de gerçektir: arama satırının kuralı), `loadTickerStats` yalnız `tickerYuzdeGeldi`yi
     yazar; `dayChangeBilinen` yazarları yalnız sembol değişimi (`false`) + bağlayıcı; sembol değişince `tickerYuzdeGeldi`
     de sıfırlanır.
  S  SIFIR TARAMASI (aynı rol, 11-16 sayıldı: 6 yer) — uygulamada `priceChangePercentage(24h|1h) ?? 0` yok · Pro coin
     listesi bilinmeyeni "" yazar, satır `.nan`ı soluk çizer · `CoinStatsViewModel` dört yüzdesi `Double?` (5m / 6h
     kaynağı yok → nil) · `CoinStatsCard` nil'i «—» soluk basar · CoinDetail 24 sa `dayChangePctBilinen` · `CoinValue`
     «—»yu (X368: yüzde de birimsiz «—») yön renginde değil soluk çizer.
  Z  X353 SEMBOL DEĞİŞİMİ (4. denetim şartı) — `start()` sembol değişince `semboleGec(cleanSymbol)`i sembolü yazmadan ÖNCE
     çağırır; `semboleGec` ticker bayraklarını, 24 sa sayılarını / uçlarını / hacmi VE FİYATI bırakır: `lastPrice` yeni
     coinin depodaki fiyatına (yoksa 0), referans depodaki açılışına (yoksa nil) çekilir, sonra bağlar. Eskiden `lastPrice`
     eski coinde kalıyor, yeni coinin referansı ilk tikten önce gelince yüzde ESKİ fiyat ÷ YENİ referanstan türüyordu
     (BTC → ETH binlerce yüzde; swiftc vaka 8–9 bunu sayıyla gösterir). `lastPrice` yazarları yalnız iki tik yazarı +
     grafiğin ilk boyaması + `semboleGec`. Tutarın kapısı `dayChangeTutarBilinen` (`tickerTutarGeldi`); `CoinValue` tutarı
     ve yüzdeyi `Double?` alır, her çağıran kapıları verir (uygulamada `changePct: marketVM.dayChangePct` yok).
     `ProCoinCard` metni DE rengi DE tek kapıdan (`yuzdeBilinen` = `degisimBilinen && price > 0`) okur; bilinen tam 0
     beş yüzeyde tek davranış: işaretsiz sayı, rengi basılan değerin yönü — 0 nötr (X381 · Onay 292 Kalem 1, HÜKÜM A;
     `skYonRengi`; eskiden «eksi olmayan yönün renginde»: bir onarım kaydıydı, karar değil).
  K  X351 İSTATİSTİK KARTI — `CoinStatsViewModel` hacim · net hacim · alış oranı · işlem adedi `Double?` / `Int?`, varsayılansız
     ve literal yazarsız (kaynakları yok); `CoinStatsCard` dördünü `nil`de «—» soluk basar, oran çubuğu boş + soluk.
  M  X352 AYNI KALIP (11-16 sayıldı) — Manipülasyon kartı 5 dk değişimi ayrıntı gelene dek «—» soluk · bilet kapanış / açık
     kârı · TP/SL oda yüzdesi · Pro liste hacmi · `LivePriceText` (Piyasa başlığı + arama satırı fiyatı) bilinmeyeni «—»
     basar · uygulamada yüzde biçimleyicisine (`oranYuzde` · `…yuzde…(` · `formattedPnl`) `?? 0` giren satır yok.
     İkinci süpürme (denetim tur 10 § 6 · § 8): emir sayfası fiyat satırları + limit yer tutucusu fiyat yokken «—»
     (`marketVM.lastPrice > 0 ?` kapısı; uygulamada kapısız `formattedPrice(marketVM.lastPrice` yalnız çizilmeyen
     `MarketBottomControls.currentPrice` argümanında) · uPnL Server toplamı gelmeden «—» (`unrealizedPnlBilinen`).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X346_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X346_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
MARKET = UYG / "View/Main/Market/Market.swift"
EYLEM = UYG / "Components/CryptoMarket/CoinAction.swift"
KART = UYG / "NewComponents/Crypto/ProCoinCard.swift"
MVM = UYG / "ViewModel/MarketViewModel.swift"
DEGISIM = UYG / "NewComponents/Crypto/SK24SaatDegisim.swift"
STATVM = UYG / "ViewModel/CoinStatsViewModel.swift"
STATKART = UYG / "View/Main/Pro/CoinStatsCard.swift"
DETAY = UYG / "View/Main/Pro/CoinDetailView.swift"
SATIR = UYG / "View/Main/Pro/CryptoTickerRow.swift"
DEGER = UYG / "NewComponents/Crypto/CoinValue.swift"
MANIP = UYG / "SK/Ekranlar/Manipulation/SKManipPiyasaKarti.swift"
BILET = UYG / "SK/Ekranlar/Manipulation/SKManipBileti.swift"
TPSL = UYG / "Components/CryptoMarket/TpSlPosition.swift"
CANLI_FIYAT = UYG / "Components/Common/LivePriceText.swift"
EMIR = UYG / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
LIMIT = UYG / "Components/CryptoMarket/LeverageLimitMarket.swift"
GERCEK_ZAMAN = UYG / "ViewModel/RealTimeViewModel.swift"
PRO_EKRAN = UYG / "View/Main/Terminal/CryptoView.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = """
func vaka(_ n: Int, _ ad: String, _ s: Bool, _ b: Bool) { print(s == b ? "OK \\(n) \\(ad)" : "FAIL \\(n) \\(ad): \\(s) ≠ \\(b)") }
vaka(1, "referans yok, ticker yok → bilinmiyor", SK24SaatDegisim.bilinen(referans: nil, canli: 2000, gelenYuzdeVar: false), false)
vaka(2, "referans yok, ticker yüzdesi var → bilinen", SK24SaatDegisim.bilinen(referans: nil, canli: 0, gelenYuzdeVar: true), true)
vaka(3, "referans + canlı → türer, bilinen", SK24SaatDegisim.bilinen(referans: 1955, canli: 2000, gelenYuzdeVar: false), true)
vaka(4, "referans var, canlı yok → bilinmiyor", SK24SaatDegisim.bilinen(referans: 1955, canli: 0, gelenYuzdeVar: false), false)
vaka(5, "geçersiz referans (0) → bilinmiyor", SK24SaatDegisim.bilinen(referans: 0, canli: 2000, gelenYuzdeVar: false), false)
vaka(6, "canlı NaN → bilinmiyor", SK24SaatDegisim.bilinen(referans: 1955, canli: .nan, gelenYuzdeVar: false), false)
vaka(7, "referans ∞ → bilinmiyor", SK24SaatDegisim.bilinen(referans: .infinity, canli: 2000, gelenYuzdeVar: false), false)
// X353 — kusurun sayısı: eski coinin fiyatı (BTC) yeni coinin referansıyla (ETH) «bilinen» sayılır ve saçma yüzde türer;
// fiyat 0'a çekilince (depoda yeni coin yok) bilinmiyor. Saf işlev bunu ayıramaz → `semboleGec` fiyatı bırakmak ZORUNDA.
vaka(8, "X353 eski fiyat ÷ yeni referans: saf işlev «bilinen» der + binlerce yüzde",
     SK24SaatDegisim.bilinen(referans: 1811.8, canli: 64901, gelenYuzdeVar: false)
        && SK24SaatDegisim.goster(referans: 1811.8, canli: 64901, gelenDegisim: 0, gelenYuzde: 0).yuzde > 3000, true)
vaka(9, "X353 fiyat bırakılınca (0) bilinmiyor", SK24SaatDegisim.bilinen(referans: 1811.8, canli: 0, gelenYuzdeVar: false), false)
"""


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(degisim: str, yasa: dict[str, list[str]]) -> int:
    if "static func bilinen(referans: Double?, canli: Double, gelenYuzdeVar: Bool) -> Bool" not in degisim:
        yasa["Y"].append("`SK24SaatDegisim.bilinen(referans:canli:gelenYuzdeVar:)` yok")
        return 0
    with tempfile.TemporaryDirectory(prefix="x346-bilinen-") as t:
        src = Path(t) / "main.swift"
        src.write_text(degisim + "\n" + PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["Y"].append(f"SK24SaatDegisim swiftc derlenmedi: {hata[0][:200] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    if len(ok) != 9:
        yasa["Y"].extend([x for x in satir if not x.startswith("OK ")] or [f"vakalar eksik ({len(ok)}/9)"])
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {"B": [], "P": [], "Y": [], "S": [], "Z": [], "K": [], "M": [], "V1": []}
    market = kodsuz(oku(MARKET, yasa))
    eylem = kodsuz(oku(EYLEM, yasa))
    kart = kodsuz(oku(KART, yasa))
    mvm = kodsuz(oku(MVM, yasa))
    degisim = oku(DEGISIM, yasa)
    statvm = kodsuz(oku(STATVM, yasa))
    statkart = kodsuz(oku(STATKART, yasa))
    detay = kodsuz(oku(DETAY, yasa))
    satir = kodsuz(oku(SATIR, yasa))
    deger = kodsuz(oku(DEGER, yasa))
    manip = kodsuz(oku(MANIP, yasa))
    bilet = kodsuz(oku(BILET, yasa))
    tpsl = kodsuz(oku(TPSL, yasa))
    canli_fiyat = kodsuz(oku(CANLI_FIYAT, yasa))
    emir = kodsuz(oku(EMIR, yasa))
    limit = kodsuz(oku(LIMIT, yasa))
    gercek_zaman = kodsuz(oku(GERCEK_ZAMAN, yasa))
    pro_ekran = kodsuz(oku(PRO_EKRAN, yasa))
    if yasa["V1"]:
        print("🔴 x346_baslik_yuzde:")
        for s in yasa["V1"]:
            print(f"   V1  {s}")
        return 1

    # B — Piyasa başlığı
    if 'pnl: marketVM.dayChangePctBilinen.map { formattedPnl($0, dil: AppLocale.paraDili) } ?? "—",' not in market:
        yasa["B"].append("Piyasa başlığı yüzdeyi `dayChangePctBilinen` kapısından okumuyor (bilinmeyen «%0,00» basar)")
    ham = 0
    tum: list[tuple[str, str]] = []
    for p in sorted(UYG.rglob("*.swift")):
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        rel = p.relative_to(UYG).as_posix()
        tum.append((rel, s))
        n = len(re.findall(r"formattedPnl\(\s*marketVM\.dayChangePct\b", s))
        if n:
            ham += n
            yasa["B"].append(f"{rel}: `formattedPnl(marketVM.dayChangePct` {n} yerde (kapısız başlık yüzdesi)")
    if 'pnl == "—" ? Color.rdlSoluk :' not in govde(eylem, "private var pnlRengi"):
        yasa["B"].append("`CoinAction.pnlRengi` «—»yu soluk çizmiyor (yeşil basar)")
    if eylem.count(".foregroundStyle(pnlRengi)") != 1 or ".foregroundStyle(pnlRengi.opacity(0.15))" not in eylem:
        yasa["B"].append("`CoinAction` yüzde metni ve zemini `pnlRengi`nden boyanmıyor")
    if re.search(r"foregroundStyle\(\s*pnl\.hasPrefix", eylem):
        yasa["B"].append("`CoinAction` yüzdeyi `pnl.hasPrefix` ile doğrudan yeşil / kırmızı boyuyor")

    # P — Pro kapısı
    if not re.search(r"^\s*let degisimBilinen: Bool\s*$", kart, re.M):
        yasa["P"].append("`ProCoinCard.degisimBilinen` varsayılansız `let` değil (çağıran unutursa bilinmeyen 0 basar)")
    cagri = 0
    for rel, s in tum:
        for m in re.finditer(r"\bProCoinCard\(", s):
            cagri += 1
            # çağrının argüman listesi: ilk `action:`a dek (iki çağıran da kapıyı `action`dan önce verir)
            arg = s[m.start():m.start() + 600].split("action:")[0]
            if "degisimBilinen: marketVM.dayChangeBilinen" not in arg:
                yasa["P"].append(f"{rel}: `ProCoinCard(` `degisimBilinen: marketVM.dayChangeBilinen` vermiyor")
    if cagri == 0:
        yasa["V1"].append("`ProCoinCard(` çağrısı bulunamadı")
    if not re.search(r"var dayChangePctBilinen: Double\? \{ dayChangeBilinen \? dayChangePct : nil \}", mvm):
        yasa["P"].append("`dayChangePctBilinen` = `dayChangeBilinen ? dayChangePct : nil` değil")
    # X353 (denetim tur 8 § 8 «en zayıf: P»): kartın kapıyı OKUDUĞU satırlar — metin de renk de tek kapıdan.
    if "private var yuzdeBilinen: Bool { degisimBilinen && price > 0 }" not in kart:
        yasa["P"].append("`ProCoinCard.yuzdeBilinen` = `degisimBilinen && price > 0` değil (kartın tek kapısı)")
    if 'guard yuzdeBilinen else { return "—" }' not in govde(kart, "private var changeText: String"):
        yasa["P"].append("`ProCoinCard.changeText` kapıyı okumuyor (bilinmeyen yüzde sayı basılır)")
    kr = govde(kart, "private var changeColor: Color")
    if "guard yuzdeBilinen else { return .rdlSoluk }" not in kr:
        yasa["P"].append("`ProCoinCard.changeColor` kapıyı okumuyor («—» yön renginde kalır)")
    if "return skYonRengi(SKSayi.yuzdeYonu(dayChangePct), kar: Color.brandCyan, zarar: Color.brandRed.opacity(0.85))" not in kr \
            or "dayChangePct < 0" in kr or "dayChangePct > 0" in kr:
        yasa["P"].append("`ProCoinCard.changeColor` rengi basılan yüzdenin yönünden değil (X381: sıfır görünen «%0,00» nötr, `skYonRengi`)")
    if kart.count(".foregroundStyle(changeColor)") != 1 or kart.count("Text(changeText)") != 1:
        yasa["P"].append("`ProCoinCard` yüzde metni `changeText` + `changeColor`dan çizilmiyor")

    # Y — bilinen kuralı + yazarlar
    vaka = yurut(degisim, yasa)
    b = govde(mvm, "private func degisimiCanliyaBagla()")
    if "let bilinen = SK24SaatDegisim.bilinen(referans: gun24Referans, canli: lastPrice, gelenYuzdeVar: tickerYuzdeGeldi || depodanYuzde != nil)" not in b \
            or "if bilinen != dayChangeBilinen { dayChangeBilinen = bilinen }" not in b:
        yasa["Y"].append("`degisimiCanliyaBagla` `dayChangeBilinen`ı `SK24SaatDegisim.bilinen(…)`den yazmıyor")
    yaz = sorted(re.sub(r"\s+", "", y) for y in re.findall(r"(?<!var )(?<![.\w])(?:self\.)?dayChangeBilinen\s*=(?!=)\s*([^\n;}]+)", mvm))
    if yaz != ["bilinen"]:
        yasa["Y"].append(f"`dayChangeBilinen` yazarları {yaz} — yalnız ['bilinen'] (bağlayıcı; sembol değişimi de onu çağırır)")
    t = govde(mvm, "private func loadTickerStats(")
    if not re.search(r"self\.tickerYuzdeGeldi = ticker\.priceChangePercentage24h != nil\s*\n", t):
        yasa["Y"].append("`loadTickerStats` `tickerYuzdeGeldi = ticker.priceChangePercentage24h != nil` yazmıyor")
    # Z — X353 sembol değişimi
    if not re.search(r"if self\.symbol != cleanSymbol \{ self\.semboleGec\(cleanSymbol\) \}\n\s*self\.symbol = cleanSymbol\n", govde(mvm, "func start(")):
        yasa["Z"].append("start(): sembol değişince `semboleGec(cleanSymbol)` sembol yazılmadan önce çağrılmıyor")
    sg = govde(mvm, "private func semboleGec(")
    for s, ne in (("tickerYuzdeGeldi = false", "ticker yüzde bayrağı kalır"), ("tickerTutarGeldi = false", "ticker tutar bayrağı kalır"),
                  ("depodanYuzde = g.depodanYuzde", "depodan alınan yüzde kalır"), ("cgReferans = nil", "eski coinin CoinGecko referansı kalır"),
                  ("if dayChange != 0 { dayChange = 0 }", "eski coinin tutarı kalır"),
                  ("if dayChangePct != (g.depodanYuzde ?? 0) { dayChangePct = g.depodanYuzde ?? 0 }", "eski coinin yüzdesi kalır"),
                  ("if day24High != 0 { day24High = 0 }", "eski coinin 24 sa yükseği kalır"), ("if day24Low != 0 { day24Low = 0 }", "eski coinin 24 sa düşüğü kalır"),
                  ("if day24Vol != 0 { day24Vol = 0 }", "eski coinin 24 sa hacmi kalır"),
                  # Yeni hâl SAF işlevden (davranışı `x350_acilis_yasi_guard` swiftc altında koşar); girdisi yalnız yeni coinin depo kaydı.
                  ("let g = SK24SaatDegisim.sembolGecisi(depoFiyati: depo.tickers[yeni]?.price, depoAcilisi: depo.gun24Acilis[yeni],",
                   "yeni hâl saf `sembolGecisi`nden (yalnız yeni coinin depo kaydıyla) hesaplanmıyor"),
                  ("depoYuzdesi: depo.tickers[yeni]?.changePercent)", "depodaki yüzde saf işleve verilmiyor"),
                  ("if lastPrice != g.fiyat { lastPrice = g.fiyat }", "ESKİ COİNİN FİYATI KALIR (yüzde eski fiyat ÷ yeni referanstan türer)"),
                  ("gun24Referans = g.referans", "eski coinin referansı kalır")):
        if s not in sg:
            yasa["Z"].append(f"semboleGec: `{s}` yok — {ne}")
    if not (0 <= sg.find("if lastPrice != g.fiyat { lastPrice = g.fiyat }") < sg.rfind("degisimiCanliyaBagla()")) \
            or not (0 <= sg.find("gun24Referans = g.referans") < sg.rfind("degisimiCanliyaBagla()")):
        yasa["Z"].append("semboleGec: fiyat + referans çekildikten SONRA `degisimiCanliyaBagla()` çağrılmıyor (kapı eski hâlde kalır)")
    fy = sorted(re.sub(r"\s+", "", y) for y in re.findall(r"(?<![.\w])(?:self\.)?lastPrice\s*=(?!=)\s*([^\n;}]+)", mvm))
    if fy != ["g.fiyat", "lastCandle.close", "price", "price"]:
        yasa["Z"].append(f"`lastPrice` yazarları {fy} — yalnız iki tik yazarı + grafiğin ilk boyaması + `semboleGec`")
    if "SK24SaatDegisim.bilinen(referans: gun24Referans, canli: lastPrice, gelenYuzdeVar: tickerTutarGeldi) ? dayChange : nil" \
            not in govde(mvm, "var dayChangeTutarBilinen: Double?"):
        yasa["Z"].append("`dayChangeTutarBilinen` tutarı kapıdan (`tickerTutarGeldi`) vermiyor")
    if not re.search(r"self\.tickerTutarGeldi = ticker\.priceChange24h != nil\s*\n", t):
        yasa["Z"].append("`loadTickerStats` `tickerTutarGeldi = ticker.priceChange24h != nil` yazmıyor")
    if not re.search(r"^\s*let change: Double\?\s*$", deger, re.M) or not re.search(r"^\s*let changePct: Double\?\s*$", deger, re.M):
        yasa["Z"].append("`CoinValue.change` / `changePct` `Double?` değil (0 = bilinmiyor karışır)")
    if "Text(tutarMetni)" not in deger \
            or 'private var tutarGovdesi: String? { change.map { change in SKSayi.fark(change, referans: price, dil: AppLocale.paraDili) } }' not in deger \
            or 'private var tutarMetni: String { tutarGovdesi.map { (tutarYonu > 0 ? "+" : "") + $0 } ?? "—" }' not in deger \
            or 'private var yuzdeMetni: String { changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }' not in deger \
            or "Text(yuzdeMetni)" not in deger:   # X368: bilinmeyen yüzde «—» (eskiden «—%»)
        yasa["Z"].append("`CoinValue` bilinmeyen tutarı / yüzdeyi «—» basmıyor ya da bilinen 0'ı sayı basmıyor")
    cv = 0
    for rel, s in tum:
        if re.search(r"\bchangePct:\s*(?:\w+\s*\?\s*[\w.]+\s*:\s*)?marketVM\.dayChangePct\b", s) or re.search(r"\bchange:\s*(?:\w+\s*\?\s*[\w.]+\s*:\s*)?marketVM\.dayChange\b", s):
            yasa["Z"].append(f"{rel}: `CoinValue`ye kapısız `marketVM.dayChange` / `dayChangePct` veriliyor")
        for m in re.finditer(r"\bCoinValue\(\s*\n?\s*price:\s*(?:\w+\s*\?\s*\w+\s*:\s*)?marketVM\.lastPrice", s):
            cv += 1
            arg = s[m.start():m.start() + 700]
            if "marketVM.dayChangeTutarBilinen" not in arg or "marketVM.dayChangePctBilinen" not in arg:
                yasa["Z"].append(f"{rel}: `CoinValue(` tutarı / yüzdeyi kapıdan (`dayChangeTutarBilinen` · `dayChangePctBilinen`) vermiyor")
    if cv != 2:
        yasa["V1"].append(f"`CoinValue(price: … marketVM.lastPrice` çağrısı {cv} (2 beklenir: Pro + CoinDetail)")

    # S — aynı rol: bilinmeyen 0'a düşmez
    # Tek izinli: `MarketViewModel.loadTickerStats` `dayChangePct`i (Double, bilinmiyorsa 0) yazar — okuyucular onu YALNIZ
    # `dayChangeBilinen` kapısından okur (B · P · Y); `tickerYuzdeGeldi` aynı kaydın `!= nil`ıdır.
    izinli = "self.dayChangePct = ticker.priceChangePercentage24h ?? 0"
    sifir = 0
    for rel, s in tum:
        if rel == "ViewModel/MarketViewModel.swift":
            if s.count(izinli) != 1:
                yasa["S"].append(f"MarketViewModel: `{izinli}` {s.count(izinli)} yerde (tek kapılı yazar olmalı)")
            s = s.replace(izinli, "")
        n = len(re.findall(r"priceChangePercentage(?:24h|1h)\s*\?\?\s*0(?:\.0)?\b", s))
        if n:
            sifir += n
            yasa["S"].append(f"{rel}: `priceChangePercentage… ?? 0` {n} yerde (bilinmeyen yüzde 0 yazılır)")
    if 'priceChangePercent: ticker.priceChangePercentage24h.map { String($0) } ?? "",' not in govde(mvm, "func fetchAllTickers()"):
        yasa["S"].append("Pro coin listesi bilinmeyen yüzdeyi \"\" değil başka bir şeyle yazıyor")
    if "yuzde24.isFinite ? skYonRengi(SKSayi.yuzdeYonu(yuzde24, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) : Color.rdlSoluk" not in satir \
            or ".foregroundStyle(yuzdeRengi)" not in satir:   # X381: renk basılan yönden (sistem rengi Y1)
        yasa["S"].append("`CryptoTickerRow` bilinmeyen (.nan → «—») yüzdeyi soluk çizmiyor")
    for alan in ("change5m", "change1h", "change6h", "change24h"):
        if not re.search(rf"@Published var {alan}: Double\?\s*$", statvm, re.M):
            yasa["S"].append(f"`CoinStatsViewModel.{alan}` `Double?` değil (bilinmeyen 0)")
        if re.search(rf"self\.{alan}\s*=\s*0\b", statvm):
            yasa["S"].append(f"`CoinStatsViewModel.{alan}`a 0 yazılıyor (kaynağı yok → nil)")
        if not re.search(rf"let {alan}: Double\?\s*$", statkart, re.M):
            yasa["S"].append(f"`CoinStatsCard.{alan}` `Double?` değil")
    ci = govde(statkart, "private func changeItem(label: String, value: Double?")   # X358: + `bekleyenSes` (Onay 291)
    # X381: nil → yön 0 → `skYonRengi`nin nötrü (`rdlSoluk`); basılan «%0,00» da nötr.
    if not ci or '?? "—"' not in ci or "skYonRengi(value.map { SKSayi.yuzdeYonu($0) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)" not in ci:
        yasa["S"].append("`CoinStatsCard.changeItem` nil'i «—» soluk basmıyor")
    if "change24h: isItemContext ? nil : (marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h)" not in detay:   # X358 tur 13 § 7
        yasa["S"].append("CoinDetail 24 sa yüzdesi `dayChangePctBilinen` kapısından değil")
    # X381: «—» (nil) → yön 0 → `skYonRengi`nin nötrü (`rdlSoluk`); tutar ve yüzde her biri kendi basılan metninden.
    if "private var tutarYonu: Int { tutarGovdesi.map(skGovdeYonu) ?? 0 }" not in deger \
            or "private var yuzdeRengi: Color { skYonRengi(SKSayi.yuzdeYonu(changePct ?? .nan), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) }" not in deger \
            or "private var tutarRengi: Color { skYonRengi(tutarYonu, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) }" not in deger \
            or ".foregroundStyle(yuzdeRengi)" not in deger or ".foregroundStyle(tutarRengi)" not in deger \
            or ".foregroundStyle(yuzdeRengi.opacity(0.1))" not in deger:
        yasa["S"].append("`CoinValue` «—»yu yön renginde çiziyor (soluk değil)")

    # K — X351 istatistik kartı: kaynaksız dört alan
    for alan, tip in (("vol5m", "Double"), ("netVol", "Double"), ("buyRatio", "Double"), ("travers24h", "Int")):
        if not re.search(rf"@Published var {alan}: {tip}\?\s*$", statvm, re.M):
            yasa["K"].append(f"`CoinStatsViewModel.{alan}` varsayılansız `{tip}?` değil (kaynaksız sayı basılır)")
        if re.search(rf"\b{alan}\s*=\s*-?\d", statvm):
            yasa["K"].append(f"`CoinStatsViewModel.{alan}`a literal yazılıyor (kaynağı yok → nil)")
        if not re.search(rf"^\s*let {alan}: {tip}\?", statkart, re.M):
            yasa["K"].append(f"`CoinStatsCard.{alan}` `{tip}?` değil")
    for s, ne in (('Text(vol5m.map(formatShort) ?? "—")', "5 dk hacim"), ('Text(netVol.map(formatShort) ?? "—")', "net hacim"),
                  ('Text(travers24h.map(formatCount) ?? "—")', "işlem adedi"),
                  (".foregroundStyle(travers24h == nil ? Color.rdlSoluk : Color.rdlMetin)", "işlem adedi rengi"),
                  ("private var sellRatio: Double? { buyRatio.map { 1.0 - $0 } }", "satış oranı")):
        if s not in statkart:
            yasa["K"].append(f"`CoinStatsCard` {ne}: bilinmeyeni «—» soluk basmıyor (`{s}` yok)")
    if "skYonRengi(value.map { skGovdeYonu(formatShort($0)) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)" not in govde(statkart, "private func changeColor(_ value: Double?)"):   # X381
        yasa["K"].append("`CoinStatsCard.changeColor` nil'i soluk çizmiyor (hacim «—» yeşil kalır)")
    rb = govde(statkart, "private func ratioBar(ratio: Double?, isBuy: Bool)")
    if "ratio == nil ? Color.rdlSoluk : (isBuy ? Color.rdlKazancCH : Color.rdlZararCH)" not in rb \
            or '+ "% " } ?? "— ") + (isBuy ? "Buy" : "Sell")' not in rb or "CGFloat(ratio ?? 0)" not in rb:
        yasa["K"].append("`CoinStatsCard.ratioBar` bilinmeyen oranı «—» · boş çubuk · soluk çizmiyor")

    # M — X352 aynı kalıp: bilinmeyeni 0 yazan yüzde / sayı
    if 'Text(verbatim: detay.map { SKPiyasaBicim.oranYuzde($0.change5m, dil: AppLocale.paraDili) } ?? "—")' not in manip \
            or ".foregroundStyle(detay.map { skPiyasaOranRengi($0.change5m) } ?? Color.rdlSoluk)" not in manip:
        yasa["M"].append("Manipülasyon kartı 5 dk değişimini ayrıntı gelene dek «—» soluk basmıyor (`?? 0` «0%»)")
    for s, ne in (('Text(verbatim: p.pnlUsd.map { SKStrikeBicim.isaretliDolar($0, dil: AppLocale.paraDili) } ?? "—")', "kapanış kârı"),
                  (".foregroundStyle(p.pnlUsd.map { skPiyasaRengi($0) } ?? Color.rdlSoluk)", "kapanış kârı rengi"),
                  ('Text(verbatim: pnl.map { SKStrikeBicim.isaretliDolar($0, dil: AppLocale.paraDili) } ?? "—")', "açık kâr"),
                  (".foregroundStyle(pnl.map { skPiyasaRengi($0) } ?? Color.rdlSoluk)", "açık kâr rengi")):
        if s not in bilet:
            yasa["M"].append(f"Manipülasyon bileti {ne}: bilinmeyeni «—» soluk basmıyor")
    if re.search(r"(?:pnlUsd|unrealizedUsd)\s*\?\?\s*0", bilet):
        yasa["M"].append("Manipülasyon bileti bilinmeyen kârı `?? 0` ile sıfır basıyor")
    if 'guard let pct = band.stopLossRoomPct else { return "—" }' not in govde(tpsl, "private func roomText(_ band: TpSlBand) -> String"):
        yasa["M"].append("TP/SL oda yüzdesi bilinmezken «—» basmıyor (`?? 0`)")
    if 'ticker.quoteVolume.isEmpty ? "—" : formatToShortNumber(ticker.quoteVolume, dil: AppLocale.paraDili)' not in satir:
        yasa["M"].append("`CryptoTickerRow` bilinmeyen hacmi «—» basmıyor")
    fa = govde(mvm, "func fetchAllTickers()")
    if 'quoteVolume: ticker.totalVolume.map { String($0) } ?? ""' not in fa or "totalVolume ?? 0" in fa:
        yasa["M"].append("Pro coin listesi bilinmeyen hacmi \"\" değil 0 yazıyor")
    lb = govde(canli_fiyat, "var body: some View")
    if "if let price = data?.price, price > 0 {" not in lb or 'Text(verbatim: "—")' not in lb or "price ?? 0" in lb \
            or ".foregroundStyle(Color.rdlSoluk)" not in lb:
        yasa["M"].append("`LivePriceText` depoda fiyat yokken «—» soluk basmıyor (`?? 0` «$0,00»)")
    # İkinci süpürme — fiyat yokken «$0.00» / toplam gelmeden «$0,00»
    if emir.count('Text(marketVM.lastPrice > 0 ? "$\\(formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili))" : "—")') != 2:
        yasa["M"].append("emir sayfası (`LongShortSheet`) iki fiyat satırını fiyat yokken «—» basmıyor («$0.00»)")
    if 'marketVM.lastPrice > 0 ? formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili) : "—",' not in limit:
        yasa["M"].append("limit yer tutucusu (`LeverageLimitMarket`) fiyat yokken «—» basmıyor («0.00»)")
    kapisiz = 0
    for rel, s in tum:
        for satir_ in s.split("\n"):
            if "formattedPrice(marketVM.lastPrice" not in satir_ or "marketVM.lastPrice > 0 ?" in satir_:
                continue
            # tek izinli: çizilmeyen argüman (`MarketBottomControls.currentPrice` gövdede okunmuyor; başlık fiyatı `LivePriceText`)
            if rel == "View/Main/Market/Market.swift" and satir_.strip() == "currentPrice: formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili),":
                continue
            kapisiz += 1
            yasa["M"].append(f"{rel}: kapısız `formattedPrice(marketVM.lastPrice` (fiyat yokken «0.00» basar)")
    if not re.search(r"@Published private\(set\) var unrealizedPnlBilinen = false\s*$", gercek_zaman, re.M) \
            or "let bilinen = sonEquity != nil\n        if unrealizedPnlBilinen != bilinen { unrealizedPnlBilinen = bilinen }" not in govde(gercek_zaman, "private func basligiYaz()"):
        yasa["M"].append("`RealTimeViewModel.unrealizedPnlBilinen` Server toplamının varlığından (yalnız değişince) yazılmıyor")
    if len(re.findall(r"(?<![.\w])(?:self\.)?unrealizedPnlBilinen\s*=(?!=)", gercek_zaman)) != 2:
        yasa["M"].append("`unrealizedPnlBilinen` yazarı tek değil (yalnız `basligiYaz`)")
    # X403 (Onay 294 3.a): realize sayfasının gövdesi `SKKapatOnaySayfasi`nda; `bilinen` oraya Pro'dan geçer.
    try:
        sayfa = (UYG / "View" / "Main" / "Terminal" / "SKKapatOnaySayfasi.swift").read_text(encoding="utf-8")
    except OSError:
        sayfa = ""
        yasa["V1"].append("SKKapatOnaySayfasi.swift okunamadı")
    if pro_ekran.count("let bilinen = realTimeVM.unrealizedPnlBilinen") != 1 or pro_ekran.count('let pnlString = !bilinen ? "—"') != 1 \
            or pro_ekran.count("let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk :") != 1 \
            or "pnlBilinen: realTimeVM.unrealizedPnlBilinen," not in pro_ekran \
            or sayfa.count("let bilinen = pnlBilinen") != 1 or sayfa.count('let pnlString = !bilinen ? "—"') != 1 \
            or sayfa.count("let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk :") != 1:   # X358 tur 13 § 5: gösterilen yön
        yasa["M"].append("Pro uPnL çubuğu / realize sayfası Server toplamı gelmeden «—» soluk basmıyor («$0,00»)")
    yuzde_sifir = 0
    for rel, s in tum:
        for m in re.finditer(r"\b(?:\w*[yY]uzde\w*|formattedPnl)\((?:[^()\n]|\([^()\n]*\))*\?\?\s*0(?:\.0)?\b", s):
            # tek izinli: gerçekleşmiş kârın yüzdesi `canli ?` kapısının içinde (Uyanış sahnesi; tutar değil oran girdisi)
            if rel == "SK/Uyanis/SKUyanisStrikeSahnesi.swift" and m.group(0) == "pnlYuzdesi(ham, tutar: c?.pnlNet ?? 0":
                continue
            yuzde_sifir += 1
            yasa["M"].append(f"{rel}: yüzde biçimleyicisine `?? 0` giriyor: `{m.group(0)[:70]}`")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x346_baslik_yuzde:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x346_baslik_yuzde: B Piyasa başlığı kapılı, kapısız `formattedPnl(dayChangePct` {ham}, «—» soluk · "
          f"P ProCoinCard {cagri} çağrı kapıyı verir, kart metni + rengi tek kapıdan · Y bilinen swiftc {vaka} vaka, yazar bağlayıcı · "
          f"S `?? 0` {sifir}, Pro liste · istatistik kartı · CoinDetail · CoinValue bilinmeyeni «—» soluk · "
          f"Z X353 sembol değişimi fiyatı + referansı bırakır, `lastPrice` 4 yazar, CoinValue {cv} çağrı kapılı · "
          f"K X351 dört kaynaksız alan «—» · "
          f"M X352 Manipülasyon · bilet · TP/SL · Pro hacim · LivePriceText, yüzdeye `?? 0` {yuzde_sifir} · emir sayfası + limit + uPnL «—», kapısız fiyat {kapisiz}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
