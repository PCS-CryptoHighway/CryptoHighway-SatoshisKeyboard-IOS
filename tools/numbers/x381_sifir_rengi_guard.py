#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X381 · X390 (Onay 292 Kalem 1 · Kalem 2 kalanı · 16. denetim Delta 2 madde 2, 2026-11-17) · mutasyon: x381_sifir_rengi_mutasyon.py

Bağlayıcı kaynak `DENETIM-TR-ONAY-292.md` › «Kesin baytlar › Kalem 1 · Kalem 2» + «Uygulama › Kalem 1 · Kalem 2».

  Y  SIFIR GÖRÜNEN DEĞER İŞARETSİZ + NÖTR, YÜZEY YÜZEY (Kalem 1, HÜKÜM A) — değişim / kâr-zarar / piyasa değişimi sayısının
     işareti VE rengi ekranda basılan (yuvarlanmış) değerden; basılan değer sıfırsa (tam 0 da, yuvarlanınca 0 da) işaret
     yok, renk nötr. Tek renk kuralı `skYonRengi(yon, kar:, zarar:, notr:)` (`SKPiyasaParcalari`, X364); her yüzey yönü
     basılan değerin işlevinden verir: yüzde `SKSayi.yuzdeYonu` (2 hane) / hazır metin `skMetinYonu`, sanal $ `P1XSymbol.yon`
     (cent), yalnız eksi taşıyan tutar metni `skGovdeYonu`. Yan yana tutar ve yüzde HER BİRİ kendi metninden (KARAR 160 c).
     Yüzeyler: CoinAction · FavoritesCoins · ProCoinCard · CoinValue (tutarın «+»sı da gövdeden: «+$0,00» yok) ·
     CryptoTickerRow (sistem rengi yok, Y1) · CoinStatsCard (yüzde + net hacim) · PositionsCard · TradesCard ·
     SignalHistorySection · ActivityPnl · PnLInfoCard (nötr = `rdlMetin`, büyük değer) · Wallet (nötr ton `rdlSoluk`,
     Terminal uPnL ile aynı rol). Çizim de pinli (24. denetim şart 2): `CoinStatsCard.changeItem` yüzde metninde ve
     `ActivityPnl` çipinde tek renk ataması, o da tanımlı `color`; `changeItem` rengi adıyla tam satır ve gövdede tek
     `color` tanımı (DELTA şart a: gölge / kayan tanım). Eşya çifti listesi + Terminal kartı çipi okurun «değişmez (zaten A)» listesinde
     (`DENETIM-TR-ONAY-292.md:95`): bu nöbetin kapsamı dışı, x368 C yasası çiviler.
  H  SÜPÜRME — CH kaynağında ham işaretten (`>= 0 ?` · `< 0 ?` · `isPositive ?` …) kazanç / zarar rengi seçen satır yok
     (basılan değerden okunmuş yön değişkeni `yon` / `…Yonu` serbest: Terminal uPnL `CryptoView` kanonu);
     yazılı istisnalar: `PnLCelebrationOverlay` (DNA) · bayt çivili Train dosyaları · ELO farkı (`SKArenaDuelEkrani`, puan
     rolü) · göstergeler (`Probabilities` çubuğu · `ApplySignalSheet` endeksi; Onay 292 «değişmez») · SK yön geçitleri
     (`SKPiyasaParcalari` · `SKUyanisStrikeSahnesi`, yuvarlanmış değerden) · `TradesCard` kenar rengi (`isLoss`, kalem dışı).
     İfade satır kırığından bağımsız okunur (çok satırlı ham üçlü de yakalanır; 24. denetim DELTA KM5 · KM9).
  S  swiftc (gerçek gövdeler): `SKSayi.yuzdeYonu` · `SKSayi.yuzde` · `SKSayi.fark` · `SKSanalDolar.yon` · `skGovdeYonu` ·
     `skMetinYonu` · `skYonRengi` — (a) tam 0 → nötr; (b) −0,004 / +0,004 → «%0,00» / «0.00%» / «$0.00» nötr;
     (c) −0,005 → «-%0,01» zarar, +0,005 → «+%0,01» kâr; (e) tutar gövdesi sıfırsa «+» yok; kısa net hacim «-$1,2K» zarar.
  K  KALICI «—» SESLİ SÖZÜ (Kalem 2, HÜKÜM ÖNER KABUL) — `CoinStatsCard`: kaynaksız alanın «—»su VoiceOver'da
     `ZeroLaw.unknown` (alan adı ayrı öğe, hemen önce okunur): 5 dk · 6 sa değişimi her bağlamda; 1 sa · 24 sa çağıran
     değer beklemiyorsa (`degisim24Bekleniyor: false`, eşya bağlamı); 5 dk hacim · net hacim · işlem adedi. Geçici «24sa»
     «bekleniyor» (Onay 291 A) aynen; bilinen değer görünen baytla. «BİLİNMİYOR» söz tablosunda yok (YASA-12).
  Z  «SANAL $» MÜHRÜ TEK ROL (X390) — her `Text(AppLocale.t("sim.badge"))` rozet: zinciri `.rdlYazi(.rozet)` (700 · 10 px,
     plan § 0.3 rol kuralı; emsal `TerminalValueCard`), zincirde sabit / semantik `.font(` ya da elle harf aralığı yok.
     İstisna: grafik filigranı (`SimulatedChartWatermark`, filigran rolü). Mühür sayısı 9 (yeri / sayısı değişmez).
  V1 VAKUM — dosyalar okunur, tarama ≥ 300 dosya, swiftc koşar; değilse 🔴.

