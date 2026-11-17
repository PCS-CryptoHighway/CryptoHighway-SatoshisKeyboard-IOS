#!/usr/bin/env python3
"""X411 SON TARAMA A — mutasyon koşusu (2026-11-17) · tools/numbers/x411_son_tarama_guard.py

İlgili dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X411_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
(V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Karne: `x411_son_tarama_karnesi.txt`. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x411_son_tarama_guard.py"
UYG = KOK / "CryptoHighway"
PI = "View/Main/Market/Market.swift"
BA = "NewComponents/Common/ToastMessageView.swift"
SA = "View/Main/Terminal/SKKapatOnaySayfasi.swift"
KK = "SK/Kabuk/SKKokKatmani.swift"
AL = "Components/CryptoMarket/CustomRoundedTextField.swift"
LM = "Components/CryptoMarket/LeverageLimitMarket.swift"
SY = "SK/Bilesen/SKSayiKlavyesi.swift"
KB = "SK/Kabuk/SKKabuk.swift"

DIS = "        .ignoresSafeArea(edges: .bottom)\n    }\n\n    // MARK: - Subviews"

MUTANTLAR = [
    # K · klavye
    ("M1 dış kap klavyeyle küçülür (onarım geri)", PI, DIS, "    }\n\n    // MARK: - Subviews", "K"),
    ("M2 dış kap yalnız klavyeyi yok sayar (ölçüldü: işe yaramaz)", PI, DIS,
     "        .ignoresSafeArea(.keyboard, edges: .bottom)\n    }\n\n    // MARK: - Subviews", "K"),
    ("M3 dış kap yalnız üstü yok sayar", PI, DIS, "        .ignoresSafeArea(edges: .top)\n    }\n\n    // MARK: - Subviews", "K"),
    ("M4 ilk modifier başka (yok sayma sonra)", PI, DIS,
     "        .clipped()\n        .ignoresSafeArea(edges: .bottom)\n    }\n\n    // MARK: - Subviews", "K"),
    ("M5 iç kap klavyeyi yok saymaz", PI, "                }\n                .ignoresSafeArea(.keyboard, edges: .bottom)\n",
     "                }\n", "K"),
    ("M5b ZStack klavyeyi yok saymaz", PI, "            .ignoresSafeArea(edges: .bottom)\n            .ignoresSafeArea(.keyboard, edges: .bottom)\n",
     "            .ignoresSafeArea(edges: .bottom)\n", "K"),
    ("M6 kontrollerin payı sabit", PI, ".padding(.bottom, keyboard.height > 0 ? klavyePayi : normalizeHeight(82))",
     ".padding(.bottom, normalizeHeight(82))", "K"),
    ("M7 X400 şart A: iOS 17'de baş uzanır", PI, "        if #available(iOS 18.0, *) { return true }\n        return false",
     "        return true", "K"),
    # B · balon
    ("M8 mesaj tek satır", BA, "                    .foregroundStyle(Color.rdlSoluk)\n                    .lineLimit(Self.balonSatirSiniri)",
     "                    .foregroundStyle(Color.rdlSoluk)\n                    .lineLimit(1)", "B"),
    ("M9 küçültme geri", BA, "                    .foregroundStyle(Color.rdlSoluk)\n",
     "                    .foregroundStyle(Color.rdlSoluk)\n                    .minimumScaleFactor(0.85)\n", "B"),
    ("M10 sınır 1", BA, "static let balonSatirSiniri = 4", "static let balonSatirSiniri = 1", "B"),
    ("M11 başlık sarmaz", BA, "                    .foregroundStyle(Color.rdlMetin)\n                    .lineLimit(Self.balonSatirSiniri)\n                    .fixedSize(horizontal: false, vertical: true)\n",
     "                    .foregroundStyle(Color.rdlMetin)\n                    .lineLimit(Self.balonSatirSiniri)\n", "B"),
    ("M12 zemin Capsule", BA, "            RoundedRectangle(cornerRadius: normalize(Self.balonKosesi), style: .continuous)\n                .fill(.ultraThinMaterial)",
     "            Capsule(style: .continuous)\n                .fill(.ultraThinMaterial)", "B"),
    ("M13 SK host kendi balonu", KK, "ToastMessageView(title: baslik, message: mesaj, icon: ikon, accentColor: renk)",
     "Text(mesaj).lineLimit(1)", "B"),
    ("M14 sınır sabiti yok", BA, "    static let balonSatirSiniri = 4\n", "", "B"),
    # R · rol
    ("M15 uPnL küçülür (kusur geri)", SA, "                        .kapatTabloDegeri(renk: pnlColor)\n",
     "                        .kapatTabloDegeri(renk: pnlColor)\n                        .minimumScaleFactor(0.7)\n", "R"),
    ("M16 değer rolü kart başlığı", SA, "            .rdlYazi(.buyukDeger)", "            .rdlYazi(.kartBasligi)", "R"),
    ("M17 ad rolü elle font", SA, "            .rdlYazi(.satirMetni)", "            .font(.inter(normalize(14), weight: .medium))", "R"),
    ("M18 adet elle font", SA, "                        .kapatTabloDegeri(renk: Color.rdlMetin)\n",
     "                        .font(.inter(normalize(14), weight: .bold))\n", "R"),
    ("M18b uPNL adı elle font", SA, "                    Text(\"uPNL\")\n                        .kapatTabloAdi()\n",
     "                    Text(\"uPNL\")\n                        .font(.inter(normalize(14), weight: .medium))\n", "R"),
    ("M19 değer yatayda esner", SA, "            .fixedSize(horizontal: true, vertical: false)\n", "", "R"),
    ("M20 adet önceliksiz", SA, ".kapatTabloDegeri(renk: Color.rdlMetin)\n                        .layoutPriority(1)\n",
     ".kapatTabloDegeri(renk: Color.rdlMetin)\n", "R"),
    ("M21 uPnL yaşsız", SA, "                        .skPnlYasi(an: pnlAn, hiza: .trailing)\n", "", "R"),
    # P · 38. denetim Ş1
    ("M24 doldurma iOS 17'de de", PI, "basUzanir && keyboard.height > 0 && klavyeliPencere > 0",
     "keyboard.height > 0 && klavyeliPencere > 0", "P"),
    ("M25 grafik boyu klavyede sabit", PI, "        if grafikKlavyeyiDoldurur { return klavyeliPencere - grafikEki }\n", "", "P"),
    ("M25b bölüm payı düşülmez", PI, "{ return klavyeliPencere - grafikEki }", "{ return klavyeliPencere }", "P"),
    ("M25c bölüm payı ölçülmez", PI, "                    grafikEki = ek\n", "", "P"),
    ("M26 grafik çapasız", PI, "                .id(Self.grafikCapasi)   // Ş1: klavye açılınca kaydırma buraya\n", "", "P"),
    ("M27 açılışta animasyonlu kaydırma (yarı yolda kalır)", PI, "            guard !acik else { return }\n",
     "            if acik { proxy.scrollTo(Self.grafikCapasi, anchor: .top) }\n            guard !acik else { return }\n", "P"),
    ("M28 kaydırma kapısız", PI, "            guard basUzanir else { return }\n            // Açılışta",
     "            // Açılışta", "P"),
    ("M28b kapanınca tepeye dönmez", PI, '            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { proxy.scrollTo("top", anchor: .top) }\n', "", "P"),
    ("M29b boy yerleşince yeniden oturmaz", PI, "withTransaction(t) { proxy.scrollTo(Self.grafikCapasi, anchor: .top) }", "_ = t", "P"),
    ("M29c yeniden oturma animasyonlu", PI, "                t.disablesAnimations = true", "                t.disablesAnimations = false", "P"),
    ("M29e yerleşince kaydırmaz", PI, "            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { proxy.scrollTo(Self.grafikCapasi, anchor: .top) }\n", "", "P"),
    ("M29f yerleşme gözcüsü kapısız", PI, "            guard basUzanir, keyboard.height > 0 else { return }\n", "", "P"),
    ("M29 klavyeli pencere ölçülmez", PI, "            klavyeliPencere = h\n", "            _ = h\n", "P"),
    # T · X413
    ("M30 sistem Tamamı kapısız", AL, "if isFocused && sistemTamami {", "if isFocused {", "T"),
    ("M31 limit alanı iki Tamam", LM, "isFocused: $isLimitFocused,\n                        sistemTamami: !skKabukIcinde",
     "isFocused: $isLimitFocused,\n                        sistemTamami: true", "T"),
    ("M31b tutar alanı iki Tamam", LM, "prefix: P1XSymbol.isaret,\n                        sistemTamami: !skKabukIcinde",
     "prefix: P1XSymbol.isaret,\n                        sistemTamami: true", "T"),
    ("M32 çubuk kenarı yazılmaz", SY,
     "        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { SKKlavye.ortak.cubukYaz($0) }\n", "", "T"),
    ("M33 kontroller çubuğun altında", PI, "return max(keyboard.height, UIScreen.main.bounds.height - k.cubukUstY)",
     "return keyboard.height", "T"),
    # Ü · 38. denetim Ş3
    ("M34 tost çubuğun üstünde", KK, "        .padding(.top, SKUstCamOlcusu.ortak.boy)\n", "", "Ü"),
    ("M35 cam boyu yazılmaz", KB,
     "        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { SKUstCamOlcusu.ortak.yaz($0) }\n", "", "Ü"),
    # V1
    ("M22 sayfa yok", SA, None, None, "V1"),
    ("M23 balon yok", BA, None, None, "V1"),
]

KONTROLLER = [
    ("K1 balon sınırı 3", BA, "static let balonSatirSiniri = 4", "static let balonSatirSiniri = 3"),
    ("K2 yorumda lineLimit(1)", BA, "    var body: some View {\n", "    // eski: .lineLimit(1)\n    var body: some View {\n"),
    ("K3 sayfa dışı minimumScale yorumu", SA, "import SwiftUI\n", "import SwiftUI\n// minimumScaleFactor yorumu sayılmaz\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X411_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for p in UYG.rglob("*.swift"):
        q = hedef / "CryptoHighway" / p.relative_to(UYG)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / "CryptoHighway" / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    satirlar = []

    def yaz(s: str) -> None:
        print(s, flush=True)
        satirlar.append(s)

    with tempfile.TemporaryDirectory(prefix="x411-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        yaz(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            yaz(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                yaz(f"  ✕ {ad}: çapa bulunamadı")
                shutil.rmtree(d, ignore_errors=True)
                continue
            rc, _ = kos(d)
            yaz(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})")
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    yaz(f"x411_son_tarama mutasyon: {ok}/{toplam}")
    (KOK / "tools/numbers/x411_son_tarama_karnesi.txt").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
