#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 · Y1: grafik yalnız SON seçimin yanıtını uygular (TF 2017 son doğrulama, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/04b-tumu-kenar` · `04b2-tumu-kenar-2sn`): Pro'da 1GÜN'den ≈ 1 sn içinde
Tümü'ye geçince çip «Tümü», grafik ≥ 3,5 sn 1 günlük veride kaldı. Sunucu günlüğü (`application-2026-11-16.log`
00:44:19): `interval=ALL 200 - 1ms` (önbellek) ve aynı saniyede `interval=1D 200 - 267ms` — 1D yanıtı ALL'dan SONRA
geldi. Kök: `MarketViewModel.start` isteği iptal etmiyor, kimlik taşımıyordu; eski koruma yalnız SEMBOLE bakıyordu
(`self.symbol == cleanSymbol`), aralık değişimini görmüyordu → geç gelen 1D yanıtı Tümü'nün mumlarını eziyordu.
Aynı VM Piyasa (`MarketChartSection`) grafiğini de besler: onarım iki ekranı birden kapsar.

  S  SÖZLEŞME — `private var grafikIstekNo = 0`; `start` sayacı artırır ve `let istekNo = grafikIstekNo`yi `getChart`
     ÖNCESİNDE yakalar; bitiş kapanışı `guard let self, self.grafikIstekNo == istekNo` ile başlar (eski isteğin bitişi
     `isLoading` / `lastError` yazmaz); değer kapanışı mumları (`self.candles = response.data`) yazmadan ÖNCE
     `guard self.grafikIstekNo == istekNo` der. `start` içinde tek `getChart`.
  O  ÖNKOŞUL — çip değişimi isteği yeniden başlatır: Pro `.onChange(of: selectedInterval)` → `marketVM.start(`;
     Piyasa `MarketChartSection` `.task(id: "\\(selectedSymbol)|\\(selectedTime)")`. Sembol koruması da durur.
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x321_grafik_istek_guard.py · Mutasyon: `x321_grafik_istek_mutasyon.py` (SK_X321G_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X321G_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
VM = APP / "ViewModel" / "MarketViewModel.swift"
PRO = APP / "View" / "Main" / "Terminal" / "CryptoView.swift"
BOLUM = APP / "Components" / "Market" / "MarketChartSection.swift"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def kod(metin: str) -> str:
    return "\n".join(l for l in metin.splitlines() if not l.strip().startswith("//"))


def main() -> int:
    yasa: dict[str, list[str]] = {"S": [], "O": [], "V1": []}
    v = kod(oku(VM, yasa))
    c = kod(oku(PRO, yasa))
    b = kod(oku(BOLUM, yasa))
    if v:
        if "    private var grafikIstekNo = 0\n" not in v:
            yasa["S"].append("istek sayacı (`grafikIstekNo`) yok")
        i = v.find("    func start(")
        j = v.find("    func stop(sahip: String? = nil)", i)   # X354: kesme artık sahipli ve aynı turda
        st = v[i:j] if i >= 0 and j > i else ""
        if not st:
            yasa["V1"].append("`start(` gövdesi bulunamadı")
        else:
            a, k, g = st.find("grafikIstekNo += 1"), st.find("let istekNo = grafikIstekNo"), st.find("getChart(")
            if a < 0 or k < 0 or g < 0 or not (a < k < g):
                yasa["S"].append("`start` sayacı artırıp `istekNo`yu istekten ÖNCE yakalamıyor")
            if st.count("getChart(") != 1:
                yasa["S"].append(f"`start` içinde {st.count('getChart(')} `getChart` (tek istek bekleniyor)")
            m = re.search(r"\.sink \{ \[weak self\] completion in\n\s*guard let self, self\.grafikIstekNo == istekNo else \{ return \}\n"
                          r"\s*self\.isLoading = false", st)
            if not m:
                yasa["S"].append("bitiş kapanışı eski isteğin `isLoading`/`lastError` yazımını kesmiyor")
            r = st.find("receiveValue:")
            gk = st.find("guard self.grafikIstekNo == istekNo else { return }", r)
            cd = st.find("self.candles = response.data", r)
            if r < 0 or gk < 0 or cd < 0 or gk > cd:
                yasa["S"].append("değer kapanışı mumları istek kimliğine bakmadan yazıyor (geç gelen eski yanıt ezer)")
            if "guard self.symbol == cleanSymbol else { return }" not in st:
                yasa["O"].append("sembol koruması kalktı")
    if c and not re.search(r"\.onChange\(of: selectedInterval\) \{ _, _ in\n\s*marketVM\.start\(", c):
        yasa["O"].append("Pro aralık çipi `marketVM.start(` ile isteği yeniden başlatmıyor")
    if b and '.task(id: "\\(selectedSymbol)|\\(selectedTime)")' not in b:
        yasa["O"].append("Piyasa grafiği aralık değişiminde yeniden çekmiyor (`.task(id:)`)")
    kirmizi = {k: x for k, x in yasa.items() if x}
    if kirmizi:
        print("🔴 x321_grafik_istek:")
        for k, x in kirmizi.items():
            for s in x:
                print(f"   {k}  {s}")
        return 1
    okunan = sum(1 for x in (v, c, b) if x)
    kimlik = v.count("grafikIstekNo == istekNo")
    print(f"✅ x321_grafik_istek: S istek kimliği (sayaç → istekten önce yakalanır → {kimlik} kimlik kapısı: bitiş + mum "
          f"yazımı, tek istek) · O Pro çipi + Piyasa `.task(id:)` yeniden çeker, sembol koruması durur · {okunan} dosya okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