Kök: `SK_X381_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X381_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

F = {
    "parca": "SK/Bilesen/SKPiyasaParcalari.swift",
    "cip": "Components/CryptoMarket/CoinAction.swift",
    "fav": "Components/CryptoMarket/FavoritesCoins.swift",
    "pro": "NewComponents/Crypto/ProCoinCard.swift",
    "deger": "NewComponents/Crypto/CoinValue.swift",
    "ticker": "View/Main/Pro/CryptoTickerRow.swift",
    "stats": "View/Main/Pro/CoinStatsCard.swift",
    "poz": "Components/CryptoMarket/Positions/PositionsCard.swift",
    "islem": "Components/CryptoMarket/TradesCard.swift",
    "sinyal": "Components/Signal/SignalHistorySection.swift",
    "akt": "NewComponents/Activity/ActivityPnl.swift",
    "bilgi": "NewComponents/Activity/PnLInfoCard.swift",
    "cuzdan": "View/Main/Profile/ProfileSubViews/Wallet.swift",
    "en": "Localization/en.lproj/Localizable.strings",
    "tr": "Localization/tr.lproj/Localizable.strings",
}
SAF_KAYNAK = ["SK/Cekirdek/SKSanalDolar.swift", "SK/Cekirdek/SKSayi.swift", "Extensions&Enums/SymbolFormatting.swift",
              "Utils/BuyukHarf.swift"]

# 24. denetim DELTA şart a: istatistik kartı yüzde rengi ADIYLA tam satır (tanım başka ada kayamaz: KM8) ve `changeItem`
# gövdesinde `color` bağı TEK (HStack içinde gölge `let` / `var color` çizimdeki rengi değiştiremez: KM7 · KM9).
STATS_PIN = "let color: Color = skYonRengi(value.map { SKSayi.yuzdeYonu($0) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)"

# (anahtar, ŞART alt dizeler, YASAK düzenli ifadeler) — renk kodun kendisinden (yorumlar sökülür).
YUZEY = [
    ("cip", ["skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)"], [r'pnl\.hasPrefix\("-"\)\s*\?\s*Color']),
    ("fav", ["skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)"], [r'pnl\.hasPrefix\("-"\)\s*\?\s*Color']),
    ("pro", ["skYonRengi(SKSayi.yuzdeYonu(dayChangePct), kar: Color.brandCyan, zarar: Color.brandRed.opacity(0.85))"],
     [r"dayChangePct\s*<\s*0\s*\?"]),
    ("deger", ["private var tutarYonu: Int { tutarGovdesi.map(skGovdeYonu) ?? 0 }",
               'tutarGovdesi.map { (tutarYonu > 0 ? "+" : "") + $0 } ?? "—"',
               "private var tutarRengi: Color { skYonRengi(tutarYonu, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) }",
               "skYonRengi(SKSayi.yuzdeYonu(changePct ?? .nan), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
               "Text(tutarMetni)", ".foregroundStyle(tutarRengi)", ".foregroundStyle(yuzdeRengi)"],
     [r'change\s*>\s*0\s*\?\s*"\+"', r"\$0\s*<\s*0\s*\?\s*Color"]),
    ("ticker", ["skYonRengi(SKSayi.yuzdeYonu(yuzde24, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
                ".foregroundStyle(yuzdeRengi)"], [r"Color\.green\b", r"Color\.red\b", r"isPositive"]),
    ("stats", [STATS_PIN,
               "skYonRengi(value.map { skGovdeYonu(formatShort($0)) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)"],
     [r">=\s*0\s*\?\s*Color"]),
    ("poz", ["skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)"], [r"isLoss\s*\?\s*Color\.brandRed\s*:\s*Color\.brandGreen"]),
    ("islem", ["skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)"], []),
    ("sinyal", [".foregroundStyle(skYonRengi(SKSayi.yuzdeYonu(value, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH))"],
     [r"value\s*>=\s*0\s*\?"]),
    ("akt", ["let color: Color = skYonRengi(P1XSymbol.yon(value), kar: Color.brandGreen, zarar: Color.brandRed)"],
     [r"value\s*>\s*0\s*\?\s*Color", r"value\s*<\s*0\s*\n\s*\?\s*Color"]),
    ("bilgi", ["return skYonRengi(P1XSymbol.yon(signal), kar: Color.brandGreen, zarar: Color.brandRed, notr: .rdlMetin)"],
     [r"signal\s*<\s*0\s*\?", r"signal\s*!=\s*0"]),
]
CUZDAN_SART = "let pnlColor: Color = !bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)"
AKT_PIN = "let color: Color = skYonRengi(P1XSymbol.yon(value), kar: Color.brandGreen, zarar: Color.brandRed)"


def tam_satir(t: str, pin: str) -> int:
    """26. denetim B (a'): renk tanımı TAM SATIR — satır başı ve sonu çapalı (yalnız boşluk serbest). Alt dize sayımı
    satırın sonuna eki (`… ).opacity(0)` · `… ) == .clear ? kâr : kâr`) görmüyordu (E1 · E3)."""
    return len(re.findall(r"(?m)^[ \t]*" + re.escape(pin) + r"[ \t]*$", t))

RENK = r"(?:rdlKazancCH|rdlZararCH|brandGreen|brandRed|brandCyan|Color\.green|Color\.red|rdlVeri|rdlZarar)\b"
HAM = re.compile(r"(?:(?<![Yy]on )(?<![Yy]onu )(?:>=|<=|<|>)\s*0(?:\.0)?|isPositive|isNegative|isProfit|isGain|isUp)\s*\?\s*\(?\s*(?:Color)?\.?" + RENK)
H_MUAF = ("SK/Train/", "SKKarne", "SKP14Karnesi", "SKP08Parcalari", "PnLCelebrationOverlay", "SKArenaDuelEkrani.swift",
          "Components/Signal/Probabilities.swift", "NewComponents/Sheets/ApplySignalSheet.swift", "SK/Bilesen/SKPiyasaParcalari.swift",
          "SK/Uyanis/SKUyanisStrikeSahnesi.swift")

ROZET_MUAF = ("NewComponents/Crypto/SimulatedChartWatermark.swift",)
ROZET_SAYI = 9


def oku(rel: str, yasa: dict[str, list[str]]) -> str:
    try:
        return (APP / rel).read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {rel} ({e})")
        return ""


def kod(metin: str) -> str:
    """`//` ve `/* … */` yorumlarını atar (dizeler kalır)."""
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
                return t[i:k + 1]
    return ""


