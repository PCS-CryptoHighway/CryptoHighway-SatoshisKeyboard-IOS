#!/usr/bin/env python3
"""
p1x_ad_guard MUTASYON SINAVI — nöbet gerçekten yakalıyor mu? (2026-10-02)

Kum havuzu: iki tablo + istisna listesi + nöbetin kendisi geçici dizine
kopyalanır; gerçek ağaç YAZILMAZ. Her mutasyon beklenen çıkışla karşılaştırılır
(1 = kırmızı, 2 = ölçülemedi); kontroller 0 (yeşil) vermeli.

  python3 tools/i18n/p1x_ad_mutasyon.py

Bu dosya bir nöbet DEĞİLDİR (keşif deseni yok); süite girmez.
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOKAL = "CryptoHighway/Localization"
TABLO = LOKAL + "/{}.lproj/Localizable.strings"
GUARD = "tools/i18n/p1x_ad_guard.py"
ISTISNA = "tools/i18n/p1x_ad_istisna.txt"


def havuz() -> Path:
    h = Path(tempfile.mkdtemp(prefix="p1x-ad-mut-"))
    for d in ("en", "tr"):
        shutil.copytree(KOK / LOKAL / f"{d}.lproj", h / LOKAL / f"{d}.lproj")
    for rel in (GUARD, ISTISNA):
        (h / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, h / rel)
    return h


def dosyada_degistir(h: Path, rel: str, eski: str, yeni: str):
    p = h / rel
    m = p.read_text(encoding="utf-8")
    assert m.count(eski) == 1, f"çapa yok/çok: {rel} {eski}"
    p.write_text(m.replace(eski, yeni), encoding="utf-8")


def deger_degistir(h: Path, dil: str, anahtar: str, yeni: str, tablo: str = "Localizable.strings"):
    p = h / LOKAL / f"{dil}.lproj" / tablo
    m = p.read_text(encoding="utf-8")
    rx = re.compile(r'^(\s*"' + re.escape(anahtar) + r'"\s*=\s*")((?:[^"\\]|\\.)*)("\s*;)', re.M)
    assert rx.search(m), f"çapa yok: {dil} {anahtar}"
    p.write_text(rx.sub(lambda x: x.group(1) + yeni + x.group(3), m, count=1), encoding="utf-8")


def satir_ekle(h: Path, dil: str, satir: str):
    p = h / TABLO.format(dil)
    p.write_text(p.read_text(encoding="utf-8") + "\n" + satir + "\n", encoding="utf-8")


def satir_sil(h: Path, dil: str, anahtar: str):
    p = h / TABLO.format(dil)
    m = p.read_text(encoding="utf-8").split("\n")
    p.write_text("\n".join(l for l in m if not l.lstrip().startswith(f'"{anahtar}"')), encoding="utf-8")


def koş(h: Path) -> int:
    return subprocess.run([sys.executable, str(h / GUARD), "--kok", str(h)],
                          capture_output=True, text=True).returncode


def taban_tablolari(h: Path):
    """origin/sk tabanı (süpürme öncesi) — nöbet 150 sızıntı görmeli (bütün tablolar)."""
    for d in ("en", "tr"):
        for y in sorted((h / LOKAL / f"{d}.lproj").iterdir()):
            rel = f"{LOKAL}/{d}.lproj/{y.name}"
            r = subprocess.run(["git", "-C", str(KOK), "show", f"61f9f620:{rel}"], capture_output=True)
            if r.returncode == 0:
                y.write_bytes(r.stdout)
    return True


MUTASYONLAR = [
    ("M1 EN cümle adı geri döndü (carousel.trust.title)", 1,
     lambda h: deger_degistir(h, "en", "carousel.trust.title", "P1X is never sold.")),
    ("M2 yalnız TR sızıntı (subs.p1xRuleShort)", 1,
     lambda h: deger_degistir(h, "tr", "subs.p1xRuleShort", "P1X asla satılmaz.")),
    ("M3 küçük harf 'p1x' (wallet.p1x)", 1,
     lambda h: deger_degistir(h, "en", "wallet.p1x", "p1x wallet")),
    ("M4 kelime sınırsız 'P1XUSDT' (yetim çift kodu)", 1,
     lambda h: deger_degistir(h, "en", "$/USDT", "P1XUSDT")),
    ("M5 R3 metindeki sayı P1X'e döndü (lfa.tutorial.onegetsu.desc)", 1,
     lambda h: deger_degistir(h, "en", "lfa.tutorial.onegetsu.desc",
                              "Right tap outside boss phase — +10 combo, costs 1M P1X.")),
    ("M6 yeni CH anahtarı P1X yazıyor", 1,
     lambda h: satir_ekle(h, "en", '"yeni.cta" = "Earn P1X";')),
    # dalga-8 (2026-10-03): liste BOŞ — bayat-istisna yasası sentetik satırla
    # kurulur: listede P1X taşımayan (çevrilmiş) bir anahtar → "bayat".
    ("M7 istisna bayat: R4 dizesi çevrildi, liste daralmadı", 1,
     lambda h: (h / ISTISNA).write_text((h / ISTISNA).read_text(encoding="utf-8")
                                        + "daily.ch.claimCta|DailyChallengeView (çevrildi)\n", encoding="utf-8")),
    ("M8 istisna anahtarı tablodan silindi", 1,
     lambda h: ((h / ISTISNA).write_text((h / ISTISNA).read_text(encoding="utf-8")
                                         + "lfa.laser.rate|LFALaserView\n", encoding="utf-8"),
                satir_sil(h, "tr", "lfa.laser.rate"))),
    ("M9 listeye tabloda olmayan anahtar eklendi", 1,
     lambda h: (h / ISTISNA).write_text((h / ISTISNA).read_text(encoding="utf-8")
                                        + "uydurma.anahtar|gerekçesiz\n", encoding="utf-8")),
    ("M10 VAKUM: tablo kırpıldı (100 satır)", 2,
     lambda h: (h / TABLO.format("en")).write_text(
         "\n".join((h / TABLO.format("en")).read_text(encoding="utf-8").split("\n")[:100]),
         encoding="utf-8")),
    ("M11 VAKUM: süpürmenin izi yok (TR 'Sanal $' silindi)", 2,
     lambda h: (h / TABLO.format("tr")).write_text(
         (h / TABLO.format("tr")).read_text(encoding="utf-8").replace("Sanal $", "Sanal"),
         encoding="utf-8")),
    ("M12 istisna listesi yok", 2, lambda h: (h / ISTISNA).unlink()),
    ("M13 TR tablosu yok", 2, lambda h: (h / TABLO.format("tr")).unlink()),
    ("M14 öz-sınav: ayrıştırıcı kör (AD deseni bozuk)", 2,
     lambda h: (h / GUARD).write_text((h / GUARD).read_text(encoding="utf-8").replace(
         'AD = re.compile(r"p1x", re.IGNORECASE)', 'AD = re.compile(r"zzz", re.IGNORECASE)'),
         encoding="utf-8")),
    ("M15 TABAN 61f9f620 (süpürme öncesi tablolar)", 1, taban_tablolari),
    ("M16 alt tablo sızıntısı (Hunt.strings, TR)", 1,
     lambda h: deger_degistir(h, "tr", "hunt.distance.inRange.caravan",
                              "P1X'in en ucuz ilanı karşılıyor.", "Hunt.strings")),
    ("M17 stringsdict sızıntısı (wallet.realizeAll.body, EN)", 1,
     lambda h: dosyada_degistir(h, f"{LOKAL}/en.lproj/Localizable.stringsdict",
                                # çapa bugünkü koda taşındı (iOS Blok 347): cümle iki girişte, bağlamla tek
                                "at current prices. Virtual $ balance updates. In-game",
                                "at current prices. P1X balance updates. In-game")),
    ("M18 bozuk stringsdict (okunamayan plist)", 2,
     lambda h: (h / LOKAL / "tr.lproj" / "Localizable.stringsdict").write_text("<plist><dict>", encoding="utf-8")),
    ("M19 VAKUM: alt tablolar yok (yalnız Localizable kaldı)", 2,
     lambda h: [y.unlink() for y in (h / LOKAL / "en.lproj").iterdir()
                if y.name != "Localizable.strings"]),
]

KONTROLLER = [
    ("K1 yorum bloğunda P1X sayılmaz",
     lambda h: satir_ekle(h, "en", '/* P1X yorum\n"x.y" = "P1X yorumda";\n*/')),
    ("K2 yalnız anahtar adında p1x (iç ad)",
     lambda h: satir_ekle(h, "en", '"yeni.p1x.title" = "$";')),
    ("K3 sk.* ayna anahtarı (sahibi Server)",
     lambda h: satir_ekle(h, "en", '"sk.yeni.birim" = "P1X";')),
    ("K4 dokunulmamış havuz", lambda h: None),
]


def main() -> int:
    kirmizi_ok, toplam, kontrol_ok = 0, len(MUTASYONLAR), 0
    for ad, beklenen, uygula in MUTASYONLAR:
        h = havuz()
        try:
            uygula(h)
            rc = koş(h)
        finally:
            shutil.rmtree(h, ignore_errors=True)
        ok = rc == beklenen
        kirmizi_ok += ok
        print(f"{'✅' if ok else '❌'} {ad}: çıkış {rc} (beklenen {beklenen})")
    for ad, uygula in KONTROLLER:
        h = havuz()
        try:
            uygula(h)
            rc = koş(h)
        finally:
            shutil.rmtree(h, ignore_errors=True)
        ok = rc == 0
        kontrol_ok += ok
        print(f"{'✅' if ok else '❌'} {ad}: çıkış {rc} (beklenen 0)")
    print(f"\nMUTASYON {kirmizi_ok}/{toplam} yakalandı · KONTROL {kontrol_ok}/{len(KONTROLLER)} yeşil")
    return 0 if (kirmizi_ok == toplam and kontrol_ok == len(KONTROLLER)) else 1


if __name__ == "__main__":
    raise SystemExit(main())
