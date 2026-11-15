#!/usr/bin/env python3
"""X300 KABUK + TRAIN ONARIMLARI — mutasyon koşusu (2026-11-15) · tools/numbers/x300_kabuk_train_guard.py

Depo dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X300_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı —
çıktıda o yasa 🔴 basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x300_kabuk_train_guard.py"
PULSE = "CryptoHighway/NewComponents/Common/PulseMark.swift"
UST = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
UVM = "CryptoHighway/ViewModel/UserViewModel.swift"
AVA = "CryptoHighway/Components/Common/Avatar.swift"
PIT = "CryptoHighway/Components/Profile/ProfileItem.swift"
TNB = "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift"
CIC = "CryptoHighway/SK/Kabuk/SKCekmeceIcerigi.swift"
URET = "tools/lisans/uret.py"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipLikidite.swift"
PAR = "CryptoHighway/SK/Train/SKP07Parcalari.swift"
STR = [f"CryptoHighway/Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")]
HTML = "CryptoHighway/Resources/Lisanslar/lisanslar.html"
NW = ".s,.t{color:var(--soluk);margin-left:6px;font-size:12px;white-space:nowrap}"
ESKI = ".s,.t{color:var(--soluk);margin-left:6px;font-size:12px}"
T = "tavan: RozetSayisi.bildirimTavani"

MUTANTLAR = [
    # Z — zil ile çekmece aynı sayı
    ("M1 zil yine 99 tavanı (X261 hâli)", UST, f"RozetSayisi.metin(depo.ozet.okunmamis, {T})",
     "RozetSayisi.metin(depo.ozet.okunmamis, tavan: 99)", "Z"),
    ("M2 tavan 99'a çıkar", PULSE, "static let bildirimTavani = 9", "static let bildirimTavani = 99", "Z"),
    ("M3 çekmece işareti sabit 9", PULSE, f"RozetSayisi.metin(count, {T})", "RozetSayisi.metin(count, tavan: 9)", "Z"),
    ("M4 açılışta sayı okunmaz (eski hâl)", UST,
     "                    userVM.getUnreadNotificationCount()\n                    // dil-rol K10",
     "                    // dil-rol K10", "Z"),
    ("M5 köprü didSet'ten çıkar", UVM,
     "    @Published var unreadNotificationCount: Int = 0 {\n        didSet { PulseLedger.shared.setUnreadNotices(unreadNotificationCount) }\n    }\n",
     "    @Published var unreadNotificationCount: Int = 0\n", "Z"),
    ("M6 ikinci köprü çağrısı (sink'te eski satır)", UVM,
     "                self?.unreadNotificationCount = count\n",
     "                self?.unreadNotificationCount = count\n                PulseLedger.shared.setUnreadNotices(count)\n", "Z"),
    ("M7 avatar ham sayı", AVA, f"Text(verbatim: RozetSayisi.metin(userVM.unreadNotificationCount, {T}))",
     'Text("\\(userVM.unreadNotificationCount)")', "Z"),
    ("M8 profil satırı ham sayı", PIT, f"Text(verbatim: RozetSayisi.metin(badgeCount, {T}))",
     'Text("\\(badgeCount)")', "Z"),
    ("M9 nabız kırpılır (59 → «9»)", TNB, "PulseMark(count: pulse.total, kind: kind)",
     "PulseMark(count: min(pulse.total, 9), kind: kind)", "Z"),
    ("M10 çekmece satırı köprüyü okumaz", CIC, "        case .yol(.notifications):  return .anahtar(.unreadNotices)\n",
     "", "Z"),
    # L — lisans etiketi bölünmez
    ("M11 sayfada etiket bölünür (eski hâl)", HTML, NW, ESKI, "L"),
    ("M12 üreteç kuralı unutur (sonraki üretim kırar)", URET, NW, ESKI, "L"),
    ("M13 sınıfsız etiket satırı", HTML, '<span class="t">SPM</span></summary><p><a href="#lisans-Apache-2.0">Apache-2.0</a></p></details>\n<details><summary><span class="ad">AppAuth-iOS</span>',
     '<span>SPM</span></summary><p><a href="#lisans-Apache-2.0">Apache-2.0</a></p></details>\n<details><summary><span class="ad">AppAuth-iOS</span>', "L"),
    ("M14 uzun ad kelime ortasından", HTML, ".ad{font-weight:600;word-break:break-word}", ".ad{font-weight:600;word-break:break-all}", "L"),
    # P — P07 tur açılışı BAĞLANIYOR
    ("M15 bağlanıyor kuralı yok (eski hâl)", PAR,
     "        if baglaniyor && !sira.isEmpty && sira.contains(where: { !defterVar.contains($0) }) { return .baglaniyor }\n", "", "P"),
    ("M16 bağlanırken yine OFFLINE döner", PAR, "{ !defterVar.contains($0) }) { return .baglaniyor }",
     "{ !defterVar.contains($0) }) { return .cevrimdisi }", "P"),
    ("M17 merdiven bağlanma hâlini yok sayar", PAR, "if noktalar == nil && baglaniyor {", "if noktalar == nil && false {", "P"),
    ("M18 kalıp hep bağlı sayar", KAL, "let baglaniyor = tahminAsamasi && onizleme == nil && defterDurumu == nil\n",
     "let baglaniyor = false\n", "P"),
    ("M19 sebep bağlanırken boş", KAL,
     ': bekleme == .baglaniyor ? AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") : nil,', ": nil,", "P"),
    ("M20 bağlanma sınırı yok (asılı BAĞLANIYOR)", KAL,
     "        let baglanmaSiniri = Task { @MainActor in\n            try? await Task.sleep(for: .milliseconds(SKTerminalTazelik.baglanmaMs))\n"
     "            if !Task.isCancelled, defterDurumu == nil { defterDurumu = .cevrimdisi }\n        }\n        defer { baglanmaSiniri.cancel() }\n",
     "", "P"),
    ("M21 istek atılamıyorken bağlanıyor kalır", KAL, "            if defterDurumu == nil { defterDurumu = .cevrimdisi }\n            return\n",
     "            return\n", "P"),
    ("M22 sütunlar bağlanma hâlini almaz", KAL, "acik: tahminAsamasi && !mesgul, baglaniyor: baglaniyor) { b in",
     "acik: tahminAsamasi && !mesgul) { b in", "P"),
]

KONTROLLER = [
    ("K1 zil rozetinin yorumu değişir", UST, "    /// Zilin okunmamış rozeti", "    /// Zilin rozeti"),
    ("K2 DM satırının 99 tavanı (başka rol) aynen", "CryptoHighway/View/Main/Chat/DmInboxView.swift",
     "RozetSayisi.metin(t.okunmamis, tavan: 99)", "RozetSayisi.metin(t.okunmamis, tavan: 99)  "),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X300_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout + r.stderr


def kopya(hedef: Path) -> None:
    for p in list((KOK / "CryptoHighway").rglob("*.swift")) + [KOK / URET, KOK / HTML] + [KOK / x for x in STR]:
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x300-mut-") as t:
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
            tuttu = rc == 1 and ("🔴 " + beklenen) in out
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc})", flush=True)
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
    print(f"X300 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
