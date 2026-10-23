#!/usr/bin/env python3
"""sefer_kalibrasyon_433_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır.

Koşu: `SK_SUNUCU_WORKTREE=<kök> python3 tools/numbers/sefer_kalibrasyon_433_mutasyon.py` (Server dosyası okunur, yazılmaz).
"""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "numbers" / "sefer_kalibrasyon_433_guard.py"
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "Service" / "BackendService" / "SeferService.swift"
VM = UYG / "ViewModel" / "SeferViewModel.swift"
GORUNUM = UYG / "Components" / "Sefer" / "SeferView.swift"
METIN = UYG / "Components" / "Sefer" / "SeferMetin.swift"
TR = UYG / "Localization" / "tr.lproj" / "Sefer.strings"
EN_BEK = KOK / "ContentPacks" / "sefer" / "Sefer.en.strings.pending"
DEFTER = KOK / "tools" / "i18n" / "kalib433_onaysiz_tr.txt"
ONAYLI = KOK / "tools" / "i18n" / "kalib433_onayli.txt"
DEFTER_110 = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
UY_EN = UYG / "Localization" / "en.lproj" / "SKUyanis.strings"
DEFTER_SON = "Defter 0 satır.\n"
ONAYLI_TOP = "CryptoHighway/Localization/tr.lproj/Sefer.strings\tsefer.calibration.error.top\t306d403e629a\t9fe15607b908\n"

DUGME_DALI = "} else if let k = d.kalibrasyon, k.pencere == nil, b.basamak == k.basamak + 1 {"
POST_GOVDE = ("let publisher: AnyPublisher<SeferKalibrasyonZarfi, APIError> = client.send(\n"
              "            endpoint,\n            body: Optional<EmptyRequestBody>.none,")

