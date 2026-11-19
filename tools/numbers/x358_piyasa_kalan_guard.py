#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X358 · X359 · X360 + yüzde denetimi kalanları (TF 2017 yükleme şartı, 2026-11-17) · mutasyon: x358_piyasa_kalan_mutasyon.py

Kaynak: `DENETIM-TUR10-X350-2026-11-16.md` (delta 1 · 2 · 4 · 5) + `DENETIM-TUR11-X354-2026-11-16.md` (§ 4 · 5 · 6) +
`DENETIM-TR-ONAY-291.md` kalem 2. Kanıt `TF-2017-kanit/x358-kare/`.

  K  KLAVYE HÂLİ (X358) — yuva isteği uçarken / düşünce Fun › Piyasa «KLAVYE YOK · İŞLEM İÇİN KUŞAN» + soluk tuşlar +
     «KLAVYEYİ KUŞAN» diyordu. Bilinmeyen «yok» değildir: `LeverageLimitMarket` `klavyeHaliBilinen` (`!badgeSlots.isEmpty`)
     kapısıyla «KLAVYE / KLAVYE YOK» yalnız bilinen dalda, bilinmeyende `SKYuzeyDurumu(metin: (badgeSlotsHali ?? .soruluyor)
     .metin)` (yuva kartının kalıbı); vurgu rengi soluk; «İŞLEM İÇİN KUŞAN» bilinen dalda. `MarketBottomControls`
     soluklaştırma + kuşan bağlantısı `klavyeYok` (`!badgeSlots.isEmpty && !isKeyboardEquipped`). Aynı rol: uygulamada
     «yok» sözlerini (`market.leverage.noKeyboard` · `trade.leverage.equipToTrade` · `trade.keyboard.equip`) basan her dosya
     önbellek boşken basmaz (bilinen kapısı dosyada).
  P  PİYASA SAHİBİ (tur 10 delta 2) — Piyasa kapanınca `stop` yoktu, açılış yaşı yoklaması oyunlarda sürüyordu.
     `Market.handleOnDisappear` `marketVM.stop(sahip: "piyasa")`; `MarketChartSection` `sahip`i `start`a iletir; Piyasa
     bölümü `sahip: "piyasa"` ile kurar (çıplak `stop()` Pro'nun isteğini keserdi — X354).
  U  PnL ABONELİĞİ (X359) — `Market` temizliği `Task.detached` ile erteleniyordu; yeni ekranın aboneliği de ertelenmiş,
     sıra yok. Uygulamada hiçbir `updatePnlPositions([])` `Task` / `DispatchQueue` içinde ertelenmez.
  B  BIRAKILAN AÇILIŞ (tur 10 delta 1, swiftc) — 120 sn'de satır son CoinGecko yüzdesine, başlık kendi yaşlanan CoinGecko
     referansına düşüyordu (iki sayı). `SK24SaatDegisim.acilisBirakilinca` KOŞAR: başlık = depodaki yüzde (satırın sayısı),
     referans yok, depoda yoksa bilinmiyor; NaN elenir. Model onu uygular, `cgReferans`a düşmez.
  F  EMİR FİYATI (tur 10 delta 4) — `LongShortSheet` fiyat «—» iken gönderiyordu. Gönder tuşu `.disabled(!fiyatBilinen)`,
     `fiyatBilinen` = `marketVM.lastPrice > 0` (aynı sayfanın «—» kapısı).
  W  CÜZDAN uPnL (tur 10 delta 5) — `realTimeVM.unrealizedPnl` okuyup basan her gövde `unrealizedPnlBilinen` kapısıyla
     «—» basar (Pro çubuğu + realize · cüzdan kartı + realize). Gerçek 0 «$0,00» kalır.
  E  EKSEN (X360, swiftc) — `SKGrafikEksenBicimi` KOŞAR: «tr-TR» / «en-US» (`SKEksenJS.yerel`in kimlikleri, dosyadan okunur)
     21:34 → «21:34», 09:05 → «09:05» (24 saat, AM / PM yok); gün + ay TR «16 Kas» · EN «Nov 16»; ay + yıl «Kas 2026» /
     «Nov 2026». Kontrol: yerelsiz eski biçim 12 saatlik bölgede (en_US) «09:34» basar (kusur bu ortamda üretilebiliyor).
  S  SES ETİKETİ (Onay 291 kalem 2) — `market.change24h.waiting.a11y` EN `Waiting for 24h change` (df33ff8d1a87) · TR
     `24 saatlik değişim bekleniyor` (d288cfafbf48), `market.price.stale.a11y`nin yanında; anahtar yalnız `sk24SaatSesi`te.
     Geçici yüzeyler (Piyasa başlığı · arama satırı · Pro başlık kartı · liste satırı yüzdesi · CoinValue coin bağlamı ·
     `CoinStatsCard` «24sa») etiketi doğru kapıyla alır; kalıcı yüzeyler almaz (CoinValue eşya bağlamı `false`, CoinStatsCard
     yalnız 24 sa çağrısı). Tutar + yüzde birlikte bilinmezken tek etiket.
  TUR 13 (denetim `DENETIM-TUR13-X358-2026-11-17.md`) ekleri:
  P+V  yoklama grafik isteğinden AYRI görünürlük bayrağına bağlı (Piyasa `onAppear` / `onDisappear`); `SKYoklamaGorunurlugu`
       swiftc V1–V4 (alt sayfadan dönüşte grafik start etmeden açık).
  U    PnL aboneliği tek yazıcı + tek kuyruk sıçraması; boşaltma yalnız son yazandan (`SKPnlAbonelikSahibi` swiftc U1–U4);
       uygulamada sahipsiz `updatePnlPositions([])` yok.
  K+   düşen yuva isteği uygulamanın tek yoklama politikasıyla (`IstekGeriCekilme`, istek_seli S5 defterinde `geri-cekilmeli`)
       yeniden istenir: uçuşta istemez, kalıcı hâlde (hesap · kapalı) durur; düşmüşken tuşlar soluk.
  F    emir kapısı yalnız MARKET'te ve konuşur; Piyasa Short / Long MARKET'te fiyat bilinmezken kapalı + neden.
  W    uPnL rengi gösterilen tutarın yönünden (`SKSanalDolar.yon`).
  S    eşya bağlamı «24sa»: değer `nil`, etiket yok.
  `kod()` `/* … */` blok yorumlarını da atar.
  V1 VAKUM — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X358_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X358_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

F = {
    "limit": "Components/CryptoMarket/LeverageLimitMarket.swift",
    "kontrol": "Components/Market/MarketBottomControls.swift",
    "market": "View/Main/Market/Market.swift",
    "bolum": "Components/Market/MarketChartSection.swift",
    "mvm": "ViewModel/MarketViewModel.swift",
    "saf24": "NewComponents/Crypto/SK24SaatDegisim.swift",
    "emir": "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift",
    "eksen": "NewComponents/Crypto/SKGrafikEksenBicimi.swift",
    "pnlsahip": "Service/RealTime/SKPnlAbonelikSahibi.swift",
    "rts": "Service/RealTime/RealTimeService.swift",
    "liste": "Components/CryptoMarket/Positions/PositionsList.swift",
    "grafik": "NewComponents/Crypto/TradingChart.swift",
    "ses": "Components/CryptoMarket/SK24SaatSesEtiketi.swift",
    "en": "Localization/en.lproj/Localizable.strings",
    "tr": "Localization/tr.lproj/Localizable.strings",
}

PROBE = r"""
func vaka(_ h: String, _ n: Int, _ ad: String, _ ok: Bool) { print(ok ? "OK \(h)\(n) \(ad)" : "FAIL \(h)\(n) \(ad)") }
func yakin(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 1e-9 }

// ── B · bırakılan açılış ────────────────────────────────────────────────────
let b1 = SK24SaatDegisim.acilisBirakilinca(canli: 1815.39, depoYuzdesi: -0.46)
vaka("B", 1, "başlık = depodaki yüzde (satırın sayısı), referans yok",
     b1.referans == nil && !b1.binance && b1.depodanYuzde == -0.46 && b1.bilinen && yakin(b1.goruntu.yuzde, -0.46))
let eskiCg = SK24SaatDegisim.goster(referans: 1830.0, canli: 1815.39, gelenDegisim: 0, gelenYuzde: 0).yuzde
vaka("B", 2, "eski yol (başlığın yaşlanan CoinGecko referansı ÷ canlı) satırdan AYRI sayı verirdi; yeni yol satırla aynı",
     !yakin(eskiCg, -0.46) && yakin(b1.goruntu.yuzde, -0.46))
let b3 = SK24SaatDegisim.acilisBirakilinca(canli: 1815.39, depoYuzdesi: nil)
vaka("B", 3, "depoda yüzde yok → bilinmiyor («—»), referans yok", b3.depodanYuzde == nil && !b3.bilinen && b3.referans == nil && b3.goruntu.yuzde == 0)
let b4 = SK24SaatDegisim.acilisBirakilinca(canli: 1815.39, depoYuzdesi: .nan)
vaka("B", 4, "NaN depo yüzdesi alınmaz", b4.depodanYuzde == nil && !b4.bilinen)
let b5 = SK24SaatDegisim.acilisBirakilinca(canli: 0, depoYuzdesi: 1.94)
vaka("B", 5, "canlı fiyat yokken de depo yüzdesi aynen (türetme yok)", b5.bilinen && yakin(b5.goruntu.yuzde, 1.94) && b5.referans == nil)

// ── U · PnL abonelik sahibi ──
var ps = SKPnlAbonelikSahibi()
ps.abone("piyasa"); ps.abone("pro")
vaka("U", 1, "Piyasa → Pro, Pro önce yazdı: Piyasa'nın geç boşaltması REDDEDİLİR", !ps.birakabilir("piyasa") && ps.sahip == "pro")
var ps2 = SKPnlAbonelikSahibi()
ps2.abone("piyasa")
vaka("U", 2, "Piyasa önce bıraktı, sonra Pro yazdı: boşaltma geçer, Pro sahip", ps2.birakabilir("piyasa") && ps2.sahip == nil && { ps2.abone("pro"); return ps2.sahip == "pro" }())
var ps3 = SKPnlAbonelikSahibi()
ps3.abone("pro"); ps3.abone(nil)
vaka("U", 3, "sahipsiz yazım (Sinyal) sahipliği bırakır: kimsenin boşaltması geçmez", !ps3.birakabilir("pro") && ps3.sahip == nil)
var ps4 = SKPnlAbonelikSahibi()
ps4.abone("pro")
vaka("U", 4, "aynı sahip iki kez bırakamaz", ps4.birakabilir("pro") && !ps4.birakabilir("pro"))

// ── D · Piyasa'ya dönüşte sembol (tur 13 delta D1) ──
vaka("D", 1, "Piyasa ETH, Pro BTC'ye çekti → dönüşte başlar", SKPiyasaSembolu.donusteBaslar(model: "BTC", ekran: "ETH"))
vaka("D", 2, "aynı coin → başlamaz (gereksiz istek yok)", !SKPiyasaSembolu.donusteBaslar(model: "ETH", ekran: "ETH"))
vaka("D", 3, "ek farkı sayılmaz (ETHUSDT = ETH, PAXGUSD = PAXG)",
     !SKPiyasaSembolu.donusteBaslar(model: "ETHUSDT", ekran: "ETH") && !SKPiyasaSembolu.donusteBaslar(model: "PAXG", ekran: "PAXGUSD"))
vaka("D", 4, "temizleme modelin eski kuralıyla aynı", SKPiyasaSembolu.temiz("BTCUSDT") == "BTC" && SKPiyasaSembolu.temiz("SOLP1X") == "SOL")

// ── V · yoklama görünürlüğü ──
var gv = SKYoklamaGorunurlugu()
vaka("V", 1, "Piyasa görünür → açık", gv.yaz("piyasa", gorunur: true) && gv.acik)
vaka("V", 2, "alt sayfaya gidiş → kapalı", gv.yaz("piyasa", gorunur: false) && !gv.acik)
vaka("V", 3, "dönüş (grafik bölümü start etmeden) → yine açık", gv.yaz("piyasa", gorunur: true) && gv.acik)
vaka("V", 4, "aynı yazım değişiklik değil; iki ekrandan biri kapanınca açık kalır",
     !gv.yaz("piyasa", gorunur: true) && !gv.yaz("pro", gorunur: true) && !gv.yaz("piyasa", gorunur: false) && gv.acik)

// ── E · eksen ───────────────────────────────────────────────────────────────
var tk = Calendar(identifier: .gregorian); tk.timeZone = TimeZone.current
let aksam = tk.date(from: DateComponents(year: 2026, month: 11, day: 16, hour: 21, minute: 34))!
let sabah = tk.date(from: DateComponents(year: 2026, month: 11, day: 16, hour: 9, minute: 5))!
let TR = "__TR__", EN = "__EN__"
for (i, k) in [TR, EN].enumerated() {
    let a = aksam.formatted(SKGrafikEksenBicimi.saat(k)), s = sabah.formatted(SKGrafikEksenBicimi.saat(k))
    vaka("E", 1 + i, "\(k) saat 24 saatlik, AM/PM yok (\(a) · \(s))", a == "21:34" && s == "09:05")
}
vaka("E", 3, "gün + ay uygulama dilinde (TR \(aksam.formatted(SKGrafikEksenBicimi.gunAy(TR))) · EN \(aksam.formatted(SKGrafikEksenBicimi.gunAy(EN))))",
     aksam.formatted(SKGrafikEksenBicimi.gunAy(TR)) == "16 Kas" && aksam.formatted(SKGrafikEksenBicimi.gunAy(EN)) == "Nov 16")
vaka("E", 4, "ay + yıl uygulama dilinde (\(aksam.formatted(SKGrafikEksenBicimi.ayYil(TR))) · \(aksam.formatted(SKGrafikEksenBicimi.ayYil(EN))))",
     aksam.formatted(SKGrafikEksenBicimi.ayYil(TR)) == "Kas 2026" && aksam.formatted(SKGrafikEksenBicimi.ayYil(EN)) == "Nov 2026")
let eski = aksam.formatted(Date.FormatStyle.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(Locale(identifier: "en_US")))
vaka("E", 6, "inceleme notu tarihi uygulama dilinde (\(SKGrafikEksenBicimi.notTarihi(TR).format(aksam)) · \(SKGrafikEksenBicimi.notTarihi(EN).format(aksam)))",
     SKGrafikEksenBicimi.notTarihi(TR).format(aksam) == "16.11.2026" && SKGrafikEksenBicimi.notTarihi(EN).format(aksam) == "11/16/2026")
vaka("E", 5, "kontrol: yerelsiz eski biçim 12 saatlik bölgede «\(eski)» basar (kusur bu ortamda üretilebiliyor)", eski == "09:34")
"""


def oku(rel: str, yasa: dict[str, list[str]]) -> str:
    try:
        return (APP / rel).read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {rel} ({e})")
        return ""


def kod(metin: str) -> str:
    """`//` satır ve satır sonu yorumlarını, `/* … */` blok yorumlarını atar (dizeler kalır; tur 13 § 10: blok yorum çapayı
    geçiriyordu)."""
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    out = []
    for l in metin.splitlines():
        if l.strip().startswith("//"):
            continue
        i = l.find(" //")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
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


def _acan(t: str, kapanan: int) -> int:
    """`kapanan` konumundaki `}`ın açan `{`ı."""
    d = 0
    for k in range(kapanan, -1, -1):
        if t[k] == "}":
            d += 1
        elif t[k] == "{":
            d -= 1
            if d == 0:
                return k
    return -1


def blok_icinde(t: str, konum: int, bas: str) -> bool:
    """`konum`u saran bloklardan birinin açılış satırı (bir `if … else` zincirinde zincirin önceki dallarının satırları
    dahil) `bas`ı içeriyor mu."""
    d = 0
    for k in range(konum - 1, -1, -1):
        c = t[k]
        if c == "}":
            d += 1
        elif c == "{":
            if d:
                d -= 1
                continue
            bas_i = t.rfind("\n", 0, k) + 1
            satir = t[bas_i:k + 1]
            while True:
                if bas in satir:
                    return True
                if not satir.lstrip().startswith("} else"):
                    break
                ac = _acan(t, bas_i + satir.index("}"))
                if ac < 0:
                    break
                bas_i = t.rfind("\n", 0, ac) + 1
                satir = t[bas_i:ac + 1]
    return False


def kapili(t: str, konum: int, kapilar: tuple[str, ...]) -> bool:
    """Söz bir kapının içinde mi; değilse onu saran `var X: some View` yalnız kapıların içinde mi kullanılıyor (tek sıçrama)."""
    if any(blok_icinde(t, konum, k) for k in kapilar):
        return True
    for m in re.finditer(r"(?:private )?var (\w+): some View \{", t):
        g = govde(t, m.group(0))
        if g and m.end() - 1 <= konum < m.end() - 1 + len(g):
            kullanim = [u.start() for u in re.finditer(r"\b" + m.group(1) + r"\b", t) if u.start() != m.start() + m.group(0).find(m.group(1))]
            return bool(kullanim) and all(any(blok_icinde(t, u, k) for k in kapilar) for u in kullanim)
    return False


def yurut(kaynaklar: str, tr: str, en: str, yasa: dict[str, list[str]]) -> int:
    with tempfile.TemporaryDirectory(prefix="x358-") as t:
        src = Path(t) / "main.swift"
        src.write_text(kaynaklar + "\n" + PROBE.replace("__TR__", tr).replace("__EN__", en), encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["B"].append(f"saf kaynaklar + probe derlenmedi: {hata[0][-220:] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    if k.returncode != 0:
        yasa["B"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return 0
    satir = k.stdout.splitlines()
    for x in satir:
        if x.startswith("FAIL "):
            yasa[x[5]].append(x[5:])
    for h, n in (("B", 5), ("E", 6), ("U", 4), ("V", 4), ("D", 4)):
        gelen = len([x for x in satir if x[3:4] == h or x[5:6] == h])
        if gelen != n:
            yasa[h].append(f"{h} vakaları eksik ({gelen}/{n})")
    return len([x for x in satir if x.startswith("OK ")])


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("K", "P", "U", "V", "D", "R", "B", "F", "W", "E", "S", "V1")}
    ham = {k: oku(v, yasa) for k, v in F.items()}
    t = {k: (v if k in ("en", "tr", "saf24", "eksen") else kod(v)) for k, v in ham.items()}
    dosyalar: list[tuple[str, str]] = []
    if APP.is_dir():
        for p in sorted(APP.rglob("*.swift")):
            try:
                dosyalar.append((p.relative_to(APP).as_posix(), kod(p.read_text(encoding="utf-8"))))
            except OSError as e:
                yasa["V1"].append(f"okunamadı: {p.name} ({e})")
    if len(dosyalar) < 500:
        yasa["V1"].append(f"yalnız {len(dosyalar)} Swift dosyası (tarama eksik)")
    if yasa["V1"]:
        return bitir(yasa, 0)

    # K — klavye hâli
    L, C = t["limit"], t["kontrol"]
    if "private var klavyeHaliBilinen: Bool { !lfaVM.badgeSlots.isEmpty }" not in L:
        yasa["K"].append("LeverageLimitMarket bilinen kapısı (`klavyeHaliBilinen = !badgeSlots.isEmpty`) yok")
    if "private var klavyeBilinmeyenMetni: String { (lfaVM.badgeSlotsHali ?? .soruluyor).metin }" not in L \
            or "SKYuzeyDurumu(metin: klavyeBilinmeyenMetni)" not in L:
        yasa["K"].append("bilinmeyen hâl nedenini / «BAĞLANIYOR…»yu `SKYuzeyDurumu` ile söylemiyor")
    if "guard klavyeHaliBilinen else { return Color.rdlSoluk }" not in govde(L, "private var keyboardAccent: Color"):
        yasa["K"].append("bilinmeyen hâl yön rengi alıyor (zarar kırmızısı «yok» der)")
    if "private var klavyeYok: Bool { !lfaVM.badgeSlots.isEmpty && !lfaVM.isKeyboardEquipped }" not in C \
            or ".opacity(klavyeYok || klavyeHatali ? 0.4 : 1.0)" not in C or not re.search(r"if klavyeYok \{[^}]*router\.pushCryptoEquipment\(\)", C, re.S):
        yasa["K"].append("MarketBottomControls soluklaştırma / kuşan bağlantısı bilinen «yok»a (`klavyeYok`) bağlı değil")
    for anahtar in ('"market.leverage.noKeyboard"', '"trade.leverage.equipToTrade"', '"trade.keyboard.equip"'):
        for rel, s in dosyalar:
            for m in re.finditer(re.escape(anahtar), s):
                if not kapili(s, m.start(), ("klavyeHaliBilinen", "klavyeYok", "keyboardMissing")):
                    yasa["K"].append(f"{rel}: {anahtar} bilinen kapısı (`klavyeHaliBilinen` / `klavyeYok` / `keyboardMissing`) dışında basılıyor")
    # tur 13 § 8: düşen yuva isteği geri çekilerek yeniden istenir; düşmüşken tuşlar soluk.
    if "private var klavyeHatali: Bool { lfaVM.badgeSlots.isEmpty && lfaVM.badgeSlotsHali != nil }" not in C \
            or ".opacity(klavyeYok || klavyeHatali ? 0.4 : 1.0)" not in C:
        yasa["K"].append("yuva isteği düşmüşken tuşlar parlak (sessiz ölü tuş, tur 13 § 8)")
    gt = next((C[m.start():] for m in re.finditer(r"\.task \{", C)), "")
    gt = govde(gt, "{") if gt else ""
    dongu = re.search(r"while !Task\.isCancelled, lfaVM\.badgeSlots\.isEmpty \{(.*)", gt, re.S)
    d = dongu.group(1) if dongu else ""
    i_bek = d.find("IstekGeriCekilme.gecikme(deneme: deneme, sinirli: false,")
    i_uyu = d.find("try? await Task.sleep(nanoseconds: UInt64(bekle * 1_000_000_000))")
    i_kal = d.find("if lfaVM.badgeSlotsHali == .hesap || lfaVM.badgeSlotsHali == .kapali { return }")
    i_on = d.find("guard UIApplication.shared.applicationState == .active else { continue }")
    m_ist = re.search(r"if lfaVM\.badgeSlotsHali != nil, !lfaVM\.badgeSlotsUcuyor \{\s*lfaVM\.fetchAllBadgeSlots\(\)\s*deneme \+= 1", d)
    if not (0 <= i_bek < i_uyu < i_kal < i_on) or not m_ist or m_ist.start() < i_on or "isBadgeSlotsLoading" in gt:
        yasa["K"].append("düşen yuva isteği tek politikayla (IstekGeriCekilme) geri çekilerek, uçuşsuz ve kalıcı hâlde durarak yeniden istenmiyor (ya da arka planda da istiyor)")
    lf = next((s for r, s in dosyalar if r == "ViewModel/LFAViewModel.swift"), "")
    fb = govde(lf, "func fetchAllBadgeSlots()")
    if fb.count("badgeSlotsUcuyor = true") != 1 or fb.count("badgeSlotsUcuyor = false") != 1:
        yasa["K"].append("`badgeSlotsUcuyor` isteğin başında açılıp bitişinde kapanmıyor (uçuş kapısı kör)")
    if 'private var keyboardMissing: Bool {\n        !lfaVM.badgeSlots.isEmpty && !lfaVM.isKeyboardEquipped' not in t["emir"]:
        yasa["K"].append("LongShortSheet `keyboardMissing` önbellek boşken «yok» diyor")

    # P — Piyasa sahibi
    od = govde(t["market"], "private func handleOnDisappear()")
    if 'marketVM.stop(sahip: "piyasa")' not in od:
        yasa["P"].append("Market.handleOnDisappear kendi grafik işini kesmiyor (`marketVM.stop(sahip: \"piyasa\")`)")
    if "marketVM.stop()" in t["market"]:
        yasa["P"].append("Market çıplak `stop()` çağırıyor (Pro devrindeki isteği keser)")
    if not re.search(r'MarketChartSection\([^)]*sahip: "piyasa"', t["market"], re.S):
        yasa["P"].append("Piyasa grafik bölümünü `sahip: \"piyasa\"` ile kurmuyor (kesme kendi isteğini bulamaz)")
    if "    var sahip: String? = nil\n" not in t["bolum"] or not re.search(r"sahip: sahip\s*\)", govde(t["bolum"], "private func startFetching()")):
        yasa["P"].append("MarketChartSection sahibi `start`a iletmiyor")
    # tur 13 § 1: yoklama grafik isteğinden AYRI görünürlük bayrağına bağlı (tembel listede grafik görünmese de).
    oa = govde(t["market"], "private func handleOnAppear()")
    if 'marketVM.ekranGorunur("piyasa", true)' not in oa or 'marketVM.ekranGorunur("piyasa", false)' not in od:
        yasa["P"].append("Piyasa açılış yaşı yoklamasını ekran görünürlüğüne bağlamıyor (dönüşte grafik görünmezse yüzde bayat)")
    # tur 13 delta D1: dönüşte model başka coindeyse Piyasa kendi sembolüyle başlatır (tek temizleme kuralı).
    if not re.search(r'if kademeBasladi, SKPiyasaSembolu\.donusteBaslar\(model: marketVM\.sembol, ekran: vm\.selectedSymbol\) \{\s*'
                     r'marketVM\.start\(symbol: "\\\(vm\.selectedSymbol\)USDT", interval: vm\.selectedTime, sahip: "piyasa"\)', oa) \
            or oa.find("SKPiyasaSembolu.donusteBaslar") > oa.find("if !kademeBasladi { kademeBasladi = true"):
        yasa["P"].append("Piyasa dönüşte modelin sembolünü denetleyip kendi sembolüyle başlatmıyor (başlık başka coinin sayısını basar)")
    if "let cleanSymbol = SKPiyasaSembolu.temiz(symbol)" not in govde(t["mvm"], "func start(") or "var sembol: String { symbol }" not in t["mvm"]:
        yasa["P"].append("model sembolü tek kuraldan (`SKPiyasaSembolu.temiz`) temizlemiyor / dışarı vermiyor")
    ay = govde(t["mvm"], "private func acilisYasiniYokla()")
    if "guard isStarted || yoklamaGorunurlugu.acik else { return }" not in ay \
            or "if yoklamaGorunurlugu.yaz(ekran, gorunur: gorunur), gorunur { acilisYasiniYokla() }" not in govde(t["mvm"], "func ekranGorunur("):
        yasa["P"].append("yoklama görünürlük bayrağını okumuyor / ekran açılınca yoklamıyor")

    # U — PnL aboneliği sahipli + tek sıçrama (tur 13 § 2: iki sıçramalı kuyruk sırayı bozuyordu)
    for rel, s in dosyalar:
        if re.search(r"updatePnlPositions\(\s*\[\]", s):
            yasa["U"].append(f"{rel}: sahipsiz `updatePnlPositions([])` (gelen ekranın aboneliğini boşaltabilir)")
    rts = t["rts"]
    up = govde(rts, "public func updatePnlPositions(_ ids: [String], sahip: String? = nil)")
    if not up or "self.pnlAboneligiYaz(ids, sahip: sahip)" not in up or "subscribePnl(" in up:
        yasa["U"].append("`updatePnlPositions` aboneliği tek sıçramayla yazmıyor (yeniden `subscribePnl` → ikinci kuyruk sıçraması)")
    if "self?.pnlAboneligiYaz(positionIds, sahip: sahip)" not in govde(rts, "public func subscribePnl(positionIds: [String], sahip: String? = nil)"):
        yasa["U"].append("`subscribePnl` tek yazıcıya (`pnlAboneligiYaz`) gitmiyor")
    if not govde(rts, "private func pnlAboneligiYaz(").lstrip("{ \n").startswith("pnlSahibi.abone(sahip)"):
        yasa["U"].append("`pnlAboneligiYaz` yazanı sahip yapmıyor")
    if "guard let self, self.pnlSahibi.birakabilir(sahip) else { return }" not in govde(rts, "public func pnlAboneliginiBirak(sahip: String)"):
        yasa["U"].append("`pnlAboneliginiBirak` yalnız son yazandan gelen boşaltmayı uygulamıyor")
    li = t["liste"]
    if "RealTimeCenter.shared.service.pnlAboneliginiBirak(sahip: pnlSahibi)" not in li \
            or len(re.findall(r"subscribePnl\(positionIds: ids, sahip: pnlSahibi\)", li)) != 2 \
            or "updatePnlPositions(ids, sahip: pnlSahibi)" not in li:
        yasa["U"].append("PositionsList aboneliğini kendi adıyla yazıp bırakmıyor")

    # B — bırakılan açılış (bağ)
    bb = govde(t["mvm"], "private func bayatAcilisiBirak()")
    if "let b = SK24SaatDegisim.acilisBirakilinca(canli: lastPrice, depoYuzdesi: PriceStore.shared.tickers[symbol]?.changePercent)" not in bb \
            or "gun24Referans = b.referans" not in bb or "depodanYuzde = b.depodanYuzde" not in bb or "cgReferans" in bb:
        yasa["B"].append("bayatAcilisiBirak saf `acilisBirakilinca`yı uygulamıyor ya da kendi CoinGecko referansına düşüyor")
    if "sembolGecisi(depoFiyati: canli, depoAcilisi: nil, depoYuzdesi: depoYuzdesi)" not in govde(t["saf24"], "static func acilisBirakilinca("):
        yasa["B"].append("`acilisBirakilinca` açılışsız geçiş kuralını (yalnız depo yüzdesi) kullanmıyor")

    # F — emir fiyatı
    E_ = t["emir"]
    if "private var fiyatBilinen: Bool { marketVM.lastPrice > 0 }" not in E_ \
            or "private var marketFiyatBekleniyor: Bool { selectedOrderType == .market && !fiyatBilinen }" not in E_:
        yasa["F"].append("LongShortSheet kapısı yalnız MARKET'te değil (LIMIT kendi fiyatıyla gönderebilmeli, tur 13 § 4)")
    if not re.search(r'if marketFiyatBekleniyor \{\s*SKYuzeyDurumu\(metin: AppLocale\.t\("sk\.m3\.durum\.soruluyor"', E_):
        yasa["F"].append("LongShortSheet kapalı tuş nedenini söylemiyor (T16)")
    Cb = t["kontrol"]
    AB_ = next((s for r, s in dosyalar if r == "Components/CryptoMarket/ActionButton.swift"), "")
    if "private var fiyatBekleniyor: Bool { selection != 0 && !fiyatBilinen }" not in Cb \
            or "yonKapali: fiyatBekleniyor" not in Cb or "fiyatBekleniyor)" in Cb.split("yonKapali: fiyatBekleniyor")[1] \
            or not re.search(r'if yonKapali \{\s*SKYuzeyDurumu\(metin: AppLocale\.t\("sk\.m3\.durum\.soruluyor"', AB_) \
            or AB_.count(".disabled(yonKapali)") != 2 or len(re.findall(r"action\(\)\s*\} label: \{\s*Text\(\"Action\"\)[^}]*\}\s*\.disabled", AB_)) \
            or "fiyatBilinen: marketVM.lastPrice > 0," not in t["market"]:
        yasa["F"].append("Piyasa Short / Long MARKET emrini fiyat bilinmezken doğrudan yolluyor ya da nedenini söylemiyor (tur 13 § 4)")
    i, j = E_.find("CustomButton(\n                title: orderVM.isLoadingCreate"), E_.find("// MARK: Numpad") if "// MARK: Numpad" in E_ else E_.find("TerminalNumpad(")
    if not (0 <= i < E_.find(".disabled(marketFiyatBekleniyor)", max(i, 0)) < j):
        yasa["F"].append("gönder tuşu fiyat bilinmezken kapalı değil (`.disabled(marketFiyatBekleniyor)` emir tuşunun zincirinde yok)")

    # W — uPnL okuyucuları
    n_w = 0
    for rel, s in dosyalar:
        # X403 (Onay 294 3.a): paylaşılan «hepsini kapat» sayfası değeri çağırandan alır (`let pnl = self.pnl`,
        # `let bilinen = pnlBilinen`); çağıranlar `x189` E / `x165` G ile çivili.
        for m in re.finditer(r"let pnl = (?:realTimeVM\.unrealizedPnl|self\.pnl)\n", s):
            n_w += 1
            son = s.find("\n    }\n", m.start())
            g = s[m.start():son if son > 0 else len(s)]
            # X381 · Onay 292 Kalem 1: her dosyanın kendi duran biçimi (ya-ya-da yok) — cüzdan tek kuraldan
            # (`!bilinen ? Color.rdlSoluk : skYonRengi(yon, …)`, `DENETIM-TR-ONAY-292.md:94`), Pro çubuğu / realize değişmez (`:95`).
            renk_kapisi = ("!bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)"
                           if rel.endswith("ProfileSubViews/Wallet.swift") else "!bilinen || yon == 0 ? Color.rdlSoluk")
            # X403 · Onay 294 3.a: paylaşılan sayfa `bilinen`i çağırandan alır (`pnlBilinen`); öteki gövdeler realTimeVM'den.
            bilinen_kapisi = "let bilinen = pnlBilinen" if "self.pnl" in m.group(0) else "let bilinen = realTimeVM.unrealizedPnlBilinen"
            if bilinen_kapisi not in g or '!bilinen ? "—"' not in g or renk_kapisi not in g:
                yasa["W"].append(f"{rel}: uPnL basan gövde Server toplamı gelmeden «$0,00» basıyor (`unrealizedPnlBilinen` kapısı yok)")
            # tur 13 § 5: renk GÖSTERİLEN tutarın yönünden (küçük zarar «$0.00» → nötr), ham `pnl`den değil.
            if "let yon = SKSanalDolar.yon(NSDecimalNumber(decimal: pnl).doubleValue / P1XSymbol.p1xDolar)" not in g \
                    or re.search(r"pnl\s*[<>=]=?\s*0\s*\?", g.split("let pnlString")[0]):
                yasa["W"].append(f"{rel}: uPnL rengi ham tutardan (yuvarlanmış «$0.00» yön renginde kalır)")
    if n_w < 4:
        yasa["W"].append(f"uPnL okuyucusu {n_w} (en az 4: Pro çubuğu + realize, cüzdan kartı + realize)")

    # E — eksen (bağ + kimlikler)
    ym = re.search(r'static func yerel\(_ dil: SKParaDili\) -> String \{ dil == \.tr \? "([\w-]+)" : "([\w-]+)" \}', ham["grafik"])
    if not ym:
        yasa["V1"].append("`SKEksenJS.yerel` kimlikleri TradingChart'ta okunamadı")
        return bitir(yasa, 0)
    if "c.hourCycle = .zeroToTwentyThree" not in govde(t["eksen"], "static func yerel(_ kimlik: String) -> Locale"):
        yasa["E"].append("eksen yereli saat döngüsünü 0–23'e sabitlemiyor")
    # Cihazda ölçüldü: SwiftUI `Text(tarih, format:)` biçimin yerelini ortamın (cihaz) yereliyle ezer (en_US'de 00:18 «12:18»).
    gk = next((s for r, s in dosyalar if r == "Components/CryptoMarket/CandleStickGraph.swift"), "")
    if re.search(r"Text\([^,()\n]+, format: [^)\n]*(?:xLabelFormat|\.dateTime|HHmm24|ddMMM|MMMYYYY)", gk) \
            or "Text(verbatim: xLabelFormat.format(d)).font(.caption)" not in gk or "AxisValueLabel { Text(verbatim: xLabelFormat.format(d)).fixedSize().hidden().frame(width: 0) }" not in gk \
            or "Text(verbatim: SKGrafikEksenBicimi.notTarihi(SKEksenJS.yerel(AppLocale.paraDili)).format(h.day))" not in gk:
        yasa["E"].append("grafik tarihi `Text(_:format:)` ile basılıyor (ortamın cihaz yereli biçimi ezer) — hazır metin olmalı")

    # S — ses etiketi
    bayt = {"en": ("Waiting for 24h change", "df33ff8d1a87"), "tr": ("24 saatlik değişim bekleniyor", "d288cfafbf48")}
    for dil, (deger, sha) in bayt.items():
        m = re.search(r'^"market\.price\.stale\.a11y" = "[^"]*";\n"market\.change24h\.waiting\.a11y" = "([^"]*)";$', t[dil], re.M)
        if not m:
            yasa["S"].append(f"{dil}: `market.change24h.waiting.a11y` `market.price.stale.a11y`nin yanında değil")
        elif m.group(1) != deger or hashlib.sha256(m.group(1).encode()).hexdigest()[:12] != sha:
            yasa["S"].append(f"{dil}: bayt Onay 291 ile aynı değil ({m.group(1)!r})")
    anahtar_dosya = [rel for rel, s in dosyalar if "market.change24h.waiting.a11y" in s]
    if anahtar_dosya != [F["ses"]]:
        yasa["S"].append(f"anahtar yalnız `sk24SaatSesi`te olmalı: {anahtar_dosya}")
    if 'accessibilityLabel(bekleniyor ? Text(AppLocale.t("market.change24h.waiting.a11y")) : Text(verbatim: gorunen))' not in t["ses"]:
        yasa["S"].append("`sk24SaatSesi` bilinen değeri görünen baytla okumuyor / bekleyen hâlde anahtarı vermiyor")
    beklenen = {
        "Components/CryptoMarket/CoinAction.swift": ['.sk24SaatSesi(pnl, bekleniyor: pnl == "—")'],
        "Components/CryptoMarket/FavoritesCoins.swift": ['.sk24SaatSesi(pnl, bekleniyor: pnl == "—")'],
        "NewComponents/Crypto/ProCoinCard.swift": [".sk24SaatSesi(changeText, bekleniyor: !yuzdeBilinen)"],
        "View/Main/Pro/CryptoTickerRow.swift": [".sk24SaatSesi(SKSayi.yuzde(yuzde24, dil: AppLocale.paraDili, hane: 2), bekleniyor: !yuzde24.isFinite)"],
        "NewComponents/Crypto/CoinValue.swift": [".sk24SaatSesi(yuzdeMetni, bekleniyor: changePct == nil && yuzdeBekleniyor, kalici: yuzdeKalici)"],   # Onay 292 Kalem 2
        # Onay 292 Kalem 2: kaynaksız (kalıcı) «—» `ZeroLaw.unknown`; bekleyen etiket yine yalnız `bekleyenSes`le.
        "View/Main/Pro/CoinStatsCard.swift": [".sk24SaatSesi(value == nil && kalici ? ZeroLaw.unknown : metin, bekleniyor: bekleyenSes && value == nil)"],
    }
    cagri = {rel: re.findall(r"\.sk24SaatSesi\([^\n]*\)", s) for rel, s in dosyalar}
    cagri = {k: v for k, v in cagri.items() if v}
    if sorted(cagri) != sorted(beklenen):
        yasa["S"].append(f"etiketli yüzeyler {sorted(cagri)} — beklenen {sorted(beklenen)} (yeni yüzey: önce geçici mi kalıcı mı)")
    for rel, ls in beklenen.items():
        for l in ls:
            if l not in "\n".join(cagri.get(rel, [])):
                yasa["S"].append(f"{rel}: `{l}` yok (yanlış kapı)")
    cv = next((s for r, s in dosyalar if r == "NewComponents/Crypto/CoinValue.swift"), "")
    if ".accessibilityHidden(change == nil && (yuzdeKalici || (changePct == nil && yuzdeBekleniyor)))" not in cv or "    var yuzdeBekleniyor: Bool = false\n" not in cv:
        yasa["S"].append("CoinValue tutar + yüzde birlikte bilinmezken tek etiket değil / geçici bilgisi çağırandan gelmiyor")
    # tur 13 delta § 7 (HÜKÜM C): kartın aralık etiketleri anahtardan; TR küçük harf boşluksuz, EN aynen; «24sa» baytı aynı.
    cs_ = next((s for r, s in dosyalar if r == "View/Main/Pro/CoinStatsCard.swift"), "")
    beklenen_et = {"5m": ("5dk", "5m"), "1h": ("1sa", "1h"), "6h": ("6sa", "6h"), "24h": ("24sa", "24h")}
    for k, (tr_, en_) in beklenen_et.items():
        anah = "coin.stats.change" + k
        if f'changeItem(label: AppLocale.t("{anah}")' not in cs_:
            yasa["S"].append(f"CoinStatsCard «{k}» etiketi anahtardan değil (TR'de İngilizce literal)")
        for dil, deger in (("tr", tr_), ("en", en_)):
            if f'"{anah}" = "{deger}";' not in t[dil]:
                yasa["S"].append(f"{dil}: `{anah}` «{deger}» değil (HÜKÜM C)")
    if re.search(r'changeItem\(label: "', cs_):
        yasa["S"].append("CoinStatsCard'da anahtarsız aralık etiketi kaldı")
    cd = next((s for r, s in dosyalar if r == "View/Main/Pro/CoinDetailView.swift"), "")
    if "yuzdeBekleniyor: !isItemContext" not in cd:
        yasa["S"].append("CoinDetail eşya bağlamının kalıcı «—%»sı etiket alıyor ya da coin bağlamı almıyor")
    cs = next((s for r, s in dosyalar if r == "View/Main/Pro/CoinStatsCard.swift"), "")
    if re.search(r"bekleyenSes: true", cs) or len(re.findall(r"bekleyenSes: degisim24Bekleniyor", cs)) != 1 \
            or 'changeItem(label: AppLocale.t("coin.stats.change24h"), value: change24h, bekleyenSes: degisim24Bekleniyor, kalici: degisimKaynaksiz)' not in cs \
            or "    var degisim24Bekleniyor: Bool = false\n" not in cs:
        yasa["S"].append("CoinStatsCard etiketi yalnız «24sa»ya ve yalnız çağıran geçici dediğinde vermiyor (5m · 1h · 6h kaynaksız)")
    if "degisim24Bekleniyor: !isItemContext" not in cd or "change24h: isItemContext ? nil :" not in cd:
        yasa["S"].append("CoinDetail eşya bağlamında «24sa» kalıcı «—»ya etiket veriyor ya da başka coinin yüzdesini basıyor (tur 13 § 7)")

    n = yurut(ham["saf24"] + "\n" + ham["eksen"] + "\n" + ham["pnlsahip"], ym.group(1), ym.group(2), yasa)
    return bitir(yasa, n)


def bitir(yasa: dict[str, list[str]], n: int) -> int:
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x358_piyasa_kalan:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x358_piyasa_kalan: K bilinmeyen klavye «yok» değil · P Piyasa kendi işini keser · U PnL temizliği eşzamanlı · "
          f"B+E swiftc {n} vaka (bırakılan açılış = satırın sayısı · eksen 24 saat, uygulama dili) · F fiyat «—» iken gönderim yok · "
          "W uPnL «—» · S geçici «—» sesli etiketi Onay 291 baytlarıyla")
    return 0


if __name__ == "__main__":
    sys.exit(main())
