"""ONAY 290 SÖZ — mutasyon koşusu (2026-11-16) · tools/i18n/onay290_soz_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_ONAY290_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/i18n/onay290_soz_guard.py"
CARAVAN = "CryptoHighway/SK/Ekranlar/SKCaravanOfficial.swift"
COINS = "CryptoHighway/SK/Coin/SKCoinsGovdesi.swift"
COIN_EN = "CryptoHighway/Localization/en.lproj/SKCoin.strings"
COIN_TR = "CryptoHighway/Localization/tr.lproj/SKCoin.strings"
COIN_YEDEK = "CryptoHighway/SK/Coin/SKCoinMetin.swift"
PAKET_EN = "CryptoHighway/Localization/en.lproj/SKPaket.strings"
PAKET_TR = "CryptoHighway/Localization/tr.lproj/SKPaket.strings"
PAKET_METIN = "CryptoHighway/SK/Paket/SKPaketMetin.swift"
EMIR = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
LOC_TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
LOC_EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

MUTANTLAR = [
    ("M1 (2) rozet yine ham raf kodu", CARAVAN, "SKRozet(metin: Self.hatRozeti(satir.line)", "SKRozet(metin: satir.line", "C"),
    ("M2 (2) DOCTRINE eşlemesi düştü", CARAVAN, '        case "DOCTRINE": return SKCoinMetin.t("caravan.resmi.hat.doktrin")\n', "", "C"),
    ("M3 (2) bilinmeyen kod uydurma sözle", CARAVAN, "        default: return line\n", '        default: return "EQUIPMENT"\n', "C"),
    ("M4 (2) TR bayt kaydı (ASCII katlama)", COIN_TR, '"caravan.resmi.hat.ekipman" = "TEÇHİZAT";', '"caravan.resmi.hat.ekipman" = "TECHIZAT";', "B"),
    ("M5 (2) EN yedek tablodan ayrıştı", COIN_YEDEK, '"caravan.resmi.hat.doktrin": "DOCTRINE",', '"caravan.resmi.hat.doktrin": "Doctrine",', "B"),
    ("M6 (2) yan bulgu: OFFLINE yine literal (Caravan)", CARAVAN, 'SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlAmber)', 'SKRozet(metin: "OFFLINE", renk: .rdlAmber)', "C"),
    ("M7 (2) aynı rol: OFFLINE literal (COINS)", COINS, 'SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlAmber)', 'SKRozet(metin: "OFFLINE", renk: .rdlAmber)', "C"),
    ("M8 (3b) TR yine Craft", PAKET_TR, '"KEYS yalnız Ranked sıralamasından', '"KEYS yalnız Craft sıralamasından', "B"),
    ("M9 (3b) EN yedek yine Craft (tablo doğru)", PAKET_METIN, '"Ranked ranking doesn\'t pay KEYS yet; KEYS can\'t be bought."', '"Craft ranking doesn\'t pay KEYS yet; KEYS can\'t be bought."', "P"),
    ("M10 (3b) EN «leaderboards» (NOT-7 B, yeni söz)", PAKET_EN, '"KEYS are earned only from Ranked ranking', '"KEYS are earned only from Ranked\'s leaderboards', "B"),
    ("M11 (3b) hata birleşimi boşluksuz", PAKET_METIN, 't("paket.hata.keysKapali") + " " + keysKaynak(kazanilir: false)', 't("paket.hata.keysKapali") + keysKaynak(kazanilir: false)', "P"),
    ("M12 (3b) başka SKPaket satırında Play", PAKET_TR, '"paket.hata.keysKapali" = "KEYS ile henüz paket açılamaz.";', '"paket.hata.keysKapali" = "KEYS ile henüz Play paketi açılamaz.";', "P"),
    ("M13 (4) etiket değerden önce", EMIR, 'AppLocale.t("trade.sheet.free", P1XSymbol.dolar($0.marketAvailableBalance, dil: AppLocale.paraDili))',
     'AppLocale.t("Available") + " " + P1XSymbol.dolar($0.marketAvailableBalance, dil: AppLocale.paraDili)', "E"),
    ("M14 (4) «—» yanında etiket", EMIR, "} ?? ZeroLaw.unknownTight\n", "} ?? AppLocale.t(\"trade.sheet.free\", ZeroLaw.unknownTight)\n", "E"),
    ("M15 (4) VoiceOver etiketi düştü", EMIR, "                    .accessibilityLabel(serbestMetni)\n", "", "E"),
    ("M16 (4) TR «Kullanılabilir» (NOT-9 B)", LOC_TR, '"trade.sheet.free" = "%@ serbest";', '"trade.sheet.free" = "Kullanılabilir %@";', "B"),
    ("M17 (4) EN SKCoin kardeşinden ayrıştı", LOC_EN, '"trade.sheet.free" = "%@ free";', '"trade.sheet.free" = "%@ free to trade";', "E"),
    ("KONTROL yorum satırı", CARAVAN, "    static func hatRozeti(_ line: String) -> String {", "    // kontrol\n    static func hatRozeti(_ line: String) -> String {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_ONAY290_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-onay290-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4", ))  # .strings kopyada kalır (B)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
