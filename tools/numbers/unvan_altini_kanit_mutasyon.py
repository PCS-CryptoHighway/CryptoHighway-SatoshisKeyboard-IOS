#!/usr/bin/env python3
"""
MUTASYON SINAVI — `unvan_altini_kanit_guard.py` (sk-k6-birlesim-6 tur 14, 2026-10-08)

  M1 · `isProven` sahipliğe döner (`isComplete`)                → K7
  M2 · köprü kanıt bayrağını sahiplikten yazar                  → K1
  M3 · kuşanma yokken kanıt bayrağı sıfırlanmaz                 → K1
  M4 · plaka yine sahiplik bayrağını okur                       → K2
  M5 · `earnedResolved` hat çivisini atlar                      → K2
  M6 · hesap değişimi kanıt bayrağını silmez                    → K3
  M7 · LFA plakası sahiplikten                                  → K4
  M8 · Kervan plakası sahiplikten                               → K4
  M9 · Dōjō plakası sahiplik köprüsünden (`setTam`)             → K4
  M10 · tören kapsülü koşulsuz altın                            → K5
  M11 · yan menü çipi koşulsuz altın                            → K5
  M12 · duruş odası çipi koşulsuz altın                         → K5
  M13 · CODEX kapısı kayar (çapa kaybı)                         → K5 VAKUM
  M14 · vitrin cilası sahiplikten                               → K6
  KONTROL · vitrin sayaç satırındaki `isComplete` (devre çizgisi, renk değil) → yeşil

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/unvan_altini_kanit_guard.py"
HOST = APP / "Components/Identity/SetCompletionHost.swift"
PLAKA = APP / "NewComponents/Common/IdentityTitleNameplate.swift"
HESAP = APP / "Service/HesapKapsami.swift"
LFA = APP / "View/Main/Game/LFAPlayView.swift"
KERVAN = APP / "View/Main/Terminal/TerminalCaravanView.swift"
DOJO = APP / "View/Main/Identity/DojoHomeView.swift"
TOREN = APP / "Components/Identity/DoctrineInvestitureHost.swift"
MENU = APP / "Components/MainTab/SideMenuView.swift"
ODA = APP / "View/Main/Games/FightArena/StanceChamberView.swift"
ENV = APP / "View/Main/Profile/ProfileSubViews/Inventory.swift"
VITRIN = APP / "Components/Profile/IdentityShowcaseCard.swift"
KORUNAN = [NOBET, HOST, PLAKA, HESAP, LFA, KERVAN, DOJO, TOREN, MENU, ODA, ENV, VITRIN]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 isProven sahiplik", HOST, "        IdentityLadder.kanitli(self, items: items)\n",
     "        isComplete(in: items)\n", "K7"),
    ("M2 köprü sahiplikten", HOST, "set(worn.isProven(in: items), forKey: setProvenKey)",
     "set(worn.isComplete(in: items), forKey: setProvenKey)", "K1"),
    ("M3 sıfırlanmaz", HOST, "            UserDefaults.standard.set(false, forKey: setProvenKey)\n", "", "K1"),
    ("M4 plaka sahiplik bayrağı", PLAKA, "@AppStorage(IdentitySet.setProvenKey) private var koprKanit",
     "@AppStorage(IdentitySet.setCompleteKey) private var koprKanit", "K2"),
    ("M5 hat çivisi düşer", PLAKA, "koprHat == wornRaw && koprKanit", "koprKanit", "K2"),
    ("M6 hesap kapsamı", HESAP, '        "identitySetProven",\n', "", "K3"),
    ("M7 LFA sahiplik", LFA, "            .isProven(in: userVM.userItems) ?? false\n    }",
     "            .isComplete(in: userVM.userItems) ?? false\n    }", "K4"),
    ("M8 Kervan sahiplik", KERVAN, ")?.isProven(in: userVM.userItems) ?? false\n                    )",
     ")?.isComplete(in: userVM.userItems) ?? false\n                    )", "K4"),
    ("M9 Dōjō setTam", DOJO, "IdentityTitleNameplate(earned: worn?.isProven(in: userVM.userItems) ?? false,",
     "IdentityTitleNameplate(earned: setTam,", "K4"),
    ("M10 tören koşulsuz altın", TOREN, "Capsule().fill(kanitli ? Color.brandGold : line.accent.opacity(0.12))",
     "Capsule().fill(Color.brandGold)", "K5"),
    ("M11 menü koşulsuz altın", MENU, "accent: status.kanitli ? Color.brandGold : accent)",
     "accent: Color.brandGold)", "K5"),
    ("M12 oda koşulsuz altın", ODA, "accent: line.isProven(in: userVM.userItems) ? Color.brandGold : line.accent,",
     "accent: Color.brandGold,", "K5"),
    ("M13 CODEX kapısı kayar", ENV, "                if complete {\n", "                if complete == true {\n", "VAKUM"),
    ("M14 cila sahiplik", VITRIN, "(heroSet?.isProven(in: userVM.userItems) ?? false)",
     "(heroSet?.isComplete(in: userVM.userItems) ?? false)", "K6"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, _ = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            return 1
        for ad, p, eski, yeni, iz in MUT:
            once = p.read_bytes()
            degis(p, eski, yeni)
            if p.read_bytes() == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and iz in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        degis(VITRIN, "dash: hs.isComplete(in: userVM.userItems) ? [] : [2, 3]",
              "dash: hs.isComplete(in: userVM.userItems) ? [] : [3, 3]")
        rc, cikti = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL devre çizgisi: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    n = sum(sonuc)
    print(f"{'✅' if all(sonuc) else '🔴'} UNVAN ALTINI KANIT MUTASYON {n}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
