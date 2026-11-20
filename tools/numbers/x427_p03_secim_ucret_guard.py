#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #427 · P03 çağrı kartı seçimden SONRA ücret satırını pilotun dört hâliyle gösterir (eksiltme yok).

Pilot `icerik/pilotlar/P03-T014-kirilim.html:684-690`. Sözler Server'da doğdu (#427, uç 98151a57, TR okur 4/4 ONAY).
Önceden ürün yalnız dolum varken giriş ücretini «FEE» etiketiyle basıyordu; dolum yokken satır hiç yoktu.

  K1 BAYT — `Localizable.strings` EN + TR: `sk.train.etiket.ucretDogrulanirsa|ucretDolumYok|ucretCikisBekliyor|
     ucretGercek` Server baytıyla aynı (8 satır).
  K2 BAĞ — `secimSatirlari` ücret satırını `Self.secimUcreti(…)` ile kurar; oran / boyut / çıkış mumu sunucunun ders
     sabitlerinden (`FEE` · `SIZE` · `M`); etiket `SKUcretSatiri.etiket(oran:)`.
  K3 DÖRT HÂL — `secimUcreti`: dolum yok + BEKLE + şart belli değil → `ucretDogrulanirsa` (−SIZE×FEE) · dolum yok
     (öteki) → `ucretDolumYok` eksisiz 0 · tek dolum → `ucretCikisBekliyor` (giriş ücreti, M) · iki dolum →
     `ucretGercek` (giriş, çıkış). Sayı literali yok (0 dışında); gereken sabit yoksa `nil`.
  K4 EKSİLTME YOK — seçim bloğu ENTRY ve SIZE satırlarını taşır; aralık satırları çağrılır.
  K5 #438 SEÇİMSİZ KAPALI KART — `cagriSatirlari` `kararAniSatirlari`na tek kapının `pencereKapali`sini verir;
     `kararAniSatirlari` kapalıyken ücret satırını `secimUcreti(secim: Self.yok, …, dolumUcretleri: [] …)` ile kurar
     («dolum yok · $0,00»), karar anı tahmini (`ucretTahmini`) yalnız `else` dalında; `secimUcreti` 0 dolum dalı
     «doğrulanırsa»ya yalnız BEKLE ile girer (YOK → `ucretDolumYok`).
  V  VAKUM — okunamayan dosya = 🔴.