MUTASYON = [
    ("M1 DTO alanı Server'dan sapar (atilan → atilanZincir) (D1)", SERVIS,
     "    let atilan: Int\n", "    let atilanZincir: Int\n", True),
    ("M2 `kalibrasyon` opsiyonel değil — bayrak kapalı gövde çözülemez (D1)", SERVIS,
     "let kalibrasyon: SeferKalibrasyonDurumu?", "let kalibrasyon: SeferKalibrasyonDurumu", True),
    ("M3 uç GET'e döner (P1)", SERVIS,
     'Endpoint(path: "/sefer/kalibrasyon", method: .POST)', 'Endpoint(path: "/sefer/kalibrasyon", method: .GET)', True),
    ("M4 istemci gövde yollar (hedefi kendisi seçer) (P1)", SERVIS,
     POST_GOVDE, POST_GOVDE.replace("Optional<EmptyRequestBody>.none", 'SeferToplaGovdesi(seferId: "")'), True),
    ("M5 TAVAN kodu eşlenmez (H1)", VM,
     '            case (409, "SEFER_KALIBRASYON_TAVAN"): return SeferMetin.t("sefer.calibration.error.top")\n', "", True),
    ("M6 kapalı bayrak kendi sözünü uydurur, KARAR 57 sözü değil (H1)", VM,
     "return SKM3KokDurumu.kapali.metin", 'return SeferMetin.t("sefer.calibration.error.top")', True),
    ("M7 bakiye hatası ErrorMapper'ı atlar (H1)", VM,
     "        return ErrorMapper.toAppError(error).localizedMessage\n    }\n\n    /// Dönen",
     "        return SKM3KokDurumu.offline.metin\n    }\n\n    /// Dönen", True),
    ("M8 düğme alanın varlığına değil yerel basamağa bağlanır (G1)", GORUNUM,
     DUGME_DALI, "} else if b.basamak == d.kalibrasyonBasamagi + 1 {", True),
    ("M9 «YATIR» düğme değil (G1)", GORUNUM,
     "        Button {\n            hapticFeedback()\n            vm.kalibrasyonYatir()",
     "        Group {\n            hapticFeedback()\n            vm.kalibrasyonYatir()", True),
    ("M10 canlı sayaç basılmaz (G1)", GORUNUM,
     'SeferMetin.cogul("sefer.calibration.counter", p.atilan, p.hedef, p.hedef)',
     'SeferMetin.tf("sefer.calibration.invest", SeferDolar.metin(b.bedelP1x))', True),
    ("M11 sayaç sunucunun penceresine bağlı değil (G1)", GORUNUM,
     "if let k = d.kalibrasyon, let p = k.pencere, p.hedefBasamak == b.basamak {",
     "if let k = d.kalibrasyon, let p = k.pencere {", True),
    ("M12 rungUp basılmaz (G1)", GORUNUM,
     'SeferMetin.tf("sefer.calibration.rungUp"', 'SeferMetin.tf("sefer.calibration.invest"', True),
    ("M13 «BİLEREK BASILMIYOR» notu geri gelir (G1)", GORUNUM,
     "    /// KARAR 128 (Server 421): sayaç doğdu",
     "    /// ⚠ CANLI SAYAÇ SATIRI BİLEREK BASILMIYOR.\n    /// KARAR 128 (Server 421): sayaç doğdu", True),
    ("M14 kalibrasyon hatası kartta çizilmez (H1)", GORUNUM,
     "            if let hata = vm.kalibrasyonHatasi { hataBlogu(hata) }\n", "", True),
    ("M15 TR satırı onay 97 sha'sından sapar (K1)", TR,
     '"Kalibrasyon en üst basamakta."', '"Kalibrasyon en tepede."', True),
    ("M16 bekleyen EN canlıdan sapar (T1)", EN_BEK,
     '"Calibration is at its top rung."', '"Calibration is at the top."', True),
    ("M17 EN yedeği tablodan sapar (T1)", METIN,
     '"sefer.calibration.error.top": "Calibration is at its top rung."',
     '"sefer.calibration.error.top": "Calibration is at the top."', True),
    ("M18 onaylı (onay 97) satır onaysız deftere döner (K1 ters kural)", DEFTER, DEFTER_SON,
     DEFTER_SON + "CryptoHighway/Localization/tr.lproj/Sefer.strings\tsefer.calibration.error.top\tKalibrasyon en üst basamakta.\n",
     True),
    ("M19 onaylı defterden satır düşer (K1)", ONAYLI, ONAYLI_TOP, "", True),
    ("M20 onaylı defterde sha bozulur (K1)", ONAYLI, ONAYLI_TOP, ONAYLI_TOP.replace("306d403e629a", "306d403e6290"), True),
    ("M21 cüzdan etiketi karar110 defterine döner (K1 ters kural)", DEFTER_110,
     "# Onay 97 (DENETIM-TR-ONAY-97-KALIB-2026-10-23)",
     "CryptoHighway/Localization/tr.lproj/SKUyanis.strings\tuyanis.cuzdan.hareket.SEFER_KALIBRASYON\tSefer kalibrasyonu\n"
     "# Onay 97 (DENETIM-TR-ONAY-97-KALIB-2026-10-23)", True),
    ("M22 cüzdan EN etiketi onay 97 sha'sından sapar (K1)", UY_EN,
     '"uyanis.cuzdan.hareket.SEFER_KALIBRASYON" = "Outbound calibration";',
     '"uyanis.cuzdan.hareket.SEFER_KALIBRASYON" = "Outbound tuning";', True),
    # Kontroller — anlamı değiştirmeyen düzenleme yeşil kalır.
    ("C1 VM yorumu değişir", VM,
     "/// Kalibrasyon yatırımı uçuşta", "/// Kalibrasyon yatırımı uçuşta (kontrol)", False),
    ("C2 düğme soluklaşması 0.5 → 0.4", GORUNUM,
     ".opacity(vm.kalibrasyonIsleniyor ? 0.5 : 1)", ".opacity(vm.kalibrasyonIsleniyor ? 0.4 : 1)", False),
]


def kos() -> bool:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True).returncode != 0


def main() -> int:
    if kos():
        print("🔴 taban kırmızı — mutasyon koşulmaz")
        return 1
    hata, gecen = [], 0
    for ad, dosya, eski, yeni, kirmizi in MUTASYON:
        asil = dosya.read_bytes()
        metin = asil.decode("utf-8")
        if metin.count(eski) != 1:
            hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
            sonuc = kos()
        finally:
            dosya.write_bytes(asil)
        if sonuc == kirmizi:
            gecen += 1
            print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
        else:
            hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    if kos():
        hata.append("geri alma sonrası nöbet kırmızı")
    if hata:
        print(f"🔴 sefer_kalibrasyon_433 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ sefer_kalibrasyon_433 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + "
          f"{sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
