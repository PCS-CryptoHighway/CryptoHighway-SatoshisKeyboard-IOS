#!/usr/bin/env python3
"""X540 P04 TOST + DEĞEN SATIR AYNI ANDA GÖRÜNSÜN (sk-orkestra #540, #365 elle sürüş p04-en-olay1-00)

Kök: P04'te tost grafiğin üstünde, değen bölgenin satırı (vuruş) bölge kartında 400+ pt aşağıda; 3 bölgede satır alt çubuğun
arkasında kalıyordu → oyuncu ya tostu ya vuruşu görüyordu. Onarım: tost bölgenin satırına yerleşir (satırı olmayan bölgenin
tostu grafikte kalır) ve olay anında satır görünür kaydırılır (oynatıcı köprüsü).
  D  DAVRANIŞ — `x540_toast_probe.swift` (545 probe kesimiyle swiftc): `SKBolgeSunum.toastSatiri` eşlemesi.
  C  ÇAĞIRAN — `SKKalipBolge`: satır tostu `SKTrainToast(icerik: $toast)` satır döngüsünde; grafik tostu yalnız satırsızken;
     olay anında köprü (`skKaydir`) çağrılır; `SKDersOynatici` köprüyü `ScrollViewReader` ile kurar.
  V1 VAKUM — kaynaklar yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/x540_toast_satir_guard.py
"""
from __future__ import annotations
import importlib.util
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
_s = importlib.util.spec_from_file_location("sk_train_p04_545_guard", BURASI / "sk_train_p04_545_guard.py")
G = importlib.util.module_from_spec(_s)
_s.loader.exec_module(G)  # type: ignore[union-attr]
G.PROBE = BURASI / "x540_toast_probe.swift"


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in G.YASALAR}
    hukum = G.probe(yasa)
    kal = G.oku(G.KALIP, yasa)
    oyn = G.oku(G.TRAIN / "SKDersOynatici.swift", yasa)
    if not yasa["V1"]:
        k = " ".join(G.D534.yorumsuz(kal).split())
        o = " ".join(G.D534.yorumsuz(oyn).split())
        import re
        if not re.search(r"ForEach\(acikBolgeler\) \{ z in .*?SKTrainToast\(icerik: \$toast\)", k):
            yasa["C"].append("tost değen bölgenin satırında değil (`ForEach(acikBolgeler)` içinde `SKTrainToast`)")
        if "SKBolgeSunum.toastSatiri(" not in k:
            yasa["C"].append("tost-satır eşlemesi saf katmandan (`SKBolgeSunum.toastSatiri`) değil")
        if not re.search(r"\.overlay\(alignment: \.top\) \{ if toastSatiriYok \{ SKTrainToast\(icerik: \$toast\)", k):
            yasa["C"].append("satırı olmayan bölgenin tostu grafikte kalmıyor (sessiz yutma)")
        if "kaydirIstegi = son.bolgeId" not in G.D534.blok(G.D534.yorumsuz(kal), "    private func olaylariSoyle(") or "skKaydirKopru?.kaydir(" not in k:
            yasa["C"].append("olay anında değen satır görünür kaydırılmıyor (`skKaydir`)")
        if "SKBolgeSunum.kaydirilsin(" not in k or not all(x in k for x in ("taslak", "gonderilen", "mesgul", "elleKaydiriyor", "satirGorunur")):
            yasa["C"].append("kaydırma kapısı yok: çizim (`taslak`/`gonderilen`/`mesgul`) + elle kaydırma + satır görünürlüğü `SKBolgeSunum.kaydirilsin` ile denetlenmiyor")
        if "DragGesture" not in o or "elleSon" not in o:
            yasa["C"].append("oynatıcı elle kaydırmayı (`DragGesture` → `elleSon`) izlemiyor")
        if "ScrollViewReader" not in o or "scrollTo(" not in o or ".skKaydir" not in o:
            yasa["C"].append("oynatıcı satır kaydırma köprüsünü (`ScrollViewReader` → `skKaydir`) kurmuyor")
    if yasa["V1"]:
        print("🔴 ÖLÇÜLEMEDİ: x540")
        for b in yasa["V1"]:
            print(f"  V1 {b}")
        return 2
    if yasa["D"] or yasa["C"]:
        print(f"🔴 x540: {len(yasa['D']) + len(yasa['C'])} bulgu")
        for y in ("D", "C"):
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    print(f"✅ x540 tost-satır nöbeti: {hukum} · çağıran 7 çıpa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
