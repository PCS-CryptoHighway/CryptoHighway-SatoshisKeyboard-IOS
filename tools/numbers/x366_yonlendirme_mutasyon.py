#!/usr/bin/env python3
"""X366 + X367 YÖNLENDİRME — mutasyon koşusu (2026-11-17) · tools/numbers/x366_yonlendirme_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X366_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x366_yonlendirme_guard.py"
TAM = "CryptoHighway/Components/Common/FullSwipeBack.swift"
KENAR = "CryptoHighway/Extensions&Enums/SwipeBackExtension.swift"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
DURUM = "CryptoHighway/SK/Kabuk/SKKabukDurumu.swift"
RAY = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
RAYKOKU = "CryptoHighway/SK/Ekranlar/SKRayKoku.swift"
DUNYA = "CryptoHighway/SK/Kabuk/SKDunya.swift"
YENI = "CryptoHighway/View/X366Mutant.swift"
LIDER = "CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift"
MAGAZA = "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"

BEKLE = "        pan.require(toFail: original)\n"
EKLE = "        nav.view.addGestureRecognizer(pan)\n"
DSAT = ("                if !baskaSekme, acikCip == cip.ad, let ekran = SKRayKoku.ekran(yol) "
        "{ router.ayniCipCagrisi(ekran) }\n")
RSAT = "                if acikti, let ekran = SKRayKoku.ekran(yol) { router.ayniCipCagrisi(ekran) }\n"
ACIKTI = "        let acikti = durum.rayCipi[dunya] == cip.ad\n"
POP = "                router.popToRoot()\n"
CIPSEC = "                self?.cipSec(dunya, cip.ad)\n"
SECILDI = "                SKRayKoku.secildi(yol, router: router)\n"
DYORUM = ("                // X367: aynı dünyada aynı çip yeniden istendi — sayfa yeniden kurulmaz (DENETIM-TUR6 § A-1), ama yerinde\n"
          "                // yanıt veren ekran (Liderlik · Mağaza) X348 kuralıyla girişine döner: yan menünün `push…` yoluyla aynı istek.\n")
RCIPSEC = "                durum.cipSec(dunya, cip.ad)\n"
YY = "        case .purchase, .leaderBoard: return true\n"

IKINCI_SURUCU = '''import UIKit
final class X366Mutant: NSObject {
    func kur(_ nav: UINavigationController, hedef: NSObject) {
        let p = UIPanGestureRecognizer(target: hedef, action: NSSelectorFromString("handleNavigationTransition:"))
        nav.view.addGestureRecognizer(p)
    }
}
'''
YENI_TUKETICI = '''import SwiftUI
struct X366Mutant: View {
    @EnvironmentObject private var router: MainFlowRouter
    var body: some View { Color.clear.onChange(of: router.yerindeIstek) { _, _ in router.yerindeIstek = nil } }
}
'''

MUTANTLAR: list[tuple[str, str | None, str | None, str, str | None]] = [
    # K · kenar jesti
    ("M1 tam ekran jesti kenar jestini beklemiyor (taban: çift pop)", TAM, BEKLE, "", "K"),
    ("M2 bekleme jest eklendikten sonra", TAM, BEKLE + EKLE, EKLE + BEKLE, "K"),
    ("M3 jest kendini bekliyor (kenar jesti değil)", TAM, BEKLE, "        pan.require(toFail: pan)\n", "K"),
    ("M4 `original` sistemin kenar jesti değil", TAM, "            let original = nav.interactivePopGestureRecognizer,\n",
     "            let original = nav.view.gestureRecognizers?.first,\n", "K"),
    ("M5 ikinci `handleNavigationTransition:` sürücüsü", None, None, IKINCI_SURUCU, "K"),
    ("M6 kenar delegesinin kararı okunamaz", KENAR, "        true\n", "        otherGestureRecognizer is UIPanGestureRecognizer\n", "K"),
    # Y · açık çipin aynı çağrısı
    ("M7 çekmece aynı çipte yerinde istek yazmıyor (taban: X367)", DURUM, DSAT, "", "Y"),
    ("M8 başka sekmeden gelince de istek (koşul ters)", DURUM, DSAT, DSAT.replace("!baskaSekme", "baskaSekme"), "Y"),
    ("M9 açık çip koşulu yok (her açılış istek)", DURUM, DSAT, DSAT.replace(", acikCip == cip.ad", ""), "Y"),
    ("M10 istek çip seçiminden önce", DURUM, CIPSEC + SECILDI + DYORUM + DSAT, DSAT + CIPSEC + SECILDI + DYORUM, "Y"),
    ("M11 rayın açık çipine basış istek yazmıyor", RAY, RSAT, "", "Y"),
    ("M12 ray isteği yığın boşalmadan yazıyor", RAY, POP + RSAT, RSAT + POP, "Y"),
    ("M12b ray açık çipi seçimden sonra okuyor", RAY, ACIKTI, "", "Y"),
    ("M13 `ayniCipCagrisi` süzgeçsiz", ROUTER, "        guard Self.yerindeYanitlar(ekran) else { return }\n", "", "Y"),
    ("M14 `ayniCipCagrisi` istek yazmıyor", ROUTER, "        guard Self.yerindeYanitlar(ekran) else { return }\n        yerindeIste(ekran)\n",
     "        guard Self.yerindeYanitlar(ekran) else { return }\n", "Y"),
    ("M15 `yerindeYanitlar` Liderlik'i dışarıda bırakıyor", ROUTER, YY, "        case .purchase: return true\n", "Y"),
    ("M16 `yerindeYanitlar` her ekrana evet", ROUTER, "        default: return false\n", "        default: return true\n", "Y"),
    ("M17 bilinmeyen yerinde tüketici", None, None, YENI_TUKETICI, "Y"),
    ("M18 `SKRayKoku.ekran` tablo dışı", RAYKOKU, "{ ekranlar[yol] }", "{ nil }", "Y"),
    ("M19 Liderlik çipi tablodan çıktı", RAYKOKU, "        .leaderboards:   .leaderBoard(context: .cryptoMarket),\n", "", "Y"),
    ("M20 Pro rayında LEADERBOARDS yok", DUNYA, '        .init(ad: "LEADERBOARDS",    hedef: .yol(.leaderboards)),\n', "", "Y"),
    # tur 18 madde 5 — satır listede kalır ama koşula / kapanışa gömülür ya da okunan değer bozulur
    ("M21 (a) bekleme koşula gömülü (count > 99)", TAM, BEKLE,
     "        if nav.viewControllers.count > 99 {\n    " + BEKLE + "        }\n", "K"),
    ("M22 (b) ray isteği imkânsız koşula gömülü", RAY, RSAT,
     "                if dunya == .signal && dunya == .pro {\n    " + RSAT + "                }\n", "Y"),
    ("M23 (c) açık çip bozuk okunur (.map)", DURUM, "        let acikCip = rayCipi[dunya]\n",
     "        let acikCip = rayCipi[dunya].map { $0 + \" \" }\n", "Y"),
    ("M24 (c') ray açık çip okuması koşula gömülü", RAY, ACIKTI,
     "        var acikti = false\n        if dunya == .signal && dunya == .pro { acikti = durum.rayCipi[dunya] == cip.ad }\n", "Y"),
    # B · görünmezken gelen istek (tur 18 madde 4)
    ("M25 Liderlik görünmezken isteği düşürür (taban hâli)", LIDER,
     "                guard ekranda else { bekleyenSira = istek.sira; return }\n", "                guard ekranda else { return }\n", "B"),
    ("M26 Liderlik göründüğünde bekleyeni uygulamaz", LIDER, "                bekleyeniUygula()\n", "", "B"),
    ("M27 Liderlik bekleyeni sırasız uygular (bayat istek)", LIDER, ", istek.sira == sira, istek.ekran", ", istek.ekran", "B"),
    ("M28 Liderlik başkasının tüketiminde bekleyeni düşürmez", LIDER,
     "istek.ekran == .leaderBoard(context: context) else { bekleyenSira = nil; return }",
     "istek.ekran == .leaderBoard(context: context) else { return }", "B"),
    ("M29 Liderlik bekleyeni uygulamayı koşula gömer", LIDER, "                bekleyeniUygula()\n",
     "                if gorunurluk > 9 { bekleyeniUygula() }\n", "B"),
    ("M30 Mağaza görünmezken isteği düşürür", MAGAZA,
     "            guard ekranda else { bekleyenSira = istek.sira; return }\n", "            guard ekranda else { return }\n", "B"),
    ("M31 Mağaza göründüğünde bekleyeni uygulamaz", MAGAZA, "            bekleyeniUygula()\n", "", "B"),
    # tur 18 delta (67408a1a) madde 4: doğru satırları boşa çıkaran AYNI düzey satır
    ("M32 (d) require'dan önce erken ekleme + return", TAM, BEKLE,
     "        if nav.viewControllers.count < 99 { nav.view.addGestureRecognizer(pan); return }\n" + BEKLE, "K"),
    ("M33 (d') require'dan önce çok satırlı erken return", TAM, BEKLE,
     "        if nav.viewControllers.count < 99 {\n            return\n        }\n" + BEKLE, "K"),
    ("M34 (d'') require'dan önce koşulsuz ekleme", TAM, BEKLE, EKLE + BEKLE, "K"),
    ("M35 (e) ac kapanışında acikCip gölgelenir", DURUM, SECILDI, SECILDI + "                let acikCip: String? = nil\n", "Y"),
    ("M36 (e') ac kapanışında baskaSekme gölgelenir", DURUM, SECILDI, SECILDI + "                let baskaSekme = true\n", "Y"),
    ("M37 (e'') ac kapanışında acikCip koşulda yeniden bağlanır", DURUM, SECILDI,
     SECILDI + "                if let acikCip = Optional<String>.none { _ = acikCip }\n", "Y"),
    ("KONTROL yorum satırı", TAM, "// MARK: - Gesture Subclass (tanımlama için)", "// MARK: - Gesture Subclass (tanımlama için) · kontrol", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X366_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x366-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI
                p.write_text(yeni, encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
            else:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.startswith(f"🔴 {beklenen} ·") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
