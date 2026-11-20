#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #443: TF 2017 son tarama 7 (aday 409c11ef5) AX1 Train metinleri «…» ile kesiliyor, aynı listede iki boy (2026-11-20)

Kanıt `TF-2017-kanit/son-tarama-7-409c11ef/` (tr/t5-AX1-p03-kurallar-kesik · tr/t5-AX1-ders-listesi-baslik-kesik ·
en/t2-AX1-train-todays-lesson-truncated-taze · en/t2-AX1-p03-sol-card-round-label · en/t4-AX1-classic-lfa-burn-truncated).
Kök: CÜMLELER tek satır sözleşmesinden (`skTekSatir` = `lineLimit(1)` + `minimumScaleFactor(0.76)`) geçiyordu; AX1'de
uzun cümle 0,76'ya küçülüp kesiliyor, kısa cümle tam boyda kalıyordu (aynı rol, iki görünür punto).

  C0 CÜMLE SÖZLEŞMESİ — `skSatirSarar()` = sola yaslı + `fixedSize(horizontal: false, vertical: true)`; satır sınırı
     ve ölçek tabanı YOK.
  C1 KURAL LİSTESİ (P01–P18 tek bileşen, `SKDersOynatici.dersKarti`) — «› » satırları ve vaat `skSatirSarar`; listede
     TEK yazı rolü (`.satirMetni`), elle `.font(` yok; kart başlığı `baslikSarar: true`.
  C2 DERS LİSTESİ KARTI (`SKDersKarti`) — başlık `baslikSarar: true`, vaat `skSatirSarar`.
  C3 TRAIN › BUGÜNÜN DERSİ (`SKTrainKoku`) — başlık `skSatirSarar`, vaat `SKYuzeyDurumu(…, sarar: true)`.
  C4 `SKYuzeyKarti` — `baslikSarar` dalı başlığı `skSatirSarar` ile çizer (varsayılan dal tek satır, öteki kartlar aynı).
  R1 P03 İZLEME IZGARASI — `Grid`; etiket sütunu doğal eninde (`.lineLimit(1)` + `.fixedSize()`), en az 36 pt; SABİT
     `frame(width: normalizeWidth(36)` yok; söz `skSatirSarar`; değer doğal eninde; ızgarada `skTekSatir` /
     `minimumScaleFactor` yok (hiçbir yazı küçülmez → tek punto).
  R2 P03 ALMADIĞIN SEÇENEKLER — satır `etiketSarar: true`; `SKKotasyonSatiri` sarma dalı etiketi `skSatirSarar`, değeri
     doğal eninde tek satır çizer, sarma dalında küçültme yok.
  L1 LFA RAY ALT YAZISI (`LFAPlayView.actionSubLabelBody`) — `lineLimit` / `minimumScaleFactor` yok, sarar
     (`fixedSize(horizontal: false, vertical: true)`, ortalı); üç hap `minHeight: rayHapYuksekligi` (56, L aynı), sabit
     `height: normalizeWidth(56)` yok; ray `HStack`i dikeyde `fixedSize` (üç hap aynı boy).
  V1 VAKUM — dosyalar okunur, çıpalar bulunur.

