#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X320: dünya İÇİNDE çip değişince üst çubuk + ray tepeden gelir (TF 2017 son doğrulama Y3, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/17a…`, `tr/17b…`, `ab/y3-eski-etkinlikler.png`): Fun aşağı kaydırılır →
Train → çekmece › EVENTS (ya da USTALIK DERSİ): üst çubuk + ray + şerit hiç gelmiyor, menü / zil / şerit erişilemez.
Kök: üst çubuğun kayması DÜNYA BAŞINA (`SKUstKayma.icin(dunya)`) ve yalnız DİKEY kaydırma yazar (`SKKaydirmaOkuyucu`,
içerik kaptan kısa = yatay sayılır, yutulur). Çip kökte yeni sayfa açar ama kayma eski sayfanın ofsetinde kalıyordu;
kaymayan sayfa onu hiç düzeltmez → `SKUstKaymaEfekti` çubuğu ekran dışında tutar ve dokunuşu kapatır.
Kural (plan §0.3 Chrome): çubuk + ray içeriğin başıdır, yeni açılan sayfa tepeden başlar.

  S  SÖZLEŞME — `SKDunyaSekmesi` gövdesi `.onChange(of: durum.rayCipi[dunya])` taşır; kapanış o dünyanın kaymasını
     `SKUstKayma.icin(dunya).yaz(0)` ile sıfırlar ve kapsülü `NavigatorKuculmesi.skKabuk.sifirla()` ile tam boya döndürür.
  O  ÖNKOŞUL — kök `etkinCip`i aynı `durum.rayCipi[dunya]`dan okur (sıfırlanan çip = görünen çip) · efekt dokunuşu
     `kayma.ofset <= 0.5` iken açar · `yaz` alt sınırı 0 (`max(0, ham)`).
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x320_cip_kayma_guard.py · Mutasyon: `x320_cip_kayma_mutasyon.py` (SK_X320_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X320_KOK") or Path(__file__).resolve().parents[2])
KOKKABUK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKokKabuk.swift"
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKabuk.swift"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def govde(metin: str, imza: str, son: str) -> str:
    i = metin.find(imza)
    if i < 0:
        return ""
    j = metin.find(son, i)
    return metin[i:j if j > 0 else len(metin)]


def main() -> int:
    yasa: dict[str, list[str]] = {"S": [], "O": [], "V1": []}
    kk = oku(KOKKABUK, yasa)
    kb = oku(KABUK, yasa)
    if kk:
        sekme = govde(kk, "private struct SKDunyaSekmesi: View {", "    private var yol: Binding")
        if not sekme:
            yasa["S"].append("`SKDunyaSekmesi` gövdesi bulunamadı")
        else:
            m = re.search(r"\.onChange\(of: durum\.rayCipi\[dunya\]\) \{ _, _ in\n(.*?)\n        \}", sekme, flags=re.S)
            if not m:
                yasa["S"].append("`.onChange(of: durum.rayCipi[dunya])` yok (çip değişince kayma eski sayfada kalır)")
            else:
                ic = [l.strip() for l in m.group(1).splitlines() if l.strip() and not l.strip().startswith("//")]
                if "SKUstKayma.icin(dunya).yaz(0)" not in ic:
                    yasa["S"].append(f"çip değişimi o dünyanın kaymasını sıfırlamıyor: {ic}")
                if "NavigatorKuculmesi.skKabuk.sifirla()" not in ic:
                    yasa["S"].append(f"çip değişimi kapsülü tam boya döndürmüyor: {ic}")
            if not re.search(r"\.skKabugu\(dunya, etkinCip: durum\.rayCipi\[dunya\] \?\?", sekme):
                yasa["O"].append("kökün `etkinCip`i `durum.rayCipi[dunya]`dan okunmuyor (sıfırlanan çip görünen çip değil)")
    if kb:
        ef = govde(kb, "private struct SKUstKaymaEfekti: ViewModifier {", "\n}\n")
        if ".allowsHitTesting(o <= 0.5)" not in ef or "let o = kayma.ofset" not in ef:
            yasa["O"].append("`SKUstKaymaEfekti` dokunuşu `kayma.ofset <= 0.5` iken açmıyor")
        if "let yeni = min(max(0, ham), Self.tavan)" not in kb:
            yasa["O"].append("`SKUstKayma.yaz` alt sınırı 0 değil (`yaz(0)` tepe demek olmaz)")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x320_cip_kayma:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    okunan = sum(1 for t in (kk, kb) if t)
    print(f"✅ x320_cip_kayma: S 1 çip dinleyicisi · 2 sıfırlama (o dünyanın üst çubuk kayması 0, kapsül tam boy) · "
          f"O 3 önkoşul (görünen çip aynı kaynaktan, efekt ofset 0'da dokunuşu açar, yaz alt sınırı 0) · {okunan} dosya okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
