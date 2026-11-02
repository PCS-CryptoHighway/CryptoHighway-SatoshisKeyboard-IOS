#!/usr/bin/env python3
"""DÜRÜST 4xx SATIRI NÖBETİ — KUYRUK (P09 pencere bulgusu, orkestra 938ef051, 2026-11-02) · 4xx-satiri-2 ile SK geneli

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Train'de 4xx cevabı `SKTerminalHatasi.sinifla` / `SKTrainHatasi.sinifla` içinde `default → .ulasilamadi`ya düşüyor ve
 ekranda «Could not reach the server.» / «OFFLINE · NOT CONNECTED» yazıyordu (P09 ham sembol: 75 × 400 böyle gösterildi).
 Sunucuya ULAŞILDI; isteği kabul etmedi (KARAR 97: dürüst satır). Düzeltme: 4xx ayrı sınıf `istekReddi` (terminalde
 ayrıca 429 → `sinirli`), satırlar katalogdaki `errors.http.badRequest` (EN/TR var) ve `errors.backend.rateLimited`;
 grafik reddedilen isteği yeniden sormaz; P05 tekrar notu ve P01 önizleme kapısı aynı sınıfı tanır. Kök durum satırı
 (`sk.m3.durum.*`, BÜYÜK HARF rolü) yeni anahtar ister → anahtar gelene dek kapılı (OFFLINE), KUYRUK.
 4xx-satiri-2 (iniş d1 KUYRUK): aynı yalan Train dışındaki 15 sınıflandırıcıda da vardı (BtcFall · LFK · Uyanış ×3 ·
 Örs ×2 · Caravan resmi · Paket · MergeFall · Coin kasa · Piyasa · Seri · Arena · Events) — hepsine `istekReddi` + `sinirli`
 (Server `app.ts` iki kalkanı da 429 döner: her uç alabilir), satır TEK kaynaktan (`SKIstekReddiSatiri`, SKM3KokIskeleti.swift);
 bekleyen kimlikler (deneme · açılış · vuruş) 429'da KALIR (istek işlenmedi); tanınan kodlar yerinde; 401/hesap akışı aynen.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — `enum SKTerminalHatasi` kesilir, probe ile swiftc'de derlenir: 400/403 (bilinmeyen kod)/405/418 →
     `istekReddi` · 429 → `sinirli` · tanınan kodlar (403 ACCOUNT_LINK_REQUIRED · 422 · 404 · 409 · 401 · 503) aynen ·
     5xx · ağ · bilinmeyen → `ulasilamadi`; anahtarlar `errors.http.badRequest` · `errors.backend.rateLimited` · `sk.terminal.hata.ag`.
  K  KAPI — `SKTrainHatasi`: `case istekReddi` + `(400...499, _) → .istekReddi` default'tan hemen önce + satır
     `errors.http.badRequest` · `SKTrainGrafigi.yukle` + `SKFiyatGrafigi` (Terminal, iniş d1 K1) `istekReddi` → `.kalici` (yeniden
     sorulmaz) · P05 `replayNotu` 4xx →
     `istekReddi` + satırı `SKTerminalHatasi.istekReddi` anahtarından · P01 `p01Onizleme` `.istekReddi?` → `.kalici` ·
     kök durum `init(trainHatasi:)` `.istekReddi` dalı yazılı (kapılı) · katalog: iki anahtar EN+TR'de var.
  K2 ROSTER (4xx-satiri-2) — SK'daki HER `static func sinifla(_ e: Error) -> X` KAPALI listededir: SINIFLAYICILAR'daki 17'si
     `case (429, _) → .sinirli` + `case (400...499, _) → .istekReddi` dalını default'tan HEMEN önce yazar (Örs vuruşu
     `switch status` biçimi), enum'u iki case'i taşır, 401 → hesap dalı yerinde, tanınan kodlar (400/402/403 kodlu dallar)
     yerinde; KAPILI'daki kök hâli sınıflandırıcıları (BÜYÜK HARF ailesi) `.offline`a düşmeye devam eder — anahtar gelince
     listeye taşınır. Listede olmayan sınıflandırıcı doğamaz. Satır tek kaynaktan: `SKIstekReddiSatiri` (iki anahtar literal)
     ve her modül `metin`/`metinAnahtari` oradan okur; tüketici süpürmesi (Uyanış `not.metin` · Laser `h.metin` · Streak ·
     BtcFall/MergeFall `bitisHatasiMetni` · Paket `kesin` · LFK/Örs bekleyen kimlik · Arena `yenidenDenenir`) çapalı.
  V1 VAKUM — kaynaklar okunur, kesim bulunur, swiftc koşar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_4xx_satiri_guard.py · Mutasyon: `sk_4xx_satiri_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
from sk_defter_sunum_534_guard import blok  # noqa: E402  (dize/yorum duyarlı Swift kesici)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TERM = UYG / "SK/Terminal/SKTerminalServisi.swift"
TRS = UYG / "SK/Train/SKTrainServisi.swift"
GRF = UYG / "SK/Train/SKTrainGrafigi.swift"
FGR = UYG / "SK/Terminal/SKFiyatGrafigi.swift"
P05 = UYG / "SK/Train/SKP05Parcalari.swift"
P01 = UYG / "SK/Train/Kalip/SKKalipTpSlTur.swift"
ISK = UYG / "SK/Train/SKTrainIskelet.swift"
KOKISK = UYG / "SK/Ekranlar/SKM3KokIskeleti.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
PROBE = next(p for p in (KOK / "tools/numbers/sk_4xx_satiri_probe.swift", BURASI / "sk_4xx_satiri_probe.swift") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "K2", "V1")
ANAHTARLAR = ("errors.http.badRequest", "errors.backend.rateLimited")

# ── K2 · kapalı roster: dönüş tipi → (dosya, dal biçimi) ──────────────────────────────────────────────────────────────
SINIFLAYICILAR: dict[str, tuple[str, str]] = {
    "SKTrainHatasi": ("SK/Train/SKTrainServisi.swift", "tuple"),
    "SKTerminalHatasi": ("SK/Terminal/SKTerminalServisi.swift", "tuple"),
    "SKBtcFallHata": ("SK/BtcFall/SKBtcFallServisi.swift", "tuple"),
    "SKLfkHatasi": ("SK/Lfk/SKLfkService.swift", "tuple"),
    "SKArcadeHatasi": ("SK/Uyanis/SKUyanisArcadeServisi.swift", "tuple"),
    "SKStrikeHatasi": ("SK/Uyanis/SKUyanisStrikeServisi.swift", "tuple"),
    "SKCuzdanHatasi": ("SK/Uyanis/SKUyanisCuzdanServisi.swift", "tuple"),
    "SKOrsDurumu": ("SK/Ors/SKOrsServisi.swift", "tuple"),
    "SKOrsVurusHatasi": ("SK/Ors/SKOrsServisi.swift", "status"),
    "SKResmiAlimHatasi": ("SK/Ekranlar/SKCaravanOfficial.swift", "tuple"),
    "SKPaketHatasi": ("SK/Paket/SKPaketServisi.swift", "tuple"),
    "SKMfHata": ("SK/MergeFall/SKMergeFallServisi.swift", "tuple"),
    "SKKasaHatasi": ("SK/Coin/SKCoinServisi.swift", "tuple"),
    "SKPiyasaHatasi": ("SK/Servis/SKPiyasaServisi.swift", "tuple"),
    "SKSeriTalepHatasi": ("SK/Servis/SKIlerlemeServisi.swift", "tuple"),
    "SKArenaHatasi": ("SK/Arena/SKArenaService.swift", "tuple"),
    "SKEventHatasi": ("SK/Servis/SKEventServisi.swift", "tuple"),
}
# Kök hâli ailesi (BÜYÜK HARF `sk.m3.durum.*`; cümle anahtarı yok): `sk.m3.durum.istekReddi` gelene dek `.offline` —
# kapılı, `SKTrainIskelet.init(trainHatasi:)` emsali. Anahtar gelince SINIFLAYICILAR'a taşınır (KUYRUK «4xx-satiri-3»).
KAPILI: dict[str, str] = {
    "SKKesimKayitHali": "SK/Servis/SKKesimKayitlariServisi.swift",
    "SKTahtaHali": "SK/Servis/SKKulvarTahtasiServisi.swift",
}
DAL = {
    "tuple": re.compile(r"case \(429, _\): return \.sinirli\n[ \t]*case \(400\.\.\.499, _\): return \.istekReddi\n[ \t]*default: return \.(ulasilamadi|offline)\n"),
    "status": re.compile(r"case 429: return \.sinirli\n[ \t]*case 400\.\.\.499: return \.istekReddi\n[ \t]*default: return \.ulasilamadi\n"),
}
HESAP = re.compile(r"case [^\n]*\b401\b[^\n]*: return \.hesap\w*")
# Tanınan kodlar yerinde (4xx dalı onları yutamaz): sınıflandırıcı → gövdesinde kalması gereken satır.
TANINAN: dict[str, tuple[str, ...]] = {
    "SKTerminalHatasi": ('case (403, "ACCOUNT_LINK_REQUIRED"): return .hesapBagla',),
    "SKBtcFallHata": ("case (400, _): return .bicim",),
    "SKLfkHatasi": ('case (402, "NO_GOLD"):', 'case (400, "INVALID_ATTEMPT_ID"): return .denemeGecersiz'),
    "SKCuzdanHatasi": ('case (403, "PROVIDER_PROOF_REQUIRED"), (403, "EMAIL_PROOF_REQUIRED"): return .kanitYok',),
    "SKOrsVurusHatasi": ("case 402: return .engel(", "case 400: return .engel(kod)"),
    "SKResmiAlimHatasi": ('case (_, "INVALID_QUANTITY"): return .adetGecersiz',),
    "SKPaketHatasi": ('case (400, "GIFT_PACK_COSMETIC_ONLY"): return .hediyeYalnizKozmetik',),
    "SKKasaHatasi": ("case (400, _): return .adetBicimsiz",),
    "SKPiyasaHatasi": ('case (400, "TICKER_INVALID"): return .tickerGecersiz', 'case (403, "NOT_CREATOR"): return .kurucuDegil'),
    "SKArenaHatasi": ('case (402, _), (409, "NO_FUNDS"): return .bakiyeYok',),
}
# Satır tek kaynaktan + tüketici süpürmesi: (dosya, parça, adet, neden).
SATIRLAR: tuple[tuple[str, str, int, str], ...] = (
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let anahtar = "errors.http.badRequest"', 1, "`SKIstekReddiSatiri.anahtar` `errors.http.badRequest` değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let sinirliAnahtar = "errors.backend.rateLimited"', 1, "`SKIstekReddiSatiri.sinirliAnahtar` `errors.backend.rateLimited` değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static var metin: String { AppLocale.t(anahtar, value: "Invalid request") }', 1, "`SKIstekReddiSatiri.metin` tek kaynak değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static var sinirliMetin: String { AppLocale.t(sinirliAnahtar, value: "Too many attempts. Give it a minute and try again.") }', 1, "`SKIstekReddiSatiri.sinirliMetin` tek kaynak değil"),
    ("SK/Lfk/SKLfkService.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "LFK `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Lfk/SKLfkService.swift", "case .sinirli: return SKIstekReddiSatiri.sinirliMetin", 1, "LFK `sinirli` satırı tek kaynaktan değil"),
    ("SK/Uyanis/SKUyanisArcadeServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Arcade `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Uyanis/SKUyanisStrikeServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Strike `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Uyanis/SKUyanisCuzdanServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Cüzdan `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Ors/SKOrsServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.anahtar", 2, "Örs durum + vuruş `istekReddi` anahtarı tek kaynaktan değil (2 yer)"),
    ("SK/Ors/SKOrsServisi.swift", "case .ulasilamadi, .kapali, .hesapGerekli, .sinirli, .istekReddi: return AppLocale.t(metinAnahtari)", 1, "Örs vuruş `metin` yeni sınıfları Localizable'dan okumuyor"),
    ("SK/Ekranlar/SKCaravanOfficial.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Caravan resmi `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Paket/SKPaketServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Paket `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Paket/SKPaketServisi.swift", "var kesin: Bool { self != .ulasilamadi && self != .sinirli }", 1, "Paket 429'da açılış kimliğini düşürüyor (istek işlenmedi; kimlik kalmalı)"),
    ("SK/Coin/SKCoinServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Coin kasa `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Servis/SKPiyasaServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Piyasa `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Servis/SKEventServisi.swift", 'case .istekReddi:  return (SKIstekReddiSatiri.anahtar, "Invalid request")', 1, "Events `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Arena/SKArenaService.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Arena `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Arena/SKArenaService.swift", "var yenidenDenenir: Bool { self == .macMesgul || self == .ulasilamadi || self == .fiyatYok || self == .sinirli }", 1, "Arena 429 «yeniden denenir» değil"),
    ("SK/Ekranlar/SKStreakKoku.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Streak ödül satırı `istekReddi`yi tek kaynaktan okumuyor"),
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", "case .istekReddi?: return SKIstekReddiSatiri.metin", 2, "BtcFall başlangıç + bitiş satırı `istekReddi`yi tek kaynaktan okumuyor (2 yer)"),
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", "SKYuzeyDurumu(metin: bitisHatasiMetni(oyun.bitisHatasi), renk: .rdlZarar)", 1, "BtcFall gönderilemeyen bitiş satırı `bitisHatasiMetni`den değil (4xx OFFLINE olur)"),
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", "|| oyun.bitisHatasi == .sinirli {", 1, "BtcFall 429'da SEND AGAIN yok"),
    ("SK/MergeFall/SKMergeFallKatmanlari.swift", "case .istekReddi?: return SKIstekReddiSatiri.metin", 2, "MergeFall başlangıç + bitiş satırı `istekReddi`yi tek kaynaktan okumuyor (2 yer)"),
    ("SK/MergeFall/SKMergeFallKatmanlari.swift", "SKYuzeyDurumu(metin: bitisHatasiMetni(oyun.bitisHatasi), renk: .rdlZarar)", 1, "MergeFall gönderilemeyen bitiş satırı `bitisHatasiMetni`den değil"),
    ("SK/Uyanis/SKUyanisBaglantiSahnesi.swift", "Text(verbatim: not.metin)", 2, "Uyanış bağlantı sahnesi satırı `metin`den değil (Localizable anahtarı tablodan çözülemez)"),
    ("SK/Uyanis/SKUyanisStrike.swift", "Text(verbatim: not.metin)", 1, "Uyanış strike satırı `metin`den değil"),
    ("SK/Uyanis/SKUyanisStrikeSahnesi.swift", 'Text(verbatim: not == .fiyatYok ? SKUyanisMetin.t("uyanis.strike.kapanmadi") : not.metin)', 1, "Uyanış strike sahnesi satırı `metin`den değil"),
    ("SK/Lfk/SKLaserEkrani.swift", '? SKLfkMetin.t("laser.unsent") : h.metin, renk: .rdlAmber)', 1, "Laser gönderilemeyen koşu satırı `h.metin`den değil"),
    ("SK/Lfk/SKLaserEkrani.swift", "if h == .ulasilamadi || h == .hesapGerekli || h == .modulKapali || h == .sinirli {", 1, "Laser 429'da yeniden gönder tuşu yok"),
    ("SK/Lfk/SKLfkViewModel.swift", "if h != .ulasilamadi, h != .sinirli { bekleyenDeneme = nil }", 1, "LFK 429'da deneme kimliğini düşürüyor (istek işlenmedi; kimlik kalmalı)"),
    ("SK/Ors/SKOrsServisi.swift", "if h != .ulasilamadi, h != .sinirli { bekleyenVurus = nil }", 1, "Örs 429'da strikeId'yi düşürüyor (istek işlenmedi; kimlik kalmalı)"),
)
YASAK = (
    ("SK/Uyanis", "SKUyanisMetin.t(not.metinAnahtari)", "Uyanış tüketicisi anahtarı modül tablosundan çözüyor (Localizable anahtarı ham döner)"),
)


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def yorumsuz(k: str) -> str:
    return re.sub(r"//[^\n]*", "", k)


def probe(yasa: dict[str, list[str]]) -> int:
    kesim = blok(oku(TERM), "enum SKTerminalHatasi: Error, Equatable {")
    if not kesim:
        yasa["V1"].append("kesim yok: `enum SKTerminalHatasi` (SKTerminalServisi.swift)")
        return 0
    kaynak = "import Foundation\n\n" + kesim + "\n"
    ozet = hashlib.sha256(kaynak.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-4xx-satiri-{ozet}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-4xx-satiri-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kaynak, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), str(PROBE), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return 0
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
            onbellek.write_text(f"{kos.returncode}\n{kos.stdout}", encoding="utf-8")
    satirlar = onbellek.read_text(encoding="utf-8").splitlines()
    kod = int(satirlar[0]) if satirlar and satirlar[0].strip().lstrip("-").isdigit() else 1
    if kod != 0:
        for s in satirlar[1:]:
            if s.startswith("🔴"):
                yasa["D"].append(s[2:].strip())
        if not yasa["D"]:
            yasa["D"].append("probe kırmızı, satır yok")
    return sum(1 for s in satirlar[1:] if s.startswith("✅"))


def kapi(yasa: dict[str, list[str]]) -> None:
    trs, grf, fgr, p05, p01, isk, term = (yorumsuz(oku(p)) for p in (TRS, GRF, FGR, P05, P01, ISK, TERM))
    if not all((trs, grf, fgr, p05, p01, isk, term)):
        yasa["V1"].append("kaynak okunamadı")
        return
    for parca, neden in (
        ("    case istekReddi\n", "SKTrainHatasi `istekReddi` sınıfı yok"),
        ("        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n        default: return .ulasilamadi\n",
         "SKTrainHatasi 4xx `istekReddi`ye değil «ulaşılamadı»ya düşüyor (ya da sırası bozuk)"),
        ('        case .istekReddi:    return ("errors.http.badRequest", "Invalid request")\n', "SKTrainHatasi `istekReddi` satırı `errors.http.badRequest` değil"),
    ):
        if parca not in trs:
            yasa["K"].append(neden)
    if "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata" not in grf:
        yasa["K"].append("SKTrainGrafigi reddedilen isteği (4xx) yeniden soruyor (`.kalici` değil)")
    if "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata" not in fgr:
        yasa["K"].append("SKFiyatGrafigi (Terminal) reddedilen isteği (4xx) yeniden soruyor (iniş d1 K1)")
    for parca, neden in (
        ("enum ReplayNotu: Equatable { case mumYok, sinirli, istekReddi, ulasilamadi }", "P05 ReplayNotu `sinirli`/`istekReddi` taşımıyor"),
        ("            if durum == 429 { return .sinirli }\n            return (400...499).contains(durum) ? .istekReddi : .ulasilamadi\n", "P05 replayNotu 429 → sinirli / 4xx → istekReddi değil"),
        ("        case .istekReddi: return SKTerminalHatasi.istekReddi.metinAnahtari\n", "P05 tekrar notu satırı `istekReddi` anahtarından değil"),
        ("                                                : AppLocale.t(tekrarNotu.metinAnahtari), renk: .rdlSoluk)", "P05 tekrar notu satırı tek kaynaktan (`ReplayNotu.metinAnahtari`) değil"),
    ):
        if parca not in p05:
            yasa["K"].append(neden)
    if "case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?, .istekReddi?: return .kalici" not in p01:
        yasa["K"].append("P01 önizleme kapısı `istekReddi`yi «çevrimdışı» sayıyor")
    if "        case .istekReddi: self = .offline\n" not in isk:
        yasa["K"].append("kök durum `init(trainHatasi:)` `istekReddi` dalını yazmıyor (kapılı dal; anahtar gelince `sk.m3.durum.istekReddi`)")
    en, tr = oku(EN), oku(TR)
    for a in ANAHTARLAR:
        if f'"{a}" = ' not in en or f'"{a}" = ' not in tr:
            yasa["K"].append(f"katalog anahtarı EN+TR'de yok: {a}")


def roster(yasa: dict[str, list[str]]) -> int:
    """K2 — SK'daki her `sinifla` kapalı listede; listedekiler 4xx dalını, enum case'lerini, hesap dalını, tanınan kodları yazar."""
    imza = re.compile(r"^[ \t]*static func sinifla\(_ e: Error\) -> (\w+) \{", re.M)
    bulunan: dict[str, str] = {}
    kaynaklar: dict[str, str] = {}
    for p in sorted((UYG / "SK").rglob("*.swift")):
        k = oku(p)
        rel = str(p.relative_to(UYG))
        kaynaklar[rel] = k
        for m in imza.finditer(yorumsuz(k)):
            ad = m.group(1)
            if ad in bulunan:
                yasa["K2"].append(f"sınıflandırıcı iki yerde: {ad} ({bulunan[ad]} · {rel})")
            bulunan[ad] = rel
    if not bulunan:
        yasa["V1"].append("SK altında hiç `sinifla` bulunamadı (kaynak okunamadı?)")
        return 0
    beklenen = {ad: d for ad, (d, _) in SINIFLAYICILAR.items()} | KAPILI
    for ad, rel in sorted(bulunan.items()):
        if ad not in beklenen:
            yasa["K2"].append(f"sınıflandırıcı kapalı listede yok: {ad} ({rel}) — 4xx dalı yazılıp SINIFLAYICILAR'a ya da gerekçeyle KAPILI'ya girer")
        elif beklenen[ad] != rel:
            yasa["K2"].append(f"sınıflandırıcı taşınmış: {ad} listede {beklenen[ad]}, kaynakta {rel}")
    for ad, rel in sorted(beklenen.items()):
        if ad not in bulunan:
            yasa["K2"].append(f"listede var, kaynakta yok: {ad} ({rel})")
    for ad, (rel, bicim) in SINIFLAYICILAR.items():
        k = kaynaklar.get(rel, "")
        if not k or ad not in bulunan:
            continue
        govde = blok(k, f"static func sinifla(_ e: Error) -> {ad} {{")
        if not govde:
            yasa["K2"].append(f"{ad}: sinifla gövdesi kesilemedi ({rel})")
            continue
        g = yorumsuz(govde)
        if not DAL[bicim].search(g):
            yasa["K2"].append(f"{ad}: 4xx dalı yok ya da default'tan hemen önce değil (429 → sinirli · 400...499 → istekReddi) — {rel}")
        if not HESAP.search(g):
            yasa["K2"].append(f"{ad}: 401 → hesap dalı kayıp ({rel})")
        for t in TANINAN.get(ad, ()):
            if t not in govde:
                yasa["K2"].append(f"{ad}: tanınan kod dalı yerinde değil: `{t}` ({rel})")
        satir = re.search(r"^[ \t]*enum " + ad + r"\b[^\n]*\{[ \t]*$", k, re.M)
        enum_govde = blok(k, satir.group(0)) if satir else None
        if not enum_govde:
            yasa["K2"].append(f"{ad}: enum gövdesi kesilemedi ({rel})")
            continue
        eg = yorumsuz(enum_govde)
        for c in ("istekReddi", "sinirli"):
            if not re.search(r"^[ \t]*case " + c + r"\b", eg, re.M):
                yasa["K2"].append(f"{ad}: `case {c}` yok ({rel})")
    for ad, rel in KAPILI.items():
        k = kaynaklar.get(rel, "")
        govde = blok(k, f"static func sinifla(_ e: Error) -> {ad} {{") if k else None
        if not govde:
            continue
        if "return .offline" not in govde:
            yasa["K2"].append(f"{ad}: kapılı sınıflandırıcı `.offline`a düşmüyor — anahtar geldiyse SINIFLAYICILAR'a taşınır ({rel})")
        if "istekReddi" in govde:
            yasa["K2"].append(f"{ad}: kapılı listede ama `istekReddi` yazıyor — SINIFLAYICILAR'a taşınır ({rel})")
    for rel, parca, adet, neden in SATIRLAR:
        n = kaynaklar.get(rel, "").count(parca)
        if n != adet:
            yasa["K2"].append(f"{neden} ({rel}: {n}/{adet})")
    for klasor, parca, neden in YASAK:
        for rel, k in kaynaklar.items():
            if rel.startswith(klasor) and parca in yorumsuz(k):
                yasa["K2"].append(f"{neden} ({rel})")
    return len(SINIFLAYICILAR)


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    vaka = probe(yasa)
    kapi(yasa)
    siniflayici = roster(yasa)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_4xx_satiri_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_4xx_satiri_guard — {len(kirmizi)} ihlal")
        return 1
    print(f"✅ sk_4xx_satiri_guard — {vaka} vaka (4xx → istekReddi · 429 → sinirli · 5xx/ağ → ulaşılamadı) · Train/grafik/P05/P01/kök çapalı · "
          f"roster {siniflayici} sınıflandırıcı + {len(KAPILI)} kapılı · satır tek kaynak + {len(SATIRLAR)} tüketici çapası · katalog EN+TR (D K K2 V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
