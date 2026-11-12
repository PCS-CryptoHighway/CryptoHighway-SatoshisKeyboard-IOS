#!/usr/bin/env python3
"""DÜRÜST 4xx SATIRI NÖBETİ — KUYRUK (P09 pencere bulgusu, orkestra 938ef051, 2026-11-02) · 4xx-satiri-2 SK geneli · 4xx-satiri-3 kök

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Train'de 4xx cevabı `SKTerminalHatasi.sinifla` / `SKTrainHatasi.sinifla` içinde `default → .ulasilamadi`ya düşüyor ve
 ekranda «Could not reach the server.» / «OFFLINE · NOT CONNECTED» yazıyordu (P09 ham sembol: 75 × 400 böyle gösterildi).
 Sunucuya ULAŞILDI; isteği kabul etmedi (KARAR 97: dürüst satır). Düzeltme: 4xx ayrı sınıf `istekReddi` (terminalde
 ayrıca 429 → `sinirli`), satırlar katalogdaki `errors.http.badRequest` (EN/TR var) ve `errors.backend.rateLimited`;
 grafik reddedilen isteği yeniden sormaz; P05 tekrar notu ve P01 önizleme kapısı aynı sınıfı tanır.
 4xx-satiri-2 (iniş d1 KUYRUK): aynı yalan Train dışındaki 15 sınıflandırıcıda da vardı (BtcFall · LFK · Uyanış ×3 ·
 Örs ×2 · Caravan resmi · Paket · MergeFall · Coin kasa · Piyasa · Seri · Arena · Events) — hepsine `istekReddi` + `sinirli`
 (Server `app.ts` iki kalkanı da 429 döner: her uç alabilir), satır TEK kaynaktan (`SKIstekReddiSatiri`, SKM3KokIskeleti.swift);
 bekleyen kimlikler (deneme · açılış · vuruş · caravan anahtarı) 429'da KALIR (istek işlenmedi); tanınan kodlar yerinde.
 4xx-satiri-3 (iniş d1 Z1 + Onay 212): kök hâli ailesi (BÜYÜK HARF `sk.m3.durum.*`) anahtarını aldı — `sk.m3.durum.istekReddi`
 «REQUEST NOT ACCEPTED» / «İSTEK KABUL EDİLMEDİ» ve Piyasa ailesi `sk.m3.piyasa.hata.istekReddi» «REQUEST · NOT ACCEPTED» (M3-sebep, Onay 230: cümle biçimi «Request not accepted.»).
 Kapılı dallar açıldı: `SKM3KokDurumu.istekReddi` (tek kaynak), Train kökü `init(trainHatasi:)`, kök yoklaması
 `SKM3KokSiniflama.durum`, `SKKesimKayitHali` · `SKTahtaHali` (if zinciri), roster dışı `SKPiyasaDurumu.hatadan` ve
 `SKIlerlemeServisi.oku`. Kök ailesinde 429 da `istekReddi`ye katlanırdı (ayrı BÜYÜK HARF satırı yoktu).
 sk-m3-sinirli (Onay 213 notu, 2026-11-05): kök ailesinde 429 ayrı hâl `.sinirli` (`SKM3KokDurumu` · `birlestir` ·
 `SKKesimKayitHali` · `SKTahtaHali` · `SKIlerlemeHali` · `SKPiyasaDurumu` · Train kökü); satır TEK kaynaktan
 (`SKM3KokDurumu.sinirli.metin`) ve KAPILI: `sk.m3.durum.sinirli` (Server→iOS `sk.*`, Onay 218) katalogda yoksa ret satırı.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — `enum SKTerminalHatasi` kesilir, probe ile swiftc'de derlenir: 400/403 (bilinmeyen kod)/405/418 →
     `istekReddi` · 429 → `sinirli` · tanınan kodlar (403 ACCOUNT_LINK_REQUIRED · 422 · 404 · 409 · 401 · 503) aynen ·
     5xx · ağ · bilinmeyen → `ulasilamadi`; anahtarlar `errors.http.badRequest` · `errors.backend.rateLimited` · `sk.terminal.hata.ag`.
  K  KAPI — `SKTrainHatasi`: `case istekReddi` + `(400...499, _) → .istekReddi` default'tan hemen önce + satır
     `errors.http.badRequest` · `SKTrainGrafigi.yukle` + `SKFiyatGrafigi` (Terminal, iniş d1 K1) `istekReddi` → `.kalici` (yeniden
     sorulmaz) · P05 `replayNotu` 4xx → `istekReddi` + satırı `SKTerminalHatasi.istekReddi` anahtarından · P01 `p01Onizleme`
     `.istekReddi?` → `.kalici` · kök durum `init(trainHatasi:)` `.istekReddi → .istekReddi` · `.sinirli → .sinirli` (sk-m3-sinirli) · katalog: dört anahtar EN+TR'de var.
  K2 ROSTER — SK'daki HER `static func sinifla(_ e: Error) -> X` KAPALI listededir (19): tuple biçimi `case (429, _) → .sinirli` +
     `case (400...499, _) → .istekReddi` default'tan HEMEN önce (Örs vuruşu `switch status`), if zinciri biçimi (kök hâlleri)
     `(400...499).contains(status) { return .istekReddi }` `return .offline`dan hemen önce; enum `istekReddi` (tuple/status ayrıca
     `sinirli`), 401 → hesap dalı yerinde, tanınan kodlar yerinde. Listede olmayan sınıflandırıcı doğamaz. Roster DIŞI kök yolları
     (kök yoklaması · Piyasa kökü `hatadan` · İlerleme `oku` · Train kökü) imza bağımsız çapalı. Satır tek kaynaktan
     (`SKIstekReddiSatiri` anahtar + EN yedek; kök `SKM3KokDurumu.istekReddi.metin`), tüketici süpürmesi çapalı.
  D2 DAVRANIŞ (kök, iniş d1 D1) — `enum SKM3KokDurumu` + `SKM3KokSiniflama.birlestir` kesilir, `sk_4xx_satiri_kok_probe.swift`
     ile derlenir: dokuz M3 kökü `yokla()` → `birlestir`den geçer; `[.istekReddi] → istekReddi`, `[.istekReddi, .kapali] →
     istekReddi` (Invite & Gift), hesap/boş/açık reddin önünde, hepsi 404 → kapalı, `[]` → offline; kök satırı yedeği.
     sk-m3-sinirli: `[.sinirli] → sinirli`, ret sınırın önünde, hesap/boş/açık sınırın önünde; kapı kapalı → ret satırı,
     kapı açık → katalog satırı (EN yedek yok). d1 Z2: gerçek `SKM3KokSiniflama.durum` + `hesapIster` kesilir — 429 →
     sinirli · 400/422 → istekReddi · 404 → kapalı · 401/409/403 hesap kodu → hesap · 5xx/ağ → offline · 200 kayıtsız → boş.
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
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
PROBE = next(p for p in (KOK / "tools/numbers/sk_4xx_satiri_probe.swift", BURASI / "sk_4xx_satiri_probe.swift") if p.is_file())
PROBE_KOK = next(p for p in (KOK / "tools/numbers/sk_4xx_satiri_kok_probe.swift", BURASI / "sk_4xx_satiri_kok_probe.swift") if p.is_file())
KOKISK = UYG / "SK/Ekranlar/SKM3KokIskeleti.swift"
YOKLAMA = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
APPLOCALE = UYG / "Utils/AppLocale.swift"
# d1 Z3: `sinirli` kapısının dayandığı `AppLocale.t(_:)` sözleşmesi — yedeksiz çözüm (bulunamayan anahtar → anahtarın
# kendisi). Foundation tarafı kök sondasında gerçek `Bundle` ile ölçülür; burada iOS sarmalı çapalı.
APPLOCALE_T = ("    static func t(_ key: String) -> String {\n"
               "        bundle(for: code).localizedString(forKey: key, value: nil, table: nil)\n    }\n")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "D2", "K", "K2", "V1")
ANAHTARLAR = ("errors.http.badRequest", "errors.backend.rateLimited", "sk.m3.durum.istekReddi", "sk.m3.piyasa.hata.istekReddi")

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
    # Kök hâli ailesi (4xx-satiri-3 · sk-m3-sinirli): if zinciri; 429 → `sinirli` (satır kapılı), öteki 4xx → `istekReddi`.
    "SKKesimKayitHali": ("SK/Servis/SKKesimKayitlariServisi.swift", "ifchain"),
    "SKTahtaHali": ("SK/Servis/SKKulvarTahtasiServisi.swift", "ifchain"),
}
# Kapılı (anahtar bekleyen) sınıflandırıcı kalmadı (4xx-satiri-3). Mekanizma durur: yeni bir kök ailesi anahtar beklerse
# buraya gerekçeyle girer, `.offline`a düştüğü ve `istekReddi` yazmadığı denetlenir.
KAPILI: dict[str, str] = {}
DAL = {
    "tuple": re.compile(r"case \(429, _\): return \.sinirli\n[ \t]*case \(400\.\.\.499, _\): return \.istekReddi\n[ \t]*default: return \.(ulasilamadi|offline)\n"),
    "status": re.compile(r"case 429: return \.sinirli\n[ \t]*case 400\.\.\.499: return \.istekReddi\n[ \t]*default: return \.ulasilamadi\n"),
    "ifchain": re.compile(r"if case APIError\.server\(let status, _\) = e, status == 429 \{ return \.sinirli \}\n(?:[ \t]*(?://[^\n]*)?\n)?"
                          r"[ \t]*if case APIError\.server\(let status, _\) = e, \(400\.\.\.499\)\.contains\(status\) \{ return \.istekReddi \}\n[ \t]*return \.offline\n"),
}
HESAP = {
    "tuple": re.compile(r"case [^\n]*\b401\b[^\n]*: return \.hesap\w*"),
    "status": re.compile(r"case [^\n]*\b401\b[^\n]*: return \.hesap\w*"),
    "ifchain": re.compile(r"hesapIster\(e\) \{ return \.hesap \}"),
}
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
    "SKKesimKayitHali": ("status == 404 { return .kapali }",),
    "SKTahtaHali": ('backendCode == "LANE_NOT_INSTALLED" { return .kurulmamis }', "return .kapali"),
}
# Satır tek kaynaktan + tüketici süpürmesi: (dosya, parça, adet, neden).
SATIRLAR: tuple[tuple[str, str, int, str], ...] = (
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let anahtar = "errors.http.badRequest"', 1, "`SKIstekReddiSatiri.anahtar` `errors.http.badRequest` değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let sinirliAnahtar = "errors.backend.rateLimited"', 1, "`SKIstekReddiSatiri.sinirliAnahtar` `errors.backend.rateLimited` değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let enYedek = "Invalid request"', 1, "`SKIstekReddiSatiri.enYedek` tek EN yedeği değil (Z7)"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let sinirliEnYedek = "Too many attempts. Give it a minute and try again."', 1, "`SKIstekReddiSatiri.sinirliEnYedek` tek EN yedeği değil (Z7)"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", "static var metin: String { AppLocale.t(anahtar, value: enYedek) }", 1, "`SKIstekReddiSatiri.metin` tek kaynak değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", "static var sinirliMetin: String { AppLocale.t(sinirliAnahtar, value: sinirliEnYedek) }", 1, "`SKIstekReddiSatiri.sinirliMetin` tek kaynak değil"),
    ("SK/Lfk/SKLfkService.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "LFK `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Lfk/SKLfkService.swift", "case .sinirli: return SKIstekReddiSatiri.sinirliMetin", 1, "LFK `sinirli` satırı tek kaynaktan değil"),
    ("SK/Uyanis/SKUyanisArcadeServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Arcade `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Uyanis/SKUyanisStrikeServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Strike `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Uyanis/SKUyanisCuzdanServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Cüzdan `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Ors/SKOrsServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.anahtar", 2, "Örs durum + vuruş `istekReddi` anahtarı tek kaynaktan değil (2 yer)"),
    ("SK/Ors/SKOrsServisi.swift", "case .ulasilamadi, .kapali, .hesapGerekli, .sinirli, .istekReddi: return AppLocale.t(metinAnahtari)", 1, "Örs vuruş `metin` yeni sınıfları Localizable'dan okumuyor"),
    ("SK/Ekranlar/SKCaravanOfficial.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Caravan resmi `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Ekranlar/SKCaravanOfficial.swift", "servis.alimHatasi == .ulasilamadi || servis.alimHatasi == .sinirli {", 1, "Caravan 429'da alım anahtarını tutmuyor (Z2; istek işlenmedi, kimlik kalmalı)"),
    ("SK/Paket/SKPaketServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Paket `istekReddi` satırı tek kaynaktan değil"),
    ("SK/Paket/SKPaketServisi.swift", "var kesin: Bool { self != .ulasilamadi && self != .sinirli }", 1, "Paket 429'da açılış kimliğini düşürüyor (istek işlenmedi; kimlik kalmalı)"),
    ("SK/Coin/SKCoinServisi.swift", "case .istekReddi: return SKIstekReddiSatiri.metin", 1, "Coin kasa `istekReddi` satırı tek kaynaktan değil"),
    # M3-sebep (Onay 230): Piyasa ailesi cümle biçimine döndü; yasa aynı — satır Piyasa ailesinin KENDİ anahtarından.
    ("SK/Servis/SKPiyasaServisi.swift", 'case .istekReddi: return AppLocale.t("sk.m3.piyasa.hata.istekReddi", value: "Request not accepted.")', 1, "Piyasa `istekReddi` satırı Piyasa ailesinin anahtarından değil (D5 · Onay 212 → 230)"),
    ("SK/Servis/SKPiyasaServisi.swift", "case .sinirli: return SKIstekReddiSatiri.sinirliMetin", 1, "Piyasa `sinirli` satırı tek kaynaktan değil"),
    ("SK/Servis/SKEventServisi.swift", "case .istekReddi:  return (SKIstekReddiSatiri.anahtar, SKIstekReddiSatiri.enYedek)", 1, "Events `istekReddi` satırı/yedeği tek kaynaktan değil (Z7)"),
    ("SK/Servis/SKEventServisi.swift", "case .sinirli:     return (SKIstekReddiSatiri.sinirliAnahtar, SKIstekReddiSatiri.sinirliEnYedek)", 1, "Events `sinirli` satırı/yedeği tek kaynaktan değil (Z7)"),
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
# Kök hâli ailesi + roster dışı yollar (imza bağımsız; 4xx-satiri-3): (dosya, parça, adet, neden).
KOK_SATIRLAR: tuple[tuple[str, str, int, str], ...] = (
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'case .istekReddi: return AppLocale.t("sk.m3.durum.istekReddi", value: "REQUEST NOT ACCEPTED")', 1, "kök hâli `SKM3KokDurumu.istekReddi` satırı `sk.m3.durum.istekReddi` değil"),
    ("SK/Train/SKTrainIskelet.swift", "        case .istekReddi: self = .istekReddi\n", 1, "Train kökü `init(trainHatasi:)` reddedilen isteği OFFLINE sayıyor (kapı açıldı: `.istekReddi`)"),
    ("SK/Train/SKTrainIskelet.swift", "        case .sinirli: self = .sinirli\n", 1, "Train kökü 429'u ayrı `.sinirli` hâline çevirmiyor (sk-m3-sinirli)"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift", "        case .failure(APIError.server(let status, _)) where status == 429: return .sinirli\n", 1, "kök yoklaması `SKM3KokSiniflama.durum` 429'u ayrı `.sinirli` hâline çevirmiyor (sk-m3-sinirli)"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift", "        case .failure(APIError.server(let status, _)) where (400...499).contains(status): return .istekReddi\n        case .failure: return .offline\n", 1, "kök yoklaması `SKM3KokSiniflama.durum` 4xx'i OFFLINE'a düşürüyor (ya da dal `.failure`dan hemen önce değil)"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift", "        if parcalar.contains(.hesap) { return .hesap }\n        if parcalar.contains(.istekReddi) { return .istekReddi }\n        if parcalar.contains(.sinirli) { return .sinirli }\n        if !parcalar.isEmpty && parcalar.allSatisfy({ $0 == .kapali }) { return .kapali }\n", 1, "`birlestir` reddi tanımıyor ya da sırası bozuk (hesap → ret → kapalı; iniş d1 D1 — dokuz M3 kökü OFFLINE kalır)"),
    ("SK/Bilesen/SKPiyasaParcalari.swift", "        case .istekReddi: return .istekReddi\n        case .sinirli: return .sinirli\n        default: return .offline\n", 1, "Piyasa kökü `SKPiyasaDurumu.hatadan` 4xx'i OFFLINE'a düşürüyor ya da 429'u rete katlıyor (Z1 · sk-m3-sinirli)"),
    ("SK/Bilesen/SKPiyasaParcalari.swift", "case .istekReddi: return SKM3KokDurumu.istekReddi.metin", 1, "Piyasa kökü `satir` `istekReddi`yi kök satırından okumuyor"),
    ("SK/Servis/SKIlerlemeServisi.swift", "        } catch APIError.server(let status, _) where (400...499).contains(status) {\n", 1, "İlerleme `oku` 4xx'i OFFLINE'a düşürüyor (Z1)"),
    ("SK/Servis/SKIlerlemeServisi.swift", "            return .istekReddi\n        } catch {\n", 1, "İlerleme `oku` 4xx dalı genel catch'ten hemen önce değil"),
    ("SK/Servis/SKIlerlemeServisi.swift", "        } catch APIError.server(let status, _) where status == 429 {\n", 1, "İlerleme `oku` 429'u ayrı `.sinirli` hâline çevirmiyor (sk-m3-sinirli)"),
    ("SK/Ekranlar/SKStreakKoku.swift", "case .istekReddi: return .istekReddi", 1, "Streak kökü `durumSatiri` `istekReddi` hâlini kök satırına çevirmiyor"),
    ("SK/Servis/SKKesimKayitlariServisi.swift", "case .istekReddi: return SKM3KokDurumu.istekReddi.metin", 1, "Kesim kayıtları `istekReddi` satırı kök satırından değil"),
    ("SK/Servis/SKKulvarTahtasiServisi.swift", "case .istekReddi: return SKM3KokDurumu.istekReddi.metin", 1, "Kulvar tahtası `istekReddi` satırı kök satırından değil"),
    # sk-m3-sinirli: 429 satırı tek kaynaktan + kapılı.
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'static let sinirliAnahtar = "sk.m3.durum.sinirli"', 1, "kök `sinirli` anahtarı `sk.m3.durum.sinirli` değil"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", "return m == Self.sinirliAnahtar || m.isEmpty ? SKM3KokDurumu.istekReddi.metin : m", 1, "kök `sinirli` satırı kapılı değil (anahtar yokken ret satırı)"),
    ("SK/Ekranlar/SKStreakKoku.swift", "case .sinirli: return .sinirli", 1, "Streak kökü `durumSatiri` `sinirli` hâlini kök satırına çevirmiyor"),
    ("SK/Bilesen/SKPiyasaParcalari.swift", "case .sinirli: return SKM3KokDurumu.sinirli.metin", 1, "Piyasa kökü `satir` `sinirli`yi kök satırından okumuyor"),
    ("SK/Servis/SKKesimKayitlariServisi.swift", "case .sinirli: return SKM3KokDurumu.sinirli.metin", 1, "Kesim kayıtları `sinirli` satırı kök satırından değil"),
    ("SK/Servis/SKKulvarTahtasiServisi.swift", "case .sinirli: return SKM3KokDurumu.sinirli.metin", 1, "Kulvar tahtası `sinirli` satırı kök satırından değil"),
    # d1 Z1 (Onay 219): satır «BİR DAKİKA BEKLE» der → bir dakika sonra TEK yeniden sorma; döngü yok, görevle iptal.
    ("SK/Ekranlar/SKM3KokIskeleti.swift", "    static let bekleSn: Double = 60\n", 1, "429 yeniden sorma beklemesi 60 sn değil (satır «bir dakika» der)"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", "        guard halaSinirli() else { return }\n        try? await Task.sleep(for: .seconds(bekleSn))\n"
     "        guard !Task.isCancelled, halaSinirli() else { return }\n        await sor()\n", 1,
     "`SKSinirliYenidenSorma.birKez` gövdesi tek seferlik değil (kapı · bekleme · iptal/hâl denetimi · tek soru)"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift", "await SKSinirliYenidenSorma.birKez({ durum == .sinirli }) { await sorBirKez() }", 1, "M3 kök yoklaması (dokuz kök + BOARDS) 429 sonrası kendini yeniden sormuyor (Z1)"),
    ("SK/Ekranlar/SKBoardsKoku.swift", "await SKSinirliYenidenSorma.birKez({ kesimler.hal == .sinirli }) { await kesimler.yukle() }", 1, "BOARDS kesim kayıtları 429 sonrası yeniden sormuyor (Z1)"),
    ("SK/Ekranlar/SKKulvarTahtasi.swift", "await SKSinirliYenidenSorma.birKez({ servis.hal == .sinirli }) { await yukle() }", 1, "BOARDS tahtası 429 sonrası yeniden sormuyor (Z1)"),
    ("SK/Train/SKTrainKoku.swift", "await SKSinirliYenidenSorma.birKez({ kok.durum == .sinirli }) { await kok.yokla() }", 1, "Train kökü 429 sonrası yeniden sormuyor (Z1, aynı satır)"),
    ("SK/Ekranlar/SKStreakKoku.swift", "await SKSinirliYenidenSorma.birKez({ servis.seri == .sinirli || servis.yol == .sinirli }) { await servis.yenile() }", 1, "Streak 429 sonrası yeniden sormuyor (Z1, aynı satır)"),
    # X133 (566 izi): iptal edilen Train isteği (`istemde`) OFFLINE değil — eşleme `.soruluyor`, çağıranlar iptalde hâle dokunmaz.
    ("SK/Train/SKTrainIskelet.swift", "        case .sinirli: self = .sinirli\n", 1, "X133: Train kökü 429 dalı yerinde değil"),
    ("SK/Train/SKTrainIskelet.swift", "        case .istemde: self = .soruluyor\n        default: self = .offline\n", 1, "X133: Train kökü iptal edilen isteği (`istemde`) OFFLINE sayıyor"),
    ("SK/Train/SKTrainIskelet.swift", "        let s = await sonuc()\n", 1, "X133: Train kök yoklaması sonucu iptal denetiminden önce yazıyor"),
    ("SK/Train/SKTrainIskelet.swift", "        if Task.isCancelled { return }\n        durum = s\n", 1, "X133: iptal edilen Train kök yoklaması hâli yazıyor"),
    ("SK/Train/SKTrainKoku.swift", "            if Task.isCancelled { return }\n            // Hata yutulmaz, tipli hâle iner; bayat cevap kalmaz.\n            home = nil\n", 1, "X133: iptal edilen Train kökü son cevabı siliyor ve hâl yazıyor"),
    ("SK/Train/SKYollar.swift", "        let s = await sonuc()\n        // X133: iptal edilen görev bir düşüş değil — değere ve hâle dokunmaz (`SKDersListesi` emsali).\n        if Task.isCancelled { return }\n        switch s {\n", 1, "X133: iptal edilen yollar yüklemesi değeri siliyor ve hâl yazıyor"),
    ("SK/Train/SKDersListesi.swift", "            if Task.isCancelled { return }\n            dersler = []\n            durum = .init(trainHatasi: error)\n", 1, "X133: ders listesi iptalde hâl yazıyor (emsal söküldü)"),
    ("SK/Train/SKDersOynatici.swift", "            if Task.isCancelled { return }\n            yukleme = .init(trainHatasi: error)\n", 1, "X133: iptal edilen oynatıcı yüklemesi hâl yazıyor"),
    ("SK/Train/SKDersOynatici.swift", "            if h == .istemde { return }\n            hataYaz(h, .okuma)\n", 1, "X133: iptal edilen son biten sefer okuması şerit satırı yazıyor"),
    ("SK/Train/SKDersOynatici.swift", "            if h == .istemde { return false }\n            hataYaz(h, .okuma)\n", 1, "X133: iptal edilen `tazele` okuması şerit satırı yazıyor (566)"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift", "        if Task.isCancelled { return }\n        durum = SKM3KokSiniflama.birlestir(parcalar)\n", 1, "X133: iptal edilen M3 kök yoklaması (dokuz kök) OFFLINE yazıyor"),
    ("SK/Train/Kalip/SKKalipSinyal.swift", "            if Task.isCancelled { return .kalici }\n            let h = SKTrainHatasi.sinifla(error)\n            okumaHatasi = h\n", 1, "X133: P02 sinyal okuması iptalde satır yazıyor"),
)
YASAK = (
    ("SK/Uyanis", "SKUyanisMetin.t(not.metinAnahtari)", "Uyanış tüketicisi anahtarı modül tablosundan çözüyor (Localizable anahtarı ham döner)"),
    ("SK/Train/SKTrainIskelet.swift", "case .istekReddi: self = .offline", "Train kökü reddedilen isteği yine OFFLINE sayıyor (kapı geri kapandı)"),
    ("SK/Train/SKTrainIskelet.swift", "case .istemde: self = .offline", "X133: Train kökü iptal edilen isteği yine OFFLINE sayıyor"),
    ("SK/", "case .istekReddi, .sinirli: self = .istekReddi", "kök ailesinde 429 yine rete katlanıyor (sk-m3-sinirli)"),
    ("SK/Bilesen/SKPiyasaParcalari.swift", "case .istekReddi, .sinirli: return .istekReddi", "Piyasa kökünde 429 yine rete katlanıyor (sk-m3-sinirli)"),
    ("SK/Ekranlar/SKM3KokIskeleti.swift", 'AppLocale.t(Self.sinirliAnahtar, value:', "kök `sinirli` satırına EN yedek verildi — kapıyı deler (anahtar gelmeden İngilizce satır her dilde)"),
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


def probe_kok(yasa: dict[str, list[str]]) -> int:
    """D2 — kök hâli birleştirme davranışı (iniş d1 D1): `birlestir` dalın varlığı değil, ne döndürdüğüyle ölçülür."""
    durum = blok(oku(KOKISK), "enum SKM3KokDurumu {")
    birlestir = blok(oku(YOKLAMA), "static func birlestir(_ parcalar: [SKM3KokDurumu]) -> SKM3KokDurumu {")
    # d1 Z2: tek ucun sınıflaması da DAVRANIŞLA ölçülür (gerçek `durum` + `hesapIster` kesimi).
    sinif = blok(oku(YOKLAMA), "static func durum(_ cevap: Result<SKHamJSON, Error>, uc: SKM3KokUcu) -> SKM3KokDurumu {")
    hesap = blok(oku(YOKLAMA), "static func hesapIster(_ e: Error) -> Bool {")
    if not durum or not birlestir or not sinif or not hesap:
        yasa["V1"].append("kesim yok: `enum SKM3KokDurumu` (SKM3KokIskeleti.swift) ya da `birlestir` / `durum` / `hesapIster` (SKM3KokYoklamasi.swift)")
        return 0
    kaynak = ("import Foundation\n\n" + durum + "\n\nenum SKM3KokSiniflama {\n" + sinif + "\n\n" + hesap + "\n\n"
              + birlestir + "\n}\n")
    ozet = hashlib.sha256(kaynak.encode() + PROBE_KOK.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-4xx-satiri-kok-{ozet}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-4xx-satiri-kok-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kaynak, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), str(PROBE_KOK), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı (kök): {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or ["?"]
                yasa["D2"].append(f"kök probe derlenmedi: {h[0][-220:]}")
                return 0
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
            onbellek.write_text(f"{kos.returncode}\n{kos.stdout}", encoding="utf-8")
    satirlar = onbellek.read_text(encoding="utf-8").splitlines()
    kod = int(satirlar[0]) if satirlar and satirlar[0].strip().lstrip("-").isdigit() else 1
    if kod != 0:
        for s in satirlar[1:]:
            if s.startswith("🔴"):
                yasa["D2"].append(s[2:].strip())
        if not yasa["D2"]:
            yasa["D2"].append("kök probe kırmızı, satır yok")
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
    if "        case .istekReddi: self = .istekReddi\n" not in isk or "        case .sinirli: self = .sinirli\n" not in isk:
        yasa["K"].append("kök durum `init(trainHatasi:)` reddedilen isteği `.istekReddi`ye, 429'u `.sinirli`ye çevirmiyor (4xx-satiri-3 · sk-m3-sinirli)")
    en, tr = oku(EN), oku(TR)
    for a in ANAHTARLAR:
        if f'"{a}" = ' not in en or f'"{a}" = ' not in tr:
            yasa["K"].append(f"katalog anahtarı EN+TR'de yok: {a}")


def roster(yasa: dict[str, list[str]]) -> int:
    """K2 — SK'daki her `sinifla` kapalı listede; listedekiler biçimine göre 4xx dalını, enum case'lerini, hesap dalını, tanınan kodları yazar."""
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
            yasa["K2"].append(f"{ad}: 4xx dalı yok ya da düşüş dalından hemen önce değil ({bicim}: 429 → sinirli · 400...499 → istekReddi) — {rel}")
        if not HESAP[bicim].search(g):
            yasa["K2"].append(f"{ad}: 401/hesap dalı kayıp ({rel})")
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
    for rel, parca, adet, neden in SATIRLAR + KOK_SATIRLAR:
        n = kaynaklar.get(rel, "").count(parca)
        if n != adet:
            yasa["K2"].append(f"{neden} ({rel}: {n}/{adet})")
    if oku(APPLOCALE).count(APPLOCALE_T) != 1:
        yasa["K2"].append("`AppLocale.t(_:)` yedeksiz çözüm değil — `sinirli` kapısı «anahtar yoksa anahtarın kendisi» "
                          "sözleşmesine dayanır (d1 Z3; Utils/AppLocale.swift)")
    for yol, parca, neden in YASAK:
        for rel, k in kaynaklar.items():
            if rel.startswith(yol) and parca in yorumsuz(k):
                yasa["K2"].append(f"{neden} ({rel})")
    return len(SINIFLAYICILAR)


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    vaka = probe(yasa)
    kok_vaka = probe_kok(yasa)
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
    print(f"✅ sk_4xx_satiri_guard — {vaka} vaka (4xx → istekReddi · 429 → sinirli · 5xx/ağ → ulaşılamadı) · kök birleştirme {kok_vaka} vaka (D2) · Train/grafik/P05/P01/kök çapalı · "
          f"roster {siniflayici} sınıflandırıcı + {len(KAPILI)} kapılı · kök yolları {len(KOK_SATIRLAR)} çapa · satır tek kaynak + {len(SATIRLAR)} tüketici çapası · "
          f"katalog {len(ANAHTARLAR)} anahtar EN+TR (D D2 K K2 V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
