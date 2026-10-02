#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
REWARDS + SEFER — TR'DE İNGİLİZCE YOK, P1X ADI YOK (elle doğrulama K4, 2026-10-02)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
TR'de Rewards ekranı sabit İngilizce basıyordu ("REWARDS", "DURATION",
"REWARD", "PLAYERS", "7d"), ödül "70 P1X" diyordu; Sefer "P1X/h" ve toplamı
"N P1X" basıyordu. KARAR: P1X adı oyuncuya görünmez (sanal $, 100 P1X = $1).
Ölçüldü: Rewards ödülü Server `reward.service.ts` → `depositFunds` →
`p1xBalance` (alan adı `…Usd`, birimi P1X) ⇒ 70 → "$0.70".

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  D1 Rewards görünümünde etiket literali yok: `Text("…")` büyük harf literal
     ve `infoChip(label: "…")` yok; etiketler `rewards.*` anahtarından.
  D2 Anahtarlar EN + TR Localizable'da var; TR değeri EN'den farklı (çeviri).
  D3 Ödül `formattedReward` P1X sözcüğü basmaz; `SKCoinPara.dolarMetni` ile $.
  D4 Sefer görünümünde Swift literali olarak "P1X" yok; para `SeferDolar` ile;
     `SKParaCipi(... birim: .p1x` yok.
  D5 `sefer.rate.perHour` EN + TR Sefer.strings + SeferMetin yedeğinde.
  VAKUM: dosya yoksa ya da anahtar listesi boşsa çıkış 2.

Kullanım:  python3 tools/i18n/odul_sefer_dil_guard.py   · Çıkış 0/1/2
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz, strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
REWARDS = UYG / "View/Main/Profile/ProfileSubViews/RewardsView.swift"
SERVIS = UYG / "Service/BackendService/RewardService.swift"
SEFER = UYG / "Components/Sefer/SeferView.swift"
SEFER_METIN = UYG / "Components/Sefer/SeferMetin.swift"
LOC = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
SEFER_TAB = {d: UYG / f"Localization/{d}.lproj/Sefer.strings" for d in ("en", "tr")}
ANAHTARLAR = ["rewards.title", "rewards.info.duration", "rewards.info.days",
              "rewards.info.reward", "rewards.info.players"]


def main():
    for p in (REWARDS, SERVIS, SEFER, SEFER_METIN, *LOC.values(), *SEFER_TAB.values()):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p.relative_to(KOK)); return 2
    if not ANAHTARLAR:
        print("🔴 VAKUM: anahtar listesi boş"); return 2
    ihlal = []
    rw = yorumsuz(REWARDS.read_text(encoding="utf-8"))
    for m in re.finditer(r'Text\("([A-Z][A-Z ]{2,})"\)|infoChip\(label: "([^"]+)"', rw):
        ihlal.append("D1 RewardsView sabit İngilizce etiket: %r" % (m.group(1) or m.group(2)))
    for a in ANAHTARLAR:
        if '"%s"' % a not in rw:
            ihlal.append("D1 RewardsView `%s` anahtarını çağırmıyor" % a)
    tab = {d: strings_kayitlari(p.read_text(encoding="utf-8")) for d, p in LOC.items()}
    for a in ANAHTARLAR:
        en, tr = tab["en"].get(a), tab["tr"].get(a)
        if en is None or tr is None:
            ihlal.append("D2 `%s` EN/TR Localizable'da yok" % a)
        elif en == tr:
            ihlal.append("D2 `%s` TR değeri EN ile aynı (%r) — çevrilmemiş" % (a, tr))
    sv = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    fr = re.search(r"var formattedReward: String \{(.*?)\n    \}", sv, re.S)
    if not fr:
        ihlal.append("D3 `formattedReward` bulunamadı (ölçülemedi = kırmızı)")
    elif "P1X" in fr.group(1) or "SKCoinPara.dolarMetni" not in fr.group(1):
        ihlal.append("D3 ödül P1X adıyla basılıyor / $ biçiminden geçmiyor")
    sf = yorumsuz(SEFER.read_text(encoding="utf-8"))
    for m in re.finditer(r'"[^"\n]*P1X[^"\n]*"', sf):
        ihlal.append("D4 SeferView literalinde P1X: %s" % m.group(0))
    if "birim: .p1x" in sf:
        ihlal.append("D4 SeferView para çipi `.p1x` biriminde")
    if sf.count("SeferDolar.") < 5:
        ihlal.append("D4 SeferView para sayılarını `SeferDolar` ile basmıyor (%d < 5)" % sf.count("SeferDolar."))
    for d, p in SEFER_TAB.items():
        if "sefer.rate.perHour" not in strings_kayitlari(p.read_text(encoding="utf-8")):
            ihlal.append("D5 `sefer.rate.perHour` %s Sefer.strings'te yok" % d.upper())
    if '"sefer.rate.perHour"' not in SEFER_METIN.read_text(encoding="utf-8"):
        ihlal.append("D5 `sefer.rate.perHour` SeferMetin yedeğinde yok")
    if ihlal:
        print("🔴 REWARDS/SEFER DİL — %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   · " + i)
        return 1
    print("✅ REWARDS/SEFER DİL TEMİZ — %d anahtar EN≠TR · ödül $ · Sefer P1X literal 0 · SeferDolar %d"
          % (len(ANAHTARLAR), sf.count("SeferDolar.")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
