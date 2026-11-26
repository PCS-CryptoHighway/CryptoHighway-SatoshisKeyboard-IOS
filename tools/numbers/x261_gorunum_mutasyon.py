"""X261 GÖRÜNÜM — mutasyon koşusu (2026-11-15) · tools/numbers/x261_gorunum_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X261_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x261_gorunum_guard.py"
EMIR = "CryptoHighway/SK/Terminal/SKEmirPaneli.swift"
TOREN = "CryptoHighway/Components/Animations/AchievementCelebrationOverlay.swift"
DERS = "CryptoHighway/SK/Train/SKDersKarti.swift"
KARNE = "CryptoHighway/SK/Train/SKKarne.swift"
KALIP = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
CAGRI = "CryptoHighway/SK/Train/Kalip/SKKalipCagri.swift"
SATIR = "CryptoHighway/SK/Bilesen/SKKotasyonSatiri.swift"
LISANS = "CryptoHighway/NewComponents/Sheets/OpenSourceLicensesSheet.swift"
HTML = "CryptoHighway/Resources/Lisanslar/lisanslar.html"
IKI = "CryptoHighway/SK/Bilgi/SKIkiKatman.swift"
YOL = "CryptoHighway/SK/Train/SKYollar.swift"
PULSE = "CryptoHighway/NewComponents/Common/PulseMark.swift"
UST = "CryptoHighway/SK/Kabuk/SKUstBar.swift"

MUTANTLAR = [
    ("M1 form yalnız 404'te kapanır (hesap yok açık)", EMIR, " || servis.neden == .hesapGerekli", "", "F"),
    ("M2 form sunucu yokken de kapanır", EMIR, "servis.neden == .modulKapali ||", "servis.neden == .modulKapali || servis.neden == .ulasilamadi ||", "F"),
    ("M3 % çipleri açık kalır", EMIR, "hane: 0...0),\n                                acik: !formKapali) {", "hane: 0...0)) {", "F"),
    ("M4 TP girdisi açık kalır", EMIR, 'value: "price"), acik: !formKapali)\n                        .focused($odak, equals: .tp)', 'value: "price"))\n                        .focused($odak, equals: .tp)', "F"),
    ("M5 çip kapalıyken basılabilir", EMIR, "        .buttonStyle(.plain)\n        .disabled(!acik)", "        .buttonStyle(.plain)", "F"),
    ("M6 girdi kapalıyken tam opak", EMIR, "        .disabled(!acik)\n        .compositingGroup()\n        .opacity(acik ? 1 : 0.4)\n    }\n}\n\n/// %10", "        .disabled(!acik)\n        .compositingGroup()\n    }\n}\n\n/// %10", "F"),
    ("M7 panel yine yalnız başlık bloğunda", TOREN, "                    // X261 S23: plaka buradan", "                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.rdlDerinlik))\n                    // X261 S23: plaka buradan", "B"),
    ("M8 tören paneli kalkar", TOREN, "                    .fill(Color.rdlDerinlik)\n                    .overlay(\n                        RoundedRectangle(cornerRadius: normalize(16))", "                    .fill(Color.clear)\n                    .overlay(\n                        RoundedRectangle(cornerRadius: normalize(16))", "B"),
    ("M9 panel halkayı kırpar", TOREN, "            .padding(.horizontal, normalizeWidth(24))\n            // VStack badge", "            .padding(.horizontal, normalizeWidth(24))\n            .clipShape(Rectangle())\n            // VStack badge", "B"),
    ("M10 BİTTİ yine çıplak", DERS, 'value: "DONE"), renk: .rdlSoluk, bicim: .cerceve)', 'value: "DONE"), renk: .rdlSoluk, bicim: .ciplak)', "D"),
    ("M11 karne ücreti yine etikette", KARNE, "SKKarneSatiri(etiket: SKUcretSatiri.etiket(oran: ucretOrani), deger: SKUcretSatiri.deger(tur.ucretP1x), renk: SKUcretSatiri.renk(tur.ucretP1x))",
     'SKKarneSatiri(etiket: String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"), SKTrainPara.metin(tur.ucretP1x)),\n                              deger: nil, renk: .rdlSoluk)', "U"),
    ("M12 kalıp karnesi ücreti etikette", KALIP, 'SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: KB.ucretDegeri(n > 0 ? k.n("ucretP1x") : nil),\n                             degerRengi: KB.ucretRengi(n > 0 ? k.n("ucretP1x") : nil))',
     'SKKotasyonSatiri(etiket: KB.ucret(n > 0 ? k.n("ucretP1x") : nil), deger: "")', "U"),
    ("M13 P03 seçim sonrası ücret etikette (#427 satırı)", CAGRI, 'SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(oran: baglam.ders.sabitler["FEE"]?.deger.sayi), deger: u.metin,\n                                 degerRengi: u.dolum ? SKUcretSatiri.renk(t.dolumlar.first?.ucretP1x ?? 0) : .rdlSoluk)',
     'SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", u.metin), deger: "")', "U"),
    ("M14 karneye FEE oranı geçmez", KARNE, 'SKTurSonucu(tur: tur, net: net, ucretOrani: ders?.sabitler["FEE"]?.deger.sayi)', "SKTurSonucu(tur: tur, net: net)", "U"),
    ("M15 ücret rengi zarar değil", KARNE, "SKP08KarneSunum.kayipRolu(p1x) == .zarar ? .rdlZarar : .rdlSoluk", ".rdlSoluk", "U"),
    ("M16 boş değer yine kırmızı", SATIR, ".foregroundStyle(Self.gorunenRenk(deger: deger, renk: degerRengi))", ".foregroundStyle(degerRengi)", "R"),
    ("M17 süzgeç zararı unutur", SATIR, "[Color.rdlZarar, .rdlVeri, .rdlAmber, .rdlVurgu]", "[Color.rdlVeri, .rdlAmber, .rdlVurgu]", "R"),
    ("M18 lisans başlığı sabit Inter", LISANS, ".font(.rdlBaslik(normalize(24), relativeTo: .title))", ".font(.interOlcekli(normalize(24), relativeTo: .title, weight: .bold))", "L"),
    ("M19 aile betiği yüklenmez", LISANS, "WKUserScript(source: Self.aileBetigi(aile)", "WKUserScript(source: \"\"", "L"),
    ("M20 sayfa gövdesi sistem sans'a döner", HTML, "font:14px/1.45 var(--aile,-apple-system,system-ui,Roboto,sans-serif)", "font:14px/1.45 -apple-system,system-ui,Roboto,sans-serif", "L"),
    ("M21 AYNEN blok orantılı yazıya döner", HTML, ";font-family:ui-monospace,Menlo,monospace}", "}", "L"),
    ("M22 sarma kipi tek satıra döner", IKI, "yazi.fixedSize(horizontal: false, vertical: true)", "yazi.skTekSatir()", "K"),
    ("M23 PATHS koşulu yine kesilir", YOL, "SKYuzeyDurumu(metin: kosul, sarar: true)", "SKYuzeyDurumu(metin: kosul)", "K"),
    ("M24 rozet tavanı «+»sız", PULSE, 'n > tavan ? "\\(tavan)+" : "\\(n)"', 'n > tavan ? "\\(tavan)" : "\\(n)"', "S"),
    ("M25 zil yine min(n, 99)", UST, "Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, tavan: RozetSayisi.bildirimTavani))", 'Text("\\(min(depo.ozet.okunmamis, 99))")', "S"),
    ("KONTROL yorum satırı", EMIR, "    // ── Kapalı form (X261 S11)", "    // kontrol\n    // ── Kapalı form (X261 S11)", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X261_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x261-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings", "*.mp3", "*.wav", "*.m4a"))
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