def yasa_y(h: dict[str, str], yasa: dict[str, list[str]]) -> None:
    y = yasa["Y"]
    for ad, sart, yasak in YUZEY:
        t = kod(h[ad])
        for s in sart:
            if s not in t:
                y.append(f"{F[ad]}: renk / işaret basılan değerden değil — eksik: {s[:110]}")
        for d in yasak:
            if re.search(d, t):
                y.append(f"{F[ad]}: ham işaret / sabit renk (yasak desen {d})")
    c = kod(h["cuzdan"])
    if tam_satir(c, CUZDAN_SART) != 2:
        y.append(f"{F['cuzdan']}: uPnL kartı + realize sayfası nötrü `rdlSoluk` + `skYonRengi` tam satır değil ({tam_satir(c, CUZDAN_SART)}/2)")
    if "rdlMetin.opacity(0.5) : (yon" in c:
        y.append(f"{F['cuzdan']}: nötr ton `rdlMetin.opacity(0.5)` (Terminal uPnL `rdlSoluk`)")
    parca = kod(h["parca"])
    if not re.search(r"yon\s*>\s*0\s*\?\s*kar\s*:\s*\(\s*yon\s*<\s*0\s*\?\s*zarar\s*:\s*notr\s*\)", govde(parca, "func skYonRengi(")):
        y.append("skYonRengi: +1 kâr · −1 zarar · 0 nötr değil")
    # 24. denetim şart 2 (tur 16 K1 / K1′ kalıbı): renk yalnız TANIMLI değil, ÇİZİMDE kullanılıyor — metnin zincirinde tek
    # renk ataması, o da tanımlı rengin kendisi (iç / ikinci atama tanımı gölgeler: KM1 · KM2).
    renk_ata = re.compile(r"\.(?:foregroundStyle|foregroundColor|tint)\(")
    ci = govde(kod(h["stats"]), "private func changeItem(")
    if tam_satir(ci, STATS_PIN) != 1:
        y.append(f"{F['stats']}: `changeItem` içinde yüzde rengi tanımı tam satır {tam_satir(ci, STATS_PIN)} (adıyla tam satır 1 olmalı, "
                 f"satır sonuna ek yok: {STATS_PIN[:60]}…)")
    bag = len(re.findall(r"\b(?:let|var)\s+color\b", ci))
    if bag != 1:
        y.append(f"{F['stats']}: `changeItem` içinde {bag} `color` tanımı (tek olmalı; gölge tanım çizimdeki rengi değiştirir)")
    zincir = ci.split("Text(metin)", 1)[1] if "Text(metin)" in ci else ""
    if len(renk_ata.findall(zincir)) != 1 or zincir.count(".foregroundStyle(color)") != 1:
        y.append(f"{F['stats']}: `changeItem` yüzde metninde {len(renk_ata.findall(zincir))} renk ataması "
                 "(yalnız `.foregroundStyle(color)` olmalı; tanımlı renk çizimde kullanılmıyor)")
    # 26. denetim B (a') aynı sınıf: PnL kartı rengi de tam satır (`return … , notr: .rdlMetin)` sonuna ek yok).
    bilgi_pin = "return skYonRengi(P1XSymbol.yon(signal), kar: Color.brandGreen, zarar: Color.brandRed, notr: .rdlMetin)"
    if tam_satir(kod(h["bilgi"]), bilgi_pin) != 1:
        y.append(f"{F['bilgi']}: PnL kartı rengi tam satır {tam_satir(kod(h['bilgi']), bilgi_pin)} (satır sonuna ek yok: {bilgi_pin[:60]}…)")
    pv = govde(kod(h["akt"]), "func PnlValueView(")
    if tam_satir(pv, AKT_PIN) != 1:
        y.append(f"{F['akt']}: PnL çipi rengi tam satır {tam_satir(pv, AKT_PIN)} (satır sonuna ek yok: {AKT_PIN[:60]}…)")
    dal = pv.split("let color: Color = skYonRengi(", 1)[1] if "let color: Color = skYonRengi(" in pv else ""
    if len(renk_ata.findall(dal)) != 1 or dal.count(".foregroundStyle(color)") != 1:
        y.append(f"{F['akt']}: PnL çipi metninde {len(renk_ata.findall(dal))} renk ataması "
                 "(yalnız `.foregroundStyle(color)` olmalı; tanımlı renk çizimde kullanılmıyor)")


