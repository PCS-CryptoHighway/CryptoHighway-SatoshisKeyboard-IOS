#!/usr/bin/env python3
"""
SK EFSANE KAYBI — mutasyon sınavı (2026-09-29 · DERSLER KARAR 28 b)
  nöbet: tools/numbers/sk_efsane_kayip_guard.py

  M1 · `trial` eski hâline döner (EMBER = deneme, kayıp dahil)   → K2 kırmızı
  M2 · seçici yine `!n.trial` ile süzer                          → K3 kırmızı
  M3 · `SKOrsMetin.ad` efsaneyi kademe adıyla yazar               → K4 kırmızı
  M4 · örs başlığı efsane dalını kaybeder                        → K4 kırmızı
  M5 · rozet deneme dalı kayıptan önce                           → K5 kırmızı
  M6 · yerel engel LEGEND_LOST satırı sökülür                    → K6 kırmızı
  M7 · engel haritası LEGEND_LOST'u bilmez                       → K6 kırmızı
  M8 · TR kataloğu kayıp rozetini "DENEME" yazar                 → K7 kırmızı
  M9 · DTO `lostToKeeperNo` alanı sökülür                        → K1 kırmızı
  KONTROL · `!n.trial` yalnız YORUMDA anılır                      → yeşil

Yedek DİSKTE (`tools/numbers/.mutasyon-sk-efsane-kayip/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
ORS = IOS / "CryptoHighway/SK/Ors"
SERVIS = ORS / "SKOrsServisi.swift"
SECICI = ORS / "SKOrsKlavyeSecici.swift"
TARIF = ORS / "SKOrsTarif.swift"
VURUS = ORS / "SKOrsVurusu.swift"
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = IOS / "tools/numbers/sk_efsane_kayip_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-sk-efsane-kayip"
DOSYALAR = [SERVIS, SECICI, TARIF, VURUS, TR]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, " | ".join(s.strip() for s in satirlar[:1])


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    ("M1 trial eski hâl", SERVIS,
     'var trial: Bool { !kayip && (trialEndsAt != nil || status?.buyukHarf(.kod) == "EMBER") }',
     'var trial: Bool { trialEndsAt != nil || status?.buyukHarf(.kod) == "EMBER" }'),
    ("M2 seçici trial süzgeci", SECICI, "guard n.elde else { return }", "guard !n.trial else { return }"),
    ("M3 ad kademe adıyla", SECICI, "        if n.efsane { return efsaneAdi }\n", ""),
    ("M4 örs başlığı", VURUS, "        if nesne.efsane { return SKOrsMetin.efsaneAdi }", "        if false { return SKOrsMetin.efsaneAdi }"),
    ("M5 rozet sırası", SECICI,
     '        if n.kayip { return AppLocale.t("sk.ors.rozet.kayip", value: "LOST") }\n        if n.trial { return AppLocale.t("sk.ors.rozet.trial", value: "TRIAL") }\n',
     '        if n.trial { return AppLocale.t("sk.ors.rozet.trial", value: "TRIAL") }\n        if n.kayip { return AppLocale.t("sk.ors.rozet.kayip", value: "LOST") }\n'),
    ("M6 yerel engel", TARIF, '            if nesne.kayip { return "LEGEND_LOST" }\n', ""),
    ("M7 engel haritası", SERVIS, '        case "LEGEND_LOST": return "sk.ors.engel.kayip"\n', ""),
    ("M8 TR rozet", TR, '"sk.ors.rozet.kayip" = "KAYBEDİLDİ";', '"sk.ors.rozet.kayip" = "DENEME";'),
    ("M9 DTO alanı", SERVIS, "    let lostToKeeperNo: Int?\n", ""),
]


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {p: YEDEK / (p.name + ".orijinal") for p in DOSYALAR}
    for p, o in orj.items():
        shutil.copyfile(p, o)
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print(f"TABAN  rc={rc}  {sat}")
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    sonuc = []
    try:
        for ad, p, eski, yeni in MUTASYONLAR:
            degis(p, eski, yeni)
            rc, sat = kos()
            ok = rc != 0
            sonuc.append(ok)
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc}  {sat}")
            shutil.copyfile(orj[p], p)
        degis(SECICI, "guard n.elde else { return }", "guard n.elde else { return } // eskiden: guard !n.trial")
        rc, sat = kos()
        ok = rc == 0
        sonuc.append(ok)
        print(f"{'✓' if ok else '✕'} KONTROL yorum: rc={rc}  {sat}")
    finally:
        for p, o in orj.items():
            shutil.copyfile(o, p)
    bozuk = [p.name for p in DOSYALAR if sha(p) != ilk[p]]
    if bozuk:
        print("🔴 KAYNAK GERİ KONMADI:", bozuk)
        return 2
    n = sum(sonuc)
    print(f"MUTASYON {n}/{len(sonuc)} yakalandı · kaynak SHA birebir")
    return 0 if n == len(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
