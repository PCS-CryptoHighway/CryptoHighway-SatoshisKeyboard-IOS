#!/usr/bin/env python3
"""laser_onizleme_guard MUTASYON SINAVI (iOS Blok 348, KARAR 112 D-2).

Her bilinçli bozma 🔴, kontroller ✅. iOS dosyaları bayt bayt geri yazılır;
Server dosyası ASLA yazılmaz: `tycoon.service.ts` geçici bir kopyaya alınır
ve nöbet o kopyaya `CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/numbers/laser_onizleme_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "numbers" / "laser_onizleme_guard.py"
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "Service/BackendService/TycoonService.swift"
MODEL = UYG / "Service/BackendService/TycoonOnizleme.swift"
VM = UYG / "ViewModel/TycoonViewModel.swift"
EKRAN = UYG / "View/Main/Game/LFALaserView.swift"
EN_DICT = UYG / "Localization/en.lproj/Localizable.stringsdict"
EN_LZ = UYG / "Localization/en.lproj/Localizable.strings"
TR_LZ = UYG / "Localization/tr.lproj/Localizable.strings"
TR_DICT = UYG / "Localization/tr.lproj/Localizable.stringsdict"
DEFTER = KOK / "tools/i18n/karar110_onaysiz_tr.txt"
SRV = "src/features/v3-tycoon/tycoon.service.ts"

# (ad, hedef, eski, yeni, beklenen kırmızı). hedef: Path (iOS) ya da "srv:<göreli>".
MUTASYON = [
    ("M1 önizleme yolu değişir", SERVIS,
     '"/v3/tycoon/overload/preview", method: .GET', '"/v3/tycoon/overload", method: .GET', True),
    ("M2 önizleme POST olur", SERVIS,
     '"/v3/tycoon/overload/preview", method: .GET', '"/v3/tycoon/overload/preview", method: .POST', True),
    ("M3 VM önizleme ucunu çağırmaz", VM,
     "TycoonService.shared.previewPassiveHarvest(bearerToken: token)",
     "TycoonService.shared.claimPassiveHarvest(bearerToken: token)", True),
    ("M4 hasat sonrası önizleme tazelenmez", VM,
     "                self.onizlemeOku()\n", "", True),
    ("M5 ekran açılınca önizleme okunmaz", EKRAN,
     "            tycoonVM.onizlemeOku()\n", "", True),
    ("M6 DTO alanı opsiyonel olur (eksikte sessiz sıfır)", MODEL,
     "    let canClaim: Bool\n", "    let canClaim: Bool?\n", True),
    ("M7 Swift DTO'da Server'da olmayan alan", MODEL,
     "    let maxHours: Double\n\n", "    let maxHours: Double\n    let cap: Double = 0\n\n", True),
    ("M8 tavan literal `SureBirimi.saat(12)`", EKRAN,
     'Text(verbatim: "· " + SureBirimi.saat(Int(tavan)))', 'Text(verbatim: "· " + SureBirimi.saat(12))', True),
    ("M9 tavan `?? 12` ile doldurulur", EKRAN,
     "let tavanSaat = g.tavanSaat ?? tycoonVM.harvestResult?.maxHours",
     "let tavanSaat = g.tavanSaat ?? tycoonVM.harvestResult?.maxHours ?? 12", True),
    ("M10 oran literal 1_500_000", EKRAN,
     "if let oranP1X, let d = Double(oranP1X), d > 0 {",
     "if let oranP1X, let d = Double(oranP1X), d > 0, d <= 1_500_000 {", True),
    ("M11 saatlik $ literal 15000", EKRAN,
     "if let oranP1X, let d = Double(oranP1X), d > 0 {",
     "if let oranP1X, let d = Double(oranP1X), d > 0, d / 100 <= 15000 {", True),
    ("M12 dizede tavan «12 hours»", EKRAN,
     'Text(verbatim: "· " + SureBirimi.saat(Int(tavan)))', 'Text(verbatim: "· 12 hours")', True),
    ("M13 önizleme hatası OFFLINE yazmaz", VM,
     "self.onizleme = .cevrimdisi", "self.onizleme = .yukleniyor", True),
    ("M14 VM önizleme uydurur", VM,
     "self.onizleme = .cevrimdisi",
     'self.onizleme = .okundu(TycoonOnizleme(pendingAmount: "0", offlineHours: 0, capped: false, '
     'baselineAt: "", calculatedAt: "", canClaim: true, ratePerHour: "0", maxHours: 0))', True),
    ("M15 OFFLINE rozeti başka anahtar", EKRAN,
     'SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi"', 'SKRozet(metin: AppLocale.t("sk.iz.offline"', True),
    ("M16 ödül duvarı kalkar (Topla çizilir)", EKRAN,
     'SKOdulDuvari(kaynak: "lfa_laser")', "harvestButton(acik: false)", True),
    ("M17 tavan satırı çoğulsuz düz t()", EKRAN,
     'AppLocale.plural("lfa.laser.status.capped", Int(saat.rounded(.down)))',
     'String(format: AppLocale.t("lfa.laser.status.capped"), Int(saat.rounded(.down)))', True),
    ("M18 403 bağlama yoluna gitmez", VM,
     'NotificationCenter.default.post(name: .presentAccountLink, object: "lfa_laser")',
     'self.errorMessage = appError.localizedDescription', True),
    ("M19 OFFLINE iken düğme açık (fikstür)", MODEL,
     "            return .init(yukleniyor: false, cevrimdisi: true, bekleyenP1X: nil, oranP1X: nil,\n"
     "                         tavanSaat: nil, durum: nil, dugme: .kapali)",
     "            return .init(yukleniyor: false, cevrimdisi: true, bekleyenP1X: nil, oranP1X: nil,\n"
     "                         tavanSaat: nil, durum: nil, dugme: .acik)", True),
    ("M20 tavan durumu sabit 12 (fikstür: maxHours 7 düşer)", MODEL,
     "durum = .tavanDolu(saat: o.maxHours)", "durum = .tavanDolu(saat: 12)", True),
    ("M21 canClaim yok sayılır (fikstür)", MODEL,
     "let dugme: Dugme = !o.canClaim ? .odulDuvari", "let dugme: Dugme = false ? .odulDuvari", True),
    ("M22 biçimsiz tutar kabul edilir (fikstür)", MODEL,
     "guard Self.tutarMi(pendingAmount), Self.tutarMi(ratePerHour),", "guard Self.tutarMi(ratePerHour),", True),
    ("M23 claimed:false durum boş değil (fikstür)", MODEL,
     "if sonucClaimed == false {", "if sonucClaimed == nil && false {", True),
    ("M24 EN tavan cümlesi literal 12", EN_DICT,
     "It stops filling at %#@hours@.</string>", "It stops filling at 12 hours.</string>", True),
    ("M25 onaylı (onay 52) stringsdict satırı deftere döner", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.stringsdict\tlfa.laser.status.capped/hours/other\t%d saatte\n", True),
    ("M26 Server önizleme `canClaim` taşımaz", "srv:" + SRV,
     "    canClaim: await pasifHasatUygunMu(userId),\n", "", True),
    ("C4 Server tavan değişir → iOS metni sayısız, nöbet yeşil kalır (D-4: sayı DTO'dan)", "srv:" + SRV,
     "const MAX_OFFLINE_HOURS = 12;", "const MAX_OFFLINE_HOURS = 24;", False),
    ("M27 harvestBody yeniden tavan rakamı taşır (rol kırılır)", TR_LZ,
     '"lfa.laser.harvestBody" = "Sen yokken lazerin ürettiği.";',
     '"lfa.laser.harvestBody" = "Sen yokken lazerin ürettiği. 12 saatte dolmayı bırakır.";', True),
    ("C0 Server oran değişir → nöbet yeni Server değerini arar (iOS kodunda yok, yeşil)", "srv:" + SRV,
     "const P1X_PER_HOUR = 1_500_000;", "const P1X_PER_HOUR = 2_000_000;", False),
    # onay 51 §D (L9 tek ad)
    ("M29 TR sheet başlığı ikinci ada döner «Laser Hasadı»", TR_LZ,
     '"lfa.laser.harvestTitle" = "Laser Verimi — Sunucu Hasadı";', '"lfa.laser.harvestTitle" = "Laser Hasadı";', True),
    ("M30 EN rehber Master'ı hasada bağlar", EN_LZ,
     '"lfa.tut.nav.laser.sub" = "Laser Yield — server harvest";',
     '"lfa.tut.nav.laser.sub" = "Masters\' yield — harvest hub";', True),
    ("M31 onaylı (onay 52) rehber satırı deftere döner", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tlfa.tut.nav.laser.sub\tLaser Verimi — sunucu hasadı\n", True),
    ("M32 başka lfa.laser satırında «Master» verimi", EN_LZ,
     '"lfa.laser.manageEquipment" = "MANAGE EQUIPMENT";', '"lfa.laser.manageEquipment" = "MANAGE MASTERS";', True),
    ("M33 ürün adı değişir, sheet eski adla kalır", TR_LZ,
     '"lfa.laser.yieldTitle" = "Laser Verimi";', '"lfa.laser.yieldTitle" = "Lazer Verimi";', True),
    ("C1 yorumda oran sabiti serbest", EKRAN,
     "    // MARK: - Harvest Card (single, focused)\n",
     "    // MARK: - Harvest Card (single, focused) — eski sabit 1_500_000 / 15000 / 12 hours\n", False),
    ("C2 Server yorum satırı serbest", "srv:" + SRV,
     "const RATE_META = {", "// not: 15000 $/sa\nconst RATE_META = {", False),
    ("C3 VM yorumunda «12 hours» serbest", VM,
     "    private var onizlemeIstegi: AnyCancellable?\n",
     "    // \"12 hours\" eski blurb sözüdür\n    private var onizlemeIstegi: AnyCancellable?\n", False),
]


def kos(srv_kopya: pathlib.Path) -> bool:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    env.setdefault("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode != 0


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory(prefix="chw-laser-mut-") as d:
        kopya = pathlib.Path(d)
        (kopya / SRV).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(kaynak / SRV, kopya / SRV)
        if kos(kopya):
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, kirmizi in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                sonuc = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if sonuc == kirmizi:
                gecen += 1
                print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
            else:
                hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
        if kos(kopya):
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 laser_onizleme mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ laser_onizleme mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
