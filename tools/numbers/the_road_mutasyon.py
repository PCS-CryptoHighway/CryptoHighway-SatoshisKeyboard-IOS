#!/usr/bin/env python3
"""
THE ROAD — mutasyon koşusu (F04 iOS yarısı, 2026-09-10) · tools/numbers/the_road_guard.py

  MR1 · VM: `ackStreakCeremony(days: days)` çağrısı silinir          → Y2 (tekrar koruması DB'ye yazılmaz)
  MR2 · VM: `assetIcon: top.markAsset` satırı kalkar                → Y2 (rozet yerine alev)
  MR3 · Hub: karta "Restore streak — 500 Gold" düğmesi eklenir      → Y4 (kayıp satış anına döner)
  MR4 · Hub: `@AppStorage lastMilestonePosted` geri gelir            → Y3 (istemci çıkarımı)
  MR5 · TR: `road.break.dayOne` satırı silinir                       → Y5 (lock-step)
  MR6 · Model: `pendingCeremony` alanı kalkar                        → Y1
  MR7 · Hub: `roadBreakCard(brk)` çağrısı kalkar (kart yetim)        → Y4
  KONTROL · Hub'da yorum değişir                                     → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
MODEL = IOS / "CryptoHighway/Model/SignalProgress.swift"
VM = IOS / "CryptoHighway/ViewModel/SignalViewModel.swift"
HUB = IOS / "CryptoHighway/View/Main/Streak/StreakHubView.swift"
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = IOS / "tools/numbers/the_road_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-the-road"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {p: YEDEK / (p.name + ".orijinal") for p in (MODEL, VM, HUB, TR)}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) == 1, "çıpa %s: %r" % (p.name, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print("M0 (temiz)                                         exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-50s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MR1 · ack çağrısı silinir", "Y2", lambda: degis(VM, "        ackStreakCeremony(days: days)\n    }", "    }"))
    adim("MR2 · assetIcon: top.markAsset → nil (alev)", "Y2", lambda: degis(VM, "assetIcon: top.markAsset\n", "assetIcon: nil\n"))
    adim("MR3 · karta 'Restore streak — 500 Gold' düğmesi", "Y4", lambda: degis(
        HUB,
        "            Text(AppLocale.t(\"road.break.dayOne\"))",
        "            Button { } label: { Text(\"Restore streak — 500 Gold\") }\n            Text(AppLocale.t(\"road.break.dayOne\"))"))
    adim("MR4 · @AppStorage lastMilestonePosted geri gelir", "Y3", lambda: degis(
        HUB,
        "    @State private var streakPulse: Bool = false\n",
        "    @State private var streakPulse: Bool = false\n    @AppStorage(\"streak.milestone.celebrated\") private var lastMilestonePosted: Int = 0\n"))
    adim("MR5 · TR road.break.dayOne silinir", "Y5", lambda: degis(TR, '"road.break.dayOne" = "Bugün birinci gün. Yeniden.";\n', ""))
    adim("MR6 · model pendingCeremony kalkar", "Y1", lambda: degis(MODEL, "    var pendingCeremony: [RoadCeremony]? = nil\n", ""))
    adim("MR7 · roadBreakCard(brk) çağrısı kalkar", "Y4", lambda: degis(
        HUB,
        "                        if let brk = signalVM.roadBreak {\n                            roadBreakCard(brk)\n                        }\n",
        ""))
    adim("KONTROL · yorum değişir", None, lambda: degis(HUB, "// THE ROAD — kırılma gerçeği.", "// THE ROAD — kirilma gercegi (kontrol)."))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · dört dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar, bu betiği nöbet sanıp paralel suite
#   sokar ve kaynak ağacını oyar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/the_road_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
