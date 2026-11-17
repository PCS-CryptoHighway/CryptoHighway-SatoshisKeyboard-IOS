"""X341 SAYAÇ METNİ / KADANS — mutasyon koşusu (2026-11-16) · tools/numbers/x341_sayac_kadans_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X341_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x341_sayac_kadans_guard.py"
KADANS = "CryptoHighway/Utils/CountdownCadence.swift"
ETIKET = "CryptoHighway/Components/Common/TimeWindowLabel.swift"
GUNSAATI = "CryptoHighway/Utils/DayClock.swift"
GUNLUK_VM = "CryptoHighway/ViewModel/DailyChallengeViewModel.swift"
DONUS_VM = "CryptoHighway/ViewModel/DailyReturnViewModel.swift"
KURUCU_VM = "CryptoHighway/ViewModel/FounderOfferViewModel.swift"
ISTEMCI = "CryptoHighway/SK/Servis/SKM3Istemci.swift"
ROYALE = "CryptoHighway/SK/Arena/SKArenaRoyaleEkrani.swift"
REJIM = "CryptoHighway/SK/Train/Kalip/SKKalipRejim.swift"
P09 = "CryptoHighway/SK/Train/SKP09Parcalari.swift"
P08 = "CryptoHighway/SK/Train/SKP08Parcalari.swift"
YAYMA = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
USTBAR = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
TAKVIM_GORUNUMU = "CryptoHighway/View/Main/LiveEventCalendarView.swift"

MUTANTLAR = [
    ("M1 metin her zaman saniye basar (kök geri)", KADANS, "        interval(remaining: kalan) <= fine\n", "        true\n", "S"),
    ("M2 saniye 1 sa'in altında basılır (10 sn bandında donar)", KADANS, "        interval(remaining: kalan) <= fine\n",
     "        interval(remaining: kalan) <= medium\n", "S"),
    ("M3 tablo düzleşir: adım hep 1 sn (ac47e230'un yolu, sabitler yerinde)", KADANS, "        guard base > fine else { return base }\n",
     "        guard base > fine, remaining < 0 else { return fine }\n", "S"),
    ("M4 hiza yok: dakika metni tikte dönmez", KADANS, "var adim = remaining.truncatingRemainder(dividingBy: base) + hiza",
     "var adim = base", "S"),
    ("M5 eşik kırpması düşer", KADANS, "        return max(fine, min(adim, remaining - esik))", "        return max(fine, adim)", "S"),
    ("M6 TimeWindow.sayac hep saniyeli", ETIKET, "? yakin(secs) : uzak(secs)", "? yakin(secs) : yakin(secs)", "T"),
    ("M7 TimeWindowLabel satırı çekirdeği atlar", ETIKET, "row(text: composed(TimeWindow.sayac(secs, yakin: format)))",
     "row(text: composed(TimeWindow.text(secs, format: format)))", "T"),
    ("M8 Günlük Operasyon metni yine SS:DD:SS", GUNLUK_VM, "        return TimeWindow.sayac(secs)\n", "        return TimeWindow.clock(secs)\n", "T"),
    ("M9 Daily Return metni yine SS:DD:SS", DONUS_VM, "        return TimeWindow.sayac(Int(s))\n", "        return TimeWindow.clock(Int(s))\n", "T"),
    ("M10 Founder metni yine SS:DD:SS", KURUCU_VM, "        TimeWindow.sayac(Int(remaining))\n", "        TimeWindow.clock(Int(remaining))\n", "T"),
    ("M11 DayClock kendi saniyeli biçimi", GUNSAATI, "        TimeWindow.sayac(Int(timeUntilReset(from: now)))\n",
     "        let total = Int(timeUntilReset(from: now))\n        return String(format: \"%02d:%02d:%02d\", total / 3600, (total % 3600) / 60, total % 60)\n", "T"),
    ("M12 SKM3Bicim.kalan doğrudan sure", ISTEMCI, "        return geriSayim(bitis.timeIntervalSince(simdi))", "        return sure(bitis.timeIntervalSince(simdi))", "T"),
    ("M13 SKM3Bicim.geriSayim hep saniyeli", ISTEMCI, "        return TimeWindow.sayac(tam) { _ in sure(saniye) }", "        return sure(saniye)", "T"),
    ("M14 P09 SPACE sayacı çekirdek kapısız", P09, "TimeWindow.sayac(kalanSaniye(hedefMs, simdi: simdi)) { String(",
     "[kalanSaniye(hedefMs, simdi: simdi)].map { String(", "T"),
    ("M15 Arena Royale sayacı doğrudan sure", ROYALE, "kalan.map { SKM3Bicim.geriSayim($0) }", "kalan.map { SKM3Bicim.sure($0) }", "T"),
    ("M16 P09 SPACE sayacı yine kurulumda donan kadans", REJIM,
     "SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: hedef / 1_000))) { t in",
     "TimelineView(.periodic(from: .now, by: CountdownCadence.interval(remaining: (hedef / 1_000) - Date().timeIntervalSince1970))) { t in", "P"),
    ("M17 P06 sayacı yine P06 biçimi (kapanan borç)", YAYMA, "Text(verbatim: kalanMs > 0 ? SKM3Bicim.geriSayim(kalanMs / 1_000)",
     "Text(verbatim: kalanMs > 0 ? SKIkiPlanSunum.sure(kalanMs)", "K"),
    # X347 — kapanan borç geri gelmez; uzak biçim ve kapı tek yerde.
    ("M18 P08 funding sayacı yine P06 biçimi (kapanan borç)", P08, "SKM3Bicim.geriSayim((g.funding.sonrakiMs - simdiMs) / 1_000)))",
     "SKIkiPlanSunum.sure(g.funding.sonrakiMs - simdiMs)))", "K"),
    ("M19 deneme çipi yine m:ss (kapanan borç)", USTBAR, "SKDenemeKurali.sayacMetni(d.kalanMs)", "SKDenemeKurali.saatMetni(d.kalanMs)", "K"),
    ("M20 uzak biçim ikinci yerde (kapı `ledger`ı doğrudan basar)", ETIKET, "? yakin(secs) : uzak(secs)", "? yakin(secs) : ledger(secs)", "T"),
    ("M21 uzak biçim tek satır değil", ETIKET, "static func uzak(_ secs: Int) -> String { secs < 3_600 ? SureBirimi.dakika(max(0, secs) / 60) : ledger(secs) }",
     "static func uzak(_ secs: Int) -> String { hms(secs) }", "U"),
    ("M22 kapı ikinci yerde (geriSayim kendi dalını kurar)", ISTEMCI, "        return TimeWindow.sayac(tam) { _ in sure(saniye) }",
     "        return CountdownCadence.saniyeBasilir(kalan: TimeInterval(tam)) ? sure(saniye) : TimeWindow.uzak(tam)", "U"),
    ("M24 durağan satır biçimi kendi seçer (varsayılan `.ledger`)", TAKVIM_GORUNUMU, "bicim: (Int) -> String = TimeWindow.uzak", "bicim: (Int) -> String = TimeWindow.ledger", "U"),
    ("M23 canlı sayaç `.ledger`ı doğrudan basar", ROYALE, "kalan.map { SKM3Bicim.geriSayim($0) }", "kalan.map { TimeWindow.ledger(Int($0)) }", "U"),
    ("M25 bilinmeyen bitişte takvim yine saniyelik (X347b)", KADANS, "            if durur { return nil }\n", "", "S"),
    ("M26 saniyelik bayrağı etkisiz (geçen süre donar)", KADANS, "        let durur = deadline == nil && !saniyelik\n", "        let durur = deadline == nil\n", "S"),
    ("M27 kimlik aşağı yuvarlar (kırpılmış kalanla kurulan bitiş her gövdede kimlik değiştirir)", KADANS, "$0.timeIntervalSince1970.rounded(.up)", "$0.timeIntervalSince1970.rounded(.down)", "S"),
    ("M28 kimlik bitişin değerini görmez", KADANS, "var kimlik: Double? { deadline.map { $0.timeIntervalSince1970.rounded(.up) } }", "var kimlik: Double? { deadline.map { _ in 0 } }", "S"),
    ("KONTROL yorum satırı", KADANS, "enum CountdownCadence {", "// kontrol\nenum CountdownCadence {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X341_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x341-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4", "*.strings", "*.stringsdict"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"🔴 {ad}: çapa {t.count(eski)} kez ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            if beklenen is None:
                ok = k == 0
                son = c.splitlines()[-1][:100] if c else ""
            else:
                isabet = [l for l in c.splitlines() if l.strip().startswith(beklenen + " ")]
                ok = k != 0 and bool(isabet)
                son = (isabet[0] if isabet else (c.splitlines()[-1] if c else ""))[:120]
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
