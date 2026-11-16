#!/usr/bin/env python3
"""ONAY 288 SÖZ DİLİMİ — mutasyon koşusu (2026-11-16) · tools/i18n/onay288_soz_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_ONAY288_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/i18n/onay288_soz_guard.py"
TRL = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ENL = "CryptoHighway/Localization/en.lproj/Localizable.strings"
KOPYA_G = "tools/i18n/tr_etiket_kopyasi_guard.py"

TRF = "CryptoHighway/Localization/tr.lproj/Footing.strings"
PEND = "ContentPacks/durus-hafizasi/Footing.tr.strings.pending"
ICER = "ContentPacks/durus-hafizasi/durus-hafizasi-icerik.json"
DMUT = "tools/numbers/durus_hafizasi_mutasyon.py"

KOPYALANAN = [
    "CryptoHighway/Localization",
    KOPYA_G,
    PEND, ICER, DMUT,
    "CryptoHighway/View/Main/Game/LFAPlayView.swift",
    "CryptoHighway/View/Main/Games/GamesHubView.swift",
    "CryptoHighway/SK/BtcFall/SKBtcFallHubKarti.swift",
]
HUB = "CryptoHighway/View/Main/Games/GamesHubView.swift"
BTK = "CryptoHighway/SK/BtcFall/SKBtcFallHubKarti.swift"
LFA = "CryptoHighway/View/Main/Game/LFAPlayView.swift"
KMARK = "    // i18n:[K] — koç havuzu, ustanın sesi EN-kanonik (K4 hükmü; Onay 288 G10 F3).\n"

MUTANTLAR = [
    ("M1 line1 eski EN baytına döner", TRL, '"lfa.mantra.line1" = "SAYMAYI BIRAK";', '"lfa.mantra.line1" = "STOP COUNTING";', "B"),
    ("M2 line2 yaklaşık söz", TRL, '"lfa.mantra.line2" = "SADECE SALDIR";', '"lfa.mantra.line2" = "SADECE SALDIR!";', "B"),
    ("M3 line1 küçük harf ı/i kayması", TRL, '"lfa.mantra.line1" = "SAYMAYI BIRAK";', '"lfa.mantra.line1" = "SAYMAYI BİRAK";', "B"),
    ("M4 EN line2 değişir", ENL, '"lfa.mantra.line2" = "JUST ATTACK";', '"lfa.mantra.line2" = "ATTACK";', "B"),
    ("M5 line1 kaydı silinir", TRL, '"lfa.mantra.line1" = "SAYMAYI BIRAK";\n', "", "V1"),
    ("M6 [K] yorumu line1/2'yi yeniden anar", TRL,
     "//   fight.bout.firstRule (1. Kural'ın",
     "//   lfa.mantra.line1/line2 (Reader mantrası) ·\n//   fight.bout.firstRule (1. Kural'ın", "K"),
    ("M7 kopya muafiyeti geri gelir", KOPYA_G, "ISTISNA = {\n",
     'ISTISNA = {\n    "lfa.mantra.line1": "bayat",\n', "K"),
    ("M8 wrote eski EN baytına döner", TRF, '"footing.mantra.wrote" = "BUNU SEN YAZDIN.";', '"footing.mantra.wrote" = "YOU WROTE THIS.";', "B"),
    ("M9 paket canlı tablodan ayrışır", PEND, '"footing.mantra.wrote" = "BUNU SEN YAZDIN.";', '"footing.mantra.wrote" = "YOU WROTE THIS.";', "K"),
    ("M10 wrote mantralar_K'ye geri girer", ICER, '"mantralar_K": [\n',
     '"mantralar_K": [\n      {"anahtar": "footing.mantra.wrote", "EN": "YOU WROTE THIS.", "not": "x"},\n', "K"),
    ("M11 wrote cevrilenler'den düşer", ICER, '      "footing.mantra.wrote",\n', "", "K"),
    ("M12 m15 onaylı baytı ihlal sayar", DMUT, "'\"footing.mantra.remembers\" = \"BİR DİZİLİM HATIRLAR. KALDIRMAZ.\";'",
     "'\"footing.mantra.wrote\" = \"BUNU SEN YAZDIN.\";'", "K"),
    ("M13 TR Footing mührü düşer", TRF, '/* [K] */ "footing.mantra.remembers"', '"footing.mantra.remembers"', "K"),
    ("M14 EN Kanit mührü düşer", "CryptoHighway/Localization/en.lproj/Kanit.strings", '/* [K] */ "kanit.mantra"', '"kanit.mantra"', "K"),
    ("M15 TR Sicil mührü önceki satıra kayar", "CryptoHighway/Localization/tr.lproj/Sicil.strings",
     '/* [K] */ "sicil.mantra"', '/* [K] */\n"sicil.mantra"', "K"),
    ("M16 mühürlü değer TR'de çevrilir", "CryptoHighway/Localization/tr.lproj/Footing.strings",
     '/* [K] */ "footing.mantra.neverStands" = "THE GAME NEVER STANDS FOR YOU.";',
     '/* [K] */ "footing.mantra.neverStands" = "OYUN ASLA SENİN YERİNE DURMAZ.";', "B"),
    ("M17 mühür satırı silinir", "CryptoHighway/Localization/en.lproj/Sicil.strings", '/* [K] */ "sicil.mantra"', '// "sicil.mantra"', "V1"),
    ("M18 Idle havuzunun mührü düşer", LFA, KMARK + "    private let coachIdlePrompts", "    private let coachIdlePrompts", "K"),
    ("M19 Hard havuzunun mührü bir satır yukarı kayar", LFA, KMARK + "    private let coachHardPrompts",
     KMARK + "\n    private let coachHardPrompts", "K"),
    ("M20 Active havuzunun adı değişir (kör kapı)", LFA, "private let coachActivePrompts: [String] = [",
     "private let coachActivePromptsV2: [String] = [", "V1"),
    ("M21 threeOrders eski «tarikat» baytı", TRL, '"orders.threeOrders" = "ÜÇ ORDER";', '"orders.threeOrders" = "ÜÇ TARİKAT";', "B"),
    ("M22 threeOrders TR yereliyle büyütülmüş ad", TRL, '"orders.threeOrders" = "ÜÇ ORDER";', '"orders.threeOrders" = "ÜÇ ORDERİ";', "B"),
    ("M23 kart başlığı çıplak MERGEFALL'a döner", HUB, 'title: SKBtcFallMetin.t("btcfall.play.title"),', 'title: "MERGEFALL",', "K"),
    ("M24 kart başlığı Merge Fall'un anahtarı", HUB, 'title: SKBtcFallMetin.t("btcfall.play.title"),', 'title: AppLocale.t("mf.play.title"),', "K"),
    ("M25 açık hâlde üst satır geri gelir", BTK, "                    Text(verbatim: title)\n",
     '                    Text(verbatim: SKBtcFallMetin.t("btcfall.play.title"))\n                        .rdlYazi(.bolum)\n                    Text(verbatim: title)\n', "K"),
    ("M26 TR modül adı çevrilir", "CryptoHighway/Localization/tr.lproj/SKBtcFall.strings",
     '"btcfall.play.title" = "BTC FALL";', '"btcfall.play.title" = "BTC DÜŞÜŞÜ";', "B"),
    ("M27 çekmece KARAVAN'a döner (K-3)", TRL, '"sk.cekmece.caravan" = "CARAVAN";', '"sk.cekmece.caravan" = "KARAVAN";', "B"),
    ("M28 çekmece LOCKER'a döner", TRL, '"sk.cekmece.locker" = "KAZANIM DOLABI";', '"sk.cekmece.locker" = "LOCKER";', "B"),
    ("M29 EN locker değişir", ENL, '"sk.cekmece.locker" = "LOCKER";', '"sk.cekmece.locker" = "PROOF LOCKER";', "B"),
    ("KONTROL değer dışı yorum", TRL, "// Onay 288 G10 F6:", "// Onay 288 · G10 F6:", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_ONAY288_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-onay288-mut-") as d:
        kopya = Path(d)
        for g in KOPYALANAN:
            k = KOK / g
            h = kopya / g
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
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