Koşum: python3 tools/numbers/x443_ax1_train_guard.py · Mutasyon: `x443_ax1_train_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
IKI = U / "SK/Bilgi/SKIkiKatman.swift"
OYN = U / "SK/Train/SKDersOynatici.swift"
KART = U / "SK/Train/SKDersKarti.swift"
KOKU = U / "SK/Train/SKTrainKoku.swift"
YUZEY = U / "SK/Bilesen/SKYuzeyKarti.swift"
P03 = U / "SK/Train/SKP03Parcalari.swift"
KOT = U / "SK/Bilesen/SKKotasyonSatiri.swift"
CAGRI = U / "SK/Train/Kalip/SKKalipCagri.swift"
LFA = U / "View/Main/Game/LFAPlayView.swift"
DOSYALAR = [IKI, OYN, KART, KOKU, YUZEY, P03, KOT, CAGRI, LFA]

KUCULTME = (".skTekSatir()", ".lineLimit(", ".minimumScaleFactor(")


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def zincir(t: str, bas: str, son_isaret: str = "\n                ") -> str | None:
    """`bas`tan başlayan Text zincirini (sonraki aynı/üst girintili satıra dek) döndürür."""
    i = t.find(bas)
    if i < 0:
        return None
    satirlar = t[i:].split("\n")
    girinti = len(t[:i].split("\n")[-1]) - len(t[:i].split("\n")[-1].lstrip())
    out = [satirlar[0]]
    for s in satirlar[1:]:
        if s.strip() == "" or (len(s) - len(s.lstrip())) <= girinti:
            break
        out.append(s)
    return "\n".join(out)


def blok(t: str, bas: str, son: str) -> str | None:
    i = t.find(bas)
    j = t.find(son, i + 1) if i >= 0 else -1
    return t[i:j] if 0 <= i < j else None


def sarar_mi(yasa, iz: str, ad: str, z: str | None) -> None:
    if z is None:
        yasa["V1"].append(f"{ad}: zincir bulunamadı")
        return
    if ".skSatirSarar()" not in z:
        yasa[iz].append(f"{ad}: cümle sarmıyor (`skSatirSarar` yok)")
    for k in KUCULTME:
        if k in z:
            yasa[iz].append(f"{ad}: `{k}` — cümle küçülüp kesilir (AX1)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("C0", "C1", "C2", "C3", "C4", "R1", "R2", "L1", "V1")}
    try:
        ham = {p: p.read_text(encoding="utf-8") for p in DOSYALAR}
    except OSError as e:
        print(f"🔴 x443_ax1_train: V1 · dosya okunamadı: {e}")
        return 1
    t = {p: yorumsuz(v) for p, v in ham.items()}

    # C0
    c0 = blok(ham[IKI], "// SK-SATIR-SARAR:BAS", "// SK-SATIR-SARAR:SON")
    if c0 is None:
        yasa["V1"].append("SKIkiKatman: SK-SATIR-SARAR bloğu yok")
    else:
        g = yorumsuz(c0)
        if "func skSatirSarar() -> some View" not in g or ".fixedSize(horizontal: false, vertical: true)" not in g \
                or ".multilineTextAlignment(.leading)" not in g:
            yasa["C0"].append("`skSatirSarar` sola yaslı + dikey `fixedSize` olmalı")
        for k in (".lineLimit(", ".minimumScaleFactor(", ".skTekSatir()"):
            if k in g:
                yasa["C0"].append(f"`skSatirSarar` `{k}` taşıyor — cümle sözleşmesi küçültmez, kesmez")

    # C1 — kural listesi
    o = t[OYN]
    dk = blok(o, "private func dersKarti(_ ders: SKTrainDersDetayDTO)", "static func bilgiKimligi")
    if dk is None:
        yasa["V1"].append("SKDersOynatici: dersKarti bulunamadı")
    else:
        if "SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true)" not in dk:
            yasa["C1"].append("oynatıcı kartının başlığı sarmıyor (`baslikSarar: true` yok)")
        sarar_mi(yasa, "C1", "oynatıcı vaat", zincir(dk, "Text(verbatim: ders.kart.vaat)"))
        kural = zincir(dk, 'Text(verbatim: "› " + satir)')
        sarar_mi(yasa, "C1", "kural satırı", kural)
        if kural is not None:
            roller = re.findall(r"\.rdlYazi\(\.(\w+)\)", kural)
            if roller != ["satirMetni"] or ".font(" in kural:
                yasa["C1"].append(f"kural satırı tek rol değil (`.satirMetni` bekleniyor, bulunan {roller}"
                                  f"{' + elle .font(' if '.font(' in kural else ''})")
        if o.count('"› " + satir') != 1:
            yasa["C1"].append("kural satırı birden çok yerde çiziliyor (tek bileşen olmalı)")

    # C2 — ders listesi kartı
    k = t[KART]
    if "SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true)" not in k:
        yasa["C2"].append("ders listesi kart başlığı sarmıyor (`baslikSarar: true` yok)")
    sarar_mi(yasa, "C2", "ders listesi vaat", zincir(k, "Text(verbatim: kart.vaat)"))

    # C3 — Bugünün dersi
    kk = t[KOKU]
    sarar_mi(yasa, "C3", "bugünün dersi başlığı", zincir(kk, "Text(verbatim: d.baslik)"))
    if "SKYuzeyDurumu(metin: d.vaat, sarar: true)" not in kk:
        yasa["C3"].append("bugünün dersi vaadi sarmıyor (`SKYuzeyDurumu(metin: d.vaat, sarar: true)` yok)")

    # C4 — SKYuzeyKarti dalı
    y = t[YUZEY]
    if "var baslikSarar: Bool = false" not in y or not re.search(
            r"if baslikSarar \{\s*Text\([^\n]*\)\s*\.rdlYazi\(\.kartBasligi\)\s*\.foregroundStyle\(Color\.rdlMetin\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)\s*\}", y):
        yasa["C4"].append("`SKYuzeyKarti.baslikSarar` dalı başlığı `skSatirSarar` ile çizmiyor")

    # R1 — P03 ızgarası
    p = t[P03]
    iz = blok(p, "struct SKP03IzlemeIzgarasi: View", "private static func metin(_ i: SKP03Sunum.Izleme)")
    sat = blok(ham[P03], "// P03-IZGARA-SATIRI:BAS", "// P03-IZGARA-SATIRI:SON")
    if iz is None or sat is None:
        yasa["V1"].append("SKP03Parcalari: izleme ızgarası / P03-IZGARA-SATIRI bloğu yok")
    else:
        s = yorumsuz(sat)
        if "Grid(alignment: .leadingFirstTextBaseline" not in iz or iz.count("Self.satir(") != 2:
            yasa["R1"].append("izleme ızgarası tek `Grid` değil (coin satırları + tur satırı aynı sütunlarda)")
        if "normalizeWidth(36)" in iz.replace(".frame(minWidth: normalizeWidth(36), alignment: .leading)", ""):
            yasa["R1"].append("etiket sütunu SABİT 36 pt (AX1'de «RO…» kesilir) — en az 36, doğal en")
        if not re.search(r"etiket\s*\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)\s*"
                         r"\.frame\(minWidth: normalizeWidth\(36\), alignment: \.leading\)", s):
            yasa["R1"].append("etiket doğal eninde tek satır değil (`.skTekSatir()` + `.fixedSize()` + minWidth 36)")
        if not re.search(r"soz\s*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\(sozRengi\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)\s*"
                         r"Spacer\(minLength: normalizeWidth\(6\)\)", s):
            yasa["R1"].append("söz sarmıyor ya da değerle aynı hücrede değil (`skSatirSarar` + öncelik 1 + Spacer, değer sağda)")
        if not re.search(r"Text\(verbatim: deger\)\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*\.foregroundStyle\(degerRengi\)\s*"
                         r"\.lineLimit\(1\)\s*\.fixedSize\(\)", s):
            yasa["R1"].append("değer doğal eninde tek satır değil")
        if ".minimumScaleFactor(" in iz + s or iz.count(".skTekSatir()") != 1 or s.count(".skTekSatir()") != 1 \
                or not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)", s):
            yasa["R1"].append("ızgarada küçülen yazı var (tek `skTekSatir` yalnız etikette ve `.fixedSize()` ile) — aynı ızgarada iki punto")

    # R2 — almadığın seçenekler
    c = t[CAGRI]
    al = blok(c, "private func almadiginSatiri(_ t: SKTrainTurDTO)", "// MARK: - Parçalar")
    if al is None:
        al = blok(c, "private func almadiginSatiri(_ t: SKTrainTurDTO)", "private func rozet(")
    if al is None:
        yasa["V1"].append("SKKalipCagri: almadiginSatiri bulunamadı")
    elif "etiketSarar: true" not in al:
        yasa["R2"].append("almadığın satırı etiketi sarmıyor (`etiketSarar: true` yok; AX1 «SOLUSDT · NO CHOICE · NO…»)")
    kt = t[KOT]
    sd = blok(kt, "if etiketSarar {", "} else {")
    if sd is None:
        yasa["V1"].append("SKKotasyonSatiri: sarma dalı yok")
    else:
        if not re.search(r"Text\(verbatim: etiket\)\s*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)", sd):
            yasa["R2"].append("sarma dalında etiket `skSatirSarar` değil")
        if not re.search(r"Text\(verbatim: deger\)\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*"
                         r"\.foregroundStyle\(Self\.gorunenRenk\(deger: deger, renk: degerRengi\)\)\s*\.lineLimit\(1\)\s*\.fixedSize\(\)", sd):
            yasa["R2"].append("sarma dalında değer doğal eninde tek satır değil")
        for x in (".skTekSatir()", ".minimumScaleFactor("):
            if x in sd:
                yasa["R2"].append(f"sarma dalında `{x}` — küçülme")

    # L1 — LFA ray alt yazısı
    lf = t[LFA]
    ab = blok(lf, "private func actionSubLabelBody(", "static let rayHapGenislik")
    if ab is None:
        yasa["V1"].append("LFAPlayView: actionSubLabelBody bulunamadı")
    else:
        for x in (".lineLimit(", ".minimumScaleFactor("):
            if x in ab:
                yasa["L1"].append(f"ray alt yazısı `{x}` taşıyor (AX1 «BURN C…»)")
        if ".fixedSize(horizontal: false, vertical: true)" not in ab or ".multilineTextAlignment(.center)" not in ab:
            yasa["L1"].append("ray alt yazısı sarmıyor (ortalı + dikey `fixedSize`)")
    if "static let rayHapYuksekligi: CGFloat = 56" not in lf:
        yasa["L1"].append("`rayHapYuksekligi` 56 değil (L'de hap boyu değişir)")
    if lf.count(".frame(minHeight: normalizeWidth(Self.rayHapYuksekligi), maxHeight: .infinity)") != 3:
        yasa["L1"].append("üç hap `minHeight: rayHapYuksekligi` almıyor")
    if "height: normalizeWidth(56)" in lf:
        yasa["L1"].append("sabit `height: normalizeWidth(56)` duruyor (AX1'de hap içeriği taşar)")
    rb = blok(lf, "private var actionButtons: some View", ".padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))")
    if rb is None or ".fixedSize(horizontal: false, vertical: true)" not in rb:
        yasa["L1"].append("ray `HStack`i dikeyde `fixedSize` değil (üç hap aynı boyu almaz)")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x443_ax1_train")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x443_ax1_train: {len(DOSYALAR)} dosya · {len(yasa)} yasa · C0 cümle sözleşmesi sarar, küçültmez · C1 P01–P18 kural listesi + vaat + başlık sarar, tek rol · "
          "C2 ders listesi başlık + vaat · C3 bugünün dersi · C4 SKYuzeyKarti dalı · R1 P03 ızgarası Grid, etiket doğal en · "
          "R2 almadığın satırı sarar · L1 LFA ray alt yazısı sarar, hap ≥ 56")
    return 0


if __name__ == "__main__":
    sys.exit(main())
