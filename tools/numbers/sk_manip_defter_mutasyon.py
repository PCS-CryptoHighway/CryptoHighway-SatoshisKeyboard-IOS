#!/usr/bin/env python3
"""
MUTASYON SINAVI — `sk_manip_defter_guard.py` (iOS Blok 237, 2026-10-15)

  M1 · makas yine `oranYuzde` (eski kusur)                        → D1
  M2 · makas `bps` ile                                             → D1
  M3 · makas bloğu silinir (SPREAD çizilmez)                       → D1 VAKUM
  M4 · köprü `RUGGED` case'ini düşürür (default → lowercased)      → D3
  M5 · rozet `case "rugged"` silinir                               → D3
  M6 · kart rozeti `enstruman.status` okur                         → D4
  M7 · Server kökü yok (`SK_SUNUCU_WORKTREE=Server-yok-237`)       → ÖLÇÜLEMEDİ (rc≠0)
  M8 · rozet `case "pumping"` silinir (lansman sözlüğü)            → D5
  KONTROL · yorum satırında `oranYuzde(s` geçer                     → yeşil

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/sk_manip_defter_guard.py"
DEFTER = APP / "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift"
PIYASA = APP / "SK/Ekranlar/Manipulation/SKManipPiyasaKarti.swift"
SERVIS = APP / "SK/Servis/SKPiyasaServisi.swift"
PARCALAR = APP / "SK/Bilesen/SKPiyasaParcalari.swift"
KORUNAN = [NOBET, DEFTER, PIYASA, SERVIS, PARCALAR]

MAKAS = 'SKPiyasaBicim.dolarFiyat(s, dil: AppLocale.paraDili)'


def kos(ortam=None):
    env = dict(os.environ)
    if ortam:
        env.update(ortam)
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), env=env)
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 makas yine yüzde", DEFTER, MAKAS, "SKPiyasaBicim.oranYuzde(s, dil: AppLocale.paraDili, basamak: 2)", "D1"),
    ("M2 makas bps", DEFTER, MAKAS, "SKPiyasaBicim.bps(s, dil: AppLocale.paraDili)", "D1"),
    ("M3 makas bloğu yok", DEFTER, "if let s = d.spread {", "if let s = d.bestAsk, false {", "D1"),
    ("M4 köprü RUGGED düşer", SERVIS, '        case "RUGGED": return "rugged"\n', "", "D3"),
    ("M5 rozet rugged yok", PARCALAR,
     '        case "rugged": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.rugged", "RUGGED"), renk: .rdlZarar, bicim: .dolgu, murekkep: .rdlZemin)\n',
     "", "D3"),
    ("M6 kart ham status", PIYASA, "SKTokenDurumRozeti(durum: enstruman.durum)", "SKTokenDurumRozeti(durum: enstruman.status)", "D4"),
    ("M8 rozet pumping yok", PARCALAR,
     '        case "pumping": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.pumping", "PUMPING"), renk: .rdlAmber, bicim: .dolgu, murekkep: .rdlZemin)\n',
     "", "D5"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            once = p.read_bytes()
            degis(p, eski, yeni)
            if p.read_bytes() == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and iz in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        rc, cikti = kos({"SK_SUNUCU_WORKTREE": "Server-yok-237"})
        yakaladi = rc != 0 and "ÇÖZÜLEMEDİ" in cikti
        print(f"{'✓' if yakaladi else '✕'} M7 Server kökü yok: rc={rc} iz=ÇÖZÜLEMEDİ {'yakalandı' if yakaladi else 'KAÇTI'}")
        sonuc.append(yakaladi)
        degis(DEFTER, "                        if let s = d.spread {",
              "                        // eski: SKPiyasaBicim.oranYuzde(s, dil: AppLocale.paraDili, basamak: 2)\n                        if let s = d.spread {")
        rc, _ = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL yorum satırı: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    n = sum(sonuc)
    print(f"{'✅' if all(sonuc) else '🔴'} SK MANİP DEFTER MUTASYON {n}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
