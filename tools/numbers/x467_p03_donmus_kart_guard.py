#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #467 · P03 çağrı kartı: süren çağrı yokken son gerçek kırılımın kartı DONMUŞ kalır (pilot kare 3).

Pilot `icerik/pilotlar/P03-T014-kirilim.html` `renderK3` (:744-748): `S.call` yoksa `valid()`in sonu (VOID olmayan son
kırılım) `fillCall(…, {live:false})` ile donmuş çizilir; `fillCall` (:674-694) ücret satırını gerçek dolumlarla yazar
(«−$X giriş, −$Y çıkış»), geri sayım «—», alt satır `hhmm · seçim · TUTTU/GERİ DÖNDÜ`. Ürün eskiden KAPANDI turu karttan
düşürüyordu → #427'nin dördüncü hâli canlı yolda hiç görünmüyordu (#462 vitrini buldu).

  K1 YER — `SKKalipCagri` karar beklemeyen dalda kart `if let t = puanlanan ?? donmus {` → `secimSatirlari(t)`; süren
     çağrı önce gelir, karar bekleyen çağrı bu dalı hiç açmaz (yeni çağrı donmuş kartın yerini alır).
  K2 HANGİ TUR — `donmus` = `bitenler.first`; `bitenler` yalnız `sonuc.tuttu`su yazılmış (VOID hariç) çağrılar, sıra
     büyükten küçüğe (en yeni).
  K3 ROZET — `rozet(_:)` sonuçlanan turda `guard t.durum == .bekliyor`dan ÖNCE TUTTU / GERİ DÖNDÜ (`sk.train.p03.tuttu`
     · `geriDondu`, `bolgeSonucRengi`) döner (donmuş kart «AÇIK» demez).
  K4 PUAN — «PUANLANIYOR n/5» satırı yalnız `!sonuclandi` iken.
  K5 ÜCRET — ücret satırı sunucunun dolum ücretleriyle (`t.dolumlar.map(\\.ucretP1x)`); iki dolum dalı `ucretGercek`.
  K6 AN — donmuş kartta kırılım anı yalnız sunucunun `sonuc.acildiMs`inden (`SKP10KarneSunum.saatMetni`), yalnız
     sonuçlanan turda.
  K7 TEK KAPI — `sonuclandi` = `durum.bittiMi` ∧ `sonuc.tuttu` (bool).
  K8 SÖZ — yeni anahtar yok: kullanılan dört anahtar EN + TR katalogda.
  F  VİTRİN — `sk_p03_vitrin_fikstur.json` › `cikti`: sefer ACIK, süren çağrı yok, son tur KAPANDI + iki dolum (donmuş kart
     vitrinde kurulur).
  V  VAKUM — okunamayan dosya = 🔴.

