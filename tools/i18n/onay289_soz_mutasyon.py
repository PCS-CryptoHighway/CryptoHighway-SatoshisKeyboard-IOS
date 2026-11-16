#!/usr/bin/env python3
"""ONAY 289 SÖZ DİLİMİ + X294 — mutasyon koşusu (2026-11-16) · tools/i18n/onay289_soz_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_ONAY289_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/i18n/onay289_soz_guard.py"
TRL = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ENL = "CryptoHighway/Localization/en.lproj/Localizable.strings"
LB = "CryptoHighway/Components/Signal/SignalLeaderboardSheet.swift"
HS = "CryptoHighway/Components/Signal/SignalHistorySection.swift"

KOPYALANAN = [
    "CryptoHighway/Localization",
    "CryptoHighway/Service/BackendService/WalletService.swift",
    "CryptoHighway/ViewModel/UserViewModel.swift",
    "CryptoHighway/View/MainTabView.swift",
    "CryptoHighway/SK/Kabuk/SKKokKatmani.swift",
    "CryptoHighway/SK/Bilgi/icerik-tr/manip.icerik.tr.json",
]
WS = "CryptoHighway/Service/BackendService/WalletService.swift"
UV = "CryptoHighway/ViewModel/UserViewModel.swift"
MT = "CryptoHighway/View/MainTabView.swift"
KK = "CryptoHighway/SK/Kabuk/SKKokKatmani.swift"
TRS = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
TRD = "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict"
END = "CryptoHighway/Localization/en.lproj/Localizable.stringsdict"

MUTANTLAR = [
    ("M1 (1a) eski «Kervan»", "CryptoHighway/Localization/tr.lproj/KeyNetwork.strings", "Caravan onları", "Kervan onları", "B"),
    ("M2 (1b) KERVANA değişir", TRS, '"trade.success.toCaravan" = "KERVANA";', '"trade.success.toCaravan" = "CARAVAN\'A";', "B"),
    ("M3 (2a) yazanın RET baytı", TRS, '"signal.barbell.toast.held" = "Barbell Hâlâ AÇIK";', '"signal.barbell.toast.held" = "Barbell Strategy AÇIK";', "B"),
    ("M4 (4) eski «Store alımı»", "CryptoHighway/Localization/tr.lproj/SKUyanis.strings", '"Mağaza alımı"', '"Store alımı"', "B"),
    ("M5 (2b) TR düz cümle (harf düzeni)", TRD, "%d Pozisyonu Kapatacak Canlı Fiyat Yok", "%d pozisyonu kapatacak canlı fiyat yok", "B"),
    ("M6 (2b) EN one düşer", END, "\t\t\t<key>one</key>\n\t\t\t<string>%d Position</string>\n", "", "B"),
    ("M7 (2b) stringsdict'te kaçış \\n", TRD, "<string>%#@p@</string>\n\t\t<key>p</key>\n\t\t<dict>\n\t\t\t<key>NSStringFormatSpecTypeKey</key>\n\t\t\t<string>NSStringPluralRuleType</string>\n\t\t\t<key>NSStringFormatValueTypeKey</key>\n\t\t\t<string>d</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%d Pozisyonu",
     "<string>%#@p@</string>\n\t\t<key>p</key>\n\t\t<dict>\n\t\t\t<key>NSStringFormatSpecTypeKey</key>\n\t\t\t<string>NSStringPluralRuleType</string>\n\t\t\t<key>NSStringFormatValueTypeKey</key>\n\t\t\t<string>d</string>\n\t\t\t<key>other</key>\n\t\t\t<string>Barbell Hâlâ AÇIK\\n%d Pozisyonu", "B"),
    ("M8 X294 alan zorunlu olur", WS, "let stillOpen: [StillOpenRow]?", "let stillOpen: [StillOpenRow]", "K"),
    ("M9 X294 çoğul AppLocale.t ile", WS, 'AppLocale.plural("signal.barbell.toast.heldReason", kalan)', 'AppLocale.t("signal.barbell.toast.heldReason")', "K"),
    ("M10 X294 bildirim istenen moddan (eski hâl)", WS, "        if kalan > 0 {", "        if false {", "K"),
    ("M11 X294 cevap okunmaz", UV, "                acikKalan = response.data.acikKalanSayisi\n", "", "K"),
    ("M12 X294 bildirim stillOpen taşımaz", UV, 'if !isActivated && acikKalan > 0 { bilgi["stillOpen"] = acikKalan }', "", "K"),
    ("M13 Classic çözümleyiciyi atlar", MT, "BarbellBildirimi.cozumle(notification.userInfo)", '(notification.userInfo?["x"] as? (metin: String, acik: Bool))', "K"),
    ("M14 SK çözümleyiciyi atlar", KK, "BarbellBildirimi.cozumle(n.userInfo)", '(n.userInfo?["x"] as? (metin: String, acik: Bool))', "K"),
    ("M15 çözümleme sayımı bozulur", WS, "var acikKalanSayisi: Int { stillOpen?.count ?? 0 }", "var acikKalanSayisi: Int { 0 }", "K"),
    ("M16 sayım dar değişir (D yakalar)", WS, "    struct StillOpenRow: Decodable {\n        let symbol: String?", "    struct StillOpenRow: Decodable {\n        let symbol: String", "D"),
    ("M17 (1c) eski «kervanını»", "CryptoHighway/Localization/tr.lproj/Harita.strings", "Terminal Caravan'ı açar", "Terminal kervanını açar", "B"),
    ("M18 (3c) ⓘ eski «Maliyet:»", "CryptoHighway/SK/Bilgi/icerik-tr/manip.icerik.tr.json", '"Bedel: 1x kaldıraç', '"Maliyet: 1x kaldıraç', "B"),
    ("KONTROL yorum satırı", WS, "/// Açık kalan satır;", "/// Açık kalan satır (kontrol);", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_ONAY289_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-onay289-mut-") as d:
        kopya = Path(d)
        for g in KOPYALANAN:
            k, h = KOK / g, kopya / g
            h.parent.mkdir(parents=True, exist_ok=True)
            if k.is_dir():
                shutil.copytree(k, h)
            else:
                shutil.copy2(k, h)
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
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
