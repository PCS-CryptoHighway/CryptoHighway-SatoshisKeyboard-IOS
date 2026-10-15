#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_deneme_gorunum_guard.py (Blok 267 · T3; not §9 T3 satırı)

  M1  dedektörde ilk-cevap kuralı söküldü (önceki nil → boş akıl)        → G1 🔴
  M2  açılımda `atMs > 0` söküldü                                         → G2 🔴
  M3  bitiş dalı söküldü                                                  → G3 🔴
  M4  replay doğumu söküldü                                               → G4 🔴
  M5  çip `bitti` fazında da TRIAL basıyor                                → G5 🔴
  M6  çip GUIDE dalı kalktı                                               → G5 🔴
  M7  kayma silindi (oyun saati = cihaz saati)                            → G7 🔴
  M8  çip şimdiyi cihazdan alıyor                                         → G7 🔴
  M9  dürtü dalı silindi (trial → /sk/path yok)                           → G6 🔴
  M10 saf kural her sebepte yolu tazeler                                  → G6 🔴
  M11 DTO alanı Server'dan ayrıştı (atMs → at)                            → S 🔴
  M12 `trial` zorunlu oldu (eski sunucu kırılır)                          → S 🔴
  M13 zamanlayıcı iptalsiz (birikir)                                      → Z 🔴
  M14 EN söz web'den ayrıştı                                              → D 🔴
  M15 servis dedektörü çağırmıyor                                         → G1 🔴
  M16 TR söz web TR'den ayrıştı (onay 21)                                 → D 🔴
  M17 onaylı satır onaysız deftere döndü                                  → D 🔴

Dosyalar geçici bozulur, nöbet koşar, bayt bayt geri yazılır.
Koşum: SK_SUNUCU_WORKTREE=Server python3 tools/numbers/sk_deneme_gorunum_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_deneme_gorunum_guard.py")
GOR = KOK / "CryptoHighway/SK/Rehber/SKDenemeGorunumu.swift"
DURTU = KOK / "CryptoHighway/Service/RealTime/SKCuzdanDurtusu.swift"
BAG = KOK / "CryptoHighway/Service/RealTime/SKCuzdanDurtusuBagi.swift"
SERVIS = KOK / "CryptoHighway/SK/Servis/SKIlerlemeServisi.swift"
USTBAR = KOK / "CryptoHighway/SK/Kabuk/SKUstBar.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
DEFTER = KOK / "tools/i18n/deneme267_onaysiz_tr.txt"

MUTASYONLAR = [
    ("M1 ilk-cevap kuralı yok", "G1", GOR,
     "        guard let onceki else { return (sonraki, nil) }\n",
     "        let onceki = onceki ?? SKDenemeGorulen(acilanlar: [], klavyeler: [], bitti: false)\n"),
    ("M2 atMs>0 yok", "G2", GOR, "$0.atMs > 0 && ", ""),
    ("M3 bitiş dalı yok", "G3", GOR,
     "            if !tiers.isEmpty { bitis = SKDenemeBitisGosterimi(tiers: tiers, replay: false) }\n", ""),
    ("M4 replay doğumu yok", "G4", GOR,
     "                acilim = SKDenemeAcilimGosterimi(tier: k.tier, plus: k.plus, klavyeId: k.id, replay: true)\n",
     "                _ = k\n"),
    ("M5 bitti fazında çip", "G5", GOR,
     "        guard g.faz == .canli || g.faz == .bitiyor || g.faz == .replay else { return nil }\n",
     "        guard g.faz != .yok else { return nil }\n"),
    ("M6 GUIDE dalı yok", "G5", USTBAR,
     '        Text(AppLocale.t("sk.bar.guide", value: "GUIDE"))\n', '        Text(verbatim: "")\n'),
    ("M7 kayma silindi", "G7", GOR,
     "        cihazEpochMs + (sunucuFarkiMs ?? 0)\n", "        cihazEpochMs\n"),
    ("M8 çip cihaz saatiyle", "G7", USTBAR,
     "sunucuFarkiMs: SKOyunSaati.ortak.saat.sunucuFarkiMs)\n        if let d",
     "sunucuFarkiMs: nil)\n        if let d"),
    ("M9 dürtü dalı yok", "G6", BAG,
     "                    Task { await SKIlerlemeServisi.ortak.yenile() }\n", ""),
    ("M10 her sebep yolu tazeler", "G6", DURTU,
     'static func yolTazeler(_ sebep: String) -> Bool { sebep == "trial" }',
     'static func yolTazeler(_ sebep: String) -> Bool { !sebep.isEmpty }'),
    ("M11 DTO alanı ayrıştı", "S", GOR, "    let atMs: Int64\n", "    let at: Int64\n    var atMs: Int64 { at }\n"),
    ("M12 trial zorunlu", "S", SERVIS, "    let trial: SKDenemeDurumuDTO?\n", "    let trial: SKDenemeDurumuDTO\n"),
    ("M13 zamanlayıcı iptalsiz", "Z", SERVIS, "        zamanlayici?.cancel()\n", ""),
    ("M14 EN söz ayrıştı", "D", EN, '"sk.bar.trial" = "TRIAL";', '"sk.bar.trial" = "Trial";'),
    ("M15 servis dedektörsüz", "G1", SERVIS,
     "        let sonuc = SKDenemeKurali.gecis(onceki: denemeGorulen, yeni: trial, simdiMs: simdi)\n",
     "        let sonuc: (gorulen: SKDenemeGorulen?, gosterim: SKDenemeGosterimi?) = (nil, nil)\n"),
    ("M16 TR söz ayrıştı", "D", TR, '"sk.bar.trial.ends" = "DENEME BİTİYOR";', '"sk.bar.trial.ends" = "DENEME BITIYOR";'),
    ("M17 onaylı satır deftere döndü", "D", DEFTER, "bayt) → çıkarıldı;", "bayt) → çıkarıldı;\nsk.bar.trial\n#"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    asil = {p: p.read_bytes() for p in (GOR, DURTU, BAG, SERVIS, USTBAR, EN, TR, DEFTER)}
    if kos()[0] != 0:
        print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE kırmızı; sınav anlamsız.")
        return 1
    gecen = 0
    try:
        for ad, yasa, hedef, eski, yeni in MUTASYONLAR:
            metin = asil[hedef].decode("utf-8")
            if metin.count(eski) != 1:
                print(f"🔴 {ad:30s} → ÇAPA TUTMADI ({metin.count(eski)})")
                continue
            hedef.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                hedef.write_bytes(asil[hedef])
            if kod == 1 and f"✕ {yasa} " in cikti:
                gecen += 1
                print(f"🟢 {ad:30s} → {yasa} kırıldı")
            else:
                print(f"🔴 {ad:30s} → {yasa} KIRILMADI (çıkış {kod})")
    finally:
        for p, b in asil.items():
            p.write_bytes(b)
    geri = all(p.read_bytes() == b for p, b in asil.items())
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı · geri yazım "
          f"{'✅' if geri else '🔴'}")
    return 0 if gecen == len(MUTASYONLAR) and geri else 1


# Keşif deseni tek parça YAZILMAZ (nobetler.sh onu nöbet sayar).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
