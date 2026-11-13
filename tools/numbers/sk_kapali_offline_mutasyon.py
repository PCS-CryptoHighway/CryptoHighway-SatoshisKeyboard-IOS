"""
`sk_kapali_offline_guard` mutasyon sınavı (Blok 208 · Blok 210 hesap ayrımı M11–M22 · Blok 211 kapı M23–M34 · Blok 240 yerel token yok M35–M45).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme
kaybı dersi), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Önce mutasyonsuz kopyada YEŞİL olmalı. Bir mutasyon tutmazsa (çapa
metni kaynakta yok) "KURULAMADI" sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_kapali_offline_guard.py"

MUTASYONLAR = [
    ("M1 Events kartı ayrımı siler", "SK/Ekranlar/Events/SKEventsKoku.swift",
     "servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin", "SKM3KokDurumu.offline.metin"),
    ("M2 Events hata metni OFFLINE'a döner", "SK/Servis/SKEventServisi.swift",
     'case .modulKapali: return ("sk.m3.durum.kapali", "NOT OPEN ON THIS SERVER")',
     'case .modulKapali: return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")'),
    ("M3 Arcade 404'ü kapalı saymaz", "SK/Servis/SKArcadeSalonServisi.swift",
     "kapali = SKArcadeHatasi.sinifla(error) == .modulKapali", "kapali = false"),
    ("M4 MergeFall bitiş satırı ayrımı siler", "SK/MergeFall/SKMergeFallKatmanlari.swift",
     # X171: bitiş satırı `bitisHatasiMetni` switch'ine taşındı (4xx-satiri-2); mutant aynı gerileme — 404 → OFFLINE.
     "        case .modulKapali?: return SKM3KokDurumu.kapali.metin\n        case .sinirli?: return SKIstekReddiSatiri.sinirliMetin",
     "        case .modulKapali?: return SKM3KokDurumu.offline.metin\n        case .sinirli?: return SKIstekReddiSatiri.sinirliMetin"),
    ("M5 MergeFall okuması yine try?", "SK/MergeFall/SKMergeFallOyunu.swift",
     "async let k = Self.sonuc { try await SKMergeFallServisi.kurul() }",
     "async let k = try? SKMergeFallServisi.kurul()"),
    ("M6 Manipulation board yine try?", "SK/Ekranlar/Manipulation/SKManipulationEkrani.swift",
     # X162b: okuma sıralandı (`let b = try await …` → `sira.yazar` → `board = b`); mutant aynı `try?` gerilemesi.
     "            let b = try await SKPiyasaServisi.ortak.board()\n",
     "            let b = try? await SKPiyasaServisi.ortak.board()\n"),
    ("M7 Kaynak İzi 404'ü OFFLINE sayar", "SK/KaynakIzi/SKKaynakIziDeposu.swift",
     "self?.durum = Self.kapaliMi(error) ? .kapali : .offline", "self?.durum = .offline"),
    ("M7b Kaynak İzi canlı ölçüm 404'ü OFFLINE sayar", "SK/KaynakIzi/SKKaynakIziDeposu.swift",
     "                durum = Self.kapaliMi(error) ? .kapali : .offline", "                durum = .offline"),
    ("M8 Kata merdiveni kapalı sözünü çizmez", "View/Main/Games/FightArena/DojoGateView.swift",
     "SKYuzeyDurumu(metin: SKM3KokDurumu.kapali.metin)", "SKYuzeyDurumu(metin: SKM3KokDurumu.offline.metin)"),
    ("M9 Fight Arena düşüşü yine sessiz", "ViewModel/FightArenaViewModel.swift",
     "if case .failure = sonuc, self?.home == nil { self?.okunamadi = true }", "_ = sonuc"),
    ("M10 yeni ekran 404'ü OFFLINE basar (LSA)", "SK/Lsa/SKLsaEkrani.swift",
     "vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin", "SKM3KokDurumu.offline.metin"),
    # ── Blok 210: hesap isteyen cevap (401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED) ──
    ("M11 Train hesap satırı yine OFFLINE", "SK/Train/SKTrainServisi.swift",
     'case .hesapGerekli:  return ("sk.paket.hata.hesap", "Connect your account with Apple or Google first.")',
     'case .hesapGerekli:  return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")'),
    ("M12 kök sınıflaması 401'i yine OFFLINE sayar", "SK/Ekranlar/SKM3KokYoklamasi.swift",
     "case .failure(let e) where hesapIster(e): return .hesap", "case .failure(let e) where hesapIster(e): return .offline"),
    ("M12b hesapIster 401'i unutur", "SK/Ekranlar/SKM3KokYoklamasi.swift",
     'case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return true',
     'case (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return true'),
    ("M13 Events kartı hesap ayrımını düşürür", "SK/Ekranlar/Events/SKEventsKoku.swift",
     "servis.hesap ? SKM3KokDurumu.hesap.metin : (servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin)",
     "servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin"),
    ("M14 Uyanış Arcade 401'i yine modulKapali sayar", "SK/Uyanis/SKUyanisArcadeServisi.swift",
     'case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli\n        case (404, _): return .modulKapali',
     'case (404, _), (401, _), (409, "ACCOUNT_REQUIRED"): return .modulKapali'),
    ("M15 ölü offlineMi geri gelir", "SK/Servis/SKM3Istemci.swift",
     "    nonisolated private static func ilkDeger",
     "    static func offlineMi(_ e: Error) -> Bool {\n        let h = SKArcadeHatasi.sinifla(e)\n"
     "        return h == .modulKapali || h == .ulasilamadi || h == .hesapGerekli\n    }\n\n"
     "    nonisolated private static func ilkDeger"),
    ("M16 SKPiyasaDurumu.hatadan hesabı kapalı sayar", "SK/Bilesen/SKPiyasaParcalari.swift",
     "case .hesapGerekli: return .hesap", "case .hesapGerekli: return .kapali"),
    ("M17 BtcFall hesap satırı silinir, joker 401'i yutar", "SK/BtcFall/SKBtcFallServisi.swift",
     'case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli\n'
     '        case (404, _), (403, _), (409, _): return .modulKapali',
     'case (404, _), (403, _), (409, _): return .modulKapali'),
    ("M18 Kasa tarihçesi hesabı OFFLINE sayar", "SK/Coin/SKCoinServisi.swift",
     "kasa = h == .kapali ? .kapali : (h == .hesapGerekli ? .hesap : .offline)", "kasa = h == .kapali ? .kapali : .offline"),
    ("M19 Coins kasa satırı hesap dalında OFFLINE yazar", "SK/Coin/SKCoinsGovdesi.swift",
     "        case .hesap:\n            SKYuzeyDurumu(metin: SKM3KokDurumu.hesap.metin)",
     '        case .hesap:\n            SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.cevrimdisi"))'),
    ("M20 Kata merdiveni hesap düşüşünü OFFLINE basar", "View/Main/Games/FightArena/DojoGateView.swift",
     "vm.hesapGerekli ? SKM3KokDurumu.hesap.metin : SKM3KokDurumu.offline.metin", "SKM3KokDurumu.offline.metin"),
    ("M21 Uyanış Arcade tur kapısı yine try?", "SK/Uyanis/SKUyanisArcadeServisi.swift",
     "let _: SKArcadeTurDTO = try await istek(", "let _: SKArcadeTurDTO? = try? await istek("),
    ("M22 LFK kökü hesap ayrımını düşürür", "SK/Lfk/SKLaserEkrani.swift",
     "vm.hesap ? SKM3KokDurumu.hesap.metin : (vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin)",
     "vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin"),
    # ── Blok 211 ──
    ("M23 Strike kapısı yine try?", "SK/Uyanis/SKUyanisStrikeServisi.swift",
     "            let _: OnboardingKapisiDTO = try await istek(Endpoint(path: \"/sk/onboarding\", method: .GET),",
     "            let _: OnboardingKapisiDTO? = try? await istek(Endpoint(path: \"/sk/onboarding\", method: .GET),"),
    ("M24 Strike kapısı hesabı ayırmaz", "SK/Uyanis/SKUyanisStrikeServisi.swift",
     "            hesap = h == .hesapGerekli\n            acik = false\n        }\n        #if DEBUG\n        print(\"[skStrike] servis=",
     "            hesap = false\n            acik = false\n        }\n        #if DEBUG\n        print(\"[skStrike] servis="),
    ("M25 Strike sebep satırı her düşüşe 'açık değil' der", "SK/Uyanis/SKUyanisStrike.swift",
     "s.hesap ? SKM3KokDurumu.hesap.metin : (s.kapali ? SKUyanisMetin.t(\"uyanis.strike.kapali\") : SKM3KokDurumu.offline.metin)",
     "SKUyanisMetin.t(\"uyanis.strike.kapali\")"),
    ("M26 Strike kapısı sorulmadan kapalı der", "SK/Uyanis/SKUyanisStrike.swift",
     "durum != .canli || SKStrikeServisi.ortak.acik == nil", "durum != .canli"),
    ("M27 Cüzdan kapısı yine try?", "SK/Uyanis/SKUyanisCuzdanServisi.swift",
     "            d = try await istek(Endpoint(path: \"/sk/wallet\", method: .GET),",
     "            d = try? await istek(Endpoint(path: \"/sk/wallet\", method: .GET),"),
    ("M28 Cüzdan kapısı 404'ü ayırmaz", "SK/Uyanis/SKUyanisCuzdanServisi.swift",
     "            let h = SKCuzdanHatasi.sinifla(error)\n            kapali = h == .modulKapali",
     "            let h = SKCuzdanHatasi.sinifla(error)\n            kapali = true"),
    ("M29 Bağlantı kartı OFFLINE/hesap ayrımını düşürür", "SK/Uyanis/SKUyanisBaglantiSahnesi.swift",
     "servis.hesap ? SKM3KokDurumu.hesap.metin : (servis.kapali ? SKUyanisMetin.t(\"uyanis.cuzdan.kapali\") : SKM3KokDurumu.offline.metin)",
     "SKUyanisMetin.t(\"uyanis.cuzdan.kapali\")"),
    ("M30 Caravan alımı 401'i tanımaz", "SK/Ekranlar/SKCaravanOfficial.swift",
     "        case (401, _), (409, \"ACCOUNT_REQUIRED\"), (403, \"ACCOUNT_LINK_REQUIRED\"): return .hesapGerekli\n", ""),
    ("M31 Caravan satırı çıplak anahtar okur", "SK/Ekranlar/SKCaravanOfficial.swift",
     "SKYuzeyDurumu(metin: hata.metin,", "SKYuzeyDurumu(metin: SKCoinMetin.t(hata.metinAnahtari),"),
    ("M32 Terminal yine «Sign in to trade.»", "SK/Terminal/SKTerminalServisi.swift",
     "case .hesapGerekli: return \"sk.paket.hata.hesap\"", "case .hesapGerekli: return \"sk.terminal.hata.hesap\""),
    ("M33 Arena hesap geçersiz kılması düşer", "SK/Arena/SKArenaService.swift",
     # X171: geçersiz kılma `metin` switch'ine taşındı (4xx-satiri-2); mutant aynı gerileme — hesap dalı Server'ın iç sözüne düşer.
     "    var metin: String {\n        switch self {\n        case .hesapGerekli: return SKM3KokDurumu.hesap.metin\n",
     "    var metin: String {\n        switch self {\n"),
    ("M34 LSA eylem satırı çıplak anahtar okur", "SK/Lsa/SKLsaEkrani.swift",
     "SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)", "SKYuzeyDurumu(metin: SKLsaMetin.t(u.metinAnahtari), renk: .rdlAmber)"),
    # ── Blok 240 (KARAR 93): yerel token yok → hesap, OFFLINE 0 ──
    ("M35 kök yoklaması oturumsuzu yine OFFLINE sayar", "SK/Ekranlar/SKM3KokYoklamasi.swift",
     "durum = SKM3Istemci.oturumsuz ? .hesap : .offline; return", "durum = .offline; return"),
    ("M36 Train kökü oturumsuzu OFFLINE sayar", "SK/Train/SKTrainKoku.swift",
     "durum = SKM3Istemci.oturumsuz ? .hesap : .offline; return", "durum = .offline; return"),
    ("M37 Events kapısı hesap işaretini yine söndürür", "SK/Servis/SKEventServisi.swift",
     "hesap = SKM3Istemci.oturumsuz", "hesap = false"),
    ("M38 Uyanış Cüzdan oturumsuzu OFFLINE sayar", "SK/Uyanis/SKUyanisCuzdanServisi.swift",
     "hesap = SKM3Istemci.oturumsuz", "hesap = false"),
    ("M39 BtcFall başlat satırı oturumsuzu OFFLINE yazar", "SK/BtcFall/SKBtcFallKatmanlari.swift",
     "return SKM3Istemci.oturumsuz ? SKM3KokDurumu.hesap.metin : SKM3KokDurumu.offline.metin }",
     "return SKM3KokDurumu.offline.metin }"),
    ("M40 Piyasa isteği oturumsuzu ulaşılamadı sayar", "SK/Servis/SKPiyasaServisi.swift",
     "throw SKM3Istemci.oturumsuz ? SKPiyasaHatasi.hesapGerekli : SKPiyasaHatasi.ulasilamadi", "throw SKPiyasaHatasi.ulasilamadi"),
    ("M41 Kasa takası oturumsuzu ulaşılamadı sayar", "SK/Coin/SKCoinServisi.swift",
     "return .failure(SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi)", "return .failure(.ulasilamadi)"),
    ("M42 köprü oturumsuz tanımı düşer", "SK/Servis/SKM3Istemci.swift",
     "APIConfig.adres != nil && Auth.auth().currentUser == nil", "false"),
    ("M44 Coins kartı hesap dalını düşürür", "SK/Coin/SKCoinsGovdesi.swift",
     "            if servis.hesap {", "            if false {"),
    ("M45 Coins okuması 401'i yine OFFLINE sayar", "SK/Coin/SKCoinServisi.swift",
     "hesap = SKM3KokSiniflama.hesapIster(error)", "hesap = false"),
    ("M43 Packs oturumsuz satırı «Sign in» olur", "SK/Paket/SKPaketlerKoku.swift",
     "            return SKM3KokDurumu.hesap.metin\n        case .kapali(let h):",
     '            return AppLocale.t("sk.paket.oturum", value: "Sign in to open packs.")\n        case .kapali(let h):'),
]

def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], env={**os.environ, "SK_KAPALI_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.strings", "*.ttf", "*.otf"))
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            p = gecici / "CryptoHighway" / rel
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                kalan.append(f"{ad}: KURULAMADI (çapa {asil.count(eski)} kez)")
                continue
            p.write_text(asil.replace(eski, yeni), encoding="utf-8")
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                p.write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)}: her mutasyon sk_kapali_offline_guard'ı kırmızıya düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz
# (emsal `odul_seridi_mutasyon.py`). Elle koşum:
#   python3 tools/numbers/sk_kapali_offline_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