Koşum: python3 tools/numbers/x467_p03_donmus_kart_guard.py · Mutasyon: `x467_p03_donmus_kart_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X467_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
KART = U / "SK/Train/Kalip/SKKalipCagri.swift"
EN = U / "Localization/en.lproj/Localizable.strings"
TR = U / "Localization/tr.lproj/Localizable.strings"
FIKSTUR = KOK / "tools/numbers/sk_p03_vitrin_fikstur.json"
ANAHTARLAR = ("sk.train.p03.tuttu", "sk.train.p03.geriDondu", "sk.train.etiket.ucretGercek", "sk.train.etiket.ucretDolumYok")


def oku(p: Path, hata: list[str]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        hata.append(f"V okunamadı: {p.relative_to(KOK)}")
        return ""


def govde(metin: str, bas: str) -> str:
    """`bas` ile başlayan bildirimin süslü parantez gövdesi (dize içi süslüler sayılmaz — bu dosyada yok)."""
    i = metin.find(bas)
    if i < 0:
        return ""
    j = metin.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[i:k + 1]
    return ""


def main() -> int:
    hata: list[str] = []
    k, en, tr, fj = oku(KART, hata), oku(EN, hata), oku(TR, hata), oku(FIKSTUR, hata)
    kod = "\n".join(l.split("//")[0] if not l.strip().startswith("///") else "" for l in k.splitlines())

    # K1
    p03 = govde(kod, "private var p03Govdesi")
    kb, el = p03.find("if let t = kararBekleyen {"), p03.find("} else {", p03.find("if let t = kararBekleyen {"))
    dal = p03[el:] if -1 < kb < el else ""
    if "if let t = puanlanan ?? donmus {" not in dal:
        hata.append("K1 karar beklemeyen dalda kart `puanlanan ?? donmus` değil (biten çağrının kartı düşer)")
    elif "secimSatirlari(t)" not in dal[dal.find("if let t = puanlanan ?? donmus {"):]:
        hata.append("K1 donmuş kart `secimSatirlari(t)` ile çizilmiyor")
    if "donmus" in p03[:el if el > 0 else 0]:
        hata.append("K1 donmuş kart karar bekleyen çağrının dalında da çiziliyor")

    # K2
    if not re.search(r"private var donmus: SKTrainTurDTO\? \{ bitenler\.first \}", kod):
        hata.append("K2 `donmus` = `bitenler.first` değil")
    b = govde(kod, "private var bitenler")
    if '$0.sonuc?["tuttu"].flatMap(Self.mantik) != nil' not in b or ".sorted { $0.sira > $1.sira }" not in b:
        hata.append("K2 `bitenler` sonucu yazılmış (VOID hariç) en yeni önce değil")

    # K3
    r = govde(kod, "private func rozet(")
    i3, g3 = r.find("if Self.sonuclandi(t)"), r.find("guard t.durum == .bekliyor else")
    if not (-1 < i3 < g3):
        hata.append("K3 rozet sonuçlanan turu `guard t.durum == .bekliyor`dan önce ayırmıyor (donmuş kart «AÇIK» der)")
    else:
        blok = r[i3:g3]
        for igne in ('"sk.train.p03.tuttu"', '"sk.train.p03.geriDondu"', "SKTrainRolSunum.bolgeSonucRengi(tuttu: tuttu)",
                     't.sonuc?["tuttu"]'):
            if igne not in blok:
                hata.append(f"K3 donmuş rozet `{igne}` taşımıyor")

    # K4 · K5 · K6
    s = govde(kod, "private func secimSatirlari(")
    if "let sonuclandi = Self.sonuclandi(t)" not in s:
        hata.append("K4 `secimSatirlari` tek kapıyı (`Self.sonuclandi`) okumuyor")
    if "if !sonuclandi, let n = g.puanlanan, let m = g.puanMumu {" not in s:
        hata.append("K4 «PUANLANIYOR n/5» satırı donmuş kartta da çiziliyor")
    if "dolumUcretleri: t.dolumlar.map(\\.ucretP1x)" not in s:
        hata.append("K5 ücret satırı sunucunun dolum ücretlerinden değil")
    ss = govde(kod, "static func secimUcreti(")
    if '"sk.train.etiket.ucretGercek", SKUcretSatiri.deger(dolumUcretleri[0])' not in ss \
            or "SKUcretSatiri.deger(dolumUcretleri[1])" not in ss:
        hata.append("K5 iki dolum dalı gerçek giriş + çıkış ücreti değil")
    if 'if sonuclandi, let ms = t.sonuc?["acildiMs"]?.sayi {' not in s or "SKP10KarneSunum.saatMetni(ms" not in s:
        hata.append("K6 donmuş kartın anı sunucunun `sonuc.acildiMs`inden ve yalnız sonuçlanan turda değil")

    # K7
    t7 = govde(kod, "static func sonuclandi(")
    if 't.durum.bittiMi && t.sonuc?["tuttu"].flatMap(mantik) != nil' not in t7:
        hata.append("K7 `sonuclandi` = bittiMi ∧ sonuc.tuttu değil")

    # K8
    for a in ANAHTARLAR:
        for ad, m in (("EN", en), ("TR", tr)):
            if m and f'"{a}" =' not in m:
                hata.append(f"K8 `{a}` {ad} katalogda yok")

    # F
    cikti_tur = 0
    try:
        f = json.loads(fj) if fj else {}
        c = f["seferler"]["cikti"]
        turlar = c["turlar"]
        son = turlar[-1]
        cikti_tur = len(turlar)
        if not (c["durum"] == "ACIK" and all(t["durum"] not in ("BEKLIYOR", "ACIK") for t in turlar)
                and son["durum"] == "KAPANDI" and len(son["dolumlar"]) == 2 and isinstance(son["sonuc"].get("tuttu"), bool)
                and isinstance(son["sonuc"].get("acildiMs"), (int, float))):
            hata.append("F vitrin `cikti` hâli donmuş kartı kurmuyor (süren çağrı var ya da son tur iki dolumlu KAPANDI değil)")
    except (ValueError, KeyError, IndexError, TypeError):
        hata.append("F vitrin fikstürü `cikti` okunamadı")

    if hata:
        print("🔴 x467_p03_donmus_kart_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x467_p03_donmus_kart_guard — K1 karar beklemeyen dalda `puanlanan ?? donmus` · K2 son sonuçlanan (VOID hariç) · "
          f"K3 rozet TUTTU/GERİ DÖNDÜ · K4 puan satırı yalnız süren · K5 ücret sunucu dolumlarından, iki dolum gerçek · "
          f"K6 an `sonuc.acildiMs` · K7 tek kapı · K8 {len(ANAHTARLAR)} anahtar × 2 dil · F vitrin `cikti` {cikti_tur} tur, donmuş kart")
    return 0


if __name__ == "__main__":
    sys.exit(main())