def yasa_h(yasa: dict[str, list[str]]) -> int:
    h, tarama = yasa["H"], 0
    for f in sorted(APP.rglob("*.swift")):
        rel = f.relative_to(APP).as_posix()
        if any(p.startswith(".") for p in f.parts):
            continue
        tarama += 1
        if any(m in rel for m in H_MUAF):
            continue
        t = kod(f.read_text(encoding="utf-8", errors="replace"))
        # 24. denetim öneri (a) / DELTA KM5 · KM9: ifade satır sonundan BİRLEŞİK okunur (`HAM`ın `\s*`ı satır kırığını da
        # geçer); çok satırlı ham üçlü (`v < 0⏎ ? brandRed : brandGreen`) tek satırlıyla aynı kırmızı.
        for m in HAM.finditer(t):
            bas = t.rfind("\n", 0, m.start()) + 1
            son = t.find("\n", m.end())
            satir = t[bas:son if son >= 0 else len(t)]
            if rel.endswith("TradesCard.swift") and "isLoss ? Color.brandRed : worn" in satir:
                continue
            no = t.count("\n", 0, m.start()) + 1
            h.append(f"{rel}:{no}: ham işaretten renk — {' '.join(satir.split())[:120]}")
    if tarama < 300:
        yasa["V1"].append(f"süpürme vakumu: {tarama} dosya")
    return tarama


