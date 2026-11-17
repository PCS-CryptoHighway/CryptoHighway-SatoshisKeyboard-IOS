#!/usr/bin/env python3
"""X368 · X369 · X370 · X371 — TF 2017 son doğrulamanın (5cedb065, RAPOR-AKIS-1) dört görünüm kusuru (2026-11-17)
· mutasyon: x368_pro_emir_mutasyon.py

  Y  X368 BİLİNMEYEN YÜZDE «—» — Pro coin kartı (`CoinValue`) soğuk açılışın ilk saniyelerinde rozete «—%» basıyordu
     (TR'de `%` önde: «%0,58»; aynı ekranda coin kartı «—»). Kural (X346 · X350–X353, Server `yuzdeMetni`): bilinmeyen
     yüzde yalnız «—», soluk, işaretsiz. Uygulama kodunda «—%» / «%—» literali yok; `CoinValue` metni ve sesi tek
     `yuzdeMetni`den; aynı sınıfın biçimleyicisi `SKSayi.yuzdeYeri` «—» gövdeye `%` eklemez (Train karneleri, TP/SL
     odası, defter, Proving — `yuzdeIsaretsiz` / `yuzdeYeri` çağıranları). swiftc: gerçek `SKSayi.swift`.
  L  X369 EMİR SAYFASI SIĞMA — Limit Fiyat kutusu altı haneli TR fiyatı iki satıra bölüyordu; tur 16: tek başına küçülmesi
     de kusur. Onay 292 Kalem 5 HÜKÜM C: iki kutu TEK oranla, var olan şerit merdiveniyle
     (`SKMetinSozlesmesi.seritBasamaklari` 1 · 0,92 · 0,84 · 0,76; taban punto 32) küçülür; 0,76'da yan yana sığmazsa alt
     alta aynı merdivenle; son çare punto 32 + `asgariOlcek`; Market kipi aynı kural. Kutularda ve basamak kapsayıcısında
     `.fixedSize` yok (K2 · K2′); haplar tek satır, eşik `asgariOlcek` kararda sayılır (`SKHapIdeali`). Punto basamağı
     32 → 28 → 24 RET. Ölçüm `TF-2017-kanit/x368-pro-emir/x369-emir-kutu-olcum.txt`.
  G  X370 PNL ANALİZİ BAKİYE — bakiyenin GOLD karşılığı (Server `balanceValue / goldPrice`) GOLD/P1X çiftinin fiyatı
     yokken bilinmiyor: Onay 292 Kalem 3 HÜKÜM A «— GOLD» (işaret düşer, birim kalır); birimsiz «—» RET.
  C  X371 EŞYA ÇİFTİ 24 SA DEĞİŞİMİ — Server 24 saatte işlem yoksa hacmi ve değişimi 0 yazar (`update24hStats`): hacmin
     0'ı bilinen sıfır («Hacim: 0» kalır), değişimin 0'ı ölçüm değil → «—» soluk. Bilinen sıfır yön rengi almaz
     (X358 tur 13 § 5). `SKCiftDegisim` swiftc vakaları; Item Terminal çift listesi + Terminal kartı çipi ondan okur,
     uygulamada `priceChange24h.contains("-")` renk kuralı yok; fiyatı olmamış çift «—» soluk (boş değil).
  S  SESLİ SÖZ (Onay 292 Kalem 2, bu dalın yüzeyleri): eşya çifti listesi + Terminal kartı çipi kalıcı «—» → «24 saatlik
     değişim BİLİNMİYOR» (`a11y.noun.change24h` + `ZeroLaw.unknown`; tabloda yalnız ad) · PNL gold «GOLD BİLİNMİYOR».
  A  AYNI TÜR (tur 16): `SKAjanDurumu` likidasyon uzaklığı `%@%%` / `%%%@` dizesine girer; fiyat 0 iken «—%» olurdu →
     tek kurucu (`likFiyati:` uygulamada 1 yer) yalnız `price > 0` fiyatı kullanır. CoinDetail eşya bağlamı (X375):
     snapshot `priceChange24h` yüzde yuvasına `SKCiftDegisim` kapısından, dolar yuvası `nil`.
  V  ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X368_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X368_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
DEGER = UYG / "NewComponents/Crypto/CoinValue.swift"
SAYI = UYG / "SK/Cekirdek/SKSayi.swift"
EMIR = UYG / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
DUZEN = UYG / "NewComponents/Terminal/LongShortSheet/SKEmirKutuDuzeni.swift"
IKI = UYG / "SK/Bilgi/SKIkiKatman.swift"
AJAN = UYG / "SK/Terminal/SKAjanDurumu.swift"
DETAY = UYG / "View/Main/Pro/CoinDetailView.swift"
PNL = UYG / "View/Main/Activity/PnlAnalysisView.swift"
CIFT = UYG / "Model/SKCiftDegisim.swift"
CIFT_SES = UYG / "Model/SKCiftDegisim+Ses.swift"
KART_PNL = UYG / "NewComponents/Activity/PnLInfoCard.swift"
LZ_TR = UYG / "Localization/tr.lproj/Localizable.strings"
LZ_EN = UYG / "Localization/en.lproj/Localizable.strings"
SATIR = UYG / "NewComponents/Sheets/SelectPairSheet.swift"
KART = UYG / "NewComponents/Terminal/TerminalMerchantsCard.swift"
CEKIRDEK = [SAYI, UYG / "Extensions&Enums/P1XSymbol.swift", UYG / "Extensions&Enums/TrueScale.swift",
            UYG / "SK/Cekirdek/SKSanalDolar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift", CIFT]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = r'''
import Foundation
func vaka(_ n: Int, _ ad: String, _ s: String, _ b: String) { print(s == b ? "OK \(n) \(ad)" : "FAIL \(n) \(ad): «\(s)» ≠ «\(b)»") }
func yon(_ d: Double?) -> String { "\(SKCiftDegisim.yon(d))" }
func ds(_ d: Double?) -> String { d.map { "\($0)" } ?? "nil" }
@main enum P { static func main() {
  // Y — X368
  vaka(1, "yuzdeIsaretsiz NaN EN «—»", SKSayi.yuzdeIsaretsiz(.nan, dil: .en), "—")
  vaka(2, "yuzdeIsaretsiz ∞ TR «—»", SKSayi.yuzdeIsaretsiz(.infinity, dil: .tr, hane: 0...1), "—")
  vaka(3, "yuzdeYeri «—» EN", SKSayi.yuzdeYeri("—", dil: .en), "—")
  vaka(4, "yuzdeYeri «—» TR", SKSayi.yuzdeYeri("—", dil: .tr), "—")
  vaka(5, "yuzdeYeri bilinen TR önde", SKSayi.yuzdeYeri("41", dil: .tr), "%41")
  vaka(6, "yuzdeYeri eksi TR", SKSayi.yuzdeYeri("-1,20", dil: .tr), "-%1,20")
  vaka(7, "yuzde NaN «—»", SKSayi.yuzde(.nan, dil: .tr), "—")
  vaka(8, "yuzde bilinen EN", SKSayi.yuzde(-0.58, dil: .en), "-0.58%")
  // C — X371
  vaka(9, "hacim 0, değişim 0 → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "0", degisim: "0")), "nil")
  vaka(10, "hacim 0, değişim 2.5 → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "0", degisim: "2.5")), "nil")
  vaka(11, "hacim sayı değil → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "abc", degisim: "1")), "nil")
  vaka(12, "değişim boş → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "100", degisim: "")), "nil")
  vaka(13, "değişim NaN → bilinmiyor", ds(SKCiftDegisim.bilinen(hacim: "100", degisim: "nan")), "nil")
  vaka(14, "hacim > 0, değişim 0 → bilinen sıfır", ds(SKCiftDegisim.bilinen(hacim: "100", degisim: "0")), "0.0")
  vaka(15, "bilinen sıfır yön 0 (nötr)", yon(SKCiftDegisim.bilinen(hacim: "100", degisim: "0")), "0")
  vaka(16, "-0.004 yuvarlanınca 0 → nötr", yon(SKCiftDegisim.bilinen(hacim: "100", degisim: "-0.004")), "0")
  vaka(17, "-1.2 → kırmızı", yon(SKCiftDegisim.bilinen(hacim: "100", degisim: "-1.2")), "-1")
  vaka(18, "2.5 → yeşil", yon(SKCiftDegisim.bilinen(hacim: "0.5", degisim: "2.5")), "1")
  vaka(19, "bilinmeyen yön 0 (soluk)", yon(nil), "0")
  vaka(20, "bilinmeyen metin «—»", SKSayi.yuzde(SKCiftDegisim.bilinen(hacim: "0", degisim: "0") ?? .nan, dil: .tr, hane: 2), "—")
  // C — X377 · Onay 292 Kalem 4: çift fiyatı kotasyon kapısından
  vaka(21, "P1X çift TR ÷100", SKCiftFiyati.metin("1500", quoteAsset: "P1X", quoteItemName: nil, dil: .tr), "$15,00")
  vaka(22, "P1X çift EN ÷100", SKCiftFiyati.metin("1500", quoteAsset: "P1X", quoteItemName: nil, dil: .en), "$15.00")
  vaka(23, "GOLD kotalı TR", SKCiftFiyati.metin("1240.5", quoteAsset: "ITEM", quoteItemName: "GOLD", dil: .tr), "1.240,5 GOLD")
  vaka(24, "GOLD kotalı EN", SKCiftFiyati.metin("1240.5", quoteAsset: "ITEM", quoteItemName: "GOLD", dil: .en), "1,240.5 GOLD")
  vaka(25, "fiyat yok «—»", SKCiftFiyati.metin(nil, quoteAsset: "P1X", quoteItemName: nil, dil: .tr), "—")
  vaka(26, "biçimsiz «—»", SKCiftFiyati.metin("abc", quoteAsset: "ITEM", quoteItemName: "GOLD", dil: .en), "—")
}}
'''
VAKA = 26


def kodsuz(s: str) -> str:
    out = []
    for l in s.split("\n"):
        if l.strip().startswith("//"):
            continue
        i = l.find("//")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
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
        yasa["V"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(yasa: dict[str, list[str]]) -> int:
    with tempfile.TemporaryDirectory(prefix="x368-") as t:
        src = Path(t) / "probe.swift"
        src.write_text(PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, CEKIRDEK), str(src), "-o", str(Path(t) / "p")],
                               env=env, capture_output=True, text=True, timeout=600)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["Y"].append(f"swiftc derlenmedi: {hata[0][:200] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    for x in satir:
        if not x.startswith("OK "):
            n = int(x.split()[1]) if len(x.split()) > 1 and x.split()[1].isdigit() else 0
            yasa["Y" if n <= 8 else "C"].append(x)
    if len(ok) != VAKA and not [x for x in satir if not x.startswith("OK ")]:
        yasa["V"].append(f"vakalar eksik ({len(ok)}/{VAKA})")
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("Y", "L", "G", "C", "S", "A", "V")}
    deger = kodsuz(oku(DEGER, yasa))
    sayi = kodsuz(oku(SAYI, yasa))
    emir = kodsuz(oku(EMIR, yasa))
    pnl = kodsuz(oku(PNL, yasa))
    oku(CIFT, yasa)
    satir_s = kodsuz(oku(SATIR, yasa))
    kart = kodsuz(oku(KART, yasa))
    duzen = kodsuz(oku(DUZEN, yasa))
    iki = kodsuz(oku(IKI, yasa))
    ajan = kodsuz(oku(AJAN, yasa))
    detay = kodsuz(oku(DETAY, yasa))
    cift_ses = kodsuz(oku(CIFT_SES, yasa))
    kart_pnl = kodsuz(oku(KART_PNL, yasa))
    lz_tr = oku(LZ_TR, yasa)
    lz_en = oku(LZ_EN, yasa)
    tum: list[tuple[str, str]] = []
    for p in sorted(UYG.rglob("*.swift")):
        try:
            tum.append((str(p.relative_to(UYG)), kodsuz(p.read_text(encoding="utf-8"))))
        except OSError as e:
            yasa["V"].append(f"okunamadı: {p} ({e})")
    if len(tum) < 500:
        yasa["V"].append(f"yalnız {len(tum)} Swift dosyası okundu")
    if yasa["V"]:
        print("🔴 x368_pro_emir:")
        for s in yasa["V"]:
            print(f"   V  {s}")
        return 1

    # Y — X368
    literal = 0
    for rel, s in tum:
        for m in re.finditer(r'"(?:—%|%—)"', s):
            literal += 1
            yasa["Y"].append(f"{rel}: bilinmeyen yüzde yer tutucusuna `%` ekli literal `{m.group(0)}`")
        for m in re.finditer(r'"—"\s*\+\s*"%"|"%"\s*\+\s*"—"', s):
            literal += 1
            yasa["Y"].append(f"{rel}: «—»ya `%` ekleniyor `{m.group(0)}`")
    if 'private var yuzdeMetni: String { changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }' not in deger:
        yasa["Y"].append("`CoinValue.yuzdeMetni` bilinmeyen yüzdeyi «—» basmıyor")
    if deger.count("Text(yuzdeMetni)") != 1 or deger.count("changePct.map {") != 1:
        yasa["Y"].append("`CoinValue` yüzde rozeti tek `yuzdeMetni`den çizilmiyor (ikinci biçim yolu)")
    yy = govde(sayi, "public static func yuzdeYeri(_ govde: String, dil: SKParaDili) -> String {")
    if not yy.lstrip("{").lstrip().startswith('if govde == "—" { return govde }'):
        yasa["Y"].append("`SKSayi.yuzdeYeri` «—» gövdeye `%` ekliyor (ilk satır «—» dalı değil)")

    # L — X369 · Onay 292 Kalem 5 (HÜKÜM C): ortak oran, var olan şerit merdiveni, taban 0,76
    tv = govde(emir, "@ViewBuilder private var tutarVeLimitKutulari: some View {")
    yy = govde(emir, "private func yanYana(_ oran: CGFloat) -> some View {")
    aa = govde(emir, "private func altAlta(_ oran: CGFloat, olcekli: Bool = false) -> some View {")
    if not tv or not yy or not aa:
        yasa["L"].append("`tutarVeLimitKutulari` / `yanYana` / `altAlta` yok (iki kutu tek kalıpta dizilmiyor)")
    else:
        if "let b = SKMetinSozlesmesi.seritBasamaklari" not in tv:
            yasa["L"].append("basamaklar `SKMetinSozlesmesi.seritBasamaklari`tan değil")
        if "ForEach" in tv:
            yasa["L"].append("basamak adayları `ForEach` ile (aynı kimlikli iki `ForEach` `ViewThatFits`te uygulamayı düşürür; açık aday)")
        sira = ["ViewThatFits(in: .horizontal) {"] + [f"yanYana(b[{k}])" for k in range(4)] + [f"altAlta(b[{k}])" for k in range(4)] + ["altAlta(1, olcekli: true)"]
        konum = [tv.find(s) for s in sira]
        if min(konum) < 0 or konum != sorted(konum) or any(tv.count(s) != 1 for s in sira[1:]):
            yasa["L"].append("basamak sırası bozuk: yan yana b[0…3] › alt alta b[0…3] › son çare (32 + `asgariOlcek`)")
        pazar = [f"usdAmountCard(punto: Self.tabanPunto * b[{k}], olcekli: false)" for k in range(4)] + ["usdAmountCard(punto: Self.tabanPunto, olcekli: true)"]
        pk = [tv.find(s) for s in pazar]
        if min(pk) < 0 or pk != sorted(pk) or pk[0] < tv.find("} else {"):
            yasa["L"].append("Market kipi aynı merdivenle değil (tek kutu, b[0…3] › son çare)")
        if "SKEsitIkiliDuzen(aralik: normalizeWidth(8)) {" not in yy or yy.count("usdAmountCard(punto: Self.tabanPunto * oran, olcekli: false)") != 1 \
                or yy.count("limitPriceCard(punto: Self.tabanPunto * oran, olcekli: false)") != 1:
            yasa["L"].append("yan yana adayda iki kutu eşit yarımda aynı oranı ölçeksiz almıyor")
        if "VStack(spacing: normalizeHeight(8)) {" not in aa or aa.count("usdAmountCard(punto: Self.tabanPunto * oran, olcekli: olcekli)") != 1 \
                or aa.count("limitPriceCard(punto: Self.tabanPunto * oran, olcekli: olcekli)") != 1:
            yasa["L"].append("alt alta adayda iki kutu aynı oranı almıyor")
        if ".fixedSize" in tv + yy + aa:
            yasa["L"].append("basamak kapsayıcısında `.fixedSize` (K2′: hep ilk aday seçilir, kutular taşar)")
    # tur 16 delta 2 K2″: çağrı yerinde yatay sabitleme basamak kararını öldürür (hep ilk aday, kutular taşar)
    i_cagri = emir.find("            tutarVeLimitKutulari\n")
    # K2‴ (tur 16 delta 3): pencere `.padding(.top…)` satırında bitiyordu; ondan SONRA eklenen `.fixedSize()`
    # görünmüyordu. Pencere bir sonraki kardeş öğeye (`Spacer(minLength: 0)`) dek uzar; kardeş yoksa 🔴.
    i_kardes = emir.find("\n            Spacer(minLength: 0)", i_cagri) if i_cagri >= 0 else -1
    zincir = emir[i_cagri:i_kardes] if i_cagri >= 0 and i_kardes > i_cagri else ""
    if not zincir or zincir.count(".fixedSize(horizontal: false, vertical: true)") != 1 or len(re.findall(r"\.fixedSize\(", zincir)) != 1:
        yasa["L"].append("çağrı yerinde (kardeş `Spacer`a dek) yalnız dikey `.fixedSize(horizontal: false, vertical: true)` olmalı (K2″ · K2‴: yatay sabitleme yasak)")
    if "static let tabanPunto: CGFloat = 32" not in emir or "yanYanaPuntolari" in emir:
        yasa["L"].append("taban punto 32 değil ya da eski punto basamağı (32 → 28 → 24, Onay 292 RET B) duruyor")
    if re.search(r"minimumScaleFactor\(\s*(?:olcekli\s*\?\s*)?0\.\d", emir):
        yasa["L"].append("`LongShortSheet`te sözleşme dışı ölçek literali (0,5 / 0,7; taban `SKMetinSozlesmesi.asgariOlcek`)")
    for ad, bas in (("Limit Fiyat", "private func limitPriceCard(punto: CGFloat, olcekli: Bool) -> some View {"),
                    ("$ ile Öde", "private func usdAmountCard(punto: CGFloat, olcekli: Bool) -> some View {")):
        g2 = govde(emir, bas)
        if not g2:
            yasa["V"].append(f"`{bas}` yok")
            continue
        if g2.count(".font(.inter(normalize(punto), weight: .bold))") != 1 or ".font(.inter(normalize(32)" in g2:
            yasa["L"].append(f"{ad} kutusunun sayısı ortak `punto`dan değil")
        if g2.count(".minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)") != 1 or g2.count(".lineLimit(1)") < 2:
            yasa["L"].append(f"{ad} kutusunun sayısı tek satır + yalnız son çarede `asgariOlcek` değil")
        if ".fixedSize" in g2:
            yasa["L"].append(f"{ad} kutusunda `.fixedSize` (ölçek / dizilim kararı ölür)")
        if g2.count(".modifier(SKHapIdeali())") != 1 or g2.count(".minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)") != 1:
            yasa["L"].append(f"{ad} kutusunun hapı tek satır + eşik `asgariOlcek` kararda sayılmıyor")
    if emir.count(".font(.inter(normalize(32), weight: .bold))") != 0:
        yasa["L"].append("`LongShortSheet`te sabit 32 pt büyük sayı var (ortak oran dışı)")
    if "return CGSize(width: enGenis * n + aralik * (n - 1), height: idealler.map(\\.height).max() ?? 0)" not in duzen \
            or "let idealler = subviews.map { $0.sizeThatFits(.unspecified) }" not in duzen:
        yasa["L"].append("`SKEsitIkiliDuzen` ideal genişliği 2 × en geniş kutu değil (eşit yarım varsayımı ölçüme girmez)")
    if "let pay = max(0, (bounds.width - aralik * (n - 1)) / n)" not in duzen:
        yasa["L"].append("`SKEsitIkiliDuzen` kutuları eşit yarıma yerleştirmiyor")
    if "SKOlcekliIdeal(oran: SKMetinSozlesmesi.asgariOlcek) { content }" not in duzen or "return CGSize(width: b.width * oran, height: b.height)" not in duzen:
        yasa["L"].append("hap ideali sözleşme tabanıyla (`asgariOlcek`) sayılmıyor")
    if "static let asgariOlcek: CGFloat = 0.76" not in iki or "static let seritBasamaklari: [CGFloat] = [1, 0.92, 0.84, asgariOlcek]" not in iki:
        yasa["V"].append("`SKMetinSozlesmesi` sayıları okunamadı / değişmiş (yalnız okunur; `metin_sigma_guard`)")

    # G — X370
    gk = govde(pnl, "static func goldKarsiligi(_ b: GetPnlAnalysisResponse.PnlAnalysisBalance) -> String {")
    if 'if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight + " GOLD" }' not in gk:
        yasa["G"].append("PNL bakiyesinin bilinmeyen gold karşılığı «— GOLD» değil (Onay 292 Kalem 3: birim kalır)")
    if re.search(r"return ZeroLaw\.unknownTight\s*\}", gk):
        yasa["G"].append("PNL bakiyesinde birimsiz «—» (Onay 292 Kalem 3 RET)")
    if pnl.count("description: Self.goldKarsiligi(analysis.data.balance)") != 1:
        yasa["G"].append("bakiye kartı gold satırını `goldKarsiligi`nden okumuyor")

    # C — X371
    for rel, s in tum:
        if 'priceChange24h.contains("-")' in s:
            yasa["C"].append(f"{rel}: 24 sa rengi ham metnin eksisinden (bilinmeyen 0 / bilinen 0 yeşil)")
    cagri = "SKCiftDegisim.bilinen(hacim: pair.volume24h, degisim: pair.priceChange24h)"
    renk = "yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk)"
    for ad, s in (("çift listesi (`PairRowItem`)", govde(satir_s, "struct PairRowItem: View {")),
                  ("Terminal kartı çipi", govde(kart, "private func priceBlock(pair: PairData, lastPrice: String, showsChart: Bool) -> some View {"))):
        if not s:
            yasa["V"].append(f"{ad} gövdesi yok")
            continue
        if s.count(cagri) != 1 or "let yon = SKCiftDegisim.yon(degisim)" not in s:
            yasa["C"].append(f"{ad}: değişim `SKCiftDegisim` kapısından okunmuyor")
        if "SKSayi.yuzde(degisim ?? .nan," not in s or "Double(pair.priceChange24h)" in s:
            yasa["C"].append(f"{ad}: metin kapıdan değil ham `priceChange24h`dan")
        if renk not in s:
            yasa["C"].append(f"{ad}: renk gösterilen yönden değil (bilinmeyen / sıfır soluk olmalı)")
    # tur 16 K1: renk yalnız tanımlı değil, ÇİZİMDE kullanılıyor
    pb = govde(kart, "private func priceBlock(pair: PairData, lastPrice: String, showsChart: Bool) -> some View {")
    if pb.count(".foregroundStyle(cipRengi)") != 1 or pb.count(".background(Capsule().fill(cipRengi.opacity(0.12)))") != 1 \
            or re.search(r"Color\.rdl(?:Kazanc|Zarar)CH\)", pb.split("let cipRengi")[-1].split("\n", 1)[-1]):
        yasa["C"].append("Terminal kartı çipi rengi `cipRengi`den çizmiyor (yazı + zemin)")
    pr0 = govde(satir_s, "struct PairRowItem: View {")
    if pr0.count(".foregroundStyle(" + renk + ")") != 1:
        yasa["C"].append("çift listesi yüzde rengi gösterilen yönden ÇİZİLMİYOR")
    # tur 16 delta K1′: zincirde ikinci (iç) renk ataması `cipRengi` / `renk`i gölgeler — yüzde metninin zincirinde tek renk
    for ad, s, tek in (("Terminal kartı çipi", pb.split("let cipRengi", 1)[-1].split("\n", 1)[-1], ".foregroundStyle(cipRengi)"),
                       ("çift listesi satırı", pr0.split("let yon = SKCiftDegisim.yon(degisim)", 1)[-1], ".foregroundStyle(" + renk + ")")):
        atama = re.findall(r"\.(?:foregroundStyle|foregroundColor|tint)\(", s)
        if len(atama) != 1 or s.count(tek) != 1:
            yasa["C"].append(f"{ad}: yüzde metninde {len(atama)} renk ataması (yalnız `{tek[:40]}…` olmalı; iç atama gölgeler)")
    pr = govde(satir_s, "struct PairRowItem: View {")
    kapi = "SKCiftFiyati.metin(pair.lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili)"
    if f"Text({kapi})" not in pr or "pair.lastPrice == nil ? Color.rdlSoluk : Color.rdlMetin" not in pr:
        yasa["C"].append("çift listesi fiyatı `SKCiftFiyati` kapısından değil ya da fiyatsız çift «—» soluk değil (X377)")
    if satir_s.count(kapi) != 2 or re.search(r"Text\(\s*pair\.lastPrice\b|\\\(price\)", satir_s):
        yasa["C"].append("çift sayfası (liste + vitrin) fiyatı tek kapıdan değil / ham sunucu metni basılıyor (X377)")
    if "Text(SKCiftFiyati.metin(lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))" not in kart \
            or "formattedPrice(lastPrice" in kart:
        yasa["C"].append("Terminal kartı fiyatı çift listesiyle aynı kapıdan değil (X377; `formattedPrice` P1X'i ÷100 etmez)")
    govdeS = govde(satir_s, "var body: some View {")
    ilk_kaydirma = govdeS.find("ScrollView {")
    if satir_s.count('Text(AppLocale.t("sim.badge"))') != 1 or not (0 <= govdeS.find('Text(AppLocale.t("sim.badge"))') < ilk_kaydirma):
        yasa["C"].append("çift listesi mührü `sim.badge` liste başına TEK ve kaydırmanın DIŞINDA değil (X377)")
    if "TradingDisclaimerFooter(" in satir_s or "safeAreaInset" in satir_s:
        yasa["C"].append("çift listesinde `TradingDisclaimerFooter` / sabit altbilgi (Onay 292 Kalem 4 RET)")
    okuyan = [rel for rel, s in tum if "SKCiftDegisim." in s and not rel.endswith("SKCiftDegisim.swift")]
    if sorted(okuyan) != ["NewComponents/Sheets/SelectPairSheet.swift", "NewComponents/Terminal/TerminalMerchantsCard.swift",
                          "View/Main/Pro/CoinDetailView.swift"]:
        yasa["C"].append(f"`SKCiftDegisim` okuyucuları {okuyan} (çift listesi + Terminal kartı + CoinDetail eşya bağlamı beklenir)")

    # S — Onay 292 Kalem 2 (yalnız bu dalın yüzeyleri): kalıcı «—»nun sesli sözü
    ses = "SKCiftDegisim.sesi(degisim, metin: SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2))"
    for ad, s in (("çift listesi satırı", pr0), ("Terminal kartı çipi", pb)):
        if s.count(f".accessibilityLabel({ses})") != 1:
            yasa["S"].append(f"{ad}: kalıcı «—» sesli sözü `SKCiftDegisim.sesi`nden değil (Onay 292 Kalem 2)")
    if 'degisim == nil ? AppLocale.t("a11y.noun.change24h") + " " + ZeroLaw.unknown : metin' not in cift_ses:
        yasa["S"].append("`SKCiftDegisim.sesi` «ad + ZeroLaw.unknown» / görünen bayt kuralı değil")
    if lz_tr.count('"a11y.noun.change24h" = "24 saatlik değişim";') != 1 or lz_en.count('"a11y.noun.change24h" = "24h change";') != 1:
        yasa["S"].append("`a11y.noun.change24h` baytı Onay 292 ile birebir değil (TR «24 saatlik değişim» · EN «24h change»)")
    if re.search(r'"a11y\.noun\.change24h"\s*=\s*"[^"]*(?:BİLİNMİYOR|UNKNOWN)', lz_tr + lz_en):
        yasa["S"].append("«BİLİNMİYOR / UNKNOWN» söz tablosuna yazılmış (YASA-12: kodda kurulur)")
    sesh = oku(UYG / "Components/CryptoMarket/SK24SaatSesEtiketi.swift", yasa)
    if 'let gorunen = kalici && gorunen == ZeroLaw.unknownTight ? AppLocale.t("a11y.noun.change24h") + " " + ZeroLaw.unknown : gorunen' not in sesh \
            or "func sk24SaatSesi(_ gorunen: String, bekleniyor: Bool, kalici: Bool = false) -> some View {" not in sesh:
        yasa["S"].append("`sk24SaatSesi` üçüncü hâli (kalıcı «—» → ad + `ZeroLaw.unknown`) yok (Onay 292 Kalem 2)")
    if ".sk24SaatSesi(yuzdeMetni, bekleniyor: changePct == nil && yuzdeBekleniyor, kalici: yuzdeKalici)" not in deger \
            or ".accessibilityHidden(change == nil && (yuzdeKalici || (changePct == nil && yuzdeBekleniyor)))" not in deger \
            or "    var yuzdeKalici: Bool = false\n" not in deger:
        yasa["S"].append("CoinValue kalıcı «—»yu bildirmiyor ya da tutarın kaynaksız «—»su okunuyor (NOT-10 · NOT-7)")
    if "yuzdeKalici: isItemContext" not in detay:
        yasa["S"].append("CoinDetail eşya bağlamı kalıcı hâli `CoinValue`ye vermiyor")
    gs = govde(pnl, "static func goldKarsiligiSesi(_ b: GetPnlAnalysisResponse.PnlAnalysisBalance) -> String? {")
    if 'b.goldValue == 0 && b.value != 0 ? "GOLD " + ZeroLaw.unknown : nil' not in gs \
            or "descriptionSesi: Self.goldKarsiligiSesi(analysis.data.balance)" not in pnl \
            or kart_pnl.count(".accessibilityLabel(descriptionSesi ?? description)") != 1:
        yasa["S"].append("PNL bakiyesinin bilinmeyen gold karşılığı «GOLD BİLİNMİYOR» diye okunmuyor (Onay 292 Kalem 2)")

    # A — tur 16 aynı tür: CoinDetail eşya bağlamı (X375) + ajan likidasyon uzaklığı
    ic = govde(detay, "private var itemChangePct: Double? {")
    if "SKCiftDegisim.bilinen(hacim: $0.volume24h ?? \"\", degisim: $0.priceChange24h ?? \"\")" not in ic:
        yasa["A"].append("CoinDetail eşya yüzdesi `SKCiftDegisim` kapısından değil")
    if "changePct: isItemContext ? itemChangePct : marketVM.dayChangePctBilinen," not in detay \
            or "change:    isItemContext ? nil         : marketVM.dayChangeTutarBilinen," not in detay:
        yasa["A"].append("CoinDetail eşya bağlamı: yüzde yüzde yuvasında değil ya da dolar yuvası kaynaksız sayı alıyor")
    if re.search(r"priceChange24h", detay.replace("$0.priceChange24h ?? \"\"", "")):
        yasa["A"].append("CoinDetail `priceChange24h`ı kapı dışında okuyor")
    if "if let t = PriceStore.shared.tickers[s] ?? PriceStore.shared.tickers[s + \"USDT\"], t.price > 0 { f[s] = t.price }" not in ajan:
        yasa["A"].append("ajan fiyatları `price > 0` süzgecinden geçmiyor (likidasyon uzaklığı ÷ 0 → «—%»)")
    kurucu = sum(len(re.findall(r"\blikFiyati:\s*[^D]", s)) for rel, s in tum if not rel.endswith("SK/Cekirdek/SKAjan.swift"))
    if kurucu != 1:
        yasa["A"].append(f"`SKAjanPozisyon` kurucusu {kurucu} yerde (yalnız süzgeçli `SKAjanDurumu.pozisyonlar` olmalı)")

    vaka = 0 if yasa["V"] else yurut(yasa)

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x368_pro_emir:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x368_pro_emir: Y «—%» / «%—» literali {literal}, CoinValue tek `yuzdeMetni` «—», `yuzdeYeri` «—»ya % eklemez · "
          f"L emir kutuları ortak oran şerit merdiveni (1 · 0,92 · 0,84 · 0,76) yan yana › alt alta › son çare, `.fixedSize` yok · S kalıcı «—» sesli sözü (liste · çip · CoinDetail eşya · PNL gold) · A CoinDetail eşya % kapılı, ajan ÷0 yok · G PNL gold karşılığı bilinmezken «— GOLD» · "
          f"C eşya çifti 24 sa `SKCiftDegisim` + fiyat `SKCiftFiyati` (liste + kart) + tek `sim.badge`, ham eksi rengi 0 · swiftc {vaka}/{VAKA} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())
