#!/usr/bin/env python3
"""ingilizce_soz_323_guard MUTASYON SINAVI (iOS Blok 323, KARAR 110 (e) eki).

Her bilinçli bozma 🔴 ve DOĞRU yasadan (çıktıda beklenen yasa kodu), kontroller ✅.
iOS dosyaları bayt bayt geri yazılır (SHA karşılaştırması); Server dosyaları
ASLA yazılmaz: dört seed kaynağı geçici bir kopyaya alınır ve nöbet o kopyaya
`CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/i18n/ingilizce_soz_323_mutasyon.py
"""
from __future__ import annotations

import hashlib
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "i18n" / "ingilizce_soz_323_guard.py"
BH = KOK / "CryptoHighway" / "Utils" / "BuyukHarf.swift"
TR = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"
TR_LOADOUT = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Loadout.strings"
TR_KUNYE = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Kunye.strings"
EN_KUNYE = KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Kunye.strings"
KUNYE_METIN = KOK / "CryptoHighway" / "Components" / "Inventory" / "KunyeMetin.swift"
BILGI_TR = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr" / "terminal.icerik.tr.json"
TR_UYANIS = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "SKUyanis.strings"
STAT_VM = KOK / "CryptoHighway" / "ViewModel" / "StatisticsViewModel.swift"
UYG = KOK / "CryptoHighway"
KASA = UYG / "Extensions&Enums" / "RDLKasa.swift"
ITEM_STAGE = UYG / "View" / "Main" / "Profile" / "ProfileSubViews" / "ItemStageView.swift"
LSA = UYG / "SK" / "Lsa" / "SKLsaEkrani.swift"
VIP = UYG / "View" / "Main" / "VIP" / "VIPStatusView.swift"
FOOTING = UYG / "Components" / "Footing" / "FootingSerit.swift"
IOS_DOSYALAR = (BH, TR, TR_LOADOUT, TR_KUNYE, EN_KUNYE, KUNYE_METIN, BILGI_TR, TR_UYANIS, STAT_VM, NOBET,
                KASA, ITEM_STAGE, LSA, VIP, FOOTING)
SRV_DOSYALAR = ("src/seed/item.seed.json", "src/seed/start.ts",
                "src/seed/sk-items.seed.ts", "src/seed/coin-esyalari.seed.ts")
ITEM, START, SK, COIN = (f"srv:{g}" for g in SRV_DOSYALAR)