def yasa_k(h: dict[str, str], yasa: dict[str, list[str]]) -> None:
    k = yasa["K"]
    t = kod(h["stats"])
    sart = [
        'changeItem(label: AppLocale.t("coin.stats.change5m"), value: change5m, kalici: true)',
        'changeItem(label: AppLocale.t("coin.stats.change1h"), value: change1h, kalici: degisimKaynaksiz)',
        'changeItem(label: AppLocale.t("coin.stats.change6h"), value: change6h, kalici: true)',
        'changeItem(label: AppLocale.t("coin.stats.change24h"), value: change24h, bekleyenSes: degisim24Bekleniyor, kalici: degisimKaynaksiz)',
        "private var degisimKaynaksiz: Bool { !degisim24Bekleniyor }",
        ".sk24SaatSesi(value == nil && kalici ? ZeroLaw.unknown : metin, bekleniyor: bekleyenSes && value == nil)",
        ".accessibilityLabel(vol5m.map(formatShort) ?? ZeroLaw.unknown)",
        ".accessibilityLabel(netVol.map(formatShort) ?? ZeroLaw.unknown)",
        ".accessibilityLabel(travers24h.map(formatCount) ?? ZeroLaw.unknown)",
    ]
    for s in sart:
        if s not in t:
            k.append(f"{F['stats']}: kalıcı «—» sesli sözü eksik — {s[:110]}")
    for dil in ("en", "tr"):
        if re.search(r'=\s*"[^"]*(BİLİNMİYOR|UNKNOWN)', h[dil]):
            k.append(f"{F[dil]}: «BİLİNMİYOR» / «UNKNOWN» söz tablosunda (YASA-12: kodda kurulur)")


