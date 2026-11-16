"""X347 GERİ SAYIM YÜZEYLERİ — mutasyon koşusu (2026-11-16) · tools/numbers/x347_sayac_yuzey_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X347_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x347_sayac_yuzey_guard.py"
C = "CryptoHighway/"
ETIKET = C + "Components/Common/TimeWindowLabel.swift"
ISTEMCI = C + "SK/Servis/SKM3Istemci.swift"
TOREN = C + "SK/Rehber/SKDenemeToreni.swift"
USTBAR = C + "SK/Kabuk/SKUstBar.swift"
SERIT = C + "SK/Kabuk/SKSinyalSeridi.swift"
P09 = C + "SK/Train/SKP09Parcalari.swift"
P14 = C + "SK/Train/SKP14Kosu.swift"
P08 = C + "SK/Train/SKP08Parcalari.swift"
ARENA_ORTAK = C + "SK/Arena/SKArenaOrtak.swift"
ARENA_DUEL = C + "SK/Arena/SKArenaDuelEkrani.swift"
KURUCU = C + "NewComponents/Terminal/FounderCountdownLabel.swift"
ZIRVE = C + "Components/FounderPeak/FounderPeakCardHost.swift"
GOREV = C + "NewComponents/Activity/QuestStripView.swift"
GUNLUK = C + "NewComponents/Activity/DailyChallengeActivityCard.swift"
MASA = C + "SK/Ekranlar/Arcade/SKTurMasasi.swift"
SERI = C + "View/Main/Streak/StreakHubView.swift"
TUR = C + "SK/Train/SKTurDurumu.swift"
ARCADE_KOK = C + "SK/Ekranlar/Arcade/SKArcadeKoku.swift"
EVENTS_KOK = C + "SK/Ekranlar/Events/SKEventsKoku.swift"
ARCADE_SERVIS = C + "SK/Servis/SKArcadeSalonServisi.swift"
KADANS = C + "Utils/CountdownCadence.swift"

MUTANTLAR = [
    # D · deneme çipi + sinema
    ("M1 deneme çipi yine m:ss (kök geri: 25 dk onar saniye atlar)", USTBAR, "SKDenemeKurali.sayacMetni(d.kalanMs)", "SKDenemeKurali.saatMetni(d.kalanMs)", "D"),
    ("M2 deneme saati kapısız (hep saniyeli)", TOREN, "        TimeWindow.sayac(sayacSaniyesi(kalanMs)) { _ in saatMetni(kalanMs) }\n", "        saatMetni(kalanMs)\n", "D"),
    ("M3 deneme saniyesi aşağı yuvarlanır (eşik bir saniye erken)", TOREN, "        Int(max(0, (kalanMs + 999) / 1000))\n", "        Int(max(0, kalanMs / 1000))\n", "D"),
    ("M4 sinema satırı yine durağan", TOREN, "                    TimelineView(.countdown(deadline: bitisAni)) { _ in\n                        let kalan = kalanMs\n",
     "                    Group {\n                        let kalan = kalanMs\n", "D"),
    ("M5 deneme çipi takvimi sabit saniyelik değil, periyodik 10 sn", USTBAR, "TimelineView(.countdown(deadline: denemeBitisi(trial))) { _ in",
     "TimelineView(.periodic(from: .now, by: 10)) { _ in", "D"),
    # R · sinyal şeridi
    ("M6 şerit yine saniyeli `sure` (kök geri)", SERIT, "bicim: SKM3Bicim.geriSayim,\n", "bicim: SKM3Bicim.sure,\n", "R"),
    ("M7 saf blok biçimi kendi seçer", SERIT, "        saniye > 0 ? bicim(saniye) : nil\n", "        saniye > 0 ? SKM3Bicim.sure(saniye) : nil\n", "R"),
    ("M8 saf blok kadans takvimini okur", SERIT, "        guard let k = kalan(saniye, bicim: bicim) else { return nil }\n",
     "        guard let k = kalan(saniye, bicim: bicim) else { return nil }\n        _ = CountdownCadence.fine\n", "R"),
    # P · Train P14 / P08
    ("M9 P14 sıradaki adım yine P06 biçimi", P14, 'value: "NEXT STEP IN"), SKM3Bicim.geriSayim(ms / 1_000))', 'value: "NEXT STEP IN"), SKIkiPlanSunum.sure(ms))', "P"),
    ("M10 P14 bitiş sayacı doğrudan `sure`", P14, 'value: "CAMPAIGN ENDS IN"), SKM3Bicim.geriSayim(ms / 1_000))', 'value: "CAMPAIGN ENDS IN"), SKM3Bicim.sure(ms / 1_000))', "P"),
    ("M11 P08 funding yine P06 biçimi", P08, "SKM3Bicim.geriSayim((g.funding.sonrakiMs - simdiMs) / 1_000)))", "SKIkiPlanSunum.sure(g.funding.sonrakiMs - simdiMs)))", "P"),
    # A · Arena
    ("M12 kurul kesimi yine takvimsiz", ARENA_ORTAK, "                    let kalan = Self.kesimeKalan(an.date)\n", "                    let kalan = Self.kesimeKalan(Date())\n", "A"),
    ("M13 «waited» yine kartın geri sayım takviminde", ARENA_DUEL, "TimelineView(CountdownSchedule(deadline: nil)) { an in\n", "TimelineView(.countdown(deadline: SKM3Istemci.an(vm.kuyruk?.expiresAt))) { an in\n", "A"),
    # G · takvimsiz sayaç
    ("M14 Arcade kökünün takvimi düşer (bileşenler ebeveynsiz)", ARCADE_KOK, "TimelineView(.countdown(deadlines: servis.sayacAnlari)) { baglam in", "SKZamanKabi(servis.sayacAnlari) { baglam in", "G"),
    # C · tek takvim, çok sayaç
    ("M33 takvim yalnız ilk bitişe bakar (en yakın kilit geçince 60 sn adım)", KADANS, "            let hedef = otekiler.isEmpty ? deadline : (otekiler.filter { $0 > next }.min() ?? deadline)\n",
     "            let hedef = deadline\n            _ = otekiler\n", "S"),
    ("M34 takvim geçmiş bitişi de sayar", KADANS, "otekiler.filter { $0 > next }.min()", "otekiler.min()", "S"),
    ("M35 Events kökü tek bitişe bağlı", EVENTS_KOK, "TimelineView(.countdown(deadlines: servis.sayacAnlari)) { baglam in",
     "TimelineView(.countdown(deadline: servis.sayacAnlari.min())) { baglam in", "C"),
    ("M36 Arcade listesi kilitli girişin kapanışını taşımaz", ARCADE_SERVIS, " + [acikGiris.flatMap { SKM3Istemci.an($0.closeAt) }].compactMap { $0 }", "", "C"),
    ("M37 `.countdown(deadlines:)` yalnız en yakını verir", KADANS, "CountdownSchedule(deadline: deadlines.min(), otekiler: deadlines)", "CountdownSchedule(deadline: deadlines.min())", "C"),
    ("M15 tur şeridi sayacı takvimsiz", TUR, "TimelineView(.countdown(deadline: bitis)) { ctx in", "SKZamanKabi(bitis) { ctx in", "G"),
    # L · tek satır
    ("M16 Founder etiketi iki satıra kırılabilir", KURUCU, "                        .skTekSatir()\n                        .accessibilityLabel(AppLocale.t(compact", "                        .accessibilityLabel(AppLocale.t(compact", "L"),
    ("M17 Founder zirve kartı iki satıra kırılabilir", ZIRVE, "                    .skTekSatir()   // X347: «23 sa 59 dk KALDI» kırılmaz\n", "", "L"),
    ("M18 görev şeridi sayacı iki satıra kırılabilir", GOREV, "                    .lineLimit(1)\n                    .accessibilityLabel(DayClock.countdownSesli(from: context.date))\n",
     "                    .accessibilityLabel(DayClock.countdownSesli(from: context.date))\n", "L"),
    ("M19 Günlük Operasyon hapı iki satıra kırılabilir", GUNLUK, "                    .skTekSatir()   // X347: hap içinde «23 sa 59 dk» iki satıra kırılmaz\n", "", "L"),
    ("M20 seri sayfası sayacı iki satıra kırılabilir", SERI, "                    .skTekSatir()   // X347: «23 sa 59 dk» kırılmaz\n", "", "L"),
    ("M21 paylaşılan sayaç satırı tek satır değil", ETIKET, "                .skTekSatir()   // X347: sayaç satırı kırılmaz (tek satır sözleşmesi)\n", "", "L"),
    # E · VoiceOver
    ("M22 tur masası sayacı kısaltmayı okutur", MASA, "                                .accessibilityLabel(SKM3Bicim.kalanSesli(kilit, simdi: simdi))", "                                .accessibilityHidden(false)", "E"),
    ("M23 paylaşılan satır kısaltmayı okutur", ETIKET, "                        .accessibilityLabel(composed(TimeWindow.sesli(secs)))\n", "", "E"),
    ("M24 deneme çipi süreyi söylemez", USTBAR, "                .accessibilityValue(SKDenemeKurali.sayacSesli(d.kalanMs))\n", "", "E"),
    ("M25 Founder etiketi görünen kısaltmayı okutur", KURUCU, "FounderOfferViewModel.countdownSesli(remaining)))\n                    }\n                    .foregroundStyle(Color.brandAmber)\n                } else {",
     "FounderOfferViewModel.countdownText(remaining)))\n                    }\n                    .foregroundStyle(Color.brandAmber)\n                } else {", "E"),
    # S · saf sınav
    ("M26 sesli metin uzakken saniye söyler (kapı düşer)", ETIKET, "        if !duragan, CountdownCadence.saniyeBasilir(kalan: TimeInterval(s)) {\n", "        if !duragan {\n", "S"),
    # (Eşdeğer mutant, listede yok: `sesli`deki dakikaya kırpma sökülünce sınav yeşil kalır — sistem biçimleyicisi bu
    #  birim kümesinde zaten aşağı kırpıyor; kırpma savunmadır, biçimleyici davranışı değişirse S5 «dakika içinde değişiyor» der.)
    ("M27 sesli metin son 5 dakikada saniyesiz", ETIKET, '("-yakin", [.minute, .second])', '("-yakin", [.minute])', "S"),
    ("M28 sesli metin kısaltmalı (görünenin aynısı)", ETIKET, "                f.unitsStyle = .full\n", "                f.unitsStyle = .abbreviated\n", "S"),
    ("M29 P09 SPACE sayacı hep saniyeli", P09, "        TimeWindow.sayac(kalanSaniye(hedefMs, simdi: simdi)) { String(format: \"%02d:%02d\", $0 / 60, $0 % 60) }\n",
     "        { (s: Int) in String(format: \"%02d:%02d\", s / 60, s % 60) }(kalanSaniye(hedefMs, simdi: simdi))\n", "S"),
    ("M30 geriSayim hep saniyeli", ISTEMCI, "        return TimeWindow.sayac(tam) { _ in sure(saniye) }\n", "        _ = tam\n        return sure(saniye)\n", "S"),
    ("M31 uzak biçim saniye basar", ETIKET, "    static func uzak(_ secs: Int) -> String { ledger(secs) }\n", "    static func uzak(_ secs: Int) -> String { hms(secs) }\n", "S"),
    ("KONTROL yorum satırı", ISTEMCI, "enum SKM3Bicim {", "// kontrol\nenum SKM3Bicim {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X347_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x347-mut-") as d:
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