# (ad, hedef, eski, yeni, beklenen yasa kodu — None = kontrol, yeşil kalmalı)
MUTASYON = [
    ("M1 katalog «Fire»ı düşürür", BH, '"Fetcher", "Fire",', '"Fetcher",', "L1"),
    ("M2 katalog Server'da olmayan «Laser» kazanır", BH, '"Lens", "Lifter",', '"Laser", "Lens", "Lifter",', "L1"),
    ("M3 Server yeni eşya adı («Eraser Lily») — liste ardından gelmedi", ITEM,
     '"name": "Eraser",', '"name": "Eraser Lily",', "L1"),
    ("M4 Server «Fire Master» → «Blaze Master»", START, "name: 'Fire Master',", "name: 'Blaze Master',", "L1"),
    ("M5 karar «Ancient»ı düşürür", BH, '"Again", "Ancient", "Arcade",', '"Again", "Arcade",', "L2"),
    ("M6 karar sırası bozulur", BH, '"Founder", "Fun",', '"Fun", "Founder",', "L3"),
    ("M7 «Keyboard» iki dizide birden", BH, '"JUP", "KEYS", "LFA",', '"JUP", "KEYS", "Keyboard", "LFA",', "L2"),
    ("M8 `.dil` yine tüm-metin yerelle (kelime düzeyi yok)", BH,
     "return kip == .dil ? IngilizceSozler.buyut(String(self), yerel: yerel) : uppercased(with: yerel)",
     "return uppercased(with: yerel)", "P1"),
    ("M9 söz araması büyük/küçük harfe duyarlı", BH,
     "let k = soz.lowercased(with: UygulamaDili.kodYereli)", "let k = soz", "P1"),
    ("M10 İngilizce çoğul (söz + s) tanınmaz", BH,
     'return k.count > 2 && k.hasSuffix("s") && kume.contains(String(k.dropLast()))', "return false", "P1"),
    ("M11 Türkçe söz de yerelsiz büyür (KADİM → KADIM)", BH,
     "let y = sozMu && iceriyor(parca) ? UygulamaDili.kodYereli : yerel", "let y = UygulamaDili.kodYereli", "P1"),
    ("M12 söz öneki eşleşir (Firestorm → FIRESTORM)", BH,
     "if kume.contains(k) { return true }", "if kume.contains(where: { k.hasPrefix($0) }) { return true }", "P1"),
    ("M13 Server COIN_ADI okunamaz (vakum)", COIN, "const COIN_ADI:", "const COIN_ADI_X:", "V1"),
    ("M14 Server kanonik hattı sk-items'ı çağırmaz", START, "await seedSkItems(prisma);", "void 0;", "L4"),
    ("M15 Server'a Türkçe ad girer", ITEM, '"name": "Eraser",', '"name": "Silgi Şahı",', "L4"),
    # KARAR 107 Fire rolü (R1) — Blok 323 eki
    ("M16 TR kadran yine «ATEŞ YIĞINI»", TR_LOADOUT, '"loadout.dial.fire" = "FIRE YIĞINI";',
     '"loadout.dial.fire" = "ATEŞ YIĞINI";', "R1"),
    ("M17 TR künye cümlesinde «alev yükü»", TR_KUNYE, "On APS bir fire yığını yakar;", "On APS bir alev yükü yakar;", "R1"),
    ("M18 EN künye yine «Flame stacks»", EN_KUNYE, '= "Fire stacks cap at %@.', '= "Flame stacks cap at %@.', "R1"),
    ("M19 EN yedek aynası tek başına kayar", KUNYE_METIN, '"Fire stacks cap at %@.', '"Fire stack cap at %@.', "R1"),
    ("M20 SK Bilgi TR JSON'a «ateş yığını»", BILGI_TR, "düşenler köz. Hiçbir", "düşenler ateş yığını. Hiçbir", "R1"),
    # Blok 327 — KARAR 57 "İngilizce kalanlar" (L2 · N4 · L5)
    ("M21 karar «Strike»ı düşürür (First Strike → FİRST STRİKE)", BH, '"Strike", "VIRTUAL",',
     '"VIRTUAL",', "L2"),
    ("M22 karar «sniper»ı düşürür (anti-sniper)", BH, '"rug", "sniper", "stop",', '"rug", "stop",', "L2"),
    ("M23 katalog «AGAIN» kazanır (karar «Again» ile yalnız harf büyüklüğü farkı)", BH,
     '"Fetcher", "Fire",', '"AGAIN", "Fetcher", "Fire",', "L2"),
    ("M24 liste imzası eski (ddc28792…) kalır", NOBET, 'LISTE_IMZASI = "6ed39f36501ad6cf"',
     'LISTE_IMZASI = "ddc2879253341e9b"', "L5"),
    ("M25 TR tablo «FİRST STRİKE» saklar", TR, "açılış sayfasındaki First Strike ile",
     "açılış sayfasındaki FİRST STRİKE ile", "N4"),
    ("M26 Swift literali «AGAİN» saklar", STAT_VM, 'case "lfa": return "Laser Focus Again"',
     'case "lfa": return "LASER FOCUS AGAİN"', "N4"),
    # Blok 328 — kasa yolunda katalog adı (T1 · T2)
    ("M27 ItemStage eşya adı yine çıplak Text (rol .satir)", ITEM_STAGE,
     "RDLBuyukMetin(EsyaAdi.goster(item.name, kod: item.itemCode))",
     "Text(verbatim: EsyaAdi.goster(item.name, kod: item.itemCode))", "T1"),
    ("M28 LSA coin adı yine çıplak Text (rol .etiket)", LSA,
     'RDLBuyukMetin(SKLsaMetin.f("lsa.lockedOn", pazar?.name ?? s.market))',
     'Text(SKLsaMetin.f("lsa.lockedOn", pazar?.name ?? s.market))', "T1"),
    ("M29 VIP kademe adı yine çıplak Text (rol .bolum)", VIP, "RDLBuyukMetin(t.name)", "Text(verbatim: t.name)", "T1"),
    ("M30 ad kapsayıcı blokta (HStack { Text } + rol), zincirde değil", ITEM_STAGE,
     "RDLBuyukMetin(EsyaAdi.goster(item.name, kod: item.itemCode))",
     "HStack {\n                Text(verbatim: item.displayName)\n            }", "T1"),
    ("M31 RDLBuyukMetin büyütmez, rol kasasını açık bırakır", KASA,
     "Text(verbatim: metin.buyukHarf(.dil)).appBuyukHarf(nil)", "Text(verbatim: metin).appBuyukHarf()", "T2"),
    ("M32 FootingSerit istisnası bayat (satır değişti)", FOOTING,
     "Text(verbatim: footing.name)", "Text(verbatim: footing.name.buyukHarf(.dil))", "T1"),
    ("K6 VIP adı Text içinde buyukHarf(.dil) ile", VIP, "RDLBuyukMetin(t.name)",
     "Text(verbatim: t.name.buyukHarf(.dil)).appBuyukHarf(nil)", None),
    ("K7 VIP adı RDLCarpanliMetin ile (o da buyukHarf(.dil))", VIP, "RDLBuyukMetin(t.name)", "RDLCarpanliMetin(t.name)", None),
    ("K5 TR tablo Türkçe «İLK» + İngilizce «STRIKE» büyük saklar", TR_UYANIS,
     '"uyanis.strike.kapali" = "İlk strike henüz açık değil.";',
     '"uyanis.strike.kapali" = "İLK STRIKE henüz açık değil.";', None),
    ("K4 Streak rolünün «alev»i (ayrı rol) değişir", TR, '"tutorialhub.sub.streak" = "Günlük alışkanlık — alevi canlı tut";',
     '"tutorialhub.sub.streak" = "Günlük alışkanlık — alevi hep canlı tut";', None),
    ("K1 BuyukHarf'ta yorum değişir", BH, "/// Yerelsiz küçük harfli arama kümesi.",
     "/// Yerelsiz küçük harfli arama kümesi (kontrol).", None),
    ("K2 Server adı aynı sözlerle yeniden dizilir", SK, "name: 'Keyboard Cosmetic',",
     "name: 'Cosmetic Keyboard',", None),
    ("K3 TR tablo İngilizce sözü küçük harfle taşır", TR,
     '"forge.refineFire" = "REFINE FIRE (REFINE MASTER)";',
     '"forge.refineFire" = "Refine Fire (Refine Master)";', None),
]


def kos(srv_kopya: pathlib.Path) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    env.setdefault("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def sha(p: pathlib.Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    kaynak = ortak_kok("ev")
    ios_ilk = {p: sha(p) for p in IOS_DOSYALAR}
    with tempfile.TemporaryDirectory(prefix="chw-ingsoz-323-mut-") as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        rc, _ = kos(kopya)
        if rc != 0:
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, yasa in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                rc, cikti = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if yasa is None:
                dogru = rc == 0
            else:
                dogru = rc != 0 and f"· {yasa} " in cikti
            if dogru:
                gecen += 1
                print(f"  ✓ {ad} → {'✅' if yasa is None else '🔴 ' + yasa}")
            else:
                ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("·")), cikti[:120])
                hata.append(f"{ad}: beklenen {'✅' if yasa is None else '🔴 ' + yasa}, çıkan rc={rc} «{ilk[:110]}»")
        rc, _ = kos(kopya)
        if rc != 0:
            hata.append("geri alma sonrası nöbet kırmızı")
    for p, h in ios_ilk.items():
        if sha(p) != h:
            hata.append(f"{p.name} geri yazılmadı (SHA farklı)")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 ingilizce_soz_323 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ ingilizce_soz_323 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı doğru yasadan + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅, SHA birebir)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