def yasa_z(yasa: dict[str, list[str]]) -> None:
    z, sayi = yasa["Z"], 0
    for f in sorted(APP.rglob("*.swift")):
        rel = f.relative_to(APP).as_posix()
        if any(p.startswith(".") for p in f.parts) or rel in ROZET_MUAF:
            continue
        t = kod(f.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r'Text\(AppLocale\.t\("sim\.badge"\)\)', t):
            sayi += 1
            zincir = []
            for satir in t[m.end():].splitlines()[1:]:
                s = satir.strip()
                if not s.startswith("."):
                    break
                zincir.append(s)
            # Ortak zincir dalın dışındaysa (if/else içinde Text, rol dışarıda) ilk 12 satırı da oku.
            if not zincir:
                zincir = [s.strip() for s in t[m.end():].splitlines()[1:14] if s.strip().startswith(".")]
            no = t[:m.start()].count("\n") + 1
            if ".rdlYazi(.rozet)" not in zincir:
                z.append(f"{rel}:{no}: «SANAL $» mührü rozet rolünde değil (.rdlYazi(.rozet) yok)")
            for s in zincir:
                if s.startswith((".font(", ".tracking(", ".skHarfAraligi(")):
                    z.append(f"{rel}:{no}: mühür zincirinde rol dışı yazı biçimi: {s[:80]}")
    if sayi != ROZET_SAYI:
        z.append(f"«SANAL $» mühür sayısı {sayi} ≠ {ROZET_SAYI} (yeri / sayısı değişmez; değiştiyse gerekçeyle güncelle)")


PROBE = r"""
import SwiftUI
__FUNCS__
let K = Color.green, Z = Color.red, N = Color.gray
var fail = 0
func bak<T: Equatable>(_ ad: String, _ a: T, _ b: T) { if a == b { print("OK S " + ad) } else { print("FAIL S \(ad): \(a) ≠ \(b)"); fail += 1 } }
func y(_ p: Double) -> Color { skYonRengi(SKSayi.yuzdeYonu(p), kar: K, zarar: Z, notr: N) }
// (a) tam 0
bak("yüzde tam 0 nötr", y(0), N)
bak("yüzde tam 0 TR", SKSayi.yuzde(0, dil: .tr), "%0,00")
bak("yüzde tam 0 EN", SKSayi.yuzde(0, dil: .en), "0.00%")
bak("tutar tam 0 yön", SKSanalDolar.yon(0), 0)
// (b) yuvarlanınca 0
bak("-0,004 nötr", y(-0.004), N)
bak("+0,004 nötr", y(0.004), N)
bak("-0,004 TR işaretsiz", SKSayi.yuzde(-0.004, dil: .tr), "%0,00")
bak("+0,004 EN işaretsiz", SKSayi.yuzde(0.004, dil: .en), "0.00%")
bak("-$0,004 cent yönü 0", SKSanalDolar.yon(-0.004), 0)
bak("+$0,004 cent yönü 0", SKSanalDolar.yon(0.004), 0)
bak("fark -0,001 @ 65000 gövde", SKSayi.fark(-0.001, referans: 65000, dil: .en), "$0.00")
bak("fark -0,001 gövde yönü 0", skGovdeYonu(SKSayi.fark(-0.001, referans: 65000, dil: .en)), 0)
bak("fark +0,004 gövde yönü 0 («+$0.00» yok)", skGovdeYonu(SKSayi.fark(0.004, referans: 65000, dil: .tr)), 0)
// (c) yuvarlanınca ±0,01
bak("-0,005 zarar", y(-0.005), Z)
bak("-0,005 TR", SKSayi.yuzde(-0.005, dil: .tr), "-%0,01")
bak("+0,005 kâr", y(0.005), K)
bak("fark -12,5 zarar yönü", skGovdeYonu(SKSayi.fark(-12.5, referans: 65000, dil: .en)), -1)
bak("fark +0,5 @ 101 kâr yönü", skGovdeYonu(SKSayi.fark(0.5, referans: 101, dil: .en)), 1)
// net hacim kısa tutar (CoinStatsCard formatShort biçimi)
bak("kısa -$1,2K zarar", skGovdeYonu("-$1,2K"), -1)
bak("kısa $0 nötr", skGovdeYonu("$0"), 0)
bak("kısa $12.4M kâr", skGovdeYonu("$12.4M"), 1)
bak("— nötr", skGovdeYonu("—"), 0)
// metin yönü (24 sa çipi)
bak("metin %0,00", skMetinYonu(SKSayi.yuzde(-0.001, dil: .tr)), 0)
bak("metin -%0,10", skMetinYonu(SKSayi.yuzde(-0.1, dil: .tr)), -1)
// skYonRengi nötr parametresi (PnLInfoCard büyük değer)
bak("büyük değer nötrü", skYonRengi(0, kar: K, zarar: Z, notr: Color.white), Color.white)
"""
PROBE_SAYI = 25


