"""X313 KABUK + TRAIN — mutasyon koşusu (2026-11-15) · tools/numbers/x313_kabuk_train_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X313_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x313_kabuk_train_guard.py"
TPSL = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
P12 = "CryptoHighway/SK/Train/SKP12Parcalari.swift"
RAY = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
STREAK = "CryptoHighway/View/Main/Streak/StreakHubView.swift"
YOL = "CryptoHighway/SK/Train/SKYollar.swift"
KOKU = "CryptoHighway/SK/Train/SKTrainKoku.swift"
BASARI = "CryptoHighway/View/Main/Achievements/AchievementsView.swift"
VITRIN = "CryptoHighway/View/Main/Profile/ProfileSubViews/ShowcaseManagement.swift"
KARAVAN = "CryptoHighway/NewComponents/Terminal/CaravanSection.swift"
TOPUP = "CryptoHighway/ViewModel/CaravanTopupsViewModel.swift"
ZERO = "CryptoHighway/Extensions&Enums/ZeroLaw.swift"
PNL = "CryptoHighway/View/Main/Activity/PnlAnalysisView.swift"
ENL = "CryptoHighway/Localization/en.lproj/Localizable.strings"
P06 = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
P14 = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYaymaP14.swift"

MUTANTLAR = [
    ("M1 G27 SL ücreti yine etikette (iki satıra bölünmüş)", TPSL,
     'SKKotasyonSatiri(etiket: SKUcretSatiri.etiket() + " · " + AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),\n                                         deger: SKUcretSatiri.deger(p.ucretSlP1x), degerRengi: SKUcretSatiri.renk(p.ucretSlP1x))',
     'SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(p.ucretSlP1x))\n                                         + " · " + AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), deger: "")', "U"),
    ("M2 G27 TP ücreti değer sütununda değil", TPSL, "deger: SKUcretSatiri.deger(p.ucretTpP1x)", 'deger: ""', "U"),
    ("M3 P12 dolum ücreti etikette", P12,
     "SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(d.ucretP1x), degerRengi: SKUcretSatiri.renk(d.ucretP1x))",
     'SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(d.ucretP1x)),\n                                 deger: "")', "U"),
    ("M4 G1 çip değişiminde ray kaymaz", RAY, ".onChange(of: etkinCip) { _, yeni in\n            if let yeni { ray.scrollTo(yeni, anchor: nil) }\n        }", "", "R"),
    ("M5 G1 değişimde ray başa döner", RAY, "if let yeni { ray.scrollTo(yeni, anchor: nil) }", "if let yeni { _ = yeni; ray.scrollTo(\"pil\", anchor: .leading) }", "R"),
    ("M6 G18 hero alt başlığı yine textCase", STREAK,
     'Text(verbatim: AppLocale.t(streak > 0 ? "streak.hero.sub.days" : "streak.hero.sub.start").buyukHarf(.dil))\n                    .font(.inter(normalize(13), weight: .semibold))\n                    .foregroundStyle(StreakPalette.textMuted)\n                    .tracking(2)',
     'Text(AppLocale.t(streak > 0 ? "streak.hero.sub.days" : "streak.hero.sub.start"))\n                    .font(.inter(normalize(13), weight: .semibold))\n                    .foregroundStyle(StreakPalette.textMuted)\n                    .tracking(2)\n                    .appBuyukHarf()', "H"),
    ("M7 G18 başka ekranda İngilizce söz rdlYazi kasasıyla", RAY, "    // ── Pil ──", "    private var x313Mutant: some View { Text(AppLocale.t(\"streak.hero.sub.days\")).rdlYazi(.etiket) }\n\n    // ── Pil ──", "H"),
    ("M8 G2 PATHS satırı koşulu yine tek satır", YOL, ", sarar: yol.kilitli)", ")", "K"),
    ("M9 G2 Train kökü koşulu tek satır", KOKU, "            if y.kilitli, let k = y.kosul {\n                SKYuzeyDurumu(metin: k, sarar: true)", "            if y.kilitli, let k = y.kosul {\n                SKYuzeyDurumu(metin: k)", "K"),
    ("M10 G21 başarım ilerlemesi ayraçsız", BASARI, '"\\(formattedQuantity($0, dil: AppLocale.paraDili))/\\(formattedQuantity(ach.threshold, dil: AppLocale.paraDili))"', '"\\($0)/\\(ach.threshold)"', "N"),
    ("M11 G21 vitrin adedi ayraçsız", VITRIN, 'item.quantity > 0 ? formattedQuantity(item.quantity, dil: AppLocale.paraDili) + "x"', 'item.quantity > 0 ? "\\(item.quantity)x"', "N"),
    ("M12 G21 karavan teklif tutarı ayraçsız", KARAVAN, 'formattedQuantity(best.amount, dil: AppLocale.paraDili)', '"\\(best.amount)"', "N"),
    ("M13 G21 yükleme alt satırı ayraçsız", TOPUP, '"+" + formattedQuantity(item.amount, dil: AppLocale.paraDili) + " Gold"', '"+\\(item.amount) Gold"', "N"),
    ("M14 G21 HEDEF ayraçsız", ZERO, "let n = formattedQuantity(target, dil: AppLocale.paraDili)", "let n = target", "N"),
    ("M15 G31 fiyat yokken 0 GOLD", PNL, "if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight", "if false { return ZeroLaw.unknownTight", "G"),
    ("M16 G31 süzgeçsiz gold", PNL, "description: Self.goldKarsiligi(analysis.data.balance)", 'description: "\\(analysis.data.balance.goldValue) GOLD"', "G"),
    ("M18 G29 EN satır Türkçe harfli", ENL, '"sk.cekmece.sicil" = "PROOF SHELF";', '"sk.cekmece.sicil" = "PROOF SHELF";\n"sk.cekmece.x313" = "KAZANIM SİCİLİ";', "E"),
    ("M17 G29 EN satır TR'nin ASCII katlamasına döner", ENL, '"sk.cekmece.sicil" = "PROOF SHELF";', '"sk.cekmece.sicil" = "SICIL";', "E"),  # Onay 287 (9)
    ("M19 P14 P06 bağlanırken OFFLINE", P06, 'if durum == .baglaniyor && !onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") }\n', "", "B"),
    ("M20 P14 bağlanırken OFFLINE", P14, 'if durum == .baglaniyor && !onizlemeHatali { return AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") }\n', "", "B"),
    ("KONTROL yorum satırı", TPSL, "                        // X313 G27:", "                        // kontrol\n                        // X313 G27:", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X313_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x313-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4"))  # .strings kopyada kalır (H · E)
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
