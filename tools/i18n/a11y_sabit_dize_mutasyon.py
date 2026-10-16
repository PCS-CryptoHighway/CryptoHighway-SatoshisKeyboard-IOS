#!/usr/bin/env python3
"""
MUTASYON SINAVI — a11y_sabit_dize_guard.py (iOS Blok 132, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Yeşil kalması gerekenler (`yasa=None`) nöbetin
yorum ve yedek dizeye takılmadığını ölçer.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
⚠ Koşarken aynı ağaçta düzenleme ya da derleme yapma: mutant okunur.
"""
from __future__ import annotations
import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("a11y_sabit_dize_guard.py")
DEFTER = Path(__file__).with_name("a11y_onaysiz_tr.txt")
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
# Blok 156: a11y.chains.of / quests.claimed / relics.owned çoğul girişi (stringsdict, TR tek biçim).
TR_SD = UYG / "Localization" / "tr.lproj" / "Localizable.stringsdict"
DAILY = UYG / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"
QUEST = UYG / "NewComponents" / "Activity" / "QuestStripView.swift"
ACH = UYG / "View" / "Main" / "Achievements" / "AchievementsView.swift"
AJAN = UYG / "SK" / "Terminal" / "SKAjanPaneli.swift"
USTBAR = UYG / "SK" / "Kabuk" / "SKUstBar.swift"
ARCADE = UYG / "SK" / "Ekranlar" / "Arcade" / "SKArcadeBilesenleri.swift"
LASER = UYG / "SK" / "Lfk" / "SKLaserEkrani.swift"
KLAVYE = UYG / "SK" / "Klavye" / "SKKlavyeSanati.swift"
HIGHWATER = UYG / "Components" / "ParallelLanes" / "HighWaterHall.swift"

MUTASYONLAR = [
    ("K1 Daily Challenge zincir sayacı sabit İngilizceye döner", "A1", DAILY,
     'AppLocale.t("a11y.chains.zero", s.targetChain))', '"No chains yet, target \\(s.targetChain)")'),
    ("K2 Text(verbatim:) İngilizce etiket", "A1", AJAN,
     'Text(AppLocale.t("sk.ajan.kapat.a11y", value: "Close the AI panel"))', 'Text(verbatim: "Close the AI panel")'),
    ("K3 örtük LocalizedStringKey, tabloda olmayan söz", "A1", USTBAR,
     'AppLocale.t("sk.bar.menu", value: "Menu")', '"Menu"'),
    ("K4 ipucu üçlüsünde sabit dal", "A1", ARCADE,
     'AppLocale.t("sk.arcade.miktar.sabit", value: "Stake is set for this round")', '"Stake is set for this round"'),
    ("K5 kapanış (closure) içinde sabit söz", "A1", ACH,
     'AppLocale.t("a11y.target.zero", ach.threshold)', '"Not started, target \\(ach.threshold)"'),
    ("K6 UIKit atamasında sabit söz", "A1", LASER,
     'v.accessibilityLabel = SKLfkMetin.t("laser.a11y.keyboard")', 'v.accessibilityLabel = "Keyboard"'),
    ("K7 TR satırı düşer (anahtar TR'de yok)", "A2", TR,
     '"a11y.chains.zero" = "Henüz zincir yok, hedef %d";\n', ""),
    ("K8 kodda anahtar yazım hatası", "A2", QUEST,
     'AppLocale.t("a11y.quests.zero")', 'AppLocale.t("a11y.quest.zero")'),
    ("K9 onaysız TR satırı EN kopyası", "A3", TR_SD,
     "<string>%2$d relic içinden %1$d elde</string>", "<string>%1$d of %2$d relics owned</string>"),
    ("K10 onaylı satır deftere geri döner (Blok 212 · onay 71)", "A3", DEFTER,
     "\n# Blok 212 (", "\na11y.relics.owned\n# Blok 212 ("),
    ("K19 onaylı değer sapar (onay 71 ONAYLI)", "A3", TR_SD,
     "<string>%2$d relic içinden %1$d elde</string>", "<string>%2$d relic arasından %1$d elde</string>"),
    ("K11 istisnanın dizesi değişir (bayat istisna)", "A4", KLAVYE,
     'Text(verbatim: "Satoshi\'s Keyboard")', 'Text(verbatim: "Satoshi’s Keyboard")'),
    ("K12 modifier deseni bozulur (vakum)", "A5", NOBET,
     '(?:Label|Hint|Value|Action|CustomContent|InputLabels)\\s*\\("', '(?:LabelX)\\s*\\("'),
    ("K13 HighWater cümlesi bir argüman eksik", "A6", HIGHWATER,
     'ParallelLanesMetin.tf("highwater.a11y.rung", basligi(olcu, okuma),\n'
     '                                         "\\(now)", "\\(next)", "\\(toGo)")',
     'ParallelLanesMetin.tf("highwater.a11y.rung", "\\(now)", "\\(next)", "\\(toGo)")'),
    ("K14 argüman içindeki yorum sayılmaz (yeşil kalmalı)", None, DAILY,
     '? AppLocale.plural("a11y.chains.of", s.currentChain, s.targetChain)',
     '? AppLocale.plural("a11y.chains.of", s.currentChain, s.targetChain) // eski: "3 of 12 chains"'),
    ("K15 value: yedeği İngilizce kalır (yeşil kalmalı)", None, USTBAR,
     'AppLocale.t("sk.bar.menu", value: "Menu")', 'AppLocale.t("sk.bar.menu", value: "Open the menu")'),
    ("K16 EN'de olmayan 'hedef' geri gelir (Blok 143)", "A7", TR_SD,
     "<string>%2$d relic içinden %1$d elde</string>", "<string>%1$d relic elde, hedef %2$d</string>"),
    ("K17 kesmeli sözcükle ekli kesir (motor '2'yi' basar)", "A7", TR_SD,
     "<string>%2$d relic içinden %1$d elde</string>", "<string>%2$d relic'in %1$d'i elde</string>"),
    ("K18 anahtarı target olan satırda 'hedef' serbest (yeşil kalmalı)", None, TR,
     '"a11y.target.zero" = "Başlamadı, hedef %d";', '"a11y.target.zero" = "Henüz başlamadı, hedef %d";'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            tamam = rc == 0
            print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            tamam = rc == 1 and f"\n  {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        if not tamam:
            print("   " + cikti.strip().replace("\n", "\n   ")[:600])
        kotu += 0 if tamam else 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
