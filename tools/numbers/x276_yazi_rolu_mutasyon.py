#!/usr/bin/env python3
"""X276 SIGNAL VE SOHBET YAZISI ROLDEN — mutasyon koşusu (2026-11-15) · tools/numbers/x276_yazi_rolu_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X276_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x276_yazi_rolu_guard.py"
SIG = "CryptoHighway/View/Main/Signal/Signal.swift"
PRB = "CryptoHighway/Components/Signal/Probabilities.swift"
HIS = "CryptoHighway/Components/Signal/SignalHistorySection.swift"
LDB = "CryptoHighway/Components/Signal/SignalLeaderboardSheet.swift"
APP = "CryptoHighway/NewComponents/Sheets/ApplySignalSheet.swift"
DUN = "CryptoHighway/View/Main/Chat/WorldChatParcalari.swift"
DM = "CryptoHighway/View/Main/Chat/DirectMessageView.swift"

MUTANTLAR = [
    # Y1
    ("M1 Signal başlığı Inter'e döner", SIG, "Text(verbatim: signalVM.signalData.map { SignalEgilim.etiket($0.marketTrend) } ?? \"—\")   // veri yokken trend UYDURULMAZ (\"No Trend\" bir iddiaydı) · değer dile göre (YÜKSELİŞ/DÜŞÜŞ/YATAY)\n                    .rdlYazi(.buyukDeger)",
     "Text(verbatim: signalVM.signalData.map { SignalEgilim.etiket($0.marketTrend) } ?? \"—\")   // veri yokken trend UYDURULMAZ (\"No Trend\" bir iddiaydı) · değer dile göre (YÜKSELİŞ/DÜŞÜŞ/YATAY)\n                    .font(.inter(normalize(14), weight: .bold))", "Y1"),
    ("M2 eksen sistem yazısı", PRB, "Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni).skTekSatir()",
     "Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))\n                                .font(.system(size: normalize(9), weight: .bold))", "Y1"),
    ("M3 sıralama sayfası ölçekli Inter", LDB, "Text(AppLocale.t(\"signal.leaderboard.empty\"))\n                        .rdlYazi(.satirMetni)",
     "Text(AppLocale.t(\"signal.leaderboard.empty\"))\n                        .font(.interOlcekli(14, relativeTo: .body))", "Y1"),
    ("M4b boş hâl bileşeni Inter", "CryptoHighway/Components/CryptoMarket/Positions/EmptyListView.swift",
     "            Text(subtitle)\n                .rdlYazi(.satirMetni)",
     "            Text(subtitle)\n                .font(.inter(normalize(13), weight: .regular))", "Y1"),
    ("M4 Signal'den açılan sayfa Inter", APP, "Text(AppLocale.t(\"Review Signal\"))\n                .rdlYazi(.kartBasligi)",
     "Text(AppLocale.t(\"Review Signal\"))\n                .font(.inter(normalize(24), weight: .bold))", "Y1"),
    # Y2
    ("M5 sohbet satırı Inter", DUN, "Text(verbatim: mesaj.body)\n                .rdlYazi(.satirMetni)\n                .foregroundStyle(Color.rdlMetin)\n                .fixedSize(horizontal: false, vertical: true)\n        }",
     "Text(verbatim: mesaj.body)\n                .font(.inter(normalize(13), weight: .medium))\n                .foregroundStyle(Color.rdlMetin)\n                .fixedSize(horizontal: false, vertical: true)\n        }", "Y2"),
    ("M6 DM bağlanıyor satırı sistem", DM, "Text(AppLocale.t(\"dm.connecting\"))\n                        .rdlYazi(.satirMetni)",
     "Text(AppLocale.t(\"dm.connecting\"))\n                        .font(.system(size: normalize(11)))", "Y2"),
    # Y3
    ("M7 SEND renk amber", DUN, "SKAksiyonTusu(etiket: AppLocale.t(\"chat.send\"), renk: .rdlVeri,",
     "SKAksiyonTusu(etiket: AppLocale.t(\"chat.send\"), renk: .rdlAmberCH,", "Y3"),
    ("M8 DM SEND tuş biçimi", DM, "bicim: .birincil, boy: .esnek(asgariYukseklik: 44),\n                              acik: !vm.taslak.trimmingCharacters(in: .whitespaces).isEmpty && vm.kanalAnahtari != nil",
     "bicim: .tus(golge: 6), boy: .esnek(asgariYukseklik: 44),\n                              acik: !vm.taslak.trimmingCharacters(in: .whitespaces).isEmpty && vm.kanalAnahtari != nil", "Y3"),
    ("M9 çıplak SEND metni geri gelir", DUN, "                .padding(.vertical, normalizeHeight(8))\n                .frame(minHeight: 44)",
     "                .padding(.vertical, normalizeHeight(8))\n                .overlay(Text(AppLocale.t(\"chat.send\")).rdlYazi(.dugme))\n                .frame(minHeight: 44)", "Y3"),
    # Y4
    ("M10 boş başlık satır metni", SIG, "Text(LocalizedStringKey(\"signal.empty.title\"))\n                    .rdlYazi(.kartBasligi)",
     "Text(LocalizedStringKey(\"signal.empty.title\"))\n                    .rdlYazi(.satirMetni)", "Y4"),
    ("M11 boş sebep başlık", SIG, "Text(LocalizedStringKey(\"signal.empty.reason\"))\n                    .rdlYazi(.satirMetni)",
     "Text(LocalizedStringKey(\"signal.empty.reason\"))\n                    .rdlYazi(.kartBasligi)", "Y4"),
    ("M12 Streak History kart başlığına döner", HIS, "Text(AppLocale.t(\"signal.streakHistory\"))\n                .rdlYazi(.bolum)",
     "Text(AppLocale.t(\"signal.streakHistory\"))\n                .rdlYazi(.kartBasligi)", "Y4"),  # Onay 287 G4
    ("M13 boş geçmiş kapısı eylem", HIS, "Text(AppLocale.t(\"signal.history.empty.cta\"))\n                            .rdlYazi(.dugme)",
     "Text(AppLocale.t(\"signal.history.empty.cta\"))\n                            .rdlYazi(.eylem)", "Y4"),
    ("M14 tek ufukta trend etiketi kaybolur", PRB, "Text(AppLocale.t(\"Medium\"))\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n                    .foregroundStyle(Color.rdlMetin)\n\n                Text(AppLocale.t(\"signal.trendProbability\"))\n                    .rdlYazi(.etiket)",
     "Text(AppLocale.t(\"Medium\"))\n                    .rdlYazi(.kartBasligi)\n                    .environment(\\.skYaziOlcegi, baslikOlcegi)\n                    .foregroundStyle(Color.rdlMetin)\n\n                Text(AppLocale.t(\"signal.trendProbability\"))\n                    .rdlYazi(.satir)", "Y4"),
    ("M21 eksen sayısı etiket (iki satıra kırılır)", "CryptoHighway/Components/Signal/TrendChart.swift",
     "            .rdlYazi(.satirMetni)\n            .foregroundStyle(", "            .rdlYazi(.etiket)\n            .foregroundStyle(", "Y4"),
    ("M15 DM alanı rolsüz", DM, "TextField(AppLocale.t(\"chat.placeholder\"), text: $vm.taslak, axis: .vertical)\n                        .rdlYazi(.satirMetni)",
     "TextField(AppLocale.t(\"chat.placeholder\"), text: $vm.taslak, axis: .vertical)\n                        .rdlYazi(.kartBasligi)", "Y4"),
    # Y5
    ("M17 TR sebep satırı sapar", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     "\"signal.current.empty.reason\" = \"Sinyal yayımlanınca burada görünür.\";",
     "\"signal.current.empty.reason\" = \"Sinyal yayınlanınca burada görünür.\";", "Y5"),
    ("M18 rehber balonu eski ad", "CryptoHighway/Components/Tutorial/CoachmarkEngine.swift",
     "\"wallet.barbell\": (\"Barbell Strategy\",", "\"wallet.barbell\": (\"Barbell Stratejisi\",", "Y5"),
    ("M19 sinyal yok alt satırı boş", SIG, "subtitle: AppLocale.t(\"signal.current.empty.reason\"),", "subtitle: \"\",", "Y5"),
    ("M20 EN Barbell Mode geri", "CryptoHighway/Localization/en.lproj/Localizable.strings",
     "\"signal.barbell.mode\" = \"Barbell Strategy\";", "\"signal.barbell.mode\" = \"Barbell Mode\";", "Y5"),
    # V1
    ("M16 sohbet parçaları yok", DUN, None, None, "V1"),
]

KONTROLLER = [
    ("K1 glif sistem yazısı serbest", SIG, "Image(systemName: \"trophy.fill\")\n                            .font(.system(size: normalize(16), weight: .semibold))",
     "Image(systemName: \"trophy.fill\")\n                            .font(.system(size: normalize(18), weight: .bold))"),
    ("K2 yorumda Inter", PRB, "Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni).skTekSatir()",
     "Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))\n                                // eski: .font(.inter(normalize(9), weight: .bold))\n                                .rdlYazi(.etiket)"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X276_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    kaynaklar = list((KOK / "CryptoHighway").rglob("*.swift")) + list((KOK / "CryptoHighway/Localization").rglob("*.strings"))
    for p in kaynaklar + [KOK / "tools/i18n/x276_onayli.txt"]:
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        if not p.exists():
            return False
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x276-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, _ = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X276 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
