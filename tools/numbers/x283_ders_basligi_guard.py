#!/usr/bin/env python3
"""x283_ders_basligi_guard — ders başlığı tür rozetiyle aynı satırda küçülmez (X283, Onay 285 NOT-7, TF 2017 öncesi).

Ölçülen (`SKDersKartiOlcumu`, gerçek kartlar, EN): başlık + ⓘ + tür rozeti tek satırdayken başlık mini 375 pt'de %79–98,
402 pt'de %85–100 ölçeğe iniyordu (P08 «Read your liquidation line in time · KNOWLEDGE» en kötü) — aynı roldeki başlıklar
farklı boyda. M0 `train-lessons` kartında başlık satırı yalnız başlık + ⓘ; Train kökü «Bugünün dersi» kartı tür rozetini
vaatin altında kendi satırında çizer. Ders kartı ve oynatıcı başlık kartı aynı role geçti; bu nöbet onu mühürler.

═══ DENETİMLER ═══
  B1 KART — `SKDersKarti` başlığı `SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi)` (rozet argümanı yok) ve
     vaatten hemen sonra `HStack { turRozeti; Spacer }` satırı.
  B2 OYNATICI — `SKDersOynatici.dersKarti` başlığı `SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: …)` rozetsiz; tür rozeti
     vaatten sonra kendi satırında (`SKRozet(metin: ders.kart.tur.metin, renk: .rdlAmber, bicim: .cerceve)`).
  B3 KÖK — `SKTrainKoku.dersKarti` başlığı tek başına (`Text(verbatim: d.baslik)`), tür rozeti alt satırda (emsal korunur).
  B4 ÖLÇER — `SKDersKartiOlcumu` başlığı kartın kurucusuyla rozetsiz ölçer (kart değişince ölçer de değişir); yalnız DEBUG.
  V  VAKUM — üç dosya ve gövdeler bulunur.
"""
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
T = os.path.join(KOK, "CryptoHighway/SK/Train")
DOSYA = {"kart": "SKDersKarti.swift", "oyn": "SKDersOynatici.swift", "kok": "SKTrainKoku.swift", "olc": "SKDersKartiOlcumu.swift"}


def oku(ad):
    with open(os.path.join(T, DOSYA[ad]), encoding="utf-8") as f:
        return f.read()


def yorumsuz(t):
    return re.sub(r"//[^\n]*", "", t)


def denetle(k):
    h = []
    kart, oyn, kok, olc = (yorumsuz(k[a]) for a in ("kart", "oyn", "kok", "olc"))
    if not re.search(r"SKYuzeyKarti\(baslik: kart\.baslik, bilgi: bilgiKimligi, baslikSarar: true\) \{\s*VStack\(alignment: \.leading, spacing: normalizeHeight\(6\)\) \{\s*"
                     r"Text\(verbatim: kart\.vaat\)[^\n]*\n[^\n]*\n[^\n]*\n\s*\.skSatirSarar\(\)\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*turRozeti\s*Spacer\(minLength: 0\)\s*\}", kart):
        h.append("B1 · ders kartı: başlık satırı rozetli ya da tür rozeti vaatin altında kendi satırında değil")
    if "rozet: turRozeti" in kart:
        h.append("B1 · ders kartı başlığına tür rozeti geri girdi")
    i = oyn.find("private func dersKarti(")
    g = oyn[i:i + 2400] if i >= 0 else ""
    if not g:
        h.append("V · SKDersOynatici.dersKarti bulunamadı")
    if not re.search(r"SKYuzeyKarti\(baslik: ders\.kart\.baslik, bilgi: Self\.bilgiKimligi\(ders\.id\), baslikSarar: true\) \{", g) \
            or not re.search(r"\.skSatirSarar\(\)\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*SKRozet\(metin: ders\.kart\.tur\.metin, renk: \.rdlAmber, bicim: \.cerceve\)\s*Spacer", g):
        h.append("B2 · oynatıcı başlık kartı: başlık satırı rozetli ya da tür rozeti kendi satırında değil")
    i = kok.find("private func dersKarti(")
    g = kok[i:i + 1400] if i >= 0 else ""
    if "Text(verbatim: d.baslik)" not in g or "SKRozet(metin: Self.turAdi(d.tur), renk: .rdlAmber)" not in g:
        h.append("B3 · Train kökü emsali değişti (başlık tek başına + alt satırda tür rozeti)")
    if "SKYuzeyKarti(baslik: d.baslik, bilgi: SKDersOynatici.bilgiKimligi(d.id)) { EmptyView() }" not in olc or "#if DEBUG" not in k["olc"]:
        h.append("B4 · ölçer başlığı kartın kurucusuyla (rozetsiz) ölçmüyor ya da DEBUG dışında")
    return h


def main():
    try:
        k = {a: oku(a) for a in DOSYA}
    except OSError as e:
        print(f"🔴 X283 DERS BAŞLIĞI — dosya okunamadı: {e}")
        return 1
    h = denetle(k)
    if h:
        for x in h:
            print("  · " + x)
        print(f"🔴 X283 DERS BAŞLIĞI — {len(h)} bulgu")
        return 1
    rozetsiz = sum(yorumsuz(k[a]).count(c) for a, c in (("kart", "SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true) {"),
                                                        ("oyn", "SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true) {")))
    print(f"✅ X283 DERS BAŞLIĞI — {rozetsiz} başlık kartı (ders kartı + oynatıcı) rozetsiz, tür rozeti vaatin altında · "
          f"{len(k)} dosya (kök emsali + ölçer kartla aynı kurucu)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