def yasa_s(h: dict[str, str], yasa: dict[str, list[str]]) -> int:
    s = yasa["S"]
    parca = h["parca"]
    fonk = [govde(parca, "func skYonRengi("), govde(parca, "func skMetinYonu("), govde(parca, "func skGovdeYonu(")]
    if not all(fonk):
        s.append("swiftc: skYonRengi / skMetinYonu / skGovdeYonu gövdesi bulunamadı")
        return 0
    # Varsayılan renkler uygulamanın belirteçleri; probede SwiftUI rengine bağlanır (gövde aynen).
    yr = fonk[0].replace("kar: Color = .rdlVeri, zarar: Color = .rdlZarar, notr: Color = .rdlSoluk",
                         "kar: Color = .green, zarar: Color = .red, notr: Color = .gray")
    if yr == fonk[0]:
        s.append("swiftc: skYonRengi imzası değişti (varsayılan belirteçler bulunamadı)")
        return 0
    try:
        saf = "\n".join((APP / x).read_text(encoding="utf-8") for x in SAF_KAYNAK)
    except OSError as e:
        yasa["V1"].append(f"saf kaynak okunamadı: {e}")
        return 0
    kaynak = PROBE.replace("__FUNCS__", "\n".join([yr, fonk[1], fonk[2]]))
    with tempfile.TemporaryDirectory(prefix="x381-") as t:
        a = Path(t) / "saf.swift"
        b = Path(t) / "main.swift"
        a.write_text(saf, encoding="utf-8")
        b.write_text(kaynak, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(a), str(b), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=600)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                s.append(f"probe derlenmedi: {hata[0][-220:] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    for x in satir:
        if x.startswith("FAIL "):
            s.append(x[5:])
    gelen = len([x for x in satir if x.startswith(("OK ", "FAIL "))])
    if gelen != PROBE_SAYI:
        s.append(f"S vakaları eksik ({gelen}/{PROBE_SAYI}; çıkış {k.returncode})")
    return len([x for x in satir if x.startswith("OK ")])


def bitir(yasa: dict[str, list[str]], n: int) -> int:
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x381_sifir_rengi:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x381_sifir_rengi: Y sıfır görünen değer işaretsiz + nötr (13 yüzey, tek kural skYonRengi) · H ham işaretten renk 0 · "
          f"K CoinStatsCard kalıcı «—» = BİLİNMİYOR / UNKNOWN · Z «SANAL $» {ROZET_SAYI} mühür rozet rolünde · swiftc {n} vaka")
    return 0


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("Y", "H", "S", "K", "Z", "V1")}
    h = {k: oku(v, yasa) for k, v in F.items()}
    if yasa["V1"]:
        return bitir(yasa, 0)
    yasa_y(h, yasa)
    yasa_h(yasa)
    yasa_k(h, yasa)
    yasa_z(yasa)
    n = yasa_s(h, yasa)
    return bitir(yasa, n)


if __name__ == "__main__":
    sys.exit(main())
