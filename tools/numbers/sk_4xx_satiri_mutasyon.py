#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_4xx_satiri_guard.py (dürüst 4xx satırı, 2026-11-02 · 4xx-satiri-2 SK geneli · 4xx-satiri-3 kök)

  M1  D · terminal 4xx yine «ulaşılamadı» (dal söküldü — P09 penceresinin hâli)
  M2  D · terminal 429 yine «ulaşılamadı»
  M3  D · terminal `istekReddi` satırı yine `sk.terminal.hata.ag` («Could not reach the server.»)
  M4  K · Train 4xx yine «ulaşılamadı»
  M5  K · Train `istekReddi` satırı `sk.m3.durum.offline`
  M6  K · grafik reddedilen isteği yeniden sorar
  M7  K · P05 4xx yine «ulaşılamadı»
  M8  K · P01 önizleme reddi «çevrimdışı»
  M9  D · 403 ACCOUNT_LINK_REQUIRED 4xx dalına kayar (tanınan kod kaybolur)
  M10 K · Terminal grafiği (`SKFiyatGrafigi`) reddedilen isteği yeniden sorar (iniş d1 K1)
  ── 4xx-satiri-2 ──
  M11–M25 K2 · modül sınıflandırıcısında 4xx dalı söküldü (BtcFall · LFK · Arcade · Strike · Cüzdan · Örs durum · Örs vuruş ·
          Caravan · Paket · MergeFall · Coin · Piyasa · Seri · Arena · Events) — her biri yine «ulaşılamadı»/OFFLINE
  M26 K2 · Coin yalnız 429 dalı söküldü (429 «geçersiz istek» olur)
  M27 K2 · tek kaynak satırı `sk.m3.durum.offline`a kaydı (bütün modüller OFFLINE der)
  M28 K2 · Uyanış tüketicisi anahtarı modül tablosundan çözer (Localizable anahtarı ham döner)
  M29 K2 · Paket 429'da açılış kimliğini düşürür (ikinci kimlik = ikinci bedel riski)
  M30 K2 · tanınan kod kayar: Coin `(400, _) → .adetBicimsiz` söküldü (400 `istekReddi`ye yutulur)
  M31 K2 · listeye yazılmadan yeni sınıflandırıcı doğdu (`SKYeniHata.sinifla`)
  M32 K2 · BtcFall gönderilemeyen bitiş satırı eski üçlüye döndü (4xx OFFLINE)
  M33 K2 · LFK 429'da deneme kimliğini düşürür
  ── 4xx-satiri-3 (kök hâli ailesi + roster dışı yollar) ──
  M34 K2 · `SKTahtaHali` if zinciri 4xx dalı söküldü (kulvar tahtası 4xx'te OFFLINE)
  M35 K2 · kök yoklaması `SKM3KokSiniflama.durum` 4xx dalı söküldü
  M36 K2 · Piyasa kökü `SKPiyasaDurumu.hatadan` 4xx dalı söküldü (Z1)
  M37 K2 · İlerleme `oku` 4xx dalı söküldü (Z1)
  M38 K  · Train kökü `init(trainHatasi:)` reddedilen isteği yine OFFLINE sayar (kapı geri kapandı)
  M39 K2 · Piyasa `istekReddi` satırı cümleye döndü (BÜYÜK HARF anahtarı yok)
  M40 K2 · Caravan 429'da yeni anahtar üretir (Z2)
  M41 K  · katalog EN `sk.m3.durum.istekReddi` silindi
  M42 K2 · `SKKesimKayitHali` if zinciri 4xx dalı söküldü
  M43 K2 · kök satırı `SKM3KokDurumu.istekReddi.metin` OFFLINE metnine kaydı
  M44 K2 · Events EN yedeği ikinci kopyaya döndü (Z7)
  M45 D2 · `birlestir` ret kuralı söküldü — dokuz M3 kökü 4xx'te yine OFFLINE (iniş d1 D1; probe davranışı yakalar)
  ── sk-m3-sinirli (kök ailesinde 429 ayrı hâl, satır kapılı) ──
  M46 K2 · kök yoklaması 429 dalı söküldü (429 yine rete) · M47 D2 · `birlestir` sınır kuralı söküldü · M48 D2 · sıra ters
  M49 K2/D2 · kapı delindi (EN yedek) · M50 K · Train kökü 429'u rete katlar · M51–M53 K2 · Tahta/Kesim/İlerleme 429 dalı söküldü
  M54 K2 · Piyasa kökü 429'u rete katlar · M55 K2 · kesim sınır satırı tek kaynaktan değil
  ── d1 (Onay 219) ──
  M56 K2 · M3 kök yoklaması 429 sonrası yeniden sormuyor · M57 K2 · bekleme 60 sn değil · M58 K2 · iptal/hâl denetimi söküldü
  M59–M62 K2 · BOARDS kesim / BOARDS tahta / Train kökü / Streak yeniden sormuyor · M63 K2/D2 · sınıflama 429 dalı ölü
  M64 K2 · `AppLocale.t(_:)` yedekli çözüme döndü (Z3)
  ── X133 (566 izi: iptal edilen Train isteği OFFLINE değil) ──
  M65 K2 · Train kökü `istemde`yi OFFLINE sayar · M66 K2 · `istemde` dalı söküldü (default OFFLINE'a düşer)
  M67–M72 K2 · kök yoklaması · Train kökü · yollar · ders listesi · oynatıcı yüklemesi · P02 sinyal iptal denetimi söküldü
  M73–M74 K2 · oynatıcı `tazele` / son biten sefer iptalde şerit satırı yazar · M75 K2 · M3 kök yoklaması iptalde OFFLINE yazar

Her mutasyon kopya ağaçta (`SK_TRAIN_KOK`), kaynak YAZILMAZ. ⚠ Nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_4xx_satiri_guard.py")
TERM = "CryptoHighway/SK/Terminal/SKTerminalServisi.swift"
TRS = "CryptoHighway/SK/Train/SKTrainServisi.swift"
GRF = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
FGR = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
P05 = "CryptoHighway/SK/Train/SKP05Parcalari.swift"
P01 = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
ISK = "CryptoHighway/SK/Train/SKTrainIskelet.swift"
KOKISK = "CryptoHighway/SK/Ekranlar/SKM3KokIskeleti.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
DOSYALAR = ("CryptoHighway/SK", "CryptoHighway/Utils/AppLocale.swift", "CryptoHighway/Localization/en.lproj", "CryptoHighway/Localization/tr.lproj",
            "tools/numbers/sk_4xx_satiri_guard.py", "tools/numbers/sk_4xx_satiri_probe.swift", "tools/numbers/sk_4xx_satiri_kok_probe.swift",
            "tools/numbers/sk_defter_sunum_534_guard.py")

DAL8 = "        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n"
DAL12 = "            case (429, _): return .sinirli\n            case (400...499, _): return .istekReddi\n"
IFCHAIN = "        if case APIError.server(let status, _) = e, (400...499).contains(status) { return .istekReddi }\n"
MODUL = (
    ("M11 BtcFall", "CryptoHighway/SK/BtcFall/SKBtcFallServisi.swift", DAL8),
    ("M12 LFK", "CryptoHighway/SK/Lfk/SKLfkService.swift", DAL8),
    ("M13 Arcade", "CryptoHighway/SK/Uyanis/SKUyanisArcadeServisi.swift", DAL8),
    ("M14 Strike", "CryptoHighway/SK/Uyanis/SKUyanisStrikeServisi.swift", DAL8),
    ("M15 Cüzdan", "CryptoHighway/SK/Uyanis/SKUyanisCuzdanServisi.swift", DAL12),
    ("M16 Örs durum", "CryptoHighway/SK/Ors/SKOrsServisi.swift", DAL12),
    ("M17 Örs vuruş", "CryptoHighway/SK/Ors/SKOrsServisi.swift", "            case 429: return .sinirli\n            case 400...499: return .istekReddi\n"),
    ("M18 Caravan resmi", "CryptoHighway/SK/Ekranlar/SKCaravanOfficial.swift", DAL8),
    ("M19 Paket", "CryptoHighway/SK/Paket/SKPaketServisi.swift", DAL12),
    ("M20 MergeFall", "CryptoHighway/SK/MergeFall/SKMergeFallServisi.swift", DAL8),
    ("M21 Coin kasa", "CryptoHighway/SK/Coin/SKCoinServisi.swift", DAL8),
    ("M22 Piyasa", "CryptoHighway/SK/Servis/SKPiyasaServisi.swift", DAL8),
    ("M23 Seri", "CryptoHighway/SK/Servis/SKIlerlemeServisi.swift", DAL8),
    ("M24 Arena", "CryptoHighway/SK/Arena/SKArenaService.swift", DAL8),
    ("M25 Events", "CryptoHighway/SK/Servis/SKEventServisi.swift", DAL8),
)

MUTANTLAR = (
    ("M1 terminal 4xx ulaşılamadı", TERM, "        case (400...499, _): return .istekReddi\n        default: return .ulasilamadi\n        }\n    }\n\n    /// 422", "        default: return .ulasilamadi\n        }\n    }\n\n    /// 422"),
    ("M2 terminal 429 ulaşılamadı", TERM, "        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n", "        case (400...499, _): return .istekReddi\n"),
    ("M3 terminal istekReddi satırı ag", TERM, '        case .istekReddi: return "errors.http.badRequest"\n', '        case .istekReddi: return "sk.terminal.hata.ag"\n'),
    ("M4 Train 4xx ulaşılamadı", TRS, "        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n", "        case (429, _): return .sinirli\n"),
    ("M5 Train istekReddi satırı offline", TRS, '        case .istekReddi:    return ("errors.http.badRequest", "Invalid request")\n', '        case .istekReddi:    return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")\n'),
    ("M6 grafik yeniden sorar", GRF, "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata", "return not == .hesapGerekli ? .kalici : .hata"),
    ("M7 P05 4xx ulaşılamadı", P05, "            if durum == 429 { return .sinirli }\n            return (400...499).contains(durum) ? .istekReddi : .ulasilamadi\n", "            return .ulasilamadi\n"),
    ("M8 P01 önizleme reddi çevrimdışı", P01, "case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?, .istekReddi?: return .kalici", "case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?: return .kalici"),
    ("M9 403 tanınan kod kayar", TERM, '        case (403, "ACCOUNT_LINK_REQUIRED"): return .hesapBagla\n', ""),
    ("M10 Terminal grafiği yeniden sorar (d1 K1)", FGR, "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata", "return not == .hesapGerekli ? .kalici : .hata"),
    *((f"{ad} 4xx dalı söküldü", dosya, dal, "") for ad, dosya, dal in MODUL),
    ("M26 Coin yalnız 429 söküldü", "CryptoHighway/SK/Coin/SKCoinServisi.swift", DAL8, "        case (400...499, _): return .istekReddi\n"),
    ("M27 tek kaynak satırı offline", KOKISK, 'static let anahtar = "errors.http.badRequest"', 'static let anahtar = "sk.m3.durum.offline"'),
    ("M28 Uyanış tüketicisi tablodan çözer", "CryptoHighway/SK/Uyanis/SKUyanisStrike.swift", "Text(verbatim: not.metin)", "Text(not == .hesapGerekli ? SKM3KokDurumu.hesap.metin : SKUyanisMetin.t(not.metinAnahtari))"),
    ("M29 Paket 429'da kimlik düşer", "CryptoHighway/SK/Paket/SKPaketServisi.swift", "var kesin: Bool { self != .ulasilamadi && self != .sinirli }", "var kesin: Bool { self != .ulasilamadi }"),
    ("M30 Coin tanınan 400 kayar", "CryptoHighway/SK/Coin/SKCoinServisi.swift", "        case (400, _): return .adetBicimsiz\n", ""),
    ("M31 listesiz sınıflandırıcı doğdu", "CryptoHighway/SK/Servis/SKEventServisi.swift", "enum SKEventHatasi: Error, Equatable {",
     "enum SKYeniHata { case a\n    static func sinifla(_ e: Error) -> SKYeniHata { return .a }\n}\n\nenum SKEventHatasi: Error, Equatable {"),
    ("M32 BtcFall bitiş satırı eski üçlü", "CryptoHighway/SK/BtcFall/SKBtcFallKatmanlari.swift",
     "                SKYuzeyDurumu(metin: bitisHatasiMetni(oyun.bitisHatasi), renk: .rdlZarar)\n",
     "                SKYuzeyDurumu(metin: oyun.bitisHatasi == .hesapGerekli ? SKM3KokDurumu.hesap.metin : (oyun.bitisHatasi == .modulKapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin),\n                              renk: .rdlZarar)\n"),
    ("M33 LFK 429'da kimlik düşer", "CryptoHighway/SK/Lfk/SKLfkViewModel.swift", "if h != .ulasilamadi, h != .sinirli { bekleyenDeneme = nil }", "if h != .ulasilamadi { bekleyenDeneme = nil }"),
    ("M34 SKTahtaHali 4xx dalı söküldü", "CryptoHighway/SK/Servis/SKKulvarTahtasiServisi.swift", IFCHAIN, ""),
    ("M35 kök yoklaması 4xx dalı söküldü", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        case .failure(APIError.server(let status, _)) where (400...499).contains(status): return .istekReddi\n", ""),
    ("M36 Piyasa kökü hatadan 4xx söküldü", "CryptoHighway/SK/Bilesen/SKPiyasaParcalari.swift", "        case .istekReddi: return .istekReddi\n", ""),
    ("M37 İlerleme oku 4xx söküldü", "CryptoHighway/SK/Servis/SKIlerlemeServisi.swift",
     "        } catch APIError.server(let status, _) where (400...499).contains(status) {\n"
     "            // Sunucu cevap verdi, isteği kabul etmedi (tanınmayan 4xx) — OFFLINE yalan (KARAR 97; 4xx-satiri-3).\n"
     "            return .istekReddi\n", ""),
    ("M38 Train kökü OFFLINE'a geri", ISK, "        case .istekReddi: self = .istekReddi\n", "        case .istekReddi: self = .offline\n"),
    ("M39 Piyasa istekReddi cümleye döndü", "CryptoHighway/SK/Servis/SKPiyasaServisi.swift",
     '        case .istekReddi: return AppLocale.t("sk.m3.piyasa.hata.istekReddi", value: "Request not accepted.")   // cümle biçimi (M3-sebep, Onay 230; önce BÜYÜK HARF ailesi, Onay 212)\n',
     "        case .istekReddi: return SKIstekReddiSatiri.metin\n"),
    ("M40 Caravan 429'da yeni anahtar", "CryptoHighway/SK/Ekranlar/SKCaravanOfficial.swift",
     "servis.alimHatasi == .ulasilamadi || servis.alimHatasi == .sinirli {", "servis.alimHatasi == .ulasilamadi {"),
    ("M41 katalog EN anahtarı silindi", EN, '"sk.m3.durum.istekReddi" = "REQUEST NOT ACCEPTED";\n', ""),
    ("M42 SKKesimKayitHali 4xx dalı söküldü", "CryptoHighway/SK/Servis/SKKesimKayitlariServisi.swift", IFCHAIN, ""),
    ("M43 kök satırı OFFLINE metnine kaydı", KOKISK,
     'case .istekReddi: return AppLocale.t("sk.m3.durum.istekReddi", value: "REQUEST NOT ACCEPTED")',
     'case .istekReddi: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")'),
    ("M44 Events EN yedeği ikinci kopya", "CryptoHighway/SK/Servis/SKEventServisi.swift",
     "case .istekReddi:  return (SKIstekReddiSatiri.anahtar, SKIstekReddiSatiri.enYedek)",
     'case .istekReddi:  return (SKIstekReddiSatiri.anahtar, "Invalid request")'),
    ("M45 birlestir ret kuralı söküldü (d1 D1)", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        if parcalar.contains(.istekReddi) { return .istekReddi }\n", ""),
    # ── sk-m3-sinirli (Onay 213 notu): kök ailesinde 429 ayrı hâl, satır kapılı ──
    ("M46 kök yoklaması 429 yine rete katlanır", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        case .failure(APIError.server(let status, _)) where status == 429: return .sinirli\n", ""),
    ("M47 birlestir sınır kuralı söküldü (D2: 429 köklerde OFFLINE)", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        if parcalar.contains(.sinirli) { return .sinirli }\n", ""),
    ("M48 birlestir sırası ters (sınır reddin önünde)", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        if parcalar.contains(.istekReddi) { return .istekReddi }\n        if parcalar.contains(.sinirli) { return .sinirli }\n",
     "        if parcalar.contains(.sinirli) { return .sinirli }\n        if parcalar.contains(.istekReddi) { return .istekReddi }\n"),
    ("M49 kapı delindi (EN yedek her dilde)", KOKISK,
     "            return m == Self.sinirliAnahtar || m.isEmpty ? SKM3KokDurumu.istekReddi.metin : m\n",
     '            return m == Self.sinirliAnahtar || m.isEmpty ? "TOO MANY REQUESTS · WAIT A MINUTE" : m\n'),
    ("M50 Train kökü 429 yine rete katlanır", ISK,
     "        case .istekReddi: self = .istekReddi\n", "        case .istekReddi, .sinirli: self = .istekReddi\n"),
    ("M51 SKTahtaHali 429 dalı söküldü", "CryptoHighway/SK/Servis/SKKulvarTahtasiServisi.swift",
     "        if case APIError.server(let status, _) = e, status == 429 { return .sinirli }\n", ""),
    ("M52 SKKesimKayitHali 429 dalı söküldü", "CryptoHighway/SK/Servis/SKKesimKayitlariServisi.swift",
     "        if case APIError.server(let status, _) = e, status == 429 { return .sinirli }\n", ""),
    ("M53 İlerleme oku 429 dalı söküldü", "CryptoHighway/SK/Servis/SKIlerlemeServisi.swift",
     "        } catch APIError.server(let status, _) where status == 429 {\n"
     "            // Sunucu sınırladı, istek işlenmedi — ret değil, bekleme.\n"
     "            return .sinirli\n", ""),
    ("M54 Piyasa kökü 429 yine rete katlanır", "CryptoHighway/SK/Bilesen/SKPiyasaParcalari.swift",
     "        case .sinirli: return .sinirli\n        default: return .offline\n", "        case .sinirli: return .istekReddi\n        default: return .offline\n"),
    ("M55 kesim kayıtları sınır satırı tek kaynaktan değil", "CryptoHighway/SK/Servis/SKKesimKayitlariServisi.swift",
     "case .sinirli: return SKM3KokDurumu.sinirli.metin", "case .sinirli: return SKM3KokDurumu.offline.metin"),
    # ── d1 (Onay 219): Z1 tek yeniden sorma · Z2 sınıflama davranışı · Z3 AppLocale sözleşmesi ──
    ("M56 Z1 M3 kök yoklaması yeniden sormuyor", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        await SKSinirliYenidenSorma.birKez({ durum == .sinirli }) { await sorBirKez() }\n", ""),
    ("M57 Z1 bekleme 60 sn değil", KOKISK, "    static let bekleSn: Double = 60\n", "    static let bekleSn: Double = 5\n"),
    ("M58 Z1 iptal/hâl denetimi söküldü (kapanan ekran yine sorar)", KOKISK,
     "        guard !Task.isCancelled, halaSinirli() else { return }\n", ""),
    ("M59 Z1 BOARDS kesim kayıtları yeniden sormuyor", "CryptoHighway/SK/Ekranlar/SKBoardsKoku.swift",
     "                            await SKSinirliYenidenSorma.birKez({ kesimler.hal == .sinirli }) { await kesimler.yukle() }\n", ""),
    ("M60 Z1 BOARDS tahtası yeniden sormuyor", "CryptoHighway/SK/Ekranlar/SKKulvarTahtasi.swift",
     "                await SKSinirliYenidenSorma.birKez({ servis.hal == .sinirli }) { await yukle() }\n", ""),
    ("M61 Z1 Train kökü yeniden sormuyor", "CryptoHighway/SK/Train/SKTrainKoku.swift",
     "            await SKSinirliYenidenSorma.birKez({ kok.durum == .sinirli }) { await kok.yokla() }\n", ""),
    ("M62 Z1 Streak yeniden sormuyor", "CryptoHighway/SK/Ekranlar/SKStreakKoku.swift",
     "            await SKSinirliYenidenSorma.birKez({ servis.seri == .sinirli || servis.yol == .sinirli }) { await servis.yenile() }\n", ""),
    ("M63 Z2 sınıflama 429 dalı ölü (çapa + davranış sondası)", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        case .failure(APIError.server(let status, _)) where status == 429: return .sinirli\n",
     "        case .failure(APIError.server(let status, _)) where status == 429 && false: return .sinirli\n"),
    ("M64 Z3 AppLocale.t(_:) yedekli çözüme döndü", "CryptoHighway/Utils/AppLocale.swift",
     "        bundle(for: code).localizedString(forKey: key, value: nil, table: nil)\n    }\n\n    /// Biçimli",
     '        bundle(for: code).localizedString(forKey: key, value: "", table: nil)\n    }\n\n    /// Biçimli'),
    # ── X133 (566 izi): iptal edilen Train isteği OFFLINE değil ──
    ("M65 X133 Train kökü istemde → OFFLINE", ISK, "        case .istemde: self = .soruluyor\n", "        case .istemde: self = .offline\n"),
    ("M66 X133 istemde dalı söküldü", ISK, "        case .istemde: self = .soruluyor\n", ""),
    ("M67 X133 kök yoklaması iptal denetimi söküldü", ISK, "        if Task.isCancelled { return }\n        durum = s\n", "        durum = s\n"),
    ("M68 X133 Train kökü iptal denetimi söküldü", "CryptoHighway/SK/Train/SKTrainKoku.swift",
     "            if Task.isCancelled { return }\n            // Hata yutulmaz", "            // Hata yutulmaz"),
    ("M69 X133 yollar iptal denetimi söküldü", "CryptoHighway/SK/Train/SKYollar.swift",
     "        if Task.isCancelled { return }\n        switch s {\n", "        switch s {\n"),
    ("M70 X133 ders listesi iptal denetimi söküldü", "CryptoHighway/SK/Train/SKDersListesi.swift",
     "            if Task.isCancelled { return }\n            dersler = []\n", "            dersler = []\n"),
    ("M71 X133 oynatıcı yüklemesi iptal denetimi söküldü", "CryptoHighway/SK/Train/SKDersOynatici.swift",
     "            if Task.isCancelled { return }\n            yukleme = .init(trainHatasi: error)\n", "            yukleme = .init(trainHatasi: error)\n"),
    ("M72 X133 P02 sinyal iptal denetimi söküldü", "CryptoHighway/SK/Train/Kalip/SKKalipSinyal.swift",
     "            if Task.isCancelled { return .kalici }\n            let h = SKTrainHatasi.sinifla(error)\n            okumaHatasi = h\n",
     "            let h = SKTrainHatasi.sinifla(error)\n            okumaHatasi = h\n"),
    ("M73 X133 tazele iptalde şerit satırı", "CryptoHighway/SK/Train/SKDersOynatici.swift",
     "            if h == .istemde { return false }\n", ""),
    ("M74 X133 son biten sefer iptalde şerit satırı", "CryptoHighway/SK/Train/SKDersOynatici.swift",
     "            if h == .istemde { return }\n            hataYaz(h, .okuma)\n", "            hataYaz(h, .okuma)\n"),
    ("M75 X133 M3 kök yoklaması iptal denetimi söküldü", "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift",
     "        if Task.isCancelled { return }\n        durum = SKM3KokSiniflama.birlestir(parcalar)\n",
     "        durum = SKM3KokSiniflama.birlestir(parcalar)\n"),
)


def kos(kok: Path) -> int:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=dict(os.environ, SK_TRAIN_KOK=str(kok)))
    return r.returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory(prefix="sk-4xx-satiri-mut-") as d:
        td = Path(d)
        for rel in DOSYALAR:
            src = KOK / rel
            if src.is_dir():
                shutil.copytree(src, td / rel)
            else:
                (td / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, td / rel)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