Koşum: python3 tools/numbers/x427_p03_secim_ucret_guard.py · Mutasyon: `x427_p03_secim_ucret_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X427_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
EN = U / "Localization/en.lproj/Localizable.strings"
TR = U / "Localization/tr.lproj/Localizable.strings"
KART = U / "SK/Train/Kalip/SKKalipCagri.swift"

BAYT = {
    "sk.train.etiket.ucretDogrulanirsa": ("%@ in if confirmed", "%@ giriş, doğrulanırsa"),
    "sk.train.etiket.ucretDolumYok": ("no fill · %@", "dolum yok · %@"),
    "sk.train.etiket.ucretCikisBekliyor": ("%1$@ in, out at candle %2$@", "%1$@ giriş, çıkış %2$@. mumda"),
    "sk.train.etiket.ucretGercek": ("%1$@ in, %2$@ out", "%1$@ giriş, %2$@ çıkış"),
}


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M))


def govde(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def main() -> int:
    hata: list[str] = []
    try:
        en, tr, k = strings(EN), strings(TR), KART.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1
    if len(en) < 1000 or len(tr) < 1000:
        hata.append(f"V strings az okundu (EN {len(en)} · TR {len(tr)})")
    for a, (e, t) in BAYT.items():
        if en.get(a) != e:
            hata.append(f"K1 EN `{a}` = «{en.get(a)}» — Server baytı «{e}»")
        if tr.get(a) != t:
            hata.append(f"K1 TR `{a}` = «{tr.get(a)}» — Server baytı «{t}»")

    secim = govde(k, "private func secimSatirlari(")
    if "Self.secimUcreti(" not in secim:
        hata.append("K2 `secimSatirlari` ücret satırını `secimUcreti` ile kurmuyor")
    for sabit in ('sabitler["FEE"]', 'sabitler["SIZE"]', 'sabitler["M"]'):
        if sabit not in secim:
            hata.append(f"K2 `secimSatirlari` {sabit} okumuyor")
    if "SKUcretSatiri.etiket(oran:" not in secim:
        hata.append("K2 ücret etiketi oranı göstermiyor (`SKUcretSatiri.etiket(oran:)`)")
    if "SKUcretSatiri.deger(d.ucretP1x)" in secim:
        hata.append("K2 eski tek hâlli ücret satırı geri döndü")
    for a in ('"sk.m3.piyasa.grafik.giris"', '"sk.terminal.k.size"', "aralikSatirlari(t, dil)"):
        if a not in secim:
            hata.append(f"K4 eksiltme: seçim bloğu `{a}` taşımıyor")

    f = govde(k, "static func secimUcreti(")
    if not f:
        hata.append("K3 `secimUcreti` yok")
    else:
        sira = [f.find(x) for x in ("case 0:", "case 1:", "default:")]
        if -1 in sira or sira != sorted(sira):
            hata.append(f"K3 dolum sayısı dalları (0 · 1 · çok) yok ya da sırası bozuk {sira}")
        c0 = f[sira[0]:sira[1]] if -1 not in sira else ""
        c1 = f[sira[1]:sira[2]] if -1 not in sira else ""
        cn = f[sira[2]:] if -1 not in sira else ""
        if "secim == Self.bekle && dogrulandi == nil" not in c0 or '"sk.train.etiket.ucretDogrulanirsa"' not in c0:
            hata.append("K3 dolum yok + BEKLE + şart belli değil → «doğrulanırsa» dalı yok")
        if "SKIkiPlanKarneSunum.eksi(boyut * oran, dil)" not in c0:
            hata.append("K3 «doğrulanırsa» tutarı −(SIZE × FEE) değil")
        if '"sk.train.etiket.ucretDolumYok", SKIkiPlanKarneSunum.eksi(0, dil)' not in c0:
            hata.append("K3 «dolum yok» eksisiz 0 tutarla basılmıyor")
        if '"sk.train.etiket.ucretCikisBekliyor"' not in c1 or "dolumUcretleri[0]" not in c1 or "cikisMumu" not in c1:
            hata.append("K3 tek dolum → «çıkış M. mumda» dalı (giriş ücreti + M) yok")
        if '"sk.train.etiket.ucretGercek"' not in cn or "dolumUcretleri[0]" not in cn or "dolumUcretleri[1]" not in cn:
            hata.append("K3 iki dolum → gerçek giriş + çıkış ücreti dalı yok")
        govdesi = f.split("{", 1)[1].replace("> 0", "").replace("[0]", "").replace("[1]", "").replace("case 0", "") \
                   .replace("case 1", "").replace("eksi(0,", "").replace("hane: 0", "")
        if re.search(r"(?<![\w.])\d+(\.\d+)?(?![\w])", govdesi):
            hata.append("K3 `secimUcreti` içinde sayı literali var — oran / boyut / M sabit yazılmaz")

    # K5 #438: seçimsiz kapalı kart «dolum yok» hâlinde.
    cagri = govde(k, "private func cagriSatirlari(")
    if "kararAniSatirlari(t, dil, pencereKapali: pencereKapali)" not in cagri:
        hata.append("K5 `cagriSatirlari` `kararAniSatirlari`na tek kapının `pencereKapali`sini vermiyor")
    elif "let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id" not in cagri \
            or "Self.pencereKapandi(bitis: bitis" not in cagri:
        hata.append("K5 `cagriSatirlari` `pencereKapali` ortak kapıdan (409 ∨ sayaç ∨ `pencereKapandi`) kurulmuyor")
    karar = govde(k, "private func kararAniSatirlari(")
    ik, ie, it = karar.find("if pencereKapali {"), karar.find("} else if let u = Self.ucretTahmini("), \
        karar.find("Self.ucretTahmini(")
    kapali = karar[ik:ie] if -1 < ik < ie else ""
    if not kapali:
        hata.append("K5 `kararAniSatirlari`: kapalı pencere dalı yok ya da tahmin `else` dalında değil (seçimsiz kapalı "
                    "kart karar anı tahminini gösterir)")
    elif it != ie + len("} else if let u = "):
        hata.append("K5 `ucretTahmini` kapalı dalda da çağrılıyor")
    else:
        if "Self.secimUcreti(secim: Self.yok, dogrulandi: nil, dolumUcretleri: []" not in kapali:
            hata.append("K5 kapalı + seçimsiz kart ücret satırını `secimUcreti(secim: Self.yok, dogrulandi: nil, "
                        "dolumUcretleri: [] …)` ile kurmuyor («dolum yok» değil)")
        if "SKKotasyonSatiri(" not in kapali or "deger: u.metin" not in kapali:
            hata.append("K5 kapalı dal ücret satırını çizmiyor (eksiltme)")
    if f and "case 0:" in f:
        c0 = f[f.find("case 0:"):f.find("case 1:")]
        # Seçim YOK, dolumsuz, şart belli değil → doğrulanırsa dalına girmemeli (BEKLE değil) → dolum yok.
        if "secim == Self.bekle" not in c0:
            hata.append("K5 `secimUcreti` 0 dolum dalı seçimden bağımsız (YOK da «doğrulanırsa» olur)")

    if hata:
        print("🔴 x427_p03_secim_ucret_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x427_p03_secim_ucret_guard — K1 {len(BAYT) * 2} bayt Server'la aynı · K2 ücret satırı sabitlerden (3) · "
          f"K3 4 hâl (doğrulanırsa · dolum yok · çıkış M. mumda · gerçek) · K4 ENTRY + SIZE + aralık yerinde · "
          f"K5 seçimsiz kapalı kart «dolum yok» (#438)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
